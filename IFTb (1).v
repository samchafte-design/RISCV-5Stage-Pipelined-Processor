module tb(); 
    reg clk=0, rst=1;
    wire [31:0] if_id_pc4, if_id_instr;

    IF_Stage test(.clk(clk), .rst(rst), .if_id_pc4(if_id_pc4), .if_id_instr(if_id_instr));

    always #5 clk = ~clk;

    initial begin 
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);

        #12 rst = 0;
        #80 $finish; // Fixed: added $
    end

    always @(posedge clk)
        $display("t=%0t || PC+4=%0d || INSTR=0x%h", $time, if_id_pc4, if_id_instr);

endmodule