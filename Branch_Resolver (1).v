module BranchResolver(rs1, rs2, funct3, Branch, is_jump, taken);
    input wire [31:0] rs1, rs2;
    input wire [2:0] funct3;
    input wire Branch, is_jump;
    output reg taken;

    always @(*) begin
        if (is_jump) begin
            taken = 1'b1; // Unconditional: Always jump
        end else if (Branch) begin
            case(funct3)
                3'b001: taken = (rs1 != rs2); // BNE
                3'b110: taken = ($signed(rs1) >= $signed(rs2)); // BGE
                default: taken = 1'b0;
            endcase
        end else begin
            taken = 1'b0; // Neither jump nor branch
        end
    end
endmodule