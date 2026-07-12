LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY system_top IS
    PORT(
        clk   : IN  STD_LOGIC;
        reset : IN  STD_LOGIC;
        KEY1  : IN  STD_LOGIC;
        LED   : OUT STD_LOGIC_VECTOR(7 DOWNTO 0)
    );
END system_top;

ARCHITECTURE behavioral OF system_top IS

    COMPONENT calc_alu IS
        PORT(
            Input  : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            equal  : IN  STD_LOGIC;
            ADD    : IN  STD_LOGIC;
            MUL    : IN  STD_LOGIC;
            SUB    : IN  STD_LOGIC;
            DIV    : IN  STD_LOGIC;
            CLK    : IN  STD_LOGIC;
            Reset  : IN  STD_LOGIC;
            IRQ    : OUT STD_LOGIC;
            Result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0)
        );
    END COMPONENT;

    SIGNAL reset_internal : STD_LOGIC;
    SIGNAL alu_result     : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL alu_irq        : STD_LOGIC;
    SIGNAL alu_input      : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL alu_add        : STD_LOGIC;
    SIGNAL alu_sub        : STD_LOGIC;
    SIGNAL alu_mul        : STD_LOGIC;
    SIGNAL alu_div        : STD_LOGIC;
    SIGNAL alu_equal      : STD_LOGIC;
    SIGNAL test_case      : INTEGER RANGE 0 TO 3 := 0;
    SIGNAL key1_prev      : STD_LOGIC := '1';
    SIGNAL key1_edge      : STD_LOGIC := '0';
    SIGNAL trigger        : STD_LOGIC := '0';
    SIGNAL trig_count     : INTEGER RANGE 0 TO 1000 := 0;

BEGIN

    reset_internal <= NOT reset;

    ALU_UNIT : calc_alu
        PORT MAP(
            Input  => alu_input,
            equal  => alu_equal,
            ADD    => alu_add,
            MUL    => alu_mul,
            SUB    => alu_sub,
            DIV    => alu_div,
            CLK    => clk,
            Reset  => reset_internal,
            IRQ    => alu_irq,
            Result => alu_result
        );

    LED <= alu_result(7 DOWNTO 0);

    PROCESS(clk, reset_internal)
    BEGIN
        IF reset_internal = '1' THEN
            key1_prev <= '1';
            key1_edge <= '0';
            test_case <= 0;
        ELSIF rising_edge(clk) THEN
            key1_prev <= KEY1;
            key1_edge <= '0';
            IF KEY1 = '0' AND key1_prev = '1' THEN
                key1_edge <= '1';
                IF test_case = 3 THEN
                    test_case <= 0;
                ELSE
                    test_case <= test_case + 1;
                END IF;
            END IF;
        END IF;
    END PROCESS;

    PROCESS(clk, reset_internal)
    BEGIN
        IF reset_internal = '1' THEN
            alu_input  <= (OTHERS => '0');
            alu_add    <= '0';
            alu_sub    <= '0';
            alu_mul    <= '0';
            alu_div    <= '0';
            alu_equal  <= '0';
            trigger    <= '0';
            trig_count <= 0;
        ELSIF rising_edge(clk) THEN
            alu_add   <= '0';
            alu_sub   <= '0';
            alu_mul   <= '0';
            alu_div   <= '0';
            alu_equal <= '0';

            IF key1_edge = '1' THEN
                trigger    <= '1';
                trig_count <= 0;
                CASE test_case IS
                    WHEN 0 =>
                        alu_input <= "0000000000000101";
                        alu_add   <= '1';
                    WHEN 1 =>
                        alu_input <= "0000000000001010";
                        alu_sub   <= '1';
                    WHEN 2 =>
                        alu_input <= "0000000000000100";
                        alu_mul   <= '1';
                    WHEN 3 =>
                        alu_input <= "0000000000001100";
                        alu_div   <= '1';
                    WHEN OTHERS => NULL;
                END CASE;
            END IF;

            IF trigger = '1' THEN
                alu_equal <= '1';
                IF trig_count = 1000 THEN
                    trigger    <= '0';
                    alu_equal  <= '0';
                    trig_count <= 0;
                ELSE
                    trig_count <= trig_count + 1;
                END IF;
            END IF;
        END IF;
    END PROCESS;

END behavioral;
