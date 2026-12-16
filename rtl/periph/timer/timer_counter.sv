`timescale 1ns/1ps

// =============================================================================
// Module : timer_counter
// File   : rtl/periph/timer/timer_counter.sv
// -----------------------------------------------------------------------------
// 32-bit up-counter that software can also write per byte.
//
// Ports
//   clk   in   1   clock
//   rst   in   1   synchronous reset, active high
//   we    in   4   byte-lane write enables (COUNT register selected)
//   d     in  32   write data (lane-placed)
//   inc   in   1   increment this clock (prescaler tick)
//   q     out 32   counter value
//
// Priority: a write wins over the increment in the same clock; bytes not
// written keep their current value. Wraps from 0xFFFF_FFFF to 0.
// =============================================================================
module timer_counter (
    input  logic        clk,
    input  logic        rst,
    input  logic [3:0]  we,
    input  logic [31:0] d,
    input  logic        inc,
    output logic [31:0] q
);

    always_ff @(posedge clk) begin
        if (rst) q <= 32'd0;
        else if (|we) begin
            if (we[0]) q[7:0]   <= d[7:0];
            if (we[1]) q[15:8]  <= d[15:8];
            if (we[2]) q[23:16] <= d[23:16];
            if (we[3]) q[31:24] <= d[31:24];
        end
        else if (inc) q <= q + 32'd1;
    end

endmodule
