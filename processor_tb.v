`timescale 1ns/1ps

module Processor_monitor_tb;

reg clk;
reg rst;

wire [31:0] if_id_pc4Wire;
wire [31:0] if_id_instrWire;
wire [31:0] if_id_pc4Wire_OUT;
wire [31:0] if_id_instrWire_OUT;
wire [31:0] ALUEXOUTBUFFER;
wire memreadout;
wire memwriteout;
wire [31:0] writedataout;
wire [31:0] memout;
wire MemToReg_MEM;
wire RegWrite_MEM;
wire [31:0] memdatain;
wire MemToReg_MEMout;
wire RegWrite_MEMout;
wire [4:0] rd_out;
wire [31:0] ALUreslutout;
wire hazard_stall;
wire if_id_write;
wire pc_write;

integer cycle_count;
integer last_activity_cycle;
integer empty_cycles;
integer stall_count;
integer instr_count;
integer wb_write_count;
integer mem_write_count;
integer i;

reg [31:0] data_word;
reg if_valid;
reg id_valid;
reg wb_valid;
reg mem_valid;
reg activity;

Processor DUT (
    .clk(clk),
    .rst(rst),
    .if_id_pc4Wire(if_id_pc4Wire),
    .if_id_instrWire(if_id_instrWire),
    .if_id_pc4Wire_OUT(if_id_pc4Wire_OUT),
    .if_id_instrWire_OUT(if_id_instrWire_OUT),
    .ALUEXOUTBUFFER(ALUEXOUTBUFFER),
    .memreadout(memreadout),
    .memwriteout(memwriteout),
    .writedataout(writedataout),
    .memout(memout),
    .MemToReg_MEM(MemToReg_MEM),
    .RegWrite_MEM(RegWrite_MEM),
    .memdatain(memdatain),
    .MemToReg_MEMout(MemToReg_MEMout),
    .RegWrite_MEMout(RegWrite_MEMout),
    .rd_out(rd_out),
    .ALUreslutout(ALUreslutout),
    .hazard_stall(hazard_stall),
    .if_id_write(if_id_write),
    .pc_write(pc_write)
);

initial begin
    clk = 1'b0;
    forever #5 clk = ~clk;
end

initial begin
    cycle_count = 0;
    last_activity_cycle = 0;
    empty_cycles = 0;
    stall_count = 0;
    instr_count = 0;
    wb_write_count = 0;
    mem_write_count = 0;

    $dumpfile("processor_monitor.vcd");
    $dumpvars(0, Processor_monitor_tb);

    rst = 1'b1;
    #20;
    rst = 1'b0;
end

always @(posedge clk) begin
    if (!rst) begin
        cycle_count = cycle_count + 1;

        if_valid = ((^if_id_instrWire !== 1'bx) &&
                    (if_id_instrWire !== 32'h00000000) &&
                    (if_id_instrWire !== 32'h00000013));

        id_valid = ((^if_id_instrWire_OUT !== 1'bx) &&
                    (if_id_instrWire_OUT !== 32'h00000000) &&
                    (if_id_instrWire_OUT !== 32'h00000013));

        wb_valid = ((RegWrite_MEMout === 1'b1) &&
                    (^rd_out !== 1'bx) &&
                    (rd_out != 5'd0));

        mem_valid = (memwriteout === 1'b1);

        activity = if_valid || id_valid || wb_valid || mem_valid || hazard_stall || DUT.mispredict_ID;

        if (hazard_stall)
            stall_count = stall_count + 1;

        if (if_id_write &&
            !DUT.mispredict_ID &&
            if_valid)
            instr_count = instr_count + 1;

        if (wb_valid)
            wb_write_count = wb_write_count + 1;

        if (mem_valid)
            mem_write_count = mem_write_count + 1;

        if (activity) begin
            last_activity_cycle = cycle_count;
            empty_cycles = 0;

            $display("CYCLE=%0d | PC=%h | IF_instr=%h | ID_instr=%h | stall=%b | if_id_write=%b | mispredict=%b | WB: x%0d=%h | MEM_WR=%b addr=%h data=%h",
                     cycle_count,
                     DUT.fetch_pc,
                     if_id_instrWire,
                     if_id_instrWire_OUT,
                     hazard_stall,
                     if_id_write,
                     DUT.mispredict_ID,
                     rd_out,
                     ALUreslutout,
                     memwriteout,
                     ALUEXOUTBUFFER,
                     writedataout);

            $display("DEBUG_BRANCH | opcode=%b | funct3=%b | Branch=%b | is_jump=%b | rs1=%h | rs2=%h | actual_taken=%b | actual_target=%h | predicted_taken=%b | predicted_target=%h | mispredict=%b | correct_pc=%h",
                     DUT.if_id_instrWire_OUT[6:0],
                     DUT.if_id_instrWire_OUT[14:12],
                     DUT.Branch_ID,
                     DUT.is_jump_ID,
                     DUT.branch_rs1_ID,
                     DUT.branch_rs2_ID,
                     DUT.actual_taken_ID,
                     DUT.actual_target_ID,
                     DUT.predicted_taken_ID,
                     DUT.predicted_target_ID,
                     DUT.mispredict_ID,
                     DUT.correct_pc_ID);
        end
        else begin
            empty_cycles = empty_cycles + 1;
        end

        if (empty_cycles == 5) begin
            print_summary;
            $finish;
        end
    end
end

task print_summary;
    begin
        $display("");
        $display("================ FINAL SUMMARY ================");
        $display("Program cycles including stalls = %0d", last_activity_cycle);
        $display("Stall cycles                    = %0d", stall_count);
        $display("Instructions counted            = %0d", instr_count);
        $display("Register write-back events      = %0d", wb_write_count);
        $display("Data memory write events        = %0d", mem_write_count);
        $display("================================================");
        $display("");

        $display("================ REGISTER FILE ================");
        for (i = 0; i < 32; i = i + 1) begin
            $display("x%0d = 0x%08h (%0d)",
                     i,
                     DUT.ID_STAGE.u_regfile.Registers[i],
                     $signed(DUT.ID_STAGE.u_regfile.Registers[i]));
        end
        $display("================================================");
        $display("");

        $display("================ DATA MEMORY ==================");
        for (i = 0; i < 16; i = i + 1) begin
            data_word = {
                DUT.DM.mem[(i*4) + 3],
                DUT.DM.mem[(i*4) + 2],
                DUT.DM.mem[(i*4) + 1],
                DUT.DM.mem[(i*4) + 0]
            };

            $display("mem[%0d] @ byte address %0d = 0x%08h (%0d)",
                     i,
                     i*4,
                     data_word,
                     $signed(data_word));
        end
        $display("================================================");
        $display("");
    end
endtask

endmodule