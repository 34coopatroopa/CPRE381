library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_regfile is
end entity;

architecture sim of tb_regfile is
  signal clk      : std_logic := '0';
  signal rst      : std_logic := '0';
  signal RegWrite : std_logic := '0';
  signal rs1, rs2, rd : std_logic_vector(4 downto 0) := (others => '0');
  signal wd, rd1, rd2 : std_logic_vector(31 downto 0);

  constant CLK_PERIOD : time := 10 ns;
begin
  -- DUT
  uut: entity work.regfile
    port map (
      clk      => clk,
      rst      => rst,
      RegWrite => RegWrite,
      rs1      => rs1,
      rs2      => rs2,
      rd       => rd,
      wd       => wd,
      rd1      => rd1,
      rd2      => rd2
    );

  -- Clock
  clk_process: process
  begin
    while true loop
      clk <= '0'; wait for CLK_PERIOD/2;
      clk <= '1'; wait for CLK_PERIOD/2;
    end loop;
  end process;

  -- Stimulus
  stim: process
  begin
    -- Reset
    rst <= '1'; wait for 2*CLK_PERIOD;
    rst <= '0';

    -- Write value 0xAAAA5555 into register 5
    rd <= "00101"; wd <= x"AAAA5555"; RegWrite <= '1';
    wait for CLK_PERIOD;
    RegWrite <= '0';

    -- Write value 0x12345678 into register 10
    rd <= "01010"; wd <= x"12345678"; RegWrite <= '1';
    wait for CLK_PERIOD;
    RegWrite <= '0';

    -- Read reg 5 into rd1, reg 10 into rd2
    rs1 <= "00101"; rs2 <= "01010";
    wait for CLK_PERIOD;

    -- Check reg0 is always zero
    rs1 <= "00000"; rs2 <= "00000";
    wait for CLK_PERIOD;

    wait;
  end process;
end architecture;
