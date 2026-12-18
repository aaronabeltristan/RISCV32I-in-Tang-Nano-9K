`timescale 1ns/1ps

// =============================================================================
// Module : rv32i_core
// File   : rtl/core/rv32i_core.sv
// -----------------------------------------------------------------------------
// Single-cycle RV32I processor. Every instruction completes in one clock.
// Contains the control unit and the datapath but no memories: instruction
// and data memory connect through the two interfaces below.
//
// Ports
//   clk               in   1   clock
//   rst               in   1   synchronous reset, active high (PC -> 0)
//   instruction       in  32   instruction at pc_current (from instruction memory)
//   pc_current        out 32   current PC (debug)
//   instruction_addr  out 32   next PC, instruction memory address (0 during reset)
//   dmem_addr         out 32   data memory byte address (ALU result)
//   dmem_wdata        out 32   store data, already placed in its byte lanes
//   dmem_byte_en      out  4   byte-lane write enables (0000 = no store)
//   dmem_read         out  1   read strobe: 1 during a load (0 during reset)
//   dmem_rdata        in  32   data memory read word (asynchronous)
//
// Datapath per instruction class
//   class     A       B        ALU            result     next PC
//   R-type    rdata1  rdata2   funct3/funct7  ALU        PC + 4
//   I-ALU     rdata1  imm (I)  funct3/funct7  ALU        PC + 4
//   load      rdata1  imm (I)  ADD            load data  PC + 4
//   store     rdata1  imm (S)  ADD            -          PC + 4
//   branch    rdata1  rdata2   SUB/SLT/SLTU   -          taken ? PC + imm : PC + 4
//   JAL       -       -        -              PC + 4     PC + imm (J)
//   JALR      rdata1  imm (I)  ADD            PC + 4     (rs1 + imm) & ~1
//   LUI       0       imm (U)  ADD            ALU        PC + 4
//   AUIPC     PC      imm (U)  ADD            ALU        PC + 4
//
// Mux encodings (must match control_unit)
//   a_sel       00 = 0, 01 = rdata1, 10 = PC, 11 = unused
//   alu_src     0 = rdata2, 1 = imm
//   result_src  00 = ALU, 01 = load data, 10 = PC + 4
//   pc_src      00 = PC + 4, 01 = PC + imm, 10 = (rs1 + imm) & ~1
//
// Notes
//   - During reset the instruction at address 0 is still decoded, so
//     reg_write, mem_write and mem_read are gated with ~rst.
//   - FENCE, ECALL, EBREAK and other SYSTEM instructions do nothing (PC + 4).
//   - Rising-edge fetch: instruction memory reads instruction_addr (the next
//     PC) on the same edge that loads the PC, so the instruction for the new
//     PC is ready right after the edge and the datapath has the full cycle.
//     instruction_addr is 0 during reset so word 0 is ready when reset ends.
// =============================================================================
module rv32i_core (
    input  logic        clk,
    input  logic        rst,

    // instruction memory interface
    input  logic [31:0] if_instruction,
    output logic [31:0] pc_current,
    output logic [31:0] instruction_addr,

    // data memory interface
    output logic [31:0] dmem_addr,
    output logic [31:0] dmem_wdata,
    output logic [3:0]  dmem_byte_en,
    output logic        dmem_read,
    input  logic [31:0] dmem_rdata
);

    // ---------- IF-stage signals ----------
    logic [31:0] if_pc;
    logic [31:0] if_pc_plus4;
    logic [31:0] if_pc_mux_out;

    // ---------- ID-stage control signals ----------
    logic       id_reg_write;
    logic [2:0] id_imm_src;
    logic       id_alu_src;
    logic [1:0] id_a_sel;
    logic [3:0] id_alu_op;
    logic       id_mem_write;
    logic       id_mem_read;
    logic [1:0] id_result_src;
    logic [1:0] id_pc_src;         // next-PC select, from branch_logic

    // ---------- ID-stage datapath signals ----------
    logic [31:0] id_pc;
    logic [31:0] id_instruction;
    logic [31:0] id_jalr_out;
    logic [31:0] id_pc_plus4;
    logic [31:0] id_pc_plusimm;
    logic [31:0] id_rdata1;
    logic [31:0] id_rdata2;
    logic [31:0] id_imm32;
    logic [31:0] id_src_a_mux_out;
    logic [31:0] id_src_b_mux_out;
    logic [31:0] id_alu_res;
    logic        id_zero;
    logic [31:0] id_load_data;
    logic [31:0] id_result;

    assign if_pc = pc_current;

    // Fetch-stage sequential PC + 4
    pc_adder u_if_pc_plus4 (
        .A(if_pc),
        .B(32'd4),
        .out(if_pc_plus4)
    );

    // ID-stage target and link address adders
    pc_adder u_pc_plusimm (    // branch / JAL target
        .A(id_pc),
        .B(id_imm32),
        .out(id_pc_plusimm)
    );

    pc_adder u_id_pc_plus4 (   // JAL / JALR return address
        .A(id_pc),
        .B(32'd4),
        .out(id_pc_plus4)
    );

    // JALR target: (rs1 + imm) with bit 0 cleared (spec)
    jalr_mask u_jalr_mask (
        .addr   (id_alu_res),
        .target (id_jalr_out)
    );

    // PC mux: 00 = IF PC + 4, 01 = ID PC + imm, 10 = JALR target (matches branch_logic PC_*)
    mux3 u_pc_mux (
        .d0  (if_pc_plus4),
        .d1  (id_pc_plusimm),
        .d2  (id_jalr_out),
        .sel (id_pc_src),
        .y   (if_pc_mux_out)
    );

    // instruction memory address: the next PC, 0 during reset so that word 0
    // is ready when reset ends (the PC register also holds 0 during reset)
    assign instruction_addr = rst ? 32'd0 : if_pc_mux_out;

    program_counter u_pc (
        .clk     (clk),
        .rst     (rst),
        .pc_next (if_pc_mux_out),         // from the PC mux
        .pc_curr (pc_current)
    );

    if_id u_if_id (
        .clk            (clk),
        .rst            (rst),
        .pipeline_flush (id_pc_src != 2'b00),
        .pipeline_stall (1'b0),
        .if_instruction (if_instruction),
        .if_pc          (if_pc),
        .id_instruction (id_instruction),
        .id_pc          (id_pc)
    );

    control_unit u_control_unit (
        .instruction (id_instruction),
        .zero        (id_zero),
        .reg_write   (id_reg_write),
        .imm_src     (id_imm_src),
        .alu_src     (id_alu_src),
        .a_sel       (id_a_sel),
        .alu_op      (id_alu_op),
        .mem_write   (id_mem_write),
        .mem_read    (id_mem_read),
        .result_src  (id_result_src),
        .pc_src      (id_pc_src)
    );

    imm_generator u_imm_gen (
        .instr   (id_instruction),
        .imm_src (id_imm_src),
        .imm_ext (id_imm32)
    );

    regfile u_regfile (
        .clk       (clk),
        .reg_write (id_reg_write & ~rst),
        .rs1       (id_instruction[19:15]), // rs1
        .rs2       (id_instruction[24:20]), // rs2
        .rd        (id_instruction[11:7]),  // rd
        .wdata     (id_result),
        .rdata1    (id_rdata1),
        .rdata2    (id_rdata2)
    );

    // A mux: 00 = 0, 01 = rdata1, 10 = PC (matches controller A_*)
    mux3 u_src_a_mux (
        .d0  (32'd0),
        .d1  (id_rdata1),
        .d2  (id_pc),
        .sel (id_a_sel),
        .y   (id_src_a_mux_out)
    );

    // B mux: 0 = rdata2, 1 = imm (matches controller B_*)
    mux2 u_src_b_mux (
        .d0  (id_rdata2),
        .d1  (id_imm32),
        .sel (id_alu_src),
        .y   (id_src_b_mux_out)
    );

    alu u_alu (
        .A      (id_src_a_mux_out),
        .B      (id_src_b_mux_out),
        .alu_op (id_alu_op),
        .out    (id_alu_res),
        .zero   (id_zero)
    );

    lsu u_lsu (
        .mem_write   (id_mem_write & ~rst), // no stores during reset
        .funct3      (id_instruction[14:12]),
        .addr        (id_alu_res),
        .store_data  (id_rdata2),
        .load_data   (id_load_data),
        .mem_rdata   (dmem_rdata),
        .mem_addr    (dmem_addr),
        .mem_wdata   (dmem_wdata),
        .mem_byte_en (dmem_byte_en)
    );

    // read strobe for the bus: 1 during a load; no reads during reset
    assign dmem_read = id_mem_read & ~rst;

    // result mux: 00 = ALU, 01 = load data, 10 = ID PC + 4 (matches controller RES_*)
    mux3 u_result_mux (
        .d0  (id_alu_res),
        .d1  (id_load_data),
        .d2  (id_pc_plus4),
        .sel (id_result_src),
        .y   (id_result)
    );

endmodule