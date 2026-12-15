`timescale 1ns/1ps

// =============================================================================
// Module : rv32i_soc
// File   : rtl/soc/rv32i_soc.sv
// -----------------------------------------------------------------------------
// rv32i_core connected to its instruction memory and data memory.
// No memory-mapped I/O yet.
//
// Parameters
//   IMEM_FILE   hex file loaded into instruction memory ($readmemh)
//   DMEM_WORDS  data memory size in 32-bit words (default 256 = 1 KB)
//
// Ports
//   clk              in  1    clock
//   rst              in  1    synchronous reset, active high (PC -> 0)
//   dbg_pc           out 32   current PC (debug, keeps logic from being optimised away)
//   dbg_instruction  out 32   current instruction (debug)
//
// Memory map (decoded bits only, higher bits ignored)
//   instruction memory  PC[11:2]    1K words, 4 KB, block RAM
//   data memory         addr[9:2]   256 words, 1 KB, shadow SRAM
// =============================================================================
module rv32i_soc #(
    parameter     IMEM_FILE  = "D:/Documents/Personal Projects-2/Hardware/3_Processors/RISCV32I/program/program3.hex",
    parameter int DMEM_WORDS = 256
) (
    input  logic clk,
    input  logic rst,

    output logic [31:0] dbg_pc,
    output logic [31:0] dbg_instruction
);
    

    // ---------- core <-> instruction memory ----------
    logic [31:0] instruction;
    logic [31:0] pc_current;

    // ---------- core <-> data memory ----------
    logic [31:0] dmem_addr;
    logic [31:0] dmem_wdata;
    logic [3:0]  dmem_byte_en;
    logic [31:0] dmem_rdata;
    
    // ---------- output debug pins -------------
    assign dbg_pc = pc_current;
    assign dbg_instruction = instruction;

    rv32i_core u_core (
        .clk          (clk),
        .rst          (rst),
        .instruction  (instruction),
        .pc_current   (pc_current),
        .dmem_addr    (dmem_addr),
        .dmem_wdata   (dmem_wdata),
        .dmem_byte_en (dmem_byte_en),
        .dmem_rdata   (dmem_rdata)
    );

    instruction_memory #(.MEM_FILE(IMEM_FILE)) u_imem (
        .clk         (clk),
        .address     (pc_current),
        .instruction (instruction)
    );

    data_memory #(.WORDS(DMEM_WORDS)) u_dmem (
        .clk     (clk),
        .addr    (dmem_addr),
        .wdata   (dmem_wdata),
        .byte_en (dmem_byte_en),
        .rdata   (dmem_rdata)
    );

endmodule