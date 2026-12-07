module baud_generator #(
    parameter CLK_FREQ = 50_000_000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,

    output reg baud_tick,
    output reg oversample_tick
);

    // Calculate clock cycles between oversampling pulses
    localparam integer CLKS_PER_SAMPLE =
                    CLK_FREQ / (BAUD_RATE * 16);

    // Counters
    reg [31:0] sample_count;
    reg [3:0] oversample_count;

    always @(posedge clk) begin

        if (rst) begin

            sample_count <= 0;
            oversample_count <= 0;

            baud_tick <= 0;
            oversample_tick <= 0;

        end

        else begin

            baud_tick <= 0;
            oversample_tick <= 0;

            if (sample_count == CLKS_PER_SAMPLE - 1) begin

                sample_count <= 0;

                oversample_tick <= 1;

                if (oversample_count == 15) begin

                    oversample_count <= 0;
                    baud_tick <= 1;

                end

                else begin

                    oversample_count <= oversample_count + 1;

                end

            end

            else begin

                sample_count <= sample_count + 1;

            end

        end

    end

endmodule