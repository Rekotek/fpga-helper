// Петля: packet_tx → линия UART → uart_rx → packet_rx. Целый пакет и битый (помеха).
`timescale 1ns / 100ps
module tb_packet;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;
    reg        start = 1'b0;
    reg  [7:0] cmd = 8'h00, d0 = 8'h00, d1 = 8'h00;
    wire       line, busy;
    reg        noise = 1'b0;                 // 1 — портим линию
    wire       rx_line = line ^ noise;
    wire [7:0] rx_data, c, a, b;
    wire       rx_valid, ok, bad;
    packet_tx #(.CLK_HZ(100), .BAUD(10)) ptx (.clk(clk), .start(start), .cmd(cmd), .d0(d0), .d1(d1), .tx(line), .busy(busy));
    uart_rx   #(.CLK_HZ(100), .BAUD(10)) urx (.clk(clk), .rx(rx_line), .data(rx_data), .valid(rx_valid));
    packet_rx prx (.clk(clk), .byte_in(rx_data), .byte_ok(rx_valid), .cmd(c), .d0(a), .d1(b), .valid(ok), .bad(bad));
    integer oks = 0, bads = 0, errors = 0;
    always @(posedge clk) begin
        if (ok)  begin oks = oks + 1; if (c !== 8'h4D || a !== 8'h05 || b !== 8'h09) errors = errors + 1; end
        if (bad) bads = bads + 1;
    end
    task send; begin
        @(negedge clk); cmd = 8'h4D; d0 = 8'h05; d1 = 8'h09; start = 1'b1;
        @(negedge clk); start = 1'b0;
        @(negedge clk); wait (!busy);
        repeat (30) @(negedge clk);
    end endtask
    initial begin
        send;                                   // целый
        fork send; begin repeat (365) @(negedge clk); noise = 1'b1; repeat (10) @(negedge clk); noise = 1'b0; end join  // бит d1 испорчен
        send;                                   // снова целый
        if (oks == 2 && bads == 1 && errors == 0) $display("ПАКЕТЫ: ТЕСТ ПРОЙДЕН (целых 2, битых 1)");
        else $display("ОШИБКА: целых %0d, битых %0d, неверных %0d", oks, bads, errors);
        $finish;
    end
endmodule
