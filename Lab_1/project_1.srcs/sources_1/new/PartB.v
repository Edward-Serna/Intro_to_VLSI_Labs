`timescale 1ns / 1ps

// 16-to-1 Multiplexer Module
module mux_16to1 (
    input [15:0] data_in,    // 16 data input lines
    input [3:0] sel,         // 4-bit select signal (2^4 = 16)
    output reg out           // Selected output
);

    // Always block for combinational logic
    always @(*) begin
        case (sel)
            4'b0000: out = data_in[0];   // Select input 0
            4'b0001: out = data_in[1];   // Select input 1
            4'b0010: out = data_in[2];   // Select input 2
            4'b0011: out = data_in[3];   // Select input 3
            4'b0100: out = data_in[4];   // Select input 4
            4'b0101: out = data_in[5];   // Select input 5
            4'b0110: out = data_in[6];   // Select input 6
            4'b0111: out = data_in[7];   // Select input 7
            4'b1000: out = data_in[8];   // Select input 8
            4'b1001: out = data_in[9];   // Select input 9
            4'b1010: out = data_in[10];  // Select input 10
            4'b1011: out = data_in[11];  // Select input 11
            4'b1100: out = data_in[12];  // Select input 12
            4'b1101: out = data_in[13];  // Select input 13
            4'b1110: out = data_in[14];  // Select input 14
            4'b1111: out = data_in[15];  // Select input 15
            default: out = 1'b0;         // Default case for safety
        endcase
    end

endmodule

// Alternative implementation using assign statement
module mux_16to1_dataflow (
    input [15:0] data_in,
    input [3:0] sel,
    output out
);
    
    // Dataflow modeling using conditional operator
    assign out = data_in[sel];
    
endmodule