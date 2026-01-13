library ieee;
use ieee.std_logic_1164.all;

entity uart_tb is
end entity;


architecture tb of uart_tb is
	
	component uart_tx is
		generic(
			dataLength : integer:= 8;
			clkRate : integer:=50000000;
			Baudrate : integer:=115200
		);
		port(
			
			clk: in std_logic;
			rst: in std_logic;
			
			--serialiser
			dIn  : in std_logic_vector(dataLength-1 downto 0);
			dOut : out std_logic;
			
			--baudclk
			txStart : in std_logic;
			txReady : out std_logic
			
		);
	end component;
	
	
	constant dataLength : integer:= 8;
	signal clk : std_logic;
	signal rst : std_logic;
	
	signal dIn : std_logic_vector(dataLength-1 downto 0);
	signal dOut : std_logic;
	signal txStart : std_logic;
	signal txReady : std_logic;
	
begin
	
	transmitter : uart_tx
	generic map (dataLength => 8,
			clkRate => 50000000,
			Baudrate =>115200
			)
	port map (clk=>clk,
			rst=>rst, dIn=>dIn,
			dOut=>dOut, txStart=>txStart,
			txReady=>txReady);
	
	clkGen : process
	begin
		clk<='0';
		wait for 10ns;
		clk<='1';
		wait for 10ns;
	end process;
	
	
	
	testTransmit : process
	begin
		rst<='1';
		wait for 100ns;
		rst<='0';	

		wait until rising_edge(clk);
		dIn<=x"AA";
		txStart<='1';
		wait until rising_edge(clk);
		dIn<=x"FF";
		txStart<='0';

		wait;
	end process;
	
end architecture;