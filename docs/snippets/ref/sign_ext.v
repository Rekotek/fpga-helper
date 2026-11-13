// Урок 11: отсчёт синуса 8 бит → 16 бит для I2S.
module sign_ext (
    input  wire [7:0]  s,                   // −127…127, дополнительный код
    output wire [15:0] sine                 // −2032…2032
);
    // #region ext
    // копируем знак в 4 старших бита и умножаем на 16 (4 нуля справа)
    assign sine = {{4{s[7]}}, s, 4'b0000};
    // #endregion ext
endmodule
