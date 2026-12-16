`timescale 1ns/1ps

// =============================================================================
// Module : rst_synchronizer
// File   : rtl/soc/rst_synchronizer.sv
// -----------------------------------------------------------------------------
// Turns an asynchronous, active-low reset button into a synchronous,
// active-high reset for the core and peripherals.
//
// Ports
//   clk         in  1   clock
//   rst_n       in  1   reset button, active low (pressed = 0), asynchronous
//   rst_sync    out 1   synchronous reset, active high
//
// Two flip-flops in series: if the button changes close to a clock edge, the
// first flip-flop can go metastable; the second gives it a full clock period
// to settle. rst_sync asserts and releases 2 clock edges after the button.
// Initial value 11: the system is also held in reset right after configuration.
// =============================================================================
module rst_synchronizer (
    input  logic clk,
    input  logic rst_n,
    output logic rst_sync
);

    logic [1:0] rst_ff = 2'b11;

    always_ff @(posedge clk) begin
        rst_ff <= {rst_ff[0], ~rst_n};      // ~rst_n -> rst_ff[0] -> rst_ff[1]
    end

    assign rst_sync = rst_ff[1];

endmodule