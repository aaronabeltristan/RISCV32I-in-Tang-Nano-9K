`timescale 1ns/1ps

// =============================================================================
// Module : uart_tx
// File   : rtl/periph/uart/uart_tx.sv
// -----------------------------------------------------------------------------
// UART transmitter, 8N1, LSB first.
//
// Ports
//   clk           in   1   clock
//   rst           in   1   synchronous reset, active high
//   clks_per_bit  in  13   from baud_table (change only while busy = 0)
//   start         in   1   send data (accepted only while busy = 0)
//   data          in   8   byte to send
//   tx            out  1   serial line (idle high)
//   busy          out  1   1 from the clock after start until the stop bit ends
//
// Frame: start bit (0), 8 data bits (bit 0 first), stop bit (1); each bit
// lasts clks_per_bit clocks.
// =============================================================================
module uart_tx (
    input  logic        clk,
    input  logic        rst,
    input  logic [12:0] clks_per_bit,
    input  logic        start,
    input  logic [7:0]  data,
    output logic        tx,
    output logic        busy
);

    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;

    state_t      state;
    logic [12:0] clk_cnt;
    logic [2:0]  bit_idx;
    logic [7:0]  shift;
    logic        bit_done;

    assign bit_done = (clk_cnt == clks_per_bit - 13'd1);
    assign busy     = (state != IDLE);

    always_ff @(posedge clk) begin
        if (rst) begin
            state   <= IDLE;
            tx      <= 1'b1;
            clk_cnt <= '0;
            bit_idx <= '0;
            shift   <= '0;
        end else begin
            case (state)
                IDLE: begin
                    tx      <= 1'b1;
                    clk_cnt <= '0;
                    bit_idx <= '0;
                    if (start) begin
                        shift <= data;
                        tx    <= 1'b0;                  // start bit
                        state <= START;
                    end
                end

                START: begin
                    if (bit_done) begin
                        clk_cnt <= '0;
                        tx      <= shift[0];            // data bit 0
                        state   <= DATA;
                    end else
                        clk_cnt <= clk_cnt + 13'd1;
                end

                DATA: begin
                    if (bit_done) begin
                        clk_cnt <= '0;
                        if (bit_idx == 3'd7) begin
                            tx    <= 1'b1;              // stop bit
                            state <= STOP;
                        end else begin
                            bit_idx <= bit_idx + 3'd1;
                            shift   <= shift >> 1;
                            tx      <= shift[1];        // next data bit
                        end
                    end else
                        clk_cnt <= clk_cnt + 13'd1;
                end

                STOP: begin
                    if (bit_done) begin
                        clk_cnt <= '0;
                        state   <= IDLE;
                    end else
                        clk_cnt <= clk_cnt + 13'd1;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
