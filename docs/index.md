---
layout: home
hero:
  name: FPGA под рукой
  text: Справочник по Verilog и Tang Nano 20K
  tagline: Конструкции языка, готовые шаблоны, выводы платы, команды и разбор ошибок. Для учеников курса.
  actions:
    - theme: brand
      text: Основы Verilog
      link: /verilog/basics
    - theme: alt
      text: Шаблоны схем
      link: /patterns/
    - theme: alt
      text: Ошибки
      link: /help/errors
features:
  - title: Язык
    details: Модуль, порты, числа, два вида always, case, операторы, тестбенч. И где аналогия с Arduino обманывает.
    link: /verilog/always
  - title: Шаблоны
    details: Тик, кнопка с антидребезгом, автомат, ШИМ, UART, память, PLL. Код проверен симуляцией и синтезом.
    link: /patterns/
  - title: Плата
    details: Выводы, общие линии, базовый .cst и правило 3,3 В.
    link: /board/pinout
  - title: Команды и клавиши
    details: make, yosys, nextpnr, openFPGALoader, iverilog, picocom. Клавиши VS Code и Surfer.
    link: /tools/commands
---

## Четыре правила, которые надо помнить всегда

1. **Это не программа, а схема.** Все строки работают одновременно, порядок `assign` не важен.
2. **`always @(posedge clk)` — только `<=`. `always @(*)` — только `=`, у каждого `case` есть `default`.**
3. **Светодиоды горят по нулю:** `assign led = ~state;`
4. **Сначала симуляция, потом прошивка:** `make sim` → `make` → `make report` → `make prog`.

::: tip Поиск
Нажмите <kbd>⌘</kbd> <kbd>K</kbd> (или <kbd>Ctrl</kbd> <kbd>K</kbd>) и начните печатать: «защёлка», «UART», «вывод 79».
:::
