// Урок 13: ГОТОВЫЙ передатчик DVI (то, что понимает разъём HDMI платы).
// В занятиях 1–3 им пользуемся как «чёрным ящиком»: на входе цвет, hsync,
// vsync, de; на выходе четыре дифференциальные пары на выводы 33–40.
// В занятии 4 открываем: 3 кодера TMDS → 4 сериализатора OSER10 → 4 TLVDS_OBUF.
// OSER10 и TLVDS_OBUF — готовые блоки Gowin (в симуляции — модели из gowin_sim.v).
module dvi_tx (
    input  wire       clk_pix,          // пиксельный такт, 74,25 МГц
    input  wire       clk_x5,           // такт сериализатора, ×5 = 371,25 МГц (оба фронта)
    input  wire       rst,              // 1 — сброс (пока PLL не захватил частоту)
    input  wire [7:0] r,                // цвет пикселя
    input  wire [7:0] g,
    input  wire [7:0] b,
    input  wire       hsync,
    input  wire       vsync,
    input  wire       de,               // 1 — видимый пиксель
    output wire       tmds_clk_p,       // такт: выводы 33 (+) и 34 (−)
    output wire       tmds_clk_n,
    output wire [2:0] tmds_d_p,         // данные: 0 — синий 35/36, 1 — зелёный 37/38, 2 — красный 39/40
    output wire [2:0] tmds_d_n
);
    // ---------- 1. Кодеры TMDS: 8 бит → 10 бит, по одному на канал ----------
    wire [9:0] q_b, q_g, q_r;

    tmds_enc enc_b (.clk(clk_pix), .rst(rst), .d(b), .c({vsync, hsync}), .de(de), .q(q_b));
    tmds_enc enc_g (.clk(clk_pix), .rst(rst), .d(g), .c(2'b00),          .de(de), .q(q_g));
    tmds_enc enc_r (.clk(clk_pix), .rst(rst), .d(r), .c(2'b00),          .de(de), .q(q_r));

    // ---------- 2. Сериализаторы: 10 бит за пиксельный такт → 1 провод ----------
    // Канал такта шлёт 1111100000: пять единиц, пять нулей — это и есть пиксельный такт.
    wire [9:0] q_c = 10'b1111100000;
    wire [3:0] ser;                     // 0 — синий, 1 — зелёный, 2 — красный, 3 — такт

    OSER10 #(.GSREN("false"), .LSREN("true")) ser_b (
        .D0(q_b[0]), .D1(q_b[1]), .D2(q_b[2]), .D3(q_b[3]), .D4(q_b[4]),
        .D5(q_b[5]), .D6(q_b[6]), .D7(q_b[7]), .D8(q_b[8]), .D9(q_b[9]),
        .PCLK(clk_pix), .FCLK(clk_x5), .RESET(rst), .Q(ser[0]));

    OSER10 #(.GSREN("false"), .LSREN("true")) ser_g (
        .D0(q_g[0]), .D1(q_g[1]), .D2(q_g[2]), .D3(q_g[3]), .D4(q_g[4]),
        .D5(q_g[5]), .D6(q_g[6]), .D7(q_g[7]), .D8(q_g[8]), .D9(q_g[9]),
        .PCLK(clk_pix), .FCLK(clk_x5), .RESET(rst), .Q(ser[1]));

    OSER10 #(.GSREN("false"), .LSREN("true")) ser_r (
        .D0(q_r[0]), .D1(q_r[1]), .D2(q_r[2]), .D3(q_r[3]), .D4(q_r[4]),
        .D5(q_r[5]), .D6(q_r[6]), .D7(q_r[7]), .D8(q_r[8]), .D9(q_r[9]),
        .PCLK(clk_pix), .FCLK(clk_x5), .RESET(rst), .Q(ser[2]));

    OSER10 #(.GSREN("false"), .LSREN("true")) ser_c (
        .D0(q_c[0]), .D1(q_c[1]), .D2(q_c[2]), .D3(q_c[3]), .D4(q_c[4]),
        .D5(q_c[5]), .D6(q_c[6]), .D7(q_c[7]), .D8(q_c[8]), .D9(q_c[9]),
        .PCLK(clk_pix), .FCLK(clk_x5), .RESET(rst), .Q(ser[3]));

    // ---------- 3. Дифференциальные выходы: один сигнал → пара проводов ----------
    TLVDS_OBUF obuf_b (.I(ser[0]), .O(tmds_d_p[0]), .OB(tmds_d_n[0]));
    TLVDS_OBUF obuf_g (.I(ser[1]), .O(tmds_d_p[1]), .OB(tmds_d_n[1]));
    TLVDS_OBUF obuf_r (.I(ser[2]), .O(tmds_d_p[2]), .OB(tmds_d_n[2]));
    TLVDS_OBUF obuf_c (.I(ser[3]), .O(tmds_clk_p),  .OB(tmds_clk_n));
endmodule
