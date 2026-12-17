library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_control is
end tb_control;

architecture behavior of tb_control is
    signal opcode   : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal funct    : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal regdst   : STD_LOGIC_VECTOR(1 downto 0);
    signal jump     : STD_LOGIC_VECTOR(1 downto 0);
    signal branch   : STD_LOGIC_VECTOR(2 downto 0);
    signal memread  : STD_LOGIC;
    signal memtoreg : STD_LOGIC_VECTOR(1 downto 0);
    signal aluop    : STD_LOGIC_VECTOR(1 downto 0);
    signal memwrite : STD_LOGIC;
    signal alusrc   : STD_LOGIC;
    signal regwrite : STD_LOGIC;
begin
    uut: entity work.control
        port map (
            opcode   => opcode,
            funct    => funct,
            regdst   => regdst,
            jump     => jump,
            branch   => branch,
            memread  => memread,
            memtoreg => memtoreg,
            aluop    => aluop,
            memwrite => memwrite,
            alusrc   => alusrc,
            regwrite => regwrite
        );

    stim_proc: process
    begin
        opcode <= "000000"; funct <= "100000"; wait for 100 ns;
        opcode <= "000000"; funct <= "100111"; wait for 100 ns;

        opcode <= "000000"; funct <= "101100"; wait for 100 ns;

        opcode <= "000000"; funct <= "001001"; wait for 100 ns;

        opcode <= "001000"; funct <= "000000"; wait for 100 ns;

        opcode <= "100011"; funct <= "000000"; wait for 100 ns;

        opcode <= "101011"; funct <= "000000"; wait for 100 ns;

        opcode <= "000100"; funct <= "000000"; wait for 100 ns;

        opcode <= "000101"; funct <= "000000"; wait for 100 ns;

        opcode <= "010000"; funct <= "000000"; wait for 100 ns;

        opcode <= "010001"; funct <= "000000"; wait for 100 ns;

        opcode <= "000110"; funct <= "000000"; wait for 100 ns;

        opcode <= "000111"; funct <= "000000"; wait for 100 ns;

        opcode <= "000010"; funct <= "000000"; wait for 100 ns;

        opcode <= "010010"; funct <= "000000"; wait for 100 ns;

        opcode <= "010011"; funct <= "000000"; wait for 100 ns;

        opcode <= "111111"; funct <= "000000"; wait for 100 ns;

        opcode <= "000000"; funct <= "000000"; wait for 100 ns;

        wait;
    end process;
end behavior;
