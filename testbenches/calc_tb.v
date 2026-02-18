// Καρατζάς Αθανάσιος ΑΕΜ: 10514
`timescale 1ns/1ps

module calc_tb;
    reg clk;
    reg btnc, btnac;
    reg btnl, btnr, btnd;
    reg [15:0] sw;
    
    wire [15:0] led;
    
    parameter CLK_PERIOD = 20; 
    
    localparam [15:0] EXP_R0 = 16'h0000; 
    localparam [15:0] EXP_R1 = 16'h285A; 
    localparam [15:0] EXP_R2 = 16'h2C92; 
    localparam [15:0] EXP_R3 = 16'h0164; 
    localparam [15:0] EXP_R4 = 16'h5E1A; 

    localparam [15:0] EXP_R5 = 16'h13CC; 
    localparam [15:0] EXP_R6 = 16'h3CC0; 
    localparam [15:0] EXP_R7 = 16'hC7BF; 
    localparam [15:0] EXP_R8 = 16'h14DB; 

    calc UUT (
        .clk(clk), .btnc(btnc), .btnac(btnac),
        .btnl(btnl), .btnr(btnr), .btnd(btnd),
        .sw(sw), .led(led)
    );

    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end
    
    task check_result;
        input [15:0] expected;
        input integer step;
        input [8*20:0] op_name;
        begin
            // Wait a short delay to ensure LED output is stable before checking
            #2; 
            if (led !== expected) begin
                $display("--- ERROR: %s (Step %0d) FAILED ---", op_name, step);
                $display("       Expected: %h, Found: %h", expected, led);
                $display("---------------------------------------");
                $finish;
            end else begin
                $display("-> %s (Step %0d) OK. Acc: %h", op_name, step, led);
            end
        end
    endtask

    initial begin
        btnc = 0; btnac = 0; btnl = 0; btnr = 0; btnd = 0; sw = 16'h0000;
        $display("STARTING CALCULATOR TESTBENCH");
        
        #50;
        
        $display("T=%0t: Step 1 (Reset). Expected: %h", $time, EXP_R0);
        btnac = 1;
        @(posedge clk); 
        btnac = 0;
        check_result(EXP_R0, 1, "Reset");

        // ADD (L=0, R=1, D=0 -> 0100)
        btnl = 0; btnr = 1; btnd = 0; sw = 16'h285A; 
        $display("T=%0t: Step 2 (ADD: 0x0 + 0x285A). Expected: %h", $time, EXP_R1);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); // Capture result
        btnc = 0;       // Deassert btnc
        
        check_result(EXP_R1, 2, "ADD");
        
        // XOR (L=1, R=1, D=1 -> 1100)
        btnl = 1; btnr = 1; btnd = 1; sw = 16'h04C8;
        $display("T=%0t: Step 3 (XOR: 0x285A ^ 0x04C8). Expected: %h", $time, EXP_R2);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R2, 3, "XOR");

        // LSR (L=0, R=0, D=0 -> 0000)
        btnl = 0; btnr = 0; btnd = 0; sw = 16'h0005; 
        $display("T=%0t: Step 4 (LSR: 0x2C92 >> 5). Expected: %h", $time, EXP_R3);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R3, 4, "LSR");

        //  NOR (L=1, R=1, D=0 -> 1010)
        btnl = 1; btnr = 1; btnd = 0; sw = 16'hA085; 
        $display("T=%0t: Step 5 (NOR: 0x0164 NOR 0xA085). Expected: %h", $time, EXP_R4);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R4, 5, "NOR");

        // MULT (L=1, R=0, D=0 -> 0110)
        btnl = 1; btnr = 0; btnd = 0; sw = 16'h07FE; 
        $display("T=%0t: Step 6 (MULT: 0x5E1A * 0x07FE). Expected: %h", $time, EXP_R5);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R5, 6, "MULT");

        // LSL (L=0, R=0, D=1 -> 0001)
        btnl = 0; btnr = 0; btnd = 1; sw = 16'h0004; 
        $display("T=%0t: Step 7 (LSL: 0x13CC << 4). Expected: %h", $time, EXP_R6);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R6, 7, "LSL");

        // NAND (L=1, R=0, D=1 -> 1011)
        btnl = 1; btnr = 0; btnd = 1; sw = 16'hFA65; 
        $display("T=%0t: Step 8 (NAND: 0x3CC0 NAND 0xFA65). Expected: %h", $time, EXP_R7);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R7, 8, "NAND");

        // SUB (L=0, R=1, D=1 -> 0101)
        btnl = 0; btnr = 1; btnd = 1; sw = 16'hB2E4; 
        $display("T=%0t: Step 9 (SUB: 0xC7BF - 0xB2E4). Expected: %h", $time, EXP_R8);
        
        btnc = 1; 
        #(CLK_PERIOD); 
        @(posedge clk); 
        btnc = 0;
        
        check_result(EXP_R8, 9, "SUB");

        #100;
        $display("ALL TESTS PASSED SUCCESSFULLY.");
        $finish;
    end
endmodule