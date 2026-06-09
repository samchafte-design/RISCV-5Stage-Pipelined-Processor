module instrMem(addr, instr);
    input wire [31:0] addr;
    output wire [31:0] instr;

    reg [7:0] mem [0:65535];

initial $readmemh("C:/Users/samch/Documents/computerarcitectureproject/semiFinal/WORKKK/program.hex", mem);
    // Note: addr must be word-aligned for this logic to work perfectly
assign instr = {mem[addr], mem[addr+1], mem[addr+2], mem[addr+3]};// little endian
endmodule