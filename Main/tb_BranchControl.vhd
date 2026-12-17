library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_BranchControl is
end tb_BranchControl;

architecture behavior of tb_BranchControl is
    signal branch : STD_LOGIC_VECTOR(2 downto 0) := "000";
    signal nflag  : STD_LOGIC := '0';
    signal zflag  : STD_LOGIC := '0';
    signal cflag  : STD_LOGIC := '0';
    signal vflag  : STD_LOGIC := '0';
    signal pcsrc  : STD_LOGIC;
begin
    uut: entity work.BranchControl
        port map (
            branch => branch,
            nflag  => nflag,
            zflag  => zflag,
            cflag  => cflag,
            vflag  => vflag,
            pcsrc  => pcsrc
        );

    stim_proc: process
    begin
        branch <= "000"; nflag <= '1'; zflag <= '1'; vflag <= '0';
        wait for 100 ns;

        branch <= "001"; zflag <= '1'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;
        zflag <= '0';
        wait for 100 ns;

        branch <= "010"; zflag <= '0';
        wait for 100 ns;
        zflag <= '1';
        wait for 100 ns;

        branch <= "011"; zflag <= '0'; nflag <= '1'; vflag <= '0';
        wait for 100 ns;
        nflag <= '0'; vflag <= '1';
        wait for 100 ns;
        nflag <= '0'; vflag <= '0';
        wait for 100 ns;

        branch <= "100"; nflag <= '0'; vflag <= '0';
        wait for 100 ns;
        nflag <= '1'; vflag <= '0';
        wait for 100 ns;

        branch <= "101"; zflag <= '1'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;
        zflag <= '0'; nflag <= '1'; vflag <= '0';
        wait for 100 ns;
        zflag <= '0'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;

        branch <= "110"; zflag <= '0'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;
        zflag <= '1'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;

        branch <= "000"; zflag <= '0'; nflag <= '0'; vflag <= '0';
        wait for 100 ns;

        wait;
    end process;
end behavior;
