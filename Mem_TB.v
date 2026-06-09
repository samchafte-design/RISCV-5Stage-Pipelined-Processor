`timescale 1ns/1ps

module DataMemory_tb;

    reg clk;
    reg rst;
    reg memread;
    reg memwrite;
    reg [31:0] aluEXresult;
    reg [31:0] writedata;
    wire [31:0] memout;

    // Instantiate DataMemory
    DataMemory uut (
        .clk(clk),
        .rst(rst),
        .memread(memread),
        .memwrite(memwrite),
        .aluEXresult(aluEXresult),
        .writedata(writedata),
        .memout(memout)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Waveform and Monitor Setup
    initial begin
        $dumpfile("DataMemory_tb.vcd");
        $dumpvars(0, DataMemory_tb);
    end

    initial begin
        $monitor("Time=%0t | rst=%b | Read=%b | Write=%b | Addr=%d | WData=%h | MemOut=%h", 
                 $time, rst, memread, memwrite, aluEXresult, writedata, memout);
    end

    initial begin
        // Initial values
        clk = 0; rst = 0; memread = 0; memwrite = 0;
        aluEXresult = 0; writedata = 0;

        // Apply reset
        rst = 1; #10; rst = 0;

        // Test 1: Write data to address 5
        $display("\n--- Action: Writing AABBCCDD to address 5 ---");
        aluEXresult = 32'd5;
        writedata   = 32'hAABBCCDD;
        memwrite    = 1; 
        memread     = 0;
        #10;
        memwrite    = 0;

        // Test 2: Read from address 5
        $display("\n--- Action: Reading from address 5 ---");
        memread     = 1;
        aluEXresult = 32'd5;
        #10;
        memread     = 0;

        // Test 3: Write data to address 10
        $display("\n--- Action: Writing 12345678 to address 10 ---");
        memwrite    = 1;
        aluEXresult = 32'd10;
        writedata   = 32'h12345678;
        #10;
        memwrite    = 0;

        // Test 4: Read from address 10
        $display("\n--- Action: Reading from address 10 ---");
        memread     = 1;
        aluEXresult = 32'd10;
        #10;
        memread     = 0;

        // Test 5: Read from empty address
        $display("\n--- Action: Reading from empty address 20 ---");
        aluEXresult = 32'd20;
        memread     = 1;
        #10;

        $display("\nSimulation Finished.");
        #20 $finish;
    end

endmodule