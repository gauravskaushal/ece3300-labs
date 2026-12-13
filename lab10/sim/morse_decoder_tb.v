`timescale 1ns / 1ps

module morse_decoder_tb;

    reg clk, reset_n, b;
    wire dot, dash, lg, wg;

    morse_decoder #(.UNIT(9)) uut (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    localparam T = 10;
    localparam U = 10 * T;

    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    always @(posedge clk)
    begin
        if (dot)  $display("%0t: dot", $time);
        if (dash) $display("%0t: dash", $time);
        if (lg)   $display("%0t: letter gap", $time);
        if (wg)   $display("%0t: word gap", $time);
    end

    task send_dot;  begin b = 1; #(1 * U); b = 0; #(1 * U); end endtask
    task send_dash; begin b = 1; #(3 * U); b = 0; #(1 * U); end endtask
    task letter_gap; begin #(2 * U); end endtask
    task word_gap;   begin #(6 * U); end endtask

    initial
    begin
        reset_n = 0;
        b = 0;
        #(T + 2) reset_n = 1;
        #(2 * U);

        send_dot; send_dash; letter_gap;

        send_dash; send_dot; send_dot; send_dot; letter_gap;

        send_dash; send_dot; send_dash; send_dot; word_gap;

        send_dot; send_dot; send_dot; word_gap;

        $stop;
        $finish;
    end
endmodule
