library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity DataMemory is
    port (
        clk       : in  STD_LOGIC;
        memwrite  : in  STD_LOGIC;
        memread   : in  STD_LOGIC;
        address   : in  STD_LOGIC_VECTOR(31 downto 0);
        writedata : in  STD_LOGIC_VECTOR(31 downto 0);
        readdata  : out STD_LOGIC_VECTOR(31 downto 0)
    );
end DataMemory;

architecture behavioral of DataMemory is
    type ram_array is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    signal ram       : ram_array := (others => (others => '0'));
    signal word_addr : STD_LOGIC_VECTOR(5 downto 0);
begin
    word_addr <= address(7 downto 2);

    process (clk)
    begin
        if rising_edge(clk) then
            if memwrite = '1' then
                ram(to_integer(unsigned(word_addr))) <= writedata;
            end if;
        end if;
    end process;

    readdata <= ram(to_integer(unsigned(word_addr))) when memread = '1' else
                (others => '0');
end behavioral;
