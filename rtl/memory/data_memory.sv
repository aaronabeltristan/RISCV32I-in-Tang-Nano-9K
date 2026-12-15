`timescale 1ns/1ps

// Data memory: 256 words x 32 bits (1 KB), four byte lanes.
// Write: rising edge, only the lanes whose byte_en bit is set.
// Read:  asynchronous (no clock), so loads finish in the same cycle.
// Built from four 8-bit arrays so each lane has its own write enable;
// with an asynchronous read this maps to shadow SRAM, not block RAM.
// No reset loop: memory contents are not cleared (v1 lesson).
module data_memory #(parameter int WORDS = 256) (
    input  logic        clk,
    input  logic [31:0] addr,       // byte address
    input  logic [31:0] wdata,
    input  logic [3:0]  byte_en,
    output logic [31:0] rdata
);

    localparam int AW = $clog2(WORDS);          // 8 address bits for 256 words

    logic [7:0] lane0 [0:WORDS-1];              // bits  7:0
    logic [7:0] lane1 [0:WORDS-1];              // bits 15:8
    logic [7:0] lane2 [0:WORDS-1];              // bits 23:16
    logic [7:0] lane3 [0:WORDS-1];              // bits 31:24

    logic [AW-1:0] index;
    assign index = addr[AW+1:2];                // word index: addr[9:2]

    always_ff @(posedge clk) begin
        if (byte_en[0]) lane0[index] <= wdata[7:0];
        if (byte_en[1]) lane1[index] <= wdata[15:8];
        if (byte_en[2]) lane2[index] <= wdata[23:16];
        if (byte_en[3]) lane3[index] <= wdata[31:24];
    end

    assign rdata = {lane3[index], lane2[index], lane1[index], lane0[index]};

endmodule