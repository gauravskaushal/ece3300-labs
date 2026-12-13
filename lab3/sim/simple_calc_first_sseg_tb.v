`timescale 1ns / 1ps

module simple_calc_first_sseg_tb;

    reg  [15:0] SW;
    wire [6:0]  sseg;
    wire [7:0]  AN;
    wire        DP;
    wire [15:14] LED;

    integer errors;
    reg [3:0] ones, tens, hundreds;

    simple_calc_first_sseg uut (
        .SW(SW),
        .sseg(sseg),
        .AN(AN),
        .DP(DP),
        .LED(LED)
    );

    function [3:0] seg2hex(input [6:0] s);
        case (s)
            7'b1000000: seg2hex = 4'h0;  7'b1111001: seg2hex = 4'h1;
            7'b0100100: seg2hex = 4'h2;  7'b0110000: seg2hex = 4'h3;
            7'b0011001: seg2hex = 4'h4;  7'b0010010: seg2hex = 4'h5;
            7'b0000010: seg2hex = 4'h6;  7'b1111000: seg2hex = 4'h7;
            7'b0000000: seg2hex = 4'h8;  7'b0010000: seg2hex = 4'h9;
            7'b0001000: seg2hex = 4'hA;  7'b0000011: seg2hex = 4'hB;
            7'b1000110: seg2hex = 4'hC;  7'b0100001: seg2hex = 4'hD;
            7'b0000110: seg2hex = 4'hE;  7'b0001110: seg2hex = 4'hF;
            default:    seg2hex = 4'hx;
        endcase
    endfunction

    task run(input [1:0] op, input [3:0] x, input [3:0] y,
             input integer expected, input [1:0] exp_leds, input check_leds);
        integer shown;
    begin
        SW = {op, 4'b0000, 2'b00, y, x};  #10; ones     = seg2hex(sseg);
        SW = {op, 4'b0000, 2'b01, y, x};  #10; tens     = seg2hex(sseg);
        SW = {op, 4'b0000, 2'b10, y, x};  #10; hundreds = seg2hex(sseg);
        shown = hundreds * 100 + tens * 10 + ones;

        if (shown != expected || (check_leds && LED !== exp_leds))
        begin
            errors = errors + 1;
            $display("FAIL  op = %b  X = %0d  Y = %0d  shows %0d (expected %0d)  LED15 = %b  LED14 = %b",
                     op, x, y, shown, expected, LED[15], LED[14]);
        end
        else
            $display("PASS  op = %b  X = %0d  Y = %0d  shows %0d  LED15 = %b  LED14 = %b",
                     op, x, y, shown, LED[15], LED[14]);
    end
    endtask

    initial
    begin
        errors = 0;

        run(2'b10, 4'd15, 4'd15, 225, 2'b00, 0);
        run(2'b10, 4'd12, 4'd9,  108, 2'b00, 0);
        run(2'b00, 4'd9,  4'd7,  0,   2'b01, 1);
        run(2'b00, 4'd5,  4'd3,  8,   2'b10, 1);
        run(2'b00, 4'd2,  4'd3,  5,   2'b00, 1);
        run(2'b01, 4'd9,  4'd4,  5,   2'b11, 1);
        run(2'b01, 4'd4,  4'd9,  5,   2'b10, 1);
        run(2'b01, 4'd7,  4'd7,  0,   2'b01, 1);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
