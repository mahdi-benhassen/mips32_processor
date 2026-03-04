-- MIPS32 Arithmetic Logic Unit (ALU)
-- Performs arithmetic and logical operations
-- Supports: ADD, SUB, AND, OR, XOR, NOR, SLT, SLTU, SLL, SRL, SRA, LUI, MULT, DIV

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity alu is
    port (
        -- Operands
        operand_a   : in  word_t;
        operand_b   : in  word_t;
        -- Control
        alu_control : in  std_logic_vector(3 downto 0);
        shamt       : in  std_logic_vector(4 downto 0);
        -- Results
        alu_result  : out word_t;
        zero        : out std_logic;
        overflow    : out std_logic;
        -- Multiplication/Division results
        hi          : out word_t;
        lo          : out word_t;
        -- Status
        busy        : out std_logic
    );
end entity alu;

architecture behavioral of alu is
    signal result      : word_t;
    signal mult_result : signed(63 downto 0);
    signal multu_result: unsigned(63 downto 0);
    signal hi_reg      : word_t := (others => '0');
    signal lo_reg      : word_t := (others => '0');
    signal div_busy    : std_logic := '0';
    signal div_counter : integer range 0 to 32;

    -- Signed operands for arithmetic
    signal signed_a    : signed(31 downto 0);
    signal signed_b    : signed(31 downto 0);
    signal unsigned_a  : unsigned(31 downto 0);
    signal unsigned_b  : unsigned(31 downto 0);

    -- Overflow detection signals
    signal add_overflow : std_logic;
    signal sub_overflow : std_logic;

begin
    -- Type conversions
    signed_a   <= signed(operand_a);
    signed_b   <= signed(operand_b);
    unsigned_a <= unsigned(operand_a);
    unsigned_b <= unsigned(operand_b);

    -- ALU result computation (combinational)
    process(operand_a, operand_b, alu_control, shamt, signed_a, signed_b, unsigned_a, unsigned_b, hi_reg, lo_reg)
        variable shift_amount : integer range 0 to 31;
    begin
        -- Default result
        result <= (others => '0');

        case alu_control is
            when ALU_ADD =>
                result <= std_logic_vector(signed_a + signed_b);

            when ALU_SUB =>
                result <= std_logic_vector(signed_a - signed_b);

            when ALU_AND =>
                result <= operand_a and operand_b;

            when ALU_OR =>
                result <= operand_a or operand_b;

            when ALU_XOR =>
                result <= operand_a xor operand_b;

            when ALU_NOR =>
                result <= operand_a nor operand_b;

            when ALU_SLT =>
                if signed_a < signed_b then
                    result <= x"00000001";
                else
                    result <= (others => '0');
                end if;

            when ALU_SLTU =>
                if unsigned_a < unsigned_b then
                    result <= x"00000001";
                else
                    result <= (others => '0');
                end if;

            when ALU_SLL =>
                shift_amount := to_integer(unsigned(shamt));
                result <= std_logic_vector(shift_left(unsigned(operand_b), shift_amount));

            when ALU_SRL =>
                shift_amount := to_integer(unsigned(shamt));
                result <= std_logic_vector(shift_right(unsigned(operand_b), shift_amount));

            when ALU_SRA =>
                shift_amount := to_integer(unsigned(shamt));
                result <= std_logic_vector(shift_right(signed(operand_b), shift_amount));

            when ALU_LUI =>
                result <= operand_b(15 downto 0) & x"0000";

            when others =>
                result <= (others => '0');
        end case;
    end process;

    -- Multiplication result (combinational for synthesis, sequential in real impl)
    mult_result  <= signed_a * signed_b;
    multu_result <= unsigned_a * unsigned_b;

    -- Multiplication/Division sequential process
    process(clk)
    begin
        if rising_edge(clk) then
            case alu_control is
                when ALU_MULT =>
                    hi_reg <= std_logic_vector(mult_result(63 downto 32));
                    lo_reg <= std_logic_vector(mult_result(31 downto 0));

                when ALU_MULTU =>
                    hi_reg <= std_logic_vector(multu_result(63 downto 32));
                    lo_reg <= std_logic_vector(multu_result(31 downto 0));

                when others =>
                    null;
            end case;
        end if;
    end process;

    -- Overflow detection for ADD and SUB
    add_overflow <= (operand_a(31) and operand_b(31) and not result(31)) or
                    (not operand_a(31) and not operand_b(31) and result(31))
                    when alu_control = ALU_ADD else '0';

    sub_overflow <= (operand_a(31) and not operand_b(31) and not result(31)) or
                    (not operand_a(31) and operand_b(31) and result(31))
                    when alu_control = ALU_SUB else '0';

    overflow <= add_overflow or sub_overflow;

    -- Output assignments
    alu_result <= result;
    hi <= hi_reg;
    lo <= lo_reg;
    zero <= '1' when result = x"00000000" else '0';
    busy <= div_busy;

end architecture behavioral;
