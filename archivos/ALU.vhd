-- MODULO: ALU
-- ENTRADAS:
-- operand_a : Primer operando de 8 bits.
-- operand_b : Segundo operando de 8 bits.
-- opcode    : Codigo de operacion de 3 bits.
-- SALIDAS:
-- result    : Resultado de la operacion de 8 bits.
-- zero      : Bandera que indica si el resultado es cero.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
  port (
    operand_a : in  std_logic_vector(7 downto 0);
    operand_b : in  std_logic_vector(7 downto 0);
    opcode    : in  std_logic_vector(2 downto 0);
    result    : out std_logic_vector(7 downto 0);
    zero      : out std_logic
  );
end entity alu;

architecture behave of alu is
  signal res_int : std_logic_vector(7 downto 0);
begin
  process(operand_a, operand_b, opcode)
  begin
    case opcode is
      when "000" => res_int <= std_logic_vector(unsigned(operand_a) + unsigned(operand_b)); -- 000: Suma de operandos interpretados como valores sin signo.
      when "001" => res_int <= std_logic_vector(unsigned(operand_a) - unsigned(operand_b)); -- 001: Resta de operandos interpretados como valores sin signo.
      when "010" => res_int <= operand_a and operand_b; -- 010: AND bit a bit.
      when "011" => res_int <= operand_a or operand_b; -- 011: OR bit a bit.
      when "100" => res_int <= not operand_a; -- 100: NOT del primer operando.
      when others => res_int <= (others => '0');
    end case;
  end process;

  result <= res_int;
  zero   <= '1' when res_int = x"00" else '0'; -- Activa la bandera cuando todos los bits del resultado son cero.
end architecture behave;
