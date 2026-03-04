-- MIPS32 Control Unit
-- Generates control signals based on instruction opcode and function field

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity control_unit is
    port (
        -- Instruction fields
        opcode      : in  opcode_t;
        funct       : in  funct_t;
        rt_field    : in  reg_addr_t;  -- For branch variants (BLTZ, BGEZ)
        -- Control outputs
        ctrl        : out control_signals;
        -- ALU control
        alu_control : out std_logic_vector(3 downto 0)
    );
end entity control_unit;

architecture behavioral of control_unit is
    signal ctrl_int : control_signals;
begin
    -- Main control decoder
    process(opcode, funct, rt_field)
    begin
        -- Default to NOP
        ctrl_int <= CONTROL_NOP;

        case opcode is
            -- R-type instructions
            when OP_RTYPE =>
                ctrl_int.reg_dst  <= "01";     -- rd
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_src  <= '0';      -- register

                -- ALU operations based on funct field
                case funct is
                    when FUNCT_ADD | FUNCT_ADDU =>
                        ctrl_int.alu_op <= ALU_ADD;
                    when FUNCT_SUB | FUNCT_SUBU =>
                        ctrl_int.alu_op <= ALU_SUB;
                    when FUNCT_AND =>
                        ctrl_int.alu_op <= ALU_AND;
                    when FUNCT_OR =>
                        ctrl_int.alu_op <= ALU_OR;
                    when FUNCT_XOR =>
                        ctrl_int.alu_op <= ALU_XOR;
                    when FUNCT_NOR =>
                        ctrl_int.alu_op <= ALU_NOR;
                    when FUNCT_SLT =>
                        ctrl_int.alu_op <= ALU_SLT;
                    when FUNCT_SLTU =>
                        ctrl_int.alu_op <= ALU_SLTU;
                    when FUNCT_SLL =>
                        ctrl_int.alu_op <= ALU_SLL;
                        ctrl_int.shift_imm <= '1';
                    when FUNCT_SRL =>
                        ctrl_int.alu_op <= ALU_SRL;
                        ctrl_int.shift_imm <= '1';
                    when FUNCT_SRA =>
                        ctrl_int.alu_op <= ALU_SRA;
                        ctrl_int.shift_imm <= '1';
                    when FUNCT_SLLV =>
                        ctrl_int.alu_op <= ALU_SLL;
                    when FUNCT_SRLV =>
                        ctrl_int.alu_op <= ALU_SRL;
                    when FUNCT_SRAV =>
                        ctrl_int.alu_op <= ALU_SRA;
                    when FUNCT_JR =>
                        ctrl_int.reg_write <= '0';
                        ctrl_int.jr <= '1';
                    when FUNCT_JALR =>
                        ctrl_int.link <= '1';
                        ctrl_int.reg_dst <= "10";  -- ra
                        ctrl_int.jr <= '1';
                    when FUNCT_MULT =>
                        ctrl_int.reg_write <= '0';
                        ctrl_int.alu_op <= ALU_MULT;
                    when FUNCT_MULTU =>
                        ctrl_int.reg_write <= '0';
                        ctrl_int.alu_op <= ALU_MULTU;
                    when FUNCT_MFHI =>
                        ctrl_int.alu_op <= ALU_ADD;  -- Pass through
                    when FUNCT_MFLO =>
                        ctrl_int.alu_op <= ALU_ADD;  -- Pass through
                    when others =>
                        null;
                end case;

            -- J-type instructions
            when OP_J =>
                ctrl_int.jump <= '1';

            when OP_JAL =>
                ctrl_int.jump <= '1';
                ctrl_int.link <= '1';
                ctrl_int.reg_dst <= "10";  -- ra
                ctrl_int.reg_write <= '1';

            -- Branch instructions
            when OP_BEQ =>
                ctrl_int.branch <= BRANCH_BEQ;
                ctrl_int.alu_op <= ALU_SUB;  -- For comparison

            when OP_BNE =>
                ctrl_int.branch <= BRANCH_BNE;
                ctrl_int.alu_op <= ALU_SUB;  -- For comparison

            when OP_BLEZ =>
                ctrl_int.branch <= BRANCH_BLEZ;

            when OP_BGTZ =>
                ctrl_int.branch <= BRANCH_BGTZ;

            -- I-type arithmetic/logic instructions
            when OP_ADDI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_ADDIU =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_SLTI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_SLT;

            when OP_SLTIU =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_SLTU;
                ctrl_int.sign_extend <= '0';

            when OP_ANDI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_AND;
                ctrl_int.sign_extend <= '0';

            when OP_ORI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_OR;
                ctrl_int.sign_extend <= '0';

            when OP_XORI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_XOR;
                ctrl_int.sign_extend <= '0';

            when OP_LUI =>
                ctrl_int.alu_src <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.alu_op <= ALU_LUI;

            -- Load instructions
            when OP_LW =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_to_reg <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.mem_read <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_LB =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_to_reg <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.mem_read <= '1';
                ctrl_int.byte_access <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_LBU =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_to_reg <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.mem_read <= '1';
                ctrl_int.byte_access <= '1';
                ctrl_int.load_unsigned <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_LH =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_to_reg <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.mem_read <= '1';
                ctrl_int.half_access <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_LHU =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_to_reg <= '1';
                ctrl_int.reg_write <= '1';
                ctrl_int.mem_read <= '1';
                ctrl_int.half_access <= '1';
                ctrl_int.load_unsigned <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            -- Store instructions
            when OP_SW =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_write <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_SB =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_write <= '1';
                ctrl_int.byte_access <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when OP_SH =>
                ctrl_int.alu_src <= '1';
                ctrl_int.mem_write <= '1';
                ctrl_int.half_access <= '1';
                ctrl_int.alu_op <= ALU_ADD;

            when others =>
                null;
        end case;
    end process;

    -- Output control signals
    ctrl <= ctrl_int;

    -- ALU control output (same as control's alu_op)
    alu_control <= ctrl_int.alu_op;

end architecture behavioral;
