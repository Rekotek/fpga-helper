# generate: размножить схему

`generate` строит схему **при сборке**: повторяет кусок N раз или выбирает один из вариантов по параметру. В готовой ПЛИС никакого цикла нет — есть N одинаковых копий. В уроках курса `generate` почти не нужен, но он постоянно встречается в чужом коде (HDMI-передатчики, примеры Sipeed), поэтому ниже — всё, чтобы его читать и писать. Как читать статьи — на странице [Указатель](/verilog/ref/).

Чем отличается от [`for` внутри `always`](/verilog/ref/blocks#for): тот размножает **выражения** внутри одного блока, а `generate for` — целые куски модуля: `assign`, `always`, экземпляры.

## `genvar` и `generate for` {#for}

<Badge type="tip" text="схема" /> урок 13 (кодер TMDS в примерах) · [подробно](/verilog/always#generate-и-function)

**Синтаксис**

```verilog
genvar i;                               // переменная цикла generate
generate                                // generate … endgenerate — по желанию
    for (i = 0; i < N; i = i + 1) begin : имя_блока
        // assign, always, wire, экземпляры — всё, что можно в модуле
    end
endgenerate
```

- `genvar` — особая переменная: она существует только во время сборки и в схему не попадает. Объявляется в модуле, не внутри `always`.
- Границы цикла — константы или параметры. `i++` в Verilog-2005 нет: `i = i + 1`.
- `begin : имя` — имя блока. Внутри можно объявлять свои `wire` и `reg`: у каждой копии они свои.
- Слова `generate` и `endgenerate` в Verilog-2005 можно не писать, но с ними код читается легче.

**Пример** (справочник: развернуть байт задом наперёд — 8 проводов, ни одной LUT)

<<< @/snippets/ref/gen.v#genfor{verilog}

**Ошибка.** Переменная цикла объявлена как `integer`, а не `genvar`:

```text
bad_genvar.v:3: error: genvar is missing for generate "loop" variable 'i'.
```

yosys: `ERROR:Left hand side of 1st expression of generate for-loop is not a genvar!`. `integer` — для `for` **внутри** `always`, `genvar` — для `for` **снаружи**.

## Массив экземпляров {#instances}

<Badge type="tip" text="схема" />

Подключить N одинаковых модулей: N кнопок — N синхронизаторов, три канала HDMI — три кодера.

**Синтаксис**

```verilog
genvar k;
generate
    for (k = 0; k < N; k = k + 1) begin : g_sync
        sync2 s0 (.clk(clk), .d(btn[k]), .q(btn_sync[k]));
    end
endgenerate
```

**Пример** (справочник: модуль `sync2` — синхронизатор из урока 6)

<<< @/snippets/ref/gen.v#instarr{verilog}

Полное имя копии — `имя_блока[номер].имя_экземпляра`: `g_sync[2].s0`. Так оно выглядит в GTKWave/Surfer и в [иерархическом имени](/verilog/ref/testbench#hier) тестбенча: `dut.g_sync[2].s0.meta`. Без имени блока Verilog придумает своё (`genblk1`), и сигнал на диаграмме будет трудно найти — поэтому блоки называем.

**Ошибка.** Одинаковое имя экземпляра в копиях — не ошибка: у каждой копии своё пространство имён (`g_sync[0].s0`, `g_sync[1].s0`). Ошибка — забыть индекс у шины: `.d(btn)` вместо `.d(btn[k])` — тогда в однобитный порт уходит младший бит, и все N синхронизаторов смотрят на одну кнопку. Сборка проходит, остаются только предупреждения:

```text
bad_genport.v:5: warning: Port 2 (d) of sync2 expects 1 bits, got 4.
Warning: Resizing cell port top.g_sync[3].s0.d from 4 bits to 1 bits.
```

Первое — Icarus, второе — yosys. Предупреждения о ширине портов читаем всегда.

## `generate if` и `generate case` {#if}

<Badge type="tip" text="схема" />

Выбрать вариант схемы по параметру: в схему попадает **только одна** ветка, остальных в ПЛИС нет вообще. Условие — константа (параметр), а не сигнал.

**Синтаксис**

```verilog
generate
    if (ПАРАМЕТР == 1) begin : g_a
        ...                         // вариант A
    end else begin : g_b
        ...                         // вариант B
    end
endgenerate

generate
    case (ВАРИАНТ)
        0:       begin : g_0 ... end
        1:       begin : g_1 ... end
        default: begin : g_d ... end
    endcase
endgenerate
```

**Пример** (справочник: светодиоды на плате горят по нулю, внешние — по единице)

<<< @/snippets/ref/gen.v#genif{verilog}

Так один модуль подходит и для Tang Nano 20K, и для 9K или внешних светодиодов: `gen #(.INVERT(0)) …`.

**Ошибка.** В условии — сигнал: `if (btn_s1) begin : g … end` вне `always`. Это не выбор во время работы, а выбор при сборке, поэтому нужен параметр. Для выбора по сигналу — обычный [`if` в `always`](/verilog/ref/blocks#if) или [`? :`](/verilog/ref/operators#ternary).

## Когда что брать

| Нужно | Конструкция |
| --- | --- |
| повторить выражение для каждого бита внутри одного блока | [`for` в `always @(*)`](/verilog/ref/blocks#for) с `integer` |
| повторить `assign`, `always` или экземпляр | `generate for` с `genvar` |
| выбрать вариант схемы по параметру | `generate if` / `generate case` |
| выбирать во время работы по сигналу | `if`, `case`, `? :` — это мультиплексор |
| повторять во времени («цикл по тактам») | [автомат со счётчиком](/patterns/fsm) |
