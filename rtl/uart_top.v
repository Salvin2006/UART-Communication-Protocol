module uart_top #(
    parameter integer CLK_FREQ  = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       rst,

    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire       tx,
    output wire       tx_busy,
    output wire       tx_done,

    input  wire       rx,
    output wire [7:0] rx_data,
    output wire       rx_valid,
    output wire       framing_error
);

    wire baud_tick;
    wire oversample_tick;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .oversample_tick(oversample_tick)
    );

    uart_tx transmitter (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .data_in(tx_data),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );

    uart_rx receiver (
        .clk(clk),
        .rst(rst),
        .oversample_tick(oversample_tick),
        .rx(rx),
        .data_out(rx_data),
        .rx_valid(rx_valid),
        .framing_error(framing_error)
    );

endmodule