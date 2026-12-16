`timescale 1ns/1ps

// =============================================================================
// Module : uart_rx
// File   : rtl/periph/uart/uart_rx.sv
// -----------------------------------------------------------------------------
// UART receiver, 8N1, LSB first. Samples each bit in its middle.
//
// Ports
//   clk           in   1   clock
//   rst           in   1   synchronous reset, active high
//   clks_per_bit  in  12   from baud_table (change only while idle)
//   rx            in   1   serial line, already synchronised (sync_2ff)
//   data          out  8   last received byte
//   valid         out  1   1 for one clock when data holds a new byte
//
// A low level starts a frame; it is checked again half a bit later, so a
// short glitch is rejected. A byte whose stop bit is 0 (framing error) is
// dropped: valid does not pulse.
// =============================================================================
module uart_rx (
    input  logic        clk,
    input  logic        rst,
    input  logic [11:0] clks_per_bit,
    input  logic        rx,
    output logic [7:0]  data,
    output logic        valid
);

    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;

    state_t      state;
    logic [11:0] clk_cnt;
    logic [2:0]  bit_idx;
    logic [7:0]  shift;
    logic        bit_done, half_done;

    assign bit_done  = (clk_cnt == clks_per_bit - 12'd1);
    assign half_done = (clk_cnt == (clks_per_bit >> 1));

    always_ff @(posedge clk) begin
        if (rst) begin
            state   <= IDLE;
            clk_cnt <= '0;
            bit_idx <= '0;
            shift   <= '0;
            data    <= '0;
            valid   <= 1'b0;
        end else begin
            valid <= 1'b0;                              // pulse, default low

            case (state)
                IDLE: begin
                    clk_cnt <= '0;
                    bit_idx <= '0;
                    if (rx == 1'b0) state <= START;     // possible start bit
                end

                START: begin                            // wait to the middle of the start bit
                    if (half_done) begin
                        clk_cnt <= '0;
                        state   <= (rx == 1'b0) ? DATA : IDLE;  // glitch: back to idle
                    end else
                        clk_cnt <= clk_cnt + 12'd1;
                end

                DATA: begin                             // middle of each data bit
                    if (bit_done) begin
                        clk_cnt <= '0;
                        shift   <= {rx, shift[7:1]};    // LSB first
                        if (bit_idx == 3'd7) state <= STOP;
                        else                 bit_idx <= bit_idx + 3'd1;
                    end else
                        clk_cnt <= clk_cnt + 12'd1;
                end

                STOP: begin                             // middle of the stop bit
                    if (bit_done) begin
                        clk_cnt <= '0;
                        state   <= IDLE;
                        if (rx == 1'b1) begin           // valid stop bit
                            data  <= shift;
                            valid <= 1'b1;
                        end
                    end else
                        clk_cnt <= clk_cnt + 12'd1;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
