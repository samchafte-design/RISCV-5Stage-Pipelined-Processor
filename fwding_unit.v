module ForwardingUnit(
    input [4:0] ex_rs1,
    input [4:0] ex_rs2,

    input [4:0] mem_rd,
    input mem_regwrite,

    input [4:0] wb_rd,
    input wb_regwrite,

    output reg [1:0] forwardA,
    output reg [1:0] forwardB
);

always @(*) begin
    forwardA = 2'b00;
    forwardB = 2'b00;

    // Forward from MEM stage / EX-MEM register
    if (
        mem_regwrite &&
        (mem_rd != 5'b00000) &&
        (mem_rd == ex_rs1)
    ) begin
        forwardA = 2'b10;
    end

    if (
        mem_regwrite &&
        (mem_rd != 5'b00000) &&
        (mem_rd == ex_rs2)
    ) begin
        forwardB = 2'b10;
    end

    // Forward from WB stage / MEM-WB register
    // Only if MEM stage is NOT already forwarding the newer value
    if (
        wb_regwrite &&
        (wb_rd != 5'b00000) &&
        !(mem_regwrite && (mem_rd != 5'b00000) && (mem_rd == ex_rs1)) &&
        (wb_rd == ex_rs1)
    ) begin
        forwardA = 2'b01;
    end

    if (
        wb_regwrite &&
        (wb_rd != 5'b00000) &&
        !(mem_regwrite && (mem_rd != 5'b00000) && (mem_rd == ex_rs2)) &&
        (wb_rd == ex_rs2)
    ) begin
        forwardB = 2'b01;
    end
end

endmodule