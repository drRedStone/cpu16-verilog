`timescale 1ns / 1ns

module test_reg_file;
    parameter WADR = 4;
    parameter DEPTH = 16;

    reg clk, we;
    reg [WADR-1 :0] Wad1, Rad1, Rad2;
    reg [DEPTH-1:0] Inp1;
    wire [DEPTH-1:0] Out1, Out2;

    reg_file #(
        .wadr(WADR),
        .depth(DEPTH)
    ) dut (
        .Rad1(Rad1),
        .Rad2(Rad2),
        .Wad1(Wad1),
        .Out1(Out1),
        .Out2(Out2),
        .Inp1(Inp1), 
        .we(we),
        .clk(clk));

    initial clk = 0;
    always #5 clk = ~clk;


    initial begin
        $dumpfile("reg.vcd");
        $dumpvars(0, test_reg_file);

        we = 0; Rad1 = 0; Rad2 = 0; Wad1 = 0; Inp1 = 0;
        #10;

        // Тест 1: Пишем 0xBEEF в регистр 2
        we = 1; Wad1 = 4'd2; Inp1 = 16'hBEEF;
        #10; 
        we = 0;
        
        // Тест 2: Читаем из регистра 2 через оба порта
        Rad1 = 4'd2;
        Rad2 = 4'd2;
        #10;
        
        // Тест 3: Пытаемся записать в 0 (должно игнорироваться)
        we = 1; Wad1 = 4'd0; Inp1 = 16'hFFFF;
        #10; 
        we = 0; 
        
        // Проверяем, что в 0 все еще 0
        Rad1 = 4'd0;
        #10;
        
		$display("TecT 3aBepweH");
		$finish;
	end
endmodule
