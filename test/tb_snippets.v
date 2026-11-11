// Проверка шаблонов справочника: tick_gen, button, pwm, fsm, uart_tx -> uart_rx, pulse_sync.
`timescale 1ns / 100ps
module tb_snippets;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;
    reg clk2 = 1'b0;
    always #6.17 clk2 = ~clk2;            // второй домен ≈ 81 МГц

    integer errors = 0;

    // ---- tick_gen: 100 Гц при CLK_HZ = 1000 → тик каждые 10 тактов
    wire tick;
    tick_gen #(.CLK_HZ(1000), .TICK_HZ(100)) t0 (.clk(clk), .tick(tick));
    integer ticks = 0;
    always @(posedge clk) if (tick) ticks = ticks + 1;

    // ---- button: CLK_HZ = 1000 → опрос раз в 10 тактов
    reg  btn = 1'b0;
    wire b_level, b_press;
    button #(.CLK_HZ(1000)) b0 (.clk(clk), .btn(btn), .level(b_level), .press(b_press));
    integer presses = 0;
    always @(posedge clk) if (b_press) presses = presses + 1;

    // ---- pwm: duty 64 → 64 из 256
    wire p_out;
    pwm p0 (.clk(clk), .duty(8'd64), .out(p_out));
    integer highs = 0, samples = 0;

    // ---- fsm: CLK_HZ = 5 → фаза 5 тактов
    reg rst = 1'b1;
    wire [2:0] light;
    fsm #(.CLK_HZ(5)) f0 (.clk(clk), .rst(rst), .light(light));

    // ---- UART: BAUD так, чтобы бит = 10 тактов
    reg        start = 1'b0;
    reg  [7:0] txd = 8'h00;
    wire       line, busy, valid;
    wire [7:0] rxd;
    uart_tx #(.CLK_HZ(100), .BAUD(10)) tx0 (.clk(clk), .start(start), .data(txd), .tx(line), .busy(busy));
    uart_rx #(.CLK_HZ(100), .BAUD(10)) rx0 (.clk(clk), .rx(line), .data(rxd), .valid(valid));
    integer got = 0;
    reg [7:0] last = 8'h00;
    always @(posedge clk) if (valid) begin got = got + 1; last = rxd; end

    // ---- pulse_sync: 27 МГц → 81 МГц
    reg  pa = 1'b0;
    wire pb;
    pulse_sync s0 (.clk_a(clk), .pulse_a(pa), .clk_b(clk2), .pulse_b(pb));
    integer pbs = 0;
    always @(posedge clk2) if (pb) pbs = pbs + 1;

    task send(input [7:0] b);
        begin
            @(negedge clk); txd = b; start = 1'b1;
            @(negedge clk); start = 1'b0;
            wait (!busy);
        end
    endtask

    integer i;
    initial begin
        // tick_gen
        repeat (100) @(posedge clk);
        if (ticks < 9 || ticks > 11) begin errors = errors + 1; $display("tick_gen: %0d тиков", ticks); end
        // pwm: ровно 256 тактов
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk); #1;
            samples = samples + 1;
            if (p_out) highs = highs + 1;
        end
        if (highs != 64) begin errors = errors + 1; $display("pwm: %0d из 256", highs); end

        // button: нажатие с дребезгом 3 такта, держим 40, отпускаем с дребезгом
        for (i = 0; i < 3; i = i + 1) begin
            btn = 1'b1; @(posedge clk); btn = 1'b0; @(posedge clk);
        end
        btn = 1'b1; repeat (40) @(posedge clk);
        for (i = 0; i < 3; i = i + 1) begin
            btn = 1'b0; @(posedge clk); btn = 1'b1; @(posedge clk);
        end
        btn = 1'b0; repeat (40) @(posedge clk);
        if (presses != 1) begin errors = errors + 1; $display("button: %0d нажатий", presses); end

        // fsm: после сброса красный, через 5 тактов зелёный, ещё через 5 жёлтый
        @(negedge clk); rst = 1'b0;
        if (light != 3'b100) begin errors = errors + 1; $display("fsm: старт %b", light); end
        repeat (5) @(negedge clk);
        if (light != 3'b001) begin errors = errors + 1; $display("fsm: 5 тактов %b", light); end
        repeat (5) @(negedge clk);
        if (light != 3'b010) begin errors = errors + 1; $display("fsm: 10 тактов %b", light); end
        repeat (5) @(negedge clk);
        if (light != 3'b100) begin errors = errors + 1; $display("fsm: 15 тактов %b", light); end

        // UART
        send("H"); send(8'hA5);
        repeat (30) @(posedge clk);
        if (got != 2 || last != 8'hA5) begin errors = errors + 1; $display("uart: принято %0d, последний %h", got, last); end

        // pulse_sync: 5 импульсов с паузой
        for (i = 0; i < 5; i = i + 1) begin
            @(negedge clk); pa = 1'b1; @(negedge clk); pa = 1'b0;
            repeat (3) @(negedge clk);
        end
        repeat (10) @(posedge clk);
        if (pbs != 5) begin errors = errors + 1; $display("pulse_sync: %0d импульсов", pbs); end

        if (errors == 0) $display("ВСЕ ШАБЛОНЫ: ТЕСТ ПРОЙДЕН");
        else             $display("ОШИБОК: %0d", errors);
        $finish;
    end
endmodule
