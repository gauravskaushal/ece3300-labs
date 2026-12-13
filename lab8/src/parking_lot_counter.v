`timescale 1ns / 1ps

module parking_lot_counter(
    input clk,
    input btnL,
    input btnR,
    input btn_reset_n,
    output [1:0] LED,
    output [6:0] sseg,
    output [7:0] AN,
    output DP
    );

    wire a, b;
    wire car_enter, car_exit;
    wire count_up, count_down;
    wire [7:0] count;
    wire [11:0] bcd;

    debouncer_delayed DB_A (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnL),
        .debounced(a)
    );

    debouncer_delayed DB_B (
        .clk(clk),
        .reset_n(btn_reset_n),
        .noisy(btnR),
        .debounced(b)
    );

    parking_lot_fsm FSM (
        .clk(clk),
        .reset_n(btn_reset_n),
        .a(a),
        .b(b),
        .car_enter(car_enter),
        .car_exit(car_exit)
    );

    assign count_up   = car_enter & (count != 8'd255);
    assign count_down = car_exit  & (count != 8'd0);

    udl_counter #(.BITS(8)) COUNTER (
        .clk(clk),
        .reset_n(btn_reset_n),
        .enable(count_up | count_down),
        .up(count_up),
        .load(1'b0),
        .D(8'd0),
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

    assign LED[1] = a;
    assign LED[0] = b;
endmodule
