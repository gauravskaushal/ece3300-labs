`timescale 1ns / 1ps

module sseg_driver_test_tb;

    reg clk, btn_reset_n;
    reg [15:0] SW;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    integer errors;

    sseg_driver_test uut (
        .clk(clk),
        .SW(SW),
        .btnU(1'b0),
        .btnD(1'b0),
        .btnC(1'b0),
        .btn_reset_n(btn_reset_n),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    defparam uut.DRV.FINAL_VALUE = 9;

    localparam T = 10;
    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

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

    reg [3:0] shown [0:7];
    reg [7:0] lit, dots;
    integer k, n;

    task scan;
    begin
        lit = 0;
        dots = 0;
        for (k = 0; k < 8; k = k + 1)
            shown[k] = 4'hx;
        for (n = 0; n < 200; n = n + 1)
        begin
            @(negedge clk);
            for (k = 0; k < 8; k = k + 1)
                if (AN[k] == 1'b0)
                begin
                    lit[k] = 1'b1;
                    shown[k] = seg2hex(sseg);
                    if (DP == 1'b0)
                        dots[k] = 1'b1;
                end
        end
    end
    endtask

    task check(input [15:0] switches);
    begin
        SW = switches;
        scan;
        if (lit !== switches[7:0] || dots !== switches[15:8])
        begin
            errors = errors + 1;
            $display("FAIL  SW = %b  lit = %b  dots = %b", switches, lit, dots);
        end
        else
        begin
            for (k = 0; k < 8; k = k + 1)
                if (lit[k] && shown[k] !== k)
                    errors = errors + 1;
            $display("PASS  SW = %b  digits lit = %b  dots on = %b", switches, lit, dots);
        end
    end
    endtask

    initial
    begin
        errors = 0;
        SW = 16'b0;
        btn_reset_n = 0;
        #(2 * T) btn_reset_n = 1;

        check(16'b0000_0000_0000_0000);
        check(16'b0000_0000_0000_0001);
        check(16'b0000_0000_1000_1001);
        check(16'b0000_1000_1000_1001);
        check(16'b0000_0000_1111_1111);
        check(16'b1111_1111_1111_1111);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
