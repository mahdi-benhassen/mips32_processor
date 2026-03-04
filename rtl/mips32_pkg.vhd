-- MIPS32 Processor Package
-- Common types, constants, and functions for the MIPS32 processor

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

package mips32_pkg is
    -- Data widths
    constant DATA_WIDTH : integer := 32;
    constant ADDR_WIDTH : integer := 32;
    constant REG_ADDR_WIDTH : integer := 5;
    constant OPCODE_WIDTH : integer := 6;
    constant FUNCT_WIDTH : integer := 6;
    constant SHAMT_WIDTH : integer := 5;
    constant IMM_WIDTH : integer := 16;
    constant JUMP_ADDR_WIDTH : integer := 26;

    -- Number of registers
    constant NUM_REGISTERS : integer := 32;

    -- Instruction opcodes (6-bit)
    constant OP_RTYPE : std_logic_vector(5 downto 0) := "000000";
    constant OP_J     : std_logic_vector(5 downto 0) := "000010";
    constant OP_JAL   : std_logic_vector(5 downto 0) := "000011";
    constant OP_BEQ   : std_logic_vector(5 downto 0) := "000100";
    constant OP_BNE   : std_logic_vector(5 downto 0) := "000101";
    constant OP_BLEZ  : std_logic_vector(5 downto 0) := "000110";
    constant OP_BGTZ  : std_logic_vector(5 downto 0) := "000111";
    constant OP_ADDI  : std_logic_vector(5 downto 0) := "001000";
    constant OP_ADDIU : std_logic_vector(5 downto 0) := "001001";
    constant OP_SLTI  : std_logic_vector(5 downto 0) := "001010";
    constant OP_SLTIU : std_logic_vector(5 downto 0) := "001011";
    constant OP_ANDI  : std_logic_vector(5 downto 0) := "001100";
    constant OP_ORI   : std_logic_vector(5 downto 0) := "001101";
    constant OP_XORI  : std_logic_vector(5 downto 0) := "001110";
    constant OP_LUI   : std_logic_vector(5 downto 0) := "001111";
    constant OP_LB    : std_logic_vector(5 downto 0) := "100000";
    constant OP_LH    : std_logic_vector(5 downto 0) := "100001";
    constant OP_LWL   : std_logic_vector(5 downto 0) := "100010";
    constant OP_LW    : std_logic_vector(5 downto 0) := "100011";
    constant OP_LBU   : std_logic_vector(5 downto 0) := "100100";
    constant OP_LHU   : std_logic_vector(5 downto 0) := "100101";
    constant OP_LWR   : std_logic_vector(5 downto 0) := "100110";
    constant OP_SB    : std_logic_vector(5 downto 0) := "101000";
    constant OP_SH    : std_logic_vector(5 downto 0) := "101001";
    constant OP_SWL   : std_logic_vector(5 downto 0) := "101010";
    constant OP_SW    : std_logic_vector(5 downto 0) := "101011";
    constant OP_SWR   : std_logic_vector(5 downto 0) := "101110";
    constant OP_LWC1  : std_logic_vector(5 downto 0) := "110001";
    constant OP_LWC2  : std_logic_vector(5 downto 0) := "110010";
    constant OP_PREF  : std_logic_vector(5 downto 0) := "110011";
    constant OP_LDC1  : std_logic_vector(5 downto 0) := "110101";
    constant OP_LDC2  : std_logic_vector(5 downto 0) := "110110";
    constant OP_SWC1  : std_logic_vector(5 downto 0) := "111001";
    constant OP_SWC2  : std_logic_vector(5 downto 0) := "111010";
    constant OP_SDC1  : std_logic_vector(5 downto 0) := "111101";
    constant OP_SDC2  : std_logic_vector(5 downto 0) := "111110";

    -- R-type function codes (6-bit)
    constant FUNCT_SLL   : std_logic_vector(5 downto 0) := "000000";
    constant FUNCT_SRL   : std_logic_vector(5 downto 0) := "000010";
    constant FUNCT_SRA   : std_logic_vector(5 downto 0) := "000011";
    constant FUNCT_SLLV  : std_logic_vector(5 downto 0) := "000100";
    constant FUNCT_SRLV  : std_logic_vector(5 downto 0) := "000110";
    constant FUNCT_SRAV  : std_logic_vector(5 downto 0) := "000111";
    constant FUNCT_JR    : std_logic_vector(5 downto 0) := "001000";
    constant FUNCT_JALR  : std_logic_vector(5 downto 0) := "001001";
    constant FUNCT_MOVZ  : std_logic_vector(5 downto 0) := "001010";
    constant FUNCT_MOVN  : std_logic_vector(5 downto 0) := "001011";
    constant FUNCT_SYSCALL: std_logic_vector(5 downto 0) := "001100";
    constant FUNCT_BREAK : std_logic_vector(5 downto 0) := "001101";
    constant FUNCT_SYNC  : std_logic_vector(5 downto 0) := "001111";
    constant FUNCT_MFHI  : std_logic_vector(5 downto 0) := "010000";
    constant FUNCT_MTHI  : std_logic_vector(5 downto 0) := "010001";
    constant FUNCT_MFLO  : std_logic_vector(5 downto 0) := "010010";
    constant FUNCT_MTLO  : std_logic_vector(5 downto 0) := "010011";
    constant FUNCT_MULT  : std_logic_vector(5 downto 0) := "011000";
    constant FUNCT_MULTU : std_logic_vector(5 downto 0) := "011001";
    constant FUNCT_DIV   : std_logic_vector(5 downto 0) := "011010";
    constant FUNCT_DIVU  : std_logic_vector(5 downto 0) := "011011";
    constant FUNCT_ADD   : std_logic_vector(5 downto 0) := "100000";
    constant FUNCT_ADDU  : std_logic_vector(5 downto 0) := "100001";
    constant FUNCT_SUB   : std_logic_vector(5 downto 0) := "100010";
    constant FUNCT_SUBU  : std_logic_vector(5 downto 0) := "100011";
    constant FUNCT_AND   : std_logic_vector(5 downto 0) := "100100";
    constant FUNCT_OR    : std_logic_vector(5 downto 0) := "100101";
    constant FUNCT_XOR   : std_logic_vector(5 downto 0) := "100110";
    constant FUNCT_NOR   : std_logic_vector(5 downto 0) := "100111";
    constant FUNCT_SLT   : std_logic_vector(5 downto 0) := "101010";
    constant FUNCT_SLTU  : std_logic_vector(5 downto 0) := "101011";
    constant FUNCT_TGE   : std_logic_vector(5 downto 0) := "110000";
    constant FUNCT_TGEU  : std_logic_vector(5 downto 0) := "110001";
    constant FUNCT_TLT   : std_logic_vector(5 downto 0) := "110010";
    constant FUNCT_TLTU  : std_logic_vector(5 downto 0) := "110011";
    constant FUNCT_TEQ   : std_logic_vector(5 downto 0) := "110100";
    constant FUNCT_TNE   : std_logic_vector(5 downto 0) := "110110";

    -- ALU operations (4-bit)
    constant ALU_ADD  : std_logic_vector(3 downto 0) := "0000";
    constant ALU_SUB  : std_logic_vector(3 downto 0) := "0001";
    constant ALU_AND  : std_logic_vector(3 downto 0) := "0010";
    constant ALU_OR   : std_logic_vector(3 downto 0) := "0011";
    constant ALU_XOR  : std_logic_vector(3 downto 0) := "0100";
    constant ALU_NOR  : std_logic_vector(3 downto 0) := "0101";
    constant ALU_SLT  : std_logic_vector(3 downto 0) := "0110";
    constant ALU_SLTU : std_logic_vector(3 downto 0) := "0111";
    constant ALU_SLL  : std_logic_vector(3 downto 0) := "1000";
    constant ALU_SRL  : std_logic_vector(3 downto 0) := "1001";
    constant ALU_SRA  : std_logic_vector(3 downto 0) := "1010";
    constant ALU_LUI  : std_logic_vector(3 downto 0) := "1011";
    constant ALU_MULT : std_logic_vector(3 downto 0) := "1100";
    constant ALU_MULTU: std_logic_vector(3 downto 0) := "1101";
    constant ALU_DIV  : std_logic_vector(3 downto 0) := "1110";
    constant ALU_DIVU : std_logic_vector(3 downto 0) := "1111";

    -- Branch types
    constant BRANCH_NONE : std_logic_vector(2 downto 0) := "000";
    constant BRANCH_BEQ  : std_logic_vector(2 downto 0) := "001";
    constant BRANCH_BNE  : std_logic_vector(2 downto 0) := "010";
    constant BRANCH_BLEZ : std_logic_vector(2 downto 0) := "011";
    constant BRANCH_BGTZ : std_logic_vector(2 downto 0) := "100";
    constant BRANCH_BLTZ : std_logic_vector(2 downto 0) := "101";
    constant BRANCH_BGEZ : std_logic_vector(2 downto 0) := "110";

    -- Control signals record
    type control_signals is record
        reg_dst      : std_logic_vector(1 downto 0);  -- 00=rt, 01=rd, 10=ra (jal)
        alu_src      : std_logic;                     -- 0=reg, 1=imm
        mem_to_reg   : std_logic;                     -- 0=alu, 1=mem
        reg_write    : std_logic;
        mem_read     : std_logic;
        mem_write    : std_logic;
        branch       : std_logic_vector(2 downto 0);  -- branch type
        jump         : std_logic;                     -- 1=jump
        jr           : std_logic;                     -- 1=jr
        link         : std_logic;                     -- 1=link
        alu_op       : std_logic_vector(3 downto 0);
        sign_extend  : std_logic;                     -- 1=sign, 0=zero
        shift_imm    : std_logic;                     -- 1=shift amount is immediate
        byte_access  : std_logic;                     -- 1=byte access
        half_access  : std_logic;                     -- 1=halfword access
        load_unsigned: std_logic;                     -- 1=unsigned load
    end record;

    -- Default control signals (NOP)
    constant CONTROL_NOP : control_signals := (
        reg_dst       => "00",
        alu_src       => '0',
        mem_to_reg    => '0',
        reg_write     => '0',
        mem_read      => '0',
        mem_write     => '0',
        branch        => BRANCH_NONE,
        jump          => '0',
        jr            => '0',
        link          => '0',
        alu_op        => ALU_ADD,
        sign_extend   => '1',
        shift_imm     => '0',
        byte_access   => '0',
        half_access   => '0',
        load_unsigned => '0'
    );

    -- Data types
    subtype word_t is std_logic_vector(DATA_WIDTH-1 downto 0);
    subtype reg_addr_t is std_logic_vector(REG_ADDR_WIDTH-1 downto 0);
    subtype opcode_t is std_logic_vector(OPCODE_WIDTH-1 downto 0);
    subtype funct_t is std_logic_vector(FUNCT_WIDTH-1 downto 0);
    subtype imm_t is std_logic_vector(IMM_WIDTH-1 downto 0);

    -- Pipeline register types
    type if_id_reg is record
        pc          : word_t;
        pc_plus_4   : word_t;
        instruction : word_t;
        valid       : std_logic;
    end record;

    type id_ex_reg is record
        pc          : word_t;
        pc_plus_4   : word_t;
        rs_data     : word_t;
        rt_data     : word_t;
        sign_ext_imm: word_t;
        zero_ext_imm: word_t;
        rs_addr     : reg_addr_t;
        rt_addr     : reg_addr_t;
        rd_addr     : reg_addr_t;
        shamt       : std_logic_vector(SHAMT_WIDTH-1 downto 0);
        funct       : funct_t;
        control     : control_signals;
        valid       : std_logic;
    end record;

    type ex_mem_reg is record
        pc_plus_4   : word_t;
        alu_result  : word_t;
        write_data  : word_t;
        rt_addr     : reg_addr_t;
        rd_addr     : reg_addr_t;
        write_reg   : reg_addr_t;
        zero        : std_logic;
        control     : control_signals;
        valid       : std_logic;
    end record;

    type mem_wb_reg is record
        alu_result  : word_t;
        mem_data    : word_t;
        write_reg   : reg_addr_t;
        pc_plus_4   : word_t;
        control     : control_signals;
        valid       : std_logic;
    end record;

    -- Array types
    type reg_file_array is array (0 to NUM_REGISTERS-1) of word_t;

    -- Forwarding mux selects
    constant FORWARD_NONE : std_logic_vector(1 downto 0) := "00";
    constant FORWARD_MEM  : std_logic_vector(1 downto 0) := "01";
    constant FORWARD_WB   : std_logic_vector(1 downto 0) := "10";

end package mips32_pkg;

package body mips32_pkg is
    -- Package body for any functions/procedures
end package body mips32_pkg;
