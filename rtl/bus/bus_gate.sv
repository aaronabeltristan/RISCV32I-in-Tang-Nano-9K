`timescale 1ns/1ps

// =============================================================================
// Module : bus_gate
// File   : rtl/bus/bus_gate.sv
// -----------------------------------------------------------------------------
// Passes the core's write enables and read strobe to one slave only when that
// slave is selected. One instance per slave in bus_interconnect.
//
// Ports
//   sel        in  1   slave selected (from bus_decoder)
//   m_byte_en  in  4   lane write enables from the core
//   m_re       in  1   read strobe from the core
//   byte_en    out 4   m_byte_en if sel, else 0000
//   re         out 1   m_re if sel, else 0
// =============================================================================
module bus_gate (
    input  logic       sel,
    input  logic [3:0] m_byte_en,
    input  logic       m_re,
    output logic [3:0] byte_en,
    output logic       re
);

    assign byte_en = m_byte_en & {4{sel}};
    assign re      = m_re & sel;

endmodule