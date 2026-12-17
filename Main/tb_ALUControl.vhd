library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_ALUControl is
end tb_ALUControl;

architecture behavior of tb_ALUControl is
    signal aluop        : STD_LOGIC_VECTOR(1 downto 0) := "00";
    signal funct        : STD_LOGIC_VECTOR(5 downto 0) := (others => '0');
    signal aluoperation : STD_LOGIC_VECTOR(3 downto 0);
begin
    uut: entity work.ALUControl
        port map (
            aluop        => aluop,
            funct        => funct,
            aluoperation => aluoperation
        );

    stim_proc: process
    begin
        aluop <= "00"; funct <= "111111";
        wait for 100 ns;

        aluop <= "01"; funct <= "000000";
        wait for 100 ns;

        aluop <= "10";
        funct <= "100000"; wait for 100 ns;
        funct <= "100010"; wait for 100 ns;
        funct <= "100100"; wait for 100 ns;
        funct <= "100101"; wait for 100 ns;
        funct <= "101010"; wait for 100 ns;
        funct <= "100111"; wait for 100 ns;

        aluop <= "00"; funct <= (others => '0');
        wait for 100 ns;

        wait;
    end process;
end behavior;
