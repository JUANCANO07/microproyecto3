-- MODULO: RAM (Memoria de Acceso Aleatorio)
-- ENTRADAS:
-- clk   : Senal de reloj.
-- rst   : Senal de reinicio.
-- addr  : Direccion de memoria de 8 bits.
-- din   : Dato de 8 bits que se desea almacenar.
-- wen   : Habilita la escritura en memoria.
-- SALIDAS:
-- dout  : Dato de 8 bits almacenado en la direccion seleccionada.

library ieee;
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity ram is
  port (
    clk   : in std_logic;               
    rst   : in std_logic;                    
    addr  : in std_logic_vector(7 downto 0); 
    din   : in std_logic_vector(7 downto 0); 
    wen   : in std_logic;                    
    dout  : out std_logic_vector(7 downto 0) 
  );
end entity ram;

architecture rtl of ram is
  type ram_type is array (0 to 255) of std_logic_vector(7 downto 0); -- Define 256 posiciones de memoria, cada una de 8 bits.
  signal ram_data : ram_type; 
begin
  process(clk, rst)
  begin
    if rst = '1' then 
      ram_data <= (others => (others => '0')); -- Inicializa todas las posiciones de memoria en cero.
    elsif rising_edge(clk) then
      if wen = '1' then
        ram_data(to_integer(unsigned(addr))) <= din; -- Convierte la direccion a entero para seleccionar la posicion donde se almacenara el dato.
      end if;
    end if;
  end process;

  dout <= ram_data(to_integer(unsigned(addr))); -- Permite leer el contenido de la direccion seleccionada sin esperar un flanco de reloj.
end architecture rtl;
