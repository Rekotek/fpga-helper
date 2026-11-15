// Две платы, шаг 1: «эхо» на Tang Nano 9K.
// Каждый принятый по UART байт сразу отправляет обратно и запоминает в last.
// Если байт пришёл, пока передатчик ещё занят, он теряется
// (при пинге раз в 0,1 с такого не бывает).
module link_echo #(
    parameter integer CLK_HZ = 27_000_000,  // частота clk
    parameter integer BAUD   = 115_200      // скорость линии
) (
    input  wire       clk,
    input  wire       rx,               // запрос первой платы
    output wire       tx,               // ответ первой плате
    output reg  [7:0] last = 8'd0       // последний принятый байт
);
    wire [7:0] rx_data;
    wire       rx_valid;
    wire       tx_busy;

    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) rx0 (
        .clk(clk), .rx(rx), .data(rx_data), .valid(rx_valid)
    );

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) tx0 (
        .clk(clk), .start(rx_valid && !tx_busy), .data(rx_data), .tx(tx), .busy(tx_busy)
    );

    always @(posedge clk)
        if (rx_valid) last <= rx_data;
endmodule
