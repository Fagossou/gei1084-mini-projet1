----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/09/2025 08:27:01 PM
-- Design Name: 
-- Module Name: ALU32_Flags - Behavioral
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

entity ALU32_Flags is
  port (
    A, B        : in  STD_LOGIC_VECTOR(31 downto 0);
    ALUControl  : in  STD_LOGIC_VECTOR(1 downto 0); -- 00 ADD, 01 SUB, 10 AND, 11 OR
    Result      : out STD_LOGIC_VECTOR(31 downto 0);
    N, Z, C, V  : out STD_LOGIC                      -- Negative, Zero, Carry, Overflow
  );
end entity;

architecture structural of ALU32_Flags is
  constant Nbits : integer := 32;

  -- Sous-résultats
  signal and_r, or_r, sum_r : STD_LOGIC_VECTOR(Nbits-1 downto 0);
  signal cout_r             : STD_LOGIC;

  -- Contrôle ADD/SUB
  signal do_sub    : STD_LOGIC;  -- '1' si SUB (ALUControl="01")
  signal b_for_add : STD_LOGIC_VECTOR(Nbits-1 downto 0); -- B ou ~B

  -- Résultat interne (pour éviter de lire un port OUT)
  signal result_i  : STD_LOGIC_VECTOR(Nbits-1 downto 0);

  -- Pour overflow signé
  signal b_eff31   : STD_LOGIC;
begin
  ----------------------------------------------------------------
  -- Blocs logiques (comportementaux)
  ----------------------------------------------------------------
  and_r <= A and B;
  or_r  <= A or  B;

  -- Mapping livre : 00 ADD, 01 SUB, 10 AND, 11 OR
  do_sub    <= '1' when ALUControl = "01" else '0';
  b_for_add <= B xor (Nbits-1 downto 0 => do_sub); -- ~B si SUB, B sinon

  -- Additionneur (commun à ADD/SUB)
  ADDER: entity work.AdderN
    generic map ( N => Nbits )
    port map (
      A    => A,
      B    => b_for_add,
      Cin  => do_sub,                 -- A + ~B + 1 si SUB
      Sum  => sum_r,
      Cout => cout_r
    );

  -- Mux final vers un signal interne
  with ALUControl select
    result_i <= sum_r when "00",   -- ADD
                sum_r when "01",   -- SUB
                and_r when "10",   -- AND
                or_r  when others; -- OR

  -- Recopie vers le port
  Result <= result_i;

  ----------------------------------------------------------------
  -- FLAGS (figure 5.17)
  ----------------------------------------------------------------
  -- Negative = bit de signe du résultat
  N <= result_i(31);

  -- Zero = 1 si résultat nul (évite "= (others=>'0')" non portable)
  Z <= '1' when unsigned(result_i) = 0 else '0';

  -- Carry = carry-out de l'additionneur, valable seulement pour ADD/SUB
  C <= cout_r when ALUControl(1) = '0' else '0';

  -- Overflow signé (ADD/SUB uniquement) :
  -- overflow si A31 et B_eff31 ont même signe et Sum31 est de signe différent
  b_eff31 <= b_for_add(31);
  V <= ( (A(31) and b_eff31 and (not sum_r(31))) or
         ((not A(31)) and (not b_eff31) and sum_r(31)) )
       when ALUControl(1) = '0' else '0';
end architecture;

