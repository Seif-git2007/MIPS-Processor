library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control is
    port (
        opcode   : in  STD_LOGIC_VECTOR(5 downto 0);
        funct    : in  STD_LOGIC_VECTOR(5 downto 0);
        regdst   : out STD_LOGIC_VECTOR(1 downto 0);
        jump     : out STD_LOGIC_VECTOR(1 downto 0);
        branch   : out STD_LOGIC_VECTOR(2 downto 0);
        memread  : out STD_LOGIC;
        memtoreg : out STD_LOGIC_VECTOR(1 downto 0);
        aluop    : out STD_LOGIC_VECTOR(1 downto 0);
        memwrite : out STD_LOGIC;
        alusrc   : out STD_LOGIC;
        regwrite : out STD_LOGIC
    );
end control;

architecture Behavioral of control is
begin
    process(opcode, funct)
    begin
        regdst   <= "00";
        jump     <= "00";
        branch   <= "000";
        memread  <= '0';
        memtoreg <= "00";
        aluop    <= "00";
        memwrite <= '0';
        alusrc   <= '0';
        regwrite <= '0';

        case opcode is
            when "000000" =>
                if funct = "101100" then
                    regdst   <= "01";
                    memread  <= '1';
                    memtoreg <= "01";
                    regwrite <= '1';
                elsif funct = "001001" then
                    regdst   <= "01";
                    jump     <= "10";
                    memtoreg <= "10";
                    regwrite <= '1';
                else
                    regdst   <= "01";
                    aluop    <= "10";
                    regwrite <= '1';
                end if;
            when "001000" =>
                alusrc   <= '1';
                regwrite <= '1';
            when "100011" =>
                memread  <= '1';
                memtoreg <= "01";
                alusrc   <= '1';
                regwrite <= '1';
            when "101011" =>
                memwrite <= '1';
                alusrc   <= '1';
            when "000100" =>
                branch   <= "001";
                aluop    <= "01";
            when "000101" =>
                branch   <= "010";
                aluop    <= "01";
            when "010000" =>
                branch   <= "011";
                aluop    <= "01";
            when "010001" =>
                branch   <= "100";
                aluop    <= "01";
            when "000110" =>
                branch   <= "101";
                aluop    <= "01";
            when "000111" =>
                branch   <= "110";
                aluop    <= "01";
            when "000010" =>
                jump     <= "01";
            when "010010" =>
                jump     <= "11";
                memread  <= '1';
                alusrc   <= '1';
            when "010011" =>
                regdst   <= "10";
                jump     <= "11";
                memread  <= '1';
                memtoreg <= "10";
                alusrc   <= '1';
                regwrite <= '1';
            when others =>
                null;
        end case;
    end process;
end Behavioral;
