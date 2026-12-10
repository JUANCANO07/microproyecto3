-- MODULO: tb_top_level (Banco de Pruebas)
-- ENTRADAS:
-- clk            : Senal de reloj.
-- rst_n          : Senal de reinicio activo en bajo.
-- switches       : Interruptores para seleccionar el modo de funcionamiento.
-- PERIODO_CICLOS : Numero de ciclos utilizados para controlar la ventilacion.
-- SALIDAS:
-- led_out        : Salida de control de la luz.
-- ventilador_out : Salida de control del ventilador.
-- debug_pc       : Valor del contador de programa.
-- debug_ir       : Instruccion almacenada en el registro IR.
-- debug_alu_res  : Resultado de la unidad aritmetico-logica.
-- debug_zero     : Bandera que indica si el resultado de la ALU es cero.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_top_level is
end entity tb_top_level;

architecture testbench of tb_top_level is

  component Top_Level
    generic ( PERIODO_CICLOS : positive := 50_000_000 );
    port (
      clk            : in  std_logic;
      rst_n          : in  std_logic;
      switches       : in  std_logic_vector(2 downto 0);
      led_out        : out std_logic;
      ventilador_out : out std_logic;
      debug_pc       : out std_logic_vector(7 downto 0);
      debug_ir       : out std_logic_vector(7 downto 0);
      debug_alu_res  : out std_logic_vector(7 downto 0);
      debug_zero     : out std_logic
    );
  end component;

  constant CLK_PERIOD : time := 10 ns;
  constant PERIODO    : positive := 100; -- Reduce el periodo de funcionamiento para realizar las pruebas en simulacion.
  constant LAT        : time := 80 * CLK_PERIOD; -- Tiempo de espera para permitir que el sistema actualice sus salidas.

  signal clk            : std_logic := '0';
  signal rst_n          : std_logic := '0';
  signal switches       : std_logic_vector(2 downto 0) := "000";
  signal led_out, ventilador_out, debug_zero : std_logic;
  signal debug_pc, debug_ir, debug_alu_res   : std_logic_vector(7 downto 0);
  signal fin : boolean := false; -- Permite detener la generacion del reloj al finalizar las pruebas.

begin

  dut : Top_Level
    generic map ( PERIODO_CICLOS => PERIODO )
    port map (clk, rst_n, switches, led_out, ventilador_out, debug_pc, debug_ir, debug_alu_res, debug_zero);

  clk_proc : process
  begin
    while not fin loop
      clk <= '0'; wait for CLK_PERIOD / 2;
      clk <= '1'; wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process;

  stimulus : process
    variable vio0, vio1 : boolean; -- Registran si el ventilador ha tomado los estados apagado y encendido.
  begin
    rst_n <= '0';
    wait for 6 * CLK_PERIOD;
    assert debug_pc = x"00" report "FALLO: PC /= 0 en reset" severity failure;
    assert led_out = '0' and ventilador_out = '0' report "FALLO: salidas /= 0 en reset" severity failure;
    rst_n <= '1';

    -- Prueba los cuatro estados posibles de funcionamiento manual.
    for i in 0 to 3 loop
      case i is
        when 0 => switches <= "000";
        when 1 => switches <= "001";
        when 2 => switches <= "010";
        when others => switches <= "011";
      end case;
      wait for LAT;
      assert led_out = switches(1) report "FALLO manual: luz, caso " & integer'image(i) severity failure;
      assert ventilador_out = switches(0) report "FALLO manual: ventilacion, caso " & integer'image(i) severity failure;
    end loop;

    -- Verifica que en modo automatico la luz permanezca encendida y el ventilador alterne.
    switches <= "100";
    wait for LAT;
    vio0 := false; vio1 := false;
    for k in 1 to 3 * PERIODO loop
      wait for CLK_PERIOD;
      assert led_out = '1' report "FALLO auto: luz /= 1" severity failure;
      if ventilador_out = '0' then vio0 := true; else vio1 := true; end if;
    end loop;
    assert vio0 and vio1 report "FALLO auto: la ventilacion no alterna" severity failure;

    -- Comprueba que los interruptores manuales no interfieran con el modo automatico.
    switches <= "100"; wait for 2 * CLK_PERIOD;
    switches <= "100" or "011";
    vio0 := false; vio1 := false;
    for k in 1 to 3 * PERIODO loop
      wait for CLK_PERIOD;
      assert led_out = '1' report "FALLO auto con switches: luz /= 1" severity failure;
      if ventilador_out = '0' then vio0 := true; else vio1 := true; end if;
    end loop;
    assert vio0 and vio1 report "FALLO auto con switches: ventilacion dejo de alternar" severity failure;

    -- Comprueba que el modo automatico se mantenga aunque cambie el estado del switch de la luz.
    switches <= "101";
    wait for LAT;
    for k in 1 to PERIODO loop
      wait for CLK_PERIOD;
      assert led_out = '1' report "FALLO auto: luz siguio al switch" severity failure;
    end loop;

    -- Verifica que el sistema regrese correctamente al control manual.
    switches <= "010"; wait for LAT;
    assert led_out = '1' and ventilador_out = '0' report "FALLO: regreso a manual (luz=1,vent=0)" severity failure;
    switches <= "001"; wait for LAT;
    assert led_out = '0' and ventilador_out = '1' report "FALLO: regreso a manual (luz=0,vent=1)" severity failure;

    switches <= "011"; wait for LAT;
    assert led_out = '1' and ventilador_out = '1' report "FALLO: manual (1,1)" severity failure;

    -- Aplica un segundo reinicio y comprueba que las salidas vuelvan a cero.
    rst_n <= '0';
    wait for 2 ns;
    assert debug_pc = x"00" report "FALLO: PC /= 0 tras segundo reset" severity failure;
    assert led_out = '0' and ventilador_out = '0' report "FALLO: salidas /= 0 tras segundo reset" severity failure;
    wait for 3 * CLK_PERIOD;
    rst_n <= '1';
    wait for LAT;
    assert led_out = '1' and ventilador_out = '1' report "FALLO: reanudacion tras reset" severity failure;

    assert false report "TODAS LAS PRUEBAS PASARON" severity note;
    fin <= true;
    wait;
  end process;

end architecture testbench;
