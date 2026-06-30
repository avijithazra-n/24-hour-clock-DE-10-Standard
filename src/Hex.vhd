LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Hex is 
	port(
		clk		: in		std_logic;
		digit		: in 	integer range 0 to 60;
		output	: out	std_logic_vector (13 downto 0)
	);
end Hex;

architecture Hex_a of Hex is

begin
	process(clk)
		begin
		if (rising_edge(clk)) then
			case (digit/10) is
				when 0 => output(13 downto 7) 	<= "1000000";
				when 1 => output(13 downto 7) 	<= "1111001";
				when 2 => output(13 downto 7) 	<= "0100100";
				when 3 => output(13 downto 7) 	<= "0110000";
				when 4 => output(13 downto 7) 	<= "0011001";
				when 5 => output(13 downto 7) 	<= "0010010";
				when 6 => output(13 downto 7) 	<= "0000010";
				when 7 => output(13 downto 7) 	<= "1111000";
				when 8 => output(13 downto 7) 	<= "0000000";
				when 9 => output(13 downto 7) 	<= "0010000";
				when others =>  output(13 downto 7) 	<= "1111111";
			end case;
			case (digit mod 10) is
				when 0 => output(6 downto 0) 	<= "1000000";
				when 1 => output(6 downto 0) 	<= "1111001";
				when 2 => output(6 downto 0) 	<= "0100100";
				when 3 => output(6 downto 0) 	<= "0110000";
				when 4 => output(6 downto 0) 	<= "0011001";
				when 5 => output(6 downto 0) 	<= "0010010";
				when 6 => output(6 downto 0) 	<= "0000010";
				when 7 => output(6 downto 0) 	<= "1111000";
				when 8 => output(6 downto 0) 	<= "0000000";
				when 9 => output(6 downto 0) 	<= "0010000";
				when others =>  output(13 downto 7) 	<= "1111111";
			end case;
		end if;
	end process;
end Hex_a;