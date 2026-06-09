module EX_Stage(
    input  [31:0] read_data1,
    input  [31:0] read_data2,
    input  [31:0] imm,

    input         ALUSrc,
    input  [1:0]  ALUOp,
    input  [2:0]  funct3,
    input  [6:0]  funct7,

    output [31:0] alu_result
);

    reg  [31:0] alu_in2;
    wire [3:0]  alu_ctrl;

    // ALU Control
    ALU_Control alu_control_unit(
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .alu_ctrl(alu_ctrl)
    );

    // ALU
    ALU alu_unit(
        .read_data1(read_data1),
        .alu_in2(alu_in2),
        .alu_ctrl(alu_ctrl),
        .alu_result(alu_result)
    );

    // ALUSrc MUX
    always @(*) begin
        if (ALUSrc)
            alu_in2 = imm;
        else
            alu_in2 = read_data2;
    end

endmodule