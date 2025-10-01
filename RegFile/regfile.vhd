library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity regfile is
  port (
    clk      : in  std_logic;
    rst      : in  std_logic;
    RegWrite : in  std_logic;
    rs1      : in  std_logic_vector(4 downto 0);   -- read address 1
    rs2      : in  std_logic_vector(4 downto 0);   -- read address 2
    rd       : in  std_logic_vector(4 downto 0);   -- write address
    wd       : in  std_logic_vector(31 downto 0);  -- write data
    rd1      : out std_logic_vector(31 downto 0);  -- read data 1
    rd2      : out std_logic_vector(31 downto 0)   -- read data 2
  );
end entity regfile;

architecture structural of regfile is
  -- Decoder outputs (one-hot write enables)
  signal we_decoded : std_logic_vector(31 downto 0);

  -- Flattened register outputs (32 × 32 = 1024 bits)
  signal regs_flat : std_logic_vector(32*32-1 downto 0);
begin
  ----------------------------------------------------------------
  -- Decoder: converts 5-bit rd into one-hot enables
  ----------------------------------------------------------------
  dec: entity work.decoder5to32
    port map (
      i_sel  => rd,
      i_en   => RegWrite,
      o_dec => we_decoded
    );

  ----------------------------------------------------------------
  -- Register 0: always returns zero
  ----------------------------------------------------------------
  regs_flat(31 downto 0) <= (others => '0');

  ----------------------------------------------------------------
  -- Registers 1 through 31
  ----------------------------------------------------------------
  gen_regs: for i in 1 to 31 generate
    reg_i: entity work.dffn
      generic map (N => 32)
      port map (
        i_CLK => clk,
        i_RST => rst,
        i_WE  => we_decoded(i),
        i_D   => wd,
        o_Q   => regs_flat((i+1)*32-1 downto i*32)
      );
  end generate;

  ----------------------------------------------------------------
  -- Read MUX 1 (for rs1)
  ----------------------------------------------------------------
  mux1: entity work.mux32to1
    port map (
      sel  => rs1,
      din  => regs_flat,
      dout => rd1
    );

  ----------------------------------------------------------------
  -- Read MUX 2 (for rs2)
  ----------------------------------------------------------------
  mux2: entity work.mux32to1
    port map (
      sel  => rs2,
      din  => regs_flat,
      dout => rd2
    );
end architecture structural;
