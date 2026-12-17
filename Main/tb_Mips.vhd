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

    -- Bonus + core verification ROM (exercises lwr, nor, bne, blt, bge, ble, bgt, jm, jalm, jalr, j)
    constant test_rom : mem_array := (
        0      => x"8C0A0000", -- lw   $10, 0($0)      ($10 = INT_MIN = 0x80000000)
        1      => x"8C0B0004", -- lw   $11, 4($0)      ($11 = INT_MAX = 0x7FFFFFFF)
        2      => x"20010004", -- addi $1, $0, 4       ($1  = 4)
        3      => x"20020004", -- addi $2, $0, 4       ($2  = 4)
        4      => x"0022182C", -- lwr  $3, $1, $2      ($3  = Mem[8] = 0x42)
        5      => x"AC030020", -- sw   $3, 32($0)      (CP1: addr 0x20, data 0x00000042)
        6      => x"00202027", -- nor  $4, $1, $0      ($4  = 0xFFFFFFFB = -5)
        7      => x"AC040024", -- sw   $4, 36($0)      (CP2: addr 0x24, data 0xFFFFFFFB)
        8      => x"14220036", -- bne  $1, $2, +54     (not taken; wrong -> trap at word 63)
        9      => x"14240001", -- bne  $1, $4, +1      (taken -> word 11)
        10     => x"AC0000FC", -- TRAP
        11     => x"416A0033", -- blt  $11, $10, +51   (not taken, overflow: INT_MAX < INT_MIN false)
        12     => x"414B0001", -- blt  $10, $11, +1    (taken, overflow: INT_MIN < INT_MAX true -> word 14)
        13     => x"AC0000FC", -- TRAP
        14     => x"454B0030", -- bge  $10, $11, +48   (not taken, overflow: INT_MIN >= INT_MAX false)
        15     => x"44220001", -- bge  $1, $2, +1      (taken: 4 >= 4 true -> word 17)
        16     => x"AC0000FC", -- TRAP
        17     => x"196A002D", -- ble  $11, $10, +45   (not taken, overflow: INT_MAX <= INT_MIN false)
        18     => x"18220001", -- ble  $1, $2, +1      (taken: 4 <= 4 true -> word 20)
        19     => x"AC0000FC", -- TRAP
        20     => x"1C22002A", -- bgt  $1, $2, +42     (not taken: 4 > 4 false)
        21     => x"1D6A0001", -- bgt  $11, $10, +1    (taken, overflow: INT_MAX > INT_MIN true -> word 23)
        22     => x"AC0000FC", -- TRAP
        23     => x"48200008", -- jm   8($1)           (PC <= Mem[12] = 0x64 = word 25)
        24     => x"AC0000FC", -- TRAP
        25     => x"4C20000C", -- jalm 12($1)          ($31 <= 0x68, PC <= Mem[16] = 0x74 = word 29)
        26     => x"AC06002C", -- sw   $6, 44($0)      (CP4 after jalr return: addr 0x2C, data 0x0000007C)
        27     => x"08000020", -- j    32              (PC <= 0x80 = word 32)
        28     => x"AC0000FC", -- TRAP
        29     => x"AC1F0028", -- sw   $31, 40($0)     (CP3 after jalm: addr 0x28, data 0x00000068)
        30     => x"03E03009", -- jalr $6, $31         ($6 <= 0x7C, PC <= $31 = 0x68 = word 26)
        31     => x"AC0000FC", -- TRAP
        32     => x"20070063", -- addi $7, $0, 99      ($7 = 0x63)
        33     => x"AC070030", -- sw   $7, 48($0)      (CP5 final pass: addr 0x30, data 0x00000063)
        63     => x"AC0000FC", -- TRAP
        others => (others => '0')
    );

    signal test_ram : mem_array := (
        0      => x"80000000", -- INT_MIN
        1      => x"7FFFFFFF", -- INT_MAX
        2      => x"00000042", -- lwr payload at byte addr 8
        3      => x"00000064", -- jm target at byte addr 12 (word 25)
        4      => x"00000074", -- jalm target at byte addr 16 (word 29)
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

    -- Behavioral ROM & RAM feeding Mips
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
        variable cp1_ok : boolean := false;
        variable cp2_ok : boolean := false;
        variable cp3_ok : boolean := false;
        variable cp4_ok : boolean := false;
        variable cp5_ok : boolean := false;
    begin
        wait for clk_period / 2 - 10 ns;
        reset <= '0';

        for cycle in 1 to 30 loop
            wait until rising_edge(clk);
            if memwrite = '1' then
                assert aluout /= x"000000FC"
                    report "FAIL [tb_Mips]: Hit branch/jump TRAP instruction!"
                    severity failure;

                if aluout = x"00000020" and writedata = x"00000042" then
                    cp1_ok := true;
                    report "PASS [tb_Mips]: CP1 lwr verified (0x42)" severity note;
                elsif aluout = x"00000024" and writedata = x"FFFFFFFB" then
                    cp2_ok := true;
                    report "PASS [tb_Mips]: CP2 nor verified (0xFFFFFFFB)" severity note;
                elsif aluout = x"00000028" and writedata = x"00000068" then
                    cp3_ok := true;
                    report "PASS [tb_Mips]: CP3 branches + jm + jalm ($ra=0x68) verified" severity note;
                elsif aluout = x"0000002C" and writedata = x"0000007C" then
                    cp4_ok := true;
                    report "PASS [tb_Mips]: CP4 jalr ($6=0x7C) verified" severity note;
                elsif aluout = x"00000030" and writedata = x"00000063" then
                    cp5_ok := true;
                    report "PASS [tb_Mips]: CP5 full bonus suite completed (0x63)" severity note;
                else
                    report "FAIL [tb_Mips]: Unexpected memory write!" severity failure;
                end if;
            end if;
        end loop;

        assert cp1_ok and cp2_ok and cp3_ok and cp4_ok and cp5_ok
            report "FAIL [tb_Mips]: Not all bonus checkpoints were reached!"
            severity failure;

        report "PASS [tb_Mips]: All 5 checkpoints (core + 9 bonus instructions) passed!" severity note;
        wait;
    end process;
end behavior;
