library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALUControl is
    port (
        aluop        : in  STD_LOGIC_VECTOR(1 downto 0);
        funct        : in  STD_LOGIC_VECTOR(5 downto 0);
        aluoperation : out STD_LOGIC_VECTOR(3 downto 0)
    );
end ALUControl;

architecture Behavioral of ALUControl is
begin
    aluoperation <= "0010" when aluop = "00" else
                    "0110" when aluop = "01" else
                    "0010" when (aluop = "10" and funct = "100000") else
                    "0110" when (aluop = "10" and funct = "100010") else
                    "0000" when (aluop = "10" and funct = "100100") else
                    "0001" when (aluop = "10" and funct = "100101") else
                    "0111" when (aluop = "10" and funct = "101010") else
                    "1100" when (aluop = "10" and funct = "100111") else
                    "0010";
end Behavioral;
