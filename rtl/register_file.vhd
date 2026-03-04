-- MIPS32 Register File
-- 32 x 32-bit general purpose registers
-- Two asynchronous read ports, one synchronous write port
-- Register $0 is hardwired to zero

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity register_file is
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        -- Read ports (asynchronous)
        read_reg1   : in  reg_addr_t;
        read_reg2   : in  reg_addr_t;
        read_data1  : out word_t;
        read_data2  : out word_t;
        -- Write port (synchronous, on falling edge)
        write_reg   : in  reg_addr_t;
        write_data  : in  word_t;
        reg_write   : in  std_logic;
        -- Debug port (optional)
        debug_reg   : in  reg_addr_t;
        debug_data  : out word_t
    );
end entity register_file;

architecture behavioral of register_file is
    -- Register array
    signal registers : reg_file_array := (others => (others => '0'));

begin
    -- Asynchronous read port 1
    -- Register $0 is always zero
    read_data1 <= (others => '0') when read_reg1 = "00000" else
                  write_data when (reg_write = '1' and write_reg = read_reg1 and write_reg /= "00000") else
                  registers(to_integer(unsigned(read_reg1)));

    -- Asynchronous read port 2
    -- Register $0 is always zero
    read_data2 <= (others => '0') when read_reg2 = "00000" else
                  write_data when (reg_write = '1' and write_reg = read_reg2 and write_reg /= "00000") else
                  registers(to_integer(unsigned(read_reg2)));

    -- Debug port
    debug_data <= (others => '0') when debug_reg = "00000" else
                  registers(to_integer(unsigned(debug_reg)));

    -- Synchronous write port (write on falling edge to avoid write-read conflict)
    process(clk, reset)
    begin
        if reset = '1' then
            -- Reset all registers to zero
            registers <= (others => (others => '0'));
        elsif falling_edge(clk) then
            if reg_write = '1' and write_reg /= "00000" then
                -- Never write to $0 (hardwired to zero)
                registers(to_integer(unsigned(write_reg))) <= write_data;
            end if;
        end if;
    end process;

end architecture behavioral;
