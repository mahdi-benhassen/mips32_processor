-- MIPS32 Processor Testbench with Test Programs
-- Testbench that loads actual programs into instruction memory

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use STD.TEXTIO.ALL;
use work.mips32_pkg.ALL;

entity mips32_tb_with_programs is
end entity mips32_tb_with_programs;

architecture behavioral of mips32_tb_with_programs is

    -- Component declaration for processor with initialized memory
    component mips32_processor_full is
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            -- Memory initialization
            prog_addr   : in  word_t;
            prog_data   : in  word_t;
            prog_we     : in  std_logic;
            -- Debug
            debug_pc    : out word_t;
            debug_reg   : in  reg_addr_t;
            debug_data  : out word_t;
            test_done   : out std_logic
        );
    end component;

    -- Clock and reset
    signal clk      : std_logic := '0';
    signal reset    : std_logic := '1';

    -- Memory initialization signals
    signal prog_addr : word_t := (others => '0');
    signal prog_data : word_t := (others => '0');
    signal prog_we   : std_logic := '0';

    -- Debug signals
    signal debug_pc     : word_t;
    signal debug_reg    : reg_addr_t;
    signal debug_data   : word_t;
    signal test_done    : std_logic;

    -- Clock period
    constant CLK_PERIOD : time := 10 ns;

    -- Maximum simulation time
    constant MAX_CYCLES : integer := 1000;

    -- Helper type for instruction memory
    type instr_array is array (0 to 255) of word_t;

    -- Function to create instructions
    function op_add(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100000";
    end function;

    function op_addi(rt, rs, imm: integer) return word_t is
    begin
        return "001000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_signed(imm, 16));
    end function;

    function op_sub(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100010";
    end function;

    function op_and(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100100";
    end function;

    function op_or(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100101";
    end function;

    function op_nor(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100111";
    end function;

    function op_xor(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "100110";
    end function;

    function op_slt(rd, rs, rt: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "101010";
    end function;

    function op_sll(rd, rt, shamt: integer) return word_t is
    begin
        return "000000" & "00000" &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               std_logic_vector(to_unsigned(shamt, 5)) &
               "000000";
    end function;

    function op_srl(rd, rt, shamt: integer) return word_t is
    begin
        return "000000" & "00000" &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               std_logic_vector(to_unsigned(shamt, 5)) &
               "000010";
    end function;

    function op_sra(rd, rt, shamt: integer) return word_t is
    begin
        return "000000" & "00000" &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(rd, 5)) &
               std_logic_vector(to_unsigned(shamt, 5)) &
               "000011";
    end function;

    function op_ori(rt, rs, imm: integer) return word_t is
    begin
        return "001101" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(imm, 16));
    end function;

    function op_andi(rt, rs, imm: integer) return word_t is
    begin
        return "001100" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(imm, 16));
    end function;

    function op_xori(rt, rs, imm: integer) return word_t is
    begin
        return "001110" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(imm, 16));
    end function;

    function op_lui(rt, imm: integer) return word_t is
    begin
        return "001111" & "00000" &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_unsigned(imm, 16));
    end function;

    function op_lw(rt, rs, offset: integer) return word_t is
    begin
        return "100011" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_signed(offset, 16));
    end function;

    function op_sw(rt, rs, offset: integer) return word_t is
    begin
        return "101011" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_signed(offset, 16));
    end function;

    function op_beq(rs, rt, offset: integer) return word_t is
    begin
        return "000100" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_signed(offset, 16));
    end function;

    function op_bne(rs, rt, offset: integer) return word_t is
    begin
        return "000101" & std_logic_vector(to_unsigned(rs, 5)) &
               std_logic_vector(to_unsigned(rt, 5)) &
               std_logic_vector(to_signed(offset, 16));
    end function;

    function op_j(target: integer) return word_t is
    begin
        return "000010" & std_logic_vector(to_unsigned(target, 26));
    end function;

    function op_jal(target: integer) return word_t is
    begin
        return "000011" & std_logic_vector(to_unsigned(target, 26));
    end function;

    function op_jr(rs: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               "0000000000" &
               "00000" & "001000";
    end function;

    function op_jalr(rd, rs: integer) return word_t is
    begin
        return "000000" & std_logic_vector(to_unsigned(rs, 5)) &
               "00000" &
               std_logic_vector(to_unsigned(rd, 5)) &
               "00000" & "001001";
    end function;

    function nop return word_t is
    begin
        return x"00000000";
    end function;

    -- Test programs
    -- Program 1: Basic Arithmetic Test
    constant prog_basic_arith : instr_array := (
        -- Initialize registers
        op_addi(1, 0, 5),      -- $1 = 5
        op_addi(2, 0, 3),      -- $2 = 3
        -- Test R-type operations
        op_add(3, 1, 2),       -- $3 = 5 + 3 = 8
        op_sub(4, 1, 2),       -- $4 = 5 - 3 = 2
        op_and(5, 1, 2),       -- $5 = 5 & 3 = 1
        op_or(6, 1, 2),        -- $6 = 5 | 3 = 7
        op_xor(7, 1, 2),       -- $7 = 5 ^ 3 = 6
        op_nor(8, 1, 2),       -- $8 = ~(5 | 3) = -8
        -- Test I-type operations
        op_ori(9, 0, 255),     -- $9 = 255
        op_andi(10, 9, 15),    -- $10 = 255 & 15 = 15
        op_xori(11, 9, 255),   -- $11 = 255 ^ 255 = 0
        op_lui(12, 4660),      -- $12 = 0x12340000
        -- Test shifts
        op_sll(13, 1, 2),      -- $13 = 5 << 2 = 20
        op_srl(14, 1, 1),      -- $14 = 5 >> 1 = 2
        -- Test SLT
        op_slt(15, 1, 2),      -- $15 = (5 < 3) = 0
        op_slt(16, 2, 1),      -- $16 = (3 < 5) = 1
        others => nop
    );

    -- Program 2: Memory Test
    constant prog_memory : instr_array := (
        op_addi(1, 0, 256),    -- $1 = 0x100 (base address)
        op_addi(2, 0, 42),     -- $2 = 42 (value to store)
        op_addi(3, 0, 100),    -- $3 = 100 (another value)
        op_sw(2, 1, 0),        -- MEM[0x100] = 42
        op_sw(3, 1, 4),        -- MEM[0x104] = 100
        op_lw(4, 1, 0),        -- $4 = MEM[0x100] = 42
        op_lw(5, 1, 4),        -- $5 = MEM[0x104] = 100
        -- Test load-use forwarding
        op_lw(6, 1, 0),        -- $6 = MEM[0x100]
        op_add(7, 6, 6),       -- $7 = $6 + $6 (should use forwarded value)
        others => nop
    );

    -- Program 3: Branch Test
    constant prog_branch : instr_array := (
        op_addi(1, 0, 5),      -- $1 = 5
        op_addi(2, 0, 5),      -- $2 = 5
        op_addi(3, 0, 3),      -- $3 = 3
        op_beq(1, 2, 1),       -- if ($1 == $2) skip next instruction
        op_addi(4, 0, 1),      -- This should be skipped
        -- label:
        op_addi(5, 0, 10),     -- $5 = 10 (executed)
        op_bne(1, 3, 1),       -- if ($1 != $3) skip next instruction
        op_addi(6, 0, 1),      -- This should be skipped
        op_addi(7, 0, 20),     -- $7 = 20 (executed)
        others => nop
    );

    -- Program 4: Jump Test
    constant prog_jump : instr_array := (
        op_addi(1, 0, 1),      -- $1 = 1 (will be overwritten by link)
        op_jal(5),             -- Call subroutine at PC 20 (sets $31)
        op_addi(2, 0, 100),    -- $2 = 100 (executed after return)
        op_j(20),              -- Jump to end
        nop,                   -- Padding
        -- Subroutine at PC 20 (word 5)
        op_addi(3, 0, 42),     -- $3 = 42
        op_addi(4, 0, 24),     -- $4 = 24
        op_jr(31),             -- Return
        others => nop
    );

    -- Current test program
    signal current_program : integer := 1;

    -- Helper procedure to load program
    procedure load_program(
        signal prog : in instr_array;
        signal addr : out word_t;
        signal data : out word_t;
        signal we   : out std_logic;
        signal clk  : in std_logic
    ) is
    begin
        we <= '1';
        for i in 0 to 63 loop
            addr <= std_logic_vector(to_unsigned(i * 4, 32));
            data <= prog(i);
            wait until rising_edge(clk);
        end loop;
        we <= '0';
    end procedure;

    -- Helper procedure to check register
    procedure check_reg(
        signal reg_addr : out reg_addr_t;
        signal reg_data : in word_t;
        reg_num : integer;
        expected : word_t;
        msg : string
    ) is
    begin
        reg_addr <= std_logic_vector(to_unsigned(reg_num, 5));
        wait for 2 ns;  -- Allow signals to propagate
        if reg_data = expected then
            report "PASS: " & msg &
                   " (R" & integer'image(reg_num) &
                   " = 0x" & to_hstring(reg_data) & ")";
        else
            report "FAIL: " & msg &
                   " Expected: 0x" & to_hstring(expected) &
                   " Got: 0x" & to_hstring(reg_data) &
                   " (R" & integer'image(reg_num) & ")"
            severity error;
        end if;
    end procedure;

begin

    -- Instantiate the processor with memory initialization
    uut: mips32_processor_full
        port map (
            clk         => clk,
            reset       => reset,
            prog_addr   => prog_addr,
            prog_data   => prog_data,
            prog_we     => prog_we,
            debug_pc    => debug_pc,
            debug_reg   => debug_reg,
            debug_data  => debug_data,
            test_done   => test_done
        );

    -- Clock generation
    clk <= not clk after CLK_PERIOD / 2;

    -- Test process
    process
        variable cycle_count : integer := 0;
    begin
        report "========================================";
        report "MIPS32 Processor Test Suite";
        report "========================================";

        --============================================
        -- Test 1: Basic Arithmetic
        --============================================
        report "Starting Test 1: Basic Arithmetic Operations";

        -- Load program
        load_program(prog_basic_arith, prog_addr, prog_data, prog_we, clk);

        -- Apply reset
        reset <= '1';
        wait for CLK_PERIOD * 3;
        reset <= '0';

        -- Wait for execution
        wait for CLK_PERIOD * 50;

        -- Check results
        check_reg(debug_reg, debug_data, 3, x"00000008", "ADD $3 = $1 + $2");
        check_reg(debug_reg, debug_data, 4, x"00000002", "SUB $4 = $1 - $2");
        check_reg(debug_reg, debug_data, 5, x"00000001", "AND $5 = $1 & $2");
        check_reg(debug_reg, debug_data, 6, x"00000007", "OR $6 = $1 | $2");
        check_reg(debug_reg, debug_data, 7, x"00000006", "XOR $7 = $1 ^ $2");
        check_reg(debug_reg, debug_data, 10, x"0000000F", "ANDI $10 = $9 & 15");
        check_reg(debug_reg, debug_data, 13, x"00000014", "SLL $13 = $1 << 2");
        check_reg(debug_reg, debug_data, 14, x"00000002", "SRL $14 = $1 >> 1");
        check_reg(debug_reg, debug_data, 16, x"00000001", "SLT $16 = ($2 < $1)");

        --============================================
        -- Test 2: Memory Operations
        --============================================
        report "Starting Test 2: Memory Operations";

        load_program(prog_memory, prog_addr, prog_data, prog_we, clk);

        reset <= '1';
        wait for CLK_PERIOD * 3;
        reset <= '0';

        wait for CLK_PERIOD * 30;

        check_reg(debug_reg, debug_data, 4, x"0000002A", "LW $4 = MEM[0x100] (= 42)");
        check_reg(debug_reg, debug_data, 5, x"00000064", "LW $5 = MEM[0x104] (= 100)");
        check_reg(debug_reg, debug_data, 7, x"00000054", "ADD $7 = $6 + $6 (= 84)");

        --============================================
        -- Test 3: Branch Operations
        --============================================
        report "Starting Test 3: Branch Operations";

        load_program(prog_branch, prog_addr, prog_data, prog_we, clk);

        reset <= '1';
        wait for CLK_PERIOD * 3;
        reset <= '0';

        wait for CLK_PERIOD * 25;

        check_reg(debug_reg, debug_data, 5, x"0000000A", "BEQ taken: $5 = 10");
        check_reg(debug_reg, debug_data, 4, x"00000000", "BEQ skip: $4 should be 0");
        check_reg(debug_reg, debug_data, 7, x"00000014", "BNE taken: $7 = 20");
        check_reg(debug_reg, debug_data, 6, x"00000000", "BNE skip: $6 should be 0");

        --============================================
        -- Test 4: Jump Operations
        --============================================
        report "Starting Test 4: Jump Operations";

        load_program(prog_jump, prog_addr, prog_data, prog_we, clk);

        reset <= '1';
        wait for CLK_PERIOD * 3;
        reset <= '0';

        wait for CLK_PERIOD * 30;

        -- Note: $1 will contain return address from JAL
        check_reg(debug_reg, debug_data, 2, x"00000064", "JAL/JR: $2 = 100");
        check_reg(debug_reg, debug_data, 3, x"0000002A", "Subroutine: $3 = 42");
        check_reg(debug_reg, debug_data, 4, x"00000018", "Subroutine: $4 = 24");

        --============================================
        -- Test Complete
        --============================================
        report "========================================";
        report "All Tests Completed!";
        report "========================================";

        wait for CLK_PERIOD * 10;
        std.env.stop;

    end process;

    -- Watchdog timer
    process(clk)
        variable timeout : integer := 0;
    begin
        if rising_edge(clk) then
            timeout := timeout + 1;
            if timeout > MAX_CYCLES * 4 then
                report "SIMULATION TIMEOUT!" severity failure;
                std.env.stop;
            end if;
        end if;
    end process;

end architecture behavioral;
