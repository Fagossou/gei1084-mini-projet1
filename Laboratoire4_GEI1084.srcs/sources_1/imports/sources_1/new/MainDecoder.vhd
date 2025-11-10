----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/16/2025 12:15:50 PM
-- Design Name: 
-- Module Name: MainDecoder - Behavioral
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
-- Fulbert AGOSSOU
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MainDecoder is
  port (
    Op        : in  std_logic_vector(1 downto 0); -- Op(1:0) de l'instruction
    Funct5    : in  std_logic;                    -- bit 5 pour DP (imm vs reg)
    Funct0    : in  std_logic;                    -- bit 0 pour LDR/STR (1/0)

    -- Sorties de contrôle
    RegW      : out std_logic;
    MemW      : out std_logic;
    MemtoReg  : out std_logic;                    -- 0: ALUResult, 1: ReadData
    ALUSrc    : out std_logic;                    -- 0: Reg (RD2), 1: Immediate
    ImmSrc    : out std_logic_vector(1 downto 0); -- 00: imm8, 01: imm12 (selon sujet)
    RegSrc    : out std_logic_vector(1 downto 0); -- bit1=sel RA2 (10 => Rd pour STR)
    ALUOp     : out std_logic;                    -- 1: DP (ALU decoder), 0: add simple
    Branch    : out std_logic                      -- ignoré dans ce lab => '0'
  );
end entity;

architecture rtl of MainDecoder is
begin
  -- Combinatoire pure, par défaut « tout à 0 »
  process(Op, Funct5, Funct0)
    -- valeurs par défaut sûres (évite les 'U' si un cas manque)
    variable vRegW     : std_logic := '0';
    variable vMemW     : std_logic := '0';
    variable vMemtoReg : std_logic := '0';
    variable vALUSrc   : std_logic := '0';
    variable vImmSrc   : std_logic_vector(1 downto 0) := "00";
    variable vRegSrc   : std_logic_vector(1 downto 0) := "00";
    variable vALUOp    : std_logic := '0';
    variable vBranch   : std_logic := '0';
  begin
    -- Décodage selon le tableau du sujet
    case Op is
      ------------------------------------------------------------------------
      -- Op = "00" : Data Processing (DP)
      ------------------------------------------------------------------------
      when "00" =>
        vALUOp := '1';         -- DP => ALU decoder actif
        vRegW  := '1';         -- écrit un registre
        vMemW  := '0';
        vMemtoReg := '0';      -- résultat vient de l'ALU
        vRegSrc   := "00";     -- voies « registres » normales

        if Funct5 = '0' then
          -- DP Reg  : opérande B = registre
          vALUSrc := '0';
          vImmSrc := "00";     -- don't-care -> 00
        else
          -- DP Imm  : opérande B = immédiat 8 bits
          vALUSrc := '1';
          vImmSrc := "00";     -- imm8 (selon Extend du lab précédent)
        end if;

      ------------------------------------------------------------------------
      -- Op = "01" : Accès mémoire (single data transfer)
      ------------------------------------------------------------------------
      when "01" =>
        vALUOp   := '0';       -- adresse = base + offset (ADD simple)
        vALUSrc  := '1';       -- offset immédiat
        vImmSrc  := "01";      -- imm12 (selon Extend)
        vRegSrc  := "00";      -- défaut (sera "10" pour STR ci-dessous)
        vRegW    := '0';
        vMemW    := '0';
        vMemtoReg:= '0';       -- défaut (sera 1 pour LDR)

        if Funct0 = '0' then
          -- STR (store)
          vMemW     := '1';    -- écriture mémoire
          vRegW     := '0';
          vRegSrc   := "10";   -- RA2 sélectionne Rd (donnée à stocker)
          -- MemtoReg inutile pour STR -> on garde '0'
        else
          -- LDR (load)
          vMemW     := '0';
          vRegW     := '1';    -- écriture registre depuis la RAM
          vMemtoReg := '1';    -- wb <= ReadData
          -- RegSrc = "00" (donnée vient de mémoire, pas RD2)
        end if;

      when others =>
        -- Non utilisé ici (Branches etc.)
        null;
    end case;

    -- Affectations de sortie
    RegW     <= vRegW;
    MemW     <= vMemW;
    MemtoReg <= vMemtoReg;
    ALUSrc   <= vALUSrc;
    ImmSrc   <= vImmSrc;
    RegSrc   <= vRegSrc;
    ALUOp    <= vALUOp;
    Branch   <= vBranch; -- toujours '0' pour ce lab
  end process;
end architecture;
