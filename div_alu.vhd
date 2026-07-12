LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY div_alu IS
    PORT(
        CLK      : IN  STD_LOGIC;
        Reset    : IN  STD_LOGIC;
        A_in     : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        B_in     : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
        DIV      : IN  STD_LOGIC;
        Result   : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
        IRQ      : OUT STD_LOGIC;
        DIV_ZERO : OUT STD_LOGIC
    );
END div_alu;

ARCHITECTURE Behavioral OF div_alu IS

    TYPE state_t IS (
        idle_state, initial_state, shift_left, shift_left_prime,
        split_AQ, A_minus_M, assign_Q0, restore_A,
        decrease_N, check_if_N_is_ZERO, finish_state
    );

    SIGNAL state      : state_t := idle_state;
    SIGNAL next_state : state_t := idle_state;
    SIGNAL AQ         : STD_LOGIC_VECTOR(47 DOWNTO 0);
    SIGNAL A_temp     : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL Q_temp     : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL M_reg      : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL N          : STD_LOGIC_VECTOR(5 DOWNTO 0);

BEGIN

    CMB : PROCESS(state, A_in, B_in, DIV, A_temp, Q_temp, AQ, N, M_reg)
    BEGIN
        next_state <= state;
        IRQ        <= '0';
        DIV_ZERO   <= '0';

        CASE state IS
            WHEN idle_state =>
                IRQ      <= '0';
                DIV_ZERO <= '0';
                IF DIV = '1' THEN
                    IF B_in = "0000000000000000" THEN
                        DIV_ZERO   <= '1';
                        next_state <= idle_state;
                    ELSE
                        next_state <= initial_state;
                    END IF;
                END IF;

            WHEN initial_state =>
                N          <= "100000";
                A_temp     <= (OTHERS => '0');
                Q_temp     <= "0000000000000000" & A_in;
                M_reg      <= B_in;
                next_state <= shift_left;

            WHEN shift_left =>
                AQ         <= A_temp & Q_temp;
                next_state <= shift_left_prime;

            WHEN shift_left_prime =>
                AQ         <= AQ(46 DOWNTO 0) & '0';
                next_state <= split_AQ;

            WHEN split_AQ =>
                A_temp     <= AQ(47 DOWNTO 32);
                Q_temp     <= AQ(31 DOWNTO 0);
                next_state <= A_minus_M;

            WHEN A_minus_M =>
                A_temp     <= A_temp - M_reg;
                next_state <= assign_Q0;

            WHEN assign_Q0 =>
                IF A_temp(15) = '1' THEN
                    Q_temp(0)  <= '0';
                    next_state <= restore_A;
                ELSE
                    Q_temp(0)  <= '1';
                    next_state <= decrease_N;
                END IF;

            WHEN restore_A =>
                A_temp     <= A_temp + M_reg;
                next_state <= decrease_N;

            WHEN decrease_N =>
                N          <= N - "000001";
                next_state <= check_if_N_is_ZERO;

            WHEN check_if_N_is_ZERO =>
                IF N = "000000" THEN
                    next_state <= finish_state;
                ELSE
                    next_state <= shift_left;
                END IF;

            WHEN finish_state =>
                Result     <= A_temp & Q_temp(15 DOWNTO 0);
                IRQ        <= '1';
                next_state <= idle_state;

        END CASE;
    END PROCESS;

    REG : PROCESS(CLK, Reset)
    BEGIN
        IF Reset = '1' THEN
            state <= idle_state;
        ELSIF rising_edge(CLK) THEN
            state <= next_state;
        END IF;
    END PROCESS;

END Behavioral;
