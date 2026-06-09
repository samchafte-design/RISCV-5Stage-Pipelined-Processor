module ImmGen(instr, imm_out);
    input wire [31:0] instr;
    output reg [31:0] imm_out;

    always @(*) begin
        case(instr[6:0])
            // I-TYPE
            7'b0010100, 7'b0010011, 7'b0000011, 7'b1100111: 
                imm_out = {{20{instr[31]}}, instr[31:20]};

            // S-TYPE
            7'b0100100: 
                imm_out = {{20{instr[31]}}, instr[31:25], instr[11:7]};

            // SB-TYPE
            7'b1100100: 
                imm_out = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};

            // UJ-TYPE
            
            7'b1101111: 
                imm_out = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};

            default:    
                imm_out = 0;
        endcase
    end
endmodule