module uart_rx(
    input  wire       clk,
    input  wire       rst,
    input  wire       oversample_tick,
    input  wire       rx,
    output reg  [7:0] data_out,
    output reg        rx_valid,
    output reg        framing_error
);

    localparam [1:0] IDLE  = 2'b00;
    localparam [1:0] START = 2'b01;
    localparam [1:0] DATA  = 2'b10;
    localparam [1:0] STOP  = 2'b11;

    reg [1:0] state;

    reg rx_meta;
    reg rx_sync;

    reg [3:0] sample_count;
    reg [2:0] bit_count;
    reg [7:0] shift_reg;

    always @(posedge clk) begin
        if (rst) begin
            rx_meta       <= 1'b1;
            rx_sync       <= 1'b1;
            state         <= IDLE;
            sample_count  <= 0;
            bit_count     <= 0;
            shift_reg     <= 0;
            data_out      <= 0;
            rx_valid      <= 1'b0;
            framing_error <= 1'b0;
        end else begin

            rx_meta <= rx;
            rx_sync <= rx_meta;

            rx_valid      <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                IDLE: begin
                    sample_count <= 0;
                    bit_count    <= 0;

                    if (rx_sync == 1'b0)
                        state <= START;
                end

                START: begin
                    if (oversample_tick) begin
                        if (sample_count == 4'd7) begin
                            sample_count <= 0;

                            if (rx_sync == 1'b0)
                                state <= DATA;
                            else
                                state <= IDLE;
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    if (oversample_tick) begin
                        if (sample_count == 4'd15) begin
                            sample_count <= 0;
                            shift_reg <= {rx_sync, shift_reg[7:1]};

                            if (bit_count == 3'd7) begin
                                bit_count <= 0;
                                state <= STOP;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    if (oversample_tick) begin
                        if (sample_count == 4'd15) begin
                            sample_count <= 0;

                            if (rx_sync == 1'b1) begin
                                data_out <= shift_reg;
                                rx_valid <= 1'b1;
                            end else begin
                                framing_error <= 1'b1;
                            end

                            state <= IDLE;
                        end else begin
                            sample_count <= sample_count + 1'b1;
                        end
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule