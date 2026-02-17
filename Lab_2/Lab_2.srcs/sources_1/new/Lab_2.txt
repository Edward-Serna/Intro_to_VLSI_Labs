`timescale 1ns / 1ps
module partial_full_adder(input A, B, C, output G, P, S);
    assign G = A & B;
    assign P = A ^ B;
    assign S = P ^ C;
endmodule

module cla_logic(input [3:0] P, input [3:0] G, input Cin, output [3:0] C, output Pg, Gg);
    assign C[0] = G[0] | (P[0] & Cin);
    assign C[1] = G[1] | (P[1] & G[0]) | (P[1] & P[0] & Cin);
    assign C[2] = G[2] | (P[2] & G[1]) | (P[2] & P[1] & G[0]) | (P[2] & P[1] & P[0] & Cin);
    assign C[3] = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]) | (P[3] & P[2] & P[1] & P[0] & Cin);
    assign Pg = P[3] & P[2] & P[1] & P[0];
    assign Gg = G[3] | (P[3] & G[2]) | (P[3] & P[2] & G[1]) | (P[3] & P[2] & P[1] & G[0]);
endmodule

module cla_4bit(input [3:0] A, input [3:0] B, input Cin, output [3:0] Sum, output Cout, output Pg, Gg);
    wire [3:0] P, G;
    wire [3:0] C;
    
    partial_full_adder pfa0(A[0], B[0], Cin, G[0], P[0], Sum[0]);
    partial_full_adder pfa1(A[1], B[1], C[0], G[1], P[1], Sum[1]);
    partial_full_adder pfa2(A[2], B[2], C[1], G[2], P[2], Sum[2]);
    partial_full_adder pfa3(A[3], B[3], C[2], G[3], P[3], Sum[3]);
    
    cla_logic cla_inst(P, G, Cin, C, Pg, Gg);
    
    assign Cout = C[3];
endmodule

module cla_8bit(input [7:0] A, input [7:0] B, input Cin, output [7:0] Sum, output Cout);
    wire C4;
    wire Pg0, Gg0, Pg1, Gg1;
    
    cla_4bit lower_block(A[3:0], B[3:0], Cin, Sum[3:0], C4, Pg0, Gg0);
    cla_4bit upper_block(A[7:4], B[7:4], C4, Sum[7:4], Cout, Pg1, Gg1);
endmodule