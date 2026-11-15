// Две платы, шаг 1 — Tang Nano 20K («пинг»).
// LED3…LED0 — младшие биты ответа 9K, LED4 мигает от верных ответов,
// LED5 — ошибка (не тот байт или тишина). S1 — сбросить ошибку.
module top (
    input  wire       clk,      // 27 МГц, вывод 4
    input  wire       btn_s1,   // кнопка S1, вывод 88 (нажата = 1)
    input  wire       link_rx,  // от 9K, вывод 74 (левая гребёнка, контакт 2)
    output wire       link_tx,  // к 9K, вывод 73 (левая гребёнка, контакт 1)
    output wire [5:0] led       // LED0…LED5, выводы 15…20, горят по нулю
);
    // Кнопка — чужой асинхронный сигнал: два триггера (урок 6).
    // Дребезг не мешает: сброс ошибки много раз подряд — то же, что один.
    reg s1_meta = 1'b0, s1_sync = 1'b0;
    always @(posedge clk) begin
        s1_meta <= btn_s1;
        s1_sync <= s1_meta;
    end

    wire [7:0] reply;
    wire       ok_t, err;

    link_ping ping0 (
        .clk(clk), .clear(s1_sync),
        .rx(link_rx), .tx(link_tx),
        .reply(reply), .ok_t(ok_t), .err(err)
    );

    assign led = ~{err, ok_t, reply[3:0]};
endmodule
