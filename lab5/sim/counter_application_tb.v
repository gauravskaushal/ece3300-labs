`timescale 1ns / 1ps

module counter_application_tb;

    reg clk, btn_reset_n, btnC;
    reg [15:0] SW;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    integer errors, value;

    counter_application uut (
        .clk(clk),
        .SW(SW),
        .btnU(1'b0),
        .btnD(1'b0),
        .btnC(btnC),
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

    task check(input integer expected, input [8*20-1:0] what);
    begin
        scan;
        value = shown[2] * 100 + shown[1] * 10 + shown[0];
        if (value != expected || lit !== 8'b0000_0111)
        begin
            errors = errors + 1;
            $display("FAIL  %0s: display = %0d, expected %0d", what, value, expected);
        end
        else
            $display("PASS  %0s: display = %0d", what, value);
    end
    endtask

    task press_up;
    begin
        force uut.up_pulse = 1'b1;
        @(negedge clk);
        release uut.up_pulse;
    end
    endtask

    task press_down;
    begin
        force uut.down_pulse = 1'b1;
        @(negedge clk);
        release uut.down_pulse;
    end
    endtask

    task press_load;
    begin
        btnC = 1'b1;
        @(negedge clk);
        btnC = 1'b0;
    end
    endtask

    initial
    begin
        errors = 0;
        btnC = 0;
        SW = 16'b0;
        btn_reset_n = 0;
        #(2 * T) btn_reset_n = 1;

        check(0, "after reset");
        SW = 16'd250;
        check(0, "switches only");
        press_load;
        check(250, "load 250");
        repeat (5) press_up;
        check(255, "up x5");
        press_up;
        check(0, "up wraps");
        press_down;
        check(255, "down wraps");
        SW = 16'd9;
        press_load;
        check(9, "load 9");
        press_down;
        check(8, "down");

        force uut.up_pulse = 1'b1;
        force uut.down_pulse = 1'b1;
        @(negedge clk);
        release uut.up_pulse;
        release uut.down_pulse;
        check(7, "up+down together");

        btn_reset_n = 0;
        #(T) btn_reset_n = 1;
        check(0, "reset");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
