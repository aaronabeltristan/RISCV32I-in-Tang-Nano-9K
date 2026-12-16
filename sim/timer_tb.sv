`timescale 1ns/1ps

// =============================================================================
// Testbench : timer_tb
// File      : sim/timer_tb.sv
// -----------------------------------------------------------------------------
// Self-checking test of timer (+ timer_prescaler, timer_counter, byte_reg).
// A cycle-accurate reference model runs next to the DUT; every clock the
// DUT's EN, COUNT, CMP, PRESCALE and MATCH are compared with it. Bus reads
// are checked against the model too.
//
// Part 1: directed (reset, counting, prescaler, compare/match, W1C,
//         set-wins-over-clear, byte writes to COUNT, disable, unused offsets)
// Part 2: 3,000 random bus accesses with the model checking every clock
// =============================================================================
module timer_tb;

    localparam logic [31:0] BASE = 32'h8000_0200;
    localparam logic [4:0]  OFF_CTRL = 5'h00, OFF_COUNT = 5'h04, OFF_CMP = 5'h08,
                            OFF_STATUS = 5'h0C, OFF_PRESCALE = 5'h10;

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

    timer dut (
        .clk     (clk),
        .rst     (rst),
        .sel     (sel),
        .addr    (addr),
        .wdata   (wdata),
        .byte_en (byte_en),
        .re      (re),
        .rdata   (rdata)
    );

    int checks = 0;
    int errors = 0;

    // ---------- reference model (same rules as the RTL) ----------
    logic        m_en    = 0;
    logic [31:0] m_cnt   = 0;
    logic [31:0] m_cmp   = 0;
    logic [31:0] m_psc   = 0;
    logic [31:0] m_pcnt  = 0;
    logic        m_match = 0;

    wire        m_tick = m_en && (m_pcnt >= m_psc);
    wire [2:0]  m_reg  = addr[4:2];
    wire [3:0]  m_be   = sel ? byte_en : 4'b0000;

    function automatic logic [31:0] merge(input logic [31:0] old, input logic [31:0] d,
                                         input logic [3:0] be);
        logic [31:0] r;
        r = old;
        for (int b = 0; b < 4; b++)
            if (be[b]) r[8*b +: 8] = d[8*b +: 8];
        return r;
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            m_en <= 0; m_cnt <= 0; m_cmp <= 0; m_psc <= 0; m_pcnt <= 0; m_match <= 0;
        end else begin
            if (m_reg == 3'd0 && m_be[0]) m_en <= wdata[0];

            m_pcnt <= (!m_en || m_tick) ? 32'd0 : m_pcnt + 32'd1;

            if (m_reg == 3'd1 && |m_be) m_cnt <= merge(m_cnt, wdata, m_be);
            else if (m_tick)            m_cnt <= m_cnt + 32'd1;

            if (m_reg == 3'd2) m_cmp <= merge(m_cmp, wdata, m_be);
            if (m_reg == 3'd4) m_psc <= merge(m_psc, wdata, m_be);

            if (m_en && m_cnt == m_cmp)                         m_match <= 1'b1;
            else if (m_reg == 3'd3 && m_be[0] && wdata[0])      m_match <= 1'b0;
        end
    end

    function automatic logic [31:0] m_read(input logic [2:0] r);
        case (r)
            3'd0:    return {31'd0, m_en};
            3'd1:    return m_cnt;
            3'd2:    return m_cmp;
            3'd3:    return {31'd0, m_match};
            3'd4:    return m_psc;
            default: return 32'd0;
        endcase
    endfunction

    // ---------- every clock: DUT state must equal the model ----------
    always @(negedge clk) if (!rst) begin
        checks++;
        if (dut.en !== m_en || dut.count_q !== m_cnt || dut.cmp_q !== m_cmp ||
            dut.prescale_q !== m_psc || dut.match !== m_match) begin
            errors++;
            if (errors <= 10)
                $display("ERROR t=%0t: dut en=%b count=%h cmp=%h psc=%h match=%b | model en=%b count=%h cmp=%h psc=%h match=%b",
                         $time, dut.en, dut.count_q, dut.cmp_q, dut.prescale_q, dut.match,
                         m_en, m_cnt, m_cmp, m_psc, m_match);
        end
    end

    // ---------- bus tasks ----------
    task automatic bus_write(input logic [4:0] off, input logic [31:0] d, input logic [3:0] be);
        @(negedge clk);
        #1;
        sel = 1; addr = BASE | off; wdata = d; byte_en = be; re = 0;
        @(posedge clk); #1;
        sel = 0; byte_en = 0;
    endtask

    task automatic bus_read(input logic [4:0] off, input string what);
        @(negedge clk);
        #1;
        sel = 1; addr = BASE | off; byte_en = 0; re = 1;
        #1;
        checks++;
        if (rdata !== m_read(off[4:2])) begin
            errors++;
            $display("ERROR %s: rdata = %h, expected %h", what, rdata, m_read(off[4:2]));
        end
        sel = 0; re = 0;
    endtask

    task automatic expect_val(input logic [31:0] got, input logic [31:0] exp, input string what);
        checks++;
        if (got !== exp) begin
            errors++;
            $display("ERROR %s: got %h, expected %h", what, got, exp);
        end
    endtask

    logic [31:0] c0, c1;

    initial begin
        $dumpfile("wform/timer_tb.vcd");
        $dumpvars(0, timer_tb);

        // ---------- reset ----------
        repeat (2) @(posedge clk);
        #2 rst = 0;
        bus_read(OFF_CTRL,     "reset CTRL");
        bus_read(OFF_COUNT,    "reset COUNT");
        bus_read(OFF_STATUS,   "reset STATUS");
        repeat (5) @(posedge clk);
        bus_read(OFF_COUNT,    "disabled: COUNT stays 0");

        // ---------- counting, prescaler 0: +1 every clock ----------
        bus_write(OFF_CTRL, 32'h1, 4'b0001);
        repeat (2) @(posedge clk); #1;
        c0 = dut.count_q;
        repeat (10) @(posedge clk); #1;
        expect_val(dut.count_q - c0, 32'd10, "PRESCALE 0: 10 increments in 10 clocks");

        // ---------- prescaler 3: +1 every 4 clocks ----------
        bus_write(OFF_PRESCALE, 32'd3, 4'b1111);
        repeat (8) @(posedge clk); #1;
        c0 = dut.count_q;
        repeat (40) @(posedge clk); #1;
        expect_val(dut.count_q - c0, 32'd10, "PRESCALE 3: 10 increments in 40 clocks");

        // ---------- compare / match ----------
        bus_write(OFF_PRESCALE, 32'd0, 4'b1111);
        bus_write(OFF_COUNT, 32'd0, 4'b1111);
        bus_write(OFF_CMP, 32'd20, 4'b1111);
        bus_read(OFF_STATUS, "before match: MATCH = 0");
        repeat (25) @(posedge clk);
        bus_read(OFF_STATUS, "after COUNT passed CMP: MATCH = 1");
        expect_val(dut.match, 1'b1, "MATCH set after compare");
        repeat (10) @(posedge clk);
        bus_read(OFF_STATUS, "MATCH stays set (sticky)");

        // ---------- W1C ----------
        bus_write(OFF_STATUS, 32'h0, 4'b0001);
        bus_read(OFF_STATUS, "writing 0 does not clear MATCH");
        bus_write(OFF_STATUS, 32'h1, 4'b0001);
        bus_read(OFF_STATUS, "writing 1 clears MATCH");
        expect_val(dut.match, 1'b0, "MATCH cleared by W1C");

        // ---------- set wins over clear ----------
        bus_write(OFF_PRESCALE, 32'd200, 4'b1111);      // COUNT holds for 201 clocks
        bus_write(OFF_COUNT, 32'd500, 4'b1111);
        bus_write(OFF_CMP,   32'd500, 4'b1111);          // COUNT = CMP while EN = 1
        bus_write(OFF_STATUS, 32'h1, 4'b0001);           // clear while the condition is true
        bus_read(OFF_STATUS, "clear during COUNT = CMP: MATCH stays 1");
        expect_val(dut.match, 1'b1, "set wins over clear");

        // ---------- byte write to COUNT ----------
        bus_write(OFF_COUNT, {4{8'h7E}}, 4'b0100);       // sb to byte 2
        bus_read(OFF_COUNT, "sb to COUNT byte 2");
        expect_val(dut.count_q[23:16], 8'h7E, "COUNT byte 2 written");

        // ---------- disable: COUNT holds ----------
        bus_write(OFF_PRESCALE, 32'd0, 4'b1111);
        bus_write(OFF_CTRL, 32'h0, 4'b0001);
        #1 c0 = dut.count_q;
        repeat (20) @(posedge clk); #1;
        expect_val(dut.count_q, c0, "EN = 0: COUNT holds");

        // ---------- ignored writes, unused offsets ----------
        c1 = dut.cmp_q;
        bus_write(5'h14, 32'hFFFF_FFFF, 4'b1111);
        bus_write(5'h1C, 32'hFFFF_FFFF, 4'b1111);
        bus_read(5'h14, "unused 0x14 reads 0");
        bus_read(5'h1C, "unused 0x1C reads 0");
        expect_val(dut.cmp_q, c1, "CMP unchanged by unused writes");

        // ---------- part 2: random accesses ----------
        bus_write(OFF_CTRL, 32'h1, 4'b0001);
        for (int i = 0; i < 3000; i++) begin : g_random
            logic [4:0]  off;
            logic [31:0] d;
            logic [3:0]  be;
            off = {$urandom_range(0, 7), 2'b00};
            be  = 4'($urandom);
            d   = $urandom;
            if (off == OFF_PRESCALE) d = d & 32'h7;                     // keep ticks frequent
            if (off == OFF_CMP)      d = dut.count_q + $urandom_range(0, 40);
            if (off == OFF_CTRL && $urandom_range(0, 9) != 0) d[0] = 1'b1; // mostly enabled

            case ($urandom_range(0, 2))
                0:       bus_write(off, d, be);
                1:       bus_read(off, "random read");
                default: repeat ($urandom_range(1, 8)) @(posedge clk);
            endcase
        end

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end

endmodule
