library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_decoder5to32 is
end entity;

architecture sim of tb_decoder5to32 is
  signal i_sel : std_logic_vector(4 downto 0);
  signal i_en  : std_logic;
  signal o_dec : std_logic_vector(31 downto 0);
begin
  -- DUT
  uut: entity work.decoder5to32
    port map (
      i_sel => i_sel,
      i_en  => i_en,
      o_dec => o_dec
    );

  stim: process
  begin
    -- Start disabled
    i_en  <= '0'; i_sel <= "00000";
    wait for 10 ns;

    -- Enable decoder and sweep through all 32 inputs
    i_en <= '1';
    for i in 0 to 31 loop
      i_sel <= std_logic_vector(to_unsigned(i, 5));
      wait for 10 ns;
    end loop;

    -- Disable again
    i_en <= '0';
    wait for 10 ns;

    wait;
  end process;
end architecture;
