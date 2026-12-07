module uart_tx(

    input wire clk,
    input wire rst,

    input wire baud_tick,
    input wire tx_start,

    input wire [7:0] data_in,

    output reg tx,
    output wire busy,
    output reg done

);

    // FSM states

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;


    // Internal registers

    reg [1:0] state;

    reg [7:0] shift_reg;

    reg [3:0] bit_count;


    // Busy signal

    assign busy = (state != IDLE);


    // Main sequential logic

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;

            tx <= 1'b1;

            shift_reg <= 8'b0;

            bit_count <= 0;

            done <= 0;

        end

        else begin

            done <= 0;

            case (state)


                // IDLE STATE

                IDLE: begin

                    tx <= 1'b1;

                    if (tx_start) begin

                        shift_reg <= data_in;

                        tx <= 1'b0;

                        state <= START;

                    end

                end


                // START STATE

                START: begin

                    if (baud_tick) begin

                        tx <= shift_reg[0];

                        shift_reg <= shift_reg >> 1;

                        bit_count <= 1;

                        state <= DATA;

                    end

                end


                // DATA STATE

                DATA: begin

                    if (baud_tick) begin

                        if (bit_count < 8) begin

                            tx <= shift_reg[0];

                            shift_reg <= shift_reg >> 1;

                            bit_count <= bit_count + 1;

                        end

                        else begin

                            tx <= 1'b1;

                            state <= STOP;

                        end

                    end

                end


                // STOP STATE

                STOP: begin

                    if (baud_tick) begin

                        done <= 1'b1;

                        state <= IDLE;

                    end

                end


            endcase

        end

    end

endmodule