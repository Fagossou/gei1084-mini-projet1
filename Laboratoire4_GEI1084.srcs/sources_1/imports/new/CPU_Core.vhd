----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/31/2025 06:33:10 PM
-- Design Name: 
-- Module Name: CPU_Core - Behavioral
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
-- 
----------------------------------------------------------------------------------


--  Fulbert AGOSSOU - CPU_Core
-- Objet : top minimal qui connecte la ControlUnit (MainDecoder+ALUDecoder)
--         au Datapath du labo 2.

----------------------------------------------------------------------------------
--  CPU_Core - Top-level
--  Labs GEI1084 : Exo1 (FlagsUnit + gating) + Exo2 (ConditionCheck) + Exo3 (PC & IMEM)
--  Dépendances : ControlUnit, Datapath, FlagsUnit, ConditionCheck,
--                reg_en_async, AdderN, InstructionMemory32
----------------------------------------------------------------------------------

----------------------------------------------------------------------------------
--  CPU_Core - Top-level ARM simplifié
--  Ex1 : FlagsUnit + gating
--  Ex2 : ConditionCheck
--  Ex3 : PC + InstructionMemory32
--  Ex4 : PCPlus4, PCPlus8 (PC dans R15)
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity CPU_Core is
  port (
    CLK   : in  STD_LOGIC;
    RESET : in  STD_LOGIC;  -- reset asynchrone actif haut

    N, Z, C, V : out STD_LOGIC;                       -- flags ENREGISTRES
    WBOut      : out STD_LOGIC_VECTOR(31 downto 0)    -- pour observation
  );
end entity;

architecture rtl of CPU_Core is
  --------------------------------------------------------------------------
  -- Signaux de contrôle issus de la ControlUnit
  --------------------------------------------------------------------------
  signal RegWrite   : STD_LOGIC;
  signal MemWrite   : STD_LOGIC;
  signal MemtoReg   : STD_LOGIC;
  signal ALUSrc     : STD_LOGIC;
  signal ImmSrc     : STD_LOGIC_VECTOR(1 downto 0);
  signal RegSrc     : STD_LOGIC_VECTOR(1 downto 0);
  signal ALUControl : STD_LOGIC_VECTOR(1 downto 0);
  signal FlagW      : STD_LOGIC_VECTOR(1 downto 0);

  --------------------------------------------------------------------------
  -- Chemin du PC / fetch (Ex3 + Ex4)
  --------------------------------------------------------------------------
  signal PC, NextPC : STD_LOGIC_VECTOR(31 downto 0);
  signal PCPlus4    : STD_LOGIC_VECTOR(31 downto 0);
  signal PCPlus8    : STD_LOGIC_VECTOR(31 downto 0);
  signal Instr      : STD_LOGIC_VECTOR(31 downto 0);

  --------------------------------------------------------------------------
  -- Condition d'exécution (Ex2) + gating (Ex1)
  --------------------------------------------------------------------------
  signal CondEx        : STD_LOGIC;
  signal RegWrite_eff  : STD_LOGIC;
  signal MemWrite_eff  : STD_LOGIC;

  --------------------------------------------------------------------------
  -- Flags bruts / flags mémorisés (Ex1)
  --------------------------------------------------------------------------
  signal N_raw, Z_raw, C_raw, V_raw : STD_LOGIC;
  signal ALUFlags_raw               : STD_LOGIC_VECTOR(3 downto 0);
  signal FlagsReg                   : STD_LOGIC_VECTOR(3 downto 0);

  -- Bits de condition issus de l'instruction (31..28) pour ConditionCheck
  signal Cond : STD_LOGIC_VECTOR(3 downto 0);
begin
  --------------------------------------------------------------------------
  -- PC : registre avec reset asynchrone (reg_en_async, N=32)
  --------------------------------------------------------------------------
  u_pc: entity work.reg_en_async
    generic map (N => 32)
    port map (
      clk   => CLK,
      reset => RESET,    -- actif haut
      en    => '1',      -- PC mis à jour à chaque coup
      d     => NextPC,
      q     => PC
    );

  --------------------------------------------------------------------------
  -- PCPlus4 = PC + 4  (AdderN, Ex3)
  --------------------------------------------------------------------------
  u_pcadd: entity work.AdderN
    generic map (N => 32)
    port map (
      A    => PC,
      B    => x"00000004",
      Cin  => '0',
      Sum  => PCPlus4,
      Cout => open
    );

  --------------------------------------------------------------------------
  -- PCPlus8 = PCPlus4 + 4  (AdderN, Ex4)
  --  -> envoyé dans R15 de la RegisterFile via le Datapath
  --------------------------------------------------------------------------
  u_pcadd8: entity work.AdderN
    generic map (N => 32)
    port map (
      A    => PCPlus4,
      B    => x"00000004",
      Cin  => '0',
      Sum  => PCPlus8,
      Cout => open
    );

  --------------------------------------------------------------------------
  -- NextPC : pour l'instant, seulement +4 (pas de branchement)
  --------------------------------------------------------------------------
  NextPC <= PCPlus4;

  --------------------------------------------------------------------------
  -- Mémoire d'instruction 32x32 (Ex3)
  --------------------------------------------------------------------------
  u_imem: entity work.InstructionMemory32
    port map (
      A  => PC,
      RD => Instr
    );

  --------------------------------------------------------------------------
  -- Unité de contrôle : décode Instr
  --------------------------------------------------------------------------
  U_CU : entity work.ControlUnit
    port map (
      Instruction => Instr,
      RegWrite    => RegWrite,
      MemWrite    => MemWrite,
      MemtoReg    => MemtoReg,
      ALUSrc      => ALUSrc,
      ImmSrc      => ImmSrc,
      RegSrc      => RegSrc,      -- peut rester inutilisé
      ALUControl  => ALUControl,
      FlagW       => FlagW
    );

  --------------------------------------------------------------------------
  -- Gating des écritures par CondEx (Ex1 + Ex2)
  --------------------------------------------------------------------------
  RegWrite_eff <= RegWrite and CondEx;
  MemWrite_eff <= MemWrite and CondEx;
  -- (PCSrc_eff serait traité de la même façon si on ajoutait les branches)

  --------------------------------------------------------------------------
  -- Datapath du labo 2 : reçoit Instr et PCPlus8 (R15)
  --------------------------------------------------------------------------
  U_DP : entity work.Datapath
    port map (
      CLK         => CLK,
      RegWrite    => RegWrite_eff,
      MemWrite    => MemWrite_eff,
      MemtoReg    => MemtoReg,
      ALUSrc      => ALUSrc,
      ImmSrc      => ImmSrc,
      ALUControl  => ALUControl,
      Instruction => Instr,
      PCPlus8     => PCPlus8,      -- *** NOUVEAU PORT ***
      N           => N_raw,
      Z           => Z_raw,
      C           => C_raw,
      V           => V_raw,
      WBOut       => WBOut
    );

  -- regroupe les flags bruts
  ALUFlags_raw <= N_raw & Z_raw & C_raw & V_raw;

  --------------------------------------------------------------------------
  -- FlagsUnit : mémorise NZ et/ou CV si FlagW=1 et CondEx=1 (Ex1)
  --------------------------------------------------------------------------
  U_FLAGS : entity work.FlagsUnit
    port map(
      clk      => CLK,
      reset    => RESET,       -- reset des flags
      ALUFlags => ALUFlags_raw,
      FlagW    => FlagW,
      CondEx   => CondEx,
      FlagsOut => FlagsReg
    );

  -- flags mémorisés exposés en sortie
  N <= FlagsReg(3);
  Z <= FlagsReg(2);
  C <= FlagsReg(1);
  V <= FlagsReg(0);

  --------------------------------------------------------------------------
  -- ConditionCheck : Cond = Instr[31:28] vs Flags mémorisés -> CondEx (Ex2)
  --------------------------------------------------------------------------
  Cond <= Instr(31 downto 28);

  U_COND : entity work.ConditionCheck
    port map(
      Cond   => Cond,
      Flags  => FlagsReg,
      CondEx => CondEx
    );
end architecture;

