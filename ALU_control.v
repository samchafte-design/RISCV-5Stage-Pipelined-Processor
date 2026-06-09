module ALU_Control(
    input  [1:0] ALUOp,
    input  [2:0] funct3,
    input  [6:0] funct7,
    output reg [3:0] alu_ctrl
);

    always @(*) begin
        alu_ctrl = 4'b1111;

        case (ALUOp)

            // I-type / lw / sw / jalr (address calc)
            2'b00: begin
                case (funct3)
                    3'b001: alu_ctrl = 4'b0000; // addiw
                    3'b000: alu_ctrl = 4'b0010; // andi
                    3'b111: alu_ctrl = 4'b0101; // ori
                    default: alu_ctrl = 4'b0000; // add (lw, sw, jalr)
                endcase
            end

            // Branch compare (not used anymore for decision, but kept for compatibility)
            2'b01: begin
                alu_ctrl = 4'b0001; // subtract
            end

            // R-type
            2'b10: begin
                case ({funct7, funct3})
                    {7'b0010000, 3'b001}: alu_ctrl = 4'b0000; // addw
                    {7'b0010000, 3'b000}: alu_ctrl = 4'b0010; // and
                    {7'b0010000, 3'b101}: alu_ctrl = 4'b0100; // xor
                    {7'b0010000, 3'b111}: alu_ctrl = 4'b0101; // or
                    {7'b0000001, 3'b100}: alu_ctrl = 4'b0110; // sltu
                    {7'b0010000, 3'b110}: alu_ctrl = 4'b0111; // srl
                    {7'b0110000, 3'b110}: alu_ctrl = 4'b1000; // sra
                    default:              alu_ctrl = 4'b1111;
                endcase
            end

            default: alu_ctrl = 4'b1111;

        endcase
    end

endmodule