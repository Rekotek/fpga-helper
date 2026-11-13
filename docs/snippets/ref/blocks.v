// Справочник языка: always, if, case, for, function — фрагменты уроков 4, 9, 13, 19.
// В модуле собраны рядом только для проверки (симуляция + синтез).
module blocks #(
    parameter integer CLK_HZ = 27_000_000   // частота clk; тестбенч ставит меньше
) (
    input  wire       clk,      // 27 МГц, вывод 4
    input  wire       go,       // 1 на такт: следующий символ
    input  wire [7:0] d,        // байт для подсчёта единиц
    output wire       led0,     // LED0, вывод 15, горит при 0
    output reg  [7:0] char,     // символ строки (таблица)
    output reg        done = 1'b0,  // 1 на такт: строка кончилась
    output reg  [3:0] ones,     // сколько единиц в d
    output wire [7:0] pat_out   // узор для адреса d
);
    // #region clocked
    localparam integer HALF = CLK_HZ / 2 - 1;  // 0,5 с; считаем от 0, поэтому «− 1»

    reg [23:0] cnt   = 24'd0;   // счётчик тактов: 24 триггера
    reg        state = 1'b0;    // 1 = светодиод должен гореть

    always @(posedge clk) begin
        if (cnt == HALF) begin
            cnt   <= 24'd0;     // досчитали: сначала...
            state <= ~state;    // ...и переключаем светодиод
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

    assign led0 = ~state;       // светодиод горит по нулю
    // #endregion clocked

    // #region case
    reg [1:0] i = 2'd0;         // номер символа в строке

    always @(*) begin           // НЕ регистр: таблица из логики
        case (i)
            2'd0:    char = "H";
            2'd1:    char = "i";
            2'd2:    char = 8'h0D;      // \r — числом: в строках Verilog-2005 его нет
            default: char = 8'h0A;      // \n
        endcase
    end
    // #endregion case

    // #region pulse
    always @(posedge clk) begin
        done <= 1'b0;                   // по умолчанию импульса нет...
        if (go) begin
            i <= i + 1'b1;              // 3 → 0 само: 2 бита
            if (i == 2'd3)
                done <= 1'b1;           // ...а здесь есть: последнее присваивание выигрывает
        end
    end
    // #endregion pulse

    // #region for
    integer k;

    always @(*) begin
        ones = 4'd0;
        for (k = 0; k < 8; k = k + 1)   // 8 оборотов → 8 сумматоров, а не цикл во времени
            ones = ones + d[k];
    end
    // #endregion for

    // #region function
    function [7:0] pat;                 // узор: байт зависит от всех битов адреса
        input [22:0] a;
        pat = a[7:0] ^ a[15:8] ^ {1'b0, a[22:16]};
    endfunction

    assign pat_out = pat({15'd0, d});   // каждый вызов — своя копия схемы
    // #endregion function
endmodule
