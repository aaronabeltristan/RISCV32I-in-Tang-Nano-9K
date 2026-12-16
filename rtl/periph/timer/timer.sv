`timescale 1ns/1ps

// =============================================================================
// Module : timer
// File   : rtl/periph/timer/timer.sv
// -----------------------------------------------------------------------------
// 32-bit timer with prescaler and compare. Bus slave at 0x8000_0200.
//
// Registers (addr[4:2])
//   offset  name      access  reset  meaning
//   0x00    CTRL      R/W     0      bit 0 EN: 1 = counting (other bits read 0)
//   0x04    COUNT     R/W     0      counter; writable per byte (write wins
//                                    over the increment)
//   0x08    CMP       R/W     0      compare value
//   0x0C    STATUS    R/W1C   0      bit 0 MATCH: set when EN = 1 and
//                                    COUNT = CMP; cleared by writing 1
//                                    (set wins over clear in the same clock)
//   0x10    PRESCALE  R/W     0      COUNT increments every PRESCALE + 1 clocks
//   0x14-   -         -       -      read 0, writes ignored
//
// Ports (uniform slave interface)
//   clk      in   1   clock
//   rst      in   1   synchronous reset, active high
//   sel      in   1   timer selected (from bus_interconnect)
//   addr     in  32   byte address; only addr[4:2] used
//   wdata    in  32   write data (lane-placed)
//   byte_en  in   4   gated byte-lane write enables
//   re       in   1   gated read strobe (unused: no read side effects)
//   rdata    out 32   read data
//
// MATCH is the planned interrupt source once traps exist.
// =============================================================================
module timer (
    input  logic        clk,
    input  logic        rst,

    input  logic        sel,
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    input  logic [3:0]  byte_en,
    input  logic        re,
    output logic [31:0] rdata
);

    // register offsets (addr[4:2])
    localparam logic [2:0] REG_CTRL     = 3'd0,     // 0x00
                           REG_COUNT    = 3'd1,     // 0x04
                           REG_CMP      = 3'd2,     // 0x08
                           REG_STATUS   = 3'd3,     // 0x0C
                           REG_PRESCALE = 3'd4;     // 0x10

    logic [2:0]  reg_sel;
    logic [3:0]  ctrl_we, count_we, cmp_we, prescale_we;
    logic        status_clear;
    logic [31:0] ctrl_q, count_q, cmp_q, prescale_q;
    logic        en, tick, match;

    assign reg_sel = addr[4:2];

    // ---------- write decode ----------
    assign ctrl_we      = byte_en & {4{sel && (reg_sel == REG_CTRL)}};
    assign count_we     = byte_en & {4{sel && (reg_sel == REG_COUNT)}};
    assign cmp_we       = byte_en & {4{sel && (reg_sel == REG_CMP)}};
    assign prescale_we  = byte_en & {4{sel && (reg_sel == REG_PRESCALE)}};
    assign status_clear = sel && (reg_sel == REG_STATUS) && byte_en[0] && wdata[0];

    // ---------- registers ----------
    byte_reg u_ctrl_reg (
        .clk (clk),
        .rst (rst),
        .we  (ctrl_we),
        .d   (wdata),
        .q   (ctrl_q)
    );

    byte_reg u_cmp_reg (
        .clk (clk),
        .rst (rst),
        .we  (cmp_we),
        .d   (wdata),
        .q   (cmp_q)
    );

    byte_reg u_prescale_reg (
        .clk (clk),
        .rst (rst),
        .we  (prescale_we),
        .d   (wdata),
        .q   (prescale_q)
    );

    assign en = ctrl_q[0];

    // ---------- prescaler and counter ----------
    timer_prescaler u_prescaler (
        .clk      (clk),
        .rst      (rst),
        .en       (en),
        .prescale (prescale_q),
        .tick     (tick)
    );

    timer_counter u_counter (
        .clk (clk),
        .rst (rst),
        .we  (count_we),
        .d   (wdata),
        .inc (tick),
        .q   (count_q)
    );

    // ---------- match flag (STATUS bit 0) ----------
    always_ff @(posedge clk) begin
        if (rst)                         match <= 1'b0;
        else if (en && (count_q == cmp_q)) match <= 1'b1;     // set wins
        else if (status_clear)           match <= 1'b0;
    end

    // ---------- read mux ----------
    always_comb begin
        case (reg_sel)
            REG_CTRL:     rdata = {31'd0, ctrl_q[0]};
            REG_COUNT:    rdata = count_q;
            REG_CMP:      rdata = cmp_q;
            REG_STATUS:   rdata = {31'd0, match};
            REG_PRESCALE: rdata = prescale_q;
            default:      rdata = 32'd0;                       // unused offsets
        endcase
    end

endmodule
