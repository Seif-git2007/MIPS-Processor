library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Main_module is
end tb_Main_module;

architecture behavior of tb_Main_module is
    signal CLK       : STD_LOGIC := '0';
    signal RST       : STD_LOGIC := '1';
    signal Writedata : STD_LOGIC_VECTOR(31 downto 0);
    signal dataadr   : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite  : STD_LOGIC;

    constant clk_period : time := 100 ns;
begin
    uut: entity work.Main_module
        port map (
            CLK       => CLK,
            RST       => RST,
            Writedata => Writedata,
            dataadr   => dataadr,
            memwrite  => memwrite
        );

    clk_process: process
    begin
        for i in 1 to 20 loop
            CLK <= '0'; wait for clk_period / 2;
            CLK <= '1'; wait for clk_period / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
        variable store_80_ok : boolean := false;
        variable store_84_ok : boolean := false;
    begin
        wait for clk_period / 2 - 10 ns;
        RST <= '0';

        for cycle in 1 to 20 loop
            wait until rising_edge(CLK);
            if memwrite = '1' then
                if dataadr = x"00000050" and Writedata = x"00000007" then
                    store_80_ok := true;
                    report "PASS [Cycle " & integer'image(cycle) & "]: Mem[80] <= 7"
                        severity note;
                elsif dataadr = x"00000054" and Writedata = x"00000007" then
                    assert store_80_ok
                        report "FAIL [tb_Main_module]: Mem[84] written before Mem[80]!"
                        severity failure;
                    store_84_ok := true;
                    report "PASS [Cycle " & integer'image(cycle) & "]: Mem[84] <= 7 (Official Pass Condition)"
                        severity note;
                else
                    report "FAIL [Cycle " & integer'image(cycle) & "]: Unexpected memory write!"
                        severity failure;
                end if;
            end if;
        end loop;

        assert store_80_ok and store_84_ok
            report "FAIL [tb_Main_module]: Official Phase 2 pass condition (Mem[84] = 7) was NOT reached!"
            severity failure;

        report "PASS [tb_Main_module]: Official Phase 2 18-instruction test passed!"
            severity note;
        wait;
    end process;
end behavior;
