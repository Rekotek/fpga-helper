// Тестбенч blink: подаём такт и считаем, сколько раз переключился LED0.
`timescale 1ns / 100ps                // #1 = 1 нс, точность 0,1 нс

module tb_top;
    reg  clk = 1'b0;                  // такт создаёт сам тестбенч
    wire led0;                        // выход схемы: только смотрим

    always #18.5 clk = ~clk;          // период 37 нс ≈ 27 МГц

    // CLK_HZ = 20: HALF = 9, LED0 переключается каждые 10 тактов
    top #(.CLK_HZ(20)) dut (.clk(clk), .led0(led0));

    integer flips = 0;

    always @(led0) if ($realtime > 0) begin
        flips = flips + 1;
        $display("%t  LED0 = %b", $realtime, led0);
    end

    initial begin
        $timeformat(-9, 1, " нс", 9);
        $dumpfile("tb_top.vcd");      // файл временной диаграммы
        $dumpvars(0, tb_top);
        #(37 * 45);                   // ждём 45 тактов
        if (flips == 4) $display("ТЕСТ ПРОЙДЕН");
        else            $display("ТЕСТ НЕ ПРОЙДЕН: переключений %0d, ожидали 4", flips);
        $finish;
    end
endmodule
