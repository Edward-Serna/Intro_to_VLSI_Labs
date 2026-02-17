`timescale 1ns / 1ps
module sync_memory(input clk, reset, read_enable, write_enable, input [5:0] address, input [7:0] write_data, output reg [7:0] read_data);
    reg [7:0] memory [0:63];
    integer i;
    
    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 64; i = i + 1) begin
                memory[i] <= 8'b0;
            end
            read_data <= 8'b0;
            $display("Memory Reset - All locations cleared");
            for (i = 0; i < 64; i = i + 1) begin
                $display("Memory[%0d] = 0x%02h", i, memory[i]);
            end
        end
        else begin
            if (write_enable && read_enable) begin
                if (address < 64) begin
                    memory[address] <= write_data;
                    read_data <= write_data;
                    $display("Time %0t: WRITE PRIORITY - Address %0d = 0x%02h", $time, address, write_data);
                end
                else begin
                    $display("Time %0t: INVALID ADDRESS during write priority operation: %0d", $time, address);
                end
            end
            else if (write_enable) begin
                if (address < 64) begin
                    memory[address] <= write_data;
                    $display("Time %0t: WRITE - Address %0d = 0x%02h", $time, address, write_data);
                end
                else begin
                    $display("Time %0t: INVALID ADDRESS during write: %0d", $time, address);
                end
            end
            else if (read_enable) begin
                if (address < 64) begin
                    read_data <= memory[address];
                    $display("Time %0t: READ - Address %0d = 0x%02h", $time, address, memory[address]);
                end
                else begin
                    $display("Time %0t: INVALID ADDRESS during read: %0d", $time, address);
                    read_data <= 8'bx;
                end
            end
        end
    end
     
    task display_memory;
        begin
            $display("\nCurrent Memory Contents");
            for (i = 0; i < 64; i = i + 1) begin
                if (memory[i] != 8'b0) begin
                    $display("Memory[%0d] = 0x%02h", i, memory[i]);
                end
            end
            $display("\n");
        end
    endtask
endmodule