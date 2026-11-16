# Модуль и связи

Из чего состоит файл: модуль, порты, провода, параметры и экземпляры других модулей. Как читать статьи — на странице [Указатель](/verilog/ref/).

## `module … endmodule` {#module}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" /> уроки 2, 4 · [подробно](/verilog/basics#модуль)

Модуль — микросхема со своими ножками. В курсе один модуль в файле, имя файла совпадает с именем модуля, главный модуль называется `top`.

**Синтаксис**

```verilog
module имя #(
    parameter integer ИМЯ = значение    // параметры — по желанию
) (
    input  wire       вход,             // комментарий: вывод платы
    output wire [5:0] выход
);
    // провода, регистры, always, экземпляры
endmodule
```

**Пример** (урок 2, вентили)

<<< @/snippets/ref/gates.v#module{verilog}

**Ошибка.** Опечатка в имени сигнала: `assign ledd = ~f;` вместо `led`. Verilog **молча** создаёт новый провод `ledd`, а настоящий `led` остаётся без источника. `make sim` ничего не пишет, yosys предупреждает:

```text
Warning: Identifier `\ledd' is implicitly declared.
```

Предупреждения синтеза читаем всегда. Как запретить неявные провода совсем — [`` `default_nettype none ``](/help/debug).

## `input`, `output`, `inout` {#ports}

<Badge type="tip" text="схема" /> уроки 2, 19

Направление порта. Тип пишем прямо в списке (стиль ANSI): `input wire`, `output wire` или `output reg`.

**Синтаксис**

```verilog
input  wire        clk,         // вход: всегда wire
output wire [5:0]  led,         // выход, который задаёт assign
output reg  [7:0]  char,        // выход, который задаёт always
inout  wire [31:0] IO_sdram_dq  // и вход, и выход (через 1'bz)
```

**Пример** (урок 16: выходы-регистры с начальным значением)

```verilog
output reg  [3:0] best_r = 4'd0,    // ответ: строка
output reg        done   = 1'b0     // 1 на такт: ответ готов
```

**Ошибка.** Выход объявлен `wire`, а присваивается в `always`:

```text
bad_lvalue.v:3: error: led0 is not a valid l-value in top.
bad_lvalue.v:2:      : led0 is declared here as wire.
```

Исправление: `output reg led0` (или завести внутренний `reg` и `assign led0 = …`).

## `wire` и `assign` {#wire}

<Badge type="tip" text="схема" /> урок 2 · [подробно](/verilog/basics#сигналы-wire-и-reg)

Провод. Его значение всегда равно выражению справа: `assign` — это не «команда», а пайка.

**Синтаксис**

```verilog
wire       a;                   // один бит
wire [7:0] data;                // шина из 8 бит
assign a = b & c;               // провод всегда равен b & c
wire [7:0] sum = x + y;         // объявление и assign одной строкой
```

**Пример** (урок 2)

<<< @/snippets/ref/gates.v#wires{verilog}

**Ошибка.** `assign` для переменной `reg`:

```text
bad_assign_reg.v:3: error: reg y; cannot be driven by primitives or continuous assignment.
```

Правило: `assign` → `wire`, `always` → `reg`.

## `reg` {#reg}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" /> уроки 4, 7 · [подробно](/verilog/basics#сигналы-wire-и-reg)

Всё, чему присваивают внутри `always` или `initial`. Триггер получается только из `always @(posedge clk)`; из `always @(*)` получается логика, хотя переменная тоже `reg`.

**Синтаксис**

```verilog
reg [23:0] cnt = 24'd0;         // начальное значение: работает в ПЛИС Gowin
reg [7:0]  char;                // без значения: для always @(*)
```

**Пример** (урок 4 и урок 9)

```verilog
reg [23:0] cnt   = 24'd0;       // счётчик тактов: 24 триггера
reg [7:0]  char;                // НЕ регистр: таблица в always @(*)
```

**Ошибка.** `reg` без начального значения в симуляции начинается с `x`, и `cnt + 1` остаётся `x` навсегда. На плате триггер стартует с нуля, а тестбенч показывает красные `x`. Даём начальное значение каждому регистру схемы.

## `parameter` и `#( )` {#parameter}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" /> уроки 4, 9

Число, которое можно поменять снаружи, при подключении модуля. Так тестбенч ускоряет время: `CLK_HZ = 20` вместо 27 миллионов.

**Синтаксис**

```verilog
module uart_tx #(
    parameter integer CLK_HZ = 27_000_000,  // значение по умолчанию
    parameter         FILE   = "font.hex"   // строка-параметр (урок 15)
) ( ... );

uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) tx0 ( ... );   // передать при подключении
```

**Пример** (тестбенч справочника)

<<< @/snippets/ref/tb_ref.v#dut{verilog}

**Ошибка.** Параметр не передали насквозь: `uart_tx tx0 (...)` без `#(.CLK_HZ(CLK_HZ))`. Сообщения нет: тестбенч меняет `CLK_HZ` у `top`, а `uart_tx` считает по своим 27 МГц, и симуляция «не дожидается» байта. Параметры всегда передаём в каждый экземпляр.

## `localparam` {#localparam}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" /> уроки 4, 7 · [подробно](/verilog/basics#константы-localparam)

Константа внутри модуля. Снаружи её поменять нельзя — для этого она и нужна.

**Синтаксис**

```verilog
localparam integer HALF = CLK_HZ / 2 - 1;     // число, посчитанное из параметра
localparam [2:0]   S_IDLE = 3'd0,             // состояния автомата: с шириной
                   S_RUN  = 3'd1;
```

**Пример** (урок 4)

```verilog
localparam integer HALF = CLK_HZ / 2 - 1;   // 13 499 999 при 27 МГц
```

**Ошибка.** `localparam` пытаются поменять при подключении — `sub #(.HALF(3)) s0 (...)`:

```text
bad_localparam.v:7: error: Cannot override localparam `HALF` in `top.s0`.
```

Если число должно меняться снаружи — это `parameter`, а `localparam` считаем из него.

## Экземпляр модуля {#instance}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" /> уроки 4, 9, 12 · [подробно](/verilog/basics#подключить-один-модуль-внутри-другого)

Подключить готовый модуль внутрь своего: «впаять микросхему». У экземпляра своё имя (в курсе — `имя0`: `tx0`, `pll0`, `i2s0`).

**Синтаксис**

```verilog
модуль #(.ПАРАМЕТР(значение)) имя0 (
    .порт (сигнал),             // по имени, а не по порядку
    .выход()                    // неиспользуемый выход — пустые скобки
);
```

**Пример** (урок 9)

```verilog
uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) tx0 (
    .clk   (clk),
    .start (send),
    .data  (char),
    .tx    (uart_tx),
    .busy  (busy)
);
```

**Ошибка.** Опечатка в имени порта. Icarus:

```text
bad_port.v:6: error: port ``startt'' is not a port of s0.
```

yosys: `ERROR: Module `sub' referenced in module `top' in cell `s0' does not have a port named 'startt'.` Ещё одна частая причина — файл модуля не добавили в `SRC` в Makefile: тогда модуль «неизвестен».

## Подключение по порядку {#by-order}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" />

Порты экземпляра можно перечислить без имён — по порядку объявления в модуле. Так часто пишут в старых примерах.

**Синтаксис**

```verilog
sync2 s0 (clk, btn, btn_sync);          // 1-й, 2-й, 3-й порт sync2 — по порядку
sync2 s0 (.clk(clk), .d(btn), .q(btn_sync));   // то же по именам — так в курсе
```

**Ошибка.** Перепутать порядок. `sync2 s0 (clk, btn_sync, btn)` подключает выход синхронизатора к кнопке: Icarus молчит, yosys замечает только потому, что у провода `btn` стало два источника (`Warning: multiple conflicting drivers for top.\btn [0]`). Если перепутать два **входа** одной ширины, не скажет никто. Поэтому в курсе — только по именам: порядок не важен, опечатка в имени — ошибка.

То же с параметрами: `#(27_000_000, 115_200)` против `#(.CLK_HZ(27_000_000), .BAUD(115_200))`. Ещё более старый способ — `defparam tx0.BAUD = 9600;` где-то в другом месте файла; не используем.

## Старый стиль портов (не ANSI) {#old-ports}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" />

До Verilog-2001 в скобках писали только имена, а направление и тип — отдельными строками внутри модуля. Так написаны многие примеры в интернете; читать их нужно уметь, писать — нет.

**Синтаксис**

```verilog
module blink (clk, led);        // только имена
    input        clk;           // направление — отдельной строкой
    output [5:0] led;
    reg    [5:0] led = 6'b111111;  // тип выхода — ещё одной строкой
    always @(posedge clk) led <= ~led;
endmodule
```

То же в стиле курса (ANSI) — всё про порт в одном месте:

```verilog
module blink (
    input  wire       clk,              // вывод 4
    output reg  [5:0] led = 6'b111111   // выводы 15–20
);
    always @(posedge clk) led <= ~led;
endmodule
```

Смешивать стили в одном модуле нельзя.

## Примитивы Gowin {#primitives}

<Badge type="tip" text="схема" /> уроки 12, 13, 19 · [PLL и два такта](/patterns/clocks)

Готовые блоки чипа: `rPLL` (урок 12), `CLKDIV`, `OSER10`, `TLVDS_OBUF` (урок 13), `ODDR` (урок 19). Подключаются как обычный модуль, но их код — внутри yosys, а не в вашей папке.

**Синтаксис**

```verilog
ODDR имя0 (.D0(...), .D1(...), .TX(1'b0), .CLK(clk), .Q0(выход), .Q1());
```

**Пример** (урок 19: такт для SDRAM — тот же `clk`, перевёрнутый)

```verilog
wire clk_sd;
ODDR oddr_clk (.D0(1'b0), .D1(1'b1), .TX(1'b0), .CLK(clk), .Q0(clk_sd), .Q1());
```

**Ошибка.** yosys примитив знает, а Icarus — нет:

```text
bad_prim.v:3: error: Unknown module type: rPLL
```

Для симуляции в папке урока лежат модели: `pll_sim.v` и `gowin_sim.v`. Их добавляют в `SIM_SRC`, а не в `SRC`.

## `inout` и `1'bz` {#inout}

<Badge type="tip" text="схема" /> урок 19 · [открытый сток](/board/external)

Вывод, который то принимает, то отдаёт. `1'bz` — «отпустить линию»: ПЛИС не тянет её ни к 0, ни к 1.

**Синтаксис**

```verilog
inout wire line,
assign line = drive_low ? 1'b0 : 1'bz;   // тянем к 0 или отпускаем
wire   in   = line;                      // читать можно всегда
```

**Пример** (урок 19: шина данных SDRAM — порт с «магическим» именем, выводы в `.cst` не пишем)

```verilog
inout  wire [31:0] IO_sdram_dq
```

**Ошибка.** `1'bz` внутри схемы, а не на выводе: в ПЛИС нет внутренних шин с третьим состоянием. Используем `z` только на портах `inout` модуля `top` (или передаём их насквозь, как `IO_sdram_dq` в контроллер).
