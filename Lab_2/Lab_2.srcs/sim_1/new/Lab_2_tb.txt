`timescale 1ns / 1ps
module cla_8bit_tb();
    reg [7:0] A, B;
    reg Cin;
    wire [7:0] Sum;
    wire Cout;
    wire [8:0] TrueSum = {Cout, Sum};
    
    cla_8bit UUT(A, B, Cin, Sum, Cout);
    
    initial begin
        $monitor("A=%b, B=%b, Cin=%b, Sum=%b, Cout=%b", A, B, Cin, Sum, Cout);
        
        A = 8'b00001000; B = 8'b00000001; Cin = 1'b1; #10;
        A = 8'b00000001; B = 8'b00000001; Cin = 1'b0; #10;
        A = 8'b10011000; B = 8'b10000001; Cin = 1'b1; #10;
        A = 8'b10101010; B = 8'b01000001; Cin = 1'b0; #10;
        A = 8'b10001000; B = 8'b00100001; Cin = 1'b0; #10;
        A = 8'b00101000; B = 8'b00010000; Cin = 1'b1; #10;
        A = 8'b00001000; B = 8'b00000010; Cin = 1'b1; #10;
    end
endmodule