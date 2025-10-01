library ieee;
use ieee.std_logic_1164.all;

entity tb_dffn is
end entity;

architecture sim of tb_dffn is
  constant N          : integer := 32;
  constant CLK_PERIOD : time    := 10 ns;

  signal i_CLK : std_logic := '0';
  signal i_RST : std_logic := '0';
  signal i_WE  : std_logic := '1';  -- enable writes
  signal i_D   : std_logic_vector(N-1 downto 0) := (others => '0');
  signal o_Q   : std_logic_vector(N-1 downto 0);
begin
  -- DUT
  uut: entity work.dffn
    generic map ( N => N )
    port map (
      i_CLK => i_CLK,
      i_RST => i_RST,
      i_WE  => i_WE,
      i_D   => i_D,
      o_Q   => o_Q
    );

  -- Clock
  clk: process
  begin
    while true loop
      i_CLK <= '0'; wait for CLK_PERIOD/2;
      i_CLK <= '1'; wait for CLK_PERIOD/2;
    end loop;
  end process;

  -- Stimulus
  stim: process
  begin
    -- Reset
    i_RST <= '1';
    wait for 2*CLK_PERIOD;
    i_RST <= '0';

    -- Write a few values with WE=1
    wait until i_CLK = '0'; i_D <= (others => '0');
    wait until rising_edge(i_CLK);

    wait until i_CLK = '0'; i_D <= (others => '1');
    wait until rising_edge(i_CLK);

    wait until i_CLK = '0'; i_D <= x"DEADBEEF";
    wait until rising_edge(i_CLK);

    -- Disable WE: should ignore this data
    wait until i_CLK = '0';
    i_D  <= x"A5A5A5A5";
    i_WE <= '0';
    wait until rising_edge(i_CLK);

    -- Re-enable WE: should capture new data
    wait until i_CLK = '0';
    i_WE <= '1';
    i_D  <= x"12345678";
    wait until rising_edge(i_CLK);

    wait;
  end process;
end architecture;
