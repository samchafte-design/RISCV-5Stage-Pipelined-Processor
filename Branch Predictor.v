module BranchPredictor (
    input  wire        clk,
    input  wire        rst,
    input  wire [31:0] fetch_pc,
    output wire        predicted_taken,
    output wire [31:0] predicted_target,

    input  wire        update,
    input  wire [31:0] update_pc,
    input  wire        actual_taken,
    input  wire [31:0] actual_target
);

    localparam NOT_TAKEN      = 2'b00;
    localparam WEAK_NOT_TAKEN = 2'b01;
    localparam WEAK_TAKEN     = 2'b10;
    localparam TAKEN          = 2'b11;

    reg [1:0] counter [0:15];
    reg [31:0] target_table [0:15];

    wire [3:0] fetch_index = fetch_pc[5:2];
    wire [3:0] update_index = update_pc[5:2];

    assign predicted_taken = (counter[fetch_index] == WEAK_TAKEN) ||
                             (counter[fetch_index] == TAKEN);

    assign predicted_target = target_table[fetch_index];

    integer i;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            for (i = 0; i < 16; i = i + 1) begin
                counter[i] <= WEAK_NOT_TAKEN;
                target_table[i] <= 32'd0;
            end
        end else if (update) begin
            target_table[update_index] <= actual_target;

            if (actual_taken) begin
                case (counter[update_index])
                    NOT_TAKEN:      counter[update_index] <= WEAK_NOT_TAKEN;
                    WEAK_NOT_TAKEN: counter[update_index] <= WEAK_TAKEN;
                    WEAK_TAKEN:     counter[update_index] <= TAKEN;
                    TAKEN:          counter[update_index] <= TAKEN;
                endcase
            end else begin
                case (counter[update_index])
                    TAKEN:          counter[update_index] <= WEAK_TAKEN;
                    WEAK_TAKEN:     counter[update_index] <= WEAK_NOT_TAKEN;
                    WEAK_NOT_TAKEN: counter[update_index] <= NOT_TAKEN;
                    NOT_TAKEN:      counter[update_index] <= NOT_TAKEN;
                endcase
            end
        end
    end
endmodule
