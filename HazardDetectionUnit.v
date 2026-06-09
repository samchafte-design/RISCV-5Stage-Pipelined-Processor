module HazardDetectionUnit(
    input [4:0] id_rs1,
    input [4:0] id_rs2,
    input [4:0] ex_rd,
    input ex_memread,
    output reg pc_write,
    output reg if_id_write,
    output reg stall
);
    always @(*) begin
        // Detect Load-Use Hazard
      if (ex_memread && (ex_rd != 5'b00000) &&
   ((ex_rd == id_rs1) || (ex_rd == id_rs2))) begin
            stall = 1'b1;
            pc_write = 1'b0;    // Freeze PC
            if_id_write = 1'b0; // Freeze IF/ID
        end else begin
            stall = 1'b0;
            pc_write = 1'b1;    // Normal operation
            if_id_write = 1'b1; // Normal operation
        end
    end
endmodule