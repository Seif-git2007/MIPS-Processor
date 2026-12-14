library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BranchControl is
    port (
        branch : in  STD_LOGIC_VECTOR(2 downto 0);
        nflag  : in  STD_LOGIC;
        zflag  : in  STD_LOGIC;
        cflag  : in  STD_LOGIC;
        vflag  : in  STD_LOGIC;
        pcsrc  : out STD_LOGIC
    );
end BranchControl;

architecture Behavioral of BranchControl is
    signal lt : STD_LOGIC;
begin
    lt <= vflag xor nflag;

    pcsrc <= zflag             when branch = "001" else
             not zflag         when branch = "010" else
             lt                when branch = "011" else
             not lt            when branch = "100" else
             lt or zflag       when branch = "101" else
             not (lt or zflag) when branch = "110" else
             '0';
end Behavioral;
