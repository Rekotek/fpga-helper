# Команды

## Цикл работы

```sh
make sim       # 1. симуляция: тестбенч + схема → ТЕСТ ПРОЙДЕН?
make wave      #    (если надо) временная диаграмма в Surfer
make           # 2. сборка: синтез → размещение → битстрим top.fs
make report    # 3. LUT4, DFF, ALU, BSRAM, Max frequency — сверить с прогнозом
make prog      # 4. прошить в SRAM (до выключения питания)
make clean     #    удалить всё собранное
```

Шаблон Makefile — на странице [Makefile](/tools/makefile).

## Что Makefile делает внутри

```sh
# Синтез: Verilog → схема из LUT и триггеров
yosys -p "read_verilog top.v; synth_gowin -top top -family gw2a -json top.json"

# Размещение и трассировка
nextpnr-himbaechel --json top.json --write top_pnr.json \
  --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
  --vopt cst=top.cst --freq 27

# Упаковка битстрима
gowin_pack -d GW2A-18C -o top.fs top_pnr.json
```

## Прошивка: openFPGALoader

```sh
openFPGALoader --scan-usb                   # видна ли плата
openFPGALoader -b tangnano20k --detect      # видна ли ПЛИС (GW2A-18)
openFPGALoader -b tangnano20k top.fs        # в SRAM, до выключения
openFPGALoader -b tangnano20k -f top.fs     # во Flash, навсегда
```

Перед прошивкой закройте терминал UART и Gowin Programmer.

## Симуляция: Icarus Verilog

```sh
iverilog -g2005 -o tb.vvp tb_top.v top.v uart_tx.v   # собрать модель
vvp -n tb.vvp                                        # запустить
```

`-g2005` — строгий Verilog-2005. Ошибки вроде `Unknown module type: uart_tx` значат, что файл модуля не передан.

## Yosys: заглянуть в схему

```sh
yosys -p "read_verilog top.v; synth_gowin -top top; stat"    # сколько ячеек каких
yosys -p "read_verilog top.v; proc; opt; show"              # нарисовать схему (нужен graphviz)
```

## Терминал UART

```sh
ls /dev/cu.usbserial-*                       # какие порты есть
picocom -b 115200 /dev/cu.usbserial-XXXX     # выход: Ctrl+A, потом Ctrl+X
screen /dev/cu.usbserial-XXXX 115200         # выход: Ctrl+A, потом K, потом y
```

На Windows вместо picocom — PuTTY: Connection type **Serial**, порт `COMx` из Диспетчера устройств, Speed `115200` ([установка](/start/windows)).

Плата даёт два порта `usbserial`. Какой из них UART ПЛИС, проверьте на своей плате: в одном откроется консоль, другой промолчит.

## Консоль отладчика BL616

Из режима UART: <kbd>Ctrl</kbd>+<kbd>X</kbd>, <kbd>Ctrl</kbd>+<kbd>C</kbd>, <kbd>Enter</kbd>.

| Команда | Что делает |
| --- | --- |
| `pll_clk` | показать настройки генератора MS5351 |
| `pll_clk O1=50M` | включить выход CLK1 на 50 МГц (`-s` — сохранить) |
| `choose uart` / `choose spi` | режим связи ПЛИС ↔ BL616 |

## Заводская прошивка

Консоль LiteX на 115 200: команда `leds <число>` пишет число в светодиоды. Бит 1 гасит светодиод (горят по нулю): `leds 0` — все горят, `leds 63` — все погашены, бит 0 — LED0 у кнопок.

## Полезное в терминале macOS

| Команда | |
| --- | --- |
| `cp -r lesson09_echo lesson09_cmd` | скопировать проект-папку |
| `cat top.v` | показать файл |
| `grep -n "Warning" pnr.log` | найти строки с номерами |
| `code .` | открыть папку в VS Code |
