`timescale 1ns/1ps

// =============================================================================
// Module : tang_nano_9k_top
// File   : rtl/board/tang_nano_9k_top.sv
// -----------------------------------------------------------------------------
// Board top for the Sipeed Tang Nano 9K (GW1NR-9C). The only module connected
// to pins. Generates the 50.14 MHz system clock from the 27 MHz crystal with the
// Gowin rPLL and holds the SoC in reset until the PLL has locked.
//
// Parameters
//   IMEM_FILE  program for instruction memory; relative paths resolve from the
//              Gowin project folder (fpga/rv32i)
//   GPIO_PINS  GPIO bits that reach real pins (default 7: 6 LEDs + 1 button);
//              must match the gpio_pad entries in constraints/tang_nano_9k.cst
//
// Ports
//   sys_clk   in     1   27 MHz crystal
//   rst_n     in     1   reset button, active low
//   gpio_pad  inout GPIO_PINS  GPIO pins 0 .. GPIO_PINS-1 (see the .cst file)
//   uart_tx   out    1   UART serial out
//   uart_rx   in     1   UART serial in
//
// Clock: rPLL, CLKOUT = 27 MHz x (FBDIV_SEL + 1) / (IDIV_SEL + 1)
//                     = 27 MHz x 13 / 7 = 50.142857 MHz
//   PFD = 27 / 7 = 3.857 MHz    (device range 3 .. 400 MHz)
//   VCO = 50.14 x 16 = 802 MHz  (device range 400 .. 1200 MHz)
//   Confirm these with Gowin's IP Core Generator (rPLL, 27 MHz in, 50 MHz out).
//   50 MHz exactly is not possible: 50/27 needs IDIV / 27, PFD 1 MHz (< 3 MHz).
//   Fallback if timing fails: IDIV_SEL 5, FBDIV_SEL 10 -> 27 x 11 / 6 = 49.5 MHz.
//
// Reset: rst_n AND pll_lock go to the SoC, whose rst_synchronizer makes it
// synchronous. The SoC stays in reset while the button is pressed or the PLL
// has not locked (its clock is not stable yet).
//
// GPIO: the SoC's GPIO register is 32 bits wide. Only bits 0 .. GPIO_PINS-1
// get tri-state pin buffers here; the other bits have no pin, and their IN
// bits read 0.
//
// The SoC's debug outputs (pc_current, instruction) are left unconnected here,
// so they use no pins; the GPIO, UART and memory outputs keep the logic alive.
// =============================================================================
module tang_nano_9k_top #(
    parameter     IMEM_FILE = "../../program/program5.hex",
    parameter int GPIO_PINS = 7
) (
    input  logic        sys_clk,
    input  logic        rst_n,

    inout  wire  [GPIO_PINS-1:0] gpio_pad,
    output logic        uart_tx,
    input  logic        uart_rx
);

    localparam int CLK_FREQ = 50_142_857;   // must match the PLL output below

    // ---------- PLL: 27 MHz -> 50.14 MHz ----------
    logic clk;                              // system clock
    logic pll_lock;                         // 1 = clk is stable

    rPLL #(
        .FCLKIN           ("27"),
        .DEVICE           ("GW1NR-9C"),
        .DYN_IDIV_SEL     ("false"),
        .IDIV_SEL         (6),              // input divider:    / 7
        .DYN_FBDIV_SEL    ("false"),
        .FBDIV_SEL        (12),             // feedback divider: x 13
        .DYN_ODIV_SEL     ("false"),
        .ODIV_SEL         (16),             // VCO = 50.14 x 16 = 802 MHz
        .PSDA_SEL         ("0000"),
        .DYN_DA_EN        ("true"),
        .DUTYDA_SEL       ("1000"),
        .CLKOUT_FT_DIR    (1'b1),
        .CLKOUTP_FT_DIR   (1'b1),
        .CLKOUT_DLY_STEP  (0),
        .CLKOUTP_DLY_STEP (0),
        .CLKFB_SEL        ("internal"),
        .CLKOUT_BYPASS    ("false"),
        .CLKOUTP_BYPASS   ("false"),
        .CLKOUTD_BYPASS   ("false"),
        .DYN_SDIV_SEL     (2),
        .CLKOUTD_SRC      ("CLKOUT"),
        .CLKOUTD3_SRC     ("CLKOUT")
    ) u_pll (
        .CLKIN    (sys_clk),
        .CLKOUT   (clk),
        .LOCK     (pll_lock),
        .CLKOUTP  (),
        .CLKOUTD  (),
        .CLKOUTD3 (),
        .RESET    (1'b0),
        .RESET_P  (1'b0),
        .CLKFB    (1'b0),
        .FBDSEL   (6'b000000),
        .IDSEL    (6'b000000),
        .ODSEL    (6'b000000),
        .PSDA     (4'b0000),
        .DUTYDA   (4'b0000),
        .FDLY     (4'b0000)
    );

    // ---------- GPIO pins ----------
    logic [31:0]          gpio_out, gpio_oe, gpio_in;
    logic [GPIO_PINS-1:0] pad_in;

    gpio_tristate #(.WIDTH(GPIO_PINS)) u_gpio_pads (
        .pad (gpio_pad),
        .out (gpio_out[GPIO_PINS-1:0]),
        .oe  (gpio_oe[GPIO_PINS-1:0]),
        .in  (pad_in)
    );

    assign gpio_in = {{(32-GPIO_PINS){1'b0}}, pad_in};     // bits without a pin read 0

    // ---------- SoC ----------
    rv32i_soc #(
        .IMEM_FILE  (IMEM_FILE),
        .DMEM_WORDS (256),
        .CLK_FREQ   (CLK_FREQ)
    ) u_soc (
        .clk         (clk),
        .rst_n       (rst_n & pll_lock),    // reset until the button is released AND the PLL locks
        .pc_current  (),
        .instruction (),
        .gpio_out    (gpio_out),
        .gpio_oe     (gpio_oe),
        .gpio_in     (gpio_in),
        .uart_tx     (uart_tx),
        .uart_rx     (uart_rx)
    );

endmodule
