`timescale 1ns / 1ps

module sseg_driver
    #(parameter FINAL_VALUE = 49_999)(
    input clk,
    input reset_n,
    input [5:0] I0, I1, I2, I3, I4, I5, I6, I7,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire done;
    wire [2:0] digit;
    wire [5:0] D_out;
    wire [0:7] dec;

    timer_parameter #(.FINAL_VALUE(FINAL_VALUE)) TIMER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .done(done)
    );

    udl_counter #(.BITS(3)) COUNTER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(done),
        .up(1'b1),
        .load(1'b0),
        .D(3'b000),
        .Q(digit)
    );

    mux_8x1_6bit MUX (
        .I0(I0), .I1(I1), .I2(I2), .I3(I3),
        .I4(I4), .I5(I5), .I6(I6), .I7(I7),
        .s(digit),
        .f(D_out)
    );

    decoder_generic #(.N(3)) DEC (
        .w(digit),
        .en(D_out[5]),
        .y(dec)
    );

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1)
        begin : an_map
            assign AN[i] = ~dec[i];
        end
    endgenerate

    hex2sseg H2S (
        .hex(D_out[4:1]),
        .sseg(sseg)
    );

    assign DP = D_out[0];
endmodule
