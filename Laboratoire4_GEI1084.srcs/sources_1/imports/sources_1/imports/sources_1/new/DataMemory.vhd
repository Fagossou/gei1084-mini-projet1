----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/10/2025 03:06:58 AM
-- Design Name: 
-- Module Name: DataMemory - Behavioral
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


-- ============================================================================
--  Module : DataMemory
--  Rôle   : Mémoire 64 x 32 bits (RAM)
--           - Lecture ASYNCHRONE : RD reflète en continu mem[A(5:0)]
--           - Écriture SYNCHRONE : si WE='1' au front ? de CLK, alors mem[A(5:0)] := WD
--  Interface :
--    * CLK  : horloge
--    * WE   : MemWrite (validation écriture)
--    * A    : adresse 32 bits (SEULEMENT A(5 downto 0) utilisé ? 64 entrées)
--    * WD   : Write Data (32 bits)
--    * RD   : Read  Data (32 bits, combinatoire)
--  Comportement "lecture pendant écriture" (même adresse) :
--    - Avant le front : RD renvoie l'ANCIEN contenu
--    - Après  le front : RD renvoie le NOUVEAU contenu
--  Initialisation :
--    - Tous les mots sont initialisés à 0 à l'élaboration (utile pour les tests)
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataMemory is
  port (
    CLK : in  STD_LOGIC;
    WE  : in  STD_LOGIC;                       -- MemWrite (validation écriture)
    A   : in  STD_LOGIC_VECTOR(31 downto 0);   -- adresse (on utilise A(5 downto 0) pour 64 mots)
    WD  : in  STD_LOGIC_VECTOR(31 downto 0);   -- Write Data
    RD  : out STD_LOGIC_VECTOR(31 downto 0)    -- Read Data (asynchrone)
  );
end entity;

architecture rtl of DataMemory is
  -- Banque de 64 mots 32 bits, initialisés à 0
  type ram_t is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);
  signal mem : ram_t := (others => (others => '0'));

  -- Index d'adresse calculé à partir des 6 LSB seulement
  signal ai : integer range 0 to 63;
begin
  -- Décodage d'adresse : ignorer les bits [31:6], ne garder que [5:0]
  ai <= to_integer(unsigned(A(5 downto 0)));

  -- LECTURE ASYNCHRONE : la sortie reflète en continu la case adressée
  RD <= mem(ai);

  -- ÉCRITURE SYNCHRONE : copie WD dans mem[ai] au front ? si WE='1'
  process(CLK)
  begin
    if rising_edge(CLK) then
      if WE = '1' then
        mem(ai) <= WD;
      end if;
    end if;
  end process;
end architecture;
