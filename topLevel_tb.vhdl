library ieee;
use ieee.std_logic_1164.all;
use IEEE.NUMERIC_STD.all;


entity topLevel_tb is
generic(data_width : integer:=8);
end entity;


architecture tb of topLevel_tb is
	component topLevel is
		generic(
			data_width : integer:= 8;
			clkRate : integer:= 50000000;
			Baudrate : integer:= 115200
		);
		port(
			clk : in std_logic;
			rst : in std_logic;
		
			
			rs232_tx_pin : out std_logic;
			rs232_rx_pin : in std_logic
		);
	end component;
	
	signal clk : std_logic:='0';
	signal rst : std_logic;
	
	signal rs232_tx_pin : std_logic;
	signal rs232_rx_pin : std_logic;
	signal data : std_logic_vector(data_width-1 downto 0);
	signal dataFinal : std_logic_vector(data_width-1 downto 0);
begin
	
	topG : topLevel
	generic map(
		data_width=>data_width
	)
	port map(
		clk=>clk,
		rst=>rst,
		
		rs232_tx_pin=>rs232_tx_pin,
		rs232_rx_pin=>rs232_rx_pin
		);
	
	clk<= not(clk) after 10ns;
	
	dataCollection: process
	begin
		
		wait until falling_edge(rs232_tx_pin);

		wait for 4.7us;
		
		for i in 0 to 7 loop
			wait for 8.7us;
			data(i)<=rs232_tx_pin;
		end loop;

		wait for 8.7us;
		dataFinal<=data;
	end process;

	
	tb: process 
		variable transmitDataVector : std_logic_vector(data_width-1 downto 0);
		
		procedure transmit_character
		(
			constant transmit_data : in integer
		) is 
		begin
			transmitDataVector:=std_logic_vector(to_unsigned(transmit_data,data_width));
			
			
			rs232_rx_pin<='0';
			wait for 8.7us;
			
			for i in 0 to data_width-1 loop
				rs232_rx_pin<=transmitDataVector(i);
				wait for 8.7us;
			end loop;
			
			rs232_rx_pin<='1';
			wait for 8.7us;

			
			
		end procedure;
	begin
		rst<='1';
		rs232_rx_pin<='1';
		wait for 100ns;
		rst<='0';
		wait for 100ns;
		
		
		for i in 1 to 3 loop
			transmit_character(i);
			wait for 20us;
		end loop;
		
		
		wait;
	end process;
	
	
end architecture;