`timescale 1ns / 1ps

module tb_ID_Stage_Full;
    reg clk, rst;
    reg [31:0] instr, pc;
    reg RegWrite_WB;
    reg [4:0] Rd_WB;
    reg [31:0] WriteData_WB;

    wire branch_taken;
    wire [31:0] branch_target, read_data1, read_data2, imm_out;
    wire RegWrite, MemRead, MemWrite, MemToReg, ALUSrc, Branch, is_jalr, is_jump;
    wire [1:0] ALUOp;

    InstructionDecode uut (
        .clk(clk), .rst(rst), .instr(instr), .pc(pc),
        .RegWrite_WB(RegWrite_WB), .Rd_WB(Rd_WB), .WriteData_WB(WriteData_WB),
        .branch_taken(branch_taken), .branch_target(branch_target),
        .read_data1(read_data1), .read_data2(read_data2), .imm_out(imm_out),
        .RegWrite(RegWrite), .MemRead(MemRead), .MemWrite(MemWrite),
        .MemToReg(MemToReg), .ALUSrc(ALUSrc), .Branch(Branch), 
        .is_jalr(is_jalr), .is_jump(is_jump), .ALUOp(ALUOp)
    );

    always #5 clk = ~clk;

    // Helper Tasks with built-in printing
    task build_R_type(input [6:0] op, input [2:0] f3, input [6:0] f7, input [4:0] rs1, input [4:0] rs2, input [4:0] rd, input [50:0] name);
        begin
            $display("\n--- Testing Instruction: %s ---", name);
            instr = {f7, rs2, rs1, f3, rd, op};
        end
    endtask

    task build_I_type(input [6:0] op, input [2:0] f3, input [4:0] rs1, input [4:0] rd, input [11:0] imm, input [50:0] name);
        begin
            $display("\n--- Testing Instruction: %s ---", name);
            instr = {imm, rs1, f3, rd, op};
        end
    endtask

    task build_S_type(input [6:0] op, input [2:0] f3, input [4:0] rs1, input [4:0] rs2, input [11:0] imm, input [50:0] name);
        begin
            $display("\n--- Testing Instruction: %s ---", name);
            instr = {imm[11:5], rs2, rs1, f3, imm[4:0], op};
        end
    endtask

    task build_SB_type(input [6:0] op, input [2:0] f3, input [4:0] rs1, input [4:0] rs2, input [11:0] imm, input [50:0] name);
        begin
            $display("\n--- Testing Instruction: %s ---", name);
            instr = {imm[12], imm[10:5], rs2, rs1, f3, imm[4:1], imm[11], op};
        end
    endtask

    task build_UJ_type(input [6:0] op, input [4:0] rd, input [19:0] imm, input [50:0] name);
        begin
            $display("\n--- Testing Instruction: %s ---", name);
            instr = {imm[19], imm[8:0], imm[9], imm[18:11], rd, op};
        end
    endtask

initial begin
        $dumpfile("ID_Stage.vcd"); 
        $dumpvars(0, tb_ID_Stage_Full);

        clk = 0; rst = 1; instr = 0; pc = 0;
        RegWrite_WB = 0; Rd_WB = 0; WriteData_WB = 0;
        #15 rst = 0; pc = 32'd100;

        // Setup: Load x1=10, x2=20 (Pre-loading for branch logic)
        #10 RegWrite_WB = 1; Rd_WB = 1; WriteData_WB = 10;
        #10 RegWrite_WB = 1; Rd_WB = 2; WriteData_WB = 20;
        #10 RegWrite_WB = 0;

        // Run Tests
        #10 build_R_type(7'h34, 3'h1, 7'h10, 1, 2, 3, "ADDW");
        #10 build_I_type(7'h14, 3'h1, 1, 3, 12'd5, "ADDIW");
        #10 build_I_type(7'h14, 3'h3, 1, 4, 12'd8, "LW");
        #10 build_S_type(7'h24, 3'h3, 1, 2, 12'd12, "SW");
        #10 build_SB_type(7'h64, 3'h2, 1, 2, 12'd4, "BNE");
        #10 build_SB_type(7'h64, 3'h6, 1, 2, 12'd4, "BGE");
        #10 build_UJ_type(7'h70, 5, 20'd100, "JAL");
        #10 build_I_type(7'h68, 3'h1, 1, 5, 12'd2, "JALR");
        
        #20 $finish;
    end

   initial begin
        $monitor("Outputs -> RegW=%b | MemR=%b | MemW=%b | ToReg=%b | ALUSrc=%b | Br=%b | JALR=%b | Jmp=%b | ALUOp=%b | BrTaken=%b |", RegWrite, MemRead, MemWrite, MemToReg, ALUSrc, Branch, is_jalr, is_jump, ALUOp, branch_taken);
    end
endmodule