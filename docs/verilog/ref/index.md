# Указатель языка Verilog

Все конструкции Verilog, которые встречаются в уроках курса, — по алфавиту и по урокам. В курсе используется **Verilog-2005**.

## Как устроена статья

Каждая статья справочника одинаковая:

- <Badge type="tip" text="схема" /> — можно в схеме, которая уходит в ПЛИС; <Badge type="info" text="тестбенч" /> — только в симуляции;
- номера уроков, где конструкция появляется или заметно используется, и ссылка на подробный разбор;
- **Синтаксис** — шаблон, который можно копировать;
- **Пример** — код из урока. Модули и тестбенч, из которых вставлены примеры, лежат в `docs/snippets/ref/` и при каждой проверке справочника проходят симуляцию (Icarus Verilog) и синтез (yosys);
- **Ошибка** — частая ошибка и настоящее сообщение Icarus или yosys. Все сообщения воспроизведены на тех же версиях, что и в курсе.

Разделы: [Модуль и связи](/verilog/ref/module) · [Числа, шины, склейка](/verilog/ref/data) · [Операторы](/verilog/ref/operators) · [always, if, case, for, function](/verilog/ref/blocks) · [Массивы и память](/verilog/ref/memory) · [Числа со знаком](/verilog/ref/signed) · [Тестбенч](/verilog/ref/testbench).

Искать по слову удобнее всего поиском сайта (вверху) или Ctrl+F на этой странице.

## По алфавиту

### Символы и операторы

| Конструкция | Что это | Где | Уроки |
| --- | --- | --- | --- |
| [`~ & \| ^`](/verilog/ref/operators#bitwise) | побитовые НЕ, И, ИЛИ, исключающее ИЛИ | схема | 2 |
| [`! && \|\|`](/verilog/ref/operators#logical) | логические: ответ — один бит | схема, тестбенч | 9, 20 |
| [`&a \|a ^a`](/verilog/ref/operators#reduce) | свёртка шины в один бит | схема | 20 |
| [`== != < > <= >=`](/verilog/ref/operators#compare) | сравнение | схема, тестбенч | 4, 8 |
| [`=== !==`](/verilog/ref/operators#case-eq) | сравнение с учётом `x` и `z` | тестбенч | 6 |
| [`+ - *`](/verilog/ref/operators#arith) | сумматор, умножитель | схема | 4, 8, 16, 17 |
| [`<< >>`](/verilog/ref/operators#shift) | сдвиг: провода | схема | 16, 20 |
| [`>>>`](/verilog/ref/signed#ashr) | сдвиг со знаком | схема | 17 |
| [`? :`](/verilog/ref/operators#ternary) | выбор из двух: мультиплексор | схема, тестбенч | 11, 17, 20 |
| [`{a, b}`](/verilog/ref/data#concat) | склейка шины из кусков | схема | 5, 15 |
| [`{N{x}}`](/verilog/ref/data#replicate) | повторение | схема | 11, 17 |
| [`[7:4]`, `[i]`](/verilog/ref/data#select) | часть шины, бит | схема | 2, 15 |
| [`8'd200`, `8'hC8`, `1'b0`](/verilog/ref/data#literal) | число с шириной | схема, тестбенч | 2, 4 |
| [`8'sd3`, `-8'sd3`](/verilog/ref/signed#sconst) | константа со знаком | схема | 13, 17 |
| [`"H"`](/verilog/ref/data#string) | код символа, строка | схема, тестбенч | 9 |
| [`1'bz`](/verilog/ref/module#inout) | «отпустить» вывод | схема | 19 |
| [`<=`](/verilog/ref/blocks#always-clk) | присваивание в тактовом блоке | схема | 4, 5 |
| [`=`](/verilog/ref/blocks#always-comb) | присваивание в `always @(*)` и тестбенче | схема, тестбенч | 7 |
| [`#`](/verilog/ref/testbench#delay) | задержка | тестбенч | 4 |
| [`#( )`](/verilog/ref/module#parameter) | передать параметры экземпляру | схема, тестбенч | 4, 9 |
| [`@( )`](/verilog/ref/testbench#wait) | ждать события | тестбенч | 6, 20 |
| [`dut.имя`](/verilog/ref/testbench#hier) | сигнал внутри схемы | тестбенч | 7, 13 |

### Директивы и системные задачи

| Конструкция | Что это | Где | Уроки |
| --- | --- | --- | --- |
| [`` `timescale ``](/verilog/ref/testbench#timescale) | единица времени для `#` | тестбенч | 4 |
| [`$display`, `$write`](/verilog/ref/testbench#display) | печать | тестбенч | 4, 6 |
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
| [`for`](/verilog/ref/blocks#for) | в схеме: размножить железо | схема | 13 |
| [`for`, `repeat`, `while`, `forever`](/verilog/ref/testbench#loops) | циклы во времени | тестбенч | 6, 17, 20 |
| [`function … endfunction`](/verilog/ref/blocks#function) | логика с именем | схема, тестбенч | 10, 11, 19 |
| [`if … else`](/verilog/ref/blocks#if) | выбор | схема, тестбенч | 4 |
| [`initial`](/verilog/ref/testbench#initial) | сценарий теста; в схеме — только `$readmemh` | тестбенч, схема | 4, 15 |
| [`inout`](/verilog/ref/module#inout) | вывод «туда и обратно» | схема | 19 |
| [`input`, `output`](/verilog/ref/module#ports) | направление порта | схема | 2 |
| [`integer`](/verilog/ref/data#integer) | целое 32 бита со знаком | тестбенч, схема | 6, 13 |
| [`localparam`](/verilog/ref/module#localparam) | константа модуля | схема, тестбенч | 4, 7 |
| [`module … endmodule`](/verilog/ref/module#module) | модуль | схема, тестбенч | 2 |
| [`parameter`](/verilog/ref/module#parameter) | настройка модуля снаружи | схема | 4, 9 |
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
| [Примитивы Gowin: `rPLL`, `OSER10`, `ODDR`](/verilog/ref/module#primitives) | схема | 12, 13, 19 |
| [Начальное значение регистра](/verilog/ref/data#init) | схема | 4 |
| [Импульс: значение по умолчанию](/verilog/ref/blocks#pulse) | схема | 16, 17, 20 |
| [ROM из `case`](/verilog/ref/memory#case-rom) | схема | 8, 9, 11 |
| [Синхронное чтение → BSRAM](/verilog/ref/memory#bsram) | схема | 15, 20 |
| [Запись по байтам](/verilog/ref/memory#byte-write) | схема | 20 |
| [Расширение знака](/verilog/ref/signed#sext) | схема | 11, 17 |
| [Насыщение](/verilog/ref/signed#saturate) | схема | 8, 17 |
| [Сторож (таймаут)](/verilog/ref/testbench#finish) | тестбенч | 13 |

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
