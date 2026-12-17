library ieee;
use ieee.std_logic_1164.all;

entity tb_RegisterFile is
end tb_RegisterFile;

architecture behavior of tb_RegisterFile is
    signal read_sel1, read_sel2, write_sel : std_logic_vector(4 downto 0) := (others => '0');
    signal write_ena : std_logic := '0';
    signal clk       : std_logic := '0';
    signal write_data : std_logic_vector(31 downto 0) := (others => '0');
    signal data1, data2 : std_logic_vector(31 downto 0);
    constant clk_period : time := 100 ns;
begin
    uut: entity work.RegisterFile
        port map (
            read_sel1  => read_sel1,
            read_sel2  => read_sel2,
            write_sel  => write_sel,
            write_ena  => write_ena,
            clk        => clk,
            write_data => write_data,
            data1      => data1,
            data2      => data2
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

        write_sel <= "00010"; write_data <= x"00000005"; write_ena <= '1';
        wait for clk_period;

        write_sel <= "00011"; write_data <= x"0000000C";
        wait for clk_period;

        write_ena <= '0';
        read_sel1 <= "00010"; read_sel2 <= "00011";
        wait for clk_period;

        write_sel <= "00000"; write_data <= x"FFFFFFFF"; write_ena <= '1';
        read_sel1 <= "00000";
        wait for clk_period;

        write_sel <= "00010"; write_data <= x"DEADBEEF"; write_ena <= '0';
        read_sel1 <= "00010";
        wait for clk_period;

        wait;
    end process;
end behavior;
