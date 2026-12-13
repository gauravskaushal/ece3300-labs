`timescale 1ns / 1ps

module morse_to_ascii_tb;

    reg clk, reset_n, btnC, btnD;
    wire [1:0] LED;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    morse_to_ascii uut (
        .clk(clk),
        .btnC(btnC),
        .btnD(btnD),
        .btn_reset_n(reset_n),
        .LED(LED),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    defparam uut.BTN_B.DD0.T0.FINAL_VALUE    = 19;
    defparam uut.BTN_READ.DD0.T0.FINAL_VALUE = 19;
    defparam uut.DECODER.UNIT                = 199;
    defparam uut.DRV.FINAL_VALUE             = 9;

    localparam T = 10;
    localparam U = 200 * T;

    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    task dot;  begin btnC = 1; #(1 * U); btnC = 0; #(1 * U); end endtask
    task dash; begin btnC = 1; #(3 * U); btnC = 0; #(1 * U); end endtask
    task letter_gap; begin #(2 * U); end endtask
    task word_gap;   begin #(6 * U); end endtask

    task read_one;
    begin
        $display("FIFO output: %s  (hex %h)", uut.fifo_out, uut.fifo_out);
        btnD = 1; #(1000 * T);
        btnD = 0; #(1000 * T);
    end
    endtask

    initial
    begin
        reset_n = 0;
        btnC = 0;
        btnD = 0;
        #(2 * T) reset_n = 1;
        #(U);

        dot; dot; dot; letter_gap;
        dash; dash; dash; letter_gap;
        dot; dot; dot; word_gap;

        while (!LED[0])
            read_one;

        $stop;
        $finish;
    end
endmodule
