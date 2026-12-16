`timescale 1ns/1ps
// Self-checking testbench for instruction_memory.
// Loads program/program1.hex (run from the project root).
// Checks: word addressing (PC=4 -> word 1), every word of the program, the read
// timing (output changes on the rising edge only), and which address bits are used.
//
// Rising-edge fetch: in the core the address is the NEXT PC (instruction_addr), so the
// word appears right after the same edge that loads the PC register.
module instruction_memory_tb;
    logic        clk = 0;
    logic [31:0] address;
    logic [31:0] instruction;

    localparam string HEX  = "program/program1.hex";
    localparam int    NWORDS = 7;                  // lines in program1.hex

    logic [31:0] expected [0:1023];                // testbench's own copy of the file
    int errors = 0;
    int checks = 0;

    always #5 clk = ~clk;                          // rising edges at 5, 15, 25 ... ; falling at 10, 20 ...

    instruction_memory #(.MEM_FILE(HEX)) dut (.*);

    // Put an address on the bus, let one rising edge happen, then compare.
    task automatic read_check(input logic [31:0] addr, input logic [31:0] exp, input string name);
        address = addr;
        @(posedge clk); #1;
        checks++;
        if (instruction !== exp) begin
            errors++;
            $display("ERROR %-34s addr=%h: got %h, expected %h", name, addr, instruction, exp);
        end
    endtask

    initial begin
        $dumpfile("wform/instruction_memory_tb.vcd");
        $dumpvars(0, instruction_memory_tb);

        $readmemh(HEX, expected);
        address = 0;

        // ---------- 1. Known words from the assembler (independent of the file read) ----------
        read_check(32'h00, 32'h00500093, "word 0: addi x1,x0,5");
        read_check(32'h04, 32'h00700113, "PC=4 -> word 1: addi x2,x0,7");
        read_check(32'h08, 32'h002081b3, "PC=8 -> word 2: add x3,x1,x2");
        read_check(32'h18, 32'h00000333, "last word: add x6,x0,x0");
        $display("test 1 done: word addressing");

        // ---------- 2. Every word of the program ----------
        for (int i = 0; i < NWORDS; i++)
            read_check(i * 4, expected[i], "program word");
        $display("test 2 done: all %0d program words", NWORDS);

        // ---------- 3. Timing: output must change on the rising edge, not the falling edge ----------
        address = 32'h00; @(posedge clk); #1;           // output now shows word 0
        address = 32'h04;                               // new address, no edge yet
        #1;  checks++;
        if (instruction !== expected[0]) begin errors++; $display("ERROR output changed without a clock edge"); end
        @(negedge clk); #1; checks++;
        if (instruction !== expected[0]) begin errors++; $display("ERROR output changed on the FALLING edge"); end
        @(posedge clk); #1; checks++;
        if (instruction !== expected[1]) begin errors++; $display("ERROR output did not update on the rising edge"); end
        $display("test 3 done: rising-edge read");

        // ---------- 4. Address bits: [1:0] ignored, [11:2] select, above [11] ignored ----------
        read_check(32'h05,       expected[1], "addr 0x5 -> word 1 (bits 1:0 ignored)");
        read_check(32'h07,       expected[1], "addr 0x7 -> word 1");
        read_check(32'h1004,     expected[1], "addr 0x1004 -> word 1 (wraps at 4 KB)");
        read_check(32'h8000_0008, expected[2], "addr 0x80000008 -> word 2");
        $display("test 4 done: address bits");

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end
endmodule
