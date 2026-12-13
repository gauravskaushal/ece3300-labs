`timescale 1ns / 1ps

module vending_fsm_tb;

    reg clk, reset_n;
    reg c5, c10, c25, item_taken;
    wire dispense, r5, r10, r20;
    wire [5:0] inserted, change;

    vending_fsm uut (
        .clk(clk),
        .reset_n(reset_n),
        .c5(c5),
        .c10(c10),
        .c25(c25),
        .item_taken(item_taken),
        .dispense(dispense),
        .r5(r5),
        .r10(r10),
        .r20(r20),
        .inserted(inserted),
        .change(change)
    );

    localparam T = 10;
    always
    begin
        clk = 1'b0;
        #(T / 2);
        clk = 1'b1;
        #(T / 2);
    end

    task nickel;  begin c5 = 1;  @(negedge clk); c5 = 0;  repeat(2) @(negedge clk); end endtask
    task dime;    begin c10 = 1; @(negedge clk); c10 = 0; repeat(2) @(negedge clk); end endtask
    task quarter; begin c25 = 1; @(negedge clk); c25 = 0; repeat(2) @(negedge clk); end endtask

    task take;
    begin
        $display("inserted = %0d  change = %0d  dispense = %b  r5 = %b  r10 = %b  r20 = %b",
                 inserted, change, dispense, r5, r10, r20);
        item_taken = 1; @(negedge clk); item_taken = 0; repeat(2) @(negedge clk);
    end
    endtask

    initial
    begin
        reset_n = 0;
        {c5, c10, c25, item_taken} = 4'b0000;
        #2 reset_n = 1;
        @(negedge clk);

        quarter; take;
        nickel; nickel; nickel; nickel; nickel; take;
        dime; dime; nickel; take;
        nickel; quarter; take;
        dime; quarter; take;
        dime; nickel; quarter; take;
        dime; dime; quarter; take;
        dime; dime; dime; take;

        $stop;
        $finish;
    end
endmodule
