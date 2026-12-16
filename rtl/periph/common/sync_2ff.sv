`timescale 1ns/1ps

// =============================================================================
// Module : sync_2ff
// File   : rtl/periph/common/sync_2ff.sv
// -----------------------------------------------------------------------------
// Two-flip-flop synchroniser for asynchronous inputs (pins), WIDTH bits.
// If an input changes close to a clock edge, the first stage can go
// metastable; the second stage gives it a full clock period to settle.
// Output follows the input 2 clock edges later.
//
// Parameters
//   WIDTH  number of bits (default 32)
//
// Ports
//   clk  in   1      clock
//   d    in   WIDTH  asynchronous input
//   q    out  WIDTH  synchronised output
//
// No reset: the stages only carry the current pin level, which is valid
// again two edges after any reset.
// =============================================================================
module sync_2ff #(
    parameter int WIDTH = 32
) (
    input  logic             clk,
    input  logic [WIDTH-1:0] d,
    output logic [WIDTH-1:0] q
);

    logic [WIDTH-1:0] stage1, stage2;

    always_ff @(posedge clk) begin
        stage1 <= d;
        stage2 <= stage1;
    end

    assign q = stage2;

endmodule
