----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/06/2025 01:39:46 AM
-- Design Name: 
-- Module Name: tb_ConditionCheck - Behavioral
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


library IEEE; use IEEE.STD_LOGIC_1164.ALL;

entity tb_ConditionCheck is end;
architecture sim of tb_ConditionCheck is
  signal Cond   : std_logic_vector(3 downto 0);
  signal Flags  : std_logic_vector(3 downto 0); -- N Z C V
  signal CondEx : std_logic;
begin
  UUT: entity work.ConditionCheck
    port map(Cond=>Cond, Flags=>Flags, CondEx=>CondEx);

  stim: process
  begin
    -- Flags de base : N=0,Z=1,C=0,V=1  => "0101"
    Flags <= "0101";

    Cond <= "0000"; wait for 1 ns; assert CondEx='1' report "EQ attendu 1" severity error; -- Z=1
    Cond <= "0001"; wait for 1 ns; assert CondEx='0' report "NE attendu 0" severity error; -- !Z
    Cond <= "1000"; wait for 1 ns; assert CondEx='0' report "HI attendu 0" severity error; -- C=0
    Cond <= "1001"; wait for 1 ns; assert CondEx='1' report "LS attendu 1" severity error; -- Z=1 or !C
    Cond <= "1010"; wait for 1 ns; assert CondEx='0' report "GE attendu 0" severity error; -- N!=V
    Cond <= "1101"; wait for 1 ns; assert CondEx='1' report "LE attendu 1" severity error; -- Z=1 or N!=V
    Cond <= "1110"; wait for 1 ns; assert CondEx='1' report "AL attendu 1" severity error; -- Always

    -- Changer les flags et re-tester GT
    Flags <= "0000";  -- N=0,Z=0,C=0,V=0  => GT: Z=0 & N==V => true
    Cond  <= "1100"; wait for 1 ns; assert CondEx='1' report "GT attendu 1" severity error;

    wait;
  end process;
end;
