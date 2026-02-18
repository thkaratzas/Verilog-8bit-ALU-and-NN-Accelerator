// Καρατζάς Αθανάσιος ΑΕΜ: 10514
module alu (
  input  [31:0] op1,
  input  [31:0] op2,
  input  [3:0]  alu_op,
  output reg [31:0] result,
  output reg zero,
  output reg ovf
);

  parameter [3:0] ALUOP_AND  = 4'b1000;
  parameter [3:0] ALUOP_OR   = 4'b1001;
  parameter [3:0] ALUOP_NOR  = 4'b1010;
  parameter [3:0] ALUOP_NAND = 4'b1011;
  parameter [3:0] ALUOP_XOR  = 4'b1100;
  parameter [3:0] ALUOP_ADD  = 4'b0100;
  parameter [3:0] ALUOP_SUB  = 4'b0101;
  parameter [3:0] ALUOP_MUL  = 4'b0110;
  parameter [3:0] ALUOP_LSR  = 4'b0000;
  parameter [3:0] ALUOP_LSL  = 4'b0001;
  parameter [3:0] ALUOP_ASR  = 4'b0010;
  parameter [3:0] ALUOP_ASL  = 4'b0011;

  reg signed [63:0] full_result;

  always @(*) begin
    ovf = 0;      
    result = 0;    

    case (alu_op)
      ALUOP_AND:  result = op1 & op2;
      ALUOP_OR:   result = op1 | op2;
      ALUOP_NOR:  result = ~(op1 | op2);
      ALUOP_NAND: result = ~(op1 & op2);
      ALUOP_XOR:  result = op1 ^ op2;

      ALUOP_ADD: begin
        result = $signed(op1) + $signed(op2);
        ovf = (~(op1[31] ^ op2[31])) & (op1[31] ^ result[31]);
      end

      ALUOP_SUB: begin
        result = $signed(op1) - $signed(op2);
        ovf = (op1[31] ^ op2[31]) & (op1[31] ^ result[31]);
      end

      ALUOP_MUL: begin
        full_result = $signed(op1) * $signed(op2);
        result = full_result[31:0];
        ovf = (full_result[63:32] != {32{full_result[31]}});
      end

      ALUOP_LSR: result = op1 >> op2;
      ALUOP_LSL: result = op1 << op2;
      ALUOP_ASR: result = $signed(op1) >>> op2;
      ALUOP_ASL: result = $signed(op1) <<< op2;
    endcase

   
    zero = (result == 32'b0);
  end

endmodule