`timescale 1ns / 1ps

module uart
    #(
        parameter DBIT = 8,
                  SB_TICK = 16
     )
    (
        input clk, reset_n,

        output [DBIT - 1: 0] r_data,
        input rd_uart,
        output rx_empty,
        input rx,

        input [DBIT - 1: 0] w_data,
        input wr_uart,
        output tx_full,
        output tx,

        input [10: 0] TIMER_FINAL_VALUE
    );

    wire tick;

    timer_input #(.BITS(11))baud_rate_generator (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .FINAL_VALUE(TIMER_FINAL_VALUE),
        .done(tick)
    );

    wire rx_done_tick;
    wire [DBIT - 1: 0] rx_dout;
    uart_rx #(.DBIT(DBIT), .SB_TICK(SB_TICK)) receiver(
        .clk(clk),
        .reset_n(reset_n),
        .rx(rx),
        .s_tick(tick),
        .rx_done_tick(rx_done_tick),
        .rx_dout(rx_dout)
    );

    fifo #(.WIDTH(DBIT), .DEPTH(16)) rx_FIFO (
        .clk(clk),
        .reset_n(reset_n),
        .din(rx_dout),
        .we(rx_done_tick),
        .re(rd_uart),
        .dout(r_data),
        .full(),
        .empty(rx_empty)
    );

    wire tx_fifo_empty, tx_done_tick;
    wire [DBIT - 1: 0] tx_din;
    uart_tx #(.DBIT(DBIT), .SB_TICK(SB_TICK)) transmitter(
        .clk(clk),
        .reset_n(reset_n),
        .tx_start(~tx_fifo_empty),
        .s_tick(tick),
        .tx_din(tx_din),
        .tx_done_tick(tx_done_tick),
        .tx(tx)
    );

    fifo #(.WIDTH(DBIT), .DEPTH(16)) tx_FIFO (
        .clk(clk),
        .reset_n(reset_n),
        .din(w_data),
        .we(wr_uart),
        .re(tx_done_tick),
        .dout(tx_din),
        .full(tx_full),
        .empty(tx_fifo_empty)
    );
endmodule
