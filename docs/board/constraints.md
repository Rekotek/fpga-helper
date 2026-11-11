# Файлы `.cst` и `.sdc`

## `.cst` — какой порт на какой вывод

```text
IO_LOC  "имя_порта" номер_вывода;
IO_PORT "имя_порта" IO_TYPE=LVCMOS33 [PULL_MODE=UP|DOWN|NONE] [DRIVE=8];
```

- Имя порта — **точно как в `top`**, у шины с индексом: `"led[3]"`, а не `"led3"`.
- В `.cst` пишем **только используемые выводы**.
- Порт есть в `top`, а строки в `.cst` нет → `ERROR: Unconstrained IO`.

### Базовые строки (копировать нужное)

```text
// ---- Такт и кнопки ----
IO_LOC  "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=NONE;
IO_LOC  "btn_s1" 88;
IO_PORT "btn_s1" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC  "btn_s2" 87;
IO_PORT "btn_s2" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;

// ---- Светодиоды (горят при 0) ----
IO_LOC  "led[0]" 15;  IO_PORT "led[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC  "led[1]" 16;  IO_PORT "led[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC  "led[2]" 17;  IO_PORT "led[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC  "led[3]" 18;  IO_PORT "led[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC  "led[4]" 19;  IO_PORT "led[4]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC  "led[5]" 20;  IO_PORT "led[5]" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;

// ---- WS2812 ----
IO_LOC  "ws2812" 79;
IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=8;

// ---- UART через USB (BL616) ----
IO_LOC  "uart_tx" 69;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33;
IO_LOC  "uart_rx" 70;
IO_PORT "uart_rx" IO_TYPE=LVCMOS33;

// ---- I2S (MAX98357A) ----
IO_LOC "i2s_bclk" 56;  IO_LOC "i2s_lrck" 55;  IO_LOC "i2s_din" 54;  IO_LOC "pa_en" 51;

// ---- HDMI (в коде TLVDS_OBUF): каждый провод пары — своей строкой ----
IO_LOC  "tmds_clk_p" 33;    IO_PORT "tmds_clk_p" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_clk_n" 34;    IO_PORT "tmds_clk_n" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_p[0]" 35;   IO_PORT "tmds_d_p[0]" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_n[0]" 36;   IO_PORT "tmds_d_n[0]" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_p[1]" 37;   IO_PORT "tmds_d_p[1]" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_n[1]" 38;   IO_PORT "tmds_d_n[1]" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_p[2]" 39;   IO_PORT "tmds_d_p[2]" IO_TYPE=LVDS25 PULL_MODE=NONE;
IO_LOC  "tmds_d_n[2]" 40;   IO_PORT "tmds_d_n[2]" IO_TYPE=LVDS25 PULL_MODE=NONE;
```

::: warning HDMI: две записи
В примерах Sipeed для Gowin IDE пара записана одной строкой: `IO_LOC "tmds_clk_p" 33,34;`. Открытый toolchain (nextpnr) так не понимает и пишет `ERROR: Unconstrained IO:tmds_d_n_OBUF_O_2`. В курсе каждый провод пары — своей строкой, как выше. Примет ли такую запись Gowin IDE — ⚠️ проверить.
:::

## `.sdc` — какие частоты проверять

Без `.sdc` nextpnr проверяет только частоту из `--freq`. С `.sdc` можно описать каждый такт.

```tcl
create_clock -name clk -period 37.037 [get_ports {clk}]   ;# 27 МГц: 1000 / 27 = 37,037 нс
```

Период в наносекундах = 1000 / частота в МГц.

| Частота | Период, нс |
| --- | --- |
| 27 МГц | 37.037 |
| 74,25 МГц | 13.468 |
| 81 МГц | 12.346 |
| 371,25 МГц | 2.694 |

С PLL в `.sdc` описывают и новые такты — по имени провода (`get_nets`):

```tcl
create_clock -name clk     -period 37.037 [get_ports {clk}]
create_clock -name clk_x5  -period 2.694  [get_nets {clk_x5}]
create_clock -name clk_pix -period 13.468 [get_nets {clk_pix}]
```

Строк `Max frequency` в отчёте столько, сколько тактов реально тактируют триггеры, и в каждой `PASS at` должна стоять настоящая частота этого такта. Если там `27.00 MHz` у такта PLL — строки в `.sdc` нет.

В отчёте ищем строку:

```text
Info: Max frequency for clock 'clk_IBUF_I_O': 326.05 MHz (PASS at 27.00 MHz)
```

`PASS` — схема успевает. `FAIL` — путь между триггерами слишком длинный: разбить вычисление на два такта или снизить частоту.

## Gowin IDE: выводы двойного назначения

Если Gowin ругается на вывод как на SSPI/MSPI/READY/DONE: **Project → Configuration → Place & Route → Dual-Purpose Pin** и включить «Use … as regular IO».
