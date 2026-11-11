// Урок 11: передатчик I2S (формат Philips): 16 бит на канал, 32 такта BCLK на кадр.
// BCLK, LRCK и DIN — обычные выходы; вся схема работает на clk и по тику.
// Данные меняются на спаде BCLK, приёмник читает их на фронте.
// LRCK = 0 — левый канал, 1 — правый. Старший бит идёт через один такт BCLK
// после смены LRCK. Импульс req: отсчёты left/right только что взяты в кадр.
module i2s_tx #(
    parameter integer CLK_HZ  = 27_000_000,  // частота clk
    parameter integer BCLK_HZ = 1_500_000    // частота BCLK; CLK_HZ / BCLK_HZ — чётное
) (
    input  wire        clk,
    input  wire [15:0] left,          // отсчёт левого канала (дополнительный код)
    input  wire [15:0] right,         // отсчёт правого канала
    output reg         bclk = 1'b0,   // такт битов
    output wire        lrck,          // канал: 0 — левый, 1 — правый
    output reg         din  = 1'b0,   // данные, старший бит первым
    output wire        req            // 1 на один такт: давайте следующие отсчёты
);
    localparam integer HALF_LAST = CLK_HZ / BCLK_HZ / 2 - 1;  // 8: полпериода BCLK = 9 тактов

    reg [3:0]  div = 4'd0;      // делитель: 0..HALF_LAST
    reg [4:0]  n   = 5'd31;     // номер такта BCLK в кадре: 0..31
    reg [31:0] sr  = 32'd0;     // сдвиговый регистр кадра: sr[31] — следующий бит

    wire half = (div == HALF_LAST);     // пора переключить BCLK
    wire fall = half && bclk;           // BCLK сейчас упадёт: время менять данные

    always @(posedge clk) begin
        if (half) begin
            div  <= 4'd0;
            bclk <= ~bclk;
        end else
            div  <= div + 1'b1;

        if (fall) begin
            n   <= n + 1'b1;                        // 31 → 0 само: 5 бит
            din <= sr[31];                          // на линию — бит, взятый тактом раньше
            if (n == 5'd31) sr <= {left, right};    // начало кадра: оба отсчёта
            else            sr <= {sr[30:0], 1'b0}; // сдвиг влево: следующий бит в sr[31]
        end
    end

    assign lrck = n[4];                     // 0..15 — левый, 16..31 — правый
    assign req  = fall && (n == 5'd31);     // тот самый такт, когда отсчёты ушли в sr
endmodule
