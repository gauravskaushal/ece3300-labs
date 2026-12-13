`timescale 1ns / 1ps

module accumulator_tb;

    reg clk, btn_reset_n, btnD;
    reg [15:0] SW;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    integer errors;

    accumulator uut (
        .clk(clk),
        .SW(SW),
        .btnD(btnD),
        .btn_reset_n(btn_reset_n),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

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

    task press_and_check(input [3:0] expected);
    begin
        force uut.load = 1'b1;
        @(negedge clk);
        release uut.load;
        @(negedge clk);
        if (seg2hex(sseg) !== expected)
        begin
            errors = errors + 1;
            $display("FAIL  SW15 = %b  X = %h  display = %h, expected %h", SW[15], SW[3:0], seg2hex(sseg), expected);
        end
        else
            $display("PASS  SW15 = %b  X = %h  display = %h", SW[15], SW[3:0], seg2hex(sseg));
    end
    endtask

    initial
    begin
        errors = 0;
        btnD = 0;
        SW = 16'b0;
        btn_reset_n = 0;
        #(2 * T) btn_reset_n = 1;
        @(negedge clk);
        $display("After reset display = %h", seg2hex(sseg));

        SW = 16'h0005;
        press_and_check(4'h5);
        press_and_check(4'hA);
        press_and_check(4'hF);

        SW = 16'h8003;
        press_and_check(4'hC);
        press_and_check(4'h9);

        SW = 16'h0009;
        press_and_check(4'h2);

        repeat (5) @(negedge clk);
        if (seg2hex(sseg) !== 4'h2)
        begin
            errors = errors + 1;
            $display("FAIL  value changed without a press");
        end
        else
            $display("PASS  value holds at 2 with no press");

        btn_reset_n = 0;
        #(T) btn_reset_n = 1;
        @(negedge clk);
        if (seg2hex(sseg) !== 4'h0)
        begin
            errors = errors + 1;
            $display("FAIL  reset");
        end
        else
            $display("PASS  reset clears to 0");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TESTS FAILED", errors);
        $stop;
        $finish;
    end
endmodule
