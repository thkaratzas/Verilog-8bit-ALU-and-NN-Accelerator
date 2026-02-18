`timescale 1ns/1ps

module nn (
    input  [31:0] input_1,
    input  [31:0] input_2,
    input         clk,
    input         resetn,     // active-low
    input         enable,

    output reg [31:0] final_output,
    output reg        total_ovf,
    output reg        total_zero,
    output reg [2:0]  ovf_fsm_stage,
    output reg [2:0]  zero_fsm_stage
);

 
    localparam [2:0]
        S_DEACT = 3'b000,
        S_LOAD  = 3'b001,
        S_PRE   = 3'b010,
        S_IN    = 3'b011,
        S_OUT   = 3'b100,
        S_POST  = 3'b101,
        S_IDLE  = 3'b110;

    reg [2:0] state, next_state;

 
    reg        weights_loaded;
    reg [4:0]  load_counter;

    reg signed [31:0] inter_1, inter_2;
    reg signed [31:0] inter_3, inter_4;
    reg signed [31:0] inter_5;


    reg  [3:0]  raddr1, raddr2, raddr3, raddr4;
    reg  [3:0]  waddr1, waddr2;
    reg  [31:0] wdata1, wdata2;
    reg         wren;

    wire [31:0] rdata1, rdata2, rdata3, rdata4;

    regfile rf (
        .clk        (clk),
        .resetn     (resetn),
        .readReg1   (raddr1),
        .readReg2   (raddr2),
        .readReg3   (raddr3),
        .readReg4   (raddr4),
        .writeReg1  (waddr1),
        .writeReg2  (waddr2),
        .writeData1 (wdata1),
        .writeData2 (wdata2),
        .write      (wren),
        .readData1  (rdata1),
        .readData2  (rdata2),
        .readData3  (rdata3),
        .readData4  (rdata4)
    );

    
    reg [7:0] ROM [0:511];
    reg [8:0] rom_addr;

    initial begin
        $readmemb("rom_bytes.data", ROM);
    end

 
    localparam [3:0]
        ALUOP_ASR = 4'b0010,
        ALUOP_ASL = 4'b0011;


    wire [31:0] pre1_res, pre2_res, post_res;
    wire pre1_zero, pre2_zero, post_zero;
    wire pre1_ovf,  pre2_ovf,  post_ovf;

    alu alu_pre1 (
        .op1    (input_1),
        .op2    (rdata1),
        .alu_op (ALUOP_ASR),
        .result (pre1_res),
        .zero   (pre1_zero),
        .ovf    (pre1_ovf)
    );

    alu alu_pre2 (
        .op1    (input_2),
        .op2    (rdata2),
        .alu_op (ALUOP_ASR),
        .result (pre2_res),
        .zero   (pre2_zero),
        .ovf    (pre2_ovf)
    );

    alu alu_post (
        .op1    (inter_5),
        .op2    (rdata1),
        .alu_op (ALUOP_ASL),
        .result (post_res),
        .zero   (post_zero),
        .ovf    (post_ovf)
    );


    wire [31:0] mac1_res, mac2_res;
    wire mac1_om, mac1_oa, mac2_om, mac2_oa;
    wire mac1_zm, mac1_za, mac2_zm, mac2_za;

    mac_unit mac_in1 (
        .op1(inter_1),
        .op2(rdata1),
        .op3(rdata2),
        .total_result(mac1_res),
        .ovf_mul(mac1_om),
        .ovf_add(mac1_oa),
        .zero_mul(mac1_zm),
        .zero_add(mac1_za)
    );

    mac_unit mac_in2 (
        .op1(inter_2),
        .op2(rdata3),
        .op3(rdata4),
        .total_result(mac2_res),
        .ovf_mul(mac2_om),
        .ovf_add(mac2_oa),
        .zero_mul(mac2_zm),
        .zero_add(mac2_za)
    );

    wire [31:0] t_res, mac_out_res;
    wire t_om, t_oa, mo_om, mo_oa;
    wire t_zm, t_za, mo_zm, mo_za;

    mac_unit mac_t (
        .op1(inter_3),
        .op2(rdata1),
        .op3(rdata2),
        .total_result(t_res),
        .ovf_mul(t_om),
        .ovf_add(t_oa),
        .zero_mul(t_zm),
        .zero_add(t_za)
    );

    mac_unit mac_out (
        .op1(inter_4),
        .op2(rdata3),
        .op3(t_res),
        .total_result(mac_out_res),
        .ovf_mul(mo_om),
        .ovf_add(mo_oa),
        .zero_mul(mo_zm),
        .zero_add(mo_za)
    );


    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state          <= S_DEACT;
            weights_loaded <= 1'b0;
            load_counter   <= 5'd0;
            rom_addr       <= 9'd8;

            inter_1 <= 0; inter_2 <= 0;
            inter_3 <= 0; inter_4 <= 0;
            inter_5 <= 0;

            final_output   <= 32'sd0;
            total_ovf      <= 1'b0;
            total_zero     <= 1'b0;
            ovf_fsm_stage  <= 3'b111;
            zero_fsm_stage <= 3'b111;

            wren   <= 1'b0;
            waddr2 <= 4'd0;
            wdata2 <= 32'd0;
        end else begin
            state <= next_state;

            case (state)
                S_LOAD: begin
                    wren <= 1'b1;

                    if (load_counter == 0)
                        rom_addr <= 9'd8;

                    waddr1 <= load_counter[3:0];
                    wdata1 <= {ROM[rom_addr], ROM[rom_addr+1],
                               ROM[rom_addr+2], ROM[rom_addr+3]};

                    rom_addr     <= rom_addr + 4;
                    load_counter <= load_counter + 1;

                    waddr2 <= 4'd0;
                    wdata2 <= 32'd0;

                    if (load_counter == 5'd9) begin
                        weights_loaded <= 1'b1;
                        wren <= 1'b0;
                    end
                end

                S_PRE: begin
                    inter_1 <= pre1_res;
                    inter_2 <= pre2_res;
                end

                S_IN: begin
                    inter_3 <= mac1_res;
                    inter_4 <= mac2_res;
                end

                S_OUT: begin
                    inter_5 <= mac_out_res;
                end

                S_POST: begin
    if (total_ovf) begin
        final_output <= 32'shFFFFFFFF; // -1 (overflow saturation)
        total_zero   <= 1'b0;
    end else begin
        final_output <= inter_5;
        total_zero   <= (inter_5 == 32'sd0);
    end
end

                default: wren <= 1'b0;
            endcase
        end
    end


    always @(*) begin
        next_state = state;

        case (state)
            S_DEACT: if (resetn && enable)
                         next_state = weights_loaded ? S_PRE : S_LOAD;
            S_LOAD:  next_state = (load_counter == 5'd9) ? S_IDLE : S_LOAD;
            S_IDLE:  if (enable) next_state = S_PRE;
            S_PRE:   next_state = S_IN;
            S_IN:    next_state = S_OUT;
            S_OUT:   next_state = S_POST;
            S_POST:  next_state = S_IDLE;
            default: next_state = S_DEACT;
        endcase
    end


    always @(*) begin
        raddr1=0; raddr2=0; raddr3=0; raddr4=0;
        case (state)
            S_PRE:  begin raddr1=4'h0; raddr2=4'h1; end
            S_IN:   begin raddr1=4'h2; raddr2=4'h3;
                           raddr3=4'h4; raddr4=4'h5; end
            S_OUT:  begin raddr1=4'h6; raddr2=4'h8; raddr3=4'h7; end
            S_POST: begin raddr1=4'h9; end
        endcase
    end


    always @(posedge clk or negedge resetn) begin
        if (!resetn) begin
        end else begin
            if (!total_ovf) begin
                if ((state==S_PRE  && (pre1_ovf || pre2_ovf)) ||
                    (state==S_IN   && (mac1_om || mac1_oa || mac2_om || mac2_oa)) ||
                    (state==S_OUT  && (t_om || t_oa || mo_om || mo_oa)) ||
                    (state==S_POST && post_ovf)) begin
                        total_ovf <= 1'b1;
                        ovf_fsm_stage <= state;
                        final_output <= 32'hFFFFFFFF;
                end
            end
        end
    end

endmodule