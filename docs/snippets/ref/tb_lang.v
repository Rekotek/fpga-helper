// Тестбенч справочника языка, часть 2: проверяет gen.v, sync2.v, more.v
// и печатает опыты со страниц «Операторы», «Директивы», «Системные задачи».
// Запуск: iverilog -g2005 -o l.vvp tb_lang.v gen.v sync2.v more.v && vvp -n l.vvp
`timescale 1ns / 100ps

// #region define
`define CLK_HZ   27_000_000             // макрос: текстовая подстановка
`define HALF(f)  ((f) / 2 - 1)          // макрос с аргументом — скобки обязательны
// #endregion define

module tb_lang;
    reg clk = 1'b0;
    always #18.5 clk = ~clk;

    integer errors = 0;

    task check (input [255:0] what, input [31:0] got, input [31:0] want);
        begin
            if (got !== want) begin
                $display("ОШИБКА %0s: %h, ожидали %h", what, got, want);
                errors = errors + 1;
            end
        end
    endtask

    // ---------- gen: generate ----------
    reg  [3:0] btn = 4'b0000;
    reg  [7:0] d   = 8'b1100_0001;
    wire [3:0] btn_sync;
    wire [7:0] rev;
    wire [5:0] led;
    gen #(.N(4), .INVERT(1)) dut (
        .clk(clk), .btn(btn), .d(d), .btn_sync(btn_sync), .rev(rev), .led(led)
    );

    // ---------- more: +:, casez, $clog2, асинхронный сброс ----------
    reg         rst  = 1'b0;
    reg  [31:0] word = 32'hDD_CC_BB_AA;
    reg  [1:0]  k    = 2'd0;
    reg  [3:0]  req  = 4'b0000;
    wire [7:0]  byte_k;
    wire [1:0]  who;
    wire        any, last;
    wire [3:0]  cnt_a;
    more #(.DEPTH(10)) m0 (
        .clk(clk), .rst(rst), .word(word), .k(k), .req(req),
        .byte_k(byte_k), .who(who), .any(any), .cnt_a(cnt_a), .last(last)
    );

    // ---------- skeleton: весь язык на одном экране ----------
    wire [5:0] sk_led;
    wire [7:0] sk_code;
    skeleton #(.CLK_HZ(8), .N(4)) sk (.clk(clk), .btn(btn), .led(sk_led), .code(sk_code));

    // ---------- опыты ----------
    reg  [7:0] a = 8'd200, b = 8'd100;
    reg  [7:0] avg8, num;
    reg  [8:0] avg9;
    reg  [3:0] m = 4'b0110, n = 4'b0010;
    reg  [3:0] u;                       // без начального значения: x
    reg  [3:0] sel;
    reg  [1:0] got;
    reg        r;
    integer    seed, pm;

    initial begin
        // generate: разворот и синхронизатор (2 такта задержки)
        #1 check("rev", rev, 8'b1000_0011);
        btn = 4'b0101;
        @(posedge clk); #1 check("sync через 1 такт", btn_sync, 4'b0000);
        @(posedge clk); #1 check("sync через 2 такта", btn_sync, 4'b0101);
        check("led (INVERT)", led, 6'b111010);
        check("meta внутри", dut.g_sync[2].s0.meta, 1'b1);

        // +: — выбрать k-й байт
        k = 2'd2; #1 check("word[8*k +: 8]", byte_k, 8'hCC);
        // casez: старший запрос
        req = 4'b0110; #1 check("casez 0110", who, 2'd2);
        req = 4'b0000; #1 check("casez 0000", any, 1'b0);
        // $clog2 и счётчик 0…9
        check("ширина счётчика", m0.W, 4);
        // асинхронный сброс: срабатывает сразу, без фронта такта
        @(negedge clk); rst = 1'b1; #1 check("сброс сразу", cnt_a, 4'd0);
        rst = 1'b0;
        // skeleton: кнопки 0101 → автомат в S_RUN → на тике code = 5 + 1
        repeat (20) @(posedge clk);
        #1 check("skeleton code", sk_code, 8'd6);
        check("skeleton led", sk_led, 6'b111001);   // ~6, горят по нулю

        // #region numbers
        num = 'b101;     $display("'b101    → %b", num);    // без ширины: дополняется нулями
        num = 8'bz;      $display("8'bz     → %b", num);    // z и x дополняют слева сами собой
        num = 8'bx1;     $display("8'bx1    → %b", num);
        num = -8'd3;     $display("-8'd3    → %b = %0d", num, num);   // дополнительный код
        num = 'hFFF;     $display("'hFFF    → %h", num);    // не влезло в 8 бит: старшие отброшены
        num = 8'o17;     $display("8'o17    → %0d", num);   // восьмеричное
        // #endregion numbers

        // #region width
        avg8 = (a + b) >> 1;            // a + b считается в 8 битах: 300 → 44
        avg9 = (a + b) >> 1;            // слева 9 бит — и сумма считается в 9
        $display("avg8 = %0d, avg9 = %0d", avg8, avg9);
        $display("4'd15 + 1'b1 = %0d", 4'd15 + 1'b1);   // в $display — по ширине операндов
        // #endregion width

        // #region prec
        $display("m & n == 2:   %b", m & n == 4'd2);    // = m & (n == 2)
        $display("(m & n) == 2: %b", (m & n) == 4'd2);
        // #endregion prec

        // #region xif
        if (u == 4'd0) $display("u == 0");
        else           $display("u == 0 не истина: u = %b", u);
        // #endregion xif

        // #region clog2tb
        $display("$clog2: 1→%0d 2→%0d 8→%0d 9→%0d 27 млн→%0d",
                 $clog2(1), $clog2(2), $clog2(8), $clog2(9), $clog2(`CLK_HZ));
        // #endregion clog2tb

        // #region formats
        $display("%%b %b | %%o %o | %%d [%d] | %%0d [%0d] | %%h %h | %%c %c",
                 8'd65, 8'd65, 8'd65, 8'd65, 8'd65, 8'd65);
        $display("%%s %s | %%m %m | %%5d [%5d] | %%f %f | %%e %e",
                 "Hi", 42, 3.5, 3.5);
        // #endregion formats

        // #region macro
        $display("HALF = %0d", `HALF(`CLK_HZ));
`ifdef FAST_SIM
        $display("режим FAST_SIM");
`else
        $display("обычный режим");
`endif
        // #endregion macro

        // #region strobe
        r = 1'b1;
        r <= 1'b0;                      // запланировано на конец шага
        $display("$display: r = %b", r);  // печатает сразу — старое значение
        $strobe ("$strobe:  r = %b", r);  // печатает в конце шага — новое
        // #endregion strobe
        #1;

        // #region casex
        sel = 4'b1x00;                  // средний бит неизвестен
        case (sel)
            4'b1000: got = 2'd3;
            4'b1100: got = 2'd2;
            default: got = 2'd0;
        endcase
        $display("case  1x00 → %0d", got);
        casez (sel)
            4'b1???: got = 2'd3;
            default: got = 2'd0;
        endcase
        $display("casez 1x00 → %0d", got);
        casex (sel)
            4'b1100: got = 2'd2;        // x на входе совпал с 1 образца
            4'b1000: got = 2'd3;
            default: got = 2'd0;
        endcase
        $display("casex 1x00 → %0d", got);
        // #endregion casex

        // #region random
        seed = 1;                       // одно и то же зерно — одни и те же числа
        $display("$random %% 10:   %0d %0d %0d", $random(seed) % 10,
                 $random(seed) % 10, $random(seed) % 10);   // бывают отрицательные
        $display("{$random} %% 10: %0d %0d %0d", {$random(seed)} % 10,
                 {$random(seed)} % 10, {$random(seed)} % 10); // склейка = без знака: 0…9
        // #endregion random

        // #region plusargs
        if (!$value$plusargs("permille=%d", pm)) pm = 0;   // vvp t.vvp +permille=20
        $display("permille = %0d", pm);
        // #endregion plusargs

        if (errors == 0) $display("ТЕСТ ПРОЙДЕН");
        else             $display("ТЕСТ НЕ ПРОЙДЕН: ошибок %0d", errors);
        $finish;
    end
endmodule
