
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu is
    port (
        operand_a : in std_logic_vector(7 downto 0);
        operand_b : in std_logic_vector(7 downto 0);
        opcode    : in std_logic_vector(2 downto 0);
        result    : out std_logic_vector(7 downto 0);
        zero      : out std_logic
    );
end entity alu;

architecture behave of alu is
    signal a_uns, b_uns, res_uns : unsigned(7 downto 0);
begin
    a_uns <= unsigned(operand_a);
    b_uns <= unsigned(operand_b);

    process(a_uns, b_uns, opcode)
    begin
        case opcode is
            when "000" => res_uns <= a_uns + b_uns;
            when "001" => res_uns <= a_uns - b_uns;
            when "010" => res_uns <= a_uns and b_uns;
            when "011" => res_uns <= a_uns or b_uns;
            when "100" => res_uns <= a_uns xor b_uns;
            when "101" => res_uns <= not a_uns;
            when "110" => res_uns <= a_uns + 1;
            when "111" => res_uns <= a_uns - 1;
            when others => res_uns <= (others => '0');
        end case;
    end process;

    result <= std_logic_vector(res_uns);
    zero <= '1' when res_uns = 0 else '0';
end architecture behave;
