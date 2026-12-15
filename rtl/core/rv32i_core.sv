`timescale 1ns/1ps

module rv32i_core (
    input  logic        clk,
    input  logic        rst,

    // instruction memory interface
    input  logic [31:0] instruction,
    output logic [31:0] pc_current,

    // data memory interface
    output logic [31:0] dmem_addr,
    output logic [31:0] dmem_wdata,
    output logic [3:0]  dmem_byte_en,
    input  logic [31:0] dmem_rdata
);

    // ---------- instruction fields ----------
    logic [4:0] rs1, rs2, rd;
    assign rs1 = instruction[19:15];
    assign rs2 = instruction[24:20];
    assign rd  = instruction[11:7];

    // ---------- control signals ----------
    logic       reg_write;
    logic [2:0] imm_src;
    logic       alu_src;
    logic [1:0] a_sel;
    logic [3:0] alu_op;
    logic       mem_write;
    logic [1:0] result_src;
    logic [1:0] pc_src;         // used from step 5 (PC mux)

    // ---------- datapath signals ----------
    logic [31:0] pc_mux_out;
    logic [31:0] jalr_out;
    logic [31:0] pc_plus4;
    logic [31:0] pc_plusimm;
    logic [31:0] rdata1, rdata2;
    logic [31:0] imm32;
    logic [31:0] src_a_mux_out, src_b_mux_out;
    logic [31:0] alu_res;
    logic        zero;
    logic [31:0] load_data;
    logic [31:0] result;

    control_unit u_control_unit (
        .instruction (instruction),
        .zero        (zero),
        .reg_write   (reg_write),
        .imm_src     (imm_src),
        .alu_src     (alu_src),
        .a_sel       (a_sel),
        .alu_op      (alu_op),
        .mem_write   (mem_write),
        .result_src  (result_src),
        .pc_src      (pc_src)
    );

    pc_adder u_pc_plusimm (
        .A(pc_current),
        .B(imm32),
        .out(pc_plusimm) 
    );

    pc_adder u_pc_plus4 (
        .A(pc_current),
        .B(32'd4),
        .out(pc_plus4)
    );

    assign jalr_out = alu_res & 32'hFFFFFFFE;

    assign pc_mux_out = (pc_src == 2'b10) ? jalr_out   :
                        (pc_src == 2'b01) ? pc_plusimm :
                        (pc_src == 2'b00) ? pc_plus4   :
                        'x;

    program_counter u_pc (
        .clk     (clk),
        .rst     (rst),
        .pc_next (pc_mux_out),            // step 5: PC mux output
        .pc_curr (pc_current)
    );

    imm_generator u_imm_gen (
        .instr   (instruction),
        .imm_src (imm_src),
        .imm_ext (imm32)
    );

    regfile u_regfile (
        .clk       (clk),
        .reg_write (reg_write & ~rst),
        .rs1       (rs1),
        .rs2       (rs2),
        .rd        (rd),
        .wdata     (result),
        .rdata1    (rdata1),
        .rdata2    (rdata2)
    );

    // A mux: 00 = 0, 01 = rdata1, 10 = PC (matches controller A_*)
    assign src_a_mux_out = (a_sel == 2'b10) ? pc_current :
                           (a_sel == 2'b01) ? rdata1     : 32'd0;
    // B mux: 0 = rdata2, 1 = imm
    assign src_b_mux_out = alu_src ? imm32 : rdata2;

    alu u_alu (
        .A      (src_a_mux_out),
        .B      (src_b_mux_out),
        .alu_op (alu_op),
        .out    (alu_res),
        .zero   (zero)
    );

    lsu u_lsu (
        .mem_write   (mem_write & ~rst),    // no stores during reset
        .funct3      (instruction[14:12]),
        .addr        (alu_res),
        .store_data  (rdata2),
        .load_data   (load_data),
        .mem_rdata   (dmem_rdata),
        .mem_addr    (dmem_addr),
        .mem_wdata   (dmem_wdata),
        .mem_byte_en (dmem_byte_en)
    );

    // result mux: 00 = ALU, 01 = load data, 10 = PC + 4 (matches controller RES_*)
    assign result = (result_src == 2'b01) ? load_data :
                    (result_src == 2'b10) ? pc_plus4  : alu_res;

endmodule