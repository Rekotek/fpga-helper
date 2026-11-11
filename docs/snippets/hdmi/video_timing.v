// Урок 13: генератор развёртки. Два счётчика: x — пиксель в строке,
// y — строка в кадре. Сначала видимая область (x = 0 — левый край картинки),
// потом гашение: передняя площадка, импульс синхронизации, задняя площадка.
// По умолчанию — 1280×720 при 60 кадрах/с (CEA-861, пиксельный такт 74,25 МГц).
module video_timing #(
    parameter integer H_ACTIVE = 1280,  // видимых пикселей в строке
    parameter integer H_FP     = 110,   // передняя площадка (front porch)
    parameter integer H_SYNC   = 40,    // импульс hsync
    parameter integer H_BP     = 220,   // задняя площадка (back porch)
    parameter integer V_ACTIVE = 720,   // видимых строк
    parameter integer V_FP     = 5,
    parameter integer V_SYNC   = 5,
    parameter integer V_BP     = 20,
    parameter         H_POL    = 1'b1,  // 1 — импульс hsync единицей (так у 720p)
    parameter         V_POL    = 1'b1
) (
    input  wire        clk,             // пиксельный такт
    input  wire        rst,             // синхронный сброс
    output reg  [10:0] x = 11'd0,       // 0 … H_TOTAL − 1 (1649 — нужно 11 бит)
    output reg  [9:0]  y = 10'd0,       // 0 … V_TOTAL − 1 (749 — нужно 10 бит)
    output wire        hsync,
    output wire        vsync,
    output wire        de,              // 1 — пиксель видимый, цвет идёт на экран
    output wire        frame            // импульс в 1 такт: видимая часть кадра кончилась
);
    localparam integer H_TOTAL = H_ACTIVE + H_FP + H_SYNC + H_BP;   // 1650
    localparam integer V_TOTAL = V_ACTIVE + V_FP + V_SYNC + V_BP;   // 750

    always @(posedge clk) begin
        if (rst) begin
            x <= 11'd0;
            y <= 10'd0;
        end else if (x == H_TOTAL - 1) begin    // конец строки
            x <= 11'd0;
            if (y == V_TOTAL - 1)               // конец кадра
                y <= 10'd0;
            else
                y <= y + 1'b1;
        end else
            x <= x + 1'b1;
    end

    wire h_on = (x >= H_ACTIVE + H_FP) && (x < H_ACTIVE + H_FP + H_SYNC);
    wire v_on = (y >= V_ACTIVE + V_FP) && (y < V_ACTIVE + V_FP + V_SYNC);

    assign hsync = H_POL ? h_on : ~h_on;
    assign vsync = V_POL ? v_on : ~v_on;
    assign de    = (x < H_ACTIVE) && (y < V_ACTIVE);
    assign frame = (x == 0) && (y == V_ACTIVE);  // первая строка гашения
endmodule
