-- MIPS32 Data Memory
-- Harvard architecture - separate instruction and data memory
-- 4KB data memory with byte, halfword, and word access support

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
use work.mips32_pkg.ALL;

entity data_memory is
    generic (
        MEM_SIZE : integer := 4096  -- Size in bytes (default 4KB)
    );
    port (
        clk         : in  std_logic;
        reset       : in  std_logic;
        -- Read/Write interface
        address     : in  word_t;
        write_data  : in  word_t;
        mem_read    : in  std_logic;
        mem_write   : in  std_logic;
        byte_enable : in  std_logic;  -- 1=byte access
        half_enable : in  std_logic;  -- 1=halfword access
        unsigned_access : in  std_logic;
        read_data   : out word_t
    );
end entity data_memory;

architecture behavioral of data_memory is
    -- Byte array for memory
    type mem_array is array (0 to MEM_SIZE-1) of std_logic_vector(7 downto 0);
    signal mem : mem_array := (others => (others => '0'));

    -- Address calculation
    signal word_addr : integer range 0 to MEM_SIZE-1;
    signal byte_offset : std_logic_vector(1 downto 0);

    -- Read data signals
    signal read_word     : word_t;
    signal read_halfword : std_logic_vector(15 downto 0);
    signal read_byte     : std_logic_vector(7 downto 0);
    signal aligned_read  : word_t;

begin
    -- Address calculation
    word_addr <= to_integer(unsigned(address)) mod MEM_SIZE;
    byte_offset <= address(1 downto 0);

    -- Synchronous write process
    process(clk)
        variable addr : integer;
    begin
        if rising_edge(clk) then
            if mem_write = '1' then
                addr := word_addr;

                if byte_enable = '1' then
                    -- Byte write
                    case byte_offset is
                        when "00" =>
                            mem(addr) <= write_data(7 downto 0);
                        when "01" =>
                            mem(addr) <= write_data(7 downto 0);
                        when "10" =>
                            mem(addr) <= write_data(7 downto 0);
                        when "11" =>
                            mem(addr) <= write_data(7 downto 0);
                        when others =>
                            null;
                    end case;
                elsif half_enable = '1' then
                    -- Halfword write (2 bytes)
                    case byte_offset(1) is
                        when '0' =>
                            mem(addr) <= write_data(7 downto 0);
                            if addr + 1 < MEM_SIZE then
                                mem(addr + 1) <= write_data(15 downto 8);
                            end if;
                        when '1' =>
                            mem(addr) <= write_data(7 downto 0);
                            if addr + 1 < MEM_SIZE then
                                mem(addr + 1) <= write_data(15 downto 8);
                            end if;
                        when others =>
                            null;
                    end case;
                else
                    -- Word write (4 bytes)
                    if addr < MEM_SIZE then
                        mem(addr) <= write_data(7 downto 0);
                    end if;
                    if addr + 1 < MEM_SIZE then
                        mem(addr + 1) <= write_data(15 downto 8);
                    end if;
                    if addr + 2 < MEM_SIZE then
                        mem(addr + 2) <= write_data(23 downto 16);
                    end if;
                    if addr + 3 < MEM_SIZE then
                        mem(addr + 3) <= write_data(31 downto 24);
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- Combinational read process
    process(address, mem, byte_enable, half_enable, unsigned_access)
        variable addr : integer;
        variable rdata : word_t;
    begin
        addr := to_integer(unsigned(address)) mod MEM_SIZE;

        -- Read 4 bytes (word)
        rdata(7 downto 0)   := mem(addr);
        if addr + 1 < MEM_SIZE then
            rdata(15 downto 8)  := mem(addr + 1);
        else
            rdata(15 downto 8)  := (others => '0');
        end if;
        if addr + 2 < MEM_SIZE then
            rdata(23 downto 16) := mem(addr + 2);
        else
            rdata(23 downto 16) := (others => '0');
        end if;
        if addr + 3 < MEM_SIZE then
            rdata(31 downto 24) := mem(addr + 3);
        else
            rdata(31 downto 24) := (others => '0');
        end if;

        read_word <= rdata;

        -- Handle byte/halfword access
        if byte_enable = '1' then
            read_byte <= rdata(7 downto 0);
            if unsigned_access = '1' then
                aligned_read <= x"000000" & rdata(7 downto 0);
            else
                -- Sign extend
                if rdata(7) = '1' then
                    aligned_read <= x"FFFFFF" & rdata(7 downto 0);
                else
                    aligned_read <= x"000000" & rdata(7 downto 0);
                end if;
            end if;
        elsif half_enable = '1' then
            read_halfword <= rdata(15 downto 0);
            if unsigned_access = '1' then
                aligned_read <= x"0000" & rdata(15 downto 0);
            else
                -- Sign extend
                if rdata(15) = '1' then
                    aligned_read <= x"FFFF" & rdata(15 downto 0);
                else
                    aligned_read <= x"0000" & rdata(15 downto 0);
                end if;
            end if;
        else
            aligned_read <= rdata;
        end if;
    end process;

    -- Output read data
    read_data <= aligned_read when mem_read = '1' else (others => '0');

end architecture behavioral;
