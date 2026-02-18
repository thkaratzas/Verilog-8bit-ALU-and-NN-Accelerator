// Καρατζάς Αθανάσιος ΑΕΜ: 10514
`timescale 1ns/1ps

module tb_nn;

function [31:0] nn_model (input [31:0] input_1, input [31:0] input_2);

    // Internal variables
    reg [7:0] ROM [0:511];
    reg [31:0] inter1, inter2;
    reg [63:0] mul1, mul2, mac1, mac2, mul3, mul4, mac3, mac4;
    
    reg ovf_mul1, ovf_mul2, ovf_mul3, ovf_mul4, ovf_mac1, ovf_mac2, ovf_mac3, ovf_mac4, ovf_sb;

    reg [31:0] weight1, weight2, weight3, weight4, bias1, bias2, bias3;
    reg [31:0] shift_bias1, shift_bias2, shift_bias3;
    reg [63:0] result;
    integer addr;

    begin
        addr = 8;
        //     Load the rom.data file  
        $readmemb("rom_bytes.data", ROM);

        //     Pre-processing layer    
        shift_bias1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        shift_bias2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;

        inter1 = $signed(input_1) >>> shift_bias1; 

        inter2 = $signed(input_2) >>> shift_bias2;

        //  Neural Network Input Layer   
        // Load weights and biases from ROM
        weight1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        bias1 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;

        weight2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        bias2 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;

        // Neuron calculations
        mul1 = $signed({{32{inter1[31]}}, inter1}) * $signed({{32{weight1[31]}}, weight1});
        ovf_mul1 = (mul1[63:32] != {32{mul1[31]}})? 1'b1 : 1'b0;
         
        mac1 = $signed({{32{mul1[31]}}, mul1[31:0]}) + $signed({{32{bias1[31]}}, bias1});
        ovf_mac1 = (mac1[63:32] != {32{mac1[31]}})? 1'b1 : 1'b0;

        mul2 = $signed({{32{inter2[31]}}, inter2}) * $signed({{32{weight2[31]}}, weight2});
        ovf_mul2 = (mul2[63:32] != {32{mul2[31]}})? 1'b1 : 1'b0;

        mac2 = $signed({{32{mul2[31]}}, mul2[31:0]}) + $signed({{32{bias2[31]}}, bias2});
        ovf_mac2 = (mac2[63:32] != {32{mac2[31]}})? 1'b1 : 1'b0;

        // -----    Neural Network Output Layer    -----
        // Load weights and bias from ROM
        weight3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        weight4 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        bias3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;

        // Neuron calculation
        mul3 = $signed({{32{mac1[31]}}, mac1[31:0]}) * $signed({{32{weight3[31]}}, weight3});
        ovf_mul3 = (mul3[63:32] != {32{mul3[31]}})? 1'b1 : 1'b0;

        mul4 = $signed({{32{mac2[31]}}, mac2[31:0]}) * $signed({{32{weight4[31]}}, weight4});
        ovf_mul4 = (mul4[63:32] != {32{mul4[31]}})? 1'b1 : 1'b0;

        mac3 = $signed({{32{mul3[31]}}, mul3[31:0]}) + $signed({{32{bias3[31]}}, bias3});
        ovf_mac3 = (mac3[63:32] != {32{mac3[31]}})? 1'b1 : 1'b0;

        mac4 = $signed({{32{mul4[31]}}, mul4[31:0]}) + $signed({{32{mac3[31]}}, mac3[31:0]});
        ovf_mac4 = (mac4[63:32] != {32{mac4[31]}})? 1'b1 : 1'b0;

        // -----    Post-processing layer   -----
        shift_bias3 = {ROM[addr], ROM[addr + 1], ROM[addr + 2], ROM[addr + 3]};
        addr = addr + 4;
        result = $signed(mac4[31:0]) <<< shift_bias3;

        // -----    Overflow check and final output   -----
        ovf_sb = (result[63:32] != {32{result[31]}})? 1'b1 : 1'b0;

        if (ovf_mul1 | ovf_mul2 | ovf_mul3 | ovf_mul4 | ovf_mac1 | ovf_mac2 | ovf_mac3 | ovf_mac4 | ovf_sb) begin
            // If overflow occurred in any operation, set result the max value
            nn_model = 32'hFFFFFFFF;
        end
        else
        begin
            // Return the final output
            nn_model = result[31:0];
        end
    end
endfunction

    reg clk;
    reg resetn;
    reg enable;
    reg  signed [31:0] input_1;
    reg  signed [31:0] input_2;

    wire signed [31:0] final_output;
    wire total_ovf;
    wire total_zero;

    nn dut (
        .input_1     (input_1),
        .input_2     (input_2),
        .clk         (clk),
        .resetn      (resetn),
        .enable      (enable),
        .final_output(final_output),
        .total_ovf   (total_ovf),
        .total_zero  (total_zero),
        .ovf_fsm_stage(),
        .zero_fsm_stage()
    );
    initial clk = 0;
    always #5 clk = ~clk;
    reg signed [31:0] ref_out;

    integer pass_cnt;
    integer total_cnt;
    integer i;
    task run_test(input signed [31:0] a, input signed [31:0] b);
    begin
        input_1 = a;
        input_2 = b;

        ref_out = nn_model(a, b);

        // wait for DUT pipeline
        // (FSM: LOAD -> PRE -> IN -> OUT -> POST)
        repeat (6) @(posedge clk);

        total_cnt = total_cnt + 1;

        if (final_output !== ref_out) begin
            $display("MISMATCH @ t=%0t | in1=%0d in2=%0d | DUT=%0d REF=%0d",
                     $time, a, b, final_output, ref_out);
        end else begin
            pass_cnt = pass_cnt + 1;
        end
    end
    endtask


    initial begin
      $dumpfile("tb_nn.vcd");
        $dumpvars(0, tb_nn);
        pass_cnt  = 0;
        total_cnt = 0;

        // init
        input_1 = 0;
        input_2 = 0;
        enable  = 0;
        resetn  = 0;

        // reset
        repeat (3) @(posedge clk);
        resetn = 1;
        enable = 1;

        // wait for weights loading
        repeat (15) @(posedge clk);

    
        for (i = 0; i < 100; i = i + 1) begin

            // 1) range [-4096, 4095]
            run_test(
                $urandom_range(-4096, 4095),
                $urandom_range(-4096, 4095)
            );

            // 2) positive overflow stress
            run_test(
                $urandom_range(32'sh3FFFFFFF, 32'sh7FFFFFFF),
                $urandom_range(32'sh3FFFFFFF, 32'sh7FFFFFFF)
            );

            // 3) negative overflow stress
            run_test(
                $urandom_range(32'sh80000000, 32'shC0000000),
                $urandom_range(32'sh80000000, 32'shC0000000)
            );
        end

      
        $display("RESULT: %0d PASS / %0d TEST CASES",
                 pass_cnt, total_cnt);

        $finish;
    end

endmodule