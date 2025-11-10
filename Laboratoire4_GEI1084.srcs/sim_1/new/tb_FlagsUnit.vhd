----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/05/2025 09:37:43 PM
-- Design Name: 
-- Module Name: tb_FlagsUnit - Behavioral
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

entity tb_FlagsUnit is
end;

architecture sim of tb_FlagsUnit is
  -- Horloge & signaux du DUT
  signal clk      : std_logic := '0';
  signal reset    : std_logic := '0';  -- actif haut (asynchrone)
  signal ALUFlags : std_logic_vector(3 downto 0) := (others => '0'); -- N Z C V
  signal FlagW    : std_logic_vector(1 downto 0) := (others => '0'); -- [1]=NZ, [0]=CV
  signal CondEx   : std_logic := '0';
  signal FlagsOut : std_logic_vector(3 downto 0);

  constant T : time := 10 ns;  -- période d'horloge (100 MHz)
begin
  ---------------------------------------------------------------------------
  -- Génération d'horloge
  ---------------------------------------------------------------------------
  clk <= not clk after T/2;

  ---------------------------------------------------------------------------
  -- Design Under Test
  ---------------------------------------------------------------------------
  UUT: entity work.FlagsUnit
    port map(
      clk      => clk,
      reset    => reset,
      ALUFlags => ALUFlags,
      FlagW    => FlagW,
      CondEx   => CondEx,
      FlagsOut => FlagsOut
    );

  ---------------------------------------------------------------------------
  -- Stimuli
  ---------------------------------------------------------------------------
  stim : process
  begin
    -- RESET asynchrone -> FlagsOut = 0000 immédiatement
    reset <= '1';
    wait for 2 ns;  -- petit délai pour voir l'effet du reset asynchrone
    assert FlagsOut = "0000" report "Reset KO (attendu 0000)" severity error;
    reset <= '0';

    -- Ecriture NZ seule (FlagW="10"), CondEx=1
    CondEx   <= '1';
    ALUFlags <= "1000";  -- N=1, Z=0, C=0, V=0
    FlagW    <= "10";    -- write NZ
    wait until rising_edge(clk);
    assert FlagsOut = "1000" report "Ecriture NZ KO (attendu 1000)" severity error;

    -- Ecriture CV seule (FlagW="01"), NZ doit rester, CV se met à jour
    ALUFlags <= "0011";  -- C=1, V=1
    FlagW    <= "01";    -- write CV
    wait until rising_edge(clk);
    assert FlagsOut = "1011" report "Ecriture CV KO (attendu 1011)" severity error;

    -- CondEx=0 -> aucune écriture même si FlagW="11" et ALUFlags changent
    CondEx   <= '0';
    ALUFlags <= "0101";
    FlagW    <= "11";
    wait until rising_edge(clk);
    assert FlagsOut = "1011" report "Gating CondEx KO (attendu 1011 inchangé)" severity error;

    -- >>> Étape ajoutée : CondEx repasse à '1' -> on écrit les 4 bits (NZ+CV)
    CondEx <= '1';
    wait until rising_edge(clk);
    assert FlagsOut = "0101" report "Ecriture NZ+CV KO (attendu 0101)" severity error;

    -- Optionnel : re-test reset
    reset <= '1'; wait for 2 ns; reset <= '0';
    assert FlagsOut = "0000" report "Reset final KO (attendu 0000)" severity error;

    wait; -- fin de la simu
  end process;
end architecture;
