`timescale 1ns / 1ps

module morse_terminal_tb;

    reg clk, reset_n, btnC;
    wire UART_TX;
    wire [6:0] sseg;
    wire [7:0] AN;
    wire DP;

    morse_terminal uut (
        .clk(clk),
        .btnC(btnC),
        .btn_reset_n(reset_n),
        .UART_TX(UART_TX),
        .sseg(sseg),
        .AN(AN),
        .DP(DP)
    );

    defparam uut.BTN_B.DD0.T0.FINAL_VALUE = 19;
    defparam uut.DECODER.UNIT             = 199;
    defparam uut.DRV.FINAL_VALUE          = 9;

    wire tick, rx_done;
    wire [7:0] received;

    timer_input #(.BITS(11)) BAUD (
        .clk(clk),
        .reset_n(reset_n),
        .enable(1'b1),
        .FINAL_VALUE(11'd650),
        .done(tick)
    );

    uart_rx #(.DBIT(8), .SB_TICK(16)) PC (
        .clk(clk),
        .reset_n(reset_n),
        .rx(UART_TX),
        .s_tick(tick),
        .rx_done_tick(rx_done),
        .rx_dout(received)
    );

    always @(posedge clk)
        if (rx_done)
            $display("%0t: terminal received '%s' (hex %h)", $time, received, received);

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

    initial
    begin
        reset_n = 0;
        btnC = 0;
        #(2 * T) reset_n = 1;
        #(U);

        dot; dot; dot; letter_gap;
        dash; dash; dash; letter_gap;
        dot; dot; dot; word_gap;

        #(5_000_000);
        $stop;
        $finish;
    end
endmodule
