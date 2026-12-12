module demux32 (
    input logic in,
    input logic [4:0] sel,
    output logic [31:0] out
);

    assign out = {31'b0, in} << sel;
    
endmodule