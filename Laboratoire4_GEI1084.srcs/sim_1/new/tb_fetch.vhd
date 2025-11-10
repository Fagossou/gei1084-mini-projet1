----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/07/2025 11:31:55 AM
-- Design Name: 
-- Module Name: tb_fetch - Behavioral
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

entity tb_fetch is
end;

architecture sim of tb_fetch is
  signal clk   : std_logic := '0';
  signal reset : std_logic := '0';
  signal N, Z, C, V : std_logic;
  signal WBOut : std_logic_vector(31 downto 0);
  constant T   : time := 10 ns;
begin
  -- horloge 100 MHz
  clk <= not clk after T/2;

  -- UUT : CPU_Core avec RESET
  UUT: entity work.CPU_Core
    port map (
      CLK   => clk,
      RESET => reset,
      N     => N,
      Z     => Z,
      C     => C,
      V     => V,
      WBOut => WBOut
    );

  stim: process
  begin
    -- reset au début : PC = 0
    reset <= '1';
    wait for 5 ns;
    reset <= '0';

    -- laisser tourner quelques cycles pour voir PC et Instr évoluer
    wait for 1*T;  -- après 1 front montant -> PC = 0
    wait for 1*T;  -- -> PC = 4
    wait for 1*T;  -- -> PC = 8
    wait for 1*T;  -- -> PC = 12
    wait for 4*T;  -- encore quelques instructions
    wait;
  end process;
end architecture;

