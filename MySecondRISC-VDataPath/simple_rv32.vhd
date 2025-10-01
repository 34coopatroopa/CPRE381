library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity simple_rv32 is
  port (
    clk        : in  std_logic;
    rst        : in  std_logic;

    -- Control signals
    alu_src    : in  std_logic;  -- 0 = rs2, 1 = imm
    reg_write  : in  std_logic;
    mem_write  : in  std_logic;
    mem_to_reg : in  std_logic;  -- 0 = ALU result, 1 = Memory read
    alu_op     : in  std_logic;  -- 0 = add, 1 = sub

    -- Register addresses
    rs1        : in  std_logic_vector(4 downto 0);
    rs2        : in  std_logic_vector(4 downto 0);
    rd         : in  std_logic_vector(4 downto 0);

    -- Immediate
    imm12      : in  std_logic_vector(11 downto 0)
  );
end entity simple_rv32;

architecture structural of simple_rv32 is
  -- Internal signals
  signal rs1_data, rs2_data : std_logic_vector(31 downto 0);
  signal imm32              : std_logic_vector(31 downto 0);
  signal alu_b, alu_result  : std_logic_vector(31 downto 0);
  signal mem_q, wb_data     : std_logic_vector(31 downto 0);
begin

  --------------------------------------------------------------------
  -- Sign extender
  --------------------------------------------------------------------
  ext: entity work.sign_ext12
    port map (
      imm12 => imm12,
      imm32 => imm32
    );

  --------------------------------------------------------------------
  -- Register file
  --------------------------------------------------------------------
  rf: entity work.regfile
    port map (
      clk      => clk,
      rst      => rst,
      RegWrite => reg_write,
      rs1      => rs1,
      rs2      => rs2,
      rd       => rd,
      wd       => wb_data,      -- write-back data
      rd1      => rs1_data,
      rd2      => rs2_data
    );

  --------------------------------------------------------------------
  -- ALU input mux (select immediate or rs2)
  --------------------------------------------------------------------
  alu_b <= rs2_data when alu_src = '0' else imm32;

  --------------------------------------------------------------------
  -- ALU
  --------------------------------------------------------------------
  alu: entity work.alu_addsub
    port map (
      i_A        => rs1_data,
      i_B        => alu_b,
      i_nAdd_Sub => alu_op,
      o_C        => alu_result
    );

  --------------------------------------------------------------------
  -- Data Memory
  --------------------------------------------------------------------
  dmem: entity work.mem
    port map (
      clk  => clk,
      we   => mem_write,
      addr => alu_result(11 downto 2), -- word addressing
      data => rs2_data,
      q    => mem_q
    );

  --------------------------------------------------------------------
  -- Write-back mux (MemtoReg is critical!)
  --------------------------------------------------------------------
  wb_data <= alu_result when mem_to_reg = '0' else mem_q;

end architecture structural;
