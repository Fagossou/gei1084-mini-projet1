----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/31/2025 05:51:55 PM
-- Design Name: 
-- Module Name: ControlUnit - Behavioral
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


-- © 2025 Fulbert AGOSSOU - ControlUnit
-- Rôle : extraire les champs de l'instruction ARM simplifiée et
--        chaîner MainDecoder (décodage principal) + ALUDecoder,
--        puis exposer les signaux de contrôle au Datapath.
-- Hypothèses (conformes au sujet):
--   Op      = instr(27 downto 26)
--   Funct5  = instr(25)            -- bit I (immédiat) pour DP Imm
--   Funct4:1= instr(24 downto 21)  -- cmd ALU (ADD/SUB/AND/ORR)
--   Funct0  = instr(20)            -- bit S (maj flags) - non utilisé ici
--   PCSrc / Branch ignorés au labo 3.

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ControlUnit is
  port (
    Instruction : in  STD_LOGIC_VECTOR(31 downto 0);

    -- Vers Datapath
    RegWrite    : out STD_LOGIC;
    MemWrite    : out STD_LOGIC;
    MemtoReg    : out STD_LOGIC;
    ALUSrc      : out STD_LOGIC;
    ImmSrc      : out STD_LOGIC_VECTOR(1 downto 0);
    RegSrc      : out STD_LOGIC_VECTOR(1 downto 0);
    ALUControl  : out STD_LOGIC_VECTOR(1 downto 0);
    FlagW       : out STD_LOGIC_VECTOR(1 downto 0)
  );
end entity;

architecture rtl of ControlUnit is
  -- Champs instruction
  signal Op       : STD_LOGIC_VECTOR(1 downto 0);
  signal Funct5   : STD_LOGIC;
  signal Funct0   : STD_LOGIC;
  signal Funct41  : STD_LOGIC_VECTOR(3 downto 0);  -- bits 4..1

  -- Bus 6 bits pour l'ALUDecoder : [5]=Funct5 (ignoré), [4:1]=cmd, [0]=S
  signal Funct6   : STD_LOGIC_VECTOR(5 downto 0);

  -- Lien entre décodeurs
  signal ALUOp    : STD_LOGIC;
begin
  -- Extraction
  Op      <= Instruction(27 downto 26);
  Funct5  <= Instruction(25);
  Funct41 <= Instruction(24 downto 21);
  Funct0  <= Instruction(20);

  -- Construction du bus attendu par ALUDecoder
  Funct6  <= Funct5 & Funct41 & Funct0;

  -- Main decoder (exo 1)
  U_MAIN : entity work.MainDecoder
    port map (
      Op       => Op,
      Funct5   => Funct5,
      Funct0   => Funct0,
      RegW     => RegWrite,
      MemW     => MemWrite,
      MemtoReg => MemtoReg,
      ALUSrc   => ALUSrc,
      ImmSrc   => ImmSrc,
      RegSrc   => RegSrc,
      ALUOp    => ALUOp,
      Branch   => open
    );

  -- ALU decoder (exo 2)
  U_ALU : entity work.ALUDecoder
    port map (
      ALUOp      => ALUOp,
      Funct      => Funct6,       -- <-- 6 bits
      ALUControl => ALUControl,
      FlagW      => FlagW
    );
end architecture;