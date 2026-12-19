`timescale 1ns/1ps

// =============================================================================
// Testbench : bus_interconnect_tb
// File      : sim/bus_interconnect_tb.sv
// -----------------------------------------------------------------------------
// Self-checking test of bus_interconnect (bus_decoder, bus_gate x4,
// bus_read_mux). Purely combinational: drives the master side, then checks
// every slave-side output and m_rdata against a reference model.
//
// Each slave returns a distinct constant as rdata, so m_rdata shows which
// slave was selected:
//   RAM 1111_1111   GPIO 2222_2222   UART 3333_3333   timer 4444_4444
//
// Part 1: directed cases (every region, unmapped hole, aliases, boundaries)
// Part 2: 10,000 random addresses, byte enables and read strobes
// =============================================================================
module bus_interconnect_tb;

    // ---------- slave read data (distinct constants) ----------
    localparam logic [31:0] RAM_DATA   = 32'h1111_1111;
    localparam logic [31:0] GPIO_DATA  = 32'h2222_2222;
    localparam logic [31:0] UART_DATA  = 32'h3333_3333;
    localparam logic [31:0] TIMER_DATA = 32'h4444_4444;

    // slave index used by the reference model
    localparam int S_RAM = 0, S_GPIO = 1, S_UART = 2, S_TIMER = 3, S_NONE = 4;

    logic        clk = 0;
    logic        rst = 1;
    always #5 clk = ~clk;

    // ---------- master side ----------
    logic [31:0] m_addr;
    logic [31:0] m_wdata;
    logic [31:0] io_addr, io_wdata;
    logic [3:0]  m_byte_en;
    logic        m_re;
    logic [31:0] m_rdata;

    // ---------- slave side ----------
    logic        ram_sel,   gpio_sel,   uart_sel,   timer_sel;
    logic [3:0]  ram_byte_en, gpio_byte_en, uart_byte_en, timer_byte_en;
    logic        ram_re,    gpio_re,    uart_re,    timer_re;

    int checks = 0;
    int errors = 0;

    bus_interconnect dut (
        .clk           (clk),
        .rst           (rst),
        .m_addr        (m_addr),
        .m_wdata       (m_wdata),
        .m_byte_en     (m_byte_en),
        .m_re          (m_re),
        .m_rdata       (m_rdata),

        .ram_sel       (ram_sel),
        .ram_byte_en   (ram_byte_en),
        .ram_re        (ram_re),
        .ram_rdata     (RAM_DATA),
        .io_addr       (io_addr),
        .io_wdata      (io_wdata),

        .gpio_sel      (gpio_sel),
        .gpio_byte_en  (gpio_byte_en),
        .gpio_re       (gpio_re),
        .gpio_rdata    (GPIO_DATA),

        .uart_sel      (uart_sel),
        .uart_byte_en  (uart_byte_en),
        .uart_re       (uart_re),
        .uart_rdata    (UART_DATA),

        .timer_sel     (timer_sel),
        .timer_byte_en (timer_byte_en),
        .timer_re      (timer_re),
        .timer_rdata   (TIMER_DATA)
    );

    // ---------- reference model: which slave should answer ----------
    function automatic int expected_slave(input logic [31:0] a);
        if (!a[31]) return S_RAM;
        case (a[9:8])
            2'b00:   return S_GPIO;
            2'b01:   return S_UART;
            2'b10:   return S_TIMER;
            default: return S_NONE;
        endcase
    endfunction

    // ---------- one access: drive (EX), check RAM side, clock, check I/O side (MEM) ----------
    // RAM sees the request at once (block RAM captures it at the edge).
    // The I/O slaves see the registered request one cycle later, and m_rdata
    // (RAM or I/O) is the answer for the request of the previous cycle.
    task automatic check(input logic [31:0] a, input logic [3:0] be, input logic re,
                         input string name);
        int          s;
        logic [2:0]  io_exp;       // {timer, uart, gpio}
        logic [2:0]  io_got;
        logic [31:0] rdata_exp;
        logic [31:0] wd;

        wd = $urandom;
        m_addr = a; m_wdata = wd; m_byte_en = be; m_re = re;
        #1;

        s         = expected_slave(a);
        io_exp    = (s == S_GPIO) ? 3'b001 : (s == S_UART) ? 3'b010 :
                    (s == S_TIMER) ? 3'b100 : 3'b000;
        rdata_exp = (s == S_RAM)   ? RAM_DATA   :
                    (s == S_GPIO)  ? GPIO_DATA  :
                    (s == S_UART)  ? UART_DATA  :
                    (s == S_TIMER) ? TIMER_DATA : 32'h0;

        // EX side: RAM select, byte enables and read strobe
        checks++;
        if (ram_sel !== (s == S_RAM) ||
            ram_byte_en !== ((s == S_RAM) ? be : 4'b0000) ||
            ram_re !== ((s == S_RAM) & re)) begin
            errors++;
            $display("ERROR %s addr=%h: RAM sel=%b byte_en=%b re=%b", name, a, ram_sel, ram_byte_en, ram_re);
        end

        @(posedge clk);
        #1;
        m_byte_en = 4'b0000; m_re = 1'b0;     // next cycle: no new access

        // MEM side: registered address and data
        checks++;
        if (io_addr !== a || io_wdata !== wd) begin
            errors++;
            $display("ERROR %s: io_addr = %h (expected %h), io_wdata = %h (expected %h)",
                     name, io_addr, a, io_wdata, wd);
        end

        // MEM side: I/O selects, exactly the expected one (or none)
        io_got = {timer_sel, uart_sel, gpio_sel};
        checks++;
        if (io_got !== io_exp) begin
            errors++;
            $display("ERROR %s addr=%h: sel {timer,uart,gpio} = %b, expected %b", name, a, io_got, io_exp);
        end

        // MEM side: byte enables and read strobes only at the selected I/O slave
        checks++;
        if (gpio_byte_en  !== (io_exp[0] ? be : 4'b0000) ||
            uart_byte_en  !== (io_exp[1] ? be : 4'b0000) ||
            timer_byte_en !== (io_exp[2] ? be : 4'b0000) ||
            gpio_re  !== (io_exp[0] & re) ||
            uart_re  !== (io_exp[1] & re) ||
            timer_re !== (io_exp[2] & re)) begin
            errors++;
            $display("ERROR %s addr=%h be=%b re=%b: byte_en gpio=%b uart=%b timer=%b, re gpio=%b uart=%b timer=%b",
                     name, a, be, re, gpio_byte_en, uart_byte_en, timer_byte_en, gpio_re, uart_re, timer_re);
        end

        // MEM side: read data of the slave addressed in the previous cycle
        checks++;
        if (m_rdata !== rdata_exp) begin
            errors++;
            $display("ERROR %s addr=%h: m_rdata = %h, expected %h", name, a, m_rdata, rdata_exp);
        end
    endtask

    initial begin
        $dumpfile("wform/bus_interconnect_tb.vcd");
        $dumpvars(0, bus_interconnect_tb);

        m_addr = 32'd0; m_wdata = 32'd0; m_byte_en = 4'b0000; m_re = 1'b0;
        repeat (2) @(posedge clk);
        #1 rst = 0;

        // ---------- part 1: directed cases ----------
        //     address        byte_en  re   name
        check(32'h0000_0000, 4'b1111, 1'b0, "RAM base, sw");
        check(32'h0000_0040, 4'b0001, 1'b0, "RAM, sb lane 0");
        check(32'h0000_0044, 4'b0000, 1'b1, "RAM, lw");
        check(32'h0001_0000, 4'b0000, 1'b1, "RAM, official test data");
        check(32'h0000_0300, 4'b1111, 1'b0, "RAM, addr[9:8]=11 but addr[31]=0");
        check(32'h7FFF_FFFC, 4'b1100, 1'b0, "RAM, top of region");

        check(32'h8000_0000, 4'b1111, 1'b0, "GPIO base, sw");
        check(32'h8000_0004, 4'b0000, 1'b1, "GPIO, lw");
        check(32'h8000_0000, 4'b0010, 1'b0, "GPIO, sb lane 1");
        check(32'hFFFF_F800, 4'b1111, 1'b0, "GPIO alias -2048(x0)");

        check(32'h8000_0100, 4'b0001, 1'b0, "UART base, sb");
        check(32'h8000_0104, 4'b0000, 1'b1, "UART, lw (read strobe)");
        check(32'hFFFF_F900, 4'b0000, 1'b1, "UART alias -1792(x0)");

        check(32'h8000_0200, 4'b1111, 1'b0, "timer base, sw");
        check(32'h8000_0208, 4'b0000, 1'b1, "timer, lw");
        check(32'hFFFF_FA00, 4'b0011, 1'b0, "timer alias -1536(x0), sh");

        check(32'h8000_0300, 4'b1111, 1'b1, "unmapped hole, write + read");
        check(32'hFFFF_FFFC, 4'b0000, 1'b1, "unmapped alias -4(x0)");

        check(32'h8000_0000, 4'b0000, 1'b0, "GPIO addressed, no access");
        check(32'h1000_0000, 4'b0000, 1'b1, "old I/O base: now RAM");

        // ---------- part 2: random ----------
        for (int i = 0; i < 10000; i++)
            check($urandom, 4'($urandom), 1'($urandom), "random");

        if (errors == 0) $display("PASS: %0d checks, 0 errors", checks);
        else             $display("FAIL: %0d errors in %0d checks", errors, checks);
        $finish;
    end

endmodule