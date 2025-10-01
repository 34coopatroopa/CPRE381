library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_dmem is
end tb_dmem;

architecture sim of tb_dmem is
    -- Clock and control
    signal clk  : std_logic := '0';
    signal we   : std_logic := '0';
    signal addr : std_logic_vector(9 downto 0) := (others => '0');
    signal data : std_logic_vector(31 downto 0) := (others => '0');
    signal q    : std_logic_vector(31 downto 0);

    -- Arrays to hold original and copied values
    type word_array is array (0 to 9) of std_logic_vector(31 downto 0);
    signal orig_values : word_array := (others => (others => '0'));
    signal copy_values : word_array := (others => (others => '0'));

    constant CLK_PERIOD : time := 10 ns;

begin
    --------------------------------------------------------------------
    -- Clock process
    --------------------------------------------------------------------
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD/2;
        clk <= '1';
        wait for CLK_PERIOD/2;
    end process;

    --------------------------------------------------------------------
    -- DUT instantiation
    --------------------------------------------------------------------
    dmem : entity work.mem
        port map (
            clk  => clk,
            we   => we,
            addr => addr,
            data => data,
            q    => q
        );

    --------------------------------------------------------------------
    -- Stimulus process
    --------------------------------------------------------------------
    stim : process
    begin
        ----------------------------------------------------------------
        -- Step 1: Read first 10 values into orig_values
        ----------------------------------------------------------------
        for i in 0 to 9 loop
            addr <= std_logic_vector(to_unsigned(i, addr'length));
            we   <= '0';
            wait until rising_edge(clk);
            orig_values(i) <= q;
        end loop;

        ----------------------------------------------------------------
        -- Step 2: Write them back starting at 0x100
        ----------------------------------------------------------------
        for i in 0 to 9 loop
            addr <= std_logic_vector(to_unsigned(16#100# + i, addr'length));
            data <= orig_values(i);
            we   <= '1';
            wait until rising_edge(clk);
        end loop;
        we <= '0';

        ----------------------------------------------------------------
        -- Step 3: Read them back into copy_values
        ----------------------------------------------------------------
        for i in 0 to 9 loop
            addr <= std_logic_vector(to_unsigned(16#100# + i, addr'length));
            we   <= '0';
            wait until rising_edge(clk);
            copy_values(i) <= q;
        end loop;

        wait; -- stop simulation
    end process;

end sim;
