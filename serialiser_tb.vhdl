library ieee;
use ieee.std_logic_1164.all;


entity serialiser_tb is
end entity;

architecture tb of serialiser_tb is
	component serialiser is
		generic(
			dataLength : integer:= 8
		);
		port(
			
			clk: in std_logic;
			rst: in std_logic;
			
			load : in std_logic;
			shiftEn : in std_logic;
			dIn : in std_logic_vector(dataLength-1 downto 0);
			dOut : out std_logic
		);
	end component;
	
	constant    dataLength : integer:=8;
	signal 		clk: std_logic;
	signal		rst: std_logic;
	
	signal		load: std_logic;
	signal		shiftEn: std_logic;
	signal 		dIn: std_logic_vector(dataLength-1 downto 0);
	signal 		dOut: std_logic;
	
begin
	serialName : serialiser
		generic map(
			dataLength => dataLength
		)
		port map(
			
			clk =>clk,
			rst=>rst,
			
			load => load,
			shiftEn => shiftEn,
			dIn => dIn,
			dOut => dOut
		);
		
	clkgen: process 
	begin
		clk<='0';
		wait for 10ns;
		clk <='1';
		wait for 10ns;
	end process;
	
	testing: process 
	begin
		rst<='1';
		shiftEn<='0';
		load<='0';
		wait for 50ns;
		rst<='0';
		
		wait until rising_edge(clk);
		load<='1';
		dIn<="10100110";
		
		wait until rising_edge(clk);
		load<='0';
		shiftEn<='1';
		dIn<=x"00";
		
		wait;
	end process;
	
	
end architecture;