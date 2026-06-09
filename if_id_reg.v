module IF_ID(
    input  wire        clk,
    input  wire        rst,
    input  wire        write_enable,
    input  wire        flush,

    input  wire [31:0] pc_in,
    input  wire [31:0] pc_plus4_in,
    input  wire [31:0] instr_in,
    input  wire        predicted_taken_in,
    input  wire [31:0] predicted_target_in,

    output reg  [31:0] pc,
    output reg  [31:0] pc_plus4,
    output reg  [31:0] instr,
    output reg         predicted_taken,
    output reg  [31:0] predicted_target
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc               <= 32'b0;
            pc_plus4         <= 32'b0;
            instr            <= 32'b0;
            predicted_taken  <= 1'b0;
            predicted_target <= 32'b0;
        end else if (flush) begin
            // Convert the wrong-path instruction into a NOP/bubble.
            pc               <= 32'b0;
            pc_plus4         <= 32'b0;
            instr            <= 32'b0;
            predicted_taken  <= 1'b0;
            predicted_target <= 32'b0;
        end else if (write_enable) begin
            pc               <= pc_in;
            pc_plus4         <= pc_plus4_in;
            instr            <= instr_in;
            predicted_taken  <= predicted_taken_in;
            predicted_target <= predicted_target_in;
        end
        // else: hold old IF/ID contents during load-use stall
    end
endmodule
