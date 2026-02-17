`timescale 1ns / 1ps


module fmultiplier_tb;

reg [31:0] a, b;
wire [31:0] z;

fp_mult_32 uut(a, b, z);


initial begin
    a = 32'h3FA00000;
    b = 32'h40200000;
    $display("%4t | %d | %d | %d (15)", $time, a, b, z);
    #50;
    a = 32'h4048F5C3;
    b = 32'h4048F5C3;
    $display("%4t | %d | %d | %d (15)", $time, a, b, z);
    #50;
    a = 32'h41C00000;
    b = 32'h42000000;
    $display("%4t | %d | %d | %d (15)", $time, a, b, z);
    #50;
    a = 32'h40B9999A;
    b = 32'h40866666;
    $display("%4t | %d | %d | %d (15)", $time, a, b, z);
    #50 $finish;


    
end


endmodule
