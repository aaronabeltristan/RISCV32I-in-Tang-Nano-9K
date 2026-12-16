`timescale 1ns/1ps

// =============================================================================
// Module : gpio
// File   : rtl/periph/gpio/gpio.sv
// -----------------------------------------------------------------------------
// 32-bit general-purpose I/O with a direction register (bidirectional pins).
// Bus slave at 0x8000_0000. Pure logic: the tri-state pin buffers are in the
// top level (gpio_tristate), driven by gpio_out and gpio_oe.
//
// Registers (addr[4:2])
//   offset  name  access  reset  meaning
//   0x00    OUT   R/W     0      value driven on pins whose DIR bit is 1
//   0x04    IN    R       -      pin levels after the synchroniser; writes ignored
//   0x08    DIR   R/W     0      1 = output, 0 = input (all inputs after reset)
//   0x0C-   -     -       -      read 0, writes ignored
//
// Ports (bus side, uniform slave interface)
//   clk       in   1   clock
//   rst       in   1   synchronous reset, active high
//   sel       in   1   GPIO selected (from bus_interconnect)
//   addr      in  32   byte address; only addr[4:2] used
//   wdata     in  32   write data (lane-placed)
//   byte_en   in   4   gated byte-lane write enables
//   re        in   1   gated read strobe (unused: no GPIO read has side effects)
//   rdata     out 32   read data
// Ports (pin side, to gpio_tristate in the top level)
//   gpio_in   in  32   pin levels (asynchronous)
//   gpio_out  out 32   OUT register
//   gpio_oe   out 32   DIR register (output enable per pin)
//
// IN shows the real pin level even for output pins, 2 clock edges late.
// =============================================================================
module gpio (
    input  logic        clk,
    input  logic        rst,

    // ---------- bus side ----------
    input  logic        sel,
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    input  logic [3:0]  byte_en,
    input  logic        re,
    output logic [31:0] rdata,

    // ---------- pin side ----------
    input  logic [31:0] gpio_in,
    output logic [31:0] gpio_out,
    output logic [31:0] gpio_oe
);

    // register offsets (addr[4:2])
    localparam logic [2:0] REG_OUT = 3'd0,      // 0x00
                           REG_IN  = 3'd1,      // 0x04
                           REG_DIR = 3'd2;      // 0x08

    logic [2:0]  reg_sel;
    logic [3:0]  out_we, dir_we;
    logic [31:0] out_q, dir_q, in_q;

    assign reg_sel = addr[4:2];

    // ---------- write decode ----------
    assign out_we = byte_en & {4{sel && (reg_sel == REG_OUT)}};
    assign dir_we = byte_en & {4{sel && (reg_sel == REG_DIR)}};

    // ---------- registers ----------
    byte_reg u_out_reg (
        .clk (clk),
        .rst (rst),
        .we  (out_we),
        .d   (wdata),
        .q   (out_q)
    );

    byte_reg u_dir_reg (
        .clk (clk),
        .rst (rst),
        .we  (dir_we),
        .d   (wdata),
        .q   (dir_q)
    );

    // ---------- input synchroniser ----------
    sync_2ff #(.WIDTH(32)) u_in_sync (
        .clk (clk),
        .d   (gpio_in),
        .q   (in_q)
    );

    // ---------- read mux ----------
    always_comb begin
        case (reg_sel)
            REG_OUT: rdata = out_q;
            REG_IN:  rdata = in_q;
            REG_DIR: rdata = dir_q;
            default: rdata = 32'd0;             // unused offsets read 0
        endcase
    end

    // ---------- pin side ----------
    assign gpio_out = out_q;
    assign gpio_oe  = dir_q;

endmodule
