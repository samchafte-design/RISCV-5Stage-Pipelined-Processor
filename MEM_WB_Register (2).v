module MEM_WB_Register (
    input clk,
    input rst,
    
    // Inputs from MEM stage
    input RegWrite_in,
    input MemToReg_in,
    input [31:0] ALUResult_in,
    input [31:0] ReadData_in,
    input [4:0] Rd_in,
    
    // Outputs to WB stage
    output reg RegWrite_out,
    output reg MemToReg_out,
    output reg [31:0] ALUResult_out,
    output reg [31:0] ReadData_out,
    output reg [4:0] Rd_out
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            RegWrite_out  <= 1'b0;
            MemToReg_out  <= 1'b0;
            ALUResult_out <= 32'b0;
            ReadData_out  <= 32'b0;
            Rd_out        <= 5'b0;
        end else begin
            RegWrite_out  <= RegWrite_in;
            MemToReg_out  <= MemToReg_in;
            ALUResult_out <= ALUResult_in;
            ReadData_out  <= ReadData_in;
            Rd_out        <= Rd_in;
        end
    end
endmodule