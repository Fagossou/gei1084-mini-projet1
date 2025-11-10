----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/09/2025 07:23:18 PM
-- Design Name: 
-- Module Name: AdderN - Behavioral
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

entity AdderN is
  generic ( N : positive := 32 );
  port (
    A    : in  STD_LOGIC_VECTOR(N-1 downto 0);
    B    : in  STD_LOGIC_VECTOR(N-1 downto 0);
    Cin  : in  STD_LOGIC;
    Sum  : out STD_LOGIC_VECTOR(N-1 downto 0);
    Cout : out STD_LOGIC
  );
end entity;

architecture beh of AdderN is
  signal au, bu  : unsigned(N-1 downto 0);
  signal tmp     : unsigned(N downto 0);
  signal cin_u   : unsigned(N downto 0);
begin
  au    <= unsigned(A);
  bu    <= unsigned(B);

  -- Un seul driver pour Cin étendu : 0...0 ou 0...01
  cin_u <= (others => '0') when Cin='0'
           else (N downto 1 => '0') & '1';

  tmp  <= ('0' & au) + ('0' & bu) + cin_u;
  Sum  <= std_logic_vector(tmp(N-1 downto 0));
  Cout <= tmp(N);
end architecture;
