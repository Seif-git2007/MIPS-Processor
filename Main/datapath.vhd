library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity datapath is
    port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;
        instr     : in  STD_LOGIC_VECTOR(31 downto 0);
        readdata  : in  STD_LOGIC_VECTOR(31 downto 0);
        regdst    : in  STD_LOGIC_VECTOR(1 downto 0);
        jump      : in  STD_LOGIC_VECTOR(1 downto 0);
        branch    : in  STD_LOGIC_VECTOR(2 downto 0);
        memtoreg  : in  STD_LOGIC_VECTOR(1 downto 0);
        aluop     : in  STD_LOGIC_VECTOR(1 downto 0);
        alusrc    : in  STD_LOGIC;
        regwrite  : in  STD_LOGIC;
        pc        : out STD_LOGIC_VECTOR(31 downto 0);
        aluout    : out STD_LOGIC_VECTOR(31 downto 0);
        writedata : out STD_LOGIC_VECTOR(31 downto 0)
    );
end datapath;

architecture Behavioral of datapath is
    signal pc_reg          : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal pc_next         : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_plus_4       : STD_LOGIC_VECTOR(31 downto 0);
    signal branch_target   : STD_LOGIC_VECTOR(31 downto 0);
    signal jump_addr       : STD_LOGIC_VECTOR(31 downto 0);
    signal branch_mux_out  : STD_LOGIC_VECTOR(31 downto 0);
    signal sign_ext        : STD_LOGIC_VECTOR(31 downto 0);
    signal shifted_imm     : STD_LOGIC_VECTOR(31 downto 0);
    signal src1            : STD_LOGIC_VECTOR(31 downto 0);
    signal src2            : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_in2         : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_result      : STD_LOGIC_VECTOR(31 downto 0);
    signal write_back_data : STD_LOGIC_VECTOR(31 downto 0);
    signal write_reg_sel   : STD_LOGIC_VECTOR(4 downto 0);
    signal alu_ctrl_op     : STD_LOGIC_VECTOR(3 downto 0);
    signal rs_sel          : STD_LOGIC_VECTOR(4 downto 0);
    signal rt_sel          : STD_LOGIC_VECTOR(4 downto 0);
    signal rd_sel          : STD_LOGIC_VECTOR(4 downto 0);
    signal funct_field     : STD_LOGIC_VECTOR(5 downto 0);
    signal z_flag          : STD_LOGIC;
    signal n_flag          : STD_LOGIC;
    signal v_flag          : STD_LOGIC;
    signal c_flag          : STD_LOGIC;
    signal pc_src          : STD_LOGIC;
begin
    rs_sel      <= instr(25 downto 21);
    rt_sel      <= instr(20 downto 16);
    rd_sel      <= instr(15 downto 11);
    funct_field <= instr(5 downto 0);

    process(clk, reset)
    begin
        if reset = '1' then
            pc_reg <= (others => '0');
        elsif rising_edge(clk) then
            pc_reg <= pc_next;
        end if;
    end process;

    pc <= pc_reg;

    pc_plus_4 <= std_logic_vector(unsigned(pc_reg) + 4);

    sign_ext <= x"FFFF" & instr(15 downto 0) when instr(15) = '1' else
                x"0000" & instr(15 downto 0);

    shifted_imm   <= sign_ext(29 downto 0) & "00";
    branch_target <= std_logic_vector(unsigned(pc_plus_4) + unsigned(shifted_imm));
    jump_addr     <= pc_plus_4(31 downto 28) & instr(25 downto 0) & "00";

    write_reg_sel <= rt_sel when regdst = "00" else
                     rd_sel when regdst = "01" else
                     "11111";

    alu_in2 <= sign_ext when alusrc = '1' else src2;

    write_back_data <= alu_result when memtoreg = "00" else
                       readdata   when memtoreg = "01" else
                       pc_plus_4;
    
    branch_mux_out <= branch_target when pc_src = '1' else pc_plus_4;

    pc_next <= branch_mux_out when jump = "00" else
               jump_addr      when jump = "01" else
               src1           when jump = "10" else
               readdata;

    RF_unit: entity work.RegisterFile
        port map (
            read_sel1  => rs_sel,
            read_sel2  => rt_sel,
            write_sel  => write_reg_sel,
            write_ena  => regwrite,
            clk        => clk,
            write_data => write_back_data,
            data1      => src1,
            data2      => src2
        );

    ALU_ctrl_unit: entity work.ALUControl
        port map (
            aluop        => aluop,
            funct        => funct_field,
            aluoperation => alu_ctrl_op
        );

    ALU_unit: entity work.ALU
        port map (
            data1   => src1,
            data2   => alu_in2,
            aluop   => alu_ctrl_op,
            dataout => alu_result,
            zflag   => z_flag,
            nflag   => n_flag,
            vflag   => v_flag,
            cflag   => c_flag
        );

    Branch_ctrl_unit: entity work.BranchControl
        port map (
            branch => branch,
            nflag  => n_flag,
            zflag  => z_flag,
            cflag  => c_flag,
            vflag  => v_flag,
            pcsrc  => pc_src
        );

    aluout    <= alu_result;
    writedata <= src2;
end Behavioral;
