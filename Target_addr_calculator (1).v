module TargetCalculator(pc, rs1, imm, is_jalr, target);
    input wire [31:0] pc, rs1, imm;
    input wire is_jalr; // 1 for JALR, 0 for JAL/Branches
    output reg [31:0] target;

    always @(*) begin
        if (is_jalr) 
            target = rs1 + imm; // Base + Offset (JALR)
        else 
            target = pc + imm;  // PC + Offset (JAL, BNE, BGE)
    end
endmodule