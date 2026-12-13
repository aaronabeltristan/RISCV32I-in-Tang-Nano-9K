module mux32 (
    input logic [31:0][0:31] in,
    input logic [4:0] sel,
    output logic [31:0] out
);
    assign out = in[sel];
endmodule