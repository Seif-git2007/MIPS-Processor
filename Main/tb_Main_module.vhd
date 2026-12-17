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
    begin
        wait for clk_period / 2 - 10 ns;
        RST <= '0';
        wait;
    end process;
end behavior;
