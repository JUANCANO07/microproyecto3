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
      when "000" => res_int <= std_logic_vector(unsigned(operand_a) + unsigned(operand_b)); 
      when "001" => res_int <= std_logic_vector(unsigned(operand_a) - unsigned(operand_b)); 
      when "010" => res_int <= operand_a and operand_b; 
      when "011" => res_int <= operand_a or operand_b;  
      when "100" => res_int <= not operand_a;           
      when others => res_int <= (others => '0');       
    end case;
  end process;

  result <= res_int;                                   
  zero   <= '1' when res_int = x"00" else '0';         
end architecture behave;
