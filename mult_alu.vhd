LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY mult_alu IS
    GENERIC(
        M : INTEGER := 16;
        N : INTEGER := 16
    );
    PORT(
        CLK    : IN  STD_LOGIC;
        Reset  : IN  STD_LOGIC;
        A      : IN  STD_LOGIC_VECTOR(M - 1 DOWNTO 0);
        B      : IN  STD_LOGIC_VECTOR(N - 1 DOWNTO 0);
        MUL    : IN  STD_LOGIC;
        Result : OUT STD_LOGIC_VECTOR(M + N - 1 DOWNTO 0);
        IRQ    : OUT STD_LOGIC
    );
END mult_alu;

ARCHITECTURE behavior OF mult_alu IS
BEGIN
    PROCESS(CLK, Reset)
        CONSTANT M_ZEROS : STD_LOGIC_VECTOR(M - 1 DOWNTO 0) := (OTHERS => '0');
        CONSTANT N_ZEROS : STD_LOGIC_VECTOR(N - 1 DOWNTO 0) := (OTHERS => '0');
        VARIABLE o, p, q : STD_LOGIC_VECTOR(M + N + 1 DOWNTO 0);
        VARIABLE Jn      : STD_LOGIC_VECTOR(M - 1 DOWNTO 0);
    BEGIN
        IF Reset = '1' THEN
            Result <= (OTHERS => '0');
            IRQ    <= '0';
        ELSIF rising_edge(CLK) THEN
            IF MUL = '1' THEN
                o := (OTHERS => '0');
                p := (OTHERS => '0');
                q := (OTHERS => '0');
                IF (A /= M_ZEROS AND B /= N_ZEROS) THEN
                    o(M + N DOWNTO N + 1) := A;
                    o(M + N + 1)          := A(M - 1);
                    Jn := (NOT A) + 1;
                    p(M + N DOWNTO N + 1) := Jn;
                    p(M + N + 1)          := NOT(A(M - 1));
                    q(N DOWNTO 1) := B;
                    FOR i IN 1 TO N LOOP
                        IF (q(1 DOWNTO 0) = "01") THEN
                            q := q + o;
                        ELSIF (q(1 DOWNTO 0) = "10") THEN
                            q := q + p;
                        END IF;
                        q(M + N DOWNTO 0) := q(M + N + 1 DOWNTO 1);
                    END LOOP;
                END IF;
                Result <= q(M + N DOWNTO 1);
                IRQ    <= '1';
            ELSE
                IRQ <= '0';
            END IF;
        END IF;
    END PROCESS;
END behavior;
