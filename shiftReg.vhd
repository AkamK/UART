library ieee;
use ieee.std_logic_1164.all;

entity shiftReg is

	generic(
		chainLength : integer:= 10;
		shiftDirection : character --'L' for left, 'R' for right
	);
	
	port(
	
		clk: in std_logic;
		rst: in std_logic;
		
		
		shiftEn : in std_logic;
		dIn : in std_logic;
		dOut : out std_logic_vector(chainLength-1 downto 0)
		
	);
	
	
end entity;



--load in ones
architecture rtl of shiftReg is
	--need internal shift register
	signal internalShift : std_logic_vector(chainLength-1 downto 0);
	
begin
	
	--put this outside 
	dOut<=internalShift;
	
	shiftRight : if shiftDirection='R' generate
		shiftReg : process(clk,rst)
		begin
			if rst='1' then
				internalShift<=(others=>'0');--rest it all to 0, 0 data
				
			elsif rising_edge(clk) then
				
				if(shiftEn ='1') then
						internalShift<=dIn & internalShift(internalShift'left downto 1);
				end if;
			end if;
		end process;
	end generate;
	
	shiftLeft : if shiftDirection='L' generate
		shiftReg : process(clk,rst)
		begin
			if rst='1' then
				internalShift<=(others=>'0');--rest it all to 0, 0 data
				
			elsif rising_edge(clk) then
				
				if(shiftEn ='1') then
						internalShift<=internalShift(internalShift'left-1 downto 0) & dIn;
				end if;
			end if;
		end process;
	end generate;

end architecture;