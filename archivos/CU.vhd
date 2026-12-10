
library ieee;
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 
-- ENTIDAD DE LA UNIDAD DE CONTROL
entity CU is
  port (
    clk     : in  std_logic;                    
    rst     : in  std_logic;                    
    opcode  : in  std_logic_vector(7 downto 0); -- Instrucción completa desde el IR (MODIFICADO: el opcode son los 4 bits bajos)
    z       : in  std_logic;                    -- MODIFICADO: '1' si el registro Ra (dout1) vale 0; lo usa JZ
    pc_inc  : out std_logic;                    -- Incrementa el Program Counter
    pc_load : out std_logic;                    -- Carga un salto en el Program Counter
    ir_en   : out std_logic;                    -- Habilita el IR
    addr_en : out std_logic;                    -- Captura el byte operando (dirección o dato inmediato) en addr_reg
    reg_wen : out std_logic;                    -- Escritura en el banco de registros
    reg_src : out std_logic_vector(1 downto 0); -- MODIFICADO: origen del dato: 00 ALU, 01 memoria/E-S, 10 inmediato
    ram_wen : out std_logic;                    -- Escritura en RAM / puerto de salida
    alu_op  : out std_logic_vector(2 downto 0)  -- Operación de la ALU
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

    
   

   