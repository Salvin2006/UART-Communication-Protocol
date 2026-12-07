`timescale 1ns/1ps

module uart_loopback_tb;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;
    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    uart_top #(
        .CLK_FREQ(16000),
        .BAUD_RATE(100)
    ) dut (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx(tx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, uart_loopback_tb);

        rst = 1'b1;
        tx_start = 1'b0;
        tx_data = 8'h00;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        @(negedge clk);
        tx_data = 8'h41;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        wait (rx_valid == 1'b1);

        if (rx_data == 8'h41 && framing_error == 1'b0)
            $display("PASS: transmitted 0x41, received 0x%02h", rx_data);
        else
            $display("FAIL: received 0x%02h, framing_error=%b",
                     rx_data, framing_error);

        repeat (20) @(posedge clk);
        $finish;
    end

    initial begin
        #50000;
        $display("TIMEOUT: loopback test did not finish");
        $finish;
    end

endmodule