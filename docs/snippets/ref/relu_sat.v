// Урок 17: выход нейрона — сдвиг со знаком, ReLU и насыщение до 0…127.
module relu_sat #(
    parameter integer SHIFT = 10            // сдвиг после суммы (число из train.py)
) (
    input  wire signed [24:0] acc,          // сумма нейрона
    output wire        [7:0]  act           // выход: 0…127
);
    // #region sat
    wire signed [24:0] sh  = acc >>> SHIFT; // >>> со знаком: −2048 >>> 10 = −2
    assign act = (sh < 0)   ? 8'd0   :      // ReLU: минус → 0
                 (sh > 127) ? 8'd127 :      // насыщение: больше 127 не бывает
                              sh[7:0];
    // #endregion sat
endmodule
