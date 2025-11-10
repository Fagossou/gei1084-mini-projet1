----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/05/2025 09:30:49 PM
-- Design Name: 
-- Module Name: FlagsUnit - Behavioral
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

entity FlagsUnit is
  port(
    clk       : in  STD_LOGIC;
    reset     : in  STD_LOGIC;                       -- reset async global
    ALUFlags  : in  STD_LOGIC_VECTOR(3 downto 0);    -- N Z C V
    FlagW     : in  STD_LOGIC_VECTOR(1 downto 0);    -- [1]=NZ, [0]=CV (du décodeur)
    CondEx    : in  STD_LOGIC;                       -- condition vraie ?
    FlagsOut  : out STD_LOGIC_VECTOR(3 downto 0)     -- N Z C V stockés
  );
end;

architecture rtl of FlagsUnit is
  signal enNZ, enCV : STD_LOGIC;
  signal NZ, CV     : STD_LOGIC_VECTOR(1 downto 0);
begin
  -- Gating de l'activation d'écriture par la condition d'exécution
  enNZ <= FlagW(1) and CondEx;
  enCV <= FlagW(0) and CondEx;

  -- Registre NZ (bits 3:2)
  u_regNZ: entity work.reg_en_async
    generic map (N => 2)
    port map (
      clk   => clk,
      reset => reset,
      en    => enNZ,
      d     => ALUFlags(3 downto 2),
      q     => NZ
    );

  -- Registre CV (bits 1:0)
  u_regCV: entity work.reg_en_async
    generic map (N => 2)
    port map (
      clk   => clk,
      reset => reset,
      en    => enCV,
      d     => ALUFlags(1 downto 0),
      q     => CV
    );

  FlagsOut <= NZ & CV;  -- N Z C V
end;