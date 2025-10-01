library ieee;
use ieee.std_logic_1164.all;

entity dffn is
  generic (
    N : integer := 32
  );
  port (
    i_CLK : in  std_logic;
    i_RST : in  std_logic;
    i_WE  : in  std_logic;  -- write enable
    i_D   : in  std_logic_vector(N-1 downto 0);
    o_Q   : out std_logic_vector(N-1 downto 0)
  );
end entity;

architecture structural of dffn is
begin
  gen_dffs: for i in 0 to N-1 generate
    dff_inst: entity work.dffg
      port map (
        i_CLK => i_CLK,
        i_RST => i_RST,
        i_WE  => i_WE,
        i_D   => i_D(i),
        o_Q   => o_Q(i)
      );
  end generate;
end structural;
