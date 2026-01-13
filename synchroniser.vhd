library ieee;
use ieee.std_logic_1164.all;

entity synchroniser is
	
		port(
			clk: in std_logic;
			rst: in std_logic;
			
			
			asynchronousInput : in std_logic;
			synchronousOutput : out std_logic
		);
		
end entity;


architecture rtl of synchroniser is
	--need internal shift register
	signal synchroniser : std_logic_vector(1 downto 0);
	
begin
	
	synchronousOutput<=synchroniser(1);
	syncSomeShiz : process(clk,rst)
		begin
		
			if rst='1' then
				
				synchroniser<="11";
				
			elsif rising_edge(clk) then
				
				synchroniser<=synchroniser(0) & asynchronousInput;
				
				
			end if;
	end process;
end architecture;
