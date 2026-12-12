module register_file (
    input  logic        clk,
    input  logic        we,
    input  logic [4:0]  rd,
    input  logic [31:0] wdata,
    input  logic [4:0]  rs1,
    input  logic [4:0]  rs2,
    output logic [31:0] rdata1,
    output logic [31:0] rdata2
);
    logic [31:0] we_onehot;
    logic [31:0] q [0:31];

    // Part 1: write decoder (we_onehot[0] is left unused: x0 has no register)
    demux32 u_dec (.in(we), .sel(rd), .out(we_onehot));

    // Part 2: storage. x0 is hardwired to zero, x1..x31 are registers
    assign q[0] = 32'd0;
    register32 u_x1  (.clk(clk), .en(we_onehot[01]), .d(wdata), .q(q[01]));
    register32 u_x2  (.clk(clk), .en(we_onehot[02]), .d(wdata), .q(q[02]));
    register32 u_x3  (.clk(clk), .en(we_onehot[03]), .d(wdata), .q(q[03]));
    register32 u_x4  (.clk(clk), .en(we_onehot[04]), .d(wdata), .q(q[04]));
    register32 u_x5  (.clk(clk), .en(we_onehot[05]), .d(wdata), .q(q[05]));
    register32 u_x6  (.clk(clk), .en(we_onehot[06]), .d(wdata), .q(q[06]));
    register32 u_x7  (.clk(clk), .en(we_onehot[07]), .d(wdata), .q(q[07]));
    register32 u_x8  (.clk(clk), .en(we_onehot[08]), .d(wdata), .q(q[08]));
    register32 u_x9  (.clk(clk), .en(we_onehot[09]), .d(wdata), .q(q[09]));
    register32 u_x10 (.clk(clk), .en(we_onehot[10]), .d(wdata), .q(q[10]));
    register32 u_x11 (.clk(clk), .en(we_onehot[11]), .d(wdata), .q(q[11]));
    register32 u_x12 (.clk(clk), .en(we_onehot[12]), .d(wdata), .q(q[12]));
    register32 u_x13 (.clk(clk), .en(we_onehot[13]), .d(wdata), .q(q[13]));
    register32 u_x14 (.clk(clk), .en(we_onehot[14]), .d(wdata), .q(q[14]));
    register32 u_x15 (.clk(clk), .en(we_onehot[15]), .d(wdata), .q(q[15]));
    register32 u_x16 (.clk(clk), .en(we_onehot[16]), .d(wdata), .q(q[16]));
    register32 u_x17 (.clk(clk), .en(we_onehot[17]), .d(wdata), .q(q[17]));
    register32 u_x18 (.clk(clk), .en(we_onehot[18]), .d(wdata), .q(q[18]));
    register32 u_x19 (.clk(clk), .en(we_onehot[19]), .d(wdata), .q(q[19]));
    register32 u_x20 (.clk(clk), .en(we_onehot[20]), .d(wdata), .q(q[20]));
    register32 u_x21 (.clk(clk), .en(we_onehot[21]), .d(wdata), .q(q[21]));
    register32 u_x22 (.clk(clk), .en(we_onehot[22]), .d(wdata), .q(q[22]));
    register32 u_x23 (.clk(clk), .en(we_onehot[23]), .d(wdata), .q(q[23]));
    register32 u_x24 (.clk(clk), .en(we_onehot[24]), .d(wdata), .q(q[24]));
    register32 u_x25 (.clk(clk), .en(we_onehot[25]), .d(wdata), .q(q[25]));
    register32 u_x26 (.clk(clk), .en(we_onehot[26]), .d(wdata), .q(q[26]));
    register32 u_x27 (.clk(clk), .en(we_onehot[27]), .d(wdata), .q(q[27]));
    register32 u_x28 (.clk(clk), .en(we_onehot[28]), .d(wdata), .q(q[28]));
    register32 u_x29 (.clk(clk), .en(we_onehot[29]), .d(wdata), .q(q[29]));
    register32 u_x30 (.clk(clk), .en(we_onehot[30]), .d(wdata), .q(q[30]));
    register32 u_x31 (.clk(clk), .en(we_onehot[31]), .d(wdata), .q(q[31]));

    // Part 3: two read ports
    mux32 u_rd1 (.in(q), .sel(rs1), .out(rdata1));
    mux32 u_rd2 (.in(q), .sel(rs2), .out(rdata2));
endmodule