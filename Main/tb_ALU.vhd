library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ALU is
end tb_ALU;

architecture behavior of tb_ALU is
    signal data1   : std_logic_vector(31 downto 0) := (others => '0');
    signal data2   : std_logic_vector(31 downto 0) := (others => '0');
    signal aluop   : std_logic_vector(3 downto 0)  := (others => '0');
    signal dataout : std_logic_vector(31 downto 0);
    signal zflag   : std_logic;
    signal nflag   : std_logic;
    signal vflag   : std_logic;
    signal cflag   : std_logic;

    constant OP_AND : std_logic_vector(3 downto 0) := "0000";
    constant OP_OR  : std_logic_vector(3 downto 0) := "0001";
    constant OP_ADD : std_logic_vector(3 downto 0) := "0010";
    constant OP_SUB : std_logic_vector(3 downto 0) := "0110";
    constant OP_NOR : std_logic_vector(3 downto 0) := "1100";
    constant OP_SLT : std_logic_vector(3 downto 0) := "0111";
begin
    uut: entity work.ALU
        port map (
            data1   => data1,
            data2   => data2,
            aluop   => aluop,
            dataout => dataout,
            zflag   => zflag,
            nflag   => nflag,
            vflag   => vflag,
            cflag   => cflag
        );

    stim_proc: process
    begin
        aluop <= OP_AND; data1 <= x"F0F00F0F"; data2 <= x"0FF0FF00"; wait for 10 ns;
        aluop <= OP_AND; data1 <= x"FFFFFFFF"; data2 <= x"FFFFFFFF"; wait for 10 ns;
        aluop <= OP_AND; data1 <= x"AAAAAAAA"; data2 <= x"55555555"; wait for 10 ns;

        aluop <= OP_OR;  data1 <= x"F000000F"; data2 <= x"0FF000F0"; wait for 10 ns;
        aluop <= OP_OR;  data1 <= x"00000000"; data2 <= x"00000000"; wait for 10 ns;

        aluop <= OP_ADD; data1 <= x"00000005"; data2 <= x"00000003"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"00000005"; data2 <= x"FFFFFFFD"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"00000005"; data2 <= x"FFFFFFFB"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"FFFFFFFF"; data2 <= x"00000001"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"7FFFFFFF"; data2 <= x"00000001"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"80000000"; data2 <= x"FFFFFFFF"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"80000000"; data2 <= x"00000000"; wait for 10 ns;
        aluop <= OP_ADD; data1 <= x"80000000"; data2 <= x"80000000"; wait for 10 ns;

        aluop <= OP_SUB; data1 <= x"0000000A"; data2 <= x"00000004"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"00000004"; data2 <= x"0000000A"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"12345678"; data2 <= x"12345678"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"00000000"; data2 <= x"00000001"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"80000000"; data2 <= x"00000001"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"00000000"; data2 <= x"80000000"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"7FFFFFFF"; data2 <= x"FFFFFFFF"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"80000000"; data2 <= x"80000000"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"FFFFFFFF"; data2 <= x"80000000"; wait for 10 ns;
        aluop <= OP_SUB; data1 <= x"80000000"; data2 <= x"00000000"; wait for 10 ns;

        aluop <= OP_NOR; data1 <= x"00000000"; data2 <= x"00000000"; wait for 10 ns;
        aluop <= OP_NOR; data1 <= x"0000FFFF"; data2 <= x"FFFF0000"; wait for 10 ns;
        aluop <= OP_NOR; data1 <= x"FFFFFFFF"; data2 <= x"00000000"; wait for 10 ns;

        aluop <= OP_SLT; data1 <= x"00000003"; data2 <= x"00000005"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"00000005"; data2 <= x"00000003"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"FFFFFFFB"; data2 <= x"FFFFFFFE"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"FFFFFFFE"; data2 <= x"00000005"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"00000005"; data2 <= x"FFFFFFFE"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"00000005"; data2 <= x"00000005"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"80000000"; data2 <= x"00000001"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"7FFFFFFF"; data2 <= x"FFFFFFFF"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"80000000"; data2 <= x"7FFFFFFF"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"7FFFFFFF"; data2 <= x"80000000"; wait for 10 ns;
        aluop <= OP_SLT; data1 <= x"80000000"; data2 <= x"80000000"; wait for 10 ns;

        aluop <= OP_AND; data1 <= (others => '0'); data2 <= (others => '0');
        wait for 10 ns;
        wait;
    end process;
end behavior;
