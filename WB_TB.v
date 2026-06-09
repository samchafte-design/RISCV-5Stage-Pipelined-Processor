`timescale 1ns/1ps

module WriteBack_tb;

    reg MemToReg;
    reg [31:0] ALUResult;
    reg [31:0] ReadData;
    wire [31:0] WriteData;

    WriteBack uut (
        .MemToReg(MemToReg),
        .ALUResult(ALUResult),
        .ReadData(ReadData),
        .WriteData(WriteData)
    );

    // Helper task to run tests clearly
    task run_test(input [100:0] name, input m2r, input [31:0] alu, input [31:0] mem);
        begin
            $display("\n--- Testing: %s ---", name);
            MemToReg  = m2r;
            ALUResult = alu;
            ReadData  = mem;
            #10;
        end
    endtask

    initial begin
        $dumpfile("WriteBack_tb.vcd");
        $dumpvars(0, WriteBack_tb);
    end

    initial begin
        $monitor("Time=%0t | MemToReg=%b | ALURes=%h | ReadData=%h | Output=%h", 
                 $time, MemToReg, ALUResult, ReadData, WriteData);
    end

    initial begin
        // Test 1: Select ALUResult (MemToReg = 0)
        run_test("Select ALU Result", 1'b0, 32'hAAAA_BBBB, 32'h1111_2222);

        // Test 2: Select ReadData (MemToReg = 1)
        run_test("Select Read Data", 1'b1, 32'hAAAA_BBBB, 32'h1111_2222);

        // Test 3: Change ALU Result while still selected
        run_test("Change ALU Result", 1'b0, 32'hFFFF_0000, 32'h1111_2222);

        #10 $finish;
    end

endmodule