`timescale 1ns / 1ps

module stopwatch(
    input clk,
    input btnC,
    input btn_reset_n,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire start_pause;
    reg  running = 0;

    wire tick;
    wire [3:0] F0, F1, S0, M0;
    wire [2:0] S1, M1;
    wire done_F0, done_F1, done_S0, done_S1, done_M0, done_M1;
    wire en_F1, en_S0, en_S1, en_M0, en_M1;

    button BTN (
        .clk(clk),
        .in(btnC),
        .out(start_pause)
    );

    always @(posedge clk, negedge btn_reset_n)
    begin
        if (!btn_reset_n)
            running <= 1'b0;
        else if (start_pause)
            running <= ~running;
    end

    timer_parameter #(.FINAL_VALUE(999_999)) TIMER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(running),
        .done(tick)
    );

    BCD_counter HUNDREDTHS_ONES (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(tick),
        .done(done_F0),
        .Q(F0)
    );
    assign en_F1 = tick & done_F0;

    BCD_counter HUNDREDTHS_TENS (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(en_F1),
        .done(done_F1),
        .Q(F1)
    );
    assign en_S0 = en_F1 & done_F1;

    BCD_counter SECONDS_ONES (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(en_S0),
        .done(done_S0),
        .Q(S0)
    );
    assign en_S1 = en_S0 & done_S0;

    mod_counter_parameter #(.FINAL_VALUE(5)) SECONDS_TENS (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(en_S1),
        .Q(S1),
        .done(done_S1)
    );
    assign en_M0 = en_S1 & done_S1;

    BCD_counter MINUTES_ONES (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(en_M0),
        .done(done_M0),
        .Q(M0)
    );
    assign en_M1 = en_M0 & done_M0;

    mod_counter_parameter #(.FINAL_VALUE(5)) MINUTES_TENS (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(en_M1),
        .Q(M1),
        .done(done_M1)
    );

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({1'b1, F0, 1'b1}),
        .I1({1'b1, F1, 1'b1}),
        .I2({1'b1, S0, 1'b0}),
        .I3({1'b1, 1'b0, S1, 1'b1}),
        .I4({1'b1, M0, 1'b0}),
        .I5({1'b1, 1'b0, M1, 1'b1}),
        .I6(6'b0),
        .I7(6'b0),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
