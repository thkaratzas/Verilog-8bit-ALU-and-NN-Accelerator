// Καρατζάς Αθανάσιος ΑΕΜ: 10514
module calc(
    input clk,
    input btnc,
    input btnac,
    input btnl,
    input btnr,
    input btnd,
    input  [15:0] sw,
    output [15:0] led
);
  reg [15:0] accumulator = 16'b0;

  // accumulator update logic
  always @(posedge clk) begin
    if (btnac)
      accumulator <= 16'b0;
    else if (btnc)
      accumulator <= alu_result[15:0];
  end

  assign led = accumulator;

  wire [31:0] op1 = {{16{accumulator[15]}}, accumulator};
  wire [31:0] op2 = {{16{sw[15]}}, sw};

  // wires για alu_op bits
  wire alu_op0, alu_op1, alu_op2, alu_op3;
  wire [3:0] alu_op;

  // instantiation των 1-bit alu_op modules
  alu_op_0 U0(.btnl(btnl), .btnr(btnr), .btnd(btnd), .alu_op0(alu_op0));
  alu_op_1 U1(.btnl(btnl), .btnr(btnr), .btnd(btnd), .alu_op1(alu_op1));
  alu_op_2 U2(.btnl(btnl), .btnr(btnr), .btnd(btnd), .alu_op2(alu_op2));
  alu_op_3 U3(.btnl(btnl), .btnr(btnr), .btnd(btnd), .alu_op3(alu_op3));

  assign alu_op = {alu_op3, alu_op2, alu_op1, alu_op0};

  // wire για αποτέλεσμα ALU
  wire [31:0] alu_result;

  // instantiation ALU
  alu U1_alu(
    .op1(op1),
    .op2(op2),
    .alu_op(alu_op),
    .result(alu_result)
  );
endmodule