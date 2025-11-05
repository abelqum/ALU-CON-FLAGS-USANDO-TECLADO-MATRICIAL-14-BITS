library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Multiplicador7b is
port(
    Multiplicando  : in  std_logic_vector(6 downto 0);
    Multiplicador  : in  std_logic_vector(6 downto 0);
    Producto_Final : out std_logic_vector(13 downto 0);
    OvF : out std_logic;
    ZF  : out std_logic;
    SF  : out std_logic;
    Cout: out std_logic
);
end Multiplicador7b;

architecture Behavioral of Multiplicador7b is

    component FAS14b is
    port(
        a, b : in  std_logic_vector(13 downto 0);
        s_r  : in  std_logic;
        s    : out std_logic_vector(13 downto 0);
        OvF, ZF, SF, Cout: out std_logic
    );
    end component;

    type tipo_pp_7b is array (0 to 6) of std_logic_vector(6 downto 0);
    signal productos_parciales_7b : tipo_pp_7b;
    
    type tipo_pp_14b is array (0 to 6) of std_logic_vector(13 downto 0);
    signal productos_desplazados_14b : tipo_pp_14b;
    
    type tipo_suma is array (0 to 5) of std_logic_vector(13 downto 0);
    signal sumas_intermedias : tipo_suma;
    
    signal producto_interno : std_logic_vector(13 downto 0);

begin

    generar_pp_i: for i in 0 to 6 generate
        generar_pp_j: for j in 0 to 6 generate
            productos_parciales_7b(i)(j) <= Multiplicando(j) AND Multiplicador(i);
        end generate;
    end generate;

    productos_desplazados_14b(0) <= "0000000" & productos_parciales_7b(0);
    productos_desplazados_14b(1) <= "000000"  & productos_parciales_7b(1) & '0';
    productos_desplazados_14b(2) <= "00000"   & productos_parciales_7b(2) & "00";
    productos_desplazados_14b(3) <= "0000"    & productos_parciales_7b(3) & "000";
    productos_desplazados_14b(4) <= "000"     & productos_parciales_7b(4) & "0000";
    productos_desplazados_14b(5) <= "00"      & productos_parciales_7b(5) & "00000";
    productos_desplazados_14b(6) <= '0'       & productos_parciales_7b(6) & "000000";

    SUMADOR_0: FAS14b port map (
        a    => productos_desplazados_14b(0),
        b    => productos_desplazados_14b(1),
        s_r  => '0', 
        s    => sumas_intermedias(0),
        OvF  => open, ZF => open, SF   => open, Cout => open
    );
    
    generar_sumadores_medios: for i in 1 to 4 generate
        SUMADOR_I: FAS14b port map (
            a    => sumas_intermedias(i-1),
            b    => productos_desplazados_14b(i+1),
            s_r  => '0',
            s    => sumas_intermedias(i),
            OvF  => open, ZF => open, SF   => open, Cout => open
        );
    end generate;
    
    SUMADOR_FINAL: FAS14b port map (
        a    => sumas_intermedias(4),
        b    => productos_desplazados_14b(6), 
        s_r  => '0',
        s    => producto_interno, 
        OvF  => OvF, ZF   => ZF, SF   => SF, Cout => Cout
    );
    
    Producto_Final <= producto_interno;

end Behavioral;