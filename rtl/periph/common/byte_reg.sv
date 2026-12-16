`timescale 1ns/1ps

// =============================================================================
// Module : byte_reg
// File   : rtl/periph/common/byte_reg.sv
// -----------------------------------------------------------------------------
// 32-bit peripheral register with per-byte write enables.
// Used for every writable I/O register, so SB, SH and SW all work on it.
//
// Parameters
//   RESET  value after reset (default 0)
//
// Ports
//   clk  in   1   clock
//   rst  in   1   synchronous reset, active high
//   we   in   4   byte-lane write enables (bit n writes q[8n+7:8n])
//   d    in  32   write data (lane-placed by the store unit)
//   q    out 32   register value
// =============================================================================
module byte_reg #(
    parameter logic [31:0] RESET = 32'd0
) (
    input  logic        clk,
    input  logic        rst,
    input  logic [3:0]  we,
    input  logic [31:0] d,
    output logic [31:0] q
);

    always_ff @(posedge clk) begin
        if (rst) q <= RESET;
        else begin
            if (we[0]) q[7:0]   <= d[7:0];
            if (we[1]) q[15:8]  <= d[15:8];
            if (we[2]) q[23:16] <= d[23:16];
            if (we[3]) q[31:24] <= d[31:24];
        end
    end

endmodule
