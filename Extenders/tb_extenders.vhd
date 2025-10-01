library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_extenders is
end tb_extenders;

architecture sim of tb_extenders is
    signal imm12   : std_logic_vector(11 downto 0);
    signal signout : std_logic_vector(31 downto 0);
    signal zeroout : std_logic_vector(31 downto 0);

begin
    -- DUT instantiations
    sign_inst: entity work.sign_ext12
        port map (
            imm12 => imm12,
            imm32 => signout
        );

    zero_inst: entity work.zero_ext12
        port map (
            imm12 => imm12,
            imm32 => zeroout
        );

    -- Stimulus
    stim: process
    begin
        -- Test a positive number: 0x007 (decimal 7)
        imm12 <= "000000000111";
        wait for 10 ns;

        -- Test a negative number: 0xFFF (decimal -1 in 12-bit two's complement)
        imm12 <= "111111111111";
        wait for 10 ns;

        -- Test another negative: 0x800 (decimal -2048 in 12-bit two's complement)
        imm12 <= "100000000000";
        wait for 10 ns;

        -- Test mid positive: 0x123
        imm12 <= "000100100011";
        wait for 10 ns;

        wait; -- stop sim
    end process;
end sim;
