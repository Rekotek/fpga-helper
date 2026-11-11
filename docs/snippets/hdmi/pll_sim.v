// Урок 13: модель PLL + CLKDIV — только для симуляции (Icarus не знает rPLL и CLKDIV).
// Тот же модуль pll с теми же портами. clk_x5 — 371,25 МГц (полпериод 1,347 нс),
// clk_pix получаем из него делением на 5: меняем на каждом пятом фронте clk_x5,
// поэтому фронты двух тактов совпадают, как у настоящего CLKDIV.
// LOCK модель поднимает через 5 мкс; до LOCK clk_pix стоит (CLKDIV в сбросе).
`timescale 1ns / 1ps

module pll (
    input  wire clkin,          // 27 МГц (модели не нужен)
    output reg  clk_x5  = 1'b0, // 371,25 МГц
    output reg  clk_pix = 1'b0, // 74,25 МГц
    output reg  lock    = 1'b0
);
    localparam real HALF_NS = 1000.0 / 371.25 / 2.0;   // 1,347 нс

    integer edges = 0;

    always begin
        #(HALF_NS);
        clk_x5 = ~clk_x5;
        if (lock) begin
            edges = edges + 1;
            if (edges == 5) begin   // 5 полупериодов clk_x5 = полпериода clk_pix
                edges   = 0;
                clk_pix = ~clk_pix;
            end
        end
    end

    initial #5_000 lock = 1'b1;
endmodule
