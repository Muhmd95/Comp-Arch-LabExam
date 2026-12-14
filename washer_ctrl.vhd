library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity washer_ctrl is
    port (
      clk         : in  std_logic;
      reset       : in  std_logic;
      start       : in  std_logic;
      pause       : in  std_logic;
      mode_sel    : in  std_logic_vector(1 downto 0);
      stage_leds  : out std_logic_vector(2 downto 0);
      done_buzzer : out std_logic
    );
end washer_ctrl;

architecture arch of washer_ctrl is
    type state_type is (idle_state, pause_state, fill_state, wash_state, spin_state, done_state);
    signal state_reg : state_type := idle_state;
    signal state_prev : state_type := idle_state;
    signal mode_state : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal counter : INTEGER range 0 to 120 := 0;
begin
    state_process : process( clk, reset )
    begin
        if (reset = '0') then
            state_reg <= idle_state;
            state_prev <= idle_state;
            counter <= 0;
        elsif (rising_edge(clk)) then
                case( state_reg ) is
                    when idle_state =>
                        if (start = '1') then
                            counter <= 40;
                            state_reg <= fill_state;
                            mode_state <= mode_sel;
                        else 
                            state_reg <= idle_state;
                        end if ;
                    when pause_state =>
                        if (start = '1') then
                            state_reg <= state_prev;
                        else 
                            state_reg <= pause_state;
                        end if ;
                        
                    when fill_state =>
                        if (pause = '1') then
                            state_prev <= fill_state;
                            state_reg <= pause_state;
                        elsif (counter = 1) then
                            state_reg <= wash_state;
                            if (mode_state = "01") then counter <= 120; --heavy
                            elsif (mode_state = "10") then counter <= 50; -- quick
                            else counter <= 80; --normal
                            end if;
                        else counter <= counter - 1;
                        end if ;
                    when wash_state =>
                        if (pause = '1') then
                            state_prev <= wash_state;
                            state_reg <= pause_state;
                        elsif (counter = 1) then
                            state_reg <= spin_state;
                            counter <= 60;
                        else counter <= counter - 1;
                        end if ;
                    when spin_state =>
                        if (pause = '1') then
                            state_prev <= spin_state;
                            state_reg <= pause_state;
                        elsif (counter = 1) then
                            state_reg <= done_state;
                            counter <= 50;
                        else counter <= counter - 1;
                        end if ;
                    when done_state =>
                        if (counter = 1) then
                            state_reg <= idle_state;
                        else counter <= counter - 1;
                        end if;
                end case ;
            end if ;            
    end process ; -- identifier

    stage_leds <= "000" when (state_reg = idle_state or state_reg = done_state)
                            else "100" when state_reg = fill_state
                            else "010" when state_reg = wash_state
                            else "001" when state_reg = spin_state;
    done_buzzer <= '1' when state_reg = done_state else '0';
end arch ; -- arch