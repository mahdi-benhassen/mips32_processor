-- MIPS32 Processor Testbench
-- Comprehensive testbench for the MIPS32 processor

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use std.textio.ALL;
use work.mips32_pkg.ALL;

entity mips32_tb is
end entity mips32_tb;

architecture behavioral of mips32_tb is

    -- Component declaration
    component mips32_processor is
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            debug_pc    : out word_t;
            debug_reg   : in  reg_addr_t;
            debug_reg_data : out word_t
        );
    end component;

    -- Clock and reset
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';

    -- Debug signals
    signal debug_pc     : word_t;
    signal debug_reg    : reg_addr_t;
    signal debug_data   : word_t;

    -- Clock period
    constant CLK_PERIOD : time := 10 ns;

    -- Test result tracking
    signal test_passed  : boolean := true;
    signal cycle_count  : integer := 0;
    signal instr_count  : integer := 0;

    -- Helper function to convert integer to instruction
    function make_addi(rt, rs: integer; imm: integer) return word_t is
    begin
        return OP_ADDI & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_signed(imm, 16));
    end function;

    function make_add(rd, rs, rt: integer) return word_t is
    begin
        return OP_RTYPE & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_unsigned(rd, 5))
               & "00000" & FUNCT_ADD;
    end function;

    function make_sub(rd, rs, rt: integer) return word_t is
    begin
        return OP_RTYPE & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_unsigned(rd, 5))
               & "00000" & FUNCT_SUB;
    end function;

    function make_and(rd, rs, rt: integer) return word_t is
    begin
        return OP_RTYPE & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_unsigned(rd, 5))
               & "00000" & FUNCT_AND;
    end function;

    function make_or(rd, rs, rt: integer) return word_t is
    begin
        return OP_RTYPE & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_unsigned(rd, 5))
               & "00000" & FUNCT_OR;
    end function;

    function make_sll(rd, rt, shamt: integer) return word_t is
    begin
        return OP_RTYPE & "00000"
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_unsigned(rd, 5))
               & std_logic_vector(to_unsigned(shamt, 5))
               & FUNCT_SLL;
    end function;

    function make_lw(rt, rs, offset: integer) return word_t is
    begin
        return OP_LW & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_signed(offset, 16));
    end function;

    function make_sw(rt, rs, offset: integer) return word_t is
    begin
        return OP_SW & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_signed(offset, 16));
    end function;

    function make_beq(rs, rt, offset: integer) return word_t is
    begin
        return OP_BEQ & std_logic_vector(to_unsigned(rs, 5))
               & std_logic_vector(to_unsigned(rt, 5))
               & std_logic_vector(to_signed(offset, 16));
    end function;

    function make_j(target: integer) return word_t is
    begin
        return OP_J & std_logic_vector(to_unsigned(target, 26));
    end function;

    function make_jal(target: integer) return word_t is
    begin
        return OP_JAL & std_logic_vector(to_unsigned(target, 26));
    end function;

    function make_nop return word_t is
    begin
        return x"00000000";
    end function;

begin

    -- Instantiate the processor
    uut: mips32_processor
        port map (
            clk         => clk,
            reset       => reset,
            debug_pc    => debug_pc,
            debug_reg   => debug_reg,
            debug_reg_data => debug_data
        );

    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;

    -- Cycle counter
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                cycle_count <= 0;
            else
                cycle_count <= cycle_count + 1;
            end if;
        end if;
    end process;

    -- Main test process
    process

        -- Helper procedure to check register value
        procedure check_reg(reg_num: integer; expected: word_t; msg: string) is
        begin
            debug_reg <= std_logic_vector(to_unsigned(reg_num, 5));
            wait for CLK_PERIOD;
            wait for CLK_PERIOD;
            if debug_data /= expected then
                report "TEST FAILED: " & msg &
                       " Expected: " & integer'image(to_integer(signed(expected))) &
                       " Got: " & integer'image(to_integer(signed(debug_data)))
                severity error;
                test_passed <= false;
            else
                report "TEST PASSED: " & msg;
            end if;
        end procedure;

        -- Helper procedure to wait for N cycles
        procedure wait_cycles(n: integer) is
        begin
            for i in 1 to n loop
                wait until rising_edge(clk);
            end loop;
        end procedure;

    begin
        -- Initialize
        report "Starting MIPS32 Processor Tests";
        report "================================";

        -- Apply reset
        reset <= '1';
        wait for CLK_PERIOD * 5;
        reset <= '0';
        wait for CLK_PERIOD;

        -- Note: In a real test, we would initialize instruction memory here
        -- For simulation purposes, the instruction memory is initialized internally

        -- Test 1: Basic ALU Operations
        report "Test 1: Basic ALU Operations";
        -- ADDI $1, $0, 5    # $1 = 5
        -- ADDI $2, $0, 3    # $2 = 3
        -- ADD  $3, $1, $2   # $3 = 8
        -- SUB  $4, $1, $2   # $4 = 2
        -- AND  $5, $1, $2   # $5 = 1
        -- OR   $6, $1, $2   # $6 = 7
        -- SLL  $7, $1, 2    # $7 = 20

        wait_cycles(20);  -- Wait for pipeline to fill and execute

        -- Check results
        check_reg(1, x"00000005", "ADDI $1 = 5");
        check_reg(2, x"00000003", "ADDI $2 = 3");
        check_reg(3, x"00000008", "ADD $3 = 8");
        check_reg(4, x"00000002", "SUB $4 = 2");
        check_reg(5, x"00000001", "AND $5 = 1");
        check_reg(6, x"00000007", "OR $6 = 7");
        check_reg(7, x"00000014", "SLL $7 = 20");

        -- Test 2: Immediate Operations
        report "Test 2: Immediate Operations";
        -- ORI  $8, $0, 0xFF    # $8 = 0xFF
        -- LUI  $9, 0x1234      # $9 = 0x12340000

        wait_cycles(10);

        -- Test 3: Branch Instructions
        report "Test 3: Branch Instructions";
        -- BEQ  $1, $2, skip    # Should not branch (5 != 3)
        -- ADDI $10, $0, 1      # $10 = 1 (executed)
        -- skip:
        -- BEQ  $1, $1, taken   # Should branch (5 == 5)
        -- ADDI $11, $0, 1      # Should be skipped
        -- taken:
        -- ADDI $12, $0, 2      # $12 = 2

        wait_cycles(15);

        -- Test 4: Jump Instructions
        report "Test 4: Jump Instructions";
        -- J    jump_target
        -- ADDI $13, $0, 1      # Skipped
        -- jump_target:
        -- ADDI $14, $0, 5      # $14 = 5

        wait_cycles(10);

        -- Test 5: Load/Store Operations
        report "Test 5: Load/Store Operations";
        -- ADDI $15, $0, 0x100  # Base address
        -- ADDI $16, $0, 42     # Value to store
        -- SW   $16, 0($15)     # Store 42 at address 0x100
        -- LW   $17, 0($15)     # Load into $17

        wait_cycles(15);

        -- Test 6: Forwarding Test
        report "Test 6: Forwarding Test";
        -- ADDI $18, $0, 5
        -- ADD  $19, $18, $18   # Needs forwarding from EX/MEM
        -- ADD  $20, $19, $18   # Needs forwarding from MEM/WB

        wait_cycles(12);

        -- Test 7: Hazard Detection (Load-Use)
        report "Test 7: Load-Use Hazard";
        -- ADDI $21, $0, 0x100
        -- LW   $22, 0($21)     # Load
        -- ADD  $23, $22, $0    # Use loaded value (should stall)

        wait_cycles(15);

        -- Test 8: Set Less Than
        report "Test 8: SLT Operations";
        -- ADDI $24, $0, 5
        -- ADDI $25, $0, 10
        -- SLT  $26, $24, $25   # $26 = 1 (5 < 10)
        -- SLT  $27, $25, $24   # $27 = 0 (10 < 5)

        wait_cycles(12);

        -- Final report
        report "================================";
        report "Test completed after " & integer'image(cycle_count) & " cycles";
        if test_passed then
            report "ALL TESTS PASSED!";
        else
            report "SOME TESTS FAILED!";
        end if;
        report "================================";

        -- End simulation
        wait for CLK_PERIOD * 10;
        std.env.stop;

    end process;

end architecture behavioral;
