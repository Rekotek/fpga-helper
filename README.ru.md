# FPGA под рукой

[English version](README.md)

Справочник по Verilog и плате Sipeed Tang Nano 20K для учеников курса FPGA. Сайт на [VitePress](https://vitepress.dev), публикуется на Vercel.

## Структура

```
docs/
  index.md              главная
  start/                с чего начать: установка macOS и Windows, первый проект
  verilog/              язык: основы, always, операторы, симулятор вентилей, тестбенч, Arduino → Verilog
  verilog/ref/          справочник языка: указатель A–Я и по урокам, статьи «синтаксис → пример → ошибка»
  patterns/             шаблоны схем (код подключается из docs/snippets)
  board/                что такое ПЛИС, LUT-конструктор, распиновка, .cst/.sdc, безопасность
  tools/                калькуляторы, команды, Makefile, горячие клавиши
  help/                 ошибка → причина → исправление, словарик
  snippets/             проверенные .v-файлы; страницы вставляют их через <<< @/snippets/...
  public/               favicon (.svg/.ico), logo.svg, apple-touch-icon.png, Makefile, pinout.html, lut.html, gates.html (интерактив в iframe), fpga-start.zip
scripts/make-starter.sh пересобирает fpga-start.zip из docs/snippets/blink и Makefile
test/                   тестбенч шаблонов и скрипт проверки
```

Код на страницах шаблонов не копируется руками: он вставляется из `docs/snippets/*.v`. Поменяли модуль — поменялся сайт.

## Локально

```sh
npm install
npm run docs:dev        # http://localhost:5173, обновляется на лету
npm run docs:build      # собрать в docs/.vitepress/dist
npm run test:hdl        # проверить Verilog: нужны iverilog и yosys (OSS CAD Suite)
npm run test:calc       # формулы калькуляторов против уроков, pll_search.py и iverilog
npm run test:pll        # найденные делители rPLL собираются до top.fs
npm run test:ui         # Playwright: калькуляторы, LUT, вентили; код со страницы → yosys
```

## Публикация на Vercel

1. Создать репозиторий на GitHub и запушить эту папку.
2. На vercel.com: **Add New → Project → Import** этот репозиторий.
3. Настройки подхватятся из `vercel.json` (Build: `npm run docs:build`, Output: `docs/.vitepress/dist`). Нажать **Deploy**.

Дальше каждый `git push` в основную ветку пересобирает сайт сам.

## Как добавлять материал

- Новый модуль: положить в `docs/snippets/`, добавить в `test/tb_snippets.v` и `test/check.sh`, вставить на страницу через `<<< @/snippets/имя.v`.
- Новая ошибка: строка в `docs/help/errors.md` (только воспроизведённые сообщения).
- Справочник языка: примеры вставляются регионами из `docs/snippets/ref/` (проверяют `tb_ref.v` и `tb_lang.v`; напечатанные на страницах строки вывода `tb_lang.v` сверяет `test/check.sh`), сообщения из раздела «Ошибка» воспроизводит `test/ref/check.sh`.
- Файлы `.cst`/`.sdc`: базовый `docs/snippets/cst/top.cst` собирается до `top.fs`, сообщения со страницы воспроизводит `test/cst/check.sh` (нужны nextpnr-himbaechel и gowin_pack).
- Новая страница: файл `.md` в папке раздела и пункт в `sidebar` этого раздела в `docs/.vitepress/config.mts`.

## Лицензия

MIT — файл `LICENSE`.
