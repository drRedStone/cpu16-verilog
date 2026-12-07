module reg_file #(
    parameter addr_width = 4,
    parameter depth = 16)(

    output [depth-1:0] out1, out2,
    
    input  [depth-1:0] inp1,
    input  [addr_width-1:0] radr1, radr2, waddr,
    
    input we,
    input clk);
 
    reg [depth-1:0] R [2**addr_width-1:0];
    
    initial begin
        for (int i = 0; i<2**addr_width; i++) begin
            R[i] = 0;
        end
    end
    
    always @(posedge clk) begin
        if (we & waddr!=0) begin
            R[waddr] <= inp1;
        end
    end

    assign out1 = R[radr1];
    assign out2 = R[radr2];

endmodule
