`timescale 1ns / 1ps

module counter_application(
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

    wire up_pulse, down_pulse;
    wire up, enable;
    wire [7:0] count;
    wire [11:0] bcd;

    button BTN_UP (
        .clk(clk),
        .in(btnU),
        .out(up_pulse)
    );

    button BTN_DOWN (
        .clk(clk),
        .in(btnD),
        .out(down_pulse)
    );

    assign up = up_pulse & ~down_pulse;
    assign enable = up_pulse | down_pulse | btnC;

    udl_counter #(.BITS(8)) COUNTER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(enable),
        .up(up),
        .load(btnC),
        .D(SW[7:0]),
        .Q(count)
    );

    bin2bcd B2B (
        .bin(count),
        .bcd(bcd)
    );

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({1'b1, bcd[3:0], 1'b1}),
        .I1({1'b1, bcd[7:4], 1'b1}),
        .I2({1'b1, bcd[11:8], 1'b1}),
        .I3(6'b0),
        .I4(6'b0),
        .I5(6'b0),
        .I6(6'b0),
        .I7(6'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
