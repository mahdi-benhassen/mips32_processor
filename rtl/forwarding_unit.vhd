-- MIPS32 Forwarding Unit
-- Implements data forwarding to resolve RAW hazards
-- Forwarding paths: EX/MEM -> EX, MEM/WB -> EX

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.mips32_pkg.ALL;

entity forwarding_unit is
    port (
        -- ID/EX stage inputs (source registers)
        id_ex_rs_addr   : in  reg_addr_t;
        id_ex_rt_addr   : in  reg_addr_t;

        -- EX/MEM stage inputs (destination register)
        ex_mem_rd_addr  : in  reg_addr_t;
        ex_mem_reg_write: in  std_logic;
        ex_mem_mem_read : in  std_logic;  -- For load instruction

        -- MEM/WB stage inputs (destination register)
        mem_wb_rd_addr  : in  reg_addr_t;
        mem_wb_reg_write: in  std_logic;

        -- Forwarding mux selects
        forward_a       : out std_logic_vector(1 downto 0);  -- 00=reg, 01=ex_mem, 10=mem_wb
        forward_b       : out std_logic_vector(1 downto 0)   -- 00=reg, 01=ex_mem, 10=mem_wb
    );
end entity forwarding_unit;

architecture behavioral of forwarding_unit is
begin
    -- ForwardA logic (for RS operand)
    process(id_ex_rs_addr, ex_mem_rd_addr, ex_mem_reg_write, mem_wb_rd_addr, mem_wb_reg_write)
    begin
        -- Default: no forwarding (use register file value)
        forward_a <= FORWARD_NONE;

        -- Check EX/MEM hazard first (priority over MEM/WB)
        if ex_mem_reg_write = '1' and
           ex_mem_rd_addr /= "00000" and
           ex_mem_rd_addr = id_ex_rs_addr then
            forward_a <= FORWARD_MEM;  -- Forward from EX/MEM

        -- Check MEM/WB hazard
        elsif mem_wb_reg_write = '1' and
              mem_wb_rd_addr /= "00000" and
              mem_wb_rd_addr = id_ex_rs_addr then
            forward_a <= FORWARD_WB;   -- Forward from MEM/WB
        end if;
    end process;

    -- ForwardB logic (for RT operand)
    process(id_ex_rt_addr, ex_mem_rd_addr, ex_mem_reg_write, mem_wb_rd_addr, mem_wb_reg_write)
    begin
        -- Default: no forwarding (use register file value)
        forward_b <= FORWARD_NONE;

        -- Check EX/MEM hazard first (priority over MEM/WB)
        if ex_mem_reg_write = '1' and
           ex_mem_rd_addr /= "00000" and
           ex_mem_rd_addr = id_ex_rt_addr then
            forward_b <= FORWARD_MEM;  -- Forward from EX/MEM

        -- Check MEM/WB hazard
        elsif mem_wb_reg_write = '1' and
              mem_wb_rd_addr /= "00000" and
              mem_wb_rd_addr = id_ex_rt_addr then
            forward_b <= FORWARD_WB;   -- Forward from MEM/WB
        end if;
    end process;

end architecture behavioral;
