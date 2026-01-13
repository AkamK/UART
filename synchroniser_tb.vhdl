library ieee;
use ieee.std_logic_1164.all;

entity synchroniser_tb is	
end entity;

architecture tb of synchroniser_tb is 
	
	component synchroniser is
	
		port(
			clk: in std_logic;
			rst: in std_logic;
			
			
			asynchronousInput : in std_logic;
			synchronousOutput : out std_logic
		);
		
	end component;
	
	signal 		clk: std_logic;
	signal		rst: std_logic;
	signal 		asynchronousInput: std_logic;
	signal		synchronousOutput: std_logic;
	
begin
	sync : synchroniser
		port map(
			clk=>clk,
			rst=>rst,
			asynchronousInput=>asynchronousInput,
			synchronousOutput=>synchronousOutput
		);
	
	clkgen: process 
	begin
		clk<='0';
		wait for 10ns;
		clk <='1';
		wait for 10ns;
	end process;
	
	testbench : process 
	begin
		
		rst<='1';
		asynchronousInput<='1';
		wait for 100ns;

		rst<='0';
		wait for 100ns;
		wait for 3ns;
		asynchronousInput<='0';
		
		
		
		
		wait;
	end process;

end architecture;