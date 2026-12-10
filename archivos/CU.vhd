library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

-- ENTIDAD DE LA UNIDAD DE CONTROL
entity CU is
  port (
    clk     : in  std_logic;                    
    rst     : in  std_logic;                    
    opcode  : in  std_logic_vector(7 downto 0); -- Instrucción completa desde el IR (MODIFICADO: el opcode son los 4 bits bajos)
    z       : in  std_logic;                    -- '1' si el registro Ra (dout1) vale 0; lo usa JZ
    pc_inc  : out std_logic;                    -- Incrementa el Program Counter
    pc_load : out std_logic;                    -- Carga un salto en el Program Counter
    ir_en   : out std_logic;                    -- Habilita el IR
    addr_en : out std_logic;                    -- Captura el byte operando (dirección o dato inmediato) en addr_reg
    reg_wen : out std_logic;                    -- Escritura en el banco de registros
    reg_src : out std_logic_vector(1 downto 0); -- MODIFICADO: origen del dato: 00 ALU, 01 memoria/E-S, 10 inmediato
    ram_wen : out std_logic;                    -- Escritura en RAM / puerto de salida
    alu_op  : out std_logic_vector(2 downto 0)  -- Operación de la ALU
  );
end entity CU;

architecture rtl of CU is
  -- ESTADOS DE LA FSM (sin cambios: JZ y LDI reutilizan FETCH_ADDR, porque ambos traen un byte operando)
  type state_type is (FETCH, DECODE, FETCH_ADDR, EXECUTE);
  signal state, next_state : state_type;

  -- formato [Ra:2][Rb:2][opcode:4]. Los opcodes originales conservan su valor numérico (con Ra=Rb=R0
  -- knstrucciones originales x"01", x"02", x"08"... siguen siendo las mismas bytes).
  constant OPC_AND : std_logic_vector(3 downto 0) := x"0";
  constant OPC_LD  : std_logic_vector(3 downto 0) := x"1";
  constant OPC_ST  : std_logic_vector(3 downto 0) := x"2";
  constant OPC_ADD : std_logic_vector(3 downto 0) := x"3";
  constant OPC_SUB : std_logic_vector(3 downto 0) := x"4";
  constant OPC_OR  : std_logic_vector(3 downto 0) := x"6";
  constant OPC_NOT : std_logic_vector(3 downto 0) := x"7";
  constant OPC_JMP : std_logic_vector(3 downto 0) := x"8";
  constant OPC_JZ  : std_logic_vector(3 downto 0) := x"9"; -- salta si Ra = 0
  constant OPC_LDI : std_logic_vector(3 downto 0) := x"A"; -- Ra <- byte inmediato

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

  process(state, op, z)
  begin
    -- VALORES POR DEFECTO (evita latches)
    pc_inc     <= '0';
    pc_load    <= '0';
    ir_en      <= '0';
    addr_en    <= '0';
    reg_wen    <= '0';
    reg_src    <= "00";
    ram_wen    <= '0';
    alu_op     <= "000";
    next_state <= FETCH;

    case state is
      when FETCH => -- Lee la instrucción de la ROM
        ir_en      <= '1';
        pc_inc     <= '1';
        next_state <= DECODE;

      when DECODE => --  JZ y LDI también necesitan leer su operando
        if op = OPC_LD or op = OPC_ST or op = OPC_JMP or op = OPC_JZ or op = OPC_LDI then
          next_state <= FETCH_ADDR;
        else
          next_state <= EXECUTE;
        end if;

      when FETCH_ADDR => -- Captura el byte siguiente (dirección o dato inmediato)
        addr_en    <= '1';
        pc_inc     <= '1';
        next_state <= EXECUTE;

      when EXECUTE =>
        case op is
          when OPC_LD =>
            reg_wen <= '1';
            reg_src <= "01"; -- memoria / puertos
            next_state <= FETCH;
          when OPC_ST =>
            ram_wen <= '1';
            next_state <= FETCH;
          when OPC_ADD =>
            alu_op  <= "000"; reg_wen <= '1'; reg_src <= "00";
            next_state <= FETCH;
          when OPC_SUB =>
            alu_op  <= "001"; reg_wen <= '1'; reg_src <= "00";
            next_state <= FETCH;
          when OPC_AND =>
            alu_op  <= "010"; reg_wen <= '1'; reg_src <= "00";
            next_state <= FETCH;
          when OPC_OR =>
            alu_op  <= "011"; reg_wen <= '1'; reg_src <= "00";
            next_state <= FETCH;
          when OPC_NOT =>
            alu_op  <= "100"; reg_wen <= '1'; reg_src <= "00";
            next_state <= FETCH;
          when OPC_JMP =>
            pc_load <= '1';
            next_state <= FETCH;
          when OPC_JZ => -- salto condicional; usa el valor ACTUAL del registro Ra (no una bandera vieja)
            if z = '1' then
              pc_load <= '1';
            end if;
            next_state <= FETCH;
          when OPC_LDI => --  carga inmediata
            reg_wen <= '1';
            reg_src <= "10"; -- dato inmediato capturado en addr_reg
            next_state <= FETCH;
          when others =>
            next_state <= FETCH;
        end case;
    end case;
  end process;
end architecture rtl;
