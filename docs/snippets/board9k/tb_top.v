// Тестбенч первого проекта Tang Nano 9K.
// CLK_HZ = 1000 и STEP_HZ = 100: шаг огня — 10 тактов, антидребезг — тоже 10 тактов.
// Проверки: огонь идёт LED0 → LED1 → LED2; после нажатия S1 (вывод = 0) идёт обратно.
`timescale 1ns / 1ps

module tb_top;
    reg        clk = 1'b0;
    reg        btn = 1'b1;          // не нажата = 1
    wire [5:0] led;
    integer    fails = 0;

    top #(.CLK_HZ(1000), .STEP_HZ(100)) dut (.clk(clk), .btn_s1(btn), .led(led));

    always #5 clk = ~clk;

    task expect_lit(input [5:0] want, input integer step);   // номер шага: строку в reg кириллицей не передать
        if (~led !== want) begin
            $display("ОШИБКА на шаге %0d: горят %b, ждали %b", step, ~led, want);
            fails = fails + 1;
        end
    endtask

    initial begin
        #1;
        expect_lit(6'b000001, 0);
        repeat (10) @(posedge clk); #1;
        expect_lit(6'b000010, 1);
        repeat (10) @(posedge clk); #1;
        expect_lit(6'b000100, 2);

        btn = 1'b0;                 // нажали S1
        repeat (40) @(posedge clk);
        btn = 1'b1;                 // отпустили
        repeat (40) @(posedge clk); #1;
        if (dut.left !== 1'b0) begin
            $display("ОШИБКА: направление не сменилось");
            fails = fails + 1;
        end
        // теперь огонь идёт к LED0: следующий шаг уменьшает номер
        @(posedge dut.cnt == 0); #1;
        begin : back
            reg [5:0] a;
            a = ~led;
            repeat (10) @(posedge clk); #1;
            if (~led !== {a[0], a[5:1]}) begin
                $display("ОШИБКА обратный ход: было %b, стало %b", a, ~led);
                fails = fails + 1;
            end
        end

        if (fails == 0) $display("ТЕСТ ПРОЙДЕН");
        else            $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", fails);
        $finish;
    end
endmodule
