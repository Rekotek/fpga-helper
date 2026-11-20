// Та же сумма деревом из трёх ступеней с регистрами между ними (конвейер).
module sum_pipe (
    input  wire       clk,               // вывод 4, 27 МГц
    output wire [5:0] led                // выводы 15–20, активный 0
);
    reg [127:0] src = 128'h1;
    always @(posedge clk)
        src <= {src[126:0], src[127] ^ src[125] ^ src[100] ^ src[98]};

    // #region pipe
    reg [16:0] s1_0 = 17'd0, s1_1 = 17'd0, s1_2 = 17'd0, s1_3 = 17'd0;   // ступень 1: 4 суммы пар
    reg [17:0] s2_0 = 18'd0, s2_1 = 18'd0;                               // ступень 2: 2 суммы
    reg [18:0] sum  = 19'd0;                                             // ступень 3: итог
    always @(posedge clk) begin
        s1_0 <= src[15:0]  + src[31:16];
        s1_1 <= src[47:32] + src[63:48];
        s1_2 <= src[79:64] + src[95:80];
        s1_3 <= src[111:96] + src[127:112];
        s2_0 <= s1_0 + s1_1;
        s2_1 <= s1_2 + s1_3;
        sum  <= s2_0 + s2_1;
    end
    // #endregion pipe

    assign led = ~sum[18:13];
endmodule
