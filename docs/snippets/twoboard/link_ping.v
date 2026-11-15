// Две платы, шаг 1: «пинг» на Tang Nano 20K.
// Раз в PERIOD_CLKS тактов отправляет по UART номер n и ждёт, что вторая плата
// вернёт тот же байт. Верный ответ — переключает ok_t; неверный или нет ответа
// за WAIT_CLKS тактов — err = 1 (держится, пока clear не сбросит).
module link_ping #(
    parameter integer CLK_HZ      = 27_000_000,  // частота clk
    parameter integer BAUD        = 115_200,     // скорость линии
    parameter integer PERIOD_CLKS = CLK_HZ / 10, // пауза между пингами: 0,1 с
    parameter integer WAIT_CLKS   = CLK_HZ / 500 // ждать ответ: 2 мс (кадр туда-обратно ≈ 0,17 мс)
) (
    input  wire       clk,
    input  wire       clear,            // 1 = сбросить ошибку (уже синхронизирован)
    input  wire       rx,               // ответ второй платы
    output wire       tx,               // запрос второй плате
    output reg  [7:0] reply = 8'd0,     // последний принятый байт
    output reg        ok_t  = 1'b0,     // переключается на каждом верном ответе
    output reg        err   = 1'b0      // был неверный ответ или тишина
);
    localparam [1:0] S_PAUSE = 2'd0,    // ждём следующего пинга
                     S_SEND  = 2'd1,    // один такт: start передатчику
                     S_WAIT  = 2'd2;    // ждём ответ или конец срока

    reg  [1:0]  state = S_PAUSE;
    reg  [23:0] t     = 24'd0;          // таймер паузы и ожидания (до 16,7 млн тактов)
    reg  [7:0]  n     = 8'd0;           // номер пинга = отправляемый байт
    reg  [15:0] good  = 16'd0;          // верных ответов (смотрит тестбенч)

    wire       tx_busy;
    wire [7:0] rx_data;
    wire       rx_valid;

    uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) tx0 (
        .clk(clk), .start(state == S_SEND), .data(n), .tx(tx), .busy(tx_busy)
    );

    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) rx0 (
        .clk(clk), .rx(rx), .data(rx_data), .valid(rx_valid)
    );

    always @(posedge clk) begin
        if (clear) err <= 1'b0;

        case (state)
            S_PAUSE: if (t == PERIOD_CLKS - 1) begin
                         t     <= 24'd0;
                         state <= S_SEND;
                     end else
                         t <= t + 1'b1;

            S_SEND:  state <= S_WAIT;   // tx0 увидел start и запомнил n

            S_WAIT:  if (rx_valid) begin
                         reply <= rx_data;
                         if (rx_data == n) begin
                             ok_t <= ~ok_t;
                             good <= good + 1'b1;
                         end else
                             err <= 1'b1;           // пришёл не тот байт
                         n     <= n + 1'b1;
                         t     <= 24'd0;
                         state <= S_PAUSE;
                     end else if (t == WAIT_CLKS - 1) begin
                         err   <= 1'b1;             // вторая плата молчит
                         n     <= n + 1'b1;
                         t     <= 24'd0;
                         state <= S_PAUSE;
                     end else
                         t <= t + 1'b1;

            default: state <= S_PAUSE;
        endcase
    end
endmodule
