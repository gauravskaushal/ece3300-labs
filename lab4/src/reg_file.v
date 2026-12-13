`timescale 1ns / 1ps

module reg_file
    #(parameter N = 7, BITS = 4)(
    input clk,
    input WE,
    input [N - 1:0] address_w,
    input [N - 1:0] address_r,
    input [BITS - 1:0] data_w,
    output [BITS - 1:0] data_r
    );

    wire [0:2 ** N - 1] write_sel;
    wire [0:2 ** N - 1] read_sel;
    wire [BITS - 1:0] Q [0:2 ** N - 1];

    decoder_generic #(.N(N)) WRITE_DEC (
        .w(address_w),
        .en(WE),
        .y(write_sel)
    );

    decoder_generic #(.N(N)) READ_DEC (
        .w(address_r),
        .en(1'b1),
        .y(read_sel)
    );

    genvar i;
    generate
        for (i = 0; i < 2 ** N; i = i + 1)
        begin : rows
            simple_register_load #(.N(BITS)) R (
                .clk(clk),
                .reset_n(1'b1),
                .load(write_sel[i]),
                .I(data_w),
                .Q(Q[i])
            );

            assign data_r = read_sel[i] ? Q[i] : {BITS{1'bz}};
        end
    endgenerate
endmodule
