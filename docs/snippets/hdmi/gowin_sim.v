// Урок 13: модели блоков Gowin — только для симуляции (Icarus их не знает).
// Два модуля в одном файле — исключение из правила, как pll_sim.v в уроке 12.
// Модели простые: показывают, ЧТО делает блок, а не его точные задержки.
`timescale 1ns / 1ps

// OSER10: 10 бит за пиксельный такт → по одному биту на каждом фронте FCLK
// (оба фронта: 5 периодов FCLK × 2 = 10 бит). Первым уходит D0.
module OSER10 #(
    parameter GSREN = "false",
    parameter LSREN = "true"
) (
    input  wire D0, D1, D2, D3, D4, D5, D6, D7, D8, D9,
    input  wire PCLK,               // пиксельный такт: когда брать новое слово
    input  wire FCLK,               // быстрый такт ×5
    input  wire RESET,
    output reg  Q = 1'b0
);
    reg [9:0] hold = 10'd0, sh = 10'd0;
    integer n = 0;

    always @(posedge PCLK)
        hold <= {D9, D8, D7, D6, D5, D4, D3, D2, D1, D0};

    always @(FCLK) begin            // и posedge, и negedge
        if (RESET) begin
            Q = 1'b0;
            n = 0;
        end else begin
            if (n == 0) sh = hold;
            Q = sh[n];
            n = (n == 9) ? 0 : n + 1;
        end
    end
endmodule

// TLVDS_OBUF: один сигнал → пара: O = I, OB = НЕ I.
module TLVDS_OBUF (
    input  wire I,
    output wire O,
    output wire OB
);
    assign O  = I;
    assign OB = ~I;
endmodule
