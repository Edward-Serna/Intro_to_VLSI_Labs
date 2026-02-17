`timescale 1ns / 1ps

module half_adder(input a, b, output sum, carry);
    assign sum = a^b;
    assign carry = a&b;
endmodule

module full_adder(input a, b, cin, output sum, cout);
    wire sum1, carry1, carry2;
    
    half_adder halfAdd1 (a, b, sum1, carry1);
    half_adder halfAdd2 (sum1, cin, sum, carry2);
    
    assign cout = carry1 | carry2;  
endmodule

module ripple_carry_adder_4bit( input [3:0] A, input [3:0] B, input Cin, output [3:0] S, output Cout);
    wire c1, c2, c3;
    
    full_adder fullAdd0(A[0], B[0], Cin, S[0], c1);
    full_adder fullAdd1(A[1], B[1], c1, S[1], c2);
    full_adder fullAdd2(A[2], B[2], c2, S[2], c3);
    full_adder fullAdd3(A[3], B[3], c3, S[3], Cout);
endmodule