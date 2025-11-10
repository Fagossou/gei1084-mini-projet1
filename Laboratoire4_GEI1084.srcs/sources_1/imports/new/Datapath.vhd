----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/10/2025 04:58:30 AM
-- Design Name: 
-- Module Name: Datapath - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- Nom et prénoms :AGOSSOU Fulbert
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
-- Datapath ARM simplifié
-- Ex2/3/4 : ajout de PCPlus8 (PC+8) injecté dans R15 du RegisterFile
-- Nom et prénoms : AGOSSOU Fulbert
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Datapath is
  port (
    CLK        : in  STD_LOGIC;

    -- Contrôles (figure encadré rouge, sauf PCSrc)
    RegWrite   : in  STD_LOGIC;
    MemWrite   : in  STD_LOGIC;
    MemtoReg   : in  STD_LOGIC;               -- 0: ALUResult, 1: ReadData
    ALUSrc     : in  STD_LOGIC;               -- 0: RD2, 1: ExtImm
    ImmSrc     : in  STD_LOGIC_VECTOR(1 downto 0);
    ALUControl : in  STD_LOGIC_VECTOR(1 downto 0);

    -- Instruction ARM simplifiée (32 bits)
    Instruction: in  STD_LOGIC_VECTOR(31 downto 0);

    -- PCPlus8 = PC+8 (provenant du top CPU_Core, Exercice 4)
    PCPlus8    : in  STD_LOGIC_VECTOR(31 downto 0);

    -- Sorties demandées
    N, Z, C, V : out STD_LOGIC;
    WBOut      : out STD_LOGIC_VECTOR(31 downto 0)     -- sortie du mux après RAM
  );
end entity;

architecture rtl of Datapath is
  -- -----------------------------
  -- Décomposition de l'instruction
  -- -----------------------------
  signal Rn      : STD_LOGIC_VECTOR(3 downto 0); -- instr(19:16) : source A / base
  signal Rd      : STD_LOGIC_VECTOR(3 downto 0); -- instr(15:12) : destination
  signal Rm      : STD_LOGIC_VECTOR(3 downto 0); -- instr(3:0)   : source B
  signal Instr24 : STD_LOGIC_VECTOR(23 downto 0);-- instr(23:0)  : champ immédiat pour Extend

  -- -----------------------------
  -- Interconnexions datapath
  -- -----------------------------
  signal RD1, RD2     : STD_LOGIC_VECTOR(31 downto 0); -- lectures asynchrones du RegFile
  signal A2Sel        : STD_LOGIC_VECTOR(3 downto 0);  -- index RA2 sélectionné (Rm ou Rd)
  signal ExtImm       : STD_LOGIC_VECTOR(31 downto 0); -- immédiat étendu par Extend
  signal SrcB         : STD_LOGIC_VECTOR(31 downto 0); -- opérande 2 de l'ALU (mux ALUSrc)
  signal ALUResult    : STD_LOGIC_VECTOR(31 downto 0); -- résultat ALU (sert aussi d'adresse RAM)
  signal ReadData     : STD_LOGIC_VECTOR(31 downto 0); -- lecture mémoire (asynchrone)

  -- Éviter de relire un port OUT : signal interne pour write-back
  signal WBData       : STD_LOGIC_VECTOR(31 downto 0);
begin
  -- Champs instruction (style ARM du cours)
  Rn      <= Instruction(19 downto 16);
  Rd      <= Instruction(15 downto 12);
  Rm      <= Instruction(3  downto 0);
  Instr24 <= Instruction(23 downto 0);

  ---------------------------------------------------------------------------
  -- Sélection de RA2 :
  --   STORE (MemWrite='1') ? RA2 = Rd (on écrit en RAM la valeur du registre Rd)
  --   Sinon                ? RA2 = Rm (opérandes classiques pour ALU/LOAD)
  ---------------------------------------------------------------------------
  A2Sel <= Rd when MemWrite = '1' else Rm;

  ---------------------------------------------------------------------------
  -- REGISTER FILE : 2 lectures asynchrones RD1/RD2, 1 écriture synchrone via WD3
  --   - RA1 = Rn, RA2 = A2Sel (Rm ou Rd selon STORE)
  --   - A3  = Rd (destination d'écriture)
  --   - WD3 = WBData (issue du mux MemtoReg plus bas)
  --   - R15 = PCPlus8 (PC+8 fourni par le top, Exercice 4)
  ---------------------------------------------------------------------------
  U_RF: entity work.RegisterFile
    port map (
      CLK      => CLK,
      RegWrite => RegWrite,
      RA1      => Rn,
      RA2      => A2Sel,
      A3       => Rd,
      WD3      => WBData,
      R15      => PCPlus8,      -- *** ici le nouveau câblage important ***
      RD1      => RD1,
      RD2      => RD2
    );

  ---------------------------------------------------------------------------
  -- EXTEND : zero-extend 8/12/24 bits selon ImmSrc à partir d'Instr24 (instr[23:0])
  ---------------------------------------------------------------------------
  U_EXT: entity work.Extend
    port map (Instr24 => Instr24, ImmSrc => ImmSrc, ExtImm => ExtImm);

  ---------------------------------------------------------------------------
  -- MUX ALUSrc : sélection de l'opérande B de l'ALU
  --   ALUSrc='0' ? SrcB = RD2 (registre)
  --   ALUSrc='1' ? SrcB = ExtImm (immédiat étendu)
  ---------------------------------------------------------------------------
  U_MUXB: entity work.Mux2N
    generic map (N => 32)
    port map (D0 => RD2, D1 => ExtImm, Sel => ALUSrc, Y => SrcB);

  ---------------------------------------------------------------------------
  -- ALU 32 bits avec drapeaux : A=RD1, B=SrcB, contrôle par ALUControl
  --   Result = ALUResult ; drapeaux N/Z/C/V sortent vers l'extérieur.
  ---------------------------------------------------------------------------
  U_ALU: entity work.ALU32_Flags
    port map (
      A          => RD1,
      B          => SrcB,
      ALUControl => ALUControl,
      Result     => ALUResult,
      N          => N,
      Z          => Z,
      C          => C,
      V          => V
    );

  ---------------------------------------------------------------------------
  -- DATA MEMORY :
  --   - Adresse = ALUResult (seuls bits [5:0] utilisés en interne : 64 mots)
  --   - WD      = RD2
  --   - RD      = ReadData (lecture asynchrone)
  ---------------------------------------------------------------------------
  U_DM: entity work.DataMemory
    port map (
      CLK => CLK,
      WE  => MemWrite,
      A   => ALUResult,
      WD  => RD2,
      RD  => ReadData
    );

  ---------------------------------------------------------------------------
  -- MUX Write-Back (MemtoReg) :
  --   '0' ? WBData = ALUResult (résultat ALU)
  --   '1' ? WBData = ReadData  (valeur lue en RAM)
  ---------------------------------------------------------------------------
  U_WB: entity work.Mux2N
    generic map (N => 32)
    port map (D0 => ALUResult, D1 => ReadData, Sel => MemtoReg, Y => WBData);

  -- Sortie demandée : reflète la valeur réellement écrite quand RegWrite='1'
  WBOut <= WBData;
end architecture;