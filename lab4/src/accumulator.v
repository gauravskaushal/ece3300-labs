`timescale 1ns / 1ps

module accumulator(
    input clk,
    input [15:0] SW,
    input btnD,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire load;
    wire [3:0] sum;
    wire [3:0] Q;

    button BTN (
        .clk(clk),
        .in(btnD),
        .out(load)
    );

    adder_subtractor AS (
        .x(Q),
        .y(SW[3:0]),
        .add_n(SW[15]),
        .s(sum)
    );

    simple_register_load #(.N(4)) ACC (
        .clk(clk),
        .reset_n(btn_reset_n),
        .load(load),
        .I(sum),
        .Q(Q)
    );

    hex2sseg H2S (
        .hex(Q),
        .sseg(sseg)
    );

    assign AN = 8'b1111_1110;
    assign DP = 1'b1;
endmodule
