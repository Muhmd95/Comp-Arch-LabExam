library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity timer is
    GENERIC (
        CLOCK   : integer := 50_000_000;
        SECONDS : integer := 2
    );
    port (
        clk      : in  std_logic;
        rst      : in  std_logic; -- Active-low reset (change to '1' if active-high)
        timer_en : in  std_logic;
        done     : out std_logic
    );
end entity timer;

architecture arch of timer is

    signal clk_en_1sec : std_logic := '0';
    signal clk_count   : integer range 0 to CLOCK - 1 := 0;
    signal sec_count   : integer range 0 to SECONDS - 1 := 0;
begin

    gen_1sec_enable : process(clk, rst)
    begin
        if (rst = '0') then
            clk_count   <= 0;
            clk_en_1sec <= '0';
        elsif rising_edge(clk) then
            clk_en_1sec <= '0';
            if (timer_en = '1') then
                if (clk_count = CLOCK - 1) then
                    clk_count   <= 0;
                    clk_en_1sec <= '1';
                else
                    clk_count <= clk_count + 1;
                end if;
            else
                clk_count <= 0; -- Reset counter when disabled (remove 'else' to pause instead)
            end if;
        end if;
    end process gen_1sec_enable;

    timer_sec : process(clk, rst)
    begin
        if (rst = '0') then
            sec_count <= 0;
            done      <= '0';
        elsif rising_edge(clk) then
            done <= '0';
            if (timer_en = '1') then
                if (clk_en_1sec = '1') then
                    if (sec_count = SECONDS - 1) then
                        sec_count <= 0;
                        done      <= '1';
                    else
                        sec_count <= sec_count + 1;
                    end if;
                end if;
            else
                sec_count <= 0; -- Reset seconds when disabled (remove 'else' to pause instead)
            end if;
        end if;
    end process timer_sec;

end architecture arch;