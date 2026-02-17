`timescale 1ns / 1ps

module fp_multiplier_tb;
    // Inputs
    reg [31:0] a;
    reg [31:0] b;
    
    // Outputs
    wire [31:0] result;
    
    // Instantiate the Unit Under Test (UUT)
    fp_multiplier uut (.a(a), .b(b), .result(result));
    
    function [31:0] real_to_fp; // Function to convert real to IEEE 754 format
        input real value;
        real abs_value;
        integer exp;
        real mant;
        reg sign;
        reg [7:0] exponent;
        reg [22:0] mantissa;
        begin
            if (value == 0.0) begin
                real_to_fp = 32'd0;
            end else begin
                sign = (value < 0.0) ? 1'b1 : 1'b0;
                abs_value = (value < 0.0) ? -value : value;
                exp = 0; // Find exponent
                mant = abs_value;
                while (mant >= 2.0) begin
                    mant = mant / 2.0;
                    exp = exp + 1;
                end
                while (mant < 1.0) begin
                    mant = mant * 2.0;
                    exp = exp - 1;
                end
                exponent = exp + 127;
                mant = mant - 1.0;  // Remove implicit 1
                mantissa = $rtoi(mant * 8388608.0);  // 2^23
                real_to_fp = {sign, exponent, mantissa};
            end
        end
    endfunction
    function real fp_to_real;  // Function to convert IEEE 754 to real
        input [31:0] fp;
        reg sign;
        reg [7:0] exponent;
        reg [22:0] mantissa;
        real mant_real;
        integer exp_int;
        begin
            sign = fp[31];
            exponent = fp[30:23];
            mantissa = fp[22:0];
            
            if (exponent == 8'd0 && mantissa == 23'd0) begin
                fp_to_real = 0.0;
            end else if (exponent == 8'd255) begin
                fp_to_real = 999999.9;  // Infinity or NaN
            end else begin
                exp_int = exponent - 127;
                mant_real = 1.0 + (mantissa / 8388608.0);  // Add implicit 1
                fp_to_real = mant_real * (2.0 ** exp_int);
                if (sign) fp_to_real = -fp_to_real;
            end
        end
    endfunction
    task display_result;
        input [31:0] op_a;
        input [31:0] op_b;
        input [31:0] res;
        real val_a, val_b, val_result, expected;
        begin
            val_a = fp_to_real(op_a);
            val_b = fp_to_real(op_b);
            val_result = fp_to_real(res);
            expected = val_a * val_b;
            
            $display("Time=%0t: A=%h (%.6f) * B=%h (%.6f) = Result=%h (%.6f), Expected=%.6f",
                     $time, op_a, val_a, op_b, val_b, res, val_result, expected);
        end
    endtask
    
    initial begin
        $display("IEEE 754 Single Precision Multiplier Test");
        
        $display("\n Test 1: Simple Positive Numbers: ");
        a = 32'h40000000;  // 2.0
        b = 32'h40400000;  // 3.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 2: Positive and Negative:");
        a = 32'h40000000;  // 2.0
        b = 32'hC0400000;  // -3.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 3: Two Negative Numbers: ");
        a = 32'hC0000000;  // -2.0
        b = 32'hC0400000;  // -3.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 4: Multiplication with 1.0: ");
        a = 32'h3F800000;  // 1.0
        b = 32'h40A00000;  // 5.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 5: Multiplication with 0.5: ");
        a = 32'h3F000000;  // 0.5
        b = 32'h40800000;  // 4.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 6: Small Numbers: ");
        a = 32'h3E800000;  // 0.25
        b = 32'h3E800000;  // 0.25
        #10;
        display_result(a, b, result);
        
        $display("\n Test 7: Large Numbers: ");
        a = 32'h42C80000;  // 100.0
        b = 32'h447A0000;  // 1000.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 8: Multiplication with Zero:");
        a = 32'h00000000;  // 0.0
        b = 32'h40400000;  // 3.0
        #10;
        display_result(a, b, result);
        
        $display("\n Test 9: Very Small Result: ");
        a = 32'h3C800000;  // 0.015625
        b = 32'h3D000000;  // 0.03125
        #10;
        display_result(a, b, result);
        
        $display("\n Test 10: Custom Values (7.5 * 4.2): ");
        a = real_to_fp(7.5);
        b = real_to_fp(4.2);
        #10;
        display_result(a, b, result);
        
        $display("\n Test 11: Fractional Multiplication (0.1 * 0.2): ");
        a = real_to_fp(0.1);
        b = real_to_fp(0.2);
        #10;
        display_result(a, b, result);
        
        $display("\n Test 12: Mixed Values (12.75 * -8.5): ");
        a = real_to_fp(12.75);
        b = real_to_fp(-8.5);
        #10;
        display_result(a, b, result);
        
        $display("Simulation Complete");
        $finish;
    end
    
    initial begin
        $monitor("Time=%0t: result=%h", $time, result);
    end

endmodule