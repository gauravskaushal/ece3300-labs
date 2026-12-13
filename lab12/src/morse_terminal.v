`timescale 1ns / 1ps

module morse_terminal(
    input clk,
    input btnC,
    input btn_reset_n,
    output UART_TX,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire b;
    wire dot, dash, lg, wg;
    wire shift, clear;
    wire [4:0] symbol;
    wire [2:0] symbol_count;
    reg  wg_delayed;
    wire [7:0] rom_addr, ascii;
    wire tx_full, write;
    reg  [7:0] last_char;

    button BTN_B (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnC),
        .debounced(b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    morse_decoder #(.UNIT(14_999_999)) DECODER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    assign shift = dot ^ dash;
    assign clear = lg | wg;

    shift_register #(.N(5)) SR (
        .clk(clk),
        .reset_n(btn_reset_n),
        .clear(clear),
        .shift(shift),
        .SI(dash),
        .Q(symbol)
    );

    udl_counter #(.BITS(3)) COUNTER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(shift | clear),
        .up(1'b1),
        .load((symbol_count == 3'd5) | clear),
        .D(3'd0),
        .Q(symbol_count)
    );

    always @(posedge clk, negedge btn_reset_n)
    begin
        if (!btn_reset_n)
            wg_delayed <= 1'b0;
        else
            wg_delayed <= wg;
    end

    assign rom_addr = wg ? 8'b1110_0000 : {symbol_count, symbol};

    synch_rom ROM (
        .clk(clk),
        .addr(rom_addr),
        .data(ascii)
    );

    assign write = ~tx_full & ((clear & (symbol_count != 0)) | wg_delayed);

    uart #(.DBIT(8), .SB_TICK(16)) UART0 (
        .clk(clk),
        .reset_n(btn_reset_n),
        .r_data(),
        .rd_uart(1'b0),
        .rx_empty(),
        .rx(1'b1),
        .w_data(ascii),
        .wr_uart(write),
        .tx_full(tx_full),
        .tx(UART_TX),
        .TIMER_FINAL_VALUE(11'd650)
    );

    always @(posedge clk, negedge btn_reset_n)
    begin
        if (!btn_reset_n)
            last_char <= 8'h00;
        else if (write)
            last_char <= ascii;
    end

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({1'b1, last_char[3:0], 1'b1}),
        .I1({1'b1, last_char[7:4], 1'b1}),
        .I2({1'b1, 3'b000, symbol[0], 1'b1}),
        .I3({1'b1, 3'b000, symbol[1], 1'b1}),
        .I4({1'b1, 3'b000, symbol[2], 1'b1}),
        .I5({1'b1, 3'b000, symbol[3], 1'b1}),
        .I6({1'b1, 3'b000, symbol[4], 1'b1}),
        .I7({1'b1, 1'b0, symbol_count, 1'b1}),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );
endmodule
