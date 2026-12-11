`timescale 1ns/1ps

module uart_tx_tb;

    reg        clk;
    reg        rst;
    reg        enable;
    reg  [7:0] din;
    wire       tx;

    uart_tx uut (
        .clk    (clk),
        .rst    (rst),
        .enable (enable),
        .din    (din),
        .tx      (tx)
    );

    // 100 MHz clock
    always #5 clk = ~clk;

    initial begin

        // Initial values
        clk    = 0;
        rst    = 1;
        enable = 0;
        din    = 8'b10101010;

        // Reset
        #20;
        rst = 0;

        // Start transmission
        #10;
        enable = 1;

        // Keep enable HIGH during complete transmission
        // 10 bits × 104.17 us ≈ 1.042 ms
        #1100000;

        // Stop transmission
        enable = 0;

        #100;

        $finish;

    end

  
    initial begin
        $monitor("Time=%0t | rst=%b | enable=%b | din=%b | tx=%b",
                 $time, rst, enable, din, tx);
    end

endmodule
