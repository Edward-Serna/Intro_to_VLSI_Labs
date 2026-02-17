`timescale 1ns / 1ps

module alu_4bit(
    input [3:0] A,          // 4-bit input A
    input [3:0] B,          // 4-bit input B
    input Cin,              // Carry/Borrow in
    input [2:0] Control,    // 3-bit control signal
    output reg [3:0] Output, // 4-bit output
    output reg Cout         // Carry/Borrow out
);

// Internal wires for different operations
wire [3:0] and_result;
wire [3:0] or_result;
wire [4:0] add_result;
wire [3:0] shl_result;
wire [3:0] shr_result;
wire [3:0] rol_result;
wire [3:0] ror_result;
wire [4:0] sub_result;

// ========================================
// GATE LEVEL IMPLEMENTATION - AND Operation
// ========================================
// Individual AND gates for each bit
and and_gate0 (and_result[0], A[0], B[0]);
and and_gate1 (and_result[1], A[1], B[1]);
and and_gate2 (and_result[2], A[2], B[2]);
and and_gate3 (and_result[3], A[3], B[3]);

// ========================================
// DATAFLOW LEVEL IMPLEMENTATION - OR Operation
// ========================================
// Using continuous assignment with bitwise OR
assign or_result = A | B;

// ========================================
// BEHAVIORAL LEVEL IMPLEMENTATION - Shift Left
// ========================================
// Using concatenation operator
assign shl_result = {A[2:0], 1'b0};

// ========================================
// Remaining Operations using operators
// ========================================
// Addition with carry
assign add_result = A + B + Cin;

// Subtraction with borrow
assign sub_result = A - B - Cin;

// Shift Right
assign shr_result = {1'b0, A[3:1]};

// Rotate Left
assign rol_result = {A[2:0], A[3]};

// Rotate Right
assign ror_result = {A[0], A[3:1]};

// ========================================
// Combinational logic for output selection
// ========================================
always @(*) begin
    case (Control)
        3'b000: begin // Add
            Output = add_result[3:0];
            Cout = add_result[4];
        end
        
        3'b001: begin // Subtract
            Output = sub_result[3:0];
            Cout = sub_result[4];  // Borrow out
        end
        
        3'b010: begin // OR (Dataflow)
            Output = or_result;
            Cout = 1'b0;
        end
        
        3'b011: begin // AND (Gate level)
            Output = and_result;
            Cout = 1'b0;
        end
        
        3'b100: begin // Shift Left (Behavioral)
            Output = shl_result;
            Cout = 1'b0;
        end
        
        3'b101: begin // Shift Right
            Output = shr_result;
            Cout = 1'b0;
        end
        
        3'b110: begin // Rotate Left
            Output = rol_result;
            Cout = 1'b0;
        end
        
        3'b111: begin // Rotate Right
            Output = ror_result;
            Cout = 1'b0;
        end
        
        default: begin
            Output = 4'b0000;
            Cout = 1'b0;
        end
    endcase
end

endmodule
