LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY add_alu IS
    PORT(
        CLK      : IN  STD_LOGIC;
        Reset    : IN  STD_LOGIC;
        A        : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        B        : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        ADD      : IN  STD_LOGIC;
        Result   : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        Overflow : OUT STD_LOGIC;
        IRQ      : OUT STD_LOGIC
    );
END add_alu;

ARCHITECTURE Behavior OF add_alu IS
    SIGNAL Sum : STD_LOGIC_VECTOR(16 DOWNTO 0);
BEGIN
    PROCESS(CLK, Reset)
    BEGIN
        IF Reset = '1' THEN
            Result   <= (OTHERS => '0');
            IRQ      <= '0';
            Overflow <= '0';
            Sum      <= (OTHERS => '0');
        ELSIF rising_edge(CLK) THEN
            IF ADD = '1' THEN
                Sum      <= ('0' & A) + ('0' & B);
                Result   <= (31 DOWNTO 17 => '0') & Sum(16) &
                            STD_LOGIC_VECTOR(Sum(15 DOWNTO 0));
                Overflow <= Sum(16) XOR A(15) XOR B(15) XOR Sum(15);
                IRQ      <= '1';
            ELSE
                IRQ <= '0';
            END IF;
        END IF;
    END PROCESS;
END Behavior;
