
library ieee;
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 
-- ENTIDAD DE LA UNIDAD DE CONTROL
entity CU is
  port (
    clk     : in  std_logic;                   
    rst     : in  std_logic;                    
    reg_src : out std_logic_vector(1 downto 0); 
    ram_wen : out std_logic;                    
    alu_op  : out std_logic_vector(2 downto 0) 
  );
end entity CU;
architecture rtl of CU is
 
  type state_type is (FETCH, DECODE, FETCH_ADDR, EXECUTE);
  signal state, next_state : state_type;

  constant OPC_AND : std_logic_vector(3 downto 0) := x"0";
  constant OPC_LD  : std_logic_vector(3 downto 0) := x"1";
  constant OPC_ST  : std_logic_vector(3 downto 0) := x"2";
  constant OPC_ADD : std_logic_vector(3 downto 0) := x"3";
  constant OPC_SUB : std_logic_vector(3 downto 0) := x"4";
  constant OPC_OR  : std_logic_vector(3 downto 0) := x"6";
  constant OPC_NOT : std_logic_vector(3 downto 0) := x"7";
  constant OPC_JMP : std_logic_vector(3 downto 0) := x"8";
  constant OPC_JZ  : std_logic_vector(3 downto 0) := x"9"; 
  constant OPC_LDI : std_logic_vector(3 downto 0) := x"A"; 
signal op : std_logic_vector(3 downto 0);
begin
  op <= opcode(3 downto 0); -- Campo de operación del IR

  process(clk, rst)
  begin
    if rst = '1' then
      state <= FETCH;
    elsif rising_edge(clk) then
      state <= next_state;
    end if;
  end process;

    
    PROCESS (current_state, opcode)
    BEGIN
        -- Valores por defecto en cada ciclo para evitar latches
         pc_inc <= '0'; pc_load <= '0'; ir_load <= '0'; addr_en <= '0';
        reg_we <= '0'; ram_we <= '0'; mux_reg_src <= '0';
        alu_sel <= "000"; next_state <= FETCH;

        CASE current_state IS
                -- 1. Búsqueda de instrucción (Fetch)
            WHEN S_FETCH =>
                ir_load <= '1';
                pc_inc <= '1';
                next_state <= S_DECODE;

                -- 2. Decodificación del OpCode (Decode)
            WHEN S_DECODE =>
                CASE opcode IS
                    WHEN "0001" | "0010" | "0011" | "0100" | "0101" =>
                        next_state <= S_EXEC_ALU;
                    WHEN "0110" =>
                        next_state <= S_EXEC_LOAD;
                    WHEN "0111" =>
                        next_state <= S_EXEC_STORE;
                    WHEN "1000" =>
                        next_state <= S_EXEC_JUMP;
                    WHEN OTHERS =>
                        next_state <= S_EXEC_NOP;
                END CASE;

                -- 3A. Ejecución de operación aritmético-lógica
            WHEN S_EXEC_ALU =>
                reg_we <= '1';
                mux_reg_src <= '0';
                CASE opcode IS
                    WHEN "0001" => alu_sel <= "000"; -- ADD
                    WHEN "0010" => alu_sel <= "001"; -- SUB
                    WHEN "0011" => alu_sel <= "010"; -- AND
                    WHEN "0100" => alu_sel <= "011"; -- OR
                    WHEN "0101" => alu_sel <= "110"; -- INC
                    WHEN OTHERS => alu_sel <= "000";
                END CASE;
                next_state <= S_FETCH;

   