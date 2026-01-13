library ieee;
use ieee.std_logic_1164.all;


entity topLevel is
	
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
end entity;


architecture rtl of topLevel is 
	

	component uart_rx is
		generic(
			data_width : integer:=8;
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

	
	
	signal parallelData : std_logic_vector(data_width-1 downto 0);
	signal uart_irq : std_logic;
	
	
	signal txStart : std_logic;
	signal txReady : std_logic;
	
	type stateMachineStates is (idle, startTransmitter);
	signal currentState : stateMachineStates;

begin
	receiver: uart_rx 
		generic map(
			data_width =>data_width,
			clkRate =>clkRate,
			Baudrate =>Baudrate
		)
		port map(
		
			clk=>clk,
			rst=>rst,
			
			asynchronousInput => rs232_rx_pin,
			
			
			dOut =>parallelData,
			
			uart_irq =>uart_irq,
			uart_irq_clear =>txStart
		);
		
	
	transciever: uart_tx
		generic map(
			dataLength => data_width,
			clkRate =>clkRate,
			Baudrate =>Baudrate
		)
		port map(
			
			clk=>clk,
			rst=>rst,
			
			--serialiser
			dIn  =>parallelData,
			dOut =>rs232_tx_pin,
			
			--baudclk
			txStart =>txStart,
			txReady =>txReady
			
		);
		
		
		statemachine : process(clk,rst)
		
		begin
			if rst='1' then 
				currentState<=idle;
				txStart<='0';
			elsif rising_edge(clk) then
				case currentState is
					
					when idle=> 
						
						
						if uart_irq='1' and txReady='1' then
							currentState<=startTransmitter;
							txStart<='1';
						end if;
					when startTransmitter=>
						
						txStart<='0';
						currentState<=idle;
		
					when others=>currentState<=idle;
				end case;
			end if;
			
		end process;
	
	
end architecture;