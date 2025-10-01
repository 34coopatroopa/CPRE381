library ieee;
use ieee.std_logic_1164.all;

entity mux2_32 is
  port (
    sel  : in  std_logic;                    -- 0: in0, 1: in1
    in0  : in  std_logic_vector(31 downto 0);
    in1  : in  std_logic_vector(31 downto 0);
    outy : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of mux2_32 is
begin
  outy <= in1 when sel = '1' else in0;
end architecture;
