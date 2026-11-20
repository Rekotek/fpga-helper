// Конвейер считает ту же сумму, что и однотактная схема, но на 2 такта позже.
`timescale 1ns/1ps
module tb_sum;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    wire [5:0] led_c, led_p;
    sum_comb c0 (.clk(clk), .led(led_c));
    sum_pipe p0 (.clk(clk), .led(led_p));

    reg [18:0] h1 = 19'd0, h2 = 19'd0;          // сумма c0, задержанная на 1 и 2 такта
    integer k, err = 0;
    initial begin
        for (k = 0; k < 200; k = k + 1) begin
            @(posedge clk); #1;
            if (k >= 4 && p0.sum !== h2) begin
                err = err + 1;
                if (err < 5) $display("ОШИБКА: такт %0d: конвейер %0d, ждали %0d", k, p0.sum, h2);
            end
            h2 = h1;
            h1 = c0.sum;
        end
        if (err == 0) $display("ТЕСТ ПРОЙДЕН: 200 тактов, задержка конвейера 2 такта");
        else          $display("ТЕСТ НЕ ПРОЙДЕН: %0d ошибок", err);
        $finish;
    end
endmodule
