library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_simple_rv32 is
end tb_simple_rv32;

architecture sim of tb_simple_rv32 is
  signal clk, rst        : std_logic := '0';
  signal alu_src         : std_logic := '0';
  signal reg_write       : std_logic := '0';
  signal mem_write       : std_logic := '0';
  signal mem_to_reg      : std_logic := '0';
  signal alu_op          : std_logic := '0';

  signal rs1, rs2, rd    : std_logic_vector(4 downto 0);
  signal imm12           : std_logic_vector(11 downto 0);

  constant CLK_PERIOD : time := 10 ns;

begin
  --------------------------------------------------------------------
  -- DUT
  --------------------------------------------------------------------
  uut: entity work.simple_rv32
    port map (
      clk        => clk,
      rst        => rst,
      alu_src    => alu_src,
      reg_write  => reg_write,
      mem_write  => mem_write,
      mem_to_reg => mem_to_reg,
      alu_op     => alu_op,
      rs1        => rs1,
      rs2        => rs2,
      rd         => rd,
      imm12      => imm12
    );

  --------------------------------------------------------------------
  -- Clock
  --------------------------------------------------------------------
  clk_process : process
  begin
    while true loop
      clk <= '0'; wait for CLK_PERIOD/2;
      clk <= '1'; wait for CLK_PERIOD/2;
    end loop;
  end process;

  --------------------------------------------------------------------
  -- Stimulus
  --------------------------------------------------------------------
  stim_proc : process
  begin
    -- Reset
    rst <= '1'; wait for 2*CLK_PERIOD;
    rst <= '0'; wait for 2*CLK_PERIOD;

    ------------------------------------------------------------
    -- addi x25, x0, 0   ; Load &A into x25
    ------------------------------------------------------------
    alu_src    <= '1'; reg_write <= '1'; mem_write <= '0';
    mem_to_reg <= '0'; alu_op <= '0';
    rs1 <= "00000"; rs2 <= "00000"; rd <= "11001"; imm12 <= x"000";
    wait for CLK_PERIOD;

    ------------------------------------------------------------
    -- addi x26, x0, 256 ; Load &B into x26
    ------------------------------------------------------------
    rd <= "11010"; imm12 <= x"100";
    wait for CLK_PERIOD;

    ------------------------------------------------------------
    -- Repeat pattern: lw → add → sw for A[0..6]
    ------------------------------------------------------------
    for i in 0 to 6 loop
      ----------------------------------------------------------
      -- lw x2, (i*4)(x25) ; load A[i] into x2
      ----------------------------------------------------------
      alu_src    <= '1'; reg_write <= '1'; mem_write <= '0';
      mem_to_reg <= '1'; alu_op <= '0';
      rs1 <= "11001"; rs2 <= "00000"; rd <= "00010"; 
      imm12 <= std_logic_vector(to_unsigned(i*4,12));
      wait for CLK_PERIOD;

      ----------------------------------------------------------
      -- add x1, x1, x2 ; accumulate sum
      ----------------------------------------------------------
      alu_src    <= '0'; reg_write <= '1'; mem_write <= '0';
      mem_to_reg <= '0'; alu_op <= '0';
      rs1 <= "00001"; rs2 <= "00010"; rd <= "00001"; 
      wait for CLK_PERIOD;

      ----------------------------------------------------------
      -- sw x1, (i*4)(x26) ; store sum in B[i]
      ----------------------------------------------------------
      alu_src    <= '1'; reg_write <= '0'; mem_write <= '1';
      mem_to_reg <= '0'; alu_op <= '0';
      rs1 <= "11010"; rs2 <= "00001"; 
      imm12 <= std_logic_vector(to_unsigned(i*4,12));
      wait for CLK_PERIOD;
    end loop;

    ------------------------------------------------------------
    -- addi x27, x0, 512 ; Load &B[64] into x27
    ------------------------------------------------------------
    alu_src    <= '1'; reg_write <= '1'; mem_write <= '0';
    mem_to_reg <= '0'; alu_op <= '0';
    rs1 <= "00000"; rd <= "11011"; imm12 <= x"200";
    wait for CLK_PERIOD;

    ------------------------------------------------------------
    -- sw x1, -4(x27) ; Store sum into B[63]
    ------------------------------------------------------------
    alu_src    <= '1'; reg_write <= '0'; mem_write <= '1';
    mem_to_reg <= '0'; alu_op <= '0';
    rs1 <= "11011"; rs2 <= "00001"; 
    imm12 <= std_logic_vector(to_unsigned(16#FFF#,12)); -- -4 signed
    wait for CLK_PERIOD;

    wait;
  end process;

end architecture sim;
