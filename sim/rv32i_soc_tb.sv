`timescale 1ns/1ps

// =============================================================================
// Testbench : rv32i_soc_tb
// File      : sim/rv32i_soc_tb.sv
// -----------------------------------------------------------------------------
// Runs a program through the full SoC: reset synchroniser, core, instruction
// memory, bus_interconnect, data memory, GPIO, UART and timer.
//
//   TEST = 2  program/program2.hex  ALU + every load/store size (RAM via the bus)
//   TEST = 3  program/program3.hex  branches, jumps, LUI, AUIPC
//   TEST = 4  program/program4.hex  I/O: GPIO OUT/DIR/IN, timer COUNT/MATCH/W1C,
//                                   UART TX "OK" and RX, unmapped block reads 0
//
// CLK_FREQ is overridden to 1_152_000 so the UART runs at 10 clocks per bit
// (115200 baud). The testbench models the GPIO pins: a pin whose gpio_oe bit
// is 1 carries gpio_out; the others carry outside levels 0x5A5A5A on 31:8
// (program4 makes pins 7:0 outputs).
//
// IMEM_FILE is overridden with a path relative to the project folder
// (the SoC default is relative to the Gowin project folder).
// rst_n is the active-low button input; the core leaves reset 2 clock edges
// after rst_n goes high (rst_synchronizer).
//
// Fetch check: with the rising-edge fetch the instruction memory reads the
// core's instruction_addr (next PC) on the same edge that loads the PC, so
// every cycle the instruction must be the memory word at pc_current. The first
// mismatch ends the run (it means the fetch is wired wrong, and every later
// result would be wrong too).
// =============================================================================
module rv32i_soc_tb;
    localparam int TEST       = 4;
    localparam     PROGRAM    = (TEST == 2) ? "program/program2.hex" :
                                (TEST == 3) ? "program/program3.hex" : "program/program4.hex";
    localparam int RUN_CYCLES = (TEST == 2) ? 70 : 110;     // TEST 2/3: program + reset sync delay
    localparam int CPB        = 10;                        // UART clocks per bit at 1_152_000 Hz

    logic        clk   = 0;
    logic        rst_n = 0;            // button pressed: in reset
    logic [31:0] pc_current;
    logic [31:0] instruction;

    // ---------- pins ----------
    logic [31:0] gpio_out, gpio_oe, gpio_in;
    logic        uart_tx;
    logic        uart_rx = 1'b1;                           // testbench sender, idle high

    // pin model: driven pins show gpio_out, released pins show the outside level
    localparam logic [31:0] EXT_LEVELS = 32'h5A5A_5A00;
    assign gpio_in = (gpio_out & gpio_oe) | (EXT_LEVELS & ~gpio_oe);

    logic [7:0] tx_bytes [0:1];                            // bytes seen on uart_tx

    int errors = 0;
    int checks = 0;

    always #5 clk = ~clk;

    rv32i_soc #(.IMEM_FILE(PROGRAM), .CLK_FREQ(1_152_000)) dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .pc_current  (pc_current),
        .instruction (instruction),
        .gpio_out    (gpio_out),
        .gpio_oe     (gpio_oe),
        .gpio_in     (gpio_in),
        .uart_tx     (uart_tx),
        .uart_rx     (uart_rx)
    );

    // ---------- waveform mirrors ----------
    genvar g;
    generate
        for (g = 0; g < 32; g++) begin : regs
            wire [31:0] x = dut.u_core.u_regfile.gpr[g];
        end
        for (g = 0; g < 20; g++) begin : dmem
            wire [31:0] word = {dut.u_dmem.lane3[g], dut.u_dmem.lane2[g],
                                dut.u_dmem.lane1[g], dut.u_dmem.lane0[g]};
        end
    endgenerate

    // ---------- trace: every executed instruction, with bus activity ----------
    always @(posedge clk) if (!dut.rst_sync)
        $display("PC=%h  instr=%h  addr=%h  ram_be=%b  re=%b  m_rdata=%h",
                 pc_current, instruction, dut.dmem_addr, dut.ram_byte_en,
                 dut.dmem_read, dut.dmem_rdata);

    // ---------- fetch check: the instruction must belong to the current PC ----------
    always @(posedge clk) if (!dut.rst_sync)
        if (instruction !== dut.u_imem.memory[pc_current[11:2]]) begin
            errors++;
            $display("ERROR fetch: PC=%h  instr=%h, memory holds %h",
                     pc_current, instruction, dut.u_imem.memory[pc_current[11:2]]);
            $display("FAIL: instruction fetch out of step with the PC (check instruction_addr wiring)");
            $finish;
        end

    // ---------- helpers ----------
    task automatic check_reg(input int r, input logic [31:0] expected);
        checks++;
        if (dut.u_core.u_regfile.gpr[r] !== expected) begin
            errors++;
            $display("ERROR x%0d = %h, expected %h", r, dut.u_core.u_regfile.gpr[r], expected);
        end
    endtask

    function automatic logic [31:0] dmem_word(input int w);
        return {dut.u_dmem.lane3[w], dut.u_dmem.lane2[w], dut.u_dmem.lane1[w], dut.u_dmem.lane0[w]};
    endfunction

    // ---------- test 2: ALU + memory through the bus ----------
    task automatic checks_alu_mem();
        check_reg( 1, 32'h00000007);
        check_reg( 2, 32'hFFFFFFFD);
        check_reg( 3, 32'h0000000A);
        check_reg( 4, 32'h00000005);
        check_reg( 5, 32'hFFFFFFFF);
        check_reg( 6, 32'hFFFFFFFA);
        check_reg( 7, 32'h00000001);
        check_reg( 8, 32'h00000000);
        check_reg( 9, 32'h00000380);
        check_reg(10, 32'h01FFFFFF);
        check_reg(11, 32'hFFFFFFFF);
        check_reg(12, 32'h00000003);
        check_reg(13, 32'h0000000F);
        check_reg(14, 32'hFFFFFFF8);
        check_reg(15, 32'h00000001);
        check_reg(16, 32'h00000001);
        check_reg(17, 32'h00000070);
        check_reg(18, 32'h0000000F);
        check_reg(19, 32'hFFFFFFFE);
        check_reg(20, 32'hFFFFFFFF);
        check_reg(21, 32'h00000040);    // base address 0x40: RAM region
        check_reg(22, 32'hFFFFFFFD);    // sw / lw   through the bus
        check_reg(23, 32'h00000007);    // sb / lb
        check_reg(24, 32'hFFFFFFFD);    // sh / lh
        check_reg(25, 32'h0000FFFD);    // lhu
        check_reg(26, 32'hFFFFFFFD);    // lb  sign-extended
        check_reg(27, 32'h000000FD);    // lbu zero-extended
        check_reg(28, 32'h07FFFFFD);    // sb into byte 3 (ram_byte_en = 1000)

        checks++;
        if (dmem_word(16) !== 32'h07FFFFFD) begin
            errors++;
            $display("ERROR mem[0x40] = %h, expected 07fffffd", dmem_word(16));
        end
    endtask

    // ---------- test 3: control flow ----------
    task automatic checks_control_flow();
        check_reg( 1, 32'h00000000);
        check_reg( 2, 32'h0000000F);
        check_reg( 3, 32'hFFFFFFFF);
        check_reg( 4, 32'h00000001);
        check_reg( 5, 32'h00000088);
        check_reg( 6, 32'h0000007B);
        check_reg( 7, 32'h0000002A);
        check_reg( 8, 32'h12345000);
        check_reg( 9, 32'h0000109C);
        check_reg(10, 32'h00000000);
        check_reg(11, 32'h00000006);
        check_reg(12, 32'h000000A8);
        check_reg(13, 32'h000000AD);
        check_reg(14, 32'h00000007);

        checks++;
        if (pc_current < 32'h000000B0 || pc_current > 32'h000000B8) begin   // pipelined: end loop
            errors++;
            $display("ERROR PC = %h, expected 000000b0", pc_current);
        end
    endtask

    // ---------- test 4: I/O through the bus ----------
    task automatic checks_io();
        check_reg(10, 32'h5A5A_5AA5);   // GPIO IN: external 31:8, own outputs 7:0
        check_reg(12, 32'h00000001);    // timer STATUS: MATCH set (COUNT reached CMP = 5)
        check_reg(13, 32'h00000000);    // timer STATUS after W1C
        check_reg(14, 32'h0000005A);    // UART RX byte
        check_reg(15, 32'h00000000);    // UART STATUS after reading DATA: RX_VALID cleared
        check_reg(16, 32'h00000000);    // unmapped I/O block reads 0

        checks++;                       // timer counted past CMP
        if (dut.u_core.u_regfile.gpr[11] <= 32'd5) begin
            errors++;
            $display("ERROR timer COUNT x11 = %0d, expected > 5", dut.u_core.u_regfile.gpr[11]);
        end

        checks++;                       // GPIO outputs on the pins
        if (gpio_out[7:0] !== 8'hA5 || gpio_oe !== 32'h0000_00FF) begin
            errors++;
            $display("ERROR GPIO out 7:0 = %h (expected a5), oe = %h (expected 000000ff)",
                     gpio_out[7:0], gpio_oe);
        end

        checks++;                       // UART TX sent "OK"
        if (tx_bytes[0] !== 8'h4F || tx_bytes[1] !== 8'h4B) begin
            errors++;
            $display("ERROR UART TX bytes = %h %h, expected 4f 4b (\"OK\")", tx_bytes[0], tx_bytes[1]);
        end
    endtask

    // ---------- testbench UART receiver (watches uart_tx) ----------
    task automatic uart_recv(output logic [7:0] b);
        @(negedge uart_tx);
        repeat (CPB / 2) @(posedge clk);
        checks++;
        if (uart_tx !== 1'b0) begin errors++; $display("ERROR UART TX start bit"); end
        for (int i = 0; i < 8; i++) begin
            repeat (CPB) @(posedge clk);
            b[i] = uart_tx;
        end
        repeat (CPB) @(posedge clk);
        checks++;
        if (uart_tx !== 1'b1) begin errors++; $display("ERROR UART TX stop bit"); end
    endtask

    // ---------- testbench UART sender (drives uart_rx) ----------
    task automatic uart_send(input logic [7:0] b);
        uart_rx = 1'b0;
        repeat (CPB) @(posedge clk);
        for (int i = 0; i < 8; i++) begin
            uart_rx = b[i];
            repeat (CPB) @(posedge clk);
        end
        uart_rx = 1'b1;
        repeat (CPB) @(posedge clk);
    endtask

    // watchdog: TEST 4 waits on the program, so it must not hang
    initial begin
        #1_000_000;
        $display("FAIL: timeout (PC = %h)", pc_current);
        $finish;
    end

    initial begin
        $dumpfile("wform/rv32i_soc_tb.vcd");
        $dumpvars(0, rv32i_soc_tb);
        $display("Running SoC test %0d: %s", TEST, PROGRAM);

        // hold the button for 3 cycles, release away from the clock edge
        repeat (3) @(posedge clk);
        #2 rst_n = 1;

        // reset must still be active for 2 edges after release (synchroniser)
        @(posedge clk); #1;
        checks++;
        if (dut.rst_sync !== 1'b1) begin
            errors++;
            $display("ERROR rst_sync released too early");
        end

        if (TEST == 4) begin
            fork
                begin                               // the program sends "OK"
                    uart_recv(tx_bytes[0]);
                    uart_recv(tx_bytes[1]);
                end
                begin                               // the testbench sends 0x5A
                    repeat (60) @(posedge clk);
                    uart_send(8'h5A);
                end
            join
            wait (instruction === 32'h0000006F);    // "end: j end"
            repeat (3) @(posedge clk);
            #1;
            checks_io();
        end else begin
            repeat (RUN_CYCLES) @(posedge clk);
            #1;
            if (TEST == 2) checks_alu_mem();
            else           checks_control_flow();
        end

        checks++;                       // x0 never written
        if (dut.u_core.u_regfile.gpr[0] === 32'd1) begin
            errors++;
            $display("ERROR x0 was written");
        end

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end
endmodule