// Тестбенч стенда внешних подключений.
// CLK_HZ = 50 000: 1 мс = 50 тактов, период сервопривода 20 мс = 1000 тактов.
`timescale 1ns / 100ps
module tb_top;
    localparam integer CLK_HZ = 50_000;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;

    reg  btn = 1'b1;            // отпущена: подтяжка даёт 1
    reg  in5 = 1'b0;
    reg  other_low = 1'b0;      // «другое устройство» на линии тянет к 0
    wire ext_led, servo;
    wire [1:0] led;
    wire od_line;
    integer errors = 0;

    // Внешняя часть линии: подтяжка к 1 и второе устройство с открытым стоком
    pullup (od_line);
    assign od_line = other_low ? 1'b0 : 1'bz;

    top #(.CLK_HZ(CLK_HZ)) dut (.clk(clk), .ext_btn(btn), .ext_led(ext_led), .in_5v(in5),
                                .servo(servo), .od_line(od_line), .led(led));

    task check;
        input cond;
        input [8*80-1:0] msg;     // 80 байт: русская буква занимает 2
        begin
            if (!cond) begin errors = errors + 1; $display("ОШИБКА: %0s", msg); end
        end
    endtask

    // Ширина импульса сервопривода: тактов в 1 за один период
    integer width;
    task measure;
        begin
            // Считаем по спаду такта: на фронте значение servo ещё может меняться (гонка)
            @(posedge servo); width = 0;
            @(negedge clk);
            while (servo) begin width = width + 1; @(negedge clk); end
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        check(ext_led == 1'b0, "светодиод горит без нажатия");
        check(od_line === 1'b1, "линия отпущена, а не 1");
        check(led[1] == 1'b1, "LED1 горит при отпущенной линии");

        measure; $display("сервопривод, отпущена: %0d тактов (ожидали 50)", width);
        check(width == 50, "импульс 1 мс");

        btn = 1'b0;             // нажали: вывод замкнут на GND
        repeat (5) @(negedge clk);
        check(ext_led == 1'b1, "светодиод не загорелся");
        check(od_line === 1'b0, "линия не притянута к 0");
        check(led[1] == 1'b0, "LED1 не видит 0 на линии");
        measure; measure; $display("сервопривод, нажата: %0d тактов (ожидали 100)", width);
        check(width == 100, "импульс 2 мс");

        btn = 1'b1; other_low = 1'b1;   // мы отпустили, тянет другое устройство
        repeat (5) @(negedge clk);
        check(od_line === 1'b0, "чужой 0 не виден");
        check(led[1] == 1'b0, "LED1 не видит чужой 0");

        in5 = 1'b1;
        repeat (5) @(negedge clk);
        check(led[0] == 1'b0, "LED0 не видит вход 5 В");

        if (errors == 0) $display("ТЕСТ ПРОЙДЕН");
        else             $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", errors);
        $finish;
    end
endmodule
