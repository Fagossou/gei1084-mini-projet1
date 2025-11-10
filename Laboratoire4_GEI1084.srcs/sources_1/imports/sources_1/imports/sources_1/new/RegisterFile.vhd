----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/10/2025 02:41:51 AM
-- Design Name: 
-- Module Name: RegisterFile - Behavioral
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
-- Nom et prenoms: AGOSSOU Fulbert
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile is
  port (
    CLK      : in  STD_LOGIC;                   -- horloge
    RegWrite : in  STD_LOGIC;                   -- autorisation d'écriture (synchrone)
    RA1      : in  STD_LOGIC_VECTOR(3 downto 0);-- adresse lecture 1
    RA2      : in  STD_LOGIC_VECTOR(3 downto 0);-- adresse lecture 2
    A3       : in  STD_LOGIC_VECTOR(3 downto 0);-- adresse écriture
    WD3      : in  STD_LOGIC_VECTOR(31 downto 0);-- donnée à écrire
    R15      : in  STD_LOGIC_VECTOR(31 downto 0);-- non utilisé dans l'exo 1 (réservé PC)
    RD1      : out STD_LOGIC_VECTOR(31 downto 0);-- donnée lue 1 (asynchrone)
    RD2      : out STD_LOGIC_VECTOR(31 downto 0) -- donnée lue 2 (asynchrone)
  );
end entity;

architecture rtl of RegisterFile is
  -- Tableau de 16 registres 32 bits, initialisés à 0 à la génération
  type reg_array is array (15 downto 0) of STD_LOGIC_VECTOR(31 downto 0);
  signal regs : reg_array := (others => (others => '0'));
begin
  -----------------------------------------------------------------------------
  -- LECTURES ASYNCHRONES :
  --   RD1/RD2 reflètent immédiatement (combinatoire) le contenu adressé par RA1/RA2.
  --   Dans les TB, prévoir un petit "wait for 1 ns" après changement d'adresse.
  -----------------------------------------------------------------------------
  RD1 <= regs(to_integer(unsigned(RA1)));
  RD2 <= regs(to_integer(unsigned(RA2)));

  -----------------------------------------------------------------------------
  -- ÉCRITURE SYNCHRONE :
  --   Si RegWrite='1' au front montant, WD3 est écrit à l'adresse A3.
  --   Cas "read-during-write" (même adresse) respecté par la nature sync/async :
  --     * avant front : la lecture lit l'ancienne valeur,
  --     * après front : la lecture voit la nouvelle valeur.
  -----------------------------------------------------------------------------
  process(CLK)
  begin
    if rising_edge(CLK) then
      if RegWrite = '1' then
        regs(to_integer(unsigned(A3))) <= WD3;
      end if;
    end if;
  end process;

  -- Note : R15 est passé en entrée pour compatibilité avec les étapes suivantes
  -- (ex. injection du PC dans la banque), mais n'est pas utilisé ici.
end architecture;

