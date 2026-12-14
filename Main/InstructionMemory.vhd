library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity InstructionMemory is
    port (
        pc    : in  STD_LOGIC_VECTOR(31 downto 0);
        instr : out STD_LOGIC_VECTOR(31 downto 0)
    );
end InstructionMemory;

architecture behavioral of InstructionMemory is
    type rom_array is array (0 to 63) of STD_LOGIC_VECTOR(31 downto 0);

    constant rom : rom_array := (
        0      => x"20020005",
        1      => x"2003000C",
        2      => x"2067FFF7",
        3      => x"00E22025",
        4      => x"00642824",
        5      => x"00A42820",
        6      => x"10A7000A",
        7      => x"0064202A",
        8      => x"10800001",
        9      => x"20050000",
        10     => x"00E2202A",
        11     => x"00853820",
        12     => x"00E23822",
        13     => x"AC670044",
        14     => x"8C020050",
        15     => x"08000011",
        16     => x"20020001",
        17     => x"AC020054",
        others => (others => '0')
    );
begin
    instr <= rom(to_integer(unsigned(pc(7 downto 2))));
end behavioral;
