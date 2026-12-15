`timescale 1ns/1ps

// Control unit: the three decoders in one block.
// Core side sees only the instruction, the ALU's zero flag, and the
// final control signals; alu_kind, branch, jal and jalr stay inside.
module control_unit (
    input  logic [31:0] instruction,
    input  logic        zero,           // from alu

    output logic        reg_write,
    output logic [2:0]  imm_src,
    output logic        alu_src,
    output logic [1:0]  a_sel,
    output logic [3:0]  alu_op,
    output logic        mem_write,
    output logic [1:0]  result_src,
    output logic [1:0]  pc_src
);

    // instruction fields used by the decoders
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic       funct7_5;

    assign opcode   = instruction[6:0];
    assign funct3   = instruction[14:12];
    assign funct7_5 = instruction[30];

    // internal signals between the three blocks
    logic [1:0] alu_kind;
    logic       branch, jal, jalr;

    controller u_controller (
        .opcode     (opcode),
        .reg_write  (reg_write),
        .imm_src    (imm_src),
        .alu_src    (alu_src),
        .a_sel      (a_sel),
        .alu_kind   (alu_kind),
        .mem_write  (mem_write),
        .result_src (result_src),
        .branch     (branch),
        .jal        (jal),
        .jalr       (jalr)
    );

    alu_decoder u_alu_decoder (
        .alu_kind (alu_kind),
        .funct3   (funct3),
        .funct7_5 (funct7_5),
        .op_5     (opcode[5]),
        .alu_op   (alu_op)
    );

    branch_logic u_branch_logic (
        .branch (branch),
        .jal    (jal),
        .jalr   (jalr),
        .zero   (zero),
        .funct3 (funct3),
        .pc_src (pc_src)
    );

endmodule