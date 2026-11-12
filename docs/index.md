---
layout: home
hero:
  name: FPGA под рукой
  text: Справочник по Verilog и Tang Nano 20K
  tagline: Конструкции языка, готовые шаблоны, выводы платы, команды и разбор ошибок. Для учеников курса.
  actions:
    - theme: brand
      text: С чего начать
      link: /start/
    - theme: alt
      text: Распиновка
      link: /board/pinout
    - theme: alt
      text: Ошибки
      link: /help/errors
    - theme: alt
      text: Шпаргалка A4
      link: /tools/cheatsheet
features:
  - title: Начало
    details: Установка программ на macOS 27.2 и Windows 11, первый проект и цикл работы make sim → make → make prog.
    link: /start/
  - title: Плата
    details: Что такое ПЛИС, интерактивная распиновка, файлы .cst и .sdc, правило 3,3 В и схемы подключения внешних устройств.
    link: /board/fpga
  - title: Язык
    details: Модуль, порты, числа, два вида always, case, операторы, тестбенч. И где аналогия с Arduino обманывает.
    link: /verilog/always
  - title: Шаблоны
    details: Тик, кнопка с антидребезгом, автомат, ШИМ, UART, память, PLL. Код проверен симуляцией и синтезом.
    link: /patterns/
  - title: Калькуляторы и команды
    details: Такты и биты, делитель UART, тайминги WS2812, подбор PLL, числа. make, yosys, openFPGALoader, клавиши.
    link: /tools/calculators
  - title: Ошибки и отладка
    details: Сообщение yosys, nextpnr или Icarus → причина → исправление. Как искать ошибку в симуляции и на плате. Словарик.
    link: /help/errors
---

## Четыре правила, которые надо помнить всегда

1. **Это не программа, а схема.** Все строки работают одновременно, порядок `assign` не важен.
2. **`always @(posedge clk)` — только `<=`. `always @(*)` — только `=`, у каждого `case` есть `default`.**
3. **Светодиоды горят по нулю:** `assign led = ~state;`
4. **Сначала симуляция, потом прошивка:** `make sim` → `make` → `make report` → `make prog`.

::: tip Поиск
Нажмите <kbd>⌘</kbd> <kbd>K</kbd> (или <kbd>Ctrl</kbd> <kbd>K</kbd>) и начните печатать: «защёлка», «UART», «вывод 79».
:::
