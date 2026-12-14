library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_template is
end tb_template;

architecture behavior of tb_template is

    -- 1. ???? ??? ??? component ???? ports ??? ??? entity ??????
    component dut_name is
        port (
            clk   : in  std_logic;
            reset : in  std_logic;
            -- ???? ??? inputs ???? outputs ???
            out1  : out std_logic
        );
    end component;

    -- 2. Signals ??? inputs (????? ??? ????????) ???? outputs
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '0';
    -- ???? ??? signals ???
    signal out1     : std_logic;

    signal sim_done : boolean := false;

    -- 3. ???? ??? period ??? ???? ???????? (50 MHz -> 20 ns, 10 MHz -> 100 ns)
    constant clk_period : time := 20 ns;

begin

    -- 4. ??? ??? Unit Under Test (UUT)
    uut: dut_name
        port map (
            clk   => clk,
            reset => reset,
            -- ???? ??? port map ???
            out1  => out1
        );

    -- 5. Clock Generator (???? ????? ??? sim_done ???? true)
    clk_process: process
    begin
        while not sim_done loop
            clk <= '0';
            wait for clk_period / 2;
            clk <= '1';
            wait for clk_period / 2;
        end loop;
        wait;
    end process;

    -- 6. Stimulus Process (??? Tests ???? Assertions)
    stim_proc: process
        -- Helper: ????? N rising edges + 1 ns ???? ??? outputs ?????
        procedure wait_cycles(n : integer) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
            wait for 1 ns;
        end procedure;
    begin
        -- Test 1: Reset
        reset <= '1'; -- (?? '0' ?? active-low)
        wait for clk_period * 2;
        assert (out1 = '0')
            report "Test 1 FAILED: Reset check" severity error;
        reset <= '0';

        -- Test 2: ???? ??? ???? ?? ??? N cycles
        -- wait_cycles(N - 1);
        -- assert (...) report "Finished early!" severity error;
        -- wait_cycles(1);
        -- assert (...) report "Did not change at cycle N!" severity error;

        report "ALL TESTS PASSED!" severity note;
        sim_done <= true;
        wait;
    end process;

end behavior;