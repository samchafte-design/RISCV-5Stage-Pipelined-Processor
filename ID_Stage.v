module InstructionDecode (
    input clk,
    input rst,
    input stall,
    input [31:0] instr,
    input [31:0] pc,
    input RegWrite_WB,
    input [4:0] Rd_WB,
    input [31:0] WriteData_WB,

    output [31:0] read_data1,
    output [31:0] read_data2,
    output [31:0] imm_out,
    output RegWrite,
    output MemRead,
    output MemWrite,
    output MemToReg,
    output ALUSrc,
    output Branch,
    output is_jalr,
    output is_jump,
    output [1:0] ALUOp
);

    ControlUnit u_control (
        .func3(instr[14:12]),
        .opcode(instr[6:0]),
        .RegWrite(RegWrite),
        .MemRead(MemRead),
        .MemWrite(MemWrite),
        .MemToReg(MemToReg),
        .ALUSrc(ALUSrc),
        .Branch(Branch),
        .is_jalr(is_jalr),
        .is_jump(is_jump),
        .ALUOp(ALUOp)
    );

    ImmGen u_immgen (
        .instr(instr),
        .imm_out(imm_out)
    );

    Register_File u_regfile (
        .clk(clk),
        .rst(rst),
        .RegWrite(RegWrite_WB),
        .Rs1(instr[19:15]),
        .Rs2(instr[24:20]),
        .Rd(Rd_WB),
        .WriteData(WriteData_WB),
        .Read_data1(read_data1),
        .Read_data2(read_data2)
    );

endmodule
