library ieee;
use ieee.std_logic_1164.all;

entity shiftReg_tb is	
end entity;

architecture tb of shiftReg_tb is
	component shiftReg is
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
	end component;
	
	constant chainLength : integer:= 10;
	constant shiftDirection : character:= 'R';
	
	signal clk : std_logic;
	signal rst : std_logic;
	
	signal shiftEn  : std_logic;
	signal dIn  	: std_logic;
	signal dOut     : std_logic_vector(chainLength-1 downto 0);
	
begin
	
	shiftRegister : shiftReg
		generic map(
			chainLength =>chainLength,
			shiftDirection =>shiftDirection
		)
		port map(
		
			clk=>clk,
			rst=>rst,
			shiftEn =>shiftEn,
			dIn =>dIn,
			dOut =>dOut
			
		);

	clkgen : process
	begin
		
		clk<='0';
		wait for 10ns;
		clk<='1';
		wait for 10ns;

	end process;
	
	testbench : process
	begin
		
		rst<='1';
		dIn<='0';
		shiftEn<='0';
		wait for 100ns;
		
		wait until rising_edge(clk);
		rst<='0';
		shiftEn<='1';
		dIn<='0';--start bit
		wait until rising_edge(clk);
		shiftEn<='0';

		for i in 0 to 1 loop
			for i in 0 to 2 loop
				wait until rising_edge(clk);
				shiftEn<='1';
				dIn<='0';
				wait until rising_edge(clk);
				shiftEn<='0';
			end loop;

			wait until rising_edge(clk);
			shiftEn<='1';
			dIn<='1';
			wait until rising_edge(clk);
			shiftEn<='0';
		end loop;

		wait until rising_edge(clk);
		shiftEn<='1';
		dIn<='1';--stop bit
		wait until rising_edge(clk);
		shiftEn<='0';
		wait;

	end process;
end architecture;