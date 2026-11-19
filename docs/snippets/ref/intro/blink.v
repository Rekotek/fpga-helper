// Мигалка: выход on переключается каждые HALF тактов.
module blink #(
    parameter HALF = 13_500_000          // полпериода в тактах (1 Гц при 27 МГц)
) (
    input  wire clk,                     // такт
    output wire on                       // 1 — светодиод включён
);
    reg [24:0] cnt   = 25'd0;            // до 33,5 млн тактов
    reg        state = 1'b0;

    always @(posedge clk) begin
        if (cnt == HALF - 1) begin
            cnt   <= 25'd0;
            state <= ~state;
        end else begin
            cnt   <= cnt + 1'b1;
        end
    end

    assign on = state;
endmodule
