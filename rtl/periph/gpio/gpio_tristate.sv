`timescale 1ns/1ps

// =============================================================================
// Module : gpio_tristate
// File   : rtl/periph/gpio/gpio_tristate.sv
// -----------------------------------------------------------------------------
// Tri-state pin buffers for the GPIO, WIDTH bits. Must sit at the top level,
// directly on the pins: FPGAs have tri-state drivers only in the I/O buffers.
//
// Parameters
//   WIDTH  number of pins (default 32)
//
// Ports
//   pad  inout  WIDTH  the physical pins
//   out  in     WIDTH  value to drive (gpio_out)
//   oe   in     WIDTH  output enable per pin (gpio_oe = DIR)
//   in   out    WIDTH  pin level back to the GPIO (gpio_in)
//
// oe = 1: the pin is driven with out.  oe = 0: the pin is released (Z), so an
// external device or pull-up sets its level. in always shows the pin level.
// =============================================================================
module gpio_tristate #(
    parameter int WIDTH = 32
) (
    inout  wire  [WIDTH-1:0] pad,
    input  logic [WIDTH-1:0] out,
    input  logic [WIDTH-1:0] oe,
    output logic [WIDTH-1:0] in
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i++) begin : g_pin
            assign pad[i] = oe[i] ? out[i] : 1'bz;
        end
    endgenerate

    assign in = pad;

endmodule
