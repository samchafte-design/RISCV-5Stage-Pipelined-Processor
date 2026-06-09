module DataMemory(

input clk,
input rst,
input memread,
input memwrite,
input [31:0] aluEXresult,
input [31:0] writedata,
output [31:0] memout
);

reg [0:7] mem [0:8191];  //This is the Data Memory Size
integer i;

always @(posedge clk or posedge rst) begin
if(rst)
begin
for(i=0 ; i<8192 ; i=i+1)
mem[i] <= 8'b0;    // if reset = 1 , set the value inside the memory to 0
end
else if (memwrite)
begin
mem[aluEXresult[31:0]] <= writedata[7:0];
mem[aluEXresult[31:0] + 1] <= writedata[15:8];
mem[aluEXresult[31:0] + 2] <= writedata[23:16];
mem[aluEXresult[31:0] + 3] <= writedata[31:24];

// write at the location that is given from the EX stage // With 8k memory we only need 13 bits to access all locations but the 32 bits are there incase we wanted a bigger data memory
end
end
assign memout = (memread)? {
mem[aluEXresult[31:0] +3],
mem[aluEXresult[31:0] +2],
mem[aluEXresult[31:0] +1],
mem[aluEXresult[31:0]]
}: 32'b0;
endmodule 