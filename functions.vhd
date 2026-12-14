-- Reusable VHDL display functions for nonnegative integer values.
-- Compile this package before the RTL that uses it.
-- Seven-segment order: g f e d c b a (bit 6 downto bit 0).
-- Active-low by default; rightmost (units) digit occupies the low bits.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package display_pkg is
    subtype digit4_t is std_logic_vector(3 downto 0);
    subtype seg7_t is std_logic_vector(6 downto 0);

    -- position: 0 = units, 1 = tens, 2 = hundreds, ...
    function decimal_digit(value : natural; position : natural := 0)
        return digit4_t;

    -- One decimal digit (0..9); other values blank the digit.
    function digit_to_seg(digit : integer; active_low : boolean := true)
        return seg7_t;

    -- Packed BCD, 4 bits per digit. Extra leading digits are discarded.
    function to_bcd(value : natural; digits : positive := 2)
        return std_logic_vector;

    -- Packed seven-segment output, 7 bits per digit.
    -- Leading zeros are shown by default. Values too large for the
    -- requested number of digits blank the whole display.
    function to_7seg(value : natural; digits : positive := 2;
                     active_low : boolean := true;
                     leading_zero : boolean := true)
        return std_logic_vector;
end package display_pkg;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package body display_pkg is

    function decimal_digit(value : natural; position : natural := 0)
        return digit4_t is
        variable remaining : natural := value;
    begin
        for i in 1 to position loop
            remaining := remaining / 10;
        end loop;
        return std_logic_vector(to_unsigned(remaining mod 10, 4));
    end function;

    function digit_to_seg(digit : integer; active_low : boolean := true)
        return seg7_t is
        variable segments : seg7_t;
    begin
        case digit is
            when 0 => segments := "1000000";
            when 1 => segments := "1111001";
            when 2 => segments := "0100100";
            when 3 => segments := "0110000";
            when 4 => segments := "0011001";
            when 5 => segments := "0010010";
            when 6 => segments := "0000010";
            when 7 => segments := "1111000";
            when 8 => segments := "0000000";
            when 9 => segments := "0010000";
            when others => segments := "1111111";
        end case;
        if active_low then
            return segments;
        else
            return not segments;
        end if;
    end function;

    function to_bcd(value : natural; digits : positive := 2)
        return std_logic_vector is
        variable result : std_logic_vector(digits * 4 - 1 downto 0);
        variable remaining : natural := value;
    begin
        for i in 0 to digits - 1 loop
            result(4*i + 3 downto 4*i) :=
                std_logic_vector(to_unsigned(remaining mod 10, 4));
            remaining := remaining / 10;
        end loop;
        return result;
    end function;

    function to_7seg(value : natural; digits : positive := 2;
                     active_low : boolean := true;
                     leading_zero : boolean := true)
        return std_logic_vector is
        variable result : std_logic_vector(digits * 7 - 1 downto 0);
        variable remaining : natural := value;
    begin
        for i in 0 to digits - 1 loop
            if i > 0 and remaining = 0 and not leading_zero then
                result(7*i + 6 downto 7*i) := digit_to_seg(-1, active_low);
            else
                result(7*i + 6 downto 7*i) :=
                    digit_to_seg(remaining mod 10, active_low);
            end if;
            remaining := remaining / 10;
        end loop;
        if remaining /= 0 then
            if active_low then
                result := (others => '1');
            else
                result := (others => '0');
            end if;
        end if;
        return result;
    end function;

end package body display_pkg;






-- -- Import Library
-- use work.display_pkg.all;

-- -- One Display
-- seg <= to_7seg(x, 1);

-- -- Two Combined Displays
-- seg <= to_7seg(x, 2);

-- -- Three Combined Displays
-- seg <= to_7seg(x, 3);

-- -- Two Separate Displays
-- seg_units <= digit_to_seg(x mod 10);
-- seg_tens  <= digit_to_seg((x / 10) mod 10);

-- -- Decimal Outputs
-- dec_units <= decimal_digit(x, 0);
-- dec_tens  <= decimal_digit(x, 1);

-- -- Binary Output (4 bits)
-- binary_out <= std_logic_vector(to_unsigned(x, 4));

-- -- Remaining Seconds (10 Hz Clock)
-- remaining_time <= to_7seg((counter + 9) / 10, 2);



-- vcom -2008 display_pkg.vhd
-- vcom -2008 rtl.vhd
-- vcom -2008 tb.vhd