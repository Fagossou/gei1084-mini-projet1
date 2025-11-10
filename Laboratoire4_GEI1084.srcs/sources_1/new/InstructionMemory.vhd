----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/05/2025 11:11:10 PM
-- Design Name: 
-- Module Name: InstructionMemory - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMemory is
  generic(DEPTH : integer := 256);
  port(
    A  : in  STD_LOGIC_VECTOR(31 downto 0); -- PC
    RD : out STD_LOGIC_VECTOR(31 downto 0)  -- instruction
  );
end;
architecture rtl of InstructionMemory is
  type rom_t is array(0 to DEPTH-1) of STD_LOGIC_VECTOR(31 downto 0);
  signal rom : rom_t := (
    0 => x"00000000", -- TODO: remplis tes opcodes ici
    others => (others => '0')
  );
  signal idx : integer range 0 to DEPTH-1;
begin
  idx <= to_integer(unsigned(A(9 downto 2))); -- mots 32b, alignés
  RD  <= rom(idx);
end;
