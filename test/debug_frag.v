// Фрагменты со страницы «Отладка»: печать переходов, x и !==, ^bus, сторож, `default_nettype none.
`default_nettype none
`timescale 1ns/100ps
module frag_dut(input wire clk, output wire [0:0] led);
    reg [1:0] state = 2'd0, next;
    always @(*) begin next = state + 1'b1; end
    always @(posedge clk) state <= next;
    reg [24:0] alive = 25'd0;
    always @(posedge clk) alive <= alive + 1'b1;
    assign led[0] = ~alive[24];
endmodule
module frag_tb;
    reg clk = 0; always #18.5 clk = ~clk;
    wire [0:0] led;
    frag_dut dut (.clk(clk), .led(led));
    reg [3:0] bus = 4'b10z1;
    integer n = 0;
    always @(posedge clk)
        if (dut.state != dut.next) begin n = n + 1; if (n < 3) $display("%t: %0d -> %0d", $time, dut.state, dut.next); end
    reg q = 1'bx;
    initial begin
        if (q != 1'b1) $display("ПЛОХО: != поймал x"); else $display("!= пропустил x (как написано)");
        if (q !== 1'b1) $display("!== поймал x");
        if (^bus === 1'bx) $display("в bus есть x или z");
        #200 $finish;
    end
    initial begin
        #50_000_000;
        $display("ТАЙМАУТ: тест не закончился");
        $finish;
    end
endmodule
`default_nettype wire
