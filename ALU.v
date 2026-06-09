module ALU(
    input  [31:0] read_data1,
    input  [31:0] alu_in2,
    input  [3:0]  alu_ctrl,
    output reg [31:0] alu_result
);

    always @(*) begin
        case (alu_ctrl)
            4'b0000: alu_result = read_data1 + alu_in2; // add
            4'b0001: alu_result = read_data1 - alu_in2; // sub (for compare)
            4'b0010: alu_result = read_data1 & alu_in2; // and
            4'b0100: alu_result = read_data1 ^ alu_in2; // xor
            4'b0101: alu_result = read_data1 | alu_in2; // or
            4'b0110: alu_result = ($unsigned(read_data1) < $unsigned(alu_in2)) ? 32'd1 : 32'd0; // sltu
            4'b0111: alu_result = read_data1 >> alu_in2[4:0]; // srl
            4'b1000: alu_result = $signed(read_data1) >>> alu_in2[4:0]; // sra
            default: alu_result = 32'b0;
        endcase
    end

endmodule