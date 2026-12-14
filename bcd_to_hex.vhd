LIBRARY IEEE;
USE IEEE.std_logic_1164.all;
USE ieee.numeric_std.all;

ENTITY bcd_to_hex IS
    PORT(
        bcd  : IN  std_logic_vector(3 DOWNTO 0);
        hex : OUT std_logic_vector(6 DOWNTO 0)  -- ones digit
    );
END bcd_to_hex;

ARCHITECTURE struct OF bcd_to_hex IS
BEGIN

    WITH bcd SELECT
        hex <=
        "1000000" WHEN "0000",  -- 0
        "1111001" WHEN "0001",  -- 1
        "0100100" WHEN "0010",  -- 2
        "0110000" WHEN "0011",  -- 3
        "0011001" WHEN "0100",  -- 4
        "0010010" WHEN "0101",  -- 5
        "0000010" WHEN "0110",  -- 6
        "0111000" WHEN "0111",  -- 7
        "0000000" WHEN "1000",  -- 8
        "0010000" WHEN "1001",  -- 9
        "1000000" WHEN "1010",  -- 10 -> show 0
        "1111001" WHEN "1011",  -- 11 -> show 1
        "0100100" WHEN "1100",  -- 12 -> show 2
        "0110000" WHEN "1101",  -- 13 -> show 3
        "0011001" WHEN "1110",  -- 14 -> show 4
        "0010010" WHEN "1111",  -- 15 -> show 5
        "1111111" WHEN OTHERS;
END struct;


-- dec_u <= std_logic_vector(to_unsigned((timer mod 10),4));
-- dec_t <= std_logic_vector(to_unsigned((timer / 10),4));
-- with dec_u select
--                 seg_units <=
--                 "1000000" when "0000",
--                 "1111001" when "0001",
--                 "0100100" when "0010",
--                 "0110000" when "0011",
--                 "0011001" when "0100",
--                 "0010010" when "0101",
--                 "0000010" when "0110",
--                 "1111000" when "0111",
--                 "0000000" when "1000",
--                 "0010000" when "1001",
--                 "1111111" when others;
-- with dec_t select
--                 seg_tens <=
--                 "1000000" when "0000",
--                 "1111001" when "0001",
--                 "0100100" when "0010",
--                 "0110000" when "0011",
--                 "0011001" when "0100",
--                 "0010010" when "0101",
--                 "0000010" when "0110",
--                 "0111000" when "0111",
--                 "0000000" when "1000",
--                 "0010000" when "1001",
--                 "1111111" when others;

-- signal timer : integer ;

-- function ssd(num : integer)
--         return std_logic_vector is
--     begin
--         case num is
--             when 0 => return "1000000";
--             when 1 => return "1111001";
--             when 2 => return "0100100";
--             when 3 => return "0110000";
--             when 4 => return "0011001";
--             when 5 => return "0010010";
--             when 6 => return "0000010";
--             when 7 => return "1111000";
--             when 8 => return "0000000";
--             when 9 => return "0010000";
--             when others => return "1111111";
--         end case;
--     end function;


--     units_digit <= timer_counter mod 10;

--     tens_digit <= timer_counter / 10;

--     seg_units <= ssd(units_digit);

--     seg_tens <= ssd(tens_digit);