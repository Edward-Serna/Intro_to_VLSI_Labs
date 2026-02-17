`timescale 1ns / 1ps

module tb_subtractor;

// Test signals for 1-bit subtractor
reg A_1bit, B_1bit, Bin_1bit;
wire Diff_1bit, Bout_1bit;

// Test signals for 4-bit subtractor
reg [3:0] A_4bit, B_4bit;
reg Bin_4bit;
wire [3:0] Diff_4bit;
wire Bout_4bit;

// Instantiate 1-bit subtractor
full_subtractor_1bit uut_1bit (
    .A(A_1bit),
    .B(B_1bit),
    .Bin(Bin_1bit),
    .Diff(Diff_1bit),
    .Bout(Bout_1bit)
);

// Instantiate 4-bit subtractor
full_subtractor_4bit uut_4bit (
    .A(A_4bit),
    .B(B_4bit),
    .Bin(Bin_4bit),
    .Diff(Diff_4bit),
    .Bout(Bout_4bit)
);

// Test procedure
initial begin
    $display("========================================");
    $display("Testing 1-bit Full Subtractor");
    $display("========================================");
    $display("Time\tA\tB\tBin\tDiff\tBout");
    $monitor("%0t\t%b\t%b\t%b\t%b\t%b", $time, A_1bit, B_1bit, Bin_1bit, Diff_1bit, Bout_1bit);
    
    // Test all 8 combinations from truth table
    A_1bit = 0; B_1bit = 0; Bin_1bit = 0; #10;
    A_1bit = 0; B_1bit = 0; Bin_1bit = 1; #10;
    A_1bit = 0; B_1bit = 1; Bin_1bit = 0; #10;
    A_1bit = 0; B_1bit = 1; Bin_1bit = 1; #10;
    A_1bit = 1; B_1bit = 0; Bin_1bit = 0; #10;
    A_1bit = 1; B_1bit = 0; Bin_1bit = 1; #10;
    A_1bit = 1; B_1bit = 1; Bin_1bit = 0; #10;
    A_1bit = 1; B_1bit = 1; Bin_1bit = 1; #10;
    
    $display("\n========================================");
    $display("Testing 4-bit Full Subtractor");
    $display("========================================");
    $display("Time\tA\tB\tBin\tDiff\tBout");
    $monitor("%0t\t%b\t%b\t%b\t%b\t%b", $time, A_4bit, B_4bit, Bin_4bit, Diff_4bit, Bout_4bit);
    
    // Test various 4-bit combinations
    // Test 1: 5 - 3 = 2 (0101 - 0011 = 0010)
    A_4bit = 4'b0101; B_4bit = 4'b0011; Bin_4bit = 0; #10;
    
    // Test 2: 15 - 7 = 8 (1111 - 0111 = 1000)
    A_4bit = 4'b1111; B_4bit = 4'b0111; Bin_4bit = 0; #10;
    
    // Test 3: 10 - 5 = 5 (1010 - 0101 = 0101)
    A_4bit = 4'b1010; B_4bit = 4'b0101; Bin_4bit = 0; #10;
    
    // Test 4: 3 - 5 with borrow (should underflow)
    A_4bit = 4'b0011; B_4bit = 4'b0101; Bin_4bit = 0; #10;
    
    // Test 5: 12 - 9 = 3 (1100 - 1001 = 0011)
    A_4bit = 4'b1100; B_4bit = 4'b1001; Bin_4bit = 0; #10;
    
    // Test 6: 8 - 8 = 0 (1000 - 1000 = 0000)
    A_4bit = 4'b1000; B_4bit = 4'b1000; Bin_4bit = 0; #10;
    
    // Test 7: With Bin = 1
    A_4bit = 4'b0101; B_4bit = 4'b0011; Bin_4bit = 1; #10;
    
    // Test 8: 15 - 15 = 0 (1111 - 1111 = 0000)
    A_4bit = 4'b1111; B_4bit = 4'b1111; Bin_4bit = 0; #10;
    
end

endmodule