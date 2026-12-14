library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_InstructionMemory is
end tb_InstructionMemory;

architecture behavior of tb_InstructionMemory is
    signal pc    : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal instr : STD_LOGIC_VECTOR(31 downto 0);
begin
    uut: entity work.InstructionMemory
        port map (pc => pc, instr => instr);

    stim_proc: process
    begin
        pc <= x"00000000"; wait for 10 ns;
        pc <= x"00000004"; wait for 10 ns;
        pc <= x"00000008"; wait for 10 ns;
        pc <= x"0000000C"; wait for 10 ns;
        pc <= x"00000010"; wait for 10 ns;
        pc <= x"00000014"; wait for 10 ns;
        pc <= x"00000018"; wait for 10 ns;
        pc <= x"0000001C"; wait for 10 ns;
        pc <= x"00000020"; wait for 10 ns;
        pc <= x"00000024"; wait for 10 ns;
        pc <= x"00000028"; wait for 10 ns;
        pc <= x"0000002C"; wait for 10 ns;
        pc <= x"00000030"; wait for 10 ns;
        pc <= x"00000034"; wait for 10 ns;
        pc <= x"00000038"; wait for 10 ns;
        pc <= x"0000003C"; wait for 10 ns;
        pc <= x"00000040"; wait for 10 ns;
        pc <= x"00000044"; wait for 10 ns;
        pc <= x"00000048"; wait for 10 ns;
        pc <= x"00000000"; wait for 10 ns;
        wait;
    end process;
end behavior;
