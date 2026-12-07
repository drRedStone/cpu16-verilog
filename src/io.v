module io #(
    parameter depth = 16,
    parameter mem_addr_width = 8)(
	
	output run, inst_we,
    output reg tm_clk, stb,
	output [mem_addr_width-1:0] inst_waddr,
	output [depth-1:0] inst_inp,

	inout wire dio,

	input clk, rst,
	input [depth-1:0] display);

    wire [7:0] num;
    assign num = 8'h42;
    assign dio = num[c[2:0]];
    reg [3:0] c;

    always @(posedge clk) begin
        if (rst) begin
            c<=4'b0;
            tm_clk <= 1'b0;
            stb <= 1'b1;
        end
        else if (stb && !c[3]) begin
            stb <= 1'b0;
        end
        else if (!c[3]) begin
            if (tm_clk) begin
                tm_clk <= 1'b0;
                c <= c+1;
            end
            else begin
                tm_clk <= 1'b1;
            end
        end

        else begin
            stb <=1'b1;
        end
    end
endmodule
