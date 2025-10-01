library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mux32to1 is
end entity;

architecture sim of tb_mux32to1 is
  signal sel   : std_logic_vector(4 downto 0) := (others => '0');
  signal din   : std_logic_vector(32*32-1 downto 0);
  signal dout  : std_logic_vector(31 downto 0);

  -- separate signals for each 32-bit word (easy to see in wave)
  signal w0  : std_logic_vector(31 downto 0);
  signal w1  : std_logic_vector(31 downto 0);
  signal w2  : std_logic_vector(31 downto 0);
  signal w3  : std_logic_vector(31 downto 0);
  signal w4  : std_logic_vector(31 downto 0);
  signal w5  : std_logic_vector(31 downto 0);
  signal w6  : std_logic_vector(31 downto 0);
  signal w7  : std_logic_vector(31 downto 0);
  signal w8  : std_logic_vector(31 downto 0);
  signal w9  : std_logic_vector(31 downto 0);
  signal w10 : std_logic_vector(31 downto 0);
  signal w11 : std_logic_vector(31 downto 0);
  signal w12 : std_logic_vector(31 downto 0);
  signal w13 : std_logic_vector(31 downto 0);
  signal w14 : std_logic_vector(31 downto 0);
  signal w15 : std_logic_vector(31 downto 0);
  signal w16 : std_logic_vector(31 downto 0);
  signal w17 : std_logic_vector(31 downto 0);
  signal w18 : std_logic_vector(31 downto 0);
  signal w19 : std_logic_vector(31 downto 0);
  signal w20 : std_logic_vector(31 downto 0);
  signal w21 : std_logic_vector(31 downto 0);
  signal w22 : std_logic_vector(31 downto 0);
  signal w23 : std_logic_vector(31 downto 0);
  signal w24 : std_logic_vector(31 downto 0);
  signal w25 : std_logic_vector(31 downto 0);
  signal w26 : std_logic_vector(31 downto 0);
  signal w27 : std_logic_vector(31 downto 0);
  signal w28 : std_logic_vector(31 downto 0);
  signal w29 : std_logic_vector(31 downto 0);
  signal w30 : std_logic_vector(31 downto 0);
  signal w31 : std_logic_vector(31 downto 0);
begin
  uut: entity work.mux32to1
    port map (
      sel  => sel,
      din  => din,
      dout => dout
    );

  -- map slices of din into named signals
  w0  <= din(31 downto 0);
  w1  <= din(63 downto 32);
  w2  <= din(95 downto 64);
  w3  <= din(127 downto 96);
  w4  <= din(159 downto 128);
  w5  <= din(191 downto 160);
  w6  <= din(223 downto 192);
  w7  <= din(255 downto 224);
  w8  <= din(287 downto 256);
  w9  <= din(319 downto 288);
  w10 <= din(351 downto 320);
  w11 <= din(383 downto 352);
  w12 <= din(415 downto 384);
  w13 <= din(447 downto 416);
  w14 <= din(479 downto 448);
  w15 <= din(511 downto 480);
  w16 <= din(543 downto 512);
  w17 <= din(575 downto 544);
  w18 <= din(607 downto 576);
  w19 <= din(639 downto 608);
  w20 <= din(671 downto 640);
  w21 <= din(703 downto 672);
  w22 <= din(735 downto 704);
  w23 <= din(767 downto 736);
  w24 <= din(799 downto 768);
  w25 <= din(831 downto 800);
  w26 <= din(863 downto 832);
  w27 <= din(895 downto 864);
  w28 <= din(927 downto 896);
  w29 <= din(959 downto 928);
  w30 <= din(991 downto 960);
  w31 <= din(1023 downto 992);

  stim: process
  begin
    -- initialize din: each word = its index
    for i in 0 to 31 loop
      din((i+1)*32-1 downto i*32) <= std_logic_vector(to_unsigned(i, 32));
    end loop;

    -- sweep through all select values
    for i in 0 to 31 loop
      sel <= std_logic_vector(to_unsigned(i, 5));
      wait for 10 ns;
    end loop;

    wait;
  end process;
end architecture;
