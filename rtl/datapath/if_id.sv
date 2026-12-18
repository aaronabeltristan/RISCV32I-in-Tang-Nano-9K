`timescale 1ns/1ps

module if_id (
    input  logic        clk,
    input  logic        rst,
    input  logic        pipeline_flush,
    input  logic        pipeline_stall,

    input  logic [31:0] if_instruction,
    input  logic [31:0] if_pc,
    output logic [31:0] id_instruction,
    output logic [31:0] id_pc
);
    localparam logic [31:0] NOP = 32'h0000_0013; // addi x0, x0, 0

    always_ff @(posedge clk) begin
        if (rst || pipeline_flush) begin
            id_instruction <= NOP;
            id_pc          <= 32'd0;
        end else if (!pipeline_stall) begin
            id_instruction <= if_instruction;
            id_pc          <= if_pc;
        end
    end
endmodule