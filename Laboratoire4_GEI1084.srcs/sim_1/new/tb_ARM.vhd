----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11/08/2025 09:19:34 PM
-- Design Name: 
-- Module Name: tb_ARM - Behavioral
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


----------------------------------------------------------------------------------
-- Company:
-- Engineer:
--
-- Create Date: 11/xx/2025
-- Design Name:
-- Module Name: tb_ARM - sim
-- Project Name:
-- Target Devices:
-- Tool Versions:
-- Description:
--   Testbench de validation du coeur ARM complet (devoir 4).
--   - Horloge 10 ns
--   - Reset asynchrone à '1' pendant 2 ns pour remettre PC et flags à 0
--   - On laisse ensuite l'ARM exécuter le programme de la mémoire d'instruction
--
-- Dependencies:
--   CPU_Core, InstructionMemory32, Datapath, etc.
--
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ARM is
end entity;

architecture sim of tb_ARM is
  signal clk   : std_logic := '0';
  signal reset : std_logic := '0';

  signal N, Z, C, V : std_logic;
  signal WBOut      : std_logic_vector(31 downto 0);

  constant T : time := 10 ns;   -- période d'horloge
begin
  ---------------------------------------------------------------------------
  -- Génération d'horloge : 100 MHz (T = 10 ns)
  ---------------------------------------------------------------------------
  clk <= not clk after T/2;

  ---------------------------------------------------------------------------
  -- UUT : coeur ARM complet (CPU_Core)
  ---------------------------------------------------------------------------
  UUT : entity work.CPU_Core
    port map (
      CLK   => clk,
      RESET => reset,
      N     => N,
      Z     => Z,
      C     => C,
      V     => V,
      WBOut => WBOut
    );

  ---------------------------------------------------------------------------
  -- Stimuli :
  --   * reset asynchrone à '1' pendant 2 ns (PC = 0, flags = 0)
  --   * puis reset à '0' et on laisse l'ARM tourner
  ---------------------------------------------------------------------------
  stim : process
  begin
    reset <= '1';
    wait for 2 ns;
    reset <= '0';

    -- Durée de simulation suffisamment longue pour exécuter tout le programme
    wait for 1 us;
    wait; -- fin du testbench
  end process;
end architecture;

