-- MIPS32 Instruction Memory
-- Harvard architecture - separate instruction and data memory
-- 4KB instruction memory (1024 x 32-bit words)

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity instruction_memory is
    generic (
        MEM_SIZE : integer := 4096  -- Size in bytes (default 4KB)
    );
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        -- Read interface (synchronous)
        address     : in  word_t;
        instruction : out word_t;
        -- Initialization interface
        init_addr   : in  word_t;
        init_data   : in  word_t;
        init_we     : in  std_logic
    );
end entity instruction_memory;

architecture behavioral of instruction_memory is
    -- Calculate number of 32-bit words
    constant NUM_WORDS : integer := MEM_SIZE / 4;

    -- Instruction memory array
    type mem_array is array (0 to NUM_WORDS-1) of word_t;
    signal mem : mem_array := (others => (others => '0'));

    -- Word-aligned address
    signal word_addr : integer range 0 to NUM_WORDS-1;

begin
    -- Calculate word address (address / 4, lower 2 bits ignored for word alignment)
    word_addr <= to_integer(unsigned(address(ADDR_WIDTH-1 downto 2))) mod NUM_WORDS;

    -- Synchronous read
    process(clk)
    begin
        if rising_edge(clk) then
            instruction <= mem(word_addr);
        end if;
    end process;

    -- Memory initialization (for simulation/testing)
    process(clk)
    begin
        if rising_edge(clk) then
            if init_we = '1' then
                mem(to_integer(unsigned(init_addr(ADDR_WIDTH-1 downto 2))) mod NUM_WORDS) <= init_data;
            end if;
        end if;
    end process;

end architecture behavioral;
