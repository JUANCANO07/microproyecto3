library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;


entity Microcontrolador_8bit is
    generic (CLOCK_HZ : positive := 50_000_000;
             AUTO_SECONDS : positive := 10;
             LED_ACTIVE_LOW : boolean := false;
             FAN_ACTIVE_LOW : boolean := false);
    port (clk, rst_n : in std_logic;
          sw_luz, sw_vent, sw_modo : in std_logic;
          led_luz, ventilador : out std_logic;
          debug_pc, debug_ir, debug_alu_res : out std_logic_vector(7 downto 0);
          debug_zero : out std_logic);
end Microcontrolador_8bit;