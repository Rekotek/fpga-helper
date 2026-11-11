// Отладочный стенд: считаем нажатия S1 и смотрим на них тремя способами.
//   LED0 — «пульс жизни»: мигает, значит прошивка загружена и такт идёт;
//   LED1 — вспышка 100 мс на каждое нажатие (растянутый импульс press);
//   терминал — счётчик нажатий в hex 10 раз в секунду.
module top #(
    parameter integer CLK_HZ = 27_000_000
) (
    input  wire       clk,      // 27 МГц, вывод 4
    input  wire       btn_s1,   // кнопка S1, вывод 88, нажата = 1
    output wire [1:0] led,      // LED0, LED1: выводы 15, 16, горят по нулю
    output wire       uart_tx   // к BL616 (USB), вывод 69
);
    // Пульс жизни: старший бит счётчика, 27 МГц / 2^25 ≈ 0,8 Гц
    reg [24:0] alive = 25'd0;
    always @(posedge clk) alive <= alive + 1'b1;

    wire press;
    button #(.CLK_HZ(CLK_HZ)) btn0 (
        .clk   (clk),
        .btn   (btn_s1),
        .level (),
        .press (press)
    );

    reg [7:0] presses = 8'd0;
    always @(posedge clk) if (press) presses <= presses + 1'b1;

    wire flash;
    pulse_stretch #(.CLK_HZ(CLK_HZ), .HOLD_MS(100)) str0 (
        .clk   (clk),
        .pulse (press),
        .out   (flash)
    );

    hex_tx #(.CLK_HZ(CLK_HZ), .BAUD(115_200), .RATE_HZ(10)) hex0 (
        .clk   (clk),
        .value (presses),
        .tx    (uart_tx)
    );

    assign led[0] = ~alive[24];   // светодиоды горят по нулю
    assign led[1] = ~flash;
endmodule
