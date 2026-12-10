-- MODULO: Registry (Banco de Registros)
-- ENTRADAS:
-- clk      : Senal de reloj.
-- rst      : Senal de reinicio.
-- addr_w   : Direccion del registro donde se escribira.
-- addr_r1  : Direccion del primer registro que se leera.
-- addr_r2  : Direccion del segundo registro que se leera.
-- din      : Dato de 8 bits que se almacenara.
-- wen      : Habilita la escritura en el banco de registros.
-- SALIDAS:
-- dout1    : Dato almacenado en el primer registro seleccionado.
-- dout2    : Dato almacenado en el segundo registro seleccionado.

library ieee; 
use ieee.std_logic_1164.all; 
use ieee.numeric_std.all; 

entity Registry is
  port (
    clk      : in std_logic;                 
    rst      : in std_logic;                     
    addr_w   : in std_logic_vector(1 downto 0);  
    addr_r1  : in std_logic_vector(1 downto 0);  
    addr_r2  : in std_logic_vector(1 downto 0); 
    din      : in std_logic_vector(7 downto 0);  
    wen      : in std_logic;                     
    dout1    : out std_logic_vector(7 downto 0); 
    dout2    : out std_logic_vector(7 downto 0) 
  );
end entity Registry;

architecture rtl of Registry is
  type reg_array is array (0 to 3) of std_logic_vector(7 downto 0); -- Define cuatro registros de 8 bits cada uno.
  signal regs : reg_array;
begin
  process(clk, rst)
  begin
    if rst = '1' then 
      regs <= (others => (others => '0')); -- Borra simultaneamente el contenido de los cuatro registros.
    elsif rising_edge(clk) then 
      if wen = '1' then 
        regs(to_integer(unsigned(addr_w))) <= din; -- Convierte la direccion a entero para seleccionar el registro que recibira el dato.
      end if;
    end if;
  end process;

  dout1 <= regs(to_integer(unsigned(addr_r1))); -- Permite leer el primer registro seleccionado sin esperar un flanco de reloj.
  dout2 <= regs(to_integer(unsigned(addr_r2))); -- Permite leer un segundo registro de forma independiente.
end architecture rtl;
