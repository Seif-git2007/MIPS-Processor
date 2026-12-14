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
        wait; -- stop the clock
    end process;

    stim_proc: process
    begin
        wait for clk_period / 2 - 10 ns; -- 10 ns before the edge

        -- 1) Write 7 to address 80 (x"50")
        address <= x"00000050"; writedata <= x"00000007";
        memwrite <= '1'; memread <= '1';
        wait for 5 ns;
        assert readdata = x"00000000"
            report "Test 1: written before the clock edge" severity error;
        wait for clk_period - 5 ns;
        assert readdata = x"00000007"
            report "Test 1: write to address 80 failed" severity error;

        -- 2) Write 11 to address 84 (x"54")
        address <= x"00000054"; writedata <= x"0000000B";
        wait for clk_period;
        assert readdata = x"0000000B"
            report "Test 2: write to address 84 failed" severity error;

        -- 3) memwrite = 0: address 80 must keep 7
        address <= x"00000050"; writedata <= x"000000FF";
        memwrite <= '0';
        wait for clk_period;
        assert readdata = x"00000007"
            report "Test 3: address 80 changed" severity error;

        -- 4) Read address 84 again
        address <= x"00000054";
        wait for clk_period;
        assert readdata = x"0000000B"
            report "Test 4: address 84 changed" severity error;

        -- 5) memread = 0: output must be zero
        memread <= '0';
        wait for clk_period;
        assert readdata = x"00000000"
            report "Test 5: output not zero when memread = 0" severity error;

        report "tb_DataMemory finished" severity note;
        wait;
    end process;
end behavior;