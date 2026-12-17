library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Main_module is
    port (
        CLK       : in  STD_LOGIC;
        RST       : in  STD_LOGIC;
        Writedata : out STD_LOGIC_VECTOR(31 downto 0);
        dataadr   : out STD_LOGIC_VECTOR(31 downto 0);
        memwrite  : out STD_LOGIC
    );
end Main_module;

architecture Behavioral of Main_module is
    signal pc_sig        : STD_LOGIC_VECTOR(31 downto 0);
    signal instr_sig     : STD_LOGIC_VECTOR(31 downto 0);
    signal readdata_sig  : STD_LOGIC_VECTOR(31 downto 0);
    signal aluout_sig    : STD_LOGIC_VECTOR(31 downto 0);
    signal writedata_sig : STD_LOGIC_VECTOR(31 downto 0);
    signal memwrite_sig  : STD_LOGIC;
    signal memread_sig   : STD_LOGIC;
begin
    mips_unit: entity work.Mips
        port map (
            clk       => CLK,
            reset     => RST,
            instr     => instr_sig,
            readdata  => readdata_sig,
            pc        => pc_sig,
            aluout    => aluout_sig,
            writedata => writedata_sig,
            memwrite  => memwrite_sig,
            memread   => memread_sig
        );

    imem_unit: entity work.InstructionMemory
        port map (
            pc    => pc_sig,
            instr => instr_sig
        );

    dmem_unit: entity work.DataMemory
        port map (
            clk       => CLK,
            memwrite  => memwrite_sig,
            memread   => memread_sig,
            address   => aluout_sig,
            writedata => writedata_sig,
            readdata  => readdata_sig
        );

    Writedata <= writedata_sig;
    dataadr   <= aluout_sig;
    memwrite  <= memwrite_sig;
end Behavioral;
