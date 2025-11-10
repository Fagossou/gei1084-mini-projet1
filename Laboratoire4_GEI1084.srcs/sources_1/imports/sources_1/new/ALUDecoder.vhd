----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 10/16/2025 12:56:38 PM
-- Design Name: 
-- Module Name: ALUDecoder - Behavioral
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


-- ============================================================================
--  ALUDecoder.vhd
--  Auteur : (votre nom)  |  Cours GEI1084
--  Objet  : Décodeur d'ALU (Exercice 2, Lab Décodage)
--           Entrées : ALUOp (0 = pas Data-Processing), Funct(5:0)
--           Sorties : ALUControl(1:0) -> {00:ADD, 01:SUB, 10:AND, 11:ORR}
--                     FlagW(1:0)     -> 00:aucune MAJ, 11:NZCV (ADD/SUB), 10:NZ (logiques)
--  Réf. tableau 2 :
--      - ALUOp=0 : Not DP  -> ALUControl="00", FlagW="00"
--      - ALUOp=1 :
--          cmd=0100 (ADD)  -> ALUControl="00", FlagW = S? "11" : "00"
--          cmd=0010 (SUB)  -> ALUControl="01", FlagW = S? "11" : "00"
--          cmd=0000 (AND)  -> ALUControl="10", FlagW = S? "10" : "00"
--          cmd=1100 (ORR)  -> ALUControl="11", FlagW = S? "10" : "00"
--  Remarque : Funct(4:1)=cmd, Funct(0)=S.
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALUDecoder is
  port (
    ALUOp      : in  STD_LOGIC;
    Funct      : in  STD_LOGIC_VECTOR(5 downto 0); -- [4:1]=cmd, [0]=S
    ALUControl : out STD_LOGIC_VECTOR(1 downto 0);
    FlagW      : out STD_LOGIC_VECTOR(1 downto 0)
  );
end entity;

architecture rtl of ALUDecoder is
  signal cmd : STD_LOGIC_VECTOR(3 downto 0);
  signal S   : STD_LOGIC;
begin
  cmd <= Funct(4 downto 1);
  S   <= Funct(0);

  process(ALUOp, cmd, S)
  begin
    -- Défauts (Not DP et cas non listés)
    ALUControl <= "00";
    FlagW      <= "00";

    if ALUOp = '1' then
      case cmd is
        when "0100" =>  -- ADD
          ALUControl <= "00";
          if S = '1' then FlagW <= "11"; else FlagW <= "00"; end if;

        when "0010" =>  -- SUB
          ALUControl <= "01";
          if S = '1' then FlagW <= "11"; else FlagW <= "00"; end if;

        when "0000" =>  -- AND
          ALUControl <= "10";
          if S = '1' then FlagW <= "10"; else FlagW <= "00"; end if;

        when "1100" =>  -- ORR
          ALUControl <= "11";
          if S = '1' then FlagW <= "10"; else FlagW <= "00"; end if;

        when others =>
          -- déjà couvert par les valeurs par défaut
          null;
      end case;
    end if;
  end process;
end architecture;
