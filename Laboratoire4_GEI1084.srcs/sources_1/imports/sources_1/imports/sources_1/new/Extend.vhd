----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/10/2025 03:35:47 AM
-- Design Name: 
-- Module Name: Extend - Behavioral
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


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Extend is
  port (
    Instr24 : in  STD_LOGIC_VECTOR(23 downto 0); -- 24 LSB de l'instruction
    ImmSrc  : in  STD_LOGIC_VECTOR(1 downto 0);  -- sélecteur de format (00/01/10)
    ExtImm  : out STD_LOGIC_VECTOR(31 downto 0)  -- immédiat 32 bits zero-extended
  );
end entity;

architecture rtl of Extend is
begin
  -- Sélection du format par ImmSrc.
  -- Chaque branche compose explicitement "zéros à gauche" + "tranche des LSB".
  with ImmSrc select
    ExtImm <=
      (23 downto 0 => '0') & Instr24(7  downto 0)  when "00",  -- 24 zéros + 8 bits  = 32
      (19 downto 0 => '0') & Instr24(11 downto 0)  when "01",  -- 20 zéros + 12 bits = 32
      (7  downto 0 => '0') & Instr24(23 downto 0)  when "10",  --  8 zéros + 24 bits = 32
      (others => '0')                               when others;-- valeur sûre
end architecture;
