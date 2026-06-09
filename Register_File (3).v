module Register_File(clk, rst, RegWrite, Rs1, Rs2, Rd, WriteData, Read_data1, Read_data2);
input clk, rst, RegWrite;
input [4:0] Rs1, Rs2, Rd; // the Rd here is the Write register, which we take its value from the write back stage and it is differet from the Rd when is inputted into the ID stage through the IF stage.
input [31:0] WriteData;
output [31:0] Read_data1, Read_data2;

reg [31:0] Registers [31:0]; // 32 registers, each 32-bit wide

integer i;

initial begin
    for (i = 0; i < 32; i = i + 1)
        Registers[i] = 32'd0;
end

always @(posedge clk or posedge rst) begin 

    if (rst) begin
        for (i = 0; i < 32; i = i + 1)
            Registers[i] <= 32'd0;
    end

    else if(RegWrite && Rd != 5'd0) begin 
        Registers[Rd] <= WriteData;
    end 
    //  On clock edge, if writing is enabled and the register is not x0, update that register with new data.
end

assign Read_data1 = Registers[Rs1];
assign Read_data2 = Registers[Rs2];

endmodule