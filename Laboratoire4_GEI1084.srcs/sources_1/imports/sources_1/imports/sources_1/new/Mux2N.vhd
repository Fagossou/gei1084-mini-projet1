----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/10/2025 05:12:18 AM
-- Design Name: 
-- Module Name: Mux2N - Behavioral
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

entity Mux2N is
  generic ( N : positive := 32 );
  port (
    D0  : in  STD_LOGIC_VECTOR(N-1 downto 0);
    D1  : in  STD_LOGIC_VECTOR(N-1 downto 0);
    Sel : in  STD_LOGIC;
    Y   : out STD_LOGIC_VECTOR(N-1 downto 0)
  );
end entity;

architecture rtl of Mux2N is
begin
  Y <= D1 when Sel = '1' else D0;
end architecture;

