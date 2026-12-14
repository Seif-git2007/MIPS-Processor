library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_DataMemory is
end tb_DataMemory;

architecture behavior of tb_DataMemory is
    signal clk       : STD_LOGIC := '0';
    signal memwrite  : STD_LOGIC := '0';
    signal memread   : STD_LOGIC := '0';
    signal address   : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal writedata : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal readdata  : STD_LOGIC_VECTOR(31 downto 0);
    constant clk_period : time := 100 ns;
begin
    uut: entity work.DataMemory
        port map (
            clk       => clk,
            memwrite  => memwrite,
            memread   => memread,
            address   => address,
            writedata => writedata,
            readdata  => readdata
        );

    clk_process: process
    begin
        for i in 1 to 6 loop
            clk <= '0'; wait for clk_period / 2;
            clk <= '1'; wait for clk_period / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin
        wait for clk_period / 2 - 10 ns;

        address <= x"00000050"; writedata <= x"00000007";
        memwrite <= '1'; memread <= '1';
        wait for clk_period;

        address <= x"00000054"; writedata <= x"0000000B";
        wait for clk_period;

        address <= x"00000050"; writedata <= x"000000FF";
        memwrite <= '0';
        wait for clk_period;

        address <= x"00000054";
        wait for clk_period;

        memread <= '0';
        wait for clk_period;

        wait;
    end process;
end behavior;
