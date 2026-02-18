 // Καρατζάς Αθανάσιος ΑΕΜ: 10514
 module alu_op_0(
    input btnl,
    input btnr,
    input btnd,
    output [3:0] alu_op
);

wire btnl_not, btnd_not;
wire t0, t1, t2;

not U1(btnl_not, btnl);
and U2(t0, btnl_not, btnd);
and U3(t1, btnl, btnr);
not U4(btnd_not, btnd);
and U5(t2, t1, btnd_not);
or U6(alu_op[0], t2, t1);

 endmodule

module alu_op_1(

    input btnl,
    input btnr,
    input btnd,
    output [3:0] alu_op
);

wire btnr_not, btnd_not, t0;

not U1(btnr_not, btnr);
not U2(btnd_not, btnd);
or U3(t0, btnd_not, btnr_not);
and U4(alu_op[1], btnl, t0);

endmodule


module alu_op_2(
    input btnl,
    input btnr,
    input btnd,
    output [3:0] alu_op

);

wire btnl_not, and1, and2, xor1, not2;

not (btnl_not, btnl);
xor (xor1, btnd, btnr);
not (not2, xor1);
and (and1, btnl_not, btnr);
and (and2, not2, btnl);
or (alu_op[2], and1, and2);

endmodule

module alu_op_3(
    input btnl,
    input btnr,
    input btnd,
    output [3:0] alu_op
);

wire and1, and2;
and (and1, btnl, btnr);
and (and2, btnl, btnd);
or (alu_op[3], and1, and2);

endmodule