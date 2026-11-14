# Makefile

`make` — программа, которая запускает длинные команды сборки за вас и **пересобирает только то, что изменилось**. Список команд лежит в файле `Makefile` в папке проекта.

## Скачать

<a href="/Makefile" download="Makefile" target="_blank">Скачать универсальный Makefile курса</a>. Он же лежит в [шаблоне проекта](/start/first-project).

::: danger Табы
Строки команд под целью должны начинаться с **настоящего таба**, а не с пробелов. При копировании из браузера табы часто превращаются в пробелы. Скачивайте файл кнопкой выше. В VS Code проверьте строку состояния справа внизу: должно быть `Tab Size`, а не `Spaces`.
:::

## Цели

| Команда | Что делает |
| --- | --- |
| `make` | собрать `top.fs`: синтез → размещение → упаковка |
| `make sim` | симуляция: тестбенч `tb_top.v` + схема |
| `make wave` | открыть временную диаграмму `tb_top.vcd` в VS Code (Surfer) |
| `make report` | ячейки, LUT4, ALU, DFF, BSRAM и `Max frequency` |
| `make prog` | прошить в SRAM (до выключения питания) |
| `make flash` | прошить во Flash (навсегда; заводская прошивка сотрётся) |
| `make clean` | удалить всё, что сделала сборка |

## Как читать Makefile

### Правило

```make
top.json: $(SRC) $(HEX)
	yosys -q -p "read_verilog $(SRC); synth_gowin -top top -family gw2a -json top.json"
```

| Часть | Значение |
| --- | --- |
| `top.json` | **цель** — файл, который правило делает |
| после `:` | **зависимости** — из чего он делается |
| строка с таба | **команда** — как его сделать |

### Как make решает, что пересобирать

make сравнивает **время изменения** файлов. Если какая-то зависимость новее цели — цель пересобирается, и дальше по цепочке.

```text
top.v, модули, .hex ──yosys──► top.json ──nextpnr (+ top.cst, top.sdc)──► top_pnr.json ──gowin_pack──► top.fs ──► make prog
tb_top.v + SIM_SRC ──iverilog, vvp──► tb_top.vcd ──► make wave
```

- Поменяли `top.v` → пройдут все три шага.
- Поменяли только `top.cst` → yosys пропускается, сразу nextpnr. Это быстрее.
- Ничего не меняли → `make: Nothing to be done for 'all'` (на macOS: `` `all' ``). Это не ошибка.

::: warning Файл не в списке — изменения не видны
make следит только за файлами из зависимостей. Если модуль `uart_tx.v` не добавлен в `SRC`, его правки не запустят пересборку, а yosys его вообще не прочитает: `ERROR: Module '\uart_tx' … is not part of the design`.
:::

### Переменные

```make
DEVICE  = GW2AR-LV18QN88C8/I7
FAMILY  = GW2A-18C
FREQ    = 27
SRC     = top.v                 # файлы схемы
SIM_SRC = $(SRC)                # файлы для симуляции
HEX     =                       # файлы памяти
SDC     = $(wildcard top.sdc)    # top.sdc, если он есть в папке
```

`$(SRC)` подставляет значение переменной. Всё после `#` — комментарий.

### Значки в командах

| Значок | Что значит |
| --- | --- |
| `@` в начале команды | не печатать саму команду, только её вывод |
| `\` в конце строки | команда продолжается на следующей строке |
| `2> pnr.log` | сообщения nextpnr — в файл `pnr.log`, а не на экран |
| `\|\| { grep ERROR pnr.log; exit 1; }` | если nextpnr упал — показать строки `ERROR` и остановиться |
| `$$` | знак `$` для команды оболочки (одиночный `$` занят переменными make) |
| `.PHONY: all sim …` | эти цели — не файлы: выполнять всегда |
| `.DELETE_ON_ERROR:` | если команда упала, удалить недоделанный файл, чтобы не принять его за готовый |

## Что менять под проект

| Проект | Строки |
| --- | --- |
| Один файл (уроки 4–8) | `SRC = top.v` |
| Несколько модулей (урок 9 и дальше) | `SRC = top.v uart_rx.v uart_tx.v` |
| С PLL (урок 12) | `SRC = top.v pll.v`<br>`SIM_SRC = top.v pll_sim.v` |
| HDMI (уроки 13–14) | `SRC = top.v video_timing.v dvi_tx.v tmds_enc.v pll.v`<br>`SIM_SRC = top.v video_timing.v dvi_tx.v tmds_enc.v pll_sim.v gowin_sim.v` |
| С памятью из файла (урок 15) | добавить `rom.v`, `ram_dp.v` в оба списка и `HEX = font.hex text.hex` |
| Без такта (как в уроке 2) | ничего: удалите `top.sdc`, Makefile это заметит сам (`$(wildcard top.sdc)`), а `make report` напишет «в схеме нет такта» |

::: tip Почему два списка
Icarus не знает блоков Gowin (rPLL, CLKDIV, OSER10). Для симуляции вместо них подключаются модели `pll_sim.v` и `gowin_sim.v`, а в сборку идут настоящие `pll.v`. Перепутали — см. [Ошибки → PLL](/help/errors#pll-и-два-такта).
:::

## Свои цели

Цель можно добавить самому. Например, в уроках 13–15 была цель `png` — перевести кадр из симуляции в картинку:

```make
png: frame.ppm
	python3 ppm2png.py frame.ppm frame.png
```

Не забудьте дописать новую цель в `.PHONY`, если это не файл.

## Полезные ключи

| Команда | Что делает |
| --- | --- |
| `make -n` | показать, какие команды выполнились бы, но не выполнять |
| `make -B` | пересобрать всё, даже если ничего не менялось |
| `make FREQ=81` | заменить переменную на один запуск |
| `make clean && make` | собрать с нуля |

## Весь файл

<<< @/public/Makefile{make}

Проверено: собирает blink до `top.fs`, `make sim` — `ТЕСТ ПРОЙДЕН`, `make report` — `DFF: 25` и `PASS at 27.00 MHz`.

## Ошибки make

| Сообщение | Причина | Исправление |
| --- | --- | --- |
| `Makefile:40: *** missing separator.  Stop.` | пробелы вместо таба в строке команды (новые версии make подсказывают: `did you mean TAB instead of 8 spaces?`) | заменить пробелы табом или скачать файл заново |
| ``make: *** No rule to make target `font.hex', needed by `top.json'.  Stop.`` | файла из зависимостей нет в папке | скопировать его (`.hex` — часть проекта) или поправить список |
| ``make: *** No rule to make target `foo'.  Stop.`` | такой цели нет: опечатка | `make sim`, `make report`… |
| ``make: `top.fs' is up to date.`` / `Nothing to be done` | ничего не менялось | это не ошибка; `make -B`, если нужно собрать заново |
| `make: yosys: No such file or directory` / `command not found` | не настроен PATH к OSS CAD Suite | [macOS](/start/macos#добавить-в-path) · [Windows](/start/windows#добавить-в-path-для-git-bash) |
| ``make: *** Deleting file `top_pnr.json'`` | nextpnr упал (смотрите строку `ERROR` выше), недоделанный файл удалён | исправить ошибку, причина — в строке `ERROR` |
| `make: *** [top.fs] Error 1` | упала команда этой цели | читать сообщения выше этой строки |
| Windows: `make` не находит `sed` или `grep` | `make` запущен в CMD или PowerShell | запускать в Git Bash |

## Сборка из VS Code

<kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>B</kbd> (Windows: <kbd>Ctrl</kbd> <kbd>⇧</kbd> <kbd>B</kbd>) запускает `make` через файл `.vscode/tasks.json` из шаблона проекта:

```json
{
  "version": "2.0.0",
  "tasks": [
    {
      "label": "Сборка",
      "type": "shell",
      "command": "make",
      "group": { "kind": "build", "isDefault": true },
      "problemMatcher": []
    },
    {
      "label": "Симуляция",
      "type": "shell",
      "command": "make sim",
      "group": "test",
      "problemMatcher": []
    },
    {
      "label": "Прошить в SRAM",
      "type": "shell",
      "command": "make prog",
      "problemMatcher": []
    }
  ]
}
```

Остальные задачи — <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>P</kbd> → **Tasks: Run Task**.
