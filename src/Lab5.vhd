LIBRARY ieee;
USE ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity Lab5 is
	port(
		CLOCK_50 	: in		std_logic;
		HEX0			: out		std_logic_vector(6 downto 0);
		HEX1			: out		std_logic_vector(6 downto 0);
		HEX2			: out		std_logic_vector(6 downto 0);
		HEX3			: out		std_logic_vector(6 downto 0);
		HEX4			: out		std_logic_vector(6 downto 0);
		HEX5			: out		std_logic_vector(6 downto 0);
		SW				: in	 	std_logic_vector(7 downto 0);
		KEY			: in		std_logic_vector(3 downto 0)
	);
end Lab5;

architecture Lab5_a of Lab5 is
	signal	current_second	: integer range 0 to 86400:=0;
	signal	second			: integer range 0 to 50000000:=0;
	signal 	hour				: integer range 0 to 23;
	signal 	min,sec			: integer range 0 to 60;
	signal	HEX_hour			: std_logic_vector (13 downto 0);
	signal	HEX_min			: std_logic_vector (13 downto 0);
	signal	HEX_sec			: std_logic_vector (13 downto 0);
	signal 	in_tens,in_ones: integer range 0 to 9;
	
	component Hex is 
		port(
			clk	: in		std_logic;
			digit	: in 	integer range 0 to 60;
			output: out	std_logic_vector (13 downto 0)
		);
	end component;
	
	begin
	
	in_tens<= to_integer(unsigned(SW(7 downto 4)));
	in_ones<= to_integer(unsigned(SW(3 downto 0)));
	
	process(CLOCK_50,KEY(0),KEY(2),KEY(3))
	
	variable cur_h : integer range 0 to 23;
   variable cur_m : integer range 0 to 59;
	
	begin
		if KEY(0)='0' then
			current_second<=0;
		else
			if KEY(2)='0' then
				if ((in_tens*10+in_ones)<24) then
					current_second<=((in_tens*10+in_ones)*3600);
				end if;
			else
				if KEY(3)='0' then
					if ((in_tens*10+in_ones)<60) then
						current_second<=(current_second/3600)*3600+(in_tens*10+in_ones)*60;
					end if;
				else
					if (rising_edge(CLOCK_50)) then
						if (second<50000000) then
							second<=second+1;
						else
							second<=0;
							if (current_second>=86399) then
								current_second<=0;
							else
								current_second<=current_second+1;
							end if;
						end if;
					end if;
				end if;
			end if;
		end if;
	end process;
	
	hour<=(current_second/3600);
	min<=(current_second mod 3600)/60;
	sec<=(current_second mod 3600) mod 60;
	
	m1:	Hex port map (CLOCK_50,hour,HEX_hour);
	m2:	Hex port map (CLOCK_50,min,HEX_min);
	m3:	Hex port map (CLOCK_50,sec,HEX_sec);
	
	HEX5<=HEX_hour(13 downto 7);
	HEX4<=HEX_hour(6 downto 0);
	HEX3<=HEX_min(13 downto 7);
	HEX2<=HEX_min(6 downto 0);
	HEX1<=HEX_sec(13 downto 7);
	HEX0<=HEX_sec(6 downto 0);
	
end Lab5_a;