-- MODULO: PC (Contador de Programa)
-- ENTRADAS:
-- clk     : Senal de reloj.
-- rst     : Senal de reinicio.
-- pc_inc  : Habilita el incremento del contador.
-- pc_load : Habilita la carga de un nuevo valor.
-- data_in : Dato de 8 bits que se carga en el contador.
-- SALIDAS:
-- pc_out  : Valor actual del contador de programa.

library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity PC is
  port (
    clk     : in std_logic;                   
    rst     : in std_logic;                    
    pc_inc  : in std_logic;                  
    pc_load : in std_logic;                    
    data_in : in std_logic_vector(7 downto 0); 
    pc_out  : out std_logic_vector(7 downto 0) 
  );
end entity PC;

architecture rtl of PC is
  signal pc_value : std_logic_vector(7 downto 0); 
begin
  process(clk, rst)
  begin
    if rst = '1' then -- El reinicio asincrono establece el contador en cero sin esperar el reloj.
      pc_value <= (others => '0'); 
    elsif rising_edge(clk) then 
      if pc_load = '1' then -- La carga tiene prioridad sobre el incremento si ambas senales estan activas.
        pc_value <= data_in; 
      elsif pc_inc = '1' then 
        pc_value <= std_logic_vector(unsigned(pc_value) + 1); -- Convierte el contador a unsigned para incrementarlo en una unidad.
      end if;
    end if;
  end process;

  pc_out <= pc_value;
end architecture rtl;
