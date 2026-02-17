`timescale 1ns / 1ps

module fp_multiplier(input [31:0] a, input [31:0] b, output reg [31:0] result);
    wire sign_a, sign_b;
    wire [7:0] exp_a, exp_b;
    wire [22:0] mant_a, mant_b;
    
    assign sign_a = a[31];
    assign sign_b = b[31];
    assign exp_a = a[30:23];
    assign exp_b = b[30:23];
    assign mant_a = a[22:0];
    assign mant_b = b[22:0];
    
    reg sign_result;
    reg [8:0] exp_result;  // 9 bits to handle overflow
    reg [47:0] mant_product;  // 24x24 = 48 bits
    reg [22:0] mant_result;
    
    // Full mantissas with implicit 1
    wire [23:0] full_mant_a = {1'b1, mant_a};
    wire [23:0] full_mant_b = {1'b1, mant_b};
    
    always @(*) begin        
        if ((exp_a == 8'd0 && mant_a == 23'd0) || (exp_b == 8'd0 && mant_b == 23'd0)) begin // Check for zero
            result = 32'd0;
        end
        else if ((exp_a == 8'd255 && mant_a == 23'd0) || (exp_b == 8'd255 && mant_b == 23'd0)) begin // Check for infinity
            sign_result = sign_a ^ sign_b;
            result = {sign_result, 8'd255, 23'd0};  // Infinity
        end
        else if ((exp_a == 8'd255 && mant_a != 23'd0) || (exp_b == 8'd255 && mant_b != 23'd0)) begin // Check for NaN
            result = 32'hFFFFFFFF;  // NaN
        end
        else begin // multiplication
            sign_result = sign_a ^ sign_b; // Calculate sign
            
            // Calculate exponent (subtract bias once: 127 + 127 = 254)
            exp_result = exp_a + exp_b - 8'd127;
            
            mant_product = full_mant_a * full_mant_b; // Multiply mantissas
            
            if (mant_product[47] == 1'b1) begin // Normalize result, Check if bit 47 is set (overflow in multiplication)
                // Already normalized, shift right by 1
                mant_result = mant_product[46:24];
                exp_result = exp_result + 9'd1;
            end
            else begin
                mant_result = mant_product[45:23];  // Bit 46 should be 1, use bits [45:23]
            end
            if (exp_result >= 9'd255) begin // Check for exponent overflow
                result = {sign_result, 8'd255, 23'd0};  // Infinity
            end
            else if (exp_result[8] == 1'b1 || exp_result == 9'd0) begin // Check for exponent underflow
                result = {sign_result, 31'd0};  // Zero
            end
            else begin
                result = {sign_result, exp_result[7:0], mant_result};
            end
        end
    end

endmodule