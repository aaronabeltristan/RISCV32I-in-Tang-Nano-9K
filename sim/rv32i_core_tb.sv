`timescale 1ns/1ps
// Step 1 testbench for rv32i_core: ADD and ADDI.
// The core and instruction_memory are connected here (the core has no memory inside).
// Runs the program, prints one trace line per executed instruction,
// then checks the register file through hierarchical names.
// Memory arrays are mirrored into plain wires so they appear in the VCD:
//   GTKWave: rv32i_core_tb -> regs[n] -> x      (register xn)
//            rv32i_core_tb -> imem[n] -> word   (instruction memory word n)
module rv32i_core_tb;
    localparam string PROGRAM   = "program/program1.hex";
    localparam int    IMEM_SHOW = 16;            // instruction memory words to dump

    logic        clk = 0;
    logic        rst = 1;
    logic [31:0] instruction;
    logic [31:0] pc_to_imem;

    int errors = 0;
    int checks = 0;

    always #5 clk = ~clk;                       // 10 ns period

    rv32i_core dut (
        .clk         (clk),
        .rst         (rst),
        .instruction (instruction),
        .pc_current  (pc_to_imem)
    );

    instruction_memory #(.MEM_FILE(PROGRAM)) u_imem (
        .clk         (clk),
        .address     (pc_to_imem),
        .instruction (instruction)
    );

    // ---------- mirrors for the waveform ----------
    genvar g;
    generate
        for (g = 0; g < 32; g++) begin : regs
            wire [31:0] x = dut.u_regfile.gpr[g];
        end
        for (g = 0; g < IMEM_SHOW; g++) begin : imem
            wire [31:0] word = u_imem.memory[g];
        end
    endgenerate

    // ---------- trace: what is about to be written at each rising edge ----------
    always @(posedge clk) if (!rst)
        $display("t=%0t  PC=%h  instr=%h  reg_write=%b  rd=x%0d  result=%h",
                 $time, pc_to_imem, instruction, dut.reg_write, dut.rd, dut.alu_res);

    // ---------- helper ----------
    task automatic check_reg(input int r, input logic [31:0] expected);
        checks++;
        if (dut.u_regfile.gpr[r] !== expected) begin
            errors++;
            $display("ERROR x%0d = %h, expected %h", r, dut.u_regfile.gpr[r], expected);
        end
    endtask

    initial begin
        $dumpfile("wform/rv32i_core_tb.vcd");
        $dumpvars(0, rv32i_core_tb);

        // reset for 2 cycles, released away from the clock edges
        repeat (2) @(posedge clk);
        #2 rst = 0;

        // 7 instructions + a few spare cycles running past the program
        repeat (10) @(posedge clk);
        #1;

        check_reg(1, 32'd5);            // addi x1, x0, 5
        check_reg(2, 32'd7);            // addi x2, x0, 7
        check_reg(3, 32'd12);           // add  x3, x1, x2
        check_reg(4, 32'hFFFFFFFF);     // addi x4, x0, -1   (sign-extended immediate)
        check_reg(5, 32'd11);           // add  x5, x3, x4   (12 + -1)
        check_reg(6, 32'd0);            // add  x6, x0, x0   (x0 reads as 0)

        // addi x0, x0, 1 must not write x0
        checks++;
        if (dut.u_regfile.gpr[0] === 32'd1) begin
            errors++;
            $display("ERROR x0 was written (gpr[0] = 1)");
        end

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end
endmodule