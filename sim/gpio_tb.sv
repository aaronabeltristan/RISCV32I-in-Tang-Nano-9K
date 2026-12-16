`timescale 1ns/1ps

// =============================================================================
// Testbench : gpio_tb
// File      : sim/gpio_tb.sv
// -----------------------------------------------------------------------------
// Self-checking test of gpio + gpio_tristate (+ byte_reg, sync_2ff).
// The GPIO pins are connected through gpio_tristate to 32 tri-state pads.
// An "external device" can drive each pad (ext_en / ext_val), the way a
// button or sensor would on the board.
//
// Part 1: directed tests (reset, byte writes, DIR, pins, synchroniser delay,
//         ignored writes, unused offsets, sel = 0, reset during operation)
// Part 2: 2,000 random bus accesses checked against a reference model
// =============================================================================
module gpio_tb;

    localparam logic [31:0] BASE = 32'h8000_0000;
    localparam logic [4:0]  OFF_OUT = 5'h00, OFF_IN = 5'h04, OFF_DIR = 5'h08;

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

    // ---------- pin side ----------
    logic [31:0] gpio_in, gpio_out, gpio_oe;
    wire  [31:0] pad;

    // external device on the pads: drives a pin only where ext_en = 1
    logic [31:0] ext_en  = 0;
    logic [31:0] ext_val = 0;
    genvar g;
    generate
        for (g = 0; g < 32; g++) begin : g_ext
            assign pad[g] = ext_en[g] ? ext_val[g] : 1'bz;
        end
    endgenerate

    gpio dut (
        .clk      (clk),
        .rst      (rst),
        .sel      (sel),
        .addr     (addr),
        .wdata    (wdata),
        .byte_en  (byte_en),
        .re       (re),
        .rdata    (rdata),
        .gpio_in  (gpio_in),
        .gpio_out (gpio_out),
        .gpio_oe  (gpio_oe)
    );

    gpio_tristate u_pads (
        .pad (pad),
        .out (gpio_out),
        .oe  (gpio_oe),
        .in  (gpio_in)
    );

    // ---------- reference model ----------
    logic [31:0] m_out = 0;
    logic [31:0] m_dir = 0;

    int checks = 0;
    int errors = 0;

    task automatic expect32(input logic [31:0] got, input logic [31:0] exp, input string what);
        checks++;
        if (got !== exp) begin
            errors++;
            $display("ERROR %s: got %h, expected %h", what, got, exp);
        end
    endtask

    // apply a byte-lane write to a model register
    function automatic logic [31:0] merge(input logic [31:0] old, input logic [31:0] d,
                                         input logic [3:0] be);
        logic [31:0] r;
        r = old;
        for (int b = 0; b < 4; b++)
            if (be[b]) r[8*b +: 8] = d[8*b +: 8];
        return r;
    endfunction

    // one bus write: set up after the falling edge, committed at the rising edge
    task automatic bus_write(input logic [4:0] off, input logic [31:0] d,
                             input logic [3:0] be, input logic s);
        @(negedge clk);
        sel = s; addr = BASE | off; wdata = d; byte_en = be; re = 0;
        @(posedge clk); #1;
        if (s) begin
            if (off == OFF_OUT) m_out = merge(m_out, d, be);
            if (off == OFF_DIR) m_dir = merge(m_dir, d, be);
        end
        sel = 0; byte_en = 0;
    endtask

    // one bus read: combinational, checked in the same cycle
    task automatic bus_read(input logic [4:0] off, input logic [31:0] exp, input string what);
        @(negedge clk);
        sel = 1; addr = BASE | off; byte_en = 0; re = 1;
        #1;
        expect32(rdata, exp, what);
        sel = 0; re = 0;
    endtask

    // pins and registers must match the model
    task automatic check_pins(input string what);
        checks++;
        if (gpio_out !== m_out) begin
            errors++;
            $display("ERROR %s: gpio_out = %h, expected %h", what, gpio_out, m_out);
        end
        checks++;
        if (gpio_oe !== m_dir) begin
            errors++;
            $display("ERROR %s: gpio_oe = %h, expected %h", what, gpio_oe, m_dir);
        end
    endtask

    // pad level: driven by the GPIO where DIR = 1, by the external device elsewhere
    function automatic logic [31:0] pad_level();
        return (m_out & m_dir) | (ext_val & ~m_dir);
    endfunction

    initial begin
        $dumpfile("wform/gpio_tb.vcd");
        $dumpvars(0, gpio_tb);

        // ---------- reset ----------
        repeat (2) @(posedge clk);
        #2 rst = 0;
        bus_read(OFF_OUT, 32'h0, "reset: OUT");
        bus_read(OFF_DIR, 32'h0, "reset: DIR");
        check_pins("reset");

        // ---------- OUT: word, byte and halfword writes ----------
        bus_write(OFF_OUT, 32'hDEAD_BEEF, 4'b1111, 1'b1);
        bus_read (OFF_OUT, 32'hDEAD_BEEF, "sw OUT");
        bus_write(OFF_OUT, {4{8'hAB}}, 4'b0010, 1'b1);                 // sb to byte 1
        bus_read (OFF_OUT, 32'hDEAD_ABEF, "sb OUT byte 1");
        bus_write(OFF_OUT, {2{16'h1234}}, 4'b1100, 1'b1);              // sh to upper half
        bus_read (OFF_OUT, 32'h1234_ABEF, "sh OUT upper half");
        check_pins("after OUT writes");

        // ---------- DIR ----------
        bus_write(OFF_DIR, 32'h0000_00FF, 4'b1111, 1'b1);              // pins 7:0 output
        bus_read (OFF_DIR, 32'h0000_00FF, "sw DIR");
        check_pins("after DIR write");

        // ---------- pins: outputs drive, inputs come from outside ----------
        ext_en  = ~m_dir;                                        // device drives the inputs
        ext_val = 32'h5A5A_5A00;
        repeat (3) @(posedge clk);
        expect32(pad, pad_level(), "pad levels");
        bus_read(OFF_IN, pad_level(), "IN: outputs + external inputs");

        // ---------- synchroniser: IN changes 2 edges after the pin ----------
        @(negedge clk);
        ext_val = 32'hA5A5_A500;
        @(posedge clk); #1;
        expect32(dut.in_q, (m_out & m_dir) | (32'h5A5A_5A00 & ~m_dir), "IN after 1 edge: still old");
        @(posedge clk); #1;
        expect32(dut.in_q, pad_level(), "IN after 2 edges: new");

        // ---------- writes that must be ignored ----------
        bus_write(OFF_IN, 32'hFFFF_FFFF, 4'b1111, 1'b1);               // IN is read-only
        bus_write(5'h0C,  32'hFFFF_FFFF, 4'b1111, 1'b1);               // unused offset
        bus_write(5'h1C,  32'hFFFF_FFFF, 4'b1111, 1'b1);               // unused offset
        bus_write(OFF_OUT, 32'h0000_0000, 4'b1111, 1'b0);        // sel = 0
        bus_read (OFF_OUT, m_out, "OUT unchanged by ignored writes");
        bus_read (OFF_DIR, m_dir, "DIR unchanged by ignored writes");
        bus_read (5'h0C, 32'h0, "unused 0x0C reads 0");
        bus_read (5'h1C, 32'h0, "unused 0x1C reads 0");

        // ---------- reset during operation ----------
        @(negedge clk); rst = 1;
        @(posedge clk); #1; rst = 0;
        m_out = 0; m_dir = 0;
        ext_en = ~m_dir;                                         // all pins inputs again
        bus_read(OFF_OUT, 32'h0, "OUT after reset");
        bus_read(OFF_DIR, 32'h0, "DIR after reset");
        check_pins("after second reset");

        // ---------- part 2: random ----------
        for (int i = 0; i < 2000; i++) begin : g_random
            logic [4:0]  off;
            logic [31:0] d;
            logic [3:0]  be;
            off = {$urandom_range(0, 7), 2'b00};
            d   = $urandom;
            be  = 4'($urandom);

            if ($urandom_range(0, 1)) begin
                bus_write(off, d, be, 1'b1);
                check_pins("random write");
                ext_en = ~m_dir;                                 // no two drivers on a pin
            end else begin
                ext_val = $urandom;
                repeat (3) @(posedge clk);                       // let the synchroniser settle
                bus_read(off, (off == OFF_OUT) ? m_out :
                              (off == OFF_IN)  ? pad_level() :
                              (off == OFF_DIR) ? m_dir : 32'h0, "random read");
            end
        end

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end

endmodule
