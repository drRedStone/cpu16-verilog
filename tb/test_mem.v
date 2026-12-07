`timescale 1ns/1ns

module test_mem;
    parameter AW = 8;
    parameter DW = 16;

    reg clk, we;
    reg [AW-1:0] waddr, raddr;
    reg [DW-1:0] din;
    wire [DW-1:0] dout;

    mem #(.addr_width(AW), .depth(DW)) u_mem (
        .clk(clk), .we(we),
        .waddr(waddr), .raddr(raddr),
        .din(din), .dout(dout)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("sim/test_mem.vcd");
        $dumpvars(0, test_mem);
        
        clk = 0; we = 0; waddr = 0; raddr = 0; din = 0;
        #12;

        // 1. Запись в addr 5
        waddr = 8'd5; din = 16'hABCD; we = 1;
        @(posedge clk); #1;
        we = 0;
        $display("[1] write ABCD -> addr5, we=0");

        // 2. Чтение addr 5 — проверка async
        raddr = 8'd5;
        #1;
        $display("[2] raddr=5, dout=%h  (async: ABCD, sync: 0000)", dout);
        @(posedge clk); #1;
        $display("[2] after clk, dout=%h  (expect ABCD)", dout);

        // 3. Чтение неинициализированного addr 10
        raddr = 8'd10;
        #1;
        $display("[3] raddr=10, dout=%h  (expect 0000)", dout);

        // 4. we=0 не пишет
        waddr = 8'd5; din = 16'hFFFF; we = 0;
        @(posedge clk);
        raddr = 8'd5; #1;
        $display("[4] after we=0 write attempt, dout=%h  (expect ABCD)", dout);

        // 5. Перезапись
        waddr = 8'd5; din = 16'h1234; we = 1;
        @(posedge clk); #1;
        we = 0;
        raddr = 8'd5; #1;
        $display("[5] after overwrite, dout=%h  (expect 1234)", dout);

        // 6. Граница: addr 255 (последний)
        waddr = 8'd255; din = 16'hDEAD; we = 1;
        @(posedge clk); #1;
        we = 0;
        raddr = 8'd255; #1;
        $display("[6] addr255, dout=%h  (expect DEAD)", dout);

        // 7. Граница: addr 0
        waddr = 8'd0; din = 16'hBEEF; we = 1;
        @(posedge clk); #1;
        we = 0;
        raddr = 8'd0; #1;
        $display("[7] addr0, dout=%h  (expect BEEF)", dout);

        $finish;
    end
endmodule
