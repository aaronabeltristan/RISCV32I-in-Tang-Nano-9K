`timescale 1ns/1ps

// =============================================================================
// Module : bus_decoder
// File   : rtl/bus/bus_decoder.sv
// -----------------------------------------------------------------------------
// Memory map: turns the byte address into one select per slave.
// At most one select is 1 (one-hot); none for the unmapped I/O block.
//
// Ports
//   addr       in  32   byte address
//   ram_sel    out  1   addr[31] = 0                  0x0000_0000
//   gpio_sel   out  1   addr[31] = 1, addr[9:8] = 00  0x8000_0000
//   uart_sel   out  1   addr[31] = 1, addr[9:8] = 01  0x8000_0100
//   timer_sel  out  1   addr[31] = 1, addr[9:8] = 10  0x8000_0200
//                       addr[31] = 1, addr[9:8] = 11  unmapped (no select)
//
// Partial decoding: only addr[31] and addr[9:8] are compared, so every
// region aliases (e.g. 0xFFFF_F800 is also GPIO).
// =============================================================================
module bus_decoder (
    input  logic [31:0] addr,
    output logic        ram_sel,
    output logic        gpio_sel,
    output logic        uart_sel,
    output logic        timer_sel
);

    always_comb begin
        ram_sel   = 1'b0;
        gpio_sel  = 1'b0;
        uart_sel  = 1'b0;
        timer_sel = 1'b0;

        case (addr[31])
            1'b0: ram_sel = 1'b1;                   // RAM region
            1'b1: begin                             // I/O region
                case (addr[9:8])
                    2'b00:   gpio_sel  = 1'b1;
                    2'b01:   uart_sel  = 1'b1;
                    2'b10:   timer_sel = 1'b1;
                    default: ;                      // 11: unmapped
                endcase
            end
            default: ;                              // X/Z address (simulation only)
        endcase
    end

endmodule