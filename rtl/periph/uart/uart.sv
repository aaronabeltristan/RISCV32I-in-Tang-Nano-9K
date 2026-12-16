`timescale 1ns/1ps

// =============================================================================
// Module : uart
// File   : rtl/periph/uart/uart.sv
// -----------------------------------------------------------------------------
// UART bus slave at 0x8000_0100: transmitter, receiver and baud select.
// 8N1, LSB first. The RX pin is synchronised (sync_2ff) before uart_rx.
//
// Registers (addr[4:2])
//   offset  name    access    reset  meaning
//   0x00    DATA    W / R     0      write byte 0: send it (ignored while
//                                    TX_BUSY = 1); read: last received byte,
//                                    clears RX_VALID
//   0x04    STATUS  R / W1C   0      bit 0 TX_BUSY, bit 1 RX_VALID,
//                                    bit 2 RX_OVERRUN (a byte arrived while
//                                    the previous one was unread; write 1 to
//                                    bit 2 to clear)
//   0x08    BAUD    R/W       4      bits [2:0] baud_sel (see baud_table);
//                                    change only while TX and RX are idle
//   0x0C-   -       -         -      read 0, writes ignored
//
// Parameters
//   CLK_FREQ  system clock in Hz, passed to baud_table
//
// Ports (uniform slave interface)
//   clk      in   1   clock
//   rst      in   1   synchronous reset, active high
//   sel      in   1   UART selected (from bus_interconnect)
//   addr     in  32   byte address; only addr[4:2] used
//   wdata    in  32   write data (lane-placed)
//   byte_en  in   4   gated byte-lane write enables
//   re       in   1   gated read strobe: a read of DATA clears RX_VALID
//   rdata    out 32   read data
// Ports (pins)
//   uart_tx  out  1   serial out (idle high)
//   uart_rx  in   1   serial in (asynchronous)
//
// Set wins over clear: a byte arriving in the same clock as a DATA read
// leaves RX_VALID set; a new overrun in the same clock as its W1C stays set.
// =============================================================================
module uart #(
    parameter int CLK_FREQ = 27_000_000
) (
    input  logic        clk,
    input  logic        rst,

    // ---------- bus side ----------
    input  logic        sel,
    input  logic [31:0] addr,
    input  logic [31:0] wdata,
    input  logic [3:0]  byte_en,
    input  logic        re,
    output logic [31:0] rdata,

    // ---------- pins ----------
    output logic        uart_tx,
    input  logic        uart_rx
);

    // register offsets (addr[4:2])
    localparam logic [2:0] REG_DATA   = 3'd0,       // 0x00
                           REG_STATUS = 3'd1,       // 0x04
                           REG_BAUD   = 3'd2;       // 0x08

    logic [2:0]  reg_sel;
    logic [3:0]  baud_we;
    logic [31:0] baud_q;
    logic [11:0] clks_per_bit;
    logic        tx_start, tx_busy;
    logic        rx_sync, rx_done;
    logic [7:0]  rx_byte, rx_data;
    logic        rx_valid, rx_overrun;
    logic        data_read, overrun_clear;

    assign reg_sel = addr[4:2];

    // ---------- write / read decode ----------
    assign tx_start      = sel && (reg_sel == REG_DATA) && byte_en[0] && !tx_busy;
    assign baud_we       = byte_en & {4{sel && (reg_sel == REG_BAUD)}};
    assign overrun_clear = sel && (reg_sel == REG_STATUS) && byte_en[0] && wdata[2];
    assign data_read     = sel && re && (reg_sel == REG_DATA);

    // ---------- baud select ----------
    byte_reg #(.RESET(32'd4)) u_baud_reg (          // reset: 115200
        .clk (clk),
        .rst (rst),
        .we  (baud_we),
        .d   (wdata),
        .q   (baud_q)
    );

    baud_table #(.CLK_FREQ(CLK_FREQ)) u_baud_table (
        .baud_sel     (baud_q[2:0]),
        .clks_per_bit (clks_per_bit)
    );

    // ---------- transmitter ----------
    uart_tx u_tx (
        .clk          (clk),
        .rst          (rst),
        .clks_per_bit (clks_per_bit),
        .start        (tx_start),
        .data         (wdata[7:0]),
        .tx           (uart_tx),
        .busy         (tx_busy)
    );

    // ---------- receiver ----------
    sync_2ff #(.WIDTH(1)) u_rx_sync (
        .clk (clk),
        .d   (uart_rx),
        .q   (rx_sync)
    );

    uart_rx u_rx (
        .clk          (clk),
        .rst          (rst),
        .clks_per_bit (clks_per_bit),
        .rx           (rx_sync),
        .data         (rx_byte),
        .valid        (rx_done)
    );

    // received byte, valid and overrun flags
    always_ff @(posedge clk) begin
        if (rst) begin
            rx_data    <= 8'd0;
            rx_valid   <= 1'b0;
            rx_overrun <= 1'b0;
        end else begin
            if (rx_done) rx_data <= rx_byte;

            if (rx_done)        rx_valid <= 1'b1;   // set wins
            else if (data_read) rx_valid <= 1'b0;

            if (rx_done && rx_valid && !data_read) rx_overrun <= 1'b1;   // set wins
            else if (overrun_clear)                rx_overrun <= 1'b0;
        end
    end

    // ---------- read mux ----------
    always_comb begin
        case (reg_sel)
            REG_DATA:   rdata = {24'd0, rx_data};
            REG_STATUS: rdata = {29'd0, rx_overrun, rx_valid, tx_busy};
            REG_BAUD:   rdata = {29'd0, baud_q[2:0]};
            default:    rdata = 32'd0;                  // unused offsets
        endcase
    end

endmodule
