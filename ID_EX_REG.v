module ID_EX_REG(
    input  wire        clk,
    input  wire        rst,
    input  wire        flush,

    input  wire [31:0] pc_in,
    input  wire [31:0] pc4_in,
    input  wire [31:0] read_data1_in,
    input  wire [31:0] read_data2_in,
    input  wire [31:0] imm_in,
    input  wire [4:0]  rd_in,
    input  wire [4:0]  rs1_in,
    input  wire [4:0]  rs2_in,
    input  wire [2:0]  funct3_in,
    input  wire [6:0]  funct7_in,
    input  wire        predicted_taken_in,
    input  wire [31:0] predicted_target_in,

    input  wire        RegWrite_in,
    input  wire        MemRead_in,
    input  wire        MemWrite_in,
    input  wire        MemToReg_in,
    input  wire        ALUSrc_in,
    input  wire        Branch_in,
    input  wire        is_jalr_in,
    input  wire        is_jump_in,
    input  wire [1:0]  ALUOp_in,

    output reg  [31:0] pc_out,
    output reg  [31:0] pc4_out,
    output reg  [31:0] read_data1_out,
    output reg  [31:0] read_data2_out,
    output reg  [31:0] imm_out,
    output reg  [4:0]  rd_out,
    output reg  [4:0]  rs1_out,
    output reg  [4:0]  rs2_out,
    output reg  [2:0]  funct3_out,
    output reg  [6:0]  funct7_out,
    output reg         predicted_taken_out,
    output reg  [31:0] predicted_target_out,

    output reg         RegWrite_out,
    output reg         MemRead_out,
    output reg         MemWrite_out,
    output reg         MemToReg_out,
    output reg         ALUSrc_out,
    output reg         Branch_out,
    output reg         is_jalr_out,
    output reg         is_jump_out,
    output reg  [1:0]  ALUOp_out
);

    always @(posedge clk or posedge rst) begin
        if (rst || flush) begin
            pc_out               <= 32'b0;
            pc4_out              <= 32'b0;
            read_data1_out       <= 32'b0;
            read_data2_out       <= 32'b0;
            imm_out              <= 32'b0;
            rd_out               <= 5'b0;
            rs1_out              <= 5'b0;
            rs2_out              <= 5'b0;
            funct3_out           <= 3'b0;
            funct7_out           <= 7'b0;
            predicted_taken_out  <= 1'b0;
            predicted_target_out <= 32'b0;

            RegWrite_out         <= 1'b0;
            MemRead_out          <= 1'b0;
            MemWrite_out         <= 1'b0;
            MemToReg_out         <= 1'b0;
            ALUSrc_out           <= 1'b0;
            Branch_out           <= 1'b0;
            is_jalr_out          <= 1'b0;
            is_jump_out          <= 1'b0;
            ALUOp_out            <= 2'b00;
        end else begin
            pc_out               <= pc_in;
            pc4_out              <= pc4_in;
            read_data1_out       <= read_data1_in;
            read_data2_out       <= read_data2_in;
            imm_out              <= imm_in;
            rd_out               <= rd_in;
            rs1_out              <= rs1_in;
            rs2_out              <= rs2_in;
            funct3_out           <= funct3_in;
            funct7_out           <= funct7_in;
            predicted_taken_out  <= predicted_taken_in;
            predicted_target_out <= predicted_target_in;

            RegWrite_out         <= RegWrite_in;
            MemRead_out          <= MemRead_in;
            MemWrite_out         <= MemWrite_in;
            MemToReg_out         <= MemToReg_in;
            ALUSrc_out           <= ALUSrc_in;
            Branch_out           <= Branch_in;
            is_jalr_out          <= is_jalr_in;
            is_jump_out          <= is_jump_in;
            ALUOp_out            <= ALUOp_in;
        end
    end
endmodule
