module mem #(
    parameter addr_width = 8,
    parameter depth = 16)(

    output [depth-1:0] dout,
    
    input [depth-1:0] din,
    input [addr_width-1:0] waddr, raddr,

    input we, clk);

    reg [depth-1:0] M [2**addr_width -1:0];

    initial begin
        for (int i=0; i<2**addr_width; i++) begin
            M[i] = 0;
        end
    end
    assign dout = M[raddr];

    always @(posedge clk) begin
        if (we) begin
            M[waddr] <= din;
        end
    end

endmodule
