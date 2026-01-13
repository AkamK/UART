library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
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
	
end entity;


architecture rtl of uart_tx is
	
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
	
	
	component baudclk is
		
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
	end component;
		
		
		
		constant numberOfClocks : integer:=dataLength+2;
		signal BaudClkOut : std_logic;
		signal txPacket : std_logic_vector(dataLength+1 downto 0);
		
begin
		
		txPacket<='1' & dIn & '0';
		serialName : serialiser
			generic map(
				dataLength => dataLength+2
			)
			port map(
				
				clk =>clk,
				rst=>rst,
				
				load => txStart,
				shiftEn => BaudClkOut,
				dIn => txPacket,
				dOut => dOut
			);
	
		baudclkInstance : baudclk 
			generic map(
					numberOfClocks    =>numberOfClocks,
					clkRate 		  =>clkRate,
					Baudrate 		  =>Baudrate,
					reciever =>false
			)
			port map(
				clk => clk, -- 50 MHz
				rst => rst,
				start => txStart,
				BaudClkOut => BaudClkOut,
				Ready => txReady
			);
		
end architecture;

