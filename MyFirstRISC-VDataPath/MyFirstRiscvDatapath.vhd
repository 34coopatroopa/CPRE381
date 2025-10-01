library ieee;
use ieee.std_logic_1164.all;

entity MyFirstRiscvDatapath is
  port (
    i_CLK       : in  std_logic;
    i_RST       : in  std_logic;

    -- regfile control
    i_RegWrite  : in  std_logic;
    i_rs1       : in  std_logic_vector(4 downto 0);
    i_rs2       : in  std_logic_vector(4 downto 0);
    i_rd        : in  std_logic_vector(4 downto 0);

    -- ALU control
    i_ALUSrc    : in  std_logic;                    -- 0: B=rs2, 1: B=imm
    i_nAdd_Sub  : in  std_logic;                    -- 0:add, 1:sub

    -- immediate (already 32-bit for this lab)
    i_imm       : in  std_logic_vector(31 downto 0);

    -- visibility
    o_ALUResult : out std_logic_vector(31 downto 0)
  );
end entity;

architecture structural of MyFirstRiscvDatapath is
  signal rf_A, rf_B  : std_logic_vector(31 downto 0);
  signal alu_B       : std_logic_vector(31 downto 0);
  signal alu_C       : std_logic_vector(31 downto 0);
begin
  -- Register file
    RF: entity work.regfile
    port map (
        clk     => i_CLK,
        rst     => i_RST,
        RegWrite=> i_RegWrite,
        rd      => i_rd,
        wd      => alu_C,      -- writeback from ALU
        rs1     => i_rs1,
        rs2     => i_rs2,
        rd1  => rf_A,
        rd2  => rf_B
    );

  -- B-input select (rs2 vs imm)
  BSEL: entity work.mux2_32
    port map (
      sel  => i_ALUSrc,
      in0  => rf_B,
      in1  => i_imm,
      outy => alu_B
    );

  -- Add/Sub ALU
  ALU: entity work.alu_addsub
    port map (
      i_A        => rf_A,
      i_B        => alu_B,
      i_nAdd_Sub => i_nAdd_Sub,
      o_C        => alu_C
    );

  o_ALUResult <= alu_C;
end architecture;
