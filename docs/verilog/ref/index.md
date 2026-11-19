# Указатель языка Verilog

Справочник по Verilog-2005 — тому подмножеству, на котором пишется курс, плюс конструкции, которые встречаются в чужом коде (примеры Sipeed, GitHub). Здесь каждая конструкция: что значит, во что превращается в железе и какую ошибку с ней обычно делают. Учебное объяснение «с нуля» — в разделе [Язык Verilog](/verilog/basics), здесь — справка.

## Как пользоваться

- **Только начинаете** — сначала [0. Введение: модель языка](/verilog/ref/intro): что описывает Verilog, `wire` и `reg`, драйвер, `always`, `<=` и `=`, экземпляры модулей.
- **Знаете, что ищете** — таблицы [по алфавиту](#по-алфавиту) ниже, поиск сайта (вверху) или Ctrl+F на этой странице.
- **Читаете урок** — таблица [по урокам](#по-урокам): что нового в языке на каждом уроке.
- **Читаете чужой код** и встретили незнакомое — скорее всего, это в статьях [generate](/verilog/ref/generate), [директивы](/verilog/ref/directives), [`casez`](/verilog/ref/blocks#casez), [асинхронный сброс](/verilog/ref/blocks#areset), [`+:`](/verilog/ref/data#indexed), [старый стиль портов](/verilog/ref/module#old-ports).
- **Непонятно, что за строки в `.cst`** — [Файлы .cst и .sdc](/board/constraints): каждый атрибут вывода объяснён отдельно.

## Разделы по порядку

Если читать подряд — от модели языка и его «букв» к тестбенчу:

| # | Раздел | Что внутри |
| --- | --- | --- |
| 0 | [Введение: модель языка](/verilog/ref/intro) | схема вместо программы, комбинационная и последовательностная логика, цепь и драйвер, список чувствительности, `<=` и `=`, иерархия |
| 1 | [Запись кода](/verilog/ref/lexical) | комментарии, имена, числа во всех основаниях, строки, `real` |
| 2 | [Модуль и связи](/verilog/ref/module) | `module`, порты, `wire`, `reg`, `parameter`, `localparam`, экземпляры, примитивы Gowin, `inout` |
| 3 | [Числа, шины, склейка](/verilog/ref/data) | ширина, бит и часть шины, `+:`, `{ }`, `{N{ }}`, строки, `integer`, начальные значения |
| 4 | [Операторы](/verilog/ref/operators) | все операторы, **приоритет**, **ширина выражения**, `x` в выражениях |
| 5 | [always, if, case, for](/verilog/ref/blocks) | тактовый и комбинационный блоки, `case`, `casez`, `for`, `function`, `posedge`/`negedge`, асинхронный сброс |
| 6 | [generate](/verilog/ref/generate) | `genvar`, `generate for`, массив экземпляров, `generate if` |
| 7 | [Массивы и память](/verilog/ref/memory) | массивы, `$readmemh`, BSRAM, ROM из `case` |
| 8 | [Числа со знаком](/verilog/ref/signed) | `signed`, `$signed`, `>>>`, расширение знака, насыщение |
| 9 | [Директивы](/verilog/ref/directives) | `` `define ``, `` `ifdef ``, `` `include ``, `` `default_nettype ``, `` `timescale `` |
| 10 | [Системные задачи](/verilog/ref/system) | все `$…`, форматы `$display`, `$strobe`, `$monitor`, `$clog2`, `$random`, `+ключи` |
| 11 | [Тестбенч](/verilog/ref/testbench) | время, задержки, ожидание, циклы, `task`, файлы, диаграмма |
| 12 | [Что получится в железе](/verilog/ref/hardware) | конструкция → ячейка отчёта, атрибуты `(* *)`, что синтез выбрасывает молча |

## Как устроена статья

- <Badge type="tip" text="схема" /> — можно в схеме, которая уходит в ПЛИС; <Badge type="info" text="тестбенч" /> — только в симуляции;
- номера уроков, где конструкция появляется или заметно используется, и ссылка на подробный разбор;
- **Синтаксис** — шаблон, который можно копировать;
- **Пример** — код из урока или справочника. Модули и тестбенчи, из которых вставлены примеры, лежат в `docs/snippets/ref/` и при каждой проверке сайта проходят симуляцию (Icarus Verilog) и синтез (yosys) без предупреждений; напечатанные результаты — настоящий вывод этих тестбенчей;
- **Ошибка** — частая ошибка и настоящее сообщение Icarus или yosys. Все сообщения воспроизведены на тех же версиях, что и в курсе (`test/ref/check.sh`).

## Весь Verilog на одном экране {#all}

Один модуль, в котором есть всё, из чего состоят схемы курса. Каждая строка — ссылка на статью в таблицах ниже.

<<< @/snippets/ref/skeleton.v#all{verilog}

## По алфавиту

### Символы и операторы

| Конструкция | Что это | Где | Уроки |
| --- | --- | --- | --- |
| [`~ & \| ^`](/verilog/ref/operators#bitwise) | побитовые НЕ, И, ИЛИ, исключающее ИЛИ | схема | 2 |
| [`! && \|\|`](/verilog/ref/operators#logical) | логические: ответ — один бит | схема, тестбенч | 9, 20 |
| [`&a \|a ^a`](/verilog/ref/operators#reduce), `~&a ~\|a ~^a` | свёртка шины в один бит | схема | 20 |
| [`== != < > <= >=`](/verilog/ref/operators#compare) | сравнение | схема, тестбенч | 4, 8 |
| [`=== !==`](/verilog/ref/operators#case-eq) | сравнение с учётом `x` и `z` | тестбенч | 6 |
| [`+ - *`](/verilog/ref/operators#arith) | сумматор, умножитель | схема | 4, 8, 16, 17 |
| [`/ % **`](/verilog/ref/operators#arith) | деление, остаток, степень — для констант | схема | 4, 9 |
| [`<< >> <<<`](/verilog/ref/operators#shift) | сдвиг: провода | схема | 16, 20 |
| [`>>>`](/verilog/ref/signed#ashr) | сдвиг со знаком | схема | 17 |
| [`? :`](/verilog/ref/operators#ternary) | выбор из двух: мультиплексор | схема, тестбенч | 11, 17, 20 |
| [`{a, b}`](/verilog/ref/data#concat) | склейка шины из кусков | схема | 5, 15 |
| [`{N{x}}`](/verilog/ref/data#replicate) | повторение | схема | 11, 17 |
| [`[7:4]`, `[i]`](/verilog/ref/data#select) | часть шины, бит | схема | 2, 15 |
| [`[k*8 +: 8]`, `-:`](/verilog/ref/data#indexed) | кусок шины с переменным началом | схема | — |
| [`[0:7]`](/verilog/ref/data#range) | обратный порядок битов | схема | — |
| [`8'd200`, `8'hC8`, `1'b0`](/verilog/ref/data#literal) | число с шириной | схема, тестбенч | 2, 4 |
| [`'b`, `'o`, `'d`, `'h`, `x`, `z`, `_`](/verilog/ref/lexical#numbers) | полная запись чисел | схема, тестбенч | 2, 6 |
| [`//`, `/* */`](/verilog/ref/lexical#comments) | комментарии | схема, тестбенч | 2 |
| [`8'sd3`, `-8'sd3`](/verilog/ref/signed#sconst) | константа со знаком | схема | 13, 17 |
| [`"H"`](/verilog/ref/data#string) | код символа, строка | схема, тестбенч | 9 |
| [`1'bz`](/verilog/ref/module#inout) | «отпустить» вывод | схема | 19 |
| [`<=`](/verilog/ref/blocks#always-clk) | присваивание в тактовом блоке | схема | 4, 5 |
| [`=`](/verilog/ref/blocks#always-comb) | присваивание в `always @(*)` и тестбенче | схема, тестбенч | 7 |
| [`#`](/verilog/ref/testbench#delay) | задержка | тестбенч | 4 |
| [`#( )`](/verilog/ref/module#parameter) | передать параметры экземпляру | схема, тестбенч | 4, 9 |
| [`@( )`](/verilog/ref/testbench#wait) | ждать события | тестбенч | 6, 20 |
| [`dut.имя`](/verilog/ref/testbench#hier) | сигнал внутри схемы | тестбенч | 7, 13 |
| [`(* ram_style = "block" *)`](/verilog/ref/hardware#attributes) | атрибут синтеза | схема | — |
| [приоритет операторов](/verilog/ref/operators#precedence) | что выполняется раньше без скобок | схема, тестбенч | — |
| [ширина выражения](/verilog/ref/operators#width) | сколько бит у результата | схема, тестбенч | 16, 17 |

### Директивы и системные задачи

| Конструкция | Что это | Где | Уроки |
| --- | --- | --- | --- |
| [`` `timescale ``](/verilog/ref/testbench#timescale) | единица времени для `#` | тестбенч | 4 |
| [`` `define ``, `` `ИМЯ ``](/verilog/ref/directives#define) | макрос: текстовая подстановка | схема, тестбенч | — |
| [`` `ifdef ``, `` `ifndef ``, `` `else ``, `` `endif ``](/verilog/ref/directives#ifdef) | кусок текста по условию | схема, тестбенч | — |
| [`` `include ``](/verilog/ref/directives#include) | вставить файл | схема, тестбенч | — |
| [`` `default_nettype none ``](/verilog/ref/directives#default-nettype) | запретить неявные провода | схема | 6 |
| [`$display`, `$write`](/verilog/ref/testbench#display) | печать; [все форматы `%`](/verilog/ref/system#print) | тестбенч | 4, 6 |
| [`$strobe`](/verilog/ref/system#strobe) | печать после всех `<=` | тестбенч | — |
| [`$monitor`](/verilog/ref/system#monitor) | печать при изменении | тестбенч | — |
| [`$clog2`](/verilog/ref/system#clog2) | сколько бит нужно | схема, тестбенч | — |
| [`$random`](/verilog/ref/system#random) | случайное число | тестбенч | — |
| [`$value$plusargs`, `$test$plusargs`](/verilog/ref/system#plusargs) | ключи `+имя=…` командной строки | тестбенч | две платы |
| [`$stop`](/verilog/ref/system#table) | пауза | тестбенч | — |
| [`$dumpfile`, `$dumpvars`, `$dumpoff`](/verilog/ref/testbench#dump) | временная диаграмма `.vcd` | тестбенч | 4, 13 |
| [`$finish`](/verilog/ref/testbench#finish) | остановить симуляцию | тестбенч | 4 |
| [`$fopen`, `$fwrite`, `$fdisplay`, `$fclose`](/verilog/ref/testbench#files) | запись в файл | тестбенч | 13, 17 |
| [`$readmemh`](/verilog/ref/memory#readmemh) | заполнить память из файла | схема, тестбенч | 15, 17, 20 |
| [`$signed`, `$unsigned`](/verilog/ref/signed#cast) | те же биты со знаком / без | схема, тестбенч | 11, 13 |
| `$time`, `$realtime` | текущее время симуляции ([пример](/verilog/ref/testbench#wait)) | тестбенч | 11, 13 |

### Ключевые слова

| Конструкция | Что это | Где | Уроки |
| --- | --- | --- | --- |
| [`always @(posedge clk)`](/verilog/ref/blocks#always-clk) | тактовый блок: триггеры | схема | 4 |
| [`always @(*)`](/verilog/ref/blocks#always-comb) | комбинационный блок: логика | схема | 7, 8, 9 |
| [`always #18.5`](/verilog/ref/testbench#clock) | генератор такта | тестбенч | 4 |
| [`assign`](/verilog/ref/module#wire) | постоянная связь: провод = выражение | схема | 2 |
| [`begin … end`](/verilog/ref/blocks#begin) | несколько строк как одна | схема, тестбенч | 4 |
| [`case … endcase`, `default`](/verilog/ref/blocks#case) | выбор по значению | схема, тестбенч | 7, 9, 11 |
| [`casez`, `casex`, `?`](/verilog/ref/blocks#casez) | выбор с «не важно» | схема | — |
| [`for`](/verilog/ref/blocks#for) | в схеме: размножить железо | схема | 13 |
| [`generate`, `genvar`](/verilog/ref/generate) | размножить `assign`, `always`, экземпляры; выбрать вариант по параметру | схема | 13 |
| [`for`, `repeat`, `while`, `forever`](/verilog/ref/testbench#loops) | циклы во времени | тестбенч | 6, 17, 20 |
| [`function … endfunction`](/verilog/ref/blocks#function) | логика с именем | схема, тестбенч | 10, 11, 19 |
| [`if … else`](/verilog/ref/blocks#if) | выбор | схема, тестбенч | 4 |
| [`initial`](/verilog/ref/testbench#initial) | сценарий теста; в схеме — только `$readmemh` | тестбенч, схема | 4, 15 |
| [`inout`](/verilog/ref/module#inout) | вывод «туда и обратно» | схема | 19 |
| [`input`, `output`](/verilog/ref/module#ports) | направление порта | схема | 2 |
| [`integer`](/verilog/ref/data#integer) | целое 32 бита со знаком | тестбенч, схема | 6, 13 |
| [`localparam`](/verilog/ref/module#localparam) | константа модуля | схема, тестбенч | 4, 7 |
| [`module … endmodule`](/verilog/ref/module#module) | модуль | схема, тестбенч | 2 |
| [`negedge`, `posedge`](/verilog/ref/blocks#edge) | спад, фронт | схема, тестбенч | 4, 6 |
| [`or` в `@( )`](/verilog/ref/blocks#areset) | асинхронный сброс | схема | — |
| [`parameter`](/verilog/ref/module#parameter) | настройка модуля снаружи | схема | 4, 9 |
| [`real`](/verilog/ref/lexical#real) | дробное число | тестбенч | — |
| [`reg`](/verilog/ref/module#reg) | то, что присваивают в `always` | схема, тестбенч | 4 |
| [`reg [W-1:0] mem [0:N-1]`](/verilog/ref/memory#array) | массив, память | схема, тестбенч | 7, 15, 20 |
| [`signed`](/verilog/ref/signed#signed) | число со знаком | схема, тестбенч | 11, 13, 17 |
| [`task … endtask`](/verilog/ref/testbench#task) | кусок сценария с ожиданием | тестбенч | 6, 7, 8 |
| [`wait`](/verilog/ref/testbench#wait) | ждать условия | тестбенч | 13 |
| [`wire`](/verilog/ref/module#wire) | провод | схема, тестбенч | 2 |

### Приёмы

| Приём | Где | Уроки |
| --- | --- | --- |
| [Экземпляр модуля](/verilog/ref/module#instance) | схема, тестбенч | 4, 9, 12 |
| [Подключение по порядку, `defparam`](/verilog/ref/module#by-order) | схема | — |
| [Старый стиль портов](/verilog/ref/module#old-ports) | схема | — |
| [Массив экземпляров](/verilog/ref/generate#instances) | схема | — |
| [Асинхронный сброс](/verilog/ref/blocks#areset) | схема | — |
| [Приоритетный шифратор (`casez`)](/verilog/ref/blocks#casez) | схема | — |
| [Примитивы Gowin: `rPLL`, `OSER10`, `ODDR`](/verilog/ref/module#primitives) | схема | 12, 13, 19 |
| [Начальное значение регистра](/verilog/ref/data#init) | схема | 4 |
| [Импульс: значение по умолчанию](/verilog/ref/blocks#pulse) | схема | 16, 17, 20 |
| [ROM из `case`](/verilog/ref/memory#case-rom) | схема | 8, 9, 11 |
| [Синхронное чтение → BSRAM](/verilog/ref/memory#bsram) | схема | 15, 20 |
| [Запись по байтам](/verilog/ref/memory#byte-write) | схема | 20 |
| [Расширение знака](/verilog/ref/signed#sext) | схема | 11, 17 |
| [Насыщение](/verilog/ref/signed#saturate) | схема | 8, 17 |
| [Сторож (таймаут)](/verilog/ref/testbench#finish) | тестбенч | 13 |
| [Конструкция → ячейка отчёта](/verilog/ref/hardware#cells) | схема | 3, 4 |
| [Что синтез выбрасывает молча](/verilog/ref/hardware#ignored) | схема | — |
| [Файл выводов `.cst`, частоты `.sdc`](/board/constraints) | плата | 0, 4, 12 |

## По урокам

Что нового в языке появляется на каждом уроке. Удобно читать вместе с уроком.

| Урок | Новое в языке |
| --- | --- |
| 2 | [`module`](/verilog/ref/module#module), [`input`/`output`](/verilog/ref/module#ports), [`wire`, `assign`](/verilog/ref/module#wire), [`~ & \| ^`](/verilog/ref/operators#bitwise), [шины `[5:0]`](/verilog/ref/data#select) |
| 3 | урок про устройство ПЛИС (LUT, триггеры); в коде — `assign` и вентили урока 2 |
| 4 | [`always @(posedge clk)`, `<=`](/verilog/ref/blocks#always-clk), [`reg` с начальным значением](/verilog/ref/data#init), [`parameter`](/verilog/ref/module#parameter), [`localparam`](/verilog/ref/module#localparam), [`if`/`else`](/verilog/ref/blocks#if), [`begin … end`](/verilog/ref/blocks#begin); тестбенч: [`` `timescale ``](/verilog/ref/testbench#timescale), [такт](/verilog/ref/testbench#clock), [`initial`](/verilog/ref/testbench#initial), [`$display`](/verilog/ref/testbench#display), [`$finish`](/verilog/ref/testbench#finish), [`$dumpvars`](/verilog/ref/testbench#dump) |
| 5 | [`<=` против `=`](/verilog/ref/blocks#always-clk), [склейка и сдвиг по кругу](/verilog/ref/data#concat) |
| 6 | тестбенч: [`task`](/verilog/ref/testbench#task), [`@(negedge clk)`](/verilog/ref/testbench#wait), [`for`](/verilog/ref/testbench#loops), [`$write`](/verilog/ref/testbench#display), [`!==`](/verilog/ref/operators#case-eq), [`integer`](/verilog/ref/data#integer) |
| 7 | [`case`, `default`](/verilog/ref/blocks#case), [`always @(*)`](/verilog/ref/blocks#always-comb); тестбенч: [массивы](/verilog/ref/memory#array), [`dut.state`](/verilog/ref/testbench#hier) |
| 8 | [`*` и блок `MULT9X9`](/verilog/ref/operators#arith), [ROM из `case`](/verilog/ref/memory#case-rom), [насыщение](/verilog/ref/signed#saturate) |
| 9 | [экземпляр модуля в схеме](/verilog/ref/module#instance), [символы `"H"`](/verilog/ref/data#string), [`!`](/verilog/ref/operators#logical) |
| 10 | тестбенч: [`function`](/verilog/ref/blocks#function) |
| 11 | [дополнительный код](/verilog/ref/signed), [повторение и расширение знака](/verilog/ref/signed#sext), [`? :`](/verilog/ref/operators#ternary), [`function` в схеме](/verilog/ref/blocks#function); тестбенч: [`$signed`](/verilog/ref/signed#cast), `$realtime` |
| 12 | [примитив `rPLL`](/verilog/ref/module#primitives), второй `always` на другом такте |
| 13 | [`for` в схеме](/verilog/ref/blocks#for), [`'sd` и `$signed`](/verilog/ref/signed#sconst), [`OSER10`, `CLKDIV`](/verilog/ref/module#primitives); тестбенч: [файлы](/verilog/ref/testbench#files), [`wait`](/verilog/ref/testbench#wait), [`$dumpoff`](/verilog/ref/testbench#dump), [сторож](/verilog/ref/testbench#finish) |
| 14 | итоговая игра из блоков уроков 7–13 |
| 15 | [массив в схеме](/verilog/ref/memory#array), [`$readmemh`](/verilog/ref/memory#readmemh), [синхронное чтение → BSRAM](/verilog/ref/memory#bsram), [строковый `parameter`](/verilog/ref/module#parameter) |
| 16 | [`>>`](/verilog/ref/operators#shift), [умножение на константу](/verilog/ref/operators#arith), [импульс по умолчанию](/verilog/ref/blocks#pulse) |
| 17 | [`signed`](/verilog/ref/signed#signed), [`>>>`](/verilog/ref/signed#ashr), [насыщение](/verilog/ref/signed#saturate); тестбенч: [`while`](/verilog/ref/testbench#loops), [`$fdisplay`](/verilog/ref/testbench#files), [`$readmemh`](/verilog/ref/memory#readmemh) |
| 18 | вся сеть из блоков урока 17, UART и HDMI из уроков 9 и 13 |
| 19 | [`inout`](/verilog/ref/module#inout), [`ODDR`](/verilog/ref/module#primitives), [`function` со старым списком входов](/verilog/ref/blocks#function), [пустая ветка `default: ;`](/verilog/ref/blocks#case) |
| 20 | [запись по байтам](/verilog/ref/memory#byte-write), [свёртка `&`](/verilog/ref/operators#reduce), [`<<`](/verilog/ref/operators#shift); тестбенч: [`forever`, `repeat`](/verilog/ref/testbench#loops) |
