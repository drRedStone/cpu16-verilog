`timescale 1ns / 1ns

module test_alu;
    localparam DEPTH = 8;
    
    reg [2:0] op;
    reg [DEPTH-1:0] a;
    reg [DEPTH-1:0] b;
    reg cin;
    
    wire [DEPTH-1:0] res;
    wire cout;
    wire n;
    wire z;
    
    alu #(.depth(DEPTH)) dut (
        .op(op), .a(a), .b(b), .cin(cin),
        .res(res), .cout(cout), .n(n), .z(z)
    );
    
    initial begin
        $dumpfile("alu_wave.vcd");
        $dumpvars(0, test_alu);
        
        op = 3'b000; a = 0; b = 0; cin = 0;
        #10;

        // ADD
        op = 3'b000; a = 8'd5; b = 8'd3; #10; 
        op = 3'b000; a = 8'd255; b = 8'd1; #10; // cout=1, z=1
        op = 3'b000; a = 8'd128; b = 8'd128; #10; // cout=1, z=1

        // SUB
        op = 3'b001; a = 8'd10; b = 8'd3; #10; 
        op = 3'b001; a = 8'd5; b = 8'd5; #10; // z=1
        op = 3'b001; a = 8'd0; b = 8'd1; #10; // n=1

        // SHL
        op = 3'b010; a = 8'b10000000; #10; // cout=1, res=0, z=1
        op = 3'b010; a = 8'b01000000; #10; // n=1

        // SHR
        op = 3'b011; a = 8'b00000001; #10; // cout=1, res=0, z=1
        op = 3'b011; a = 8'b10000000; #10; 

        // OR
        op = 3'b100; a = 8'hF0; b = 8'h0F; #10; 
        op = 3'b100; a = 8'h00; b = 8'h00; #10; // z=1

        // AND
        op = 3'b101; a = 8'hFF; b = 8'hFF; #10; 
        op = 3'b101; a = 8'hF0; b = 8'h0F; #10; // z=1

        // XOR
        op = 3'b110; a = 8'hFF; b = 8'hFF; #10; // z=1
        op = 3'b110; a = 8'hF0; b = 8'h0F; #10; 

        // NOT
        op = 3'b111; a = 8'h00; #10; 
        op = 3'b111; a = 8'hFF; #10; // z=1
        
        $finish;
    end
endmodule
