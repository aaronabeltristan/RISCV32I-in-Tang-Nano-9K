`timescale 1ns/1ps

module controller (
    input logic [6:0] opcode,
    output logic reg_write,
    output logic [2:0] imm_src,
    output logic alu_src,
    output logic [3:0] alu_op,
    output logic [1:0] a_sel
);

    always_comb begin
        reg_write = 1'b0;
        imm_src = 3'b000;
        alu_src = 1'b0;
        alu_op = 4'b0000;
        a_sel = 2'b00;
        case (opcode)
            7'b0110011: begin           // R-type: ADD
                reg_write = 1'b1;
                alu_src   = 1'b0;       // B = rs2
                alu_op    = 4'b0000;    // ADD
                a_sel     = 2'b01;      // rdata1
            end
            7'b0010011: begin           // I-type ALU: ADDI
                reg_write = 1'b1;
                alu_src   = 1'b1;       // B = immediate
                imm_src   = 3'b000;     // I-type immediate
                alu_op    = 4'b0000;    // ADD
                a_sel     = 2'b01;      // rdata1
            end
            default: ;                  // not supported yet: defaults (no write)
        endcase
    end
    
endmodule