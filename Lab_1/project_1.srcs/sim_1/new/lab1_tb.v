`timescale 1ns / 1ps

module ripple_carry_adder_4bit_tb();
    reg [3:0] A, B;
    reg Cin;
    wire [3:0] S;
    wire Cout;
    
    ripple_carry_adder_4bit UUT(A, B, Cin, S, Cout);
    
    initial begin
    $monitor("A=%b, B=%b, Cin=%b, S=%b, Cout=%b", A, B, Cin, Cout, S, Cout);
    
    A = 4'b0000; B = 4'b0000; Cin = 1'b0; #10; // basic 0+0+0=0
    A = 4'b0101; B = 4'b0011; Cin = 1'b0; #10; // normal add 5+3+0=8
    A = 4'b0111; B = 4'b0110; Cin = 1'b1; #10; // with carry 7+6+1=14
    A = 4'b1001; B = 4'b0111; Cin = 1'b1; #10; // overflow 9+7+0=16
    A = 4'b1111; B = 4'b1111; Cin = 1'b1; #10; // max overflow 15+15+1=31
    end

endmodule
