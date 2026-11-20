// Значения для временных диаграмм страницы «Основы».
// scripts/waves.py рисует по этому выводу SVG; test/check.sh сверяет, что картинки не устарели.
`timescale 1ns/1ps
module tb_waves;
    reg clk = 1'b0;
    always #5 clk = ~clk;                       // фронты в 5, 15, 25, … нс

    wire on;
    blink #(.HALF(4)) b0 (.clk(clk), .on(on));  // короткий период: 4 такта

    reg a = 1'b0, b = 1'b1;                     // <=
    reg c = 1'b0, d = 1'b1;                     // =
    always @(posedge clk) begin
        a <= b;
        b <= a;
    end
    always @(posedge clk) begin
        c = d;
        d = c;
    end

    integer k;
    initial begin
        $display("W 0 %0d %b %b %b %b %b", b0.cnt, b0.state, a, b, c, d);
        for (k = 1; k <= 10; k = k + 1) begin
            @(posedge clk); #1;                 // значение сразу после k-го фронта
            $display("W %0d %0d %b %b %b %b %b", k, b0.cnt, b0.state, a, b, c, d);
        end
        $finish;
    end
endmodule
