

library ieee;
use ieee.std_logic_1164.all;

entity uart_rx is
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
	
end entity;

architecture rtl of uart_rx is
	
	
	component synchroniser is
	
		port(
			clk: in std_logic;
			rst: in std_logic;
			
			asynchronousInput : in std_logic;
			synchronousOutput : out std_logic
		);
		
	end component;
	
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
	
	component edgeDetector is 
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
	
	
	
	
	signal synchronousOutput: std_logic;
	
	signal ready_edge  : std_logic;
	signal BaudClkOut  : std_logic;
	signal uart_rdy    : std_logic;
	signal start    : std_logic;
	
	
	type states is (idle, receiving, assert_irq);
	
	signal currentState : states;
	
begin
	
	sync : synchroniser
		port map(
			clk=>clk,
			rst=>rst,
			
			asynchronousInput=>asynchronousInput,
			synchronousOutput=>synchronousOutput
		);
		
	detectStart: edgeDetector
		generic map (
			defaultState=>'1',
			typeOfEdge =>'N' -- 'P' for positive, 'N' for negative
		)
		port map(
			
			clk=>clk,
			rst=>rst,
				
			dIn =>synchronousOutput,
			ready =>ready_edge--when to start shit
		);
	
	
	shiftRegister : shiftReg
		generic map(
			chainLength =>data_width,
			shiftDirection =>'R'
		)
		port map(
		
			clk=>clk,
			rst=>rst,
			
			shiftEn =>BaudClkOut,
			dIn =>synchronousOutput,
			dOut =>dOut
			
		);
	
	baudclkInstance : baudclk 
	generic map(
			numberOfClocks    =>data_width+1,--capture start bit as well
			clkRate 		  =>clkRate,
			Baudrate 		  =>Baudrate,
			reciever =>true
	)
	port map(
		clk => clk, -- 50 MHz
		rst => rst,
		
		start => start,--asserted by statemachine
		BaudClkOut => BaudClkOut,
		Ready => uart_rdy
	);
	
	stateMachine : process(clk,rst)
	begin
		
		if rst='1' then
			start<='0';
			uart_irq<='0';
			currentState<=idle;
		elsif rising_edge(clk) then
			
			if uart_irq_clear='1' then
				uart_irq<='0';
			end if;
			
			case (currentState) is
			when idle=>
				if ready_edge='1' then
					currentState<=receiving;
					start<='1';
				end if;
			when receiving=>
			
				start<='0';
				if uart_rdy='1' and start<='0' then
					currentState<=assert_irq;
				end if;
				
			when assert_irq=>
			
				uart_irq<='1';
			   currentState<=idle;
				
			when others=>
				currentState<=idle;
			
			
			end case;
			
		end if;
		
	end process;
	
	
	
end architecture;