// Урок 16, практика 1: связь с ESP32 по второму UART (выводы 73 и 74).
// ESP32 шлёт пакеты: A5, команда, d0, d1, сумма. Целый пакет ПЛИС сразу
// отправляет обратно (эхо), битый пропускает. Светодиоды показывают, что пришло.
module top #(
    parameter integer CLK_HZ = 27_000_000,
    parameter integer BAUD   = 115_200
) (
    input  wire       clk,              // 27 МГц, вывод 4
    input  wire       esp_rx,           // UART от ESP32 (её TX), вывод 74
    output wire       esp_tx,           // UART к ESP32 (её RX), вывод 73
    output wire [5:0] led               // LED0…LED5, выводы 15…20, горят по нулю
);
    // ---------- Байты от ESP32: приёмник урока 9 ----------
    wire [7:0] rx_data;
    wire       rx_valid;

    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) rx0 (
        .clk(clk), .rx(esp_rx), .data(rx_data), .valid(rx_valid)
    );

    // ---------- Байты → пакет ----------
    wire [7:0] cmd, d0, d1;
    wire       pkt_ok, pkt_bad;

    packet_rx prx0 (
        .clk(clk), .byte_in(rx_data), .byte_ok(rx_valid),
        .cmd(cmd), .d0(d0), .d1(d1), .valid(pkt_ok), .bad(pkt_bad)
    );

    // ---------- Эхо: целый пакет — обратно ----------
    wire tx_busy;

    packet_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) ptx0 (
        .clk(clk), .start(pkt_ok), .cmd(cmd), .d0(d0), .d1(d1),
        .tx(esp_tx), .busy(tx_busy)
    );

    // ---------- Светодиоды ----------
    reg [3:0] show   = 4'd0;            // младшие 4 бита d0 последнего целого пакета
    reg       good_t = 1'b0;            // переключается на каждый целый пакет
    reg       bad_t  = 1'b0;            // переключается на каждый битый

    always @(posedge clk) begin
        if (pkt_ok) begin
            show   <= d0[3:0];
            good_t <= ~good_t;
        end
        if (pkt_bad)
            bad_t <= ~bad_t;
    end

    assign led = ~{bad_t, good_t, show};   // LED5 — битые, LED4 — целые, LED0…LED3 — d0
endmodule
