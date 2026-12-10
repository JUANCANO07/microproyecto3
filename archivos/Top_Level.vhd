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
    
  );