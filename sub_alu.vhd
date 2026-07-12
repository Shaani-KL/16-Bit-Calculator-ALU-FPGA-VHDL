LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY sub_alu IS
    PORT(
        CLK      : IN  STD_LOGIC;
        Reset    : IN  STD_LOGIC;
        A        : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        B        : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        SUB      : IN  STD_LOGIC;
        Result   : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        Overflow : OUT STD_LOGIC;
        IRQ      : OUT STD_LOGIC
    );
END sub_alu;

ARCHITECTURE Behavior OF sub_alu IS
    SIGNAL Diff : STD_LOGIC_VECTOR(16 DOWNTO 0);
BEGIN
    PROCESS(CLK, Reset)
    BEGIN
        IF Reset = '1' THEN
            Result   <= (OTHERS => '0');
            IRQ      <= '0';
            Overflow <= '0';
            Diff     <= (OTHERS => '0');
        ELSIF rising_edge(CLK) THEN
            IF SUB = '1' THEN
                Diff     <= ('0' & A) - ('0' & B);
                Result   <= (31 DOWNTO 17 => Diff(15)) & Diff(16) &
                            STD_LOGIC_VECTOR(Diff(15 DOWNTO 0));
                Overflow <= Diff(16) XOR A(15) XOR B(15) XOR Diff(15);
                IRQ      <= '1';
            ELSE
                IRQ <= '0';
            END IF;
        END IF;
    END PROCESS;
END Behavior;
