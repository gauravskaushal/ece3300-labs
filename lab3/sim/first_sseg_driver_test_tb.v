`timescale 1ns / 1ps

module first_sseg_driver_test_tb;

    reg  [15:0] SW;
    wire [6:0]  sseg;
    wire [7:0]  AN;
    wire        DP;
    wire [15:14] LED;

    integer i, errors;

    first_sseg_driver_test uut (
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

    initial
    begin
        errors = 0;

        for (i = 0; i < 8; i = i + 1)
        begin
            SW = i;
            #10;
            if (AN !== ~(8'b1 << i) || seg2hex(sseg) !== i || DP !== 1'b1)
            begin
                errors = errors + 1;
                $display("FAIL  X = %0d  AN = %b  shows %h", i, AN, seg2hex(sseg));
            end
            else
                $display("PASS  X = %0d  AN = %b  digit %0d shows %h", i, AN, i, seg2hex(sseg));
        end

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
