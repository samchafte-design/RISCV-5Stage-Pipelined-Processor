module IF_Stage(
    input  wire        clk,
    input  wire        rst,
    input  wire        pc_stall,

    // From branch misprediction resolver in EX stage
    input  wire        redirect,
    input  wire [31:0] redirect_pc,

    // From branch predictor
    input  wire        predicted_taken,
    input  wire [31:0] predicted_target,

    output wire [31:0] fetch_pc,
    output wire [31:0] if_id_pc4,
    output wire [31:0] if_id_instr
);

    wire [31:0] pc_out;
    wire [31:0] pc_plus4;
    wire [31:0] pc_next;

    assign fetch_pc  = pc_out;
    assign pc_plus4  = pc_out + 32'd4;

    // Priority:
    // 1) If branch was mispredicted, jump to the corrected PC.
    // 2) Otherwise follow the predictor if it predicts taken.
    // 3) Otherwise normal PC + 4.
    assign pc_next = redirect ? redirect_pc :
                     (predicted_taken ? predicted_target : pc_plus4);

    assign if_id_pc4   = pc_plus4;
    assign if_id_instr = instr_out;

    wire [31:0] instr_out;

    PC pc(
        .clk(clk),
        .rst(rst),
        .pc_next(pc_next),
        .pc(pc_out),
        .pc_stall(pc_stall)
    );

    instrMem mem(
        .addr(pc_out),
        .instr(instr_out)
    );

endmodule
