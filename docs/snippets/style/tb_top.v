// Тестбенч шаблона: 3 нажатия S1 → 3, сброс S2 → 0, ещё 1 нажатие → 1.
// Самопроверка: тест сам пишет «ТЕСТ ПРОЙДЕН», на диаграмму смотреть не обязательно.
`timescale 1ns / 100ps
module tb_top;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;

    reg        s1 = 1'b0, s2 = 1'b0;
    wire [5:0] led;
    integer    errors = 0;

    // CLK_HZ = 1000: опрос кнопок каждые 10 тактов, нажатие на 50 тактов
    top #(.CLK_HZ(1000)) dut (.clk(clk), .btn_s1(s1), .btn_s2(s2), .led(led));

    task press;
        begin
            @(negedge clk) s1 = 1'b1;
            repeat (50) @(negedge clk);
            s1 = 1'b0;
            repeat (50) @(negedge clk);
        end
    endtask

    task expect;
        input [5:0] v;
        begin
            if (~led !== v) begin
                errors = errors + 1;
                $display("ОШИБКА: счётчик %0d, ожидали %0d", ~led, v);
            end
        end
    endtask

    initial begin
        repeat (5) @(negedge clk);
        expect(6'd0);
        press; press; press;
        expect(6'd3);
        s2 = 1'b1; repeat (5) @(negedge clk); s2 = 1'b0;
        expect(6'd0);
        press;
        expect(6'd1);
        if (errors == 0) $display("ТЕСТ ПРОЙДЕН");
        else             $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", errors);
        $finish;
    end
endmodule
