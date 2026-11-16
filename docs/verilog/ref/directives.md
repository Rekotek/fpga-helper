# Директивы: `` `define ``, `` `ifdef ``, `` `include ``

Строки, которые начинаются с обратного апострофа `` ` `` (клавиша слева от 1), — **директивы**. Их выполняет не схема и не симулятор, а препроцессор: он правит текст файла **до** того, как его прочтёт Icarus или yosys. Это как `#define` и `#ifdef` в Arduino. Как читать статьи — на странице [Указатель](/verilog/ref/).

| Директива | Что делает | В курсе |
| --- | --- | --- |
| `` `timescale 1ns / 100ps `` | единица времени для `#` | в каждом тестбенче, [подробно](/verilog/ref/testbench#timescale) |
| `` `default_nettype none `` | запретить неявные провода | [отладка](/help/debug) |
| `` `define ИМЯ текст `` | текстовая подстановка | вместо неё — `localparam` |
| `` `ifdef `` / `` `ifndef `` / `` `else `` / `` `endif `` | включить кусок по условию | редко: режимы тестбенча |
| `` `include "файл" `` | вставить текст другого файла | не нужен |
| `` `undef ИМЯ `` | забыть макрос | не нужен |
| `` `resetall `` | сбросить все директивы к умолчанию | не нужен |

## `` `define `` и `` `ИМЯ `` {#define}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" />

Макрос: везде, где написано `` `ИМЯ ``, препроцессор подставляет текст. Это не константа схемы, а замена текста — она ничего не знает о ширине, модулях и параметрах.

**Синтаксис**

```verilog
`define CLK_HZ  27_000_000        // без ; и без =
`define HALF(f) ((f) / 2 - 1)     // с аргументом: каждый аргумент и всё целиком — в скобки

localparam integer HALF = `HALF(`CLK_HZ);   // при использовании — с апострофом
```

**Пример** (тестбенч справочника)

<<< @/snippets/ref/tb_lang.v#define{verilog}

```text
HALF = 13499999
```

**Почему в курсе `localparam`, а не `` `define ``.** Макрос глобальный: он действует во **всех файлах**, которые компилятор читает после него, в порядке командной строки. Два модуля с одинаковым `` `define WIDTH `` молча мешают друг другу, а `localparam` живёт внутри своего модуля и не зависит от порядка файлов. `` `define `` оставляем для режимов сборки (ниже).

**Ошибка 1.** Забыли апостроф: `WIDTH` вместо `` `WIDTH `` — компилятор ищет параметр или провод с таким именем:

```text
bad_define.v:2: error: Unable to bind parameter `WIDTH' in `top'
```

**Ошибка 2.** `;` в конце `` `define `` уходит в подстановку: `` `define WIDTH 8; `` превращает `` [`WIDTH-1:0] `` в `[8;-1:0]`:

```text
bad_define2.v:2: syntax error
```

yosys: `ERROR: syntax error, unexpected ';'`.

**Ошибка 3.** Опечатка в имени макроса. Icarus подставляет пустоту и ругается дальше по тексту, yosys говорит прямо:

```text
bad_undef.v:2: warning: macro WIDTHH undefined (and assumed null) at this point.
bad_undef.v:2: ERROR: Unimplemented compiler directive or undefined macro `WIDTHH.
```

## `` `ifdef ``, `` `ifndef ``, `` `else ``, `` `endif `` {#ifdef}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" />

Включить или выбросить кусок текста в зависимости от того, определён ли макрос. Выброшенный кусок компилятор даже не читает.

**Синтаксис**

```verilog
`ifdef FAST_SIM             // определён?
    ...
`elsif BOARD_9K             // иначе, если определён другой
    ...
`else
    ...
`endif

`ifndef SYNTHESIS           // НЕ определён?
    ...
`endif
```

Макрос можно определить в файле (`` `define FAST_SIM ``) или в командной строке — так один и тот же файл собирается в разных режимах:

```sh
iverilog -g2005 -DFAST_SIM -o t.vvp tb_lang.v gen.v sync2.v more.v
yosys -p "read_verilog -DBOARD_9K top.v; …"
```

yosys сам определяет макрос `SYNTHESIS`, поэтому `` `ifndef SYNTHESIS `` … `` `endif `` — способ оставить кусок только для симуляции. В курсе для этого есть отдельные файлы тестбенча, а модели примитивов Gowin подключаются через `SIM_SRC` в Makefile.

**Пример** (тестбенч справочника)

<<< @/snippets/ref/tb_lang.v#macro{verilog}

Без ключа печатает `обычный режим`, с `-DFAST_SIM` — `режим FAST_SIM`.

**Ошибка.** Забытый `` `endif `` выключает весь остаток файла, включая `endmodule`, и ошибка показывает на конец файла, далеко от настоящего места. Каждый `` `ifdef `` закрываем сразу, как только написали.

## `` `include `` {#include}

<Badge type="tip" text="схема" /> <Badge type="info" text="тестбенч" />

Вставить на это место текст другого файла — например, общие константы платы.

**Синтаксис**

```verilog
`include "board.vh"         // .vh — «Verilog header», файл без module
```

Где искать файл, говорит ключ `-I папка`: `iverilog -I inc …`, `read_verilog -Iinc …`. В курсе общие модули не вставляют, а перечисляют в `SRC` Makefile — так каждый файл — один модуль, и порядок не важен.

**Ошибка.** Файл не найден:

```text
bad_include.v:2: Include file board.vh not found
```

yosys: ``ERROR: Can't open include file `board.vh'!``.

## `` `default_nettype `` {#default-nettype}

<Badge type="tip" text="схема" /> урок 6 · [отладка](/help/debug)

По умолчанию незнакомое имя в `assign` или в подключении порта Verilog молча считает новым проводом. `` `default_nettype none `` в начале файла это запрещает: опечатка становится ошибкой.

**Синтаксис**

```verilog
`default_nettype none       // первой строкой файла
module top ( ... );
    ...
endmodule
`default_nettype wire       // вернуть как было — для чужих файлов после этого
```


**Ошибка** (теперь это и нужно — опечатка `ledd` поймана):

```text
bad_nettype.v:3: error: Net ledd is not defined in this context.
```

yosys: ``ERROR:Identifier `\ledd' is implicitly declared and `default_nettype is set to none.``

## `` `timescale `` {#timescale}

<Badge type="info" text="тестбенч" /> урок 4

Единица и точность времени для `#`: `` `timescale 1ns / 100ps `` — `#18.5` значит 18,5 нс. Подробно — в статье [Тестбенч](/verilog/ref/testbench#timescale).
