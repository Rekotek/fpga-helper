// Стенд внешних подключений: по одному примеру на каждый рецепт страницы.
//   ext_btn  — кнопка между выводом и GND, внутренняя подтяжка вверх: нажата = 0;
//   ext_led  — свой светодиод через резистор на GND: горит по 1, повторяет кнопку;
//   in_5v    — сигнал 5-вольтового модуля через делитель: виден на LED0;
//   servo    — сервопривод: 50 Гц, импульс 1 мс (кнопка отпущена) или 2 мс (нажата);
//   od_line  — линия с открытым стоком, как SDA у I²C: тянем к 0 или отпускаем.
module top #(
    parameter integer CLK_HZ = 27_000_000
) (
    input  wire       clk,      // 27 МГц, вывод 4
    input  wire       ext_btn,  // вывод 74, кнопка на GND, PULL_MODE=UP
    output wire       ext_led,  // вывод 73, светодиод + 330 Ом на GND
    input  wire       in_5v,    // вывод 75, через делитель 2,2 кОм / 3,3 кОм
    output reg        servo = 1'b0, // вывод 76, сигнальный провод сервопривода
    inout  wire       od_line,  // вывод 86, подтяжка 4,7 кОм к 3V3 (не к 5V!)
    output wire [1:0] led       // LED0, LED1: выводы 15, 16, горят по нулю
);
    // Кнопка — асинхронный вход: сначала два триггера (синхронизатор).
    // Для счёта нажатий добавьте антидребезг — модуль button с PRESSED = 1'b0.
    reg b_meta = 1'b1, b_sync = 1'b1;
    always @(posedge clk) begin
        b_meta <= ext_btn;
        b_sync <= b_meta;
    end
    wire pressed = ~b_sync;          // к GND: нажата = 0

    // Вход от 5-вольтового модуля — тоже чужой сигнал: синхронизатор.
    reg i_meta = 1'b0, i_sync = 1'b0;
    always @(posedge clk) begin
        i_meta <= in_5v;
        i_sync <= i_meta;
    end

    // Сервопривод: период 20 мс, импульс 1 мс или 2 мс.
    localparam integer PERIOD_LAST = CLK_HZ / 50 - 1;     // 539 999
    localparam integer PULSE_1MS   = CLK_HZ / 1000;       // 27 000
    localparam integer W = $clog2(PERIOD_LAST + 1);       // 20 бит
    reg [W-1:0] t = {W{1'b0}};
    always @(posedge clk) begin
        if (t == PERIOD_LAST) t <= {W{1'b0}};
        else                  t <= t + 1'b1;
        servo <= (t < (pressed ? 2 * PULSE_1MS : PULSE_1MS));
    end

    // Открытый сток: выход умеет только «тянуть к 0» или «отпустить» (z).
    // Единицу на линии делает внешний резистор подтяжки.
    wire od_pull_low = pressed;
    assign od_line   = od_pull_low ? 1'b0 : 1'bz;
    wire   od_in     = od_line;      // читать линию можно всегда

    assign ext_led = pressed;        // свой светодиод: горит по 1
    assign led[0]  = ~i_sync;        // светодиоды платы: горят по 0
    assign led[1]  = od_in;          // горит (0), когда линия в 0: тянем мы или другое устройство
endmodule
