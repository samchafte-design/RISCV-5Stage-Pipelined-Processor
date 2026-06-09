module ControlUnit (
    input [2:0] func3,
    input [6:0] opcode,
    output reg RegWrite, 
    output reg MemRead,
    output reg MemWrite,
    output reg MemToReg,
    output reg ALUSrc,
    output reg Branch,
    output reg is_jalr,
    output reg is_jump, 
    output reg [1:0] ALUOp
);

    always @(*) begin
        // Default values to avoid latches
        RegWrite = 1'b0;
        MemRead  = 1'b0;
        MemWrite = 1'b0;
        MemToReg = 1'b0;
        ALUSrc   = 1'b0;
        Branch   = 1'b0;
        is_jalr  = 1'b0;
        is_jump  = 1'b0;
        ALUOp    = 2'b00;


        // R-type 
        if (opcode == 7'b0110100) begin
            RegWrite = 1'b1;
            ALUOp    = 2'b10;
        end
        
        // Load / I-type (Collision solved here)
        else if (opcode == 7'b0010100) begin
            if (func3 == 3'b011) begin // This is LOAD
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                MemToReg = 1'b1;
                MemRead  = 1'b1;
            end else begin // This is I-type (e.g., ADDIW)
                RegWrite = 1'b1;
                ALUSrc   = 1'b1;
                ALUOp    = 2'b00;
            end
        end

        // Store 
        else if (opcode == 7'b0100100) begin
            ALUSrc   = 1'b1;
            MemWrite = 1'b1;
        end

        // Branch 
        else if (opcode == 7'b1100100) begin
            Branch   = 1'b1;
            ALUOp    = 2'b01;
        end

        // JAL (Hex 70)
        else if (opcode == 7'b1110000) begin 
            RegWrite = 1'b1; 
            is_jump  = 1'b1; 
        end

        // JALR (Hex 68)
        else if (opcode == 7'b1101000) begin 
            RegWrite = 1'b1; 
            is_jalr  = 1'b1; 
            is_jump  = 1'b1; 
        end
        
  
    end
endmodule