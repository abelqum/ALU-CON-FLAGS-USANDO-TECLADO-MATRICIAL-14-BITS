Library IEEE;
Use IEEE.std_logic_1164.all;

Entity FAS14b is
    port(
        a, b : in std_logic_vector(13 downto 0);
        s_r : in std_logic;
        s   : out std_logic_vector(13 downto 0);
        OvF: out std_logic;
        ZF: out std_logic;
        SF: out std_logic;
        Cout: out std_logic
    );
end FAS14b;

architecture behavioral of FAS14b is

    component FAS is
        port(
            a, b, c_in, x : in std_logic;
            s, c_out : out std_logic
        );
    end component;

    signal c : std_logic_vector(14 downto 0);
    signal s_interno : std_logic_vector(13 downto 0);

begin

    gen: for i in 0 to 13 generate
        fas_inst: FAS port map(
            a => a(i),
            b => b(i),
            c_in => c(i),
            x => s_r,
            s => s_interno(i), 
            c_out => c(i + 1)
        );
    end generate;

    c(0) <= s_r;
    Cout <= c(14);
    OvF <= c(14) xor c(13);
    SF <= s_interno(13);
    ZF <= '1' when s_interno = (s_interno'range => '0') else '0';
    s <= s_interno;

end behavioral;