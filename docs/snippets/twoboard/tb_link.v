// Две платы, шаг 1: тестбенч «пинг 20K ↔ эхо 9K».
// У каждой платы свой кварц. Частота 9K отличается на +PM промилле (+permille=PM):
// PM = 20 — такт 9K на 2 % медленнее. Обе схемы при этом думают, что у них ровно 27 МГц.
// Проверки: 1) пять верных ответов подряд без ошибки;
//           2) провод от 9K «перерезан» — 20K зажигает ошибку;
//           3) провод снова на месте, S1 сбросил ошибку — снова три верных ответа.
`timescale 1ns / 1ps

module tb_link;
    integer pm = 0;                         // отклонение такта 9K, промилле
    real    half_20k = 1000.0 / 27.0 / 2.0; // 18,518… нс: полпериода 27 МГц
    real    half_9k;

    reg clk20 = 1'b0, clk9 = 1'b0;
    reg clear = 1'b0;                       // кнопка S1 (уже синхронизирована)
    reg cut   = 1'b0;                       // 1 = провод 9K → 20K отключён

    wire a2b, b2a;                          // 20K → 9K и 9K → 20K
    wire b2a_line = cut ? 1'b1 : b2a;       // отключённая линия подтянута к 1

    wire [7:0] reply, last;
    wire       ok_t, err;

    // Пинг раз в 1 мс (на плате — 0,1 с), ждать ответ 0,5 мс: так симуляция идёт секунды.
    link_ping #(.PERIOD_CLKS(27_000), .WAIT_CLKS(13_500)) ping0 (
        .clk(clk20), .clear(clear), .rx(b2a_line), .tx(a2b),
        .reply(reply), .ok_t(ok_t), .err(err)
    );

    link_echo echo0 (
        .clk(clk9), .rx(a2b), .tx(b2a), .last(last)
    );

    initial begin
        if (!$value$plusargs("permille=%d", pm)) pm = 0;
        half_9k = half_20k * (1000.0 + pm) / 1000.0;
    end

    always #(half_20k) clk20 = ~clk20;
    always #(half_9k)  clk9  = ~clk9;

    // Сторож: если что-то зависло, не ждать вечно.
    initial begin
        #30_000_000;
        $display("время вышло: тест завис");
        $finish;
    end

    integer fails = 0;

    initial begin
        #1;
        $display("такт 9K отличается на %0d промилле", pm);

        // 1) пять верных ответов
        wait (ping0.good == 5);
        $display("пять ответов: последний байт %0d, на 9K %0d, ошибка %0d", reply, last, err);
        if (err !== 1'b0 || reply !== 8'd4 || last !== 8'd4) fails = fails + 1;

        // 2) провод от 9K отключён
        cut = 1'b1;
        #2_500_000;
        $display("провод отключён: ошибка %0d", err);
        if (err !== 1'b1) fails = fails + 1;

        // 3) провод на месте, ошибку сбросили кнопкой
        cut = 1'b0;
        @(posedge clk20) clear = 1'b1;
        @(posedge clk20) clear = 1'b0;
        wait (ping0.good == 8);
        $display("после сброса: верных ответов %0d, ошибка %0d", ping0.good, err);
        if (err !== 1'b0) fails = fails + 1;

        if (fails == 0) $display("ТЕСТ ПРОЙДЕН");
        else            $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", fails);
        $finish;
    end

    // Ошибку в фазе 1 ловим сразу: wait(good == 5) может так и не дождаться.
    always @(posedge err)
        if (!cut && ping0.good < 5) begin
            $display("ошибка связи на пинге %0d: пришёл байт %0d", ping0.n, reply);
            $display("ТЕСТ НЕ ПРОЙДЕН");
            $finish;
        end
endmodule
