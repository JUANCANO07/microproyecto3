-- MODULO: IR (Registro de Instrucciones)
-- ENTRADAS:
-- clk   : Senal de reloj.
-- rst   : Senal de reinicio.
-- en    : Senal de habilitacion del registro.
-- din   : Instruccion de entrada de 8 bits.
-- SALIDAS:
-- dout  : Instruccion almacenada de 8 bits.

library ieee; 
use ieee.std_logic_1164.all; 

entity IR is
  port (
    clk   : in std_logic;                   
    rst   : in std_logic;                    
    en    : in std_logic;                    
    din   : in std_logic_vector(7 downto 0); 
    dout  : out std_logic_vector(7 downto 0) 
  );
end entity IR;

architecture rtl of IR is
  signal instr : std_logic_vector(7 downto 0); 
begin
  process(clk, rst)
  begin
    if rst = '1' then -- Reinicia el registro inmediatamente, sin esperar un flanco de reloj.
      instr <= (others => '0'); 
    elsif rising_edge(clk) then -- Permite actualizar el registro únicamente en el flanco ascendente del reloj.
      if en = '1' then -- Cuando la habilitacion esta desactivada, el registro conserva su valor anterior.
        instr <= din; 
      end if;
    end if;
  end process;

  dout <= instr; 
end architecture rtl;
