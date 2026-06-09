module MEMSTAGE(

input clk,
input rst,
input memread,
input memwrite,
input [31:0] aluEXresult,
input [31:0] writedata,
output [31:0] memout
);

DataMemory DM(
.clk(clk),
.rst(rst),
.memread(memread),
.memwrite(memwrite),
.aluEXresult(aluEXresult),
.writedata(writedata),
.memout(memout)
);
endmodule 





