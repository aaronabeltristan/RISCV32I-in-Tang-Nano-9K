// =============================================================================
// File   : constraints/tang_nano_9k.sdc
// Board  : Sipeed Tang Nano 9K, top tang_nano_9k_top
// -----------------------------------------------------------------------------
// 27 MHz crystal on sys_clk. Gowin derives the PLL output clocks from it
// automatically (u_pll/CLKOUT = 50.14 MHz system clock), so only the input
// clock is declared here.
// =============================================================================

create_clock -name sys_clk -period 37.037 -waveform {0 18.518} [get_ports {sys_clk}]
create_generated_clock -name clk_sys -source [get_ports {sys_clk}] -master_clock sys_clk -multiply_by 100 -divide_by 27 [get_pins {u_pll/CLKOUT}]