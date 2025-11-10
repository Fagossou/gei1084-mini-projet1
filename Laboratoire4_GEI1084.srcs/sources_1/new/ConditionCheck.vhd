----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/06/2025 01:37:13 AM
-- Design Name: 
-- Module Name: ConditionCheck - Behavioral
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

-- Flags = N Z C V (3..0)
-- Cond   = instruction(31 downto 28)
entity ConditionCheck is
  port(
    Cond   : in  STD_LOGIC_VECTOR(3 downto 0); -- 31..28
    Flags  : in  STD_LOGIC_VECTOR(3 downto 0); -- N Z C V
    CondEx : out STD_LOGIC                      -- 1 si la condition est vraie
  );
end;

architecture rtl of ConditionCheck is
  alias N : STD_LOGIC is Flags(3);
  alias Z : STD_LOGIC is Flags(2);
  alias C : STD_LOGIC is Flags(1);
  alias V : STD_LOGIC is Flags(0);
begin
  process(Cond, N, Z, C, V)
    variable xnorNV : STD_LOGIC; -- N XNOR V  (N == V)
    variable xorNV  : STD_LOGIC; -- N XOR  V  (N != V)
  begin
    xnorNV := not (N xor V);
    xorNV  := (N xor V);

    case Cond is
      when "0000" => CondEx <= Z;                              -- EQ
      when "0001" => CondEx <= not Z;                          -- NE
      when "0010" => CondEx <= C;                              -- CS/HS
      when "0011" => CondEx <= not C;                          -- CC/LO
      when "0100" => CondEx <= N;                              -- MI
      when "0101" => CondEx <= not N;                          -- PL
      when "0110" => CondEx <= V;                              -- VS
      when "0111" => CondEx <= not V;                          -- VC
      when "1000" => CondEx <= (C and (not Z));                -- HI
      when "1001" => CondEx <= (Z or (not C));                 -- LS
      when "1010" => CondEx <= xnorNV;                         -- GE (N==V)
      when "1011" => CondEx <= xorNV;                          -- LT (N!=V)
      when "1100" => CondEx <= ((not Z) and xnorNV);           -- GT (Z=0 & N==V)
      when "1101" => CondEx <= (Z or xorNV);                   -- LE (Z=1 or N!=V)
      when "1110" => CondEx <= '1';                            -- AL (toujours)
      when others => CondEx <= '0';                            -- NV / réservé
    end case;
  end process;
end;
