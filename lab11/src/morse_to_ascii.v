`timescale 1ns / 1ps

module morse_to_ascii(
    input clk,
    input btnC,
    input btnD,
    input btn_reset_n,
    output [1:0] LED,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire b, read_pulse;
    wire dot, dash, lg, wg;
    wire shift, clear;
    wire [4:0] symbol;
    wire [2:0] symbol_count;
    reg  wg_delayed;
    wire [7:0] rom_addr, ascii;
    wire [7:0] fifo_out;
    wire full, empty, write;

    button BTN_B (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnC),
        .debounced(b),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    button BTN_READ (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnD),
        .debounced(),
        .p_edge(read_pulse),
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

    assign write = ~full & ((clear & (symbol_count != 0)) | wg_delayed);

    fifo #(.WIDTH(8), .DEPTH(16)) FIFO (
        .clk(clk),
        .reset_n(btn_reset_n),
        .din(ascii),
        .we(write),
        .re(read_pulse),
        .dout(fifo_out),
        .full(full),
        .empty(empty)
    );

    sseg_driver DRV (
        .clk(clk),
        .reset_n(btn_reset_n),
        .I0({~empty, fifo_out[3:0], 1'b1}),
        .I1({~empty, fifo_out[7:4], 1'b1}),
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

    assign LED[0] = empty;
    assign LED[1] = full;
endmodule
