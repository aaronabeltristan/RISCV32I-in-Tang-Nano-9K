`timescale 1ns/1ps

module rv32i_core (
    input logic clk,
    input logic rst,
    
    // Going to the instruction memory
    input logic [31:0] instruction,
    output logic [31:0] pc_current
);

    logic [31:0] pc_plus4;

    logic [4:0] rs1, rs2, rd;
    logic [6:0] opcode;

    assign opcode = instruction[6:0];
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign rd = instruction[11:7];

    logic [31:0] rdata1, rdata2;
    
    logic reg_write;
    logic alu_src;
    logic [2:0] imm_src;
    logic [3:0] alu_op;
    logic [1:0] a_sel;

    logic [31:0] imm32;
    logic [31:0] src_a_mux_out, src_b_mux_out;
    
    logic [31:0] alu_res;
    logic zero;

    controller u_control_unit (
        .opcode(opcode),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .imm_src(imm_src),
        .alu_op(alu_op),
        .a_sel(a_sel)
    );

    program_counter u_pc (
        .clk(clk),
        .rst(rst),
        .pc_next(pc_plus4),
        .pc_curr(pc_current)
    );

    pc_adder u_pc_plus4 (
        .pc(pc_current),
        .pc_plus4(pc_plus4)
    );

    imm_generator u_imm_gen (
        .instr(instruction),
        .imm_src(imm_src),
        .imm_ext(imm32)
    );

    regfile u_regfile (
        .clk(clk),
        .reg_write(reg_write & ~rst),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wdata(alu_res), 

        .rdata1(rdata1),
        .rdata2(rdata2)
    );

    assign src_a_mux_out = (a_sel == 2'b10) ? pc_current: (a_sel == 2'b01) ? rdata1: '0;
    assign src_b_mux_out = (alu_src) ? imm32 : rdata2;

    alu u_alu (
        .A(src_a_mux_out),
        .B(src_b_mux_out),
        .alu_op(alu_op),
        .out(alu_res),
        .zero(zero)
    );
    
    
endmodule