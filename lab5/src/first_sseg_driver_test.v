`timescale 1ns / 1ps

module first_sseg_driver_test(
    input clk,
    input [15:0] SW,
    input btnU,
    input btnD,
    input btnC,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire done;
    wire [2:0] X;

    timer_parameter #(.FINAL_VALUE(49_999)) TIMER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(1'b1),
        .done(done)
    );

    udl_counter #(.BITS(3)) COUNTER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(done),
        .up(1'b1),
        .load(1'b0),
        .D(3'b000),
        .Q(X)
    );

    first_sseg_driver DRV (
        .active_digit(X),
        .num({1'b0, X}),
        .DP_ctrl(1'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
