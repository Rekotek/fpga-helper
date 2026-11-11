// ШИМ: счётчик + компаратор. duty = 0 → всегда 0, duty = 255 → 255 из 256.
// Частота ШИМ = CLK_HZ / 256 ≈ 105 кГц при 8 битах — мерцания не видно.
module pwm (
    input  wire       clk,
    input  wire [7:0] duty,    // коэффициент заполнения, 0..255
    output wire       out      // 1 — «включено»; для LED: assign led = ~out;
);
    reg [7:0] cnt = 8'd0;

    always @(posedge clk)
        cnt <= cnt + 1'b1;     // 255 + 1 = 0: счётчик сам заворачивается

    assign out = (cnt < duty); // именно <, а не <=
endmodule
