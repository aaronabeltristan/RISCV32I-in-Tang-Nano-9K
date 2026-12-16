`timescale 1ns/1ps

// =============================================================================
// Module : timer_prescaler
// File   : rtl/periph/timer/timer_prescaler.sv
// -----------------------------------------------------------------------------
// Produces a one-cycle tick every (prescale + 1) clocks while enabled.
//
// Ports
//   clk       in   1   clock
//   rst       in   1   synchronous reset, active high
//   en        in   1   count enable (CTRL.EN)
//   prescale  in  32   PRESCALE register: tick every prescale + 1 clocks
//   tick      out  1   1 for one clock when the counter should increment
//
// While en = 0 the internal count is held at 0, so the first tick after
// enabling comes prescale + 1 clocks later. ">=" instead of "==" keeps it
// working if PRESCALE is lowered below the current count.
// =============================================================================
module timer_prescaler (
    input  logic        clk,
    input  logic        rst,
    input  logic        en,
    input  logic [31:0] prescale,
    output logic        tick
);

    logic [31:0] count;

    assign tick = en && (count >= prescale);

    always_ff @(posedge clk) begin
        if (rst || !en) count <= 32'd0;
        else if (tick)  count <= 32'd0;
        else            count <= count + 32'd1;
    end

endmodule
