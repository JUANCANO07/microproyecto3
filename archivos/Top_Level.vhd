library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity Top_Level is 
  generic (
    PERIODO_CICLOS : positive := 50_000_000 -- MODIFICADO: ciclos de reloj por fase del temporizador (50 MHz -> 1 s); en simulación se reduce
  );
  port (
    clk            : in  std_logic; 
    rst_n          : in  std_logic; 
    switches       : in  std_logic_vector(2 downto 0); -- (2) modo, (1) luz, (0) ventilación
    led_out        : out std_logic; -- Salida de iluminación
    ventilador_out : out std_logic; -- Salida de ventilación
    
    debug_pc       : out std_logic_vector(7 downto 0); -- MODIFICADO: observación del PC
    debug_ir       : out std_logic_vector(7 downto 0); -- MODIFICADO: observación del IR
    debug_alu_res  : out std_logic_vector(7 downto 0); -- MODIFICADO: resultado de la ALU
    debug_zero     : out std_logic                      -- MODIFICADO: bandera Zero de la ALU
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

