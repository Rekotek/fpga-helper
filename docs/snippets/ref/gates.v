// #region module
// Урок 2: шесть логических вентилей на двух кнопках.
// Чисто комбинационная схема: нет такта, нет памяти.
module gates (
    input  wire       btn_s1,   // кнопка S1, вывод 88, нажата = 1
    input  wire       btn_s2,   // кнопка S2, вывод 87, нажата = 1
    output wire [5:0] led       // LED0..LED5, выводы 15..20, горят при 0
);
    // #region wires
    wire a, b;                  // короткие имена для входов: просто провода
    assign a = btn_s1;
    assign b = btn_s2;

    wire [5:0] f;               // 1 значит «светодиод должен гореть»
    assign f[0] = ~a;           // NOT
    assign f[1] = a & b;        // AND
    assign f[2] = a | b;        // OR
    assign f[3] = a ^ b;        // XOR
    assign f[4] = ~(a & b);     // NAND
    assign f[5] = ~(a | b);     // NOR

    assign led = ~f;            // светодиоды горят по нулю: переворачиваем все шесть битов
    // #endregion wires
endmodule
// #endregion module
