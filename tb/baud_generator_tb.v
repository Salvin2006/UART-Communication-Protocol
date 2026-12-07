`timescale 1ns/1ps

module baud_generator_tb;

    // Testbench signals
    reg clk;
    reg rst;

    wire baud_tick;
    wire oversample_tick;

    // Instantiate the baud generator
    baud_generator #(
        .CLK_FREQ(16000),
        .BAUD_RATE(100)
    ) uut (

        .clk(clk),
        .rst(rst),

        .baud_tick(baud_tick),
        .oversample_tick(oversample_tick)

    );

    // Clock generation
    initial begin
        clk = 0;

        forever #5 clk = ~clk;
    end

    // Test sequence
    initial begin

        $dumpfile("baud_generator.vcd");
        $dumpvars(0, baud_generator_tb);

        // Initialize
        rst = 1;

        #20;

        rst = 0;

        // Run simulation
        #5000;

        $finish;

    end

    // Monitor outputs
    always @(posedge clk) begin

        if (oversample_tick)
            $display("Oversample tick at time %0t", $time);

        if (baud_tick)
            $display("BAUD TICK at time %0t", $time);

    end

endmodule