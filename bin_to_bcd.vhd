LIBRARY ieee;
USE ieee.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY bin_to_bcd IS
    PORT (
        bin_in  : IN  std_logic_vector(7 downto 0);
        bcd_out : OUT std_logic_vector(11 downto 0)
    );
END bin_to_bcd;

ARCHITECTURE rtl OF bin_to_bcd IS
BEGIN
    PROCESS(bin_in)
        VARIABLE val      : integer;
        VARIABLE hundreds : integer;
        VARIABLE tens     : integer;
        VARIABLE ones    : integer;
        VARIABLE temp_bcd : std_logic_vector(11 downto 0);
    BEGIN
        val := to_integer(unsigned(bin_in));

        hundreds := val / 100;
        tens     := (val MOD 100) / 10;
        ones     := val MOD 10;

        temp_bcd(11 downto 8) := std_logic_vector(to_unsigned(hundreds, 4));
        temp_bcd(7 downto 4)  := std_logic_vector(to_unsigned(tens, 4));
        temp_bcd(3 downto 0)  := std_logic_vector(to_unsigned(ones, 4));

        bcd_out <= temp_bcd;
    END PROCESS;
END rtl;
