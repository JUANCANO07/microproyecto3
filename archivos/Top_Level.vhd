library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity Top_Level is 
  generic (
    PERIODO_CICLOS : positive := 50_000_000 
  );
  port (
    clk            : in  std_logic; 
    rst_n          : in  std_logic; 
    switches       : in  std_logic_vector(2 downto 0); -- (2) modo, (1) luz, (0) ventilación
    led_out        : out std_logic; -- Salida de iluminación
    ventilador_out : out std_logic; -- Salida de ventilación
    
    debug_pc       : out std_logic_vector(7 downto 0); -- M
 observación del PC
    debug_ir       : out std_logic_vector(7 downto 0); -- observación del IR
    debug_alu_res  : out std_logic_vector(7 downto 0); -- resultado de la ALU
    debug_zero     : out std_logic                      --  bandera Zero de la ALU
  );
end entity Top_Level;

architecture behave of Top_Level is

  component PC
    port (
      clk     : in  std_logic;
      rst     : in  std_logic;
      pc_inc  : in  std_logic;
      pc_load : in  std_logic;
      data_in : in  std_logic_vector(7 downto 0);
      pc_out  : out std_logic_vector(7 downto 0)
    );
  end component;

  component IR
    port (
      clk  : in  std_logic;
      rst  : in  std_logic;
      en   : in  std_logic;
      din  : in  std_logic_vector(7 downto 0);
      dout : out std_logic_vector(7 downto 0)
    );
  end component;

  component rom
    port (
      addr : in  std_logic_vector(7 downto 0);
      dout : out std_logic_vector(7 downto 0)
    );
  end component;
component ram
    port (
      clk  : in  std_logic;
      rst  : in  std_logic;
      addr : in  std_logic_vector(7 downto 0);
      din  : in  std_logic_vector(7 downto 0);
      wen  : in  std_logic;
      dout : out std_logic_vector(7 downto 0)
    );
  end component;

  component Registry
    port (
      clk     : in  std_logic;
      rst     : in  std_logic;
      addr_w  : in  std_logic_vector(1 downto 0);
      addr_r1 : in  std_logic_vector(1 downto 0);
      addr_r2 : in  std_logic_vector(1 downto 0);
      din     : in  std_logic_vector(7 downto 0);
      wen     : in  std_logic;
      dout1   : out std_logic_vector(7 downto 0);
      dout2   : out std_logic_vector(7 downto 0)
    );
  end component;

  component alu
    port (
      operand_a : in  std_logic_vector(7 downto 0);
      operand_b : in  std_logic_vector(7 downto 0);
      opcode    : in  std_logic_vector(2 downto 0);
      result    : out std_logic_vector(7 downto 0);
      zero      : out std_logic -- MODIFICADO
    );
  end component;

  component CU
    port (
      clk     : in  std_logic;
      rst     : in  std_logic;
      opcode  : in  std_logic_vector(7 downto 0);
      z       : in  std_logic; -- MODIFICADO
      pc_inc  : out std_logic;
      pc_load : out std_logic;
      ir_en   : out std_logic;
      addr_en : out std_logic;
      reg_wen : out std_logic;
      reg_src : out std_logic_vector(1 downto 0); -- MODIFICADO
      ram_wen : out std_logic;
      alu_op  : out std_logic_vector(2 downto 0)
    );
  end component;
signal rst_reg     : std_logic_vector(3 downto 0) := (others => '1'); -- Registro de desplazamiento para el reset de encendido
  signal rst_interno : std_logic; -- Reset filtrado y estable para uso interno
  signal pc_out       : std_logic_vector(7 downto 0);
  signal ir_out       : std_logic_vector(7 downto 0);
  signal addr_reg     : std_logic_vector(7 downto 0); -- Registro intermedio: dirección o dato inmediato leído de la ROM
  signal rom_data     : std_logic_vector(7 downto 0);
  signal ram_data_out : std_logic_vector(7 downto 0);
  signal ram_addr     : std_logic_vector(7 downto 0);
  signal ram_data_in  : std_logic_vector(7 downto 0);
  signal reg_out1     : std_logic_vector(7 downto 0);
  signal reg_out2     : std_logic_vector(7 downto 0);
  signal reg_din      : std_logic_vector(7 downto 0);
  signal alu_result   : std_logic_vector(7 downto 0);
  signal alu_zero     : std_logic; --  Zero de la ALU (solo debug)
  signal bank_addr_w  : std_logic_vector(1 downto 0);
  signal bank_addr_r1 : std_logic_vector(1 downto 0);

  signal pc_inc  : std_logic;
  signal pc_load : std_logic;
  signal ir_en   : std_logic;
  signal addr_en : std_logic;
  signal reg_wen : std_logic;
  signal reg_src : std_logic_vector(1 downto 0); -- 2 bits
  signal ram_wen : std_logic;
  signal alu_op  : std_logic_vector(2 downto 0);

  constant ADDR_ENTRADA : std_logic_vector(7 downto 0) := x"FF"; 
  constant ADDR_SALIDA  : std_logic_vector(7 downto 0) := x"FE"; 
  constant ADDR_TEMP    : std_logic_vector(7 downto 0) := x"FD"; --  estado del temporizador

  signal entrada_data : std_logic_vector(7 downto 0);
  signal salida_reg   : std_logic_vector(7 downto 0);
  signal mem_rdata    : std_logic_vector(7 downto 0); -- dato leído por LD (RAM o puertos)
  signal is_io        : std_logic;                    -- '1' si addr_reg apunta a un periférico
  signal ram_we_int   : std_logic;                    -- escritura de RAM ya filtrada
  signal reg_a_zero   : std_logic;                    --  Ra = 0 (para JZ)

  signal sw_sync1, sw_sync2 : std_logic_vector(2 downto 0) := (others => '0'); -- sincronizador de switches
  signal modo          : std_logic;
  signal switch_led    : std_logic;
  signal switch_fan    : std_logic;

  signal contador_auto : unsigned(27 downto 0);
  signal fase_auto     : std_logic; -- MODIFICADO: de 2 bits a 1 bit (fase del temporizador)
constant PERIODO_AUTO : unsigned(27 downto 0) := to_unsigned(PERIODO_CICLOS, 28); -- MODIFICADO: ahora viene del generic

begin

  process(clk) -- Reset de encendido (sin cambios)
  begin
    if rising_edge(clk) then
      rst_reg <= rst_reg(2 downto 0) & '0';
    end if;
  end process;

  rst_interno <= rst_reg(3) or (not rst_n); -- MODIFICADO: se añade el reset externo

  process(clk) -- MODIFICADO: sincronizador de 2 flip-flops para los switches
  begin
    if rising_edge(clk) then
      sw_sync1 <= switches;
      sw_sync2 <= sw_sync1;
    end if;
  end process;

  modo       <= sw_sync2(2);
  switch_led <= sw_sync2(1);
  switch_fan <= sw_sync2(0);

  -- MODIFICADO: ya NO se elige entre switches y contador por hardware. El registro de entradas siempre refleja
  -- los switches y es el programa de la ROM quien decide según el bit de modo.
  entrada_data <= "00000" & modo & switch_led & switch_fan;

  pc_inst : PC
    port map (clk => clk, rst => rst_interno, pc_inc => pc_inc, pc_load => pc_load,
              data_in => addr_reg, pc_out => pc_out);

  ir_inst : IR
    port map (clk => clk, rst => rst_interno, en => ir_en, din => rom_data, dout => ir_out);

  rom_inst : rom
    port map (addr => pc_out, dout => rom_data);

  process(clk, rst_interno) -- Registro de captura del byte operando (sin cambios)
  begin
    if rst_interno = '1' then
      addr_reg <= (others => '0');
    elsif rising_edge(clk) then
      if addr_en = '1' then
        addr_reg <= rom_data;
      end if;
    end if;
  end process;
