// Проверка примеров страницы «Основы» (/verilog/basics): мигалка и <= против =.
`timescale 1ns/1ps
module tb_intro;
    reg clk = 1'b0;
    always #1 clk = ~clk;

    // HALF = 4 и 2: период 8 и 4 такта; за 80 тактов — 10 и 20 включений
    wire on0, on1;
    blink #(.HALF(4)) b0 (.clk(clk), .on(on0));
    blink #(.HALF(2)) b1 (.clk(clk), .on(on1));

    integer t0 = 0, t1 = 0, err = 0;
    always @(posedge on0) t0 = t0 + 1;
    always @(posedge on1) t1 = t1 + 1;

    // <= и = на отдельном такте sclk
    reg sclk = 1'b0;
    reg a = 1'b0, b = 1'b1;
    reg c = 1'b0, d = 1'b1;
    always @(posedge sclk) begin
        a <= b;
        b <= a;
    end
    always @(posedge sclk) begin
        c = d;
        d = c;
    end

    initial begin
        $display("до:    a=%b b=%b | c=%b d=%b", a, b, c, d);
        #1 sclk = 1; #1 sclk = 0;
        $display("такт1: a=%b b=%b | c=%b d=%b", a, b, c, d);
        #1 sclk = 1; #1 sclk = 0;
        $display("такт2: a=%b b=%b | c=%b d=%b", a, b, c, d);

        #156;                                   // 80 тактов clk от начала
        if (t0 != 10)  begin err = err + 1; $display("ОШИБКА: on0 включался %0d раз, ждали 10", t0); end
        if (t1 != 20) begin err = err + 1; $display("ОШИБКА: on1 включался %0d раз, ждали 20", t1); end
        if (err == 0) $display("ТЕСТ ПРОЙДЕН");
        else          $display("ТЕСТ НЕ ПРОЙДЕН");
        $finish;
    end
endmodule
