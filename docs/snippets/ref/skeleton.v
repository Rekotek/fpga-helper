// #region all
// Весь Verilog курса на одном экране: файл = один модуль, имя файла = имя модуля.
module skeleton #(
    parameter integer CLK_HZ = 27_000_000,      // настройка снаружи: #(.CLK_HZ(20))
    parameter integer N      = 4
) (
    input  wire         clk,                    // вход — всегда wire; комментарий: вывод платы
    input  wire [N-1:0] btn,                    // шина: [старший:младший]
    output wire [5:0]   led,                    // выход через assign — wire
    output reg  [7:0]   code = 8'd0             // выход из always — reg (+ начальное значение)
);
    // ---- константы: считаются при сборке ----
    localparam integer HALF = CLK_HZ / 2 - 1;   // нельзя поменять снаружи
    localparam integer W    = $clog2(HALF + 1); // сколько бит нужно для 0…HALF
    localparam [1:0]   S_IDLE = 2'd0,           // состояния автомата: с шириной
                       S_RUN  = 2'd1;

    // ---- провода: assign — пайка, порядок строк не важен ----
    wire       any  = |btn;                     // свёртка: хоть одна кнопка
    wire [7:0] wide = {4'b0000, btn};           // склейка: старшие слева

    // ---- триггеры: always @(posedge clk) и только <= ----
    reg [W-1:0] cnt   = {W{1'b0}};              // повторение: W нулей
    reg [1:0]   state = S_IDLE;
    reg         tick  = 1'b0;

    always @(posedge clk) begin
        tick <= 1'b0;                           // импульс: по умолчанию 0…
        if (cnt == HALF) begin
            cnt  <= {W{1'b0}};
            tick <= 1'b1;                       // …последнее присваивание выигрывает
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

    // ---- логика без памяти: always @(*) и только =, default обязателен ----
    reg [1:0] next;

    always @(*) begin
        next = state;                           // значение по умолчанию — первой строкой
        case (state)
            S_IDLE:  if (any)  next = S_RUN;
            S_RUN:   if (tick) next = S_IDLE;
            default: next = S_IDLE;
        endcase
    end

    always @(posedge clk) begin
        state <= next;
        if (tick) code <= (state == S_RUN) ? wide + 8'd1 : wide;   // ? : — мультиплексор
    end

    // ---- размножить схему при сборке ----
    genvar i;
    generate
        for (i = 0; i < 6; i = i + 1) begin : g_led
            assign led[i] = ~code[i];           // светодиоды горят по нулю
        end
    endgenerate
endmodule
// #endregion all
