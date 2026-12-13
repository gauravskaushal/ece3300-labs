`timescale 1ns / 1ps

module prior_encoder_test_tb;

    reg  [15:0] SW;
    wire [6:0]  sseg;
    wire [7:0]  AN;
    wire        DP;
    wire [15:14] LED;

    integer i, errors;
    reg [3:0] expected;

    prior_encoder_test uut (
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

    task check(input [15:0] switches, input [3:0] exp_value);
    begin
        SW = switches;
        #10;
        if (AN !== 8'b1111_1110 || seg2hex(sseg) !== exp_value)
        begin
            errors = errors + 1;
            $display("FAIL  SW = %b  shows %h, expected %h", SW, seg2hex(sseg), exp_value);
        end
        else
            $display("PASS  SW = %b  shows %h", SW, seg2hex(sseg));
    end
    endtask

    initial
    begin
        errors = 0;

        SW = 16'b0;
        #10;
        if (AN !== 8'b1111_1111)
        begin
            errors = errors + 1;
            $display("FAIL  no switches: digit should be off, AN = %b", AN);
        end
        else
            $display("PASS  no switches: digit off");

        for (i = 0; i < 16; i = i + 1)
            check(16'b1 << i, i);

        check(16'b0000_0010_0000_1001, 4'h9);
        check(16'b1000_0010_0000_1001, 4'hF);
        check(16'b0001_0010_0000_1001, 4'hC);
        check(16'b1111_1111_1111_1111, 4'hF);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
