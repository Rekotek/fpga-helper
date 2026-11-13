// Тестбенч справочника языка: проверяет все модули docs/snippets/ref/
// и заодно показывает приёмы тестбенча из уроков 4–20.
// Запуск из папки с ram.hex: iverilog -g2005 -o t.vvp tb_ref.v *.v && vvp -n t.vvp
// #region timescale
`timescale 1ns / 100ps
// #endregion timescale

module tb_ref;
    // #region clock
    reg clk = 1'b0;                     // начальное значение обязательно: иначе ~x = x
    always #18.5 clk = ~clk;            // период 37 нс ≈ 27 МГц
    // #endregion clock

    integer errors = 0;

    // ---------- blocks: blink, таблица, импульс, for, function ----------
    reg        go = 1'b0;
    reg  [7:0] d  = 8'd0;
    wire       led0, done;
    wire [7:0] char, pat_out;
    wire [3:0] ones;

    // #region dut
    blocks #(.CLK_HZ(20)) dut (         // 20 «Гц»: полсекунды = 10 тактов
        .clk(clk), .go(go), .d(d), .led0(led0),
        .char(char), .done(done), .ones(ones), .pat_out(pat_out)
    );
    // #endregion dut

    // #region task
    task next_char;                     // «нажать» go на один такт
        begin
            @(negedge clk) go = 1'b1;   // входы меняем подальше от фронта
            @(negedge clk) go = 1'b0;
        end
    endtask
    // #endregion task

    // ---------- ram32: синхронное чтение и запись по байтам ----------
    reg         en = 1'b0;
    reg  [3:0]  we = 4'b0000;
    reg  [1:0]  addr = 2'd0;
    reg  [31:0] wdata = 32'd0;
    wire [31:0] q;
    ram32 #(.AW(2), .FILE("ram.hex")) ram (
        .clk(clk), .en(en), .we(we), .addr(addr), .wdata(wdata), .q(q)
    );

    task ram_access (input [1:0] a, input [3:0] w, input [31:0] v);
        begin
            @(negedge clk) begin en = 1'b1; addr = a; we = w; wdata = v; end
            @(negedge clk) begin en = 1'b0; we = 4'b0000; end   // q уже готов
        end
    endtask

    // ---------- Знаковые числа ----------
    reg                clr = 1'b0, men = 1'b0;
    reg  signed [7:0]  w = 8'sd0, x = 8'sd0;
    wire signed [24:0] acc;
    mac m0 (.clk(clk), .clr(clr), .en(men), .init(25'sd100), .w(w), .x(x), .acc(acc));

    reg  signed [24:0] sum = 25'sd0;
    wire        [7:0]  act;
    relu_sat #(.SHIFT(10)) rs0 (.acc(sum), .act(act));

    reg  [7:0]  s = 8'd0;
    wire [15:0] sine;
    sign_ext se0 (.s(s), .sine(sine));

    // ---------- gates: таблица истинности ----------
    reg  [1:0] btn = 2'b00;
    wire [5:0] led;
    gates g0 (.btn_s1(btn[0]), .btn_s2(btn[1]), .led(led));

    // ---------- Проверка ----------
    // #region check
    task check (input [255:0] what, input [31:0] got, input [31:0] want);
        begin
            if (got !== want) begin     // !== ловит и x: != его пропустит
                $display("ОШИБКА %0s: %h, ожидали %h", what, got, want);
                errors = errors + 1;
            end
        end
    endtask
    // #endregion check

    integer n, t0, f;
    reg [7:0] str [0:3];

    initial begin
        // #region dump
        $dumpfile("tb_ref.vcd");
        $dumpvars(0, tb_ref);           // все сигналы тестбенча и вложенных модулей
        // #endregion dump

        // blink: LED0 переключается каждые HALF + 1 = 10 тактов
        // #region wait
        wait (led0 == 1'b0);            // ждать, пока условие не станет истинным
        t0 = $time;
        @(posedge led0);                // до следующего фронта сигнала
        $display("LED0 горел %0d нс = %0d тактов", $time - t0, ($time - t0) / 37);
        // #endregion wait
        check("blink", ($time - t0) / 37, 10);

        // строка: четыре символа по кругу, done в конце
        for (n = 0; n < 4; n = n + 1) begin
            str[n] = char;
            if (n < 3) next_char;
        end
        check("H", str[0], "H");
        check("i", str[1], "i");
        check("CR", str[2], 8'h0D);
        check("LF", str[3], 8'h0A);
        @(negedge clk) go = 1'b1;
        @(posedge clk) #1 check("done", done, 1'b1);
        @(negedge clk) go = 1'b0;
        check("i по кругу", dut.i, 2'd0);  // иерархическое имя: только в тестбенче

        // for в схеме и function
        d = 8'b1011_0110;  #1;
        check("ones", ones, 4'd5);
        check("pat", pat_out, 8'hB6);

        // память: начальное содержимое из файла, запись одного байта
        ram_access(2'd2, 4'b0000, 32'd0);
        check("ram[2]", q, 32'hDEAD_BEEF);
        ram_access(2'd2, 4'b0001, 32'h0000_0042);   // sb: только младший байт
        ram_access(2'd2, 4'b0000, 32'd0);
        check("ram[2] после sb", q, 32'hDEAD_BE42);

        // MAC: 100 + (−3)·2 + (−3)·(−5) = 109
        @(negedge clk) clr = 1'b1;
        @(negedge clk) begin clr = 1'b0; men = 1'b1; w = -8'sd3; x = 8'sd2; end
        @(negedge clk) x = -8'sd5;
        @(negedge clk) men = 1'b0;
        // #region signed_print
        $display("x = %0d со знаком, %0d те же биты без знака", x, $unsigned(x));
        // #endregion signed_print
        check("mac", acc, 25'sd109);

        // ReLU и насыщение: SHIFT = 10, делим на 1024
        sum = -25'sd2048;       #1 check("relu −2", act, 8'd0);
        sum =  25'sd5120;       #1 check("5", act, 8'd5);
        sum =  25'sd1_000_000;  #1 check("насыщение", act, 8'd127);

        // расширение знака: −12 → −192
        s = -8'sd12;  #1 check("sine −12", sine, 16'hFF40);
        s =  8'sd12;  #1 check("sine 12", sine, 16'h00C0);

        // вентили: обе кнопки нажаты
        btn = 2'b11;  #1 check("gates 11", led, 6'b111001);  // горят LED1 (AND) и LED2 (OR)
        btn = 2'b01;  #1 check("gates 01", led, 6'b100011);

        // #region file
        f = $fopen("out.txt", "w");
        for (n = 0; n < 4; n = n + 1)
            $fdisplay(f, "%02x", str[n]);   // как $display, но в файл
        $fclose(f);
        // #endregion file

        // #region finish
        if (errors == 0) $display("ТЕСТ ПРОЙДЕН");
        else             $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", errors);
        $finish;                        // без него такт тикает вечно
        // #endregion finish
    end

    // #region watchdog
    initial begin                       // сторож: схема зависла — не ждём вечно
        #1_000_000;
        $display("ТЕСТ НЕ ПРОЙДЕН: таймаут");
        $finish;
    end
    // #endregion watchdog
endmodule
