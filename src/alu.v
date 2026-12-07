module alu #(
    parameter depth=16)(
    input [2:0] op,
    input [depth-1:0] a,
    input [depth-1:0] b,
    input cin,
    
    output [depth-1:0] res,
    output c, n, z, v);
    
    assign {c, res} =
                        (op == 3'b000)? a + b + cin:
                        (op == 3'b001)? a - b - cin:
                        (op == 3'b010)? {a, 1'b0}:
                        (op == 3'b011)? {a[0], 1'b0, a[depth-1:1]}:
                        (op == 3'b100)? {1'b0, a | b}:
                        (op == 3'b101)? {1'b0, a & b}:
                        (op == 3'b110)? {1'b0, a ^ b}: {1'b0, ~a};
    assign n = res[depth-1];
    assign z = ~(|res);
    assign v = (op[0]) ? ( a[depth-1]!=b[depth-1] & res[depth-1]!=a[depth-1]):
                         ( a[depth-1]==b[depth-1] & res[depth-1]!=a[depth-1]);

endmodule
