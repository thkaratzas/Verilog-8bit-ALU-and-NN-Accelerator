// Καρατζάς Αθανάσιος ΑΕΜ: 10514
module mac_unit (
    input  [31:0] op1,
    input  [31:0] op2,
    input  [31:0] op3,

    output [31:0] total_result,

    output        zero_mul,
    output        zero_add,
    output        ovf_mul,
    output        ovf_add
);


    localparam [3:0] ALUOP_ADD = 4'b0100;
    localparam [3:0] ALUOP_MUL = 4'b0110;


    wire [31:0] mul_result;
    wire [31:0] add_result;


    alu alu_mul (
        .op1    (op1),
        .op2    (op2),
        .alu_op (ALUOP_MUL),
        .result (mul_result),
        .zero   (zero_mul),
        .ovf    (ovf_mul)
    );


    alu alu_add (
        .op1    (mul_result),
        .op2    (op3),
        .alu_op (ALUOP_ADD),
        .result (add_result),
        .zero   (zero_add),
        .ovf    (ovf_add)
    );

    assign total_result = add_result;

endmodule