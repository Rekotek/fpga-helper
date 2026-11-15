// Tang Nano 9K, первый проект: бегущий огонь на 6 светодиодах, кнопка S1 меняет направление.
// Отличия от 20K: такт на выводе 52, светодиоды 10…16 и кнопки 3, 4 — в банке 3 на 1,8 В,
// кнопки при нажатии дают 0 (поэтому PRESSED = 1'b0).
module top #(
    parameter integer CLK_HZ  = 27_000_000, // частота clk; тестбенч ставит меньше
    parameter integer STEP_HZ = 8           // шагов огня в секунду
) (
    input  wire       clk,      // 27 МГц, вывод 52
    input  wire       btn_s1,   // кнопка S1, вывод 3 (банк 3, 1,8 В), нажата = 0
    output wire [5:0] led       // LED0…LED5, выводы 10, 11, 13, 14, 15, 16, горят по нулю
);
    localparam integer STEP_LAST = CLK_HZ / STEP_HZ - 1;   // 3 374 999 тактов = 0,125 с
    localparam integer W         = $clog2(STEP_LAST + 1);  // 22 бита

    wire s1_press;
    button #(.CLK_HZ(CLK_HZ), .PRESSED(1'b0)) b_s1 (
        .clk(clk), .btn(btn_s1), .level(), .press(s1_press)
    );

    reg [W-1:0] cnt  = {W{1'b0}};
    reg [5:0]   run  = 6'b000001;   // какой светодиод горит (1 = горит)
    reg         left = 1'b1;        // направление: 1 — к LED5

    always @(posedge clk) begin
        if (s1_press) left <= ~left;

        if (cnt == STEP_LAST) begin
            cnt <= {W{1'b0}};
            run <= left ? {run[4:0], run[5]} : {run[0], run[5:1]};
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

    assign led = ~run;              // светодиоды горят по нулю
endmodule
