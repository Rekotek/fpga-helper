// Кнопка: синхронизатор (2 триггера) → антидребезг опросом раз в 10 мс →
// детектор фронта. level — чистый уровень, press — 1 на один такт после нажатия.
module button #(
    parameter integer CLK_HZ  = 27_000_000,
    parameter         PRESSED = 1'b1          // S1/S2: «нажата = 1» (примеры Sipeed)
) (
    input  wire clk,
    input  wire btn,       // сырой вывод кнопки
    output reg  level = 1'b0,
    output wire press
);
    wire in = (btn == PRESSED);

    // 1. Синхронизатор: чужой сигнал → наш домен тактирования
    reg meta = 1'b0, sync = 1'b0;
    always @(posedge clk) begin
        meta <= in;
        sync <= meta;
    end

    // 2. Антидребезг: смотрим на кнопку раз в 10 мс
    localparam integer DB_LAST = CLK_HZ / 100 - 1;   // 269 999 при 27 МГц
    localparam integer W       = $clog2(DB_LAST + 1); // 19 бит
    reg  [W-1:0] div = {W{1'b0}};
    wire         db_tick = (div == DB_LAST);

    always @(posedge clk) begin
        if (db_tick) div <= {W{1'b0}};
        else         div <= div + 1'b1;
        if (db_tick) level <= sync;
    end

    // 3. Детектор фронта: prev обновляется КАЖДЫЙ такт
    reg prev = 1'b0;
    always @(posedge clk) prev <= level;

    assign press = level & ~prev;
endmodule
