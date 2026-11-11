// Генератор тика: tick = 1 ровно на один такт TICK_HZ раз в секунду.
// Тик подают на разрешение (if (tick) ...), а НЕ на posedge.
module tick_gen #(
    parameter integer CLK_HZ  = 27_000_000,
    parameter integer TICK_HZ = 1_000
) (
    input  wire clk,
    output wire tick
);
    localparam integer LAST = CLK_HZ / TICK_HZ - 1;   // считаем с нуля
    localparam integer W    = $clog2(LAST + 1);       // хватает бит до LAST

    reg [W-1:0] cnt = {W{1'b0}};

    assign tick = (cnt == LAST);

    always @(posedge clk) begin
        if (tick) cnt <= {W{1'b0}};
        else      cnt <= cnt + 1'b1;
    end
endmodule
