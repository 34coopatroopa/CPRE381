library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity alu_addsub is
  port (
    i_A        : in  std_logic_vector(31 downto 0);
    i_B        : in  std_logic_vector(31 downto 0);
    i_nAdd_Sub : in  std_logic;  -- 0:add, 1:sub
    o_C        : out std_logic_vector(31 downto 0)
  );
end entity;

architecture rtl of alu_addsub is
  signal A_s, B_s, C_s : signed(31 downto 0);
begin
  A_s <= signed(i_A);
  B_s <= signed(i_B);
  C_s <= A_s - B_s when i_nAdd_Sub = '1' else A_s + B_s;
  o_C <= std_logic_vector(C_s);
end architecture;
