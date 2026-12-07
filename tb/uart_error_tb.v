`timescale 1ns/1ps

module uart_error_tb;

    reg clk;
    reg rst;
    reg rx;

    wire baud_tick_unused;
    wire oversample_tick;
    wire [7:0] data_out;
    wire rx_valid;
    wire framing_error;
    reg error_seen;

    baud_generator #(
        .CLK_FREQ(16000),
        .BAUD_RATE(100)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick_unused),
        .oversample_tick(oversample_tick)
    );

    uart_rx receiver (
        .clk(clk),
        .rst(rst),
        .oversample_tick(oversample_tick),
        .rx(rx),
        .data_out(data_out),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    task send_bit;
        input bit_value;
        begin
            rx = bit_value;
            #1600;
        end
    endtask

    initial begin
        $dumpfile("uart_error.vcd");
        $dumpvars(0, uart_error_tb);

        rst = 1'b1;
        rx = 1'b1;
        error_seen = 1'b0;

        repeat (5) @(posedge clk);
        rst = 1'b0;

        #100;

        send_bit(1'b0); // Start
        send_bit(1'b1); // bit 0
        send_bit(1'b0); // bit 1
        send_bit(1'b1); // bit 2
        send_bit(1'b0); // bit 3
        send_bit(1'b0); // bit 4
        send_bit(1'b1); // bit 5
        send_bit(1'b0); // bit 6
        send_bit(1'b1); // bit 7

        // Incorrect stop bit: LOW instead of HIGH.
        send_bit(1'b0);

        #100;

        if (error_seen)
            $display("PASS: framing error detected");
        else
            $display("FAIL: framing error was not detected");

        #100;
        $finish;
    end

    initial begin
        #30000;
        $display("TIMEOUT: error test did not finish");
        $finish;
    end

    always @(posedge clk) begin
        if (framing_error) begin
            error_seen <= 1'b1;
            $display("Framing error detected at time %0t", $time);
        end

        if (rx_valid)
            $display("Unexpected valid frame: 0x%02h", data_out);
    end

endmodule