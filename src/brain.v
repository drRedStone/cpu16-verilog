module compare(
    input [3:0] flgs_prev, con,
    output eq);
    
    wire c, n, z, v;
    assign {v, c, n, z} = flgs_prev;
    wire [11:0] arr;

    assign arr[0] = 1'b0;
    assign arr[1] = 1'b1;
    assign arr[2] = c;
    assign arr[3] = c | z;
    assign arr[4] = !c & !z;
    assign arr[5] = !c;
    assign arr[6] = n^v;
    assign arr[7] = (n^v) | z;
    assign arr[8] = !(n^v) & !z;
    assign arr[9] = !(n^v);
    assign arr[10] = z;
    assign arr[11] = !z;

    assign eq = arr[con];
endmodule



module brain #(
    parameter depth = 16,
    parameter RF_addr_width = 4,
    parameter M_addr_width = 8)(
    
    input [depth-1:0] inst, out1, out2, res, dout, //16bit
    input [M_addr_width-1:0] pc_pp,                //8bit
    input [3:0] cnzv, flags_prev,                   //flags

    output [depth-1:0] a, b, din, display_brain,    //16bit
    output reg [depth-1:0] inp,
    output [M_addr_width-1:0] M_wadr, M_radr,               //8bit
    output reg [M_addr_width-1:0] pc,
    output [RF_addr_width-1:0] RF_radr2,                    //4bit
    output reg  [RF_addr_width-1:0] RF_radr1, RF_wadr,
    output [2:0] op, // we = {RF_we, M_we, FR_we}
    output reg [3:0] we,
    output [3:0] fr);
    

    
    wire [3:0] inst1, inst2, inst3, inst4;
    assign {inst1, inst2, inst3, inst4} = inst;
    assign op = inst1[2:0];
    assign a = out1;
    assign b = out2;
    assign RF_radr2 = inst4;
    assign din = out1;
    assign M_wadr = out2[7:0];
    assign M_radr = out2[7:0];
    assign fr = cnzv;
    assign display_brain = out2;
   
    wire eq;
    compare com(
        .con(inst2),
        .flgs_prev(flags_prev),
        .eq(eq));
    always @(*) begin
        
        if (inst1[3] == 0) begin
            inp = res;
            RF_radr1 = inst3;
            RF_wadr = inst2;
            pc = pc_pp;

            we = 4'b0101;
        end
        
        else if (inst1[2] == 0) begin
            inp = {6'b000000, inst[9:0]};
            RF_radr1 = 4'b0;
            RF_wadr =  inst[13:10];
            pc = pc_pp;

            we = 4'b0100;
        end
        
        else if (inst1[1] == 0) begin
            if (inst1[0] == 0) begin
                inp = dout; 
                RF_radr1 =  4'b0;
                RF_wadr = inst2;
                pc = pc_pp;

                we = 4'b0100;
            end

            else begin
                inp = 16'b0;
                RF_radr1 = inst2;
                RF_wadr = 4'b0;
                pc = pc_pp;

                we = 4'b0010;
            end
        end


        else if (inst1[0] == 0) begin
            inp = 16'b0;
            RF_radr1 =  4'b0;
            RF_wadr =  4'b0;
            pc = (eq) ? out2[7:0] : pc_pp;

            we = 4'b0000;
        end
        
        else begin
            inp = 16'b0;
            RF_radr1 =  4'b0;
            RF_wadr =  4'b0; 
            pc = pc_pp;
            
            we = 4'b1000;
       end

    end
endmodule
