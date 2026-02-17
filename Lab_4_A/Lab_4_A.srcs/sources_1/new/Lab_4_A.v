`timescale 1ns / 1ps

module full_subtractor_4bit(
    input [3:0] A,      // 4-bit minuend
    input [3:0] B,      // 4-bit subtrahend
    input Bin,          // Borrow in
    output [3:0] Diff,  // 4-bit difference
    output Bout         // Borrow out
);

// Internal wires for borrow propagation
wire B0, B1, B2;

// Instantiate four 1-bit full subtractors
// Bit 0 (LSB)
full_subtractor_1bit FS0 (
    .A(A[0]),
    .B(B[0]),
    .Bin(Bin),
    .Diff(Diff[0]),
    .Bout(B0)
);

// Bit 1
full_subtractor_1bit FS1 (
    .A(A[1]),
    .B(B[1]),
    .Bin(B0),
    .Diff(Diff[1]),
    .Bout(B1)
);

// Bit 2
full_subtractor_1bit FS2 (
    .A(A[2]),
    .B(B[2]),
    .Bin(B1),
    .Diff(Diff[2]),
    .Bout(B2)
);

// Bit 3 (MSB)
full_subtractor_1bit FS3 (
    .A(A[3]),
    .B(B[3]),
    .Bin(B2),
    .Diff(Diff[3]),
    .Bout(Bout)
);

endmodule
