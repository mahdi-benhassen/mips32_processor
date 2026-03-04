-- MIPS32 Hazard Detection Unit
-- Detects data hazards (load-use) and control hazards (branches/jumps)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use work.mips32_pkg.ALL;

entity hazard_detection_unit is
    port (
        -- ID stage inputs
        id_rs_addr      : in  reg_addr_t;
        id_rt_addr      : in  reg_addr_t;
        id_mem_read     : in  std_logic;
        id_branch       : in  std_logic;
        id_jump         : in  std_logic;
        id_jr           : in  std_logic;

        -- EX stage inputs
        ex_rt_addr      : in  reg_addr_t;
        ex_mem_read     : in  std_logic;

        -- Hazard outputs
        pc_write        : out std_logic;
        if_id_write     : out std_logic;
        stall           : out std_logic;
        flush_if_id     : out std_logic;
        flush_id_ex     : out std_logic
    );
end entity hazard_detection_unit;

architecture behavioral of hazard_detection_unit is
    signal load_use_hazard  : std_logic;
    signal control_hazard   : std_logic;
begin
    -- Load-use hazard detection
    -- Stall when a load instruction in EX stage is followed by an instruction
    -- that needs the loaded data in ID stage
    load_use_hazard <= '1' when (ex_mem_read = '1') and
                                ((ex_rt_addr = id_rs_addr and id_rs_addr /= "00000") or
                                 (ex_rt_addr = id_rt_addr and id_rt_addr /= "00000"))
                      else '0';

    -- Control hazard detection (branch or jump)
    control_hazard <= id_branch or id_jump or id_jr;

    -- Stall signal - freeze pipeline on load-use
    stall <= load_use_hazard;

    -- PC write enable - disable during stall
    pc_write <= not load_use_hazard;

    -- IF/ID write enable - disable during stall
    if_id_write <= not load_use_hazard;

    -- Flush signals
    -- Flush IF/ID when branch/jump is taken (handled by control unit)
    flush_if_id <= '0';  -- Flushing handled by branch prediction or at resolution

    -- Flush ID/EX when stall occurs (insert bubble)
    flush_id_ex <= load_use_hazard;

end architecture behavioral;
