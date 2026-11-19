// Две мигалки с разной частотой на LED0 и LED1.
module top (
    input  wire       clk,               // вывод 4, 27 МГц
    output wire [5:0] led                // выводы 15–20, активный 0
);
    localparam CLK_HZ = 27_000_000;

    wire on0;
    wire on1;

    blink #(.HALF(CLK_HZ / 2)) b0 (      // 1 Гц
        .clk (clk),
        .on  (on0)
    );

    blink #(.HALF(CLK_HZ / 8)) b1 (      // 4 Гц
        .clk (clk),
        .on  (on1)
    );

    assign led[0]   = ~on0;              // активный 0
    assign led[1]   = ~on1;
    assign led[5:2] = 4'b1111;           // выключены
endmodule
