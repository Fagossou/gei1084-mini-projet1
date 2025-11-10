----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/07/2025 11:14:29 AM
-- Design Name: 
-- Module Name: InstructionMemory32 - Behavioral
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


-- InstructionMemory32.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMemory32 is
  port(
    A  : in  STD_LOGIC_VECTOR(31 downto 0); -- adresse (PC)
    RD : out STD_LOGIC_VECTOR(31 downto 0)  -- instruction lue
  );
end;

architecture rtl of InstructionMemory32 is
  type ram_t is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
  signal mem : ram_t := (
   
    0  => "11100000010000000000000000000000", -- INS_00
    1  => "11100010100000000010000000000101", -- INS_01
    2  => "11100010100000000011000000001100", -- INS_02
    3  => "11100010010000110111000000001001", -- INS_03
    4  => "11100001100001110100000000000010", -- INS_04
    5  => "11100000000000110101000000000100", -- INS_05
    6  => "11100000100001010101000000000100", -- INS_06
    7  => "11100000010101011000000000000111", -- INS_07
    8  => "11100000010100111000000000000100", -- INS_08
    9  => "11100010100000000101000000000000", -- INS_09
    10 => "11100000010101111000000000000010", -- INS_10
    11 => "10110010100001010111000000000001", -- INS_11
    12 => "11100000010001110111000000000010", -- INS_12
    13 => "11100101100000110111000001010100", -- INS_13
    14 => "11100101100100000010000001100000", -- INS_14
    15 => "11100000100010000101000000000000", -- INS_15
    16 => "11100010100000000010000000001110", -- INS_16
    17 => "11100010100000000010000000001101", -- INS_17
    18 => "11100010100000000010000000001010", -- INS_18
    19 => "11100101100000000010000001100100", -- INS_19
    -- ===================================================================
    others => (others => '0')
  );
  signal idx : integer range 0 to 31;
begin
  -- PC s'incrémente de 4 ? mots alignés ? on indexe par PC(6..2) (5 bits = 32 mots)
  idx <= to_integer(unsigned(A(6 downto 2)));
  RD  <= mem(idx);  -- lecture asynchrone
end;
