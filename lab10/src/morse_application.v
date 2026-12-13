`timescale 1ns / 1ps

module morse_application(
    input clk,
    input btnC,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire b;
    wire dot, dash, lg, wg;
    wire shift;
    wire [4:0] symbols;
    wire [2:0] count;

    button BTN (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnC),
        .debounced(b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    morse_decoder #(.UNIT(4_999_999)) DECODER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    assign shift = dot ^ dash;

    shift_register #(.N(5)) SR (
        .clk(clk),
        .reset_n(btn_reset_n),
        .shift(shift),
        .SI(dash),
        .Q(symbols)
    );

    udl_counter #(.BITS(3)) COUNTER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(shift),
        .up(1'b1),
        .load(count == 3'd5),
        .D(3'd0),
        .Q(count)
    );

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({1'b1, 3'b000, symbols[0], 1'b1}),
        .I1({1'b1, 3'b000, symbols[1], 1'b1}),
        .I2({1'b1, 3'b000, symbols[2], 1'b1}),
        .I3({1'b1, 3'b000, symbols[3], 1'b1}),
        .I4({1'b1, 3'b000, symbols[4], 1'b1}),
        .I5(6'b0),
        .I6(6'b0),
        .I7({1'b1, 1'b0, count, 1'b1}),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
