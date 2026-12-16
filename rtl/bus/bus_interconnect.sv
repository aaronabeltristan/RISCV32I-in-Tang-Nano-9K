`timescale 1ns/1ps

// =============================================================================
// Module : bus_interconnect
// File   : rtl/bus/bus_interconnect.sv
// -----------------------------------------------------------------------------
// Connects the core's data port (master) to the four slaves: RAM, GPIO,
// UART and timer. Simple zero-wait bus: every access completes in one cycle.
//   bus_decoder   m_addr -> one-hot select per slave (the memory map)
//   gating        byte enables and read strobe reach only the selected slave
//   bus_read_mux  read data of the selected slave -> m_rdata
//
// Ports (master side, from rv32i_core)
//   m_addr       in  32   byte address (dmem_addr)
//   m_byte_en    in   4   lane write enables (dmem_byte_en); 0000 = no write
//   m_re         in   1   read strobe (dmem_read)
//   m_rdata      out 32   read data (dmem_rdata)
//
// Ports (slave side, same set for ram, gpio, uart, timer)
//   <s>_sel      out  1   slave addressed (from bus_decoder)
//   <s>_byte_en  out  4   m_byte_en if selected, else 0000
//   <s>_re       out  1   m_re if selected, else 0
//   <s>_rdata    in  32   slave read data
//
// Memory map (bus_decoder)
//   addr[31] = 0                  RAM     0x0000_0000
//   addr[31] = 1, addr[9:8] = 00  GPIO    0x8000_0000
//   addr[31] = 1, addr[9:8] = 01  UART    0x8000_0100
//   addr[31] = 1, addr[9:8] = 10  timer   0x8000_0200
//   addr[31] = 1, addr[9:8] = 11  unmapped: reads 0, writes ignored
//
// addr and wdata need no gating: rv32i_soc wires them from the core to every
// slave directly.
// =============================================================================
module bus_interconnect (
    // ---------- master side (core) ----------
    input  logic [31:0] m_addr,
    input  logic [3:0]  m_byte_en,
    input  logic        m_re,
    output logic [31:0] m_rdata,

    // ---------- RAM ----------
    output logic        ram_sel,
    output logic [3:0]  ram_byte_en,
    output logic        ram_re,
    input  logic [31:0] ram_rdata,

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

    // ---------- address decode ----------
    bus_decoder u_bus_decoder (
        .addr      (m_addr),
        .ram_sel   (ram_sel),
        .gpio_sel  (gpio_sel),
        .uart_sel  (uart_sel),
        .timer_sel (timer_sel)
    );

        // ---------- gating: only the selected slave sees a write or a read ----------
    bus_gate u_ram_gate (
        .sel       (ram_sel),
        .m_byte_en (m_byte_en),
        .m_re      (m_re),
        .byte_en   (ram_byte_en),
        .re        (ram_re)
    );

    bus_gate u_gpio_gate (
        .sel       (gpio_sel),
        .m_byte_en (m_byte_en),
        .m_re      (m_re),
        .byte_en   (gpio_byte_en),
        .re        (gpio_re)
    );

    bus_gate u_uart_gate (
        .sel       (uart_sel),
        .m_byte_en (m_byte_en),
        .m_re      (m_re),
        .byte_en   (uart_byte_en),
        .re        (uart_re)
    );

    bus_gate u_timer_gate (
        .sel       (timer_sel),
        .m_byte_en (m_byte_en),
        .m_re      (m_re),
        .byte_en   (timer_byte_en),
        .re        (timer_re)
    );

    // ---------- read data back to the core ----------
    bus_read_mux u_bus_read_mux (
        .ram_sel     (ram_sel),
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