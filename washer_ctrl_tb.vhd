library ieee;
use ieee.std_logic_1164.all;

entity washer_ctrl_tb is
end entity;

architecture sim of washer_ctrl_tb is

  component washer_ctrl is
    port (
      clk         : in  std_logic;
      reset       : in  std_logic;
      start       : in  std_logic;
      pause       : in  std_logic;
      mode_sel    : in  std_logic_vector(1 downto 0);
      stage_leds  : out std_logic_vector(2 downto 0);
      done_buzzer : out std_logic
    );
  end component;

  signal clk         : std_logic := '0';
  signal reset       : std_logic := '0';
  signal start       : std_logic := '0';
  signal pause       : std_logic := '0';
  signal mode_sel    : std_logic_vector(1 downto 0) := "00";
  signal stage_leds  : std_logic_vector(2 downto 0);
  signal done_buzzer : std_logic;
  constant clk_period : time := 100 ms;

begin

  dut : washer_ctrl
    port map (
      clk         => clk,
      reset       => reset,
      start       => start,
      pause       => pause,
      mode_sel    => mode_sel,
      stage_leds  => stage_leds,
      done_buzzer => done_buzzer
    );

  clk_process: process
  begin
        clk <= '0';
        wait for clk_period / 2;
        clk <= '1';
        wait for clk_period / 2;
  end process;

  stim : process
  begin

    reset <= '0'; 
        wait for clk_period * 2;
        assert (stage_leds = "000" and done_buzzer = '0')
            report "Test 1 FAILED: Reset check" severity error;
    reset <= '1';


    --
    -- testing the normal mode
    --
    wait for clk_period *2;
    mode_sel <= "00";
    start <= '1';
    wait for clk_period *1;
    start <= '0';
    assert (stage_leds = "100" and done_buzzer = '0')
            report "Test 2 FAILED: fill check" severity error;

    wait for clk_period*40;
    assert (stage_leds = "010" and done_buzzer = '0')
            report "Test 3 FAILED: wash check" severity error;
    
    wait for clk_period *80;
    assert (stage_leds = "001" and done_buzzer = '0')
            report "Test 4 FAILED: wash finished (normal) check" severity error;
    
    wait for clk_period*60;
    assert (stage_leds = "000" and done_buzzer = '1')
            report "Test 5 FAILED: wahsing finished and done is 1" severity error;


    --
    -- testing the quick mode
    --
    reset <= '0';
    wait for clk_period;
    reset <= '1';

    wait for clk_period *2;
    mode_sel <= "10";
    start <= '1';
    wait for clk_period *1;
    start <= '0';
    assert (stage_leds = "100" and done_buzzer = '0')
            report "Test 6 FAILED: fill check" severity error;

    wait for clk_period*40;
    assert (stage_leds = "010" and done_buzzer = '0')
            report "Test 7 FAILED: wash check" severity error;
    
    wait for clk_period *50;
    assert (stage_leds = "001" and done_buzzer = '0')
            report "Test 8 FAILED: wash finished (quick) check" severity error;
    wait for clk_period*1;
    assert (stage_leds = "001" and done_buzzer = '0')
            report "Test 9 FAILED: spin didnt start the quick mode took more than 50" severity error;




    --
    -- testing the pause and continue
    --
    reset <= '0';
    wait for clk_period;
    reset <= '1';

    wait for clk_period *2;
    mode_sel <= "11";
    start <= '1';
    wait for clk_period *1;
    start <= '0';
    assert (stage_leds = "100" and done_buzzer = '0')
            report "Test 10 FAILED: fill check" severity error;
    
    pause <= '1';
    wait for clk_period;
    pause <= '0';

    wait for clk_period*100;
    assert (stage_leds = "100" and done_buzzer = '0')
            report "Test 11 FAILED: fill is not paused" severity error;

    start <= '1';
    wait for clk_period *1;
    start <= '0';

    wait for clk_period*50;
    assert (stage_leds = "010" and done_buzzer = '0')
            report "Test 12 FAILED: wash ran after the continue of the fill" severity error;

    report "ALL TESTS PASSED!" severity note;
    wait;
  end process;

end architecture;
