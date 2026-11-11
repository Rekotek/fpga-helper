// Шаблон файла курса: что делает схема — одной-двумя строками сверху.
// Пример: S1 прибавляет 1 к счётчику, S2 сбрасывает, счётчик — на LED0..LED5.
module top #(
    parameter integer CLK_HZ = 27_000_000   // частота clk; тестбенч ставит меньше
) (
    input  wire       clk,      // 27 МГц, вывод 4
    input  wire       btn_s1,   // кнопка S1, вывод 88, нажата = 1: +1
    input  wire       btn_s2,   // кнопка S2, вывод 87, нажата = 1: сброс
    output wire [5:0] led       // LED0..LED5, выводы 15..20, горят по нулю
);
    // ---------- Константы: всё считается из CLK_HZ ----------
    localparam integer DB_LAST = CLK_HZ / 100 - 1;   // опрос кнопок раз в 10 мс
    localparam integer DB_W    = $clog2(DB_LAST + 1);

    // ---------- Входы: синхронизатор (2 триггера) ----------
    reg s1_meta = 1'b0, s1_sync = 1'b0;
    reg s2_meta = 1'b0, s2_sync = 1'b0;
    always @(posedge clk) begin
        s1_meta <= btn_s1;
        s1_sync <= s1_meta;
        s2_meta <= btn_s2;
        s2_sync <= s2_meta;
    end

    // ---------- Антидребезг и фронт нажатия S1 ----------
    reg  [DB_W-1:0] db_div = {DB_W{1'b0}};
    wire            db_tick = (db_div == DB_LAST);
    always @(posedge clk) begin
        if (db_tick) db_div <= {DB_W{1'b0}};
        else         db_div <= db_div + 1'b1;
    end

    reg s1_db = 1'b0, s1_prev = 1'b0;
    always @(posedge clk) begin
        if (db_tick) s1_db <= s1_sync;
        s1_prev <= s1_db;
    end
    wire s1_press = s1_db & ~s1_prev;       // 1 на один такт после нажатия

    // ---------- Логика: у каждого регистра один хозяин ----------
    reg [5:0] cnt = 6'd0;
    always @(posedge clk) begin
        if (s2_sync)       cnt <= 6'd0;     // синхронный сброс главнее — первым
        else if (s1_press) cnt <= cnt + 1'b1;
    end

    // ---------- Выходы: инверсия для светодиодов один раз, в конце ----------
    assign led = ~cnt;
endmodule
