`timescale 1ns / 1ps

module fp_mult_32 (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output reg  [31:0] y
);

    // fields
    wire        sign_a = a[31];
    wire [7:0]  exp_a  = a[30:23];
    wire [22:0] frac_a = a[22:0];

    wire        sign_b = b[31];
    wire [7:0]  exp_b  = b[30:23];
    wire [22:0] frac_b = b[22:0];

    // sign
    wire sign_res = sign_a ^ sign_b;

    // zero
    wire a_is_zero = (exp_a == 8'd0) && (frac_a == 23'd0);
    wire b_is_zero = (exp_b == 8'd0) && (frac_b == 23'd0);

    //infinity
    wire a_is_inf  = (exp_a == 8'hff) && (frac_a == 23'd0);
    wire b_is_inf  = (exp_b == 8'hff) && (frac_b == 23'd0);

    //nan
    wire a_is_nan  = (exp_a == 8'hff) && (frac_a != 23'd0);
    wire b_is_nan  = (exp_b == 8'hff) && (frac_b != 23'd0);

    //leading 1
    wire [23:0] mant_a = (exp_a == 8'd0) ? {1'b0, frac_a} : {1'b1, frac_a};
    wire [23:0] mant_b = (exp_b == 8'd0) ? {1'b0, frac_b} : {1'b1, frac_b};

    //sum exponents
    wire [9:0] exp_sum = exp_a + exp_b - 10'd127;

    // multiply mantissas
    wire [47:0] mant_prod = mant_a * mant_b;

    // normalise
    reg  [7:0]  exp_norm;
    reg  [22:0] frac_norm;

    always @* begin
        exp_norm  = 8'd0;
        frac_norm = 23'd0;

        if (mant_prod[47] == 1'b1) begin
            //shift right 1 and increment exponent
            exp_norm  = exp_sum[7:0] + 8'd1;
            frac_norm = mant_prod[46:24]; 
        end else begin
            // no extra shift
            exp_norm  = exp_sum[7:0];
            frac_norm = mant_prod[45:23];
        end
    end

    // final result 
    always @* begin
        y = 32'h00000000;

        // NAN
        if (a_is_nan || b_is_nan) begin
            y = {1'b0, 8'hff, 23'h400000};
            

        // NAN
        end else if ((a_is_inf && b_is_zero) || (b_is_inf && a_is_zero)) begin
            y = {1'b0, 8'hff, 23'h400000}; 
            

        // INF
        end else if (a_is_inf || b_is_inf) begin
            y = {sign_res, 8'hff, 23'd0};
            
        // ZERO
        end else if (a_is_zero || b_is_zero) begin
            y = {sign_res, 8'd0, 23'd0};
          

        end else begin
            // normal cases
        
            //overflow
            if (exp_norm >= 8'hff) begin
                y = {sign_res, 8'hff, 23'd0};
              

            // underflow
            end else if (exp_norm <= 8'd0) begin
                y = {sign_res, 8'd0, 23'd0};
        

            // normal
            end else begin
                y = {sign_res, exp_norm, frac_norm};
            end
        end
    end

endmodule
