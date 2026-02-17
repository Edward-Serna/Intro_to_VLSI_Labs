// ========================================
// UART Receiver Module
// EE 4513 - VLSI Design Assignment #5
// ========================================
// Description: Receives serial data via UART protocol
//              - Detects start bit (falling edge)
//              - Samples at T/2 after start, then every T
//              - Receives 8 data bits (LSB first)
//              - Validates 2 stop bits
// Inputs: clk, reset, rx (serial input)
// Outputs: result[7:0] (parallel data), done (pulse)
// ========================================

module uart_receiver #(
    parameter CLK_FREQ = 50_000_000,  // 50 MHz system clock
    parameter BAUD_RATE = 9600         // 9600 baud
)(
    input wire clk,              // System clock
    input wire reset,            // Active high reset
    input wire rx,               // Serial receive line
    output reg [7:0] result,     // Received byte
    output reg done              // Pulse when byte received
);

// Calculate bit period in clock cycles
// T = CLK_FREQ / BAUD_RATE
localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
localparam integer CLKS_HALF_BIT = CLKS_PER_BIT / 2;

// State machine states
localparam [2:0] IDLE       = 3'd0;
localparam [2:0] START_BIT  = 3'd1;
localparam [2:0] DATA_BITS  = 3'd2;
localparam [2:0] STOP_BIT_1 = 3'd3;
localparam [2:0] STOP_BIT_2 = 3'd4;
localparam [2:0] CLEANUP    = 3'd5;

// Internal registers
reg [2:0] state;
reg [15:0] clk_count;        // Counter for bit timing
reg [2:0] bit_index;         // Current bit being received (0-7)
reg [7:0] rx_data;           // Shift register for received data
reg rx_prev;                 // Previous RX value for edge detection

// Edge detection
wire rx_falling_edge;
assign rx_falling_edge = rx_prev && !rx;

// Main FSM
always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= IDLE;
        clk_count <= 0;
        bit_index <= 0;
        rx_data <= 8'd0;
        result <= 8'd0;
        done <= 1'b0;
        rx_prev <= 1'b1;
    end else begin
        // Default: done is only high for one cycle
        done <= 1'b0;
        
        // Store previous RX value for edge detection
        rx_prev <= rx;
        
        case (state)
            // =====================================
            // IDLE: Wait for start bit (falling edge)
            // =====================================
            IDLE: begin
                clk_count <= 0;
                bit_index <= 0;
                
                // Detect falling edge (start bit)
                if (rx_falling_edge) begin
                    state <= START_BIT;
                end
            end
            
            // =====================================
            // START_BIT: Wait T/2, then validate start bit
            // =====================================
            START_BIT: begin
                if (clk_count < CLKS_HALF_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    // Sample at middle of start bit
                    if (rx == 1'b0) begin
                        // Valid start bit
                        clk_count <= 0;
                        state <= DATA_BITS;
                    end else begin
                        // False start, go back to idle
                        state <= IDLE;
                    end
                end
            end
            
            // =====================================
            // DATA_BITS: Sample 8 data bits (LSB first)
            // =====================================
            DATA_BITS: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    // Time to sample next bit
                    clk_count <= 0;
                    
                    // Sample and shift in LSB first
                    rx_data[bit_index] <= rx;
                    
                    // Check if we've received all 8 bits
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end else begin
                        bit_index <= 0;
                        state <= STOP_BIT_1;
                    end
                end
            end
            
            // =====================================
            // STOP_BIT_1: Validate first stop bit
            // =====================================
            STOP_BIT_1: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    
                    // Check if stop bit is high
                    if (rx == 1'b1) begin
                        state <= STOP_BIT_2;
                    end else begin
                        // Framing error, go back to idle
                        state <= IDLE;
                    end
                end
            end
            
            // =====================================
            // STOP_BIT_2: Validate second stop bit
            // =====================================
            STOP_BIT_2: begin
                if (clk_count < CLKS_PER_BIT - 1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    
                    // Check if stop bit is high
                    if (rx == 1'b1) begin
                        // Successfully received byte
                        result <= rx_data;
                        done <= 1'b1;
                        state <= CLEANUP;
                    end else begin
                        // Framing error, go back to idle
                        state <= IDLE;
                    end
                end
            end
            
            // =====================================
            // CLEANUP: Ensure done pulse is only 1 cycle
            // =====================================
            CLEANUP: begin
                done <= 1'b0;
                state <= IDLE;
            end
            
            default: begin
                state <= IDLE;
            end
        endcase
    end
end

endmodule