library ieee;
use ieee.std_logic_1164.all;

entity edgeDetector is 
	generic(
		defaultState : std_logic;
		typeOfEdge : character -- 'P' for positive, 'N' for negative
	);
	port(
		
		clk: in std_logic;
		rst: in std_logic;
			
		dIn : in std_logic;
		ready : out std_logic
	);
end entity;

architecture rtl of edgeDetector is 
	
	signal shiftReg : std_logic_vector(1 downto 0);
	
begin

	changeEdgeDetectionToNeg : if typeOfEdge='N' generate 
		negEdgeDetector : process(clk,rst)
			begin
			
				if rst='1' then
					
					shiftReg<= defaultState & defaultState;
					
				elsif rising_edge(clk) then
					
					shiftReg<=shiftReg(0) & dIn;
					
					if(shiftReg="10") then
						ready<='1';
					else
						ready<='0';
					end if;
					
				end if;
		end process;
	end generate;
	
	changeEdgeDetectionToPos : if typeOfEdge='P' generate
		posEdgeDetector : process(clk,rst)
			begin
			
				if rst='1' then
					
					shiftReg<= defaultState & defaultState;
					
				elsif rising_edge(clk) then
					
					shiftReg<=shiftReg(0) & dIn;
					
					if(shiftReg="01") then
						ready<='1';
					else
						ready<='0';
					end if;
					
				end if;
		end process;
	end generate;
	
	

	
	
end architecture;
