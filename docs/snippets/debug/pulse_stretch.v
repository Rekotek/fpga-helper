// Отладка на плате: импульс в 1 такт (37 нс) глазом не увидеть.
// Модуль растягивает его до HOLD_MS миллисекунд. Новый импульс перезапускает отсчёт.
module pulse_stretch #(
    parameter integer CLK_HZ  = 27_000_000,  // частота clk
    parameter integer HOLD_MS = 100          // сколько держать выход после импульса, мс
) (
    input  wire clk,
    input  wire pulse,      // импульс любой длины, хоть 1 такт
    output reg  out = 1'b0  // 1 в течение HOLD_MS мс после последнего импульса
);
    localparam integer LAST = CLK_HZ / 1000 * HOLD_MS - 1;   // 2 699 999 при 100 мс
    localparam integer W    = $clog2(LAST + 1);              // 22 бита

    reg [W-1:0] cnt = {W{1'b0}};

    always @(posedge clk) begin
        if (pulse) begin
            cnt <= LAST;            // заново на полный срок
            out <= 1'b1;
        end else if (cnt == 0) begin
            out <= 1'b0;            // срок вышел
        end else begin
            cnt <= cnt - 1'b1;
        end
    end
endmodule
