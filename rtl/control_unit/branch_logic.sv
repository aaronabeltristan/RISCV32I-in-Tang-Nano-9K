`timescale 1ns/1ps

// Branch logic: decides where the next PC comes from.
// The ALU has already done the comparison chosen by alu_decoder
// (SUB for BEQ/BNE, SLT for BLT/BGE, SLTU for BLTU/BGEU); this module
// only reads its zero flag.
module branch_logic (
    input  logic       branch,      // from controller: this is a branch instruction
    input  logic       jal,         // from controller: JAL
    input  logic       jalr,        // from controller: JALR
    input  logic       zero,        // from alu: result == 0
    input  logic [2:0] funct3,      // instr[14:12]
    output logic [1:0] pc_src
);

    // PC mux select (must match the PC mux in rv32i_core)
    localparam logic [1:0] PC_PLUS4  = 2'b00,   // next instruction
                           PC_TARGET = 2'b01,   // PC + imm: taken branch, JAL
                           PC_JALR   = 2'b10;   // (rs1 + imm) & ~1

    // Branch condition from the ALU's zero flag:
    //   funct3  branch  ALU op  taken when
    //   000     BEQ     SUB     zero = 1
    //   001     BNE     SUB     zero = 0
    //   100     BLT     SLT     zero = 0   (SLT result is 1)
    //   101     BGE     SLT     zero = 1
    //   110     BLTU    SLTU    zero = 0
    //   111     BGEU    SLTU    zero = 1
    logic taken;
    assign taken = zero ^ funct3[0] ^ funct3[2];

    always_comb begin
        pc_src = PC_PLUS4;                              // default: next instruction
        if (jalr)                  pc_src = PC_JALR;
        else if (jal)              pc_src = PC_TARGET;
        else if (branch & taken)   pc_src = PC_TARGET;
    end

endmodule