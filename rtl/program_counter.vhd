-- MIPS32 Program Counter
-- Handles PC update, branch target calculation, and jump target calculation

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity program_counter is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        -- Control signals
        pc_write    : in  std_logic;                    -- Enable PC update
        pc_source   : in  std_logic_vector(1 downto 0); -- 00=PC+4, 01=branch, 10=jump, 11=jr
        -- Input addresses
        branch_target   : in  word_t;
        jump_target     : in  word_t;
        jr_target       : in  word_t;                   -- Jump register target
        -- Current PC and PC+4
        pc          : out word_t;
        pc_plus_4   : out word_t;
        -- Exception handling
        exception_pc    : in  word_t;
        take_exception  : in  std_logic
    );
end entity program_counter;

architecture behavioral of program_counter is
    signal pc_reg       : word_t := x"00000000";
    signal pc_next      : word_t;
    signal pc_increment : word_t;

begin
    -- PC output
    pc <= pc_reg;

    -- PC + 4 (byte addressing, MIPS instructions are 4 bytes)
    pc_increment <= std_logic_vector(unsigned(pc_reg) + 4);
    pc_plus_4 <= pc_increment;

    -- PC next value selection
    process(pc_source, pc_increment, branch_target, jump_target, jr_target, exception_pc, take_exception)
    begin
        if take_exception = '1' then
            pc_next <= exception_pc;
        else
            case pc_source is
                when "00" =>
                    -- Sequential execution: PC = PC + 4
                    pc_next <= pc_increment;

                when "01" =>
                    -- Branch taken
                    pc_next <= branch_target;

                when "10" =>
                    -- Jump
                    pc_next <= jump_target;

                when "11" =>
                    -- Jump register
                    pc_next <= jr_target;

                when others =>
                    pc_next <= pc_increment;
            end case;
        end if;
    end process;

    -- PC update
    process(clk, reset)
    begin
        if reset = '1' then
            -- Reset to boot address (typically 0x00000000 or 0xBFC00000)
            pc_reg <= x"00000000";
        elsif rising_edge(clk) then
            if pc_write = '1' then
                pc_reg <= pc_next;
            end if;
        end if;
    end process;

end architecture behavioral;
