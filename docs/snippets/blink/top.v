// Blink: LED0 мигает раз в секунду (0,5 с горит, 0,5 с погашен).
module top #(
    parameter integer CLK_HZ = 27_000_000   // частота clk; тестбенч ставит меньше
) (
    input  wire clk,     // 27 МГц, вывод 4
    output wire led0     // LED0, вывод 15, горит при 0
);
    localparam integer HALF = CLK_HZ / 2 - 1;   // 13 499 999 тактов = 0,5 с

    reg [23:0] cnt   = 24'd0;   // 2^24 = 16 777 216 > 13 499 999 → 24 бита
    reg        state = 1'b0;    // 1 = светодиод горит

    always @(posedge clk) begin
        if (cnt == HALF) begin
            cnt   <= 24'd0;
            state <= ~state;
        end else begin
            cnt <= cnt + 1'b1;
        end
    end

    assign led0 = ~state;       // светодиоды горят по нулю
endmodule
