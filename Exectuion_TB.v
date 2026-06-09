`timescale 1ns/1ps

module EX_Stage_tb;

    reg  [31:0] read_data1;
    reg  [31:0] read_data2;
    reg  [31:0] imm;
    reg         ALUSrc;
    reg  [1:0]  ALUOp;
    reg  [2:0]  funct3;
    reg  [6:0]  funct7;

    wire [31:0] alu_result;

    EX_Stage uut (
        .read_data1(read_data1),
        .read_data2(read_data2),
        .imm(imm),
        .ALUSrc(ALUSrc),
        .ALUOp(ALUOp),
        .funct3(funct3),
        .funct7(funct7),
        .alu_result(alu_result)
    );

    // Modified task to accept the full assembly string
    task run_test(input [255:0] instr_name, input [31:0] r1, input [31:0] r2, input [31:0] im, input src, input [1:0] op, input [6:0] f7, input [2:0] f3);
        begin
            $display("\n--- Testing: %s ---", instr_name);
            read_data1 = r1;
            read_data2 = r2;
            imm        = im;
            ALUSrc     = src;
            ALUOp      = op;
            funct7     = f7;
            funct3     = f3;
            #10;
        end
    endtask

    initial begin
        $dumpfile("EX_Stage_tb.vcd");
        $dumpvars(0, EX_Stage_tb);

        // Now you can pass the full instruction string
        run_test("ADDW x3, x1, x2",    32'd10, 32'd20, 32'd0,  1'b0, 2'b10, 7'b0010000, 3'b001);
        run_test("ADDIW x3, x1, 5",    32'd10, 32'd0,  32'd5,  1'b1, 2'b00, 7'b0000000, 3'b001);
        run_test("AND x3, x1, x2",     32'd10, 32'd12, 32'd0,  1'b0, 2'b10, 7'b0010000, 3'b000);
        run_test("ANDI x3, x1, 6",     32'd10, 32'd0,  32'd6,  1'b1, 2'b00, 7'b0000000, 3'b000);
        run_test("XOR x3, x1, x2",     32'd10, 32'd12, 32'd0,  1'b0, 2'b10, 7'b0010000, 3'b101);
        run_test("OR x3, x1, x2",      32'd10, 32'd12, 32'd0,  1'b0, 2'b10, 7'b0010000, 3'b111);
        run_test("ORI x3, x1, 5",      32'd10, 32'd0,  32'd5,  1'b1, 2'b00, 7'b0000000, 3'b111);
        run_test("SLTU x3, x1, x2",    32'd5,  32'd10, 32'd0,  1'b0, 2'b10, 7'b0000001, 3'b100);
        run_test("SRL x3, x1, x2",     32'd16, 32'd2,  32'd0,  1'b0, 2'b10, 7'b0010000, 3'b110);
        run_test("SRA x3, x1, x2",    -32'd16, 32'd2,  32'd0,  1'b0, 2'b10, 7'b0110000, 3'b110);
        run_test("LW x3, 12(x1)",      32'd100, 32'd0, 32'd12, 1'b1, 2'b00, 7'b0000000, 3'b011);
        run_test("SW x2, 20(x1)",      32'd200, 32'd0, 32'd20, 1'b1, 2'b00, 7'b0000000, 3'b010);

        $finish;
    end

    initial begin
        $monitor("Time=%0t | ALUSrc=%b | ALUOp=%b | funct7=%b | funct3=%b | read1=%d | read2=%d | imm=%d | alu_result=%d",
                 $time, ALUSrc, ALUOp, funct7, funct3, read_data1, read_data2, imm, alu_result);
    end

endmodule