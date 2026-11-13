// Урок 17: MAC — «умножить и прибавить» (multiply-accumulate).
// Каждый такт с en = 1: acc = acc + w * x. clr = 1 начинает новую сумму с init.
// w и x — числа со знаком 8 бит (int8), acc — 25 бит со знаком:
// 784 * 127 * 127 = 12 645 136 < 2^24, значит 24 бита на число и 1 бит на знак.
// yosys кладёт умножение w * x в блок умножителя MULT9X9.
module mac (
    input  wire               clk,
    input  wire               clr,      // 1: acc = init (новая сумма)
    input  wire               en,       // 1: acc = acc + w * x
    input  wire signed [24:0] init,     // с чего начать: смещение нейрона
    input  wire signed [7:0]  w,        // вес, -128…127
    input  wire signed [7:0]  x,        // вход, -128…127
    output reg  signed [24:0] acc = 25'sd0
);
    always @(posedge clk) begin
        if (clr)
            acc <= init;
        else if (en)
            acc <= acc + w * x;         // все операнды со знаком — умножение со знаком
    end
endmodule
