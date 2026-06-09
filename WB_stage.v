module WriteBack (
    input MemToReg,
    input [31:0] ALUResult,
    input [31:0] ReadData,
    
    output [31:0] WriteData
);

    assign WriteData = (MemToReg) ? ReadData : ALUResult;// if 1 take read data from memory, if 0 take data from ALU

endmodule