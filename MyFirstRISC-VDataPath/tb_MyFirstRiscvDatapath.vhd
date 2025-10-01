library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_MyFirstRiscvDatapath is
end entity;

architecture sim of tb_MyFirstRiscvDatapath is
  signal clk, rst      : std_logic := '0';
  signal RegWrite      : std_logic := '0';
  signal rs1, rs2, rd  : std_logic_vector(4 downto 0) := (others => '0');
  signal ALUSrc        : std_logic := '0';
  signal nAdd_Sub      : std_logic := '0';
  signal imm           : std_logic_vector(31 downto 0) := (others => '0');
  signal alu_res       : std_logic_vector(31 downto 0);

  constant Z : std_logic_vector(4 downto 0) := "00000";

  -- convenience function for register indices
  function X(n: integer) return std_logic_vector is
  begin
    return std_logic_vector(to_unsigned(n, 5));
  end function;

begin
  -- DUT
  dut: entity work.MyFirstRiscvDatapath
    port map (
      i_CLK       => clk,
      i_RST       => rst,
      i_RegWrite  => RegWrite,
      i_rs1       => rs1,
      i_rs2       => rs2,
      i_rd        => rd,
      i_ALUSrc    => ALUSrc,
      i_nAdd_Sub  => nAdd_Sub,
      i_imm       => imm,
      o_ALUResult => alu_res
    );

  -- 10 ns clock
  clk_proc: process
  begin
    while true loop
      clk <= '0'; wait for 5 ns;
      clk <= '1'; wait for 5 ns;
    end loop;
  end process;

  -- stimulus
  stim: process
    -- local procedures
    procedure step is
    begin
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;

    procedure set_addi(rd_i: integer; k: integer) is
    begin
      wait until falling_edge(clk);
      rs1      <= Z;
      rs2      <= Z;
      rd       <= X(rd_i);
      ALUSrc   <= '1';
      nAdd_Sub <= '0';
      RegWrite <= '1';
      imm      <= std_logic_vector(to_signed(k, 32));
      step;
    end procedure;

    procedure set_rr(op_add: boolean; rd_i, rs1_i, rs2_i: integer) is
    begin
      wait until falling_edge(clk);
      rs1      <= X(rs1_i);
      rs2      <= X(rs2_i);
      rd       <= X(rd_i);
      ALUSrc   <= '0';
      if op_add then
        nAdd_Sub <= '0';  -- add
      else
        nAdd_Sub <= '1';  -- sub
      end if;
      RegWrite <= '1';
      imm      <= (others => '0');
      step;
    end procedure;

  begin
    -- reset
    rst <= '1'; RegWrite <= '0';
    wait for 20 ns;
    rst <= '0';
    wait until rising_edge(clk);

    -- immediates: x1..x10 = 1..10
    set_addi(1, 1);
    set_addi(2, 2);
    set_addi(3, 3);
    set_addi(4, 4);
    set_addi(5, 5);
    set_addi(6, 6);
    set_addi(7, 7);
    set_addi(8, 8);
    set_addi(9, 9);
    set_addi(10, 10);

    -- add/sub chain
    set_rr(true , 11, 1, 2);    -- x11 = 3
    set_rr(false, 12, 11, 3);   -- x12 = 0
    set_rr(true , 13, 12, 4);   -- x13 = 4
    set_rr(false, 14, 13, 5);   -- x14 = -1
    set_rr(true , 15, 14, 6);   -- x15 = 5
    set_rr(false, 16, 15, 7);   -- x16 = -2
    set_rr(true , 17, 16, 8);   -- x17 = 6
    set_rr(false, 18, 17, 9);   -- x18 = -3
    set_rr(true , 19, 18, 10);  -- x19 = 7

    set_addi(20, -35);          -- x20 = -35
    set_rr(true , 21, 19, 20);  -- x21 = -28

    wait for 50 ns;
    wait;
  end process;
end architecture;
