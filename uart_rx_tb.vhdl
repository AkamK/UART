
library ieee;
use ieee.std_logic_1164.all;


entity uart_rx_tb is 
end entity;

architecture tb of uart_rx_tb is
	component uart_rx is
		generic(
			data_width : integer:= 8;
			clkRate : integer;
			Baudrate : integer
		);
		port(
		
			clk: in std_logic;
			rst: in std_logic;
			
			asynchronousInput : in std_logic;
			dOut : out std_logic_vector(data_width-1 downto 0);
			uart_irq : out std_logic;
			uart_irq_clear : in std_logic
		);
		
	end component;
	
	constant data_width : integer:= 8;
	constant clkRate : integer:= 50000000;
	constant Baudrate : integer:=115200;
	
	signal clk : std_logic;
	signal rst : std_logic;
	
	signal asynchronousInput : std_logic;
	signal dOut : std_logic_vector(data_width-1 downto 0);
	signal uart_irq : std_logic;
	signal uart_irq_clear : std_logic;
begin
	
	receiver: uart_rx
	generic map(
			data_width=>data_width,
			clkRate =>clkRate,
			Baudrate =>Baudrate
		)
		port map(
		
			clk=>clk,
			rst=>rst,
			
			asynchronousInput =>asynchronousInput,
			dOut=>dOut,
			uart_irq =>uart_irq,
			uart_irq_clear =>uart_irq_clear
		);
	
	clkGen : process
	begin
		clk<='0';
		wait for 10ns;
		clk<='1';
		wait for 10ns;
	end process;
	
	tb: process
	begin
		rst<='1';
		asynchronousInput<='1';
		uart_irq_clear<='0';
		wait for 100ns;
		rst<='0';
		wait for 3ns;

		asynchronousInput<='0';
		wait for 8.7us;
		
		for i in 0 to 3 loop
			asynchronousInput<='0';
			wait for 8.7us;
			asynchronousInput<='1';
			wait for 8.7us;
		end loop;
		
		asynchronousInput<='1';
		wait for 8.7us;
		wait until rising_edge(clk);
		uart_irq_clear<='1';
		wait until rising_edge(clk);
		uart_irq_clear<='0';

		wait;
	end process;
	
end architecture;