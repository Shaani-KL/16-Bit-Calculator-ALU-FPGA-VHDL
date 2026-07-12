LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.std_logic_signed.ALL;

ENTITY calc_alu IS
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
END calc_alu;

ARCHITECTURE structural OF calc_alu IS

    COMPONENT add_alu IS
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
    END COMPONENT;

    COMPONENT sub_alu IS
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
    END COMPONENT;

    COMPONENT mult_alu IS
        GENERIC(
            M : INTEGER := 16;
            N : INTEGER := 16
        );
        PORT(
            CLK    : IN  STD_LOGIC;
            Reset  : IN  STD_LOGIC;
            A      : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            B      : IN  STD_LOGIC_VECTOR(15 DOWNTO 0);
            MUL    : IN  STD_LOGIC;
            Result : OUT STD_LOGIC_VECTOR(31 DOWNTO 0);
            IRQ    : OUT STD_LOGIC
        );
    END COMPONENT;

    COMPONENT div_alu IS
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
    END COMPONENT;

    SIGNAL operand_A    : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL operand_B    : STD_LOGIC_VECTOR(15 DOWNTO 0);
    SIGNAL add_result   : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL sub_result   : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL mul_result   : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL div_result   : STD_LOGIC_VECTOR(31 DOWNTO 0);
    SIGNAL add_irq      : STD_LOGIC;
    SIGNAL sub_irq      : STD_LOGIC;
    SIGNAL mul_irq      : STD_LOGIC;
    SIGNAL div_irq      : STD_LOGIC;
    SIGNAL add_overflow : STD_LOGIC;
    SIGNAL sub_overflow : STD_LOGIC;
    SIGNAL div_zero     : STD_LOGIC;

BEGIN

    LATCH : PROCESS(CLK, Reset)
    BEGIN
        IF Reset = '1' THEN
            operand_A <= (OTHERS => '0');
            operand_B <= (OTHERS => '0');
        ELSIF rising_edge(CLK) THEN
            IF equal = '1' THEN
                operand_A <= Input;
            END IF;
            IF (ADD = '1' OR SUB = '1' OR MUL = '1' OR DIV = '1') THEN
                operand_B <= Input;
            END IF;
        END IF;
    END PROCESS;

    ADD_UNIT : add_alu
        PORT MAP(
            CLK      => CLK,
            Reset    => Reset,
            A        => operand_A,
            B        => operand_B,
            ADD      => ADD,
            Result   => add_result,
            Overflow => add_overflow,
            IRQ      => add_irq
        );

    SUB_UNIT : sub_alu
        PORT MAP(
            CLK      => CLK,
            Reset    => Reset,
            A        => operand_A,
            B        => operand_B,
            SUB      => SUB,
            Result   => sub_result,
            Overflow => sub_overflow,
            IRQ      => sub_irq
        );

    MUL_UNIT : mult_alu
        PORT MAP(
            CLK    => CLK,
            Reset  => Reset,
            A      => operand_A,
            B      => operand_B,
            MUL    => MUL,
            Result => mul_result,
            IRQ    => mul_irq
        );

    DIV_UNIT : div_alu
        PORT MAP(
            CLK      => CLK,
            Reset    => Reset,
            A_in     => operand_A,
            B_in     => operand_B,
            DIV      => DIV,
            Result   => div_result,
            IRQ      => div_irq,
            DIV_ZERO => div_zero
        );

    Result <= add_result WHEN ADD = '1' ELSE
              sub_result WHEN SUB = '1' ELSE
              mul_result WHEN MUL = '1' ELSE
              div_result WHEN DIV = '1' ELSE
              (OTHERS => '0');

    IRQ <= add_irq OR sub_irq OR mul_irq OR div_irq;

END structural;
