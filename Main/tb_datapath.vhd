library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_datapath is
end tb_datapath;

architecture behavior of tb_datapath is
    signal clk       : STD_LOGIC := '0';
    signal reset     : STD_LOGIC := '0';
    signal instr     : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal readdata  : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal regdst    : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal jump      : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal branch    : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal memtoreg  : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal aluop     : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal alusrc    : STD_LOGIC := '0';
    signal regwrite  : STD_LOGIC := '0';
    signal pc        : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout    : STD_LOGIC_VECTOR(31 downto 0);
    signal writedata : STD_LOGIC_VECTOR(31 downto 0);
    constant clk_period : time := 100 ns;
begin
    uut: entity work.datapath
        port map (
            clk       => clk,
            reset     => reset,
            instr     => instr,
            readdata  => readdata,
            regdst    => regdst,
            jump      => jump,
            branch    => branch,
            memtoreg  => memtoreg,
            aluop     => aluop,
            alusrc    => alusrc,
            regwrite  => regwrite,
            pc        => pc,
            aluout    => aluout,
            writedata => writedata
        );

    clk_process: process
    begin
        for i in 1 to 10 loop
            clk <= '0'; wait for clk_period / 2;
            clk <= '1'; wait for clk_period / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin
        reset <= '1';
        wait for clk_period / 2 - 10 ns;
        reset <= '0';

        instr    <= x"20020005";
        regdst   <= "00"; jump <= "00"; branch <= "000"; memtoreg <= "00";
        aluop    <= "00"; alusrc <= '1'; regwrite <= '1';
        wait for clk_period;

        instr    <= x"2003000C";
        wait for clk_period;

        instr    <= x"00432020";
        regdst   <= "01"; aluop <= "10"; alusrc <= '0';
        wait for clk_period;

        instr    <= x"0082282C";
        regdst   <= "01"; memtoreg <= "01"; aluop <= "00"; alusrc <= '0';
        readdata <= x"00000063";
        wait for clk_period;

        instr    <= x"40430002";
        regwrite <= '0'; branch <= "011"; aluop <= "01"; alusrc <= '0';
        wait for clk_period;

        instr    <= x"48400004";
        branch   <= "000"; jump <= "11"; aluop <= "00"; alusrc <= '1';
        readdata <= x"00000040";
        wait for clk_period;

        instr    <= x"4C400008";
        regdst   <= "10"; memtoreg <= "10"; regwrite <= '1'; jump <= "11";
        aluop    <= "00"; alusrc <= '1'; readdata <= x"00000080";
        wait for clk_period;

        instr    <= x"00403009";
        regdst   <= "01"; memtoreg <= "10"; regwrite <= '1'; jump <= "10";
        aluop    <= "00"; alusrc <= '0';
        wait for clk_period;

        instr    <= (others => '0');
        jump     <= "00"; branch <= "000"; regwrite <= '0';
        wait;
    end process;
end behavior;
