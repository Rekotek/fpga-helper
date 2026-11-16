// Справочник языка: generate — размножить провода, экземпляры и выбрать
// вариант схемы по параметру. Модуль собран только для проверки.
module gen #(
    parameter integer N      = 4,   // сколько входов синхронизировать
    parameter integer INVERT = 1    // 1: светодиоды горят по нулю
) (
    input  wire         clk,        // 27 МГц, вывод 4
    input  wire [N-1:0] btn,        // асинхронные входы
    input  wire [7:0]   d,          // байт для разворота
    output wire [N-1:0] btn_sync,   // входы после синхронизаторов
    output wire [7:0]   rev,        // d задом наперёд: rev[0] = d[7]
    output wire [5:0]   led         // LED0..LED5, выводы 15..20
);
    // #region genfor
    genvar i;                       // переменная generate: живёт только при сборке

    generate
        for (i = 0; i < 8; i = i + 1) begin : g_rev   // имя блока — по желанию, но полезно
            assign rev[i] = d[7 - i];                 // 8 проводов, ни одной LUT
        end
    endgenerate
    // #endregion genfor

    // #region instarr
    genvar k;

    generate
        for (k = 0; k < N; k = k + 1) begin : g_sync
            sync2 s0 (.clk(clk), .d(btn[k]), .q(btn_sync[k]));  // N экземпляров
        end
    endgenerate
    // в тестбенче до экземпляра можно дотянуться по имени: dut.g_sync[2].s0
    // #endregion instarr

    // #region genif
    wire [5:0] on = {2'b00, btn_sync};  // 1 = светодиод должен гореть (N = 4)

    generate
        if (INVERT) begin : g_inv
            assign led = ~on;           // плата Tang Nano: горят по нулю
        end else begin : g_dir
            assign led = on;            // внешние светодиоды на GND: горят по единице
        end
    endgenerate
    // #endregion genif
endmodule
