library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all; -- Para usar 'report'

entity tb_top is
end tb_top;

architecture behavior of tb_top is

    -- Declaración del componente Top
    component top
    port(
        clk : in std_logic;
        nreset : in std_logic;
        peaton_1 : in std_logic;
        peaton_2  : in std_logic;
        emergencia_1 : in std_logic;
        emergencia_2 : in std_logic;
        verde_1 : out std_logic;
        amarillo_1 : out std_logic;
        rojo_1  : out std_logic;
        verde_2 : out std_logic;
        amarillo_2  : out std_logic;
        rojo_2  : out std_logic
    );
    end component;

    -- Señales de la simulación
    signal clk          : std_logic := '0';
    signal nreset       : std_logic := '0';
    signal peaton_1     : std_logic := '0';
    signal peaton_2     : std_logic := '0';
    signal emergencia_1 : std_logic := '0';
    signal emergencia_2 : std_logic := '0';
    signal verde_1      : std_logic;
    signal amarillo_1   : std_logic;
    signal rojo_1       : std_logic;
    signal verde_2      : std_logic;
    signal amarillo_2   : std_logic;
    signal rojo_2       : std_logic;
    
    -- Constante del reloj (12 MHz)
    constant CLK_PERIOD : time := 10 ns; 

begin

    -- 1. INSTANCIACIÓN DEL MÓDULO SUPERIOR (DUT)
    DUT : top
    port map (
        clk => clk,
        nreset => nreset,
        peaton_1 => peaton_1,
        peaton_2 => peaton_2,
        emergencia_1 => emergencia_1,
        emergencia_2 => emergencia_2,
        verde_1 => verde_1,
        amarillo_1 => amarillo_1,
        rojo_1 => rojo_1,
        verde_2 => verde_2,
        amarillo_2 => amarillo_2,
        rojo_2 => rojo_2
    );

    -- 2. GENERADOR DE RELOJ (CLK 12 MHz)
    clk_process : process
    begin
        loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
    end process clk_process;

    -- 3. GENERACIÓN DE ESTÍMULOS (VECTORES DE PRUEBA)
    stimuli_process : process
    begin
        -- ---------------------------------------------
        -- A. INICIO Y RESET
        -- ---------------------------------------------
        report "--- INICIO DE SIMULACION Y RESET ---" severity note;
        nreset <= '0'; -- Activar Reset
        wait for 200 ns;
        nreset <= '1'; -- Desactivar Reset (El semáforo inicia en VERDE 1)
        wait for 1 ns;

        -- ---------------------------------------------
        -- B. CASO 1: FUNCIONAMIENTO BÁSICO
        -- ---------------------------------------------
        report "--- CASO 1: VERIFICACION DE CICLO NORMAL (V1:50s -> A1:10s -> V2:50s -> A2:10s) ---" severity note;
        
        -- Esperar el Verde 1 (50 s)
        wait for 50 sec;
        report "T=50s. V1 debe terminar, A1 debe iniciar." severity note;

        -- Esperar el Amarillo 1 (10 s)
        wait for 10 sec;
        report "T=60s. A1 debe terminar, V2 debe iniciar." severity note;
        
        -- Esperar el Verde 2 (50 s)
        wait for 50 sec;
        report "T=110s. V2 debe terminar, A2 debe iniciar." severity note;
        
        -- Esperar el Amarillo 2 (10 s)
        wait for 10 sec;
        report "T=120s. A2 debe terminar, V1 debe iniciar de nuevo." severity note;
        
        -- ---------------------------------------------
        -- C. CASO 2: CRUCE PEATONAL (Extensión de Verde)
        -- ---------------------------------------------
        report "--- CASO 2: CRUCE PEATONAL (V1 extendido a 100s) ---" severity note;
        
        -- Activar pulsador peatonal 1 al inicio del Verde 1
        wait for 1 sec; 
        peaton_1 <= '1';
        wait for 100 ns; -- Pulso corto
        peaton_1 <= '0'; 

        -- Esperar el Verde 1 extendido (100 s total)
        wait for 99 sec; -- V1 normal (50s) + V1 extendido (50s)
        report "T=220s. V1 (peatonal 100s) debe terminar, A1 debe iniciar." severity note;

        -- Esperar el Amarillo 1 (10 s)
        wait for 10 sec;
        report "T=230s. A1 debe terminar, V2 debe iniciar." severity note;

        -- ---------------------------------------------
        -- D. CASO 3: EMERGENCIA (Interrupción de Verde para ceder paso)
        -- ---------------------------------------------
        report "--- CASO 3: EMERGENCIA (E2 interrumpe V2 para ceder paso) ---" severity note;

        -- V2 acaba de empezar (T=230s). Calle 1 está en Rojo.
        wait for 20 sec; -- Dejar que V2 corra por 20s
        report "T=250s. V2 interrumpido. E2 debe forzar A2 inmediato." severity note;
        
        emergencia_2 <= '1'; -- Activar emergencia en Calle 2 (la que está en Verde)
        wait for 100 ns;
        
        -- Se espera que V2 permanezca en Verde de Emergencia (emer_2)
        report "T=250s. V2 debe permanecer en Verde (emer_2) hasta desactivar E2." severity note;
        
        wait for 30 sec; -- Mantener la emergencia activa por 30s
        report "T=280s. Desactivando E2. V2 debe ir a A2." severity note;

        emergencia_2 <= '0'; -- Desactivar emergencia
        wait for 100 ns;

        -- Esperar el Amarillo 2 (10 s)
        wait for 10 sec;
        report "T=290s. A2 debe terminar, V1 debe iniciar." severity note;

        -- ---------------------------------------------
        -- E. CASO 4: EMERGENCIA (Interrupción de Rojo para tomar paso)
        -- ---------------------------------------------
        report "--- CASO 4: EMERGENCIA (E1 interrumpe V1 cediendo el paso a E2) ---" severity note;

        -- V1 acaba de empezar (T=290s). Calle 2 está en Rojo.
        wait for 20 sec; -- Dejar que V1 corra por 20s
        report "T=310s. V1 está en Verde. E2 debe forzar A1 inmediato." severity note;
        
        emergencia_2 <= '1'; -- Activar emergencia en Calle 2 (la que está en Rojo)
        wait for 100 ns;
        
        -- Esperar el Amarillo 1 (10 s)
        wait for 10 sec;
        report "T=320s. A1 debe terminar, V_Emer_2 debe iniciar." severity note;
        
        -- Se espera que V_Emer_2 se active y se detenga el contador.
        wait for 30 sec;
        report "T=350s. Desactivando E2. V_Emer_2 debe ir a A2." severity note;

        emergencia_2 <= '0'; -- Desactivar emergencia
        wait for 10 sec; -- Esperar A2 (10s)
        report "T=360s. Simulación finalizada." severity note;
        
        wait;
    end process stimuli_process;
end behavior;