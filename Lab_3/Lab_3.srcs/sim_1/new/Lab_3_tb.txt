`timescale 1ns / 1ps
module tb_sync_memory();
    reg clk, reset, read_enable, write_enable;
    reg [5:0] address;
    reg [7:0] write_data;
    wire [7:0] read_data;
    
    sync_memory UUT(clk, reset, read_enable, write_enable, address, write_data, read_data);
    
    initial begin
        clk = 1'b0;
        forever begin
            #10 clk = !clk;
        end
    end
    
    initial begin

        reset = 1'b0; read_enable = 1'b0; write_enable = 1'b0; address = 6'b0; write_data = 8'b0;
        
        repeat(3) @(posedge clk);
        
        $display("TEST 1: Reset Operation");
        reset = 1'b1; @(posedge clk);
        reset = 1'b0; @(posedge clk);
        
        UUT.display_memory();

        $display("\nTEST 2: Write Operations ");
        write_enable = 1'b1;
        
        address = 6'd0; write_data = 8'hAA; @(posedge clk);
        address = 6'd5; write_data = 8'h55; @(posedge clk);
        address = 6'd10; write_data = 8'hFF; @(posedge clk);
        address = 6'd63; write_data = 8'h33; @(posedge clk);
        address = 6'd70; write_data = 8'h99; @(posedge clk);
        
        write_enable = 1'b0; @(posedge clk);
        UUT.display_memory();
        
        $display("TEST 3: Read Operations");
        read_enable = 1'b1;
        
        address = 6'd0; @(posedge clk); #1;
        $display("Expected: 0xAA, Got: 0x%02h", read_data);
        
        address = 6'd5; @(posedge clk); #1;
        $display("Expected: 0x55, Got: 0x%02h", read_data);
        
        address = 6'd10; @(posedge clk); #1;
        $display("Expected: 0xFF, Got: 0x%02h", read_data);
        
        address = 6'd63; @(posedge clk); #1;
        $display("Expected: 0x33, Got: 0x%02h", read_data);
        
        address = 6'd70; @(posedge clk); #1;
        $display("Invalid address read result: 0x%02h", read_data);
        
        address = 6'd20; @(posedge clk); #1;
        $display("Unwritten address read result: 0x%02h", read_data);
        
        read_enable = 1'b0; @(posedge clk);
        
        UUT.display_memory();

        $display("\nTEST 4: Simultaneous Read/Write Priority Test");
        read_enable = 1'b1; write_enable = 1'b1;
        
        address = 6'd15; write_data = 8'hBB; @(posedge clk); #1;
        $display("During simultaneous R/W, read_data = 0x%02h (should be 0xBB)", read_data);
        
        read_enable = 1'b0; write_enable = 1'b0; @(posedge clk);
        
        read_enable = 1'b1; address = 6'd15; @(posedge clk); #1;
        $display("Verification read from address 15: 0x%02h", read_data);
        
        read_enable = 1'b0; @(posedge clk);
        
        $display("\nTEST 5: Comprehensive Write Test");
        write_enable = 1'b1;
        
        address = 6'd0; write_data = 8'd0; @(posedge clk);
        address = 6'd1; write_data = 8'd4; @(posedge clk);
        address = 6'd2; write_data = 8'd8; @(posedge clk);
        address = 6'd3; write_data = 8'd12; @(posedge clk);
        address = 6'd4; write_data = 8'd16; @(posedge clk);
        address = 6'd5; write_data = 8'd20; @(posedge clk);
        address = 6'd6; write_data = 8'd24; @(posedge clk);
        address = 6'd7; write_data = 8'd28; @(posedge clk);
        
        write_enable = 1'b0; @(posedge clk);
        
        read_enable = 1'b1;
        address = 6'd0; @(posedge clk); #1; $display("Address 0: Expected 0x00, Got 0x%02h", read_data);
        address = 6'd1; @(posedge clk); #1; $display("Address 1: Expected 0x04, Got 0x%02h", read_data);
        address = 6'd2; @(posedge clk); #1; $display("Address 2: Expected 0x08, Got 0x%02h", read_data);
        address = 6'd3; @(posedge clk); #1; $display("Address 3: Expected 0x0C, Got 0x%02h", read_data);
        address = 6'd4; @(posedge clk); #1; $display("Address 4: Expected 0x10, Got 0x%02h", read_data);
        address = 6'd5; @(posedge clk); #1; $display("Address 5: Expected 0x14, Got 0x%02h", read_data);
        address = 6'd6; @(posedge clk); #1; $display("Address 6: Expected 0x18, Got 0x%02h", read_data);
        address = 6'd7; @(posedge clk); #1; $display("Address 7: Expected 0x1C, Got 0x%02h", read_data);
        
        read_enable = 1'b0; @(posedge clk);
        
        UUT.display_memory();
        
        $display("\nTEST 6: Final Reset Test");
        reset = 1'b1; @(posedge clk);
        reset = 1'b0; @(posedge clk);
        
        read_enable = 1'b1;
        address = 6'd0; @(posedge clk); #1;
        $display("After reset, address 0 contains: 0x%02h (should be 0x00)", read_data);
        
        address = 6'd15; @(posedge clk); #1;
        $display("After reset, address 15 contains: 0x%02h (should be 0x00)", read_data);
        
        read_enable = 1'b0; @(posedge clk);
        
        $display("\nDone"); $finish;
    end
    
    initial begin
        $monitor("Time=%0t clk=%b reset=%b we=%b re=%b addr=%0d wdata=0x%02h rdata=0x%02h", 
                 $time, clk, reset, write_enable, read_enable, address, write_data, read_data);
    end
endmodule