// Урок 15, практика 2: экран символов 80 × 45. Буфер символов (text.hex,
// 3600 байт) и шрифт (font.hex, 2048 байт) — две блочные памяти друг за другом:
// x, y → номер клетки → код символа → строка шрифта → точка → цвет.
// Каждая память отвечает на такт позже, поэтому всё, что идёт рядом,
// задерживаем на два такта.
module top #(
    parameter integer H_ACTIVE = 1280,  // развёртка 720p (CEA-861)
    parameter integer H_FP     = 110,
    parameter integer H_SYNC   = 40,
    parameter integer H_BP     = 220,
    parameter integer V_ACTIVE = 720,
    parameter integer V_FP     = 5,
    parameter integer V_SYNC   = 5,
    parameter integer V_BP     = 20
) (
    input  wire       clk,          // 27 МГц, вывод 4
    output wire [5:0] led,          // LED0…LED5, выводы 15…20, горят по нулю
    output wire       tmds_clk_p,   // HDMI, такт: выводы 33/34
    output wire       tmds_clk_n,
    output wire [2:0] tmds_d_p,     // HDMI, данные: 35/36, 37/38, 39/40
    output wire [2:0] tmds_d_n
);
    // ---------- Такты: 27 → rPLL 371,25 → CLKDIV 74,25 МГц ----------
    wire clk_x5, clk_pix, lock;

    pll pll0 (.clkin(clk), .clk_x5(clk_x5), .clk_pix(clk_pix), .lock(lock));

    // ---------- Сброс пиксельного домена до LOCK (урок 12) ----------
    reg lock_meta = 1'b0, lock_sync = 1'b0;

    always @(posedge clk_pix) begin
        lock_meta <= lock;
        lock_sync <= lock_meta;
    end

    wire rst = ~lock_sync;

    // ---------- Развёртка ----------
    wire [10:0] x;
    wire [9:0]  y;
    wire        hsync, vsync, de, frame;

    video_timing #(
        .H_ACTIVE(H_ACTIVE), .H_FP(H_FP), .H_SYNC(H_SYNC), .H_BP(H_BP),
        .V_ACTIVE(V_ACTIVE), .V_FP(V_FP), .V_SYNC(V_SYNC), .V_BP(V_BP)
    ) vt0 (
        .clk(clk_pix), .rst(rst),
        .x(x), .y(y), .hsync(hsync), .vsync(vsync), .de(de), .frame(frame)
    );

    // ---------- Такт 0: номер клетки → адрес в буфере символов ----------
    localparam integer COLS = 80;                   // символов в строке буфера

    wire [6:0]  col   = x[10:4];                    // клетка 16×16 по x: 0…79
    wire [5:0]  row   = y[9:4];                     // клетка по y: 0…44
    wire [11:0] taddr = row * COLS + col;           // номер символа: 0…3599

    // ---------- Такт 1: код символа из буфера (блочная память) ----------
    wire [7:0] code;

    rom #(.AW(12), .DW(8), .DEPTH(3600), .FILE("text.hex")) text0 (
        .clk(clk_pix), .addr(taddr), .q(code)
    );

    // ---------- Такт 2: строка символа из шрифта (блочная память) ----------
    reg  [3:0] fy1 = 4'd0;                          // строка внутри клетки, задержанная на такт
    wire [7:0] bits;                                // 8 точек строки, старший бит — левая

    rom #(.AW(11), .DW(8), .DEPTH(2048), .FILE("font.hex")) font0 (
        .clk(clk_pix), .addr({code[6:0], fy1}), .q(bits)
    );

    // ---------- Задержки: всё, что идёт рядом с памятью ----------
    reg [2:0] xb1 = 3'd0, xb2 = 3'd0;               // точка в строке: на два такта
    reg [1:0] de_d = 2'b00, hs_d = 2'b00, vs_d = 2'b00;   // сдвиговые регистры на 2 такта

    always @(posedge clk_pix) begin
        fy1  <= y[3:0];
        xb1  <= x[3:1];
        xb2  <= xb1;
        de_d <= {de_d[0], de};
        hs_d <= {hs_d[0], hsync};
        vs_d <= {vs_d[0], vsync};
    end

    wire pix = bits[7 - xb2];                       // точка горит?

    // ---------- Цвет: белый текст на тёмно-синем ----------
    wire [7:0] r = pix ? 8'd255 : 8'd16;
    wire [7:0] g = pix ? 8'd255 : 8'd16;
    wire [7:0] b = pix ? 8'd255 : 8'd48;

    // ---------- Передатчик: de, hsync, vsync — задержанные на два такта ----------
    dvi_tx dvi0 (
        .clk_pix(clk_pix), .clk_x5(clk_x5), .rst(rst),
        .r(r), .g(g), .b(b), .hsync(hs_d[1]), .vsync(vs_d[1]), .de(de_d[1]),
        .tmds_clk_p(tmds_clk_p), .tmds_clk_n(tmds_clk_n),
        .tmds_d_p(tmds_d_p), .tmds_d_n(tmds_d_n)
    );

    // ---------- «Кадры идут»: LED0 мигает раз в секунду (60 кадров) ----------
    reg [4:0] fcnt  = 5'd0;
    reg       blink = 1'b0;

    always @(posedge clk_pix) begin
        if (rst) begin
            fcnt  <= 5'd0;
            blink <= 1'b0;
        end else if (frame) begin
            if (fcnt == 5'd29) begin
                fcnt  <= 5'd0;
                blink <= ~blink;
            end else
                fcnt <= fcnt + 1'b1;
        end
    end

    assign led = ~{lock, 4'b0000, blink};   // LED5 — LOCK, LED0 — кадры
endmodule
