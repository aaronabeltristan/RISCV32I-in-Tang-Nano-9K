`timescale 1ns/1ps

// =============================================================================
// Testbench : uart_tb
// File      : sim/uart_tb.sv
// -----------------------------------------------------------------------------
// Self-checking test of uart (+ uart_tx, uart_rx, baud_table, byte_reg,
// sync_2ff). The testbench has its own serial sender and receiver, written
// independently of the RTL, so TX and RX are each checked against a separate
// implementation of the 8N1 frame.
//
// CLK_FREQ = 1_152_000 keeps simulation short: 10 clocks per bit at 115200,
// 5 at 230400, 120 at 9600.
// =============================================================================
module uart_tb;

    localparam int          CLK_FREQ = 1_152_000;
    localparam logic [31:0] BASE     = 32'h8000_0100;
    localparam logic [4:0]  OFF_DATA = 5'h00, OFF_STATUS = 5'h04, OFF_BAUD = 5'h08;

    logic clk = 0;
    logic rst = 1;
    always #5 clk = ~clk;

    // ---------- bus side ----------
    logic        sel     = 0;
    logic [31:0] addr    = BASE;
    logic [31:0] wdata   = 0;
    logic [3:0]  byte_en = 0;
    logic        re      = 0;
    logic [31:0] rdata;

    // ---------- pins ----------
    logic uart_tx_pin;
    logic rx_drive = 1'b1;          // testbench serial sender (idle high)
    logic loop     = 1'b0;          // 1: TX wired back to RX
    logic uart_rx_pin;
    assign uart_rx_pin = loop ? uart_tx_pin : rx_drive;

    uart #(.CLK_FREQ(CLK_FREQ)) dut (
        .clk     (clk),
        .rst     (rst),
        .sel     (sel),
        .addr    (addr),
        .wdata   (wdata),
        .byte_en (byte_en),
        .re      (re),
        .rdata   (rdata),
        .uart_tx (uart_tx_pin),
        .uart_rx (uart_rx_pin)
    );

    int checks = 0;
    int errors = 0;

    // independent clocks-per-bit table for CLK_FREQ = 1_152_000
    function automatic int cpb_of(input logic [2:0] s);
        case (s)
            3'd0:    return 120;
            3'd1:    return 60;
            3'd2:    return 30;
            3'd3:    return 20;
            3'd5:    return 5;
            default: return 10;
        endcase
    endfunction

    task automatic expect_val(input logic [31:0] got, input logic [31:0] exp, input string what);
        checks++;
        if (got !== exp) begin
            errors++;
            $display("ERROR %s: got %h, expected %h", what, got, exp);
        end
    endtask

    // ---------- bus tasks ----------
    task automatic bus_write(input logic [4:0] off, input logic [31:0] d, input logic [3:0] be);
        @(negedge clk);
        sel = 1; addr = BASE | off; wdata = d; byte_en = be; re = 0;
        @(posedge clk); #1;
        sel = 0; byte_en = 0;
    endtask

    task automatic bus_read(input logic [4:0] off, output logic [31:0] d);
        @(negedge clk);
        sel = 1; addr = BASE | off; byte_en = 0; re = 1;
        #1 d = rdata;
        @(posedge clk); #1;                      // read side effect happens here
        sel = 0; re = 0;
    endtask

    task automatic read_check(input logic [4:0] off, input logic [31:0] exp, input string what);
        logic [31:0] d;
        bus_read(off, d);
        expect_val(d, exp, what);
    endtask

    // ---------- testbench serial sender (drives the RX pin) ----------
    task automatic serial_send(input logic [7:0] b, input int cpb, input logic stop_bit);
        rx_drive = 1'b0;                                 // start bit
        repeat (cpb) @(posedge clk);
        for (int i = 0; i < 8; i++) begin
            rx_drive = b[i];
            repeat (cpb) @(posedge clk);
        end
        rx_drive = stop_bit;                             // 1 = normal, 0 = framing error
        repeat (cpb) @(posedge clk);
        rx_drive = 1'b1;
        repeat (cpb) @(posedge clk);                     // idle gap
    endtask

    // ---------- testbench serial receiver (watches the TX pin) ----------
    task automatic serial_recv(input int cpb, output logic [7:0] b, output logic ok);
        ok = 1'b1;
        @(negedge uart_tx_pin);                          // start bit begins
        repeat (cpb / 2) @(posedge clk);
        if (uart_tx_pin !== 1'b0) ok = 1'b0;             // start bit still low in its middle
        for (int i = 0; i < 8; i++) begin
            repeat (cpb) @(posedge clk);
            b[i] = uart_tx_pin;
        end
        repeat (cpb) @(posedge clk);
        if (uart_tx_pin !== 1'b1) ok = 1'b0;             // stop bit
    endtask

    // send a byte through the DATA register and check the frame on the pin
    task automatic tx_check(input logic [31:0] d, input logic [3:0] be,
                            input logic [7:0] exp, input int cpb, input string what);
        logic [7:0]  got;
        logic        ok;
        logic [31:0] st;
        fork
            serial_recv(cpb, got, ok);
            begin
                bus_write(OFF_DATA, d, be);
                bus_read(OFF_STATUS, st);
                expect_val(st[0], 1'b1, "TX_BUSY set during transmission");
            end
        join
        expect_val(got, exp, what);
        expect_val(ok, 1'b1, "TX frame: start and stop bits");
        wait (dut.tx_busy == 1'b0);
    endtask

    // wait until RX_VALID is set (with a timeout)
    task automatic wait_rx_valid(input int max_clocks);
        int n = 0;
        while (dut.rx_valid !== 1'b1 && n < max_clocks) begin
            @(posedge clk);
            n++;
        end
    endtask

    logic [31:0] d;
    logic [7:0]  b;
    logic        ok2;

    initial begin
        $dumpfile("wform/uart_tb.vcd");
        $dumpvars(0, uart_tb);

        repeat (3) @(posedge clk);
        #2 rst = 0;

        // ---------- reset ----------
        read_check(OFF_STATUS, 32'h0, "reset STATUS");
        read_check(OFF_BAUD,   32'h4, "reset BAUD = 4 (115200)");
        expect_val(uart_tx_pin, 1'b1, "TX idle high");

        // ---------- transmit at 115200 ----------
        tx_check(32'h0000_00A5, 4'b1111, 8'hA5, 10, "TX sw 0xA5");
        read_check(OFF_STATUS, 32'h0, "TX_BUSY clear after frame");
        tx_check({4{8'h3C}},    4'b0001, 8'h3C, 10, "TX sb 0x3C");
        tx_check({2{16'h0081}}, 4'b0011, 8'h81, 10, "TX sh 0x0081");

        // byte lane 0 not written: no transmission
        bus_write(OFF_DATA, {4{8'h77}}, 4'b0010);
        repeat (5) @(posedge clk);
        expect_val(dut.tx_busy, 1'b0, "sb to DATA byte 1: no TX");

        // write while busy is ignored
        fork
            serial_recv(10, b, ok2);
            begin
                bus_write(OFF_DATA, 32'h11, 4'b1111);
                bus_write(OFF_DATA, 32'h22, 4'b1111);    // TX busy: ignored
            end
        join
        expect_val(b, 8'h11, "first byte sent");
        wait (dut.tx_busy == 1'b0);
        begin : no_second_frame
            logic low_seen = 1'b0;
            repeat (300) begin
                @(posedge clk);
                if (uart_tx_pin == 1'b0) low_seen = 1'b1;
            end
            expect_val(low_seen, 1'b0, "write while busy ignored: no second frame");
        end

        // ---------- receive at 115200 ----------
        serial_send(8'h5A, 10, 1'b1);
        wait_rx_valid(50);
        read_check(OFF_STATUS, 32'h2, "RX_VALID after a byte");
        read_check(OFF_STATUS, 32'h2, "reading STATUS does not clear RX_VALID");
        read_check(OFF_DATA,   32'h5A, "RX DATA = 0x5A");
        read_check(OFF_STATUS, 32'h0, "reading DATA clears RX_VALID");

        // ---------- overrun ----------
        serial_send(8'h01, 10, 1'b1);
        serial_send(8'h02, 10, 1'b1);                    // first byte not read
        repeat (5) @(posedge clk);
        read_check(OFF_STATUS, 32'h6, "RX_OVERRUN and RX_VALID set");
        read_check(OFF_DATA,   32'h02, "newest byte kept");
        bus_write(OFF_STATUS, 32'h0, 4'b0001);
        read_check(OFF_STATUS, 32'h4, "writing 0 does not clear RX_OVERRUN");
        bus_write(OFF_STATUS, 32'h4, 4'b0001);
        read_check(OFF_STATUS, 32'h0, "writing 1 to bit 2 clears RX_OVERRUN");

        // ---------- glitch and framing error ----------
        rx_drive = 1'b0;
        repeat (2) @(posedge clk);                       // too short to be a start bit
        rx_drive = 1'b1;
        repeat (40) @(posedge clk);
        read_check(OFF_STATUS, 32'h0, "2-clock glitch rejected");

        serial_send(8'hF0, 10, 1'b0);                    // stop bit 0
        repeat (20) @(posedge clk);
        read_check(OFF_STATUS, 32'h0, "framing error: byte dropped");
        serial_send(8'h0F, 10, 1'b1);                    // next good byte still works
        wait_rx_valid(50);
        read_check(OFF_DATA, 32'h0F, "good byte after framing error");

        // ---------- baud 230400 (5 clocks per bit) ----------
        bus_write(OFF_BAUD, 32'd5, 4'b0001);
        read_check(OFF_BAUD, 32'd5, "BAUD = 5");
        tx_check(32'h96, 4'b0001, 8'h96, cpb_of(3'd5), "TX at 230400");
        serial_send(8'h69, cpb_of(3'd5), 1'b1);
        wait_rx_valid(50);
        read_check(OFF_DATA, 32'h69, "RX at 230400");

        // ---------- baud 9600 (120 clocks per bit) ----------
        bus_write(OFF_BAUD, 32'd0, 4'b0001);
        tx_check(32'hC3, 4'b0001, 8'hC3, cpb_of(3'd0), "TX at 9600");
        serial_send(8'h3C, cpb_of(3'd0), 1'b1);
        wait_rx_valid(400);
        read_check(OFF_DATA, 32'h3C, "RX at 9600");

        // ---------- BAUD keeps only bits [2:0]; unused offsets ----------
        bus_write(OFF_BAUD, 32'hFFFF_FFFD, 4'b1111);
        read_check(OFF_BAUD, 32'd5, "BAUD reads bits [2:0] only");
        bus_write(OFF_BAUD, 32'd4, 4'b0001);
        read_check(5'h0C, 32'h0, "unused 0x0C reads 0");
        read_check(5'h1C, 32'h0, "unused 0x1C reads 0");

        // ---------- loopback: TX wired to RX, 20 random bytes ----------
        loop = 1'b1;
        repeat (5) @(posedge clk);
        for (int i = 0; i < 20; i++) begin : g_loop
            logic [7:0] v;
            v = 8'($urandom);
            bus_write(OFF_DATA, {24'd0, v}, 4'b0001);
            wait_rx_valid(200);
            read_check(OFF_DATA, {24'd0, v}, "loopback byte");
            wait (dut.tx_busy == 1'b0);
        end

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end

    // watchdog: a stuck wait or a missing frame must not hang the simulation
    initial begin
        #20_000_000;
        $display("FAIL: timeout");
        $finish;
    end

endmodule
