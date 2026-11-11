// Тестбенч отладочного стенда: декодирует строки терминала и проверяет вспышку.
// CLK_HZ = 115_200 * 10: бит UART = 10 тактов, строка 10 раз в «секунду».
`timescale 1ns / 100ps
module tb_top;
    localparam integer CLK_HZ = 1_152_000;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;

    reg        btn = 1'b0;
    wire [1:0] led;
    wire       line;
    integer    errors = 0;

    top #(.CLK_HZ(CLK_HZ)) dut (.clk(clk), .btn_s1(btn), .led(led), .uart_tx(line));

    // Приёмник терминала — тот же uart_rx из шаблонов
    wire [7:0] rxd;
    wire       valid;
    uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(115_200)) term (.clk(clk), .rx(line), .data(rxd), .valid(valid));

    reg [31:0] lastline = 0;     // последние 4 символа
    integer    lines = 0;
    always @(posedge clk) if (valid) begin
        lastline = {lastline[23:0], rxd};
        if (rxd == 8'h0A) lines = lines + 1;
    end

    task press;                  // нажать на 30 мс и отпустить на 30 мс
        begin
            btn = 1'b1; repeat (CLK_HZ / 1000 * 30) @(negedge clk);
            btn = 1'b0; repeat (CLK_HZ / 1000 * 30) @(negedge clk);
        end
    endtask

    task expect_line;            // дождаться новой строки и сравнить
        input [15:0] text;
        integer n0;
        begin
            n0 = lines;
            wait (lines == n0 + 1);
            if (lastline !== {text, 8'h0D, 8'h0A}) begin
                errors = errors + 1;
                $display("ОШИБКА: строка %s, ожидали %s", lastline[31:16], text);
            end else $display("терминал: %s", text);
        end
    endtask

    integer flash_clocks = 0;
    always @(posedge clk) if (led[1] == 1'b0) flash_clocks = flash_clocks + 1;

    initial begin
        expect_line("00");
        press;
        if (flash_clocks == 0) begin errors = errors + 1; $display("ОШИБКА: LED1 не вспыхнул"); end
        press; press;
        expect_line("03");       // строка могла уйти в середине нажатий — берём следующую
        expect_line("03");
        // Нажатия идут через 60 мс, а вспышка длится 100 мс: три вспышки сливаются в одну
        // от первого нажатия до 100 мс после третьего: 60 + 60 + 100 = 220 мс.
        $display("LED1 горел %0d мс", flash_clocks / (CLK_HZ / 1000));
        if (flash_clocks != CLK_HZ / 1000 * 220) begin
            errors = errors + 1;
            $display("ОШИБКА: ожидали 220 мс");
        end
        if (errors == 0) $display("ТЕСТ ПРОЙДЕН");
        else             $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", errors);
        $finish;
    end

    initial begin #2_000_000_000; $display("ТАЙМАУТ"); $finish; end
endmodule
