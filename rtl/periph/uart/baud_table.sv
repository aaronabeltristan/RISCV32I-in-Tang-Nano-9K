`timescale 1ns/1ps

// =============================================================================
// Module : baud_table
// File   : rtl/periph/uart/baud_table.sv
// -----------------------------------------------------------------------------
// Baud rate select -> clock cycles per UART bit, for any system clock.
// Each entry is CLK_FREQ / BAUD rounded to the nearest integer.
//
// Parameters
//   CLK_FREQ  system clock in Hz (default 27_000_000, the Tang Nano 9K crystal)
//
// Ports
//   baud_sel      in   3   rate select (BAUD register)
//   clks_per_bit  out 13   clock cycles per bit
//
//   baud_sel  baud     at 27 MHz
//   0         9600     2813
//   1         19200    1406
//   2         38400     703
//   3         57600     469
//   4         115200    234   (also 6 and 7)
//   5         230400    117
//
// 13 bits limit clks_per_bit to 8191: 9600 baud needs CLK_FREQ below ~78 MHz.
// =============================================================================
module baud_table #(
    parameter int CLK_FREQ = 27_000_000
) (
    input  logic [2:0]  baud_sel,
    output logic [12:0] clks_per_bit
);

    // rounded CLK_FREQ / BAUD
    localparam int CPB_9600   = (CLK_FREQ +   4_800) /   9_600;
    localparam int CPB_19200  = (CLK_FREQ +   9_600) /  19_200;
    localparam int CPB_38400  = (CLK_FREQ +  19_200) /  38_400;
    localparam int CPB_57600  = (CLK_FREQ +  28_800) /  57_600;
    localparam int CPB_115200 = (CLK_FREQ +  57_600) / 115_200;
    localparam int CPB_230400 = (CLK_FREQ + 115_200) / 230_400;

    always_comb begin
        case (baud_sel)
            3'd0:    clks_per_bit = 13'(CPB_9600);
            3'd1:    clks_per_bit = 13'(CPB_19200);
            3'd2:    clks_per_bit = 13'(CPB_38400);
            3'd3:    clks_per_bit = 13'(CPB_57600);
            3'd4:    clks_per_bit = 13'(CPB_115200);
            3'd5:    clks_per_bit = 13'(CPB_230400);
            default: clks_per_bit = 13'(CPB_115200);    // 6, 7: 115200
        endcase
    end

endmodule
