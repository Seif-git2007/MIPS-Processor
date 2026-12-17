library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Mips is
end tb_Mips;

architecture behavior of tb_Mips is
    signal clk       : STD_LOGIC := '0';
    signal reset     : STD_LOGIC := '1';
    signal instr     : STD_LOGIC_VECTOR(31 downto 0);
    signal readdata  : STD_LOGIC_VECTOR(31 downto 0);
    signal pc        : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout    : STD_LOGIC_VECTOR(31 downto 0);
    signal writedata : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite  : STD_LOGIC;
    signal memread   : STD_LOGIC;

    constant clk_period : time := 100 ns;

    type mem_array is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    constant test_rom : mem_array := (
        0      => x"8C0A0000",
        1      => x"8C0B0004",
        2      => x"20010004",
        3      => x"20020004",
        4      => x"0022182C",
        5      => x"AC030020",
        6      => x"00202027",
        7      => x"AC040024",
        8      => x"14220036",
        9      => x"14240001",
        10     => x"AC0000FC",
        11     => x"416A0033",
        12     => x"414B0001",
        13     => x"AC0000FC",
        14     => x"454B0030",
        15     => x"44220001",
        16     => x"AC0000FC",
        17     => x"196A002D",
        18     => x"18220001",
        19     => x"AC0000FC",
        20     => x"1C22002A",
        21     => x"1D6A0001",
        22     => x"AC0000FC",
        23     => x"48200008",
        24     => x"AC0000FC",
        25     => x"4C20000C",
        26     => x"AC06002C",
        27     => x"08000020",
        28     => x"AC0000FC",
        29     => x"AC1F0028",
        30     => x"03E03009",
        31     => x"AC0000FC",
        32     => x"20070063",
        33     => x"AC070030",
        63     => x"AC0000FC",
        others => (others => '0')
    );

    signal test_ram : mem_array := (
        0      => x"80000000",
        1      => x"7FFFFFFF",
        2      => x"00000042",
        3      => x"00000064",
        4      => x"00000074",
        others => (others => '0')
    );
begin
    uut: entity work.Mips
        port map (
            clk       => clk,
            reset     => reset,
            instr     => instr,
            readdata  => readdata,
            pc        => pc,
            aluout    => aluout,
            writedata => writedata,
            memwrite  => memwrite,
            memread   => memread
        );

    instr    <= test_rom(to_integer(unsigned(pc(7 downto 2))));
    readdata <= test_ram(to_integer(unsigned(aluout(7 downto 2)))) when memread = '1' else
                (others => '0');

    ram_write_proc: process (clk)
    begin
        if rising_edge(clk) then
            if memwrite = '1' then
                test_ram(to_integer(unsigned(aluout(7 downto 2)))) <= writedata;
            end if;
        end if;
    end process;

    clk_process: process
    begin
        for i in 1 to 30 loop
            clk <= '0'; wait for clk_period / 2;
            clk <= '1'; wait for clk_period / 2;
        end loop;
        wait;
    end process;

    stim_proc: process
    begin
        wait for clk_period / 2 - 10 ns;
        reset <= '0';
        wait;
    end process;
end behavior;
