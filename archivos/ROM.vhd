-- MODULO: ROM (Memoria de Solo Lectura)
-- ENTRADAS:
-- addr : Direccion de memoria de 8 bits.
-- SALIDAS:
-- dout : Dato de 8 bits almacenado en la direccion seleccionada.

library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity rom is
  port (
    addr : in  std_logic_vector(7 downto 0); 
    dout : out std_logic_vector(7 downto 0)  
  );
end entity rom;

architecture behave of rom is
  type rom_type is array (0 to 255) of std_logic_vector(7 downto 0); -- Define 256 posiciones de memoria de 8 bits.
  signal rom_data : rom_type := (
    16#00# => x"01", 16#01# => x"FF", 
    16#02# => x"4A", 16#03# => x"04", 
    16#04# => x"40",                  
    16#05# => x"49", 16#06# => x"10", 
    16#07# => x"01", 16#08# => x"FD", 
    16#09# => x"4A", 16#0A# => x"02", 
    16#0B# => x"16",                 
    16#0C# => x"02", 16#0D# => x"FE", 
    16#0E# => x"08", 16#0F# => x"00", 
    16#10# => x"02", 16#11# => x"FE", 
    16#12# => x"08", 16#13# => x"00", 
    others => x"00" -- Inicializa en cero todas las posiciones no especificadas.
  );
begin
  dout <= rom_data(to_integer(unsigned(addr))); -- Convierte la direccion a entero para seleccionar el dato correspondiente; la lectura es combinacional.
end architecture behave;
