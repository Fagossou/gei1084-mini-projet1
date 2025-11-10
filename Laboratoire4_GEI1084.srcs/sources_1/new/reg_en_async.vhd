----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/05/2025 09:29:32 PM
-- Design Name: 
-- Module Name: reg_en_async - Behavioral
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

entity reg_en_async is
  generic(N : integer := 2);
  port(
    clk   : in  STD_LOGIC;
    reset : in  STD_LOGIC;                 -- actif à '1' (asynchrone)
    en    : in  STD_LOGIC;                 -- enable d'écriture
    d     : in  STD_LOGIC_VECTOR(N-1 downto 0);
    q     : out STD_LOGIC_VECTOR(N-1 downto 0)
  );
end;

architecture rtl of reg_en_async is
  signal qs : STD_LOGIC_VECTOR(N-1 downto 0);
begin
  process(clk, reset)
  begin
    if reset = '1' then
      qs <= (others => '0');
    elsif rising_edge(clk) then
      if en = '1' then
        qs <= d;
      end if;
    end if;
  end process;
  q <= qs;
end;
