library ieee;
use ieee.std_logic_1164.all;

entity tb is
end entity;


architecture testbench of tb is

	component baudclk is
		generic(
			numberOfClocks : integer;
			clkRate : integer;
			Baudrate : integer
		);
		port(
			clk : in std_logic; -- 50 MHz
			rst : in std_logic;
			
			start : in std_logic;
			BaudClkOut : out std_logic;
			Ready : out std_logic
		);
	end component;
	
	signal clk : std_logic;
	signal rst : std_logic;
	
	signal start : std_logic;
	signal BaudClkOut : std_logic;
	signal Ready : std_logic;
	
begin
	
	firstInstance : baudclk 
	generic map(
			numberOfClocks    =>10,
			clkRate 		  =>50000000,
			Baudrate 		  =>115200
	)
	port map(
		clk => clk, -- 50 MHz
		rst => rst,
		start => start,
		BaudClkOut => BaudClkOut,
		Ready => Ready
	);
	
	clkgen: process
	begin
		clk<='0';
		wait for 10ns;
		clk<='1';
		wait for 10ns;
	end process;
	
	--no sentivity list carried out sequentially
	main: process
	begin
		rst<='1';
		start<='0';
		wait for 100ns;
		
		rst<='0';
		
		wait until rising_edge(clk);
			start<='1';
		wait until rising_edge(clk);
			start<='0';
		
		wait;
	end process;
	
end architecture;