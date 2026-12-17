library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Mips is
    port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        instr     : in  STD_LOGIC_VECTOR(31 downto 0);
        readdata  : in  STD_LOGIC_VECTOR(31 downto 0);
        pc        : out STD_LOGIC_VECTOR(31 downto 0);
        aluout    : out STD_LOGIC_VECTOR(31 downto 0);
        writedata : out STD_LOGIC_VECTOR(31 downto 0);
        memwrite  : out STD_LOGIC;
        memread   : out STD_LOGIC
    );
end Mips;

architecture Behavioral of Mips is
    signal opcode_sig   : STD_LOGIC_VECTOR(5 downto 0);
    signal funct_sig    : STD_LOGIC_VECTOR(5 downto 0);
    signal regdst_sig   : STD_LOGIC_VECTOR(1 downto 0);
    signal jump_sig     : STD_LOGIC_VECTOR(1 downto 0);
    signal branch_sig   : STD_LOGIC_VECTOR(2 downto 0);
    signal memtoreg_sig : STD_LOGIC_VECTOR(1 downto 0);
    signal aluop_sig    : STD_LOGIC_VECTOR(1 downto 0);
    signal alusrc_sig   : STD_LOGIC;
    signal regwrite_sig : STD_LOGIC;
begin
    opcode_sig <= instr(31 downto 26);
    funct_sig  <= instr(5 downto 0);

    control_unit: entity work.control
        port map (
            opcode   => opcode_sig,
            funct    => funct_sig,
            regdst   => regdst_sig,
            jump     => jump_sig,
            branch   => branch_sig,
            memread  => memread,
            memtoreg => memtoreg_sig,
            aluop    => aluop_sig,
            memwrite => memwrite,
            alusrc   => alusrc_sig,
            regwrite => regwrite_sig
        );

    datapath_unit: entity work.datapath
        port map (
            clk       => clk,
            reset     => reset,
            instr     => instr,
            readdata  => readdata,
            regdst    => regdst_sig,
            jump      => jump_sig,
            branch    => branch_sig,
            memtoreg  => memtoreg_sig,
            aluop     => aluop_sig,
            alusrc    => alusrc_sig,
            regwrite  => regwrite_sig,
            pc        => pc,
            aluout    => aluout,
            writedata => writedata
        );
end Behavioral;
