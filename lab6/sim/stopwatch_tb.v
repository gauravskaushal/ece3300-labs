`timescale 1ns / 1ps

module stopwatch_tb;

    reg clk, btnC, btn_reset_n;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    integer errors;

    stopwatch uut (
        .clk(clk),
        .btnC(btnC),
        .btn_reset_n(btn_reset_n),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    defparam uut.TIMER.FINAL_VALUE = 9;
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

    task check_display(input [23:0] expected);
    begin
        scan;
        if ({shown[5], shown[4], shown[3], shown[2], shown[1], shown[0]} !== expected ||
            lit !== 8'b0011_1111 || dots !== 8'b0001_0100)
        begin
            errors = errors + 1;
            $display("FAIL  display = %h%h.%h%h.%h%h, expected %h%h.%h%h.%h%h",
                     shown[5], shown[4], shown[3], shown[2], shown[1], shown[0],
                     expected[23:20], expected[19:16], expected[15:12],
                     expected[11:8], expected[7:4], expected[3:0]);
        end
        else
            $display("PASS  display = %h%h.%h%h.%h%h",
                     shown[5], shown[4], shown[3], shown[2], shown[1], shown[0]);
    end
    endtask

    task press_center;
    begin
        force uut.start_pause = 1'b1;
        @(negedge clk);
        release uut.start_pause;
        @(negedge clk);
    end
    endtask

    initial
    begin
        errors = 0;
        btnC = 0;
        btn_reset_n = 0;
        #(2 * T) btn_reset_n = 1;

        $display("-- after reset, not running --");
        check_display(24'h00_00_00);
        repeat (500) @(negedge clk);
        check_display(24'h00_00_00);

        $display("-- start, run to 00.59.99, pause --");
        press_center;
        wait (uut.M1 == 0 && uut.M0 == 0 && uut.S1 == 5 && uut.S0 == 9 && uut.F1 == 9 && uut.F0 == 9);
        @(negedge clk);
        press_center;
        check_display(24'h00_59_99);

        $display("-- paused: time must not change --");
        repeat (1000) @(negedge clk);
        check_display(24'h00_59_99);

        $display("-- resume for one tick: minute rolls over --");
        press_center;
        wait (uut.M0 == 1);
        @(negedge clk);
        press_center;
        check_display(24'h01_00_00);

        $display("-- run to 59.59.99 and wrap to 00.00.00 --");
        press_center;
        wait (uut.M1 == 5 && uut.M0 == 9 && uut.S1 == 5 && uut.S0 == 9 && uut.F1 == 9 && uut.F0 == 9);
        @(negedge clk);
        press_center;
        check_display(24'h59_59_99);
        press_center;
        wait (uut.F0 == 0);
        @(negedge clk);
        press_center;
        check_display(24'h00_00_00);

        $display("-- reset --");
        press_center;
        repeat (300) @(negedge clk);
        btn_reset_n = 0;
        #(T) btn_reset_n = 1;
        check_display(24'h00_00_00);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
