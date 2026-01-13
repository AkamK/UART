library ieee;
use ieee.std_logic_1164.all;


entity baudclk is
	generic(
		numberOfClocks : integer;
		clkRate : integer;
		Baudrate : integer;
		reciever : boolean
	);
	port(
		clk : in std_logic; -- 50 MHz
		rst : in std_logic;
		
		start : in std_logic;
		BaudClkOut : out std_logic;
		Ready : out std_logic
	);
end entity;


--lsb is transmitted first
architecture rtl of baudclk is
	
	
	constant counterMax : integer:= clkRate/Baudrate;
	
	signal counter : integer range 0 to counterMax;
	signal clockCounter : integer range 0 to numberOfClocks;
	
begin
	
	bitPeriodCounter : process(clk,rst)
	begin
			if rst='1' then
				BaudClkOut<='0';
				counter<=0;
			elsif rising_edge(clk) then
				
				if clockCounter>0 then
					if counter < counterMax then
						BaudClkOut<='0';
						counter<=counter+1;
					else
						BaudClkOut<='1';
						counter<=0;
					
					end if;
				else
					BaudClkOut<='0';
					if reciever=true then
						counter<=counterMax/2;
					else 
						counter<=0;
					end if;
				
				end if;
			end if;
		
	end process;
	
	ssbaudClk: process(clk,rst)
	begin
		if rst='1' then
			clockCounter<=0;
		elsif rising_edge(clk) then
			
			if start='1' then
				clockCounter<=numberOfClocks;
			elsif BaudClkOut='1' then
				clockCounter<=clockCounter-1;
			end if;
			
		end if;
		
	end process;
	
	readyBit : process (clk, rst) begin
	
		if rst='1' then
			ready<='1';
		elsif rising_edge(clk) then
			
			if start='1' then
				ready<='0';
			elsif clockCounter=0 then
				ready<='1';
			end if;
			
		end if;
		--idk
	end process;
	
	
	
end architecture;