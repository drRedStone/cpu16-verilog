module cpu #(
    parameter depth = 16,
    parameter mem_addr_width = 8,
    parameter reg_addr_width = 4)(
    
    output reg [depth-1:0] display,

    input rst, clk, run, inst_we,
    input [depth-1:0] inst_inp,
    input [mem_addr_width-1:0] inst_waddr);

    
    wire [depth-1:0] inst, out1, out2, res, dout, a, b, inp, din;
    wire [mem_addr_width-1:0] pc_pp, M_wadr, M_radr, pc_from_brain;
    wire [reg_addr_width-1:0] RF_radr1, RF_radr2, RF_wadr;
    wire [2:0] op;
    wire [3:0] cnzv, fr, we;
    
    reg [mem_addr_width-1:0] pc;
    reg [3:0] fr_reg;
    wire [depth-1:0] display_brain;
    assign pc_pp = pc+8'b1;
    
    
    
    // instruction mem
    mem inst_mem (
        .dout(inst),
        .din(inst_inp),
        .waddr(inst_waddr),
        .raddr(pc),
        .we(inst_we & !run),
        .clk(clk)
    );

    // data mem
    mem data_mem (
        .dout(dout),
        .din(din),
        .waddr(M_wadr),
        .raddr(M_radr),
        .we(we[1] & run & !rst),
        .clk(clk)
    );
    // alu
    alu sex_alu (
        .op(op),
        .a(a),
        .b(b),
        .cin(1'b0),

        .res(res),
        .c(cnzv[2]),
        .n(cnzv[1]),
        .z(cnzv[0]),
        .v(cnzv[3])
    );

    // reg file
    reg_file sex_reg_file (
        .out1(out1),
        .out2(out2),
        .inp1(inp),
        .radr1(RF_radr1),
        .radr2(RF_radr2),
        .waddr(RF_wadr),
        .we(we[2] & run & !rst),
        .clk(clk)
    );

    // brain
    brain sex_brain(
        .inst(inst),
        .out1(out1),
        .out2(out2),
        .res(res),
        .dout(dout),
        .pc_pp(pc_pp),
        .cnzv(cnzv),
        .flags_prev(fr_reg),
        .a(a),
        .b(b),
        .inp(inp),
        .din(din),
        .M_wadr(M_wadr),
        .M_radr(M_radr),
        .pc(pc_from_brain),
        .RF_radr1(RF_radr1),
        .RF_radr2(RF_radr2),
        .RF_wadr(RF_wadr),
        .op(op),
        .fr(fr),
        .we(we),
        .display_brain(display_brain)
    );

    always @(posedge clk) begin
        if (rst) begin
            pc <= 0;
            fr_reg <= 0;
            display <= 0;
        end
        else if (run) begin 
            pc <= pc_from_brain;
            if (we[0]) begin
                fr_reg <= fr;
            end
            if (we[3]) begin
                display <= display_brain;
            end
        end
    end
endmodule



