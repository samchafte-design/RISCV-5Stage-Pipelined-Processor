module Processor (
    input clk,
    input rst,

    output [31:0] if_id_pc4Wire,
    output [31:0] if_id_instrWire,
    output [31:0] if_id_pc4Wire_OUT,
    output [31:0] if_id_instrWire_OUT,
    output [31:0] ALUEXOUTBUFFER,
    output memreadout,
    output memwriteout,
    output [31:0] writedataout,
    output [31:0] memout,
    output MemToReg_MEM,
    output RegWrite_MEM,
    output [31:0] memdatain,
    output MemToReg_MEMout,
    output RegWrite_MEMout,
    output [4:0] rd_out,
    output [31:0] ALUreslutout,
    output hazard_stall,
    output if_id_write,
    output pc_write
);

// ---------------- IF / branch prediction wires ----------------
wire [31:0] fetch_pc;
wire predicted_taken_IF;
wire [31:0] predicted_target_IF;

wire [31:0] if_id_pcWire_OUT;
wire predicted_taken_ID;
wire [31:0] predicted_target_ID;

wire mispredict_ID;
wire [31:0] correct_pc_ID;
wire pc_stall_final;

// If there is a normal load-use stall, freeze PC.
// If there is a branch redirect, redirect wins over the stall.
assign pc_stall_final = hazard_stall && !mispredict_ID;

// ---------------- ID stage wires ----------------
wire [31:0] read_data1_ID;
wire [31:0] read_data2_ID;
wire [31:0] imm_ID;
wire RegWrite_ID;
wire MemRead_ID;
wire MemWrite_ID;
wire MemToReg_ID;
wire ALUSrc_ID;
wire Branch_ID;
wire is_jalr_ID;
wire is_jump_ID;
wire [1:0] ALUOp_ID;

wire [4:0] rs1_ID;
wire [4:0] rs2_ID;
assign rs1_ID = if_id_instrWire_OUT[19:15];
assign rs2_ID = if_id_instrWire_OUT[24:20];

// ---------------- ID forwarding wires for branch resolver ----------------
wire [31:0] branch_rs1_ID;
wire [31:0] branch_rs2_ID;
wire [31:0] mem_forward_value;

// ---------------- ID/EX wires ----------------
wire [31:0] pc_EX;
wire [31:0] pc4_EX;
wire [31:0] read_data1_EX;
wire [31:0] read_data2_EX;
wire [31:0] imm_EX;
wire [4:0] rd_EX;
wire [4:0] rs1_EX;
wire [4:0] rs2_EX;
wire [2:0] funct3_EX;
wire [6:0] funct7_EX;
wire predicted_taken_EX_unused;
wire [31:0] predicted_target_EX_unused;
wire RegWrite_EX;
wire MemRead_EX;
wire MemWrite_EX;
wire MemToReg_EX;
wire ALUSrc_EX;
wire Branch_EX;
wire is_jalr_EX;
wire is_jump_EX;
wire [1:0] ALUOp_EX;

// ---------------- EX/MEM and WB wires ----------------
wire [31:0] alu_result_EX;
wire [4:0] rd_MEM;
wire [31:0] ReadData_WB;
wire [31:0] ALUResult_WB;
wire [31:0] WriteData_WB;
wire RegWrite_WB;
wire MemToReg_WB;
wire [4:0] Rd_WB;

assign memdatain = memout;
assign MemToReg_MEMout = MemToReg_WB;
assign RegWrite_MEMout = RegWrite_WB;
assign rd_out = Rd_WB;
assign ALUreslutout = ALUResult_WB;

// ---------------- EX-stage forwarding wires for normal ALU operations ----------------
wire [1:0] forwardA, forwardB;
wire [31:0] alu_fwd_A, alu_fwd_B;

assign alu_fwd_A = (forwardA == 2'b10) ? ALUEXOUTBUFFER :
                   (forwardA == 2'b01) ? WriteData_WB    :
                 read_data1_EX;

assign alu_fwd_B = (forwardB == 2'b10) ? ALUEXOUTBUFFER :
                   (forwardB == 2'b01) ? WriteData_WB    :
                   read_data2_EX;

// ---------------- Branch predictor ----------------
BranchPredictor BP (
    .clk(clk),
    .rst(rst),
    .fetch_pc(fetch_pc),
    .predicted_taken(predicted_taken_IF),
    .predicted_target(predicted_target_IF),

    .update((Branch_ID || is_jump_ID) && !hazard_stall),
    .update_pc(if_id_pcWire_OUT),
    .actual_taken(actual_taken_ID),
    .actual_target(actual_target_ID)
);

// ---------------- Hazard unit: load-use only ----------------
HazardDetectionUnit HDU (
    .id_rs1(rs1_ID),
    .id_rs2(rs2_ID),
    .ex_rd(rd_EX),
    .ex_memread(MemRead_EX),
    .pc_write(pc_write),
    .if_id_write(if_id_write),
    .stall(hazard_stall)
);

// ---------------- IF stage ----------------
IF_Stage IF_STAGE (
    .clk(clk),
    .rst(rst),
    .pc_stall(pc_stall_final),
    .redirect(mispredict_ID),
    .redirect_pc(correct_pc_ID),
    .predicted_taken(predicted_taken_IF),
    .predicted_target(predicted_target_IF),
    .fetch_pc(fetch_pc),
    .if_id_pc4(if_id_pc4Wire),
    .if_id_instr(if_id_instrWire)
);

// ---------------- IF/ID register ----------------
IF_ID IF_ID_BUFFER (
    .clk(clk),
    .rst(rst),
    .write_enable(if_id_write || mispredict_ID),
    .flush(mispredict_ID),
    .pc_in(fetch_pc),
    .pc_plus4_in(if_id_pc4Wire),
    .instr_in(if_id_instrWire),
    .predicted_taken_in(predicted_taken_IF),
    .predicted_target_in(predicted_target_IF),
    .pc(if_id_pcWire_OUT), 
    .pc_plus4(if_id_pc4Wire_OUT),
    .instr(if_id_instrWire_OUT),
    .predicted_taken(predicted_taken_ID),
    .predicted_target(predicted_target_ID)
);

// ---------------- ID stage ----------------
InstructionDecode ID_STAGE (
    .clk(clk),
    .rst(rst),
    .stall(hazard_stall),
    .instr(if_id_instrWire_OUT),
    .pc(if_id_pcWire_OUT),
    .RegWrite_WB(RegWrite_WB),
    .Rd_WB(Rd_WB),
    .WriteData_WB(WriteData_WB),
    .read_data1(read_data1_ID),
    .read_data2(read_data2_ID),
    .imm_out(imm_ID),
    .RegWrite(RegWrite_ID),
    .MemRead(MemRead_ID),
    .MemWrite(MemWrite_ID),
    .MemToReg(MemToReg_ID),
    .ALUSrc(ALUSrc_ID),
    .Branch(Branch_ID),
    .is_jalr(is_jalr_ID),
    .is_jump(is_jump_ID),
    .ALUOp(ALUOp_ID)
);

// ---------------- ID-stage forwarding for branch/jump resolver ----------------
assign mem_forward_value = (MemToReg_MEM) ? memout : ALUEXOUTBUFFER;
// since it is in decoding stage, fwding can happen from ex, mem or wb stage 
assign branch_rs1_ID = (RegWrite_EX && !MemRead_EX && (rd_EX != 5'b0) && (rd_EX == rs1_ID)) ? alu_result_EX      ://not load, its r type or whatever
                       (RegWrite_MEM &&              (rd_MEM != 5'b0) && (rd_MEM == rs1_ID)) ? mem_forward_value :
                       (RegWrite_WB  &&              (Rd_WB  != 5'b0) && (Rd_WB  == rs1_ID)) ? WriteData_WB      :
                       read_data1_ID;

assign branch_rs2_ID = (RegWrite_EX && !MemRead_EX && (rd_EX != 5'b0) && (rd_EX == rs2_ID)) ? alu_result_EX      :
                       (RegWrite_MEM &&              (rd_MEM != 5'b0) && (rd_MEM == rs2_ID)) ? mem_forward_value :
                       (RegWrite_WB  &&              (Rd_WB  != 5'b0) && (Rd_WB  == rs2_ID)) ? WriteData_WB      :
                       read_data2_ID;

// ---------------- Branch resolving stays in ID stage ----------------
wire actual_taken_ID;
wire [31:0] actual_target_ID;
wire branch_compare_taken_ID;
wire should_check_prediction_ID;

assign branch_compare_taken_ID =
    (if_id_instrWire_OUT[14:12] == 3'b001) ? (branch_rs1_ID != branch_rs2_ID) :
    (if_id_instrWire_OUT[14:12] == 3'b110) ? ($signed(branch_rs1_ID) >= $signed(branch_rs2_ID)) :
                                             1'b0;

assign actual_taken_ID  = is_jump_ID || (Branch_ID && branch_compare_taken_ID);
assign actual_target_ID = is_jalr_ID ? (branch_rs1_ID + imm_ID) : (if_id_pcWire_OUT + imm_ID);

// Also check prediction if predictor wrongly predicted taken for a non-branch
// because the predictor table can alias different PCs.
assign should_check_prediction_ID = !hazard_stall &&
                                    (Branch_ID || is_jump_ID || predicted_taken_ID);

assign mispredict_ID = should_check_prediction_ID &&
                       ((predicted_taken_ID != actual_taken_ID) ||
                        (actual_taken_ID && (predicted_target_ID != actual_target_ID)));

assign correct_pc_ID = actual_taken_ID ? actual_target_ID : if_id_pc4Wire_OUT;

// ---------------- ID/EX register ----------------
ID_EX_REG ID_EX_BUFFER (
    .clk(clk),
    .rst(rst),
    .flush(1'b0),
    .pc_in(if_id_pcWire_OUT),
    .pc4_in(if_id_pc4Wire_OUT),
    .read_data1_in(read_data1_ID),
    .read_data2_in(read_data2_ID),
    .imm_in(imm_ID),
    .rd_in(if_id_instrWire_OUT[11:7]),
    .rs1_in(rs1_ID),
    .rs2_in(rs2_ID),
    .funct3_in(if_id_instrWire_OUT[14:12]),
    .funct7_in(if_id_instrWire_OUT[31:25]),
    .predicted_taken_in(predicted_taken_ID),
    .predicted_target_in(predicted_target_ID),

    // Only load-use hazard creates a bubble here.
    // Branch misprediction does NOT bubble this register, because the branch itself
    // is the correct instruction currently in ID. Only the wrong fetched instruction
    // in IF/ID is flushed.
    .RegWrite_in(hazard_stall ? 1'b0 : RegWrite_ID),
    .MemRead_in (hazard_stall ? 1'b0 : MemRead_ID),
    .MemWrite_in(hazard_stall ? 1'b0 : MemWrite_ID),
    .MemToReg_in(hazard_stall ? 1'b0 : MemToReg_ID),
    .ALUSrc_in  (hazard_stall ? 1'b0 : ALUSrc_ID),
    .Branch_in  (hazard_stall ? 1'b0 : Branch_ID),
    .is_jalr_in (hazard_stall ? 1'b0 : is_jalr_ID),
    .is_jump_in (hazard_stall ? 1'b0 : is_jump_ID),
    .ALUOp_in   (hazard_stall ? 2'b00 : ALUOp_ID),

    .pc_out(pc_EX),
    .pc4_out(pc4_EX),
    .read_data1_out(read_data1_EX),
    .read_data2_out(read_data2_EX),
    .imm_out(imm_EX),
    .rd_out(rd_EX),
    .rs1_out(rs1_EX),
    .rs2_out(rs2_EX),
    .funct3_out(funct3_EX),
    .funct7_out(funct7_EX),
    .predicted_taken_out(predicted_taken_EX_unused),
    .predicted_target_out(predicted_target_EX_unused),
    .RegWrite_out(RegWrite_EX),
    .MemRead_out(MemRead_EX),
    .MemWrite_out(MemWrite_EX),
    .MemToReg_out(MemToReg_EX),
    .ALUSrc_out(ALUSrc_EX),
    .Branch_out(Branch_EX),
    .is_jalr_out(is_jalr_EX),
    .is_jump_out(is_jump_EX),
    .ALUOp_out(ALUOp_EX)
);

// ---------------- Forwarding unit for normal EX-stage ALU operands ----------------
ForwardingUnit FU (
    .ex_rs1(rs1_EX),
    .ex_rs2(rs2_EX),
    .mem_rd(rd_MEM),
    .mem_regwrite(RegWrite_MEM),
    .wb_rd(Rd_WB),
    .wb_regwrite(RegWrite_WB),
    .forwardA(forwardA),
    .forwardB(forwardB)
);

// ---------------- EX stage ----------------
EX_Stage EX_STAGE (
    .read_data1(alu_fwd_A),
    .read_data2(alu_fwd_B),
    .imm(imm_EX),
    .ALUSrc(ALUSrc_EX),
    .ALUOp(ALUOp_EX),
    .funct3(funct3_EX),
    .funct7(funct7_EX),
    .alu_result(alu_result_EX)
);

// ---------------- EX/MEM register ----------------
EX_MEM_REG EX_MEM_BUFFER (
    .clk(clk),
    .rst(rst),
    .alu_result_in(alu_result_EX),
    .write_data_in(alu_fwd_B),
    .rd_in(rd_EX),
    .MemRead_in(MemRead_EX),
    .MemWrite_in(MemWrite_EX),
    .MemToReg_in(MemToReg_EX),
    .RegWrite_in(RegWrite_EX),
    .alu_result_out(ALUEXOUTBUFFER),
    .write_data_out(writedataout),
    .rd_out(rd_MEM),
    .MemRead_out(memreadout),
    .MemWrite_out(memwriteout),
    .MemToReg_out(MemToReg_MEM),
    .RegWrite_out(RegWrite_MEM)
);

// ---------------- MEM stage ----------------
DataMemory DM (
    .clk(clk),
    .rst(rst),
    .memread(memreadout),
    .memwrite(memwriteout),
    .aluEXresult(ALUEXOUTBUFFER),
    .writedata(writedataout),
    .memout(memout)
);

// ---------------- MEM/WB register ----------------
MEM_WB_Register MEM_WB_BUFFER (
    .clk(clk),
    .rst(rst),
    .RegWrite_in(RegWrite_MEM),
    .MemToReg_in(MemToReg_MEM),
    .ALUResult_in(ALUEXOUTBUFFER),
    .ReadData_in(memout),
    .Rd_in(rd_MEM),
    .RegWrite_out(RegWrite_WB),
    .MemToReg_out(MemToReg_WB),
    .ALUResult_out(ALUResult_WB),
    .ReadData_out(ReadData_WB),
    .Rd_out(Rd_WB)
);

// ---------------- WB mux ----------------
WriteBack WB_STAGE (
    .MemToReg(MemToReg_WB),
    .ALUResult(ALUResult_WB),
    .ReadData(ReadData_WB),
    .WriteData(WriteData_WB)
);

endmodule
