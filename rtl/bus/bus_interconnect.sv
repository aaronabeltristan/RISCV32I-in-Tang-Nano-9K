`timescale 1ns/1ps

// =============================================================================
// Module : bus_interconnect
// File   : rtl/bus/bus_interconnect.sv
// -----------------------------------------------------------------------------
// Connects the core's data port (master) to the four slaves: RAM, GPIO,
// UART and timer. The core issues the request in EX; the read data is used
// in MEM, one cycle later, for every slave.
//   u_ex_decoder  m_addr -> one-hot select per slave (the memory map), in EX
//   RAM           block RAM: gets the EX request directly and registers it itself
//   I/O           the request (address, write data, byte enables, read strobe)
//                 and the selects are registered here; GPIO, UART and timer act
//                 on the registered request in MEM (writes at the end of MEM)
//   bus_read_mux  read data of the slave addressed in EX -> m_rdata (MEM)
//
// Ports (master side, from rv32i_core)
//   clk          in   1   clock
//   rst          in   1   synchronous reset (clears the registered strobes and selects)
//   m_addr       in  32   byte address (dmem_addr)
//   m_wdata      in  32   write data (dmem_wdata)
//   m_byte_en    in   4   lane write enables (dmem_byte_en); 0000 = no write
//   m_re         in   1   read strobe (dmem_read)
//   m_rdata      out 32   read data, one cycle after the request (dmem_rdata)
//
// Ports (RAM, EX side)
//   ram_sel      out  1   RAM addressed
//   ram_byte_en  out  4   m_byte_en if RAM is addressed, else 0000
//   ram_re       out  1   m_re if RAM is addressed, else 0
//   ram_rdata    in  32   RAM read data (already one cycle later)
//
// Ports (I/O, MEM side)
//   io_addr      out 32   registered address, to every I/O slave
//   io_wdata     out 32   registered write data, to every I/O slave
//   <s>_sel      out  1   registered select (s = gpio, uart, timer)
//   <s>_byte_en  out  4   registered byte enables if selected, else 0000
//   <s>_re       out  1   registered read strobe if selected, else 0
//   <s>_rdata    in  32   slave read data (combinational on io_addr)
//
// Memory map (bus_decoder)
//   addr[31] = 0                  RAM     0x0000_0000
//   addr[31] = 1, addr[9:8] = 00  GPIO    0x8000_0000
//   addr[31] = 1, addr[9:8] = 01  UART    0x8000_0100
//   addr[31] = 1, addr[9:8] = 10  timer   0x8000_0200
//   addr[31] = 1, addr[9:8] = 11  unmapped: reads 0, writes ignored
//
// Ordering: an I/O store writes at the end of its MEM cycle; the next
// instruction's I/O read happens in its own MEM cycle, so it sees the new
// value. A read side effect (UART DATA clears RX_VALID) happens once.
// =============================================================================
module bus_interconnect (
    input  logic        clk,
    input  logic        rst,

    // ---------- master side (core, EX stage) ----------
    input  logic [31:0] m_addr,
    input  logic [31:0] m_wdata,
    input  logic [3:0]  m_byte_en,
    input  logic        m_re,
    output logic [31:0] m_rdata,        // to MEM, one cycle after the request

    // ---------- RAM (block RAM: registers the request itself) ----------
    output logic        ram_sel,
    output logic [3:0]  ram_byte_en,
    output logic        ram_re,
    input  logic [31:0] ram_rdata,

    // ---------- I/O request, registered (MEM stage) ----------
    output logic [31:0] io_addr,
    output logic [31:0] io_wdata,

    // ---------- GPIO ----------
    output logic        gpio_sel,
    output logic [3:0]  gpio_byte_en,
    output logic        gpio_re,
    input  logic [31:0] gpio_rdata,

    // ---------- UART ----------
    output logic        uart_sel,
    output logic [3:0]  uart_byte_en,
    output logic        uart_re,
    input  logic [31:0] uart_rdata,

    // ---------- timer ----------
    output logic        timer_sel,
    output logic [3:0]  timer_byte_en,
    output logic        timer_re,
    input  logic [31:0] timer_rdata
);

    // The core issues the request in EX. RAM is block RAM and captures it at
    // the rising edge by itself. The I/O slaves are plain registers, so the
    // request is captured here at the same edge and the I/O slaves act on it
    // one cycle later, in MEM: writes happen at the end of MEM, read data
    // (and a read side effect such as the UART RX_VALID clear) in MEM.
    // Both RAM and I/O read data therefore arrive in MEM.

    // ---------- EX side: address decode ----------
    // The whole decode happens here, in EX; the selects are registered with the
    // request, so MEM gets them straight from flip-flops.
    logic ex_ram_sel, ex_gpio_sel, ex_uart_sel, ex_timer_sel;

    bus_decoder u_ex_decoder (
        .addr      (m_addr),
        .ram_sel   (ex_ram_sel),
        .gpio_sel  (ex_gpio_sel),
        .uart_sel  (ex_uart_sel),
        .timer_sel (ex_timer_sel)
    );

    assign ram_sel = ex_ram_sel;

    bus_gate u_ram_gate (
        .sel       (ex_ram_sel),
        .m_byte_en (m_byte_en),
        .m_re      (m_re),
        .byte_en   (ram_byte_en),
        .re        (ram_re)
    );

    // ---------- request register (EX -> MEM) ----------
    logic [3:0] io_byte_en_q;
    logic       io_re_q;
    logic       mem_ram_sel;               // selects of the request, registered

    always_ff @(posedge clk) begin             // strobes and selects: reset, so no access after reset
        if (rst) begin
            io_byte_en_q <= 4'b0000;
            io_re_q      <= 1'b0;
            mem_ram_sel  <= 1'b0;
            gpio_sel     <= 1'b0;
            uart_sel     <= 1'b0;
            timer_sel    <= 1'b0;
        end else begin
            io_byte_en_q <= m_byte_en;
            io_re_q      <= m_re;
            mem_ram_sel  <= ex_ram_sel;
            gpio_sel     <= ex_gpio_sel;
            uart_sel     <= ex_uart_sel;
            timer_sel    <= ex_timer_sel;
        end
    end

    always_ff @(posedge clk) begin             // address and data only, no reset
        io_addr  <= m_addr;
        io_wdata <= m_wdata;
    end

    // ---------- MEM side ----------
    // gating: only the selected I/O slave sees a write or a read
    bus_gate u_gpio_gate (
        .sel       (gpio_sel),
        .m_byte_en (io_byte_en_q),
        .m_re      (io_re_q),
        .byte_en   (gpio_byte_en),
        .re        (gpio_re)
    );

    bus_gate u_uart_gate (
        .sel       (uart_sel),
        .m_byte_en (io_byte_en_q),
        .m_re      (io_re_q),
        .byte_en   (uart_byte_en),
        .re        (uart_re)
    );

    bus_gate u_timer_gate (
        .sel       (timer_sel),
        .m_byte_en (io_byte_en_q),
        .m_re      (io_re_q),
        .byte_en   (timer_byte_en),
        .re        (timer_re)
    );

    // ---------- read data back to the core (MEM) ----------
    // mem_ram_sel is the RAM select of the same request, so the mux picks the
    // slave that was addressed in EX
    bus_read_mux u_bus_read_mux (
        .ram_sel     (mem_ram_sel),
        .gpio_sel    (gpio_sel),
        .uart_sel    (uart_sel),
        .timer_sel   (timer_sel),
        .ram_rdata   (ram_rdata),
        .gpio_rdata  (gpio_rdata),
        .uart_rdata  (uart_rdata),
        .timer_rdata (timer_rdata),
        .rdata       (m_rdata)
    );

endmodule
