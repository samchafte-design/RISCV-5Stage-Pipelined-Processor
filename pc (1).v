module PC(clk, rst, pc_next, pc, pc_stall);
    input wire clk, rst;
    input wire pc_stall; 

    input wire [31:0] pc_next; 

    output reg [31:0] pc;

    always@(posedge clk or posedge rst) begin
        if(rst) begin 
            pc <= 32'b0;
        end
        else if (!pc_stall) begin // If NOT stalling, update PC
            pc <= pc_next; 
        end 
      
    end 
endmodule