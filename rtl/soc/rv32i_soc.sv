`timescale 1ns/1ps

// =============================================================================
// Module : rv32i_soc
// File   : rtl/soc/rv32i_soc.sv
// -----------------------------------------------------------------------------
// rv32i_core with its instruction memory, reset synchroniser, data bus and
// peripherals. The core's data port goes through bus_interconnect to the
// slaves: data memory, GPIO, UART and timer. The core issues a data request
// in EX and uses the answer in MEM: data memory is block RAM (registers the
// request itself), and bus_interconnect registers the I/O request, so GPIO,
// UART and timer get io_addr / io_wdata one cycle later (MEM).
//
// Parameters
//   IMEM_FILE   hex file loaded into instruction memory ($readmemh); relative
//               paths resolve from the Gowin project folder (fpga/rv32i)
//   DMEM_WORDS  data memory size in 32-bit words (default 256 = 1 KB)
//   CLK_FREQ    system clock in Hz (default 12 MHz), used by the UART
//
// Ports
//   clk          in    1   system clock (12 MHz on the board, from the PLL)
//   rst_n        in    1   reset button, active low, asynchronous
//                          (synchronised by rst_synchronizer)
//   pc_current   out  32   current PC (debug)
//   instruction  out  32   current instruction (debug)
//   gpio_out     out  32   GPIO OUT register (value to drive)
//   gpio_oe      out  32   GPIO DIR register (output enable per pin)
//   gpio_in      in   32   GPIO pin levels (asynchronous; synchronised in gpio)
//   uart_tx      out   1   UART serial out (idle high)
//   uart_rx      in    1   UART serial in (asynchronous)
//
// Memory map (bus_decoder; partial decode, regions alias)
//   instruction memory  instruction_addr[11:2]         1K words, 4 KB, block RAM
//   data memory         addr[31] = 0, addr[9:2]        256 words, 1 KB, block RAM
//   GPIO                addr[31] = 1, addr[9:8] = 00   0x8000_0000
//   UART                addr[31] = 1, addr[9:8] = 01   0x8000_0100
//   timer               addr[31] = 1, addr[9:8] = 10   0x8000_0200
//   unmapped            addr[31] = 1, addr[9:8] = 11   reads 0, writes ignored
//
// Instruction fetch: the memory reads on the rising edge with the core's
// instruction_addr (the next PC, 0 during reset) as its address, so the
// instruction for the new PC is ready right after the edge.
//
// The GPIO tri-state buffers (gpio_tristate) are in the board top, on the
// pins, so the board decides how many GPIO bits reach real pins.
// =============================================================================
module rv32i_soc #(
    parameter     IMEM_FILE  = "../../program/program7.hex",
    parameter int DMEM_WORDS = 256,
    parameter int CLK_FREQ   = 12_000_000
) (
    input  logic        clk,
    input  logic        rst_n,

    output logic [31:0] pc_current,
    output logic [31:0] instruction,

    output logic [31:0] gpio_out,
    output logic [31:0] gpio_oe,
    input  logic [31:0] gpio_in,
    output logic        uart_tx,
    input  logic        uart_rx
);

    // ---------- reset ----------
    logic rst_sync;

    rst_synchronizer u_rst_sync (
        .clk      (clk),
        .rst_n    (rst_n),
        .rst_sync (rst_sync)
    );

    // ---------- core instruction port ----------
    logic [31:0] instruction_addr;      // next PC: instruction memory address

    // ---------- core data port (bus master) ----------
    logic [31:0] dmem_addr;
    logic [31:0] dmem_wdata;
    logic [3:0]  dmem_byte_en;
    logic        dmem_read;
    logic [31:0] dmem_rdata;
    logic [31:0] io_addr;               // I/O request, registered by the bus (MEM stage)
    logic [31:0] io_wdata;

    // ---------- slave side ----------
    logic        ram_sel,   gpio_sel,   uart_sel,   timer_sel;
    logic [3:0]  ram_byte_en, gpio_byte_en, uart_byte_en, timer_byte_en;
    logic        ram_re,    gpio_re,    uart_re,    timer_re;
    logic [31:0] ram_rdata, gpio_rdata, uart_rdata, timer_rdata;

    rv32i_core u_core (
        .clk              (clk),
        .rst              (rst_sync),
        .if_instruction   (instruction),
        .pc_current       (pc_current),         // debug output
        .instruction_addr (instruction_addr),
        .dmem_addr        (dmem_addr),
        .dmem_wdata       (dmem_wdata),
        .dmem_byte_en     (dmem_byte_en),
        .dmem_read        (dmem_read),
        .dmem_rdata       (dmem_rdata)
    );

    instruction_memory #(.MEM_FILE(IMEM_FILE)) u_imem (
        .clk         (clk),
        .address     (instruction_addr),   // next PC (rising-edge fetch)
        .instruction (instruction)
    );

    bus_interconnect u_bus (
        .clk           (clk),
        .rst           (rst_sync),
        .m_addr        (dmem_addr),
        .m_wdata       (dmem_wdata),
        .m_byte_en     (dmem_byte_en),
        .m_re          (dmem_read),
        .m_rdata       (dmem_rdata),

        .ram_sel       (ram_sel),
        .ram_byte_en   (ram_byte_en),
        .ram_re        (ram_re),
        .ram_rdata     (ram_rdata),
        .io_addr       (io_addr),
        .io_wdata      (io_wdata),

        .gpio_sel      (gpio_sel),
        .gpio_byte_en  (gpio_byte_en),
        .gpio_re       (gpio_re),
        .gpio_rdata    (gpio_rdata),

        .uart_sel      (uart_sel),
        .uart_byte_en  (uart_byte_en),
        .uart_re       (uart_re),
        .uart_rdata    (uart_rdata),

        .timer_sel     (timer_sel),
        .timer_byte_en (timer_byte_en),
        .timer_re      (timer_re),
        .timer_rdata   (timer_rdata)
    );

    // ---------- slave: data memory ----------
    // addr and wdata come straight from the core; only byte_en is gated.
    // ram_sel and ram_re are unused: RAM reads have no side effects.
    data_memory #(.WORDS(DMEM_WORDS)) u_dmem (
        .clk     (clk),
        .addr    (dmem_addr),
        .wdata   (dmem_wdata),
        .byte_en (ram_byte_en),
        .rdata   (ram_rdata)
    );

    // ---------- slave: GPIO ----------
    gpio u_gpio (
        .clk      (clk),
        .rst      (rst_sync),
        .sel      (gpio_sel),
        .addr     (io_addr),
        .wdata    (io_wdata),
        .byte_en  (gpio_byte_en),
        .re       (gpio_re),
        .rdata    (gpio_rdata),
        .gpio_in  (gpio_in),
        .gpio_out (gpio_out),
        .gpio_oe  (gpio_oe)
    );

    // ---------- slave: UART ----------
    uart #(.CLK_FREQ(CLK_FREQ)) u_uart (
        .clk     (clk),
        .rst     (rst_sync),
        .sel     (uart_sel),
        .addr    (io_addr),
        .wdata   (io_wdata),
        .byte_en (uart_byte_en),
        .re      (uart_re),
        .rdata   (uart_rdata),
        .uart_tx (uart_tx),
        .uart_rx (uart_rx)
    );

    // ---------- slave: timer ----------
    timer u_timer (
        .clk     (clk),
        .rst     (rst_sync),
        .sel     (timer_sel),
        .addr    (io_addr),
        .wdata   (io_wdata),
        .byte_en (timer_byte_en),
        .re      (timer_re),
        .rdata   (timer_rdata)
    );

endmodule