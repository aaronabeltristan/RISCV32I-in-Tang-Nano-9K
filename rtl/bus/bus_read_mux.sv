`timescale 1ns/1ps

// =============================================================================
// Module : bus_read_mux
// File   : rtl/bus/bus_read_mux.sv
// -----------------------------------------------------------------------------
// Returns the read data of the selected slave to the core (MEM).
// One-hot AND-OR mux: each slave's data is masked by its select, then all are
// ORed. The selects are the registered selects of the request (decoded in EX
// by bus_decoder), so at most one is 1.
//
// Ports
//   ram_sel      in   1   RAM selected
//   gpio_sel     in   1   GPIO selected
//   uart_sel     in   1   UART selected
//   timer_sel    in   1   timer selected
//   ram_rdata    in  32   data memory read data
//   gpio_rdata   in  32   GPIO read data
//   uart_rdata   in  32   UART read data
//   timer_rdata  in  32   timer read data
//   rdata        out 32   read data to the core
//
// No select active (unmapped I/O): rdata = 0.
// =============================================================================
module bus_read_mux (
    input  logic        ram_sel,
    input  logic        gpio_sel,
    input  logic        uart_sel,
    input  logic        timer_sel,
    input  logic [31:0] ram_rdata,
    input  logic [31:0] gpio_rdata,
    input  logic [31:0] uart_rdata,
    input  logic [31:0] timer_rdata,
    output logic [31:0] rdata
);

    assign rdata = ({32{ram_sel}}   & ram_rdata)
                 | ({32{gpio_sel}}  & gpio_rdata)
                 | ({32{uart_sel}}  & uart_rdata)
                 | ({32{timer_sel}} & timer_rdata);

endmodule