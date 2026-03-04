-- MIPS32 Top-Level Processor
-- 5-stage pipelined MIPS32 processor implementation
-- Stages: IF (Instruction Fetch), ID (Instruction Decode), EX (Execute), MEM (Memory), WB (Write Back)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity mips32_processor is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        -- Debug outputs
        debug_pc    : out word_t;
        debug_reg   : in  reg_addr_t := "00000";
        debug_reg_data : out word_t
    );
end entity mips32_processor;

architecture structural of mips32_processor is

    -- Component declarations
    component register_file is
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            read_reg1   : in  reg_addr_t;
            read_reg2   : in  reg_addr_t;
            read_data1  : out word_t;
            read_data2  : out word_t;
            write_reg   : in  reg_addr_t;
            write_data  : in  word_t;
            reg_write   : in  std_logic;
            debug_reg   : in  reg_addr_t;
            debug_data  : out word_t
        );
    end component;

    component alu is
        port (
            operand_a   : in  word_t;
            operand_b   : in  word_t;
            alu_control : in  std_logic_vector(3 downto 0);
            shamt       : in  std_logic_vector(4 downto 0);
            alu_result  : out word_t;
            zero        : out std_logic;
            overflow    : out std_logic;
            hi          : out word_t;
            lo          : out word_t;
            busy        : out std_logic
        );
    end component;

    component control_unit is
        port (
            opcode      : in  opcode_t;
            funct       : in  funct_t;
            rt_field    : in  reg_addr_t;
            ctrl        : out control_signals;
            alu_control : out std_logic_vector(3 downto 0)
        );
    end component;

    component instruction_memory is
        generic (
            MEM_SIZE : integer := 4096
        );
        port (
            clk         : in  std_logic;
            reset       : in  std_logic;
            address     : in  word_t;
            instruction : out word_t;
            init_addr   : in  word_t;
            init_data   : in  word_t;
            init_we     : in  std_logic
        );
    end component;

    component data_memory is
        generic (
            MEM_SIZE : integer := 4096
        );
        port (
            clk             : in  std_logic;
            reset           : in  std_logic;
            address         : in  word_t;
            write_data      : in  word_t;
            mem_read        : in  std_logic;
            mem_write       : in  std_logic;
            byte_enable     : in  std_logic;
            half_enable     : in  std_logic;
            unsigned_access : in  std_logic;
            read_data       : out word_t
        );
    end component;

    component hazard_detection_unit is
        port (
            id_rs_addr      : in  reg_addr_t;
            id_rt_addr      : in  reg_addr_t;
            id_mem_read     : in  std_logic;
            id_branch       : in  std_logic;
            id_jump         : in  std_logic;
            id_jr           : in  std_logic;
            ex_rt_addr      : in  reg_addr_t;
            ex_mem_read     : in  std_logic;
            pc_write        : out std_logic;
            if_id_write     : out std_logic;
            stall           : out std_logic;
            flush_if_id     : out std_logic;
            flush_id_ex     : out std_logic
        );
    end component;

    component forwarding_unit is
        port (
            id_ex_rs_addr   : in  reg_addr_t;
            id_ex_rt_addr   : in  reg_addr_t;
            ex_mem_rd_addr  : in  reg_addr_t;
            ex_mem_reg_write: in  std_logic;
            ex_mem_mem_read : in  std_logic;
            mem_wb_rd_addr  : in  reg_addr_t;
            mem_wb_reg_write: in  std_logic;
            forward_a       : out std_logic_vector(1 downto 0);
            forward_b       : out std_logic_vector(1 downto 0)
        );
    end component;

    -- Signal declarations

    -- IF Stage signals
    signal if_pc           : word_t;
    signal if_pc_plus_4    : word_t;
    signal if_instruction  : word_t;
    signal if_pc_write     : std_logic;

    -- PC control signals
    signal pc_source       : std_logic_vector(1 downto 0);
    signal branch_target   : word_t;
    signal jump_target     : word_t;
    signal jr_target       : word_t;

    -- ID Stage signals
    signal id_pc_plus_4    : word_t;
    signal id_instruction  : word_t;
    signal id_valid        : std_logic;

    -- Instruction fields
    signal id_opcode       : opcode_t;
    signal id_rs           : reg_addr_t;
    signal id_rt           : reg_addr_t;
    signal id_rd           : reg_addr_t;
    signal id_shamt        : std_logic_vector(4 downto 0);
    signal id_funct        : funct_t;
    signal id_imm          : imm_t;
    signal id_jump_addr    : std_logic_vector(25 downto 0);

    -- Register file signals
    signal id_rs_data      : word_t;
    signal id_rt_data      : word_t;

    -- Immediate extension
    signal id_sign_ext_imm : word_t;
    signal id_zero_ext_imm : word_t;
    signal id_ext_imm      : word_t;

    -- Control signals
    signal id_ctrl         : control_signals;
    signal id_alu_control  : std_logic_vector(3 downto 0);
    signal id_alu_op       : std_logic_vector(3 downto 0);

    -- Hazard detection signals
    signal id_stall        : std_logic;
    signal id_flush_id_ex  : std_logic;
    signal id_if_id_write  : std_logic;

    -- EX Stage signals
    signal ex_pc_plus_4    : word_t;
    signal ex_rs_data      : word_t;
    signal ex_rt_data      : word_t;
    signal ex_ext_imm      : word_t;
    signal ex_rs_addr      : reg_addr_t;
    signal ex_rt_addr      : reg_addr_t;
    signal ex_rd_addr      : reg_addr_t;
    signal ex_shamt        : std_logic_vector(4 downto 0);
    signal ex_funct        : funct_t;
    signal ex_ctrl         : control_signals;
    signal ex_alu_control  : std_logic_vector(3 downto 0);
    signal ex_valid        : std_logic;

    -- ALU signals
    signal ex_alu_operand_a: word_t;
    signal ex_alu_operand_b: word_t;
    signal ex_alu_result   : word_t;
    signal ex_alu_zero     : std_logic;
    signal ex_write_data   : word_t;

    -- Forwarding signals
    signal ex_forward_a    : std_logic_vector(1 downto 0);
    signal ex_forward_b    : std_logic_vector(1 downto 0);

    -- Write register selection
    signal ex_write_reg    : reg_addr_t;

    -- Branch signals
    signal ex_branch_taken : std_logic;
    signal ex_branch_target: word_t;

    -- MEM Stage signals
    signal mem_pc_plus_4   : word_t;
    signal mem_alu_result  : word_t;
    signal mem_write_data  : word_t;
    signal mem_write_reg   : reg_addr_t;
    signal mem_ctrl        : control_signals;
    signal mem_alu_zero    : std_logic;
    signal mem_valid       : std_logic;
    signal mem_read_data   : word_t;

    -- WB Stage signals
    signal wb_mem_data     : word_t;
    signal wb_alu_result   : word_t;
    signal wb_write_reg    : reg_addr_t;
    signal wb_ctrl         : control_signals;
    signal wb_valid        : std_logic;
    signal wb_write_data   : word_t;

    -- Link address (PC+4 for JAL/JALR)
    signal link_address    : word_t;

begin

    -- Debug outputs
    debug_pc <= if_pc;

    --===================================================================================
    -- IF Stage (Instruction Fetch)
    --===================================================================================

    -- Program Counter
    process(clk, reset)
    begin
        if reset = '1' then
            if_pc <= x"00000000";
        elsif rising_edge(clk) then
            if if_pc_write = '1' then
                case pc_source is
                    when "00" =>   -- PC + 4
                        if_pc <= std_logic_vector(unsigned(if_pc) + 4);
                    when "01" =>   -- Branch
                        if_pc <= ex_branch_target;
                    when "10" =>   -- Jump
                        if_pc <= jump_target;
                    when "11" =>   -- Jump Register
                        if_pc <= jr_target;
                    when others =>
                        if_pc <= std_logic_vector(unsigned(if_pc) + 4);
                end case;
            end if;
        end if;
    end process;

    -- PC + 4 for sequential execution
    if_pc_plus_4 <= std_logic_vector(unsigned(if_pc) + 4);

    -- Instruction Memory
    inst_mem: instruction_memory
        generic map (MEM_SIZE => 4096)
        port map (
            clk         => clk,
            reset       => reset,
            address     => if_pc,
            instruction => if_instruction,
            init_addr   => (others => '0'),
            init_data   => (others => '0'),
            init_we     => '0'
        );

    -- PC write enable (from hazard detection)
    if_pc_write <= not id_stall;

    --===================================================================================
    -- IF/ID Pipeline Register
    --===================================================================================
    process(clk, reset)
    begin
        if reset = '1' then
            id_pc_plus_4   <= (others => '0');
            id_instruction <= (others => '0');
            id_valid       <= '0';
        elsif rising_edge(clk) then
            if id_if_id_write = '1' then
                if pc_source /= "00" then  -- Flush on branch/jump
                    id_instruction <= (others => '0');  -- NOP
                    id_valid       <= '0';
                else
                    id_pc_plus_4   <= if_pc_plus_4;
                    id_instruction <= if_instruction;
                    id_valid       <= '1';
                end if;
            end if;
        end if;
    end process;

    --===================================================================================
    -- ID Stage (Instruction Decode)
    --===================================================================================

    -- Instruction field extraction
    id_opcode <= id_instruction(31 downto 26);
    id_rs     <= id_instruction(25 downto 21);
    id_rt     <= id_instruction(20 downto 16);
    id_rd     <= id_instruction(15 downto 11);
    id_shamt  <= id_instruction(10 downto 6);
    id_funct  <= id_instruction(5 downto 0);
    id_imm    <= id_instruction(15 downto 0);
    id_jump_addr <= id_instruction(25 downto 0);

    -- Register File
    reg_file: register_file
        port map (
            clk         => clk,
            reset       => reset,
            read_reg1   => id_rs,
            read_reg2   => id_rt,
            read_data1  => id_rs_data,
            read_data2  => id_rt_data,
            write_reg   => wb_write_reg,
            write_data  => wb_write_data,
            reg_write   => wb_ctrl.reg_write,
            debug_reg   => debug_reg,
            debug_data  => debug_reg_data
        );

    -- Control Unit
    ctrl_unit: control_unit
        port map (
            opcode      => id_opcode,
            funct       => id_funct,
            rt_field    => id_rt,
            ctrl        => id_ctrl,
            alu_control => id_alu_control
        );

    -- Immediate extension
    id_sign_ext_imm <= std_logic_vector(resize(signed(id_imm), 32));
    id_zero_ext_imm <= x"0000" & id_imm;

    -- Select sign or zero extension
    id_ext_imm <= id_sign_ext_imm when id_ctrl.sign_extend = '1' else id_zero_ext_imm;

    -- Branch target calculation (PC-relative)
    branch_target <= std_logic_vector(unsigned(id_pc_plus_4) + (unsigned(id_sign_ext_imm) sll 2));

    -- Jump target calculation
    jump_target <= id_pc_plus_4(31 downto 28) & id_jump_addr & "00";

    -- Jump register target
    jr_target <= id_rs_data;

    -- Link address (PC+4 for JAL/JALR)
    link_address <= id_pc_plus_4;

    -- PC source control
    process(id_ctrl, ex_branch_taken, id_rs_data)
    begin
        pc_source <= "00";  -- Default: PC+4

        if id_ctrl.jump = '1' then
            pc_source <= "10";  -- Jump
        elsif id_ctrl.jr = '1' then
            pc_source <= "11";  -- Jump Register
        elsif ex_branch_taken = '1' then
            pc_source <= "01";  -- Branch taken
        end if;
    end process;

    -- Hazard Detection Unit
    hazard_unit: hazard_detection_unit
        port map (
            id_rs_addr      => id_rs,
            id_rt_addr      => id_rt,
            id_mem_read     => id_ctrl.mem_read,
            id_branch       => '0',  -- Handled separately
            id_jump         => id_ctrl.jump,
            id_jr           => id_ctrl.jr,
            ex_rt_addr      => ex_rt_addr,
            ex_mem_read     => ex_ctrl.mem_read,
            pc_write        => open,
            if_id_write     => id_if_id_write,
            stall           => id_stall,
            flush_if_id     => open,
            flush_id_ex     => id_flush_id_ex
        );

    --===================================================================================
    -- ID/EX Pipeline Register
    --===================================================================================
    process(clk, reset)
    begin
        if reset = '1' then
            ex_pc_plus_4   <= (others => '0');
            ex_rs_data     <= (others => '0');
            ex_rt_data     <= (others => '0');
            ex_ext_imm     <= (others => '0');
            ex_rs_addr     <= (others => '0');
            ex_rt_addr     <= (others => '0');
            ex_rd_addr     <= (others => '0');
            ex_shamt       <= (others => '0');
            ex_funct       <= (others => '0');
            ex_ctrl        <= CONTROL_NOP;
            ex_alu_control <= (others => '0');
            ex_valid       <= '0';
        elsif rising_edge(clk) then
            if id_flush_id_ex = '1' then
                -- Insert bubble (NOP)
                ex_ctrl <= CONTROL_NOP;
                ex_valid <= '0';
            elsif id_stall = '0' then
                ex_pc_plus_4   <= id_pc_plus_4;
                ex_rs_data     <= id_rs_data;
                ex_rt_data     <= id_rt_data;
                ex_ext_imm     <= id_ext_imm;
                ex_rs_addr     <= id_rs;
                ex_rt_addr     <= id_rt;
                ex_rd_addr     <= id_rd;
                ex_shamt       <= id_shamt;
                ex_funct       <= id_funct;
                ex_ctrl        <= id_ctrl;
                ex_alu_control <= id_alu_control;
                ex_valid       <= id_valid;
            end if;
        end if;
    end process;

    --===================================================================================
    -- EX Stage (Execute)
    --===================================================================================

    -- Write register selection
    ex_write_reg <= ex_rd_addr when ex_ctrl.reg_dst = "01" else   -- rd for R-type
                    ex_rt_addr when ex_ctrl.reg_dst = "00" else   -- rt for I-type
                    "11111";                                        -- ra for JAL/JALR

    -- Forwarding Muxes
    -- ForwardA: Select ALU operand A
    process(ex_forward_a, ex_rs_data, mem_alu_result, wb_write_data)
    begin
        case ex_forward_a is
            when FORWARD_MEM =>
                ex_alu_operand_a <= mem_alu_result;  -- Forward from MEM stage
            when FORWARD_WB  =>
                ex_alu_operand_a <= wb_write_data;   -- Forward from WB stage
            when others      =>
                ex_alu_operand_a <= ex_rs_data;      -- No forwarding
        end case;
    end process;

    -- ForwardB: Select ALU operand B (for register input)
    process(ex_forward_b, ex_rt_data, mem_alu_result, wb_write_data)
    begin
        case ex_forward_b is
            when FORWARD_MEM =>
                ex_write_data <= mem_alu_result;     -- Forward from MEM stage
            when FORWARD_WB  =>
                ex_write_data <= wb_write_data;      -- Forward from WB stage
            when others      =>
                ex_write_data <= ex_rt_data;         -- No forwarding
        end case;
    end process;

    -- ALU operand B selection (register or immediate)
    ex_alu_operand_b <= ex_ext_imm when ex_ctrl.alu_src = '1' else ex_write_data;

    -- Shamt for shift instructions
    -- If shift_imm is set, use shamt field; otherwise use register value

    -- ALU
    alu_inst: alu
        port map (
            operand_a   => ex_alu_operand_a,
            operand_b   => ex_alu_operand_b,
            alu_control => ex_alu_control,
            shamt       => ex_shamt,
            alu_result  => ex_alu_result,
            zero        => ex_alu_zero,
            overflow    => open,
            hi          => open,
            lo          => open,
            busy        => open
        );

    -- Branch condition evaluation
    process(ex_ctrl, ex_alu_zero, ex_alu_operand_a)
    begin
        ex_branch_taken <= '0';
        case ex_ctrl.branch is
            when BRANCH_BEQ =>
                ex_branch_taken <= ex_alu_zero;  -- Branch if equal (sub result = 0)
            when BRANCH_BNE =>
                ex_branch_taken <= not ex_alu_zero;  -- Branch if not equal
            when BRANCH_BLEZ =>
                ex_branch_taken <= ex_alu_operand_a(31) or ex_alu_zero;  -- Branch if <= 0
            when BRANCH_BGTZ =>
                ex_branch_taken <= (not ex_alu_operand_a(31)) and (not ex_alu_zero);  -- Branch if > 0
            when others =>
                ex_branch_taken <= '0';
        end case;
    end process;

    -- Branch target calculation (already done in ID, this is the stored value)
    ex_branch_target <= std_logic_vector(unsigned(ex_pc_plus_4) + (unsigned(ex_ext_imm) sll 2));

    -- Forwarding Unit
    fwd_unit: forwarding_unit
        port map (
            id_ex_rs_addr   => ex_rs_addr,
            id_ex_rt_addr   => ex_rt_addr,
            ex_mem_rd_addr  => mem_write_reg,
            ex_mem_reg_write=> mem_ctrl.reg_write,
            ex_mem_mem_read => mem_ctrl.mem_read,
            mem_wb_rd_addr  => wb_write_reg,
            mem_wb_reg_write=> wb_ctrl.reg_write,
            forward_a       => ex_forward_a,
            forward_b       => ex_forward_b
        );

    --===================================================================================
    -- EX/MEM Pipeline Register
    --===================================================================================
    process(clk, reset)
    begin
        if reset = '1' then
            mem_pc_plus_4   <= (others => '0');
            mem_alu_result  <= (others => '0');
            mem_write_data  <= (others => '0');
            mem_write_reg   <= (others => '0');
            mem_ctrl        <= CONTROL_NOP;
            mem_alu_zero    <= '0';
            mem_valid       <= '0';
        elsif rising_edge(clk) then
            mem_pc_plus_4   <= ex_pc_plus_4;
            mem_alu_result  <= ex_alu_result;
            mem_write_data  <= ex_write_data;
            mem_write_reg   <= ex_write_reg;
            mem_ctrl        <= ex_ctrl;
            mem_alu_zero    <= ex_alu_zero;
            mem_valid       <= ex_valid;
        end if;
    end process;

    --===================================================================================
    -- MEM Stage (Memory Access)
    --===================================================================================

    -- Data Memory
    data_mem: data_memory
        generic map (MEM_SIZE => 4096)
        port map (
            clk             => clk,
            reset           => reset,
            address         => mem_alu_result,
            write_data      => mem_write_data,
            mem_read        => mem_ctrl.mem_read,
            mem_write       => mem_ctrl.mem_write,
            byte_enable     => mem_ctrl.byte_access,
            half_enable     => mem_ctrl.half_access,
            unsigned_access => mem_ctrl.load_unsigned,
            read_data       => mem_read_data
        );

    --===================================================================================
    -- MEM/WB Pipeline Register
    --===================================================================================
    process(clk, reset)
    begin
        if reset = '1' then
            wb_mem_data   <= (others => '0');
            wb_alu_result <= (others => '0');
            wb_write_reg  <= (others => '0');
            wb_ctrl       <= CONTROL_NOP;
            wb_valid      <= '0';
        elsif rising_edge(clk) then
            wb_mem_data   <= mem_read_data;
            wb_alu_result <= mem_alu_result;
            wb_write_reg  <= mem_write_reg;
            wb_ctrl       <= mem_ctrl;
            wb_valid      <= mem_valid;
        end if;
    end process;

    --===================================================================================
    -- WB Stage (Write Back)
    --===================================================================================

    -- Write back data selection
    -- If link instruction, write PC+4 to $ra
    -- Otherwise, select between ALU result and memory data
    wb_write_data <= mem_pc_plus_4 when mem_ctrl.link = '1' else
                     wb_mem_data when wb_ctrl.mem_to_reg = '1' else
                     wb_alu_result;

end architecture structural;
