# UART

UART передаёт байт по одному проводу: **старт-бит 0, 8 бит данных младшим вперёд, стоп-бит 1** (кадр 8N1). В покое линия держит 1. Обе стороны заранее договариваются о скорости: в курсе 115 200 бод, это 234 такта на бит при 27 МГц.

На плате UART идёт через отладчик BL616 в USB: **TX ПЛИС — вывод 69, RX ПЛИС — вывод 70**.

```text
IO_LOC  "uart_tx" 69;
IO_PORT "uart_tx" IO_TYPE=LVCMOS33;
IO_LOC  "uart_rx" 70;
IO_PORT "uart_rx" IO_TYPE=LVCMOS33;
```

## Передатчик

`start` — импульс в один такт, пока `busy = 0`.

<<< @/snippets/uart_tx.v{verilog}

## Приёмник

Входная линия проходит синхронизатор, каждый бит читается в середине. `valid` = 1 ровно на один такт.

<<< @/snippets/uart_rx.v{verilog}

## Эхо: всё, что пришло, отправить обратно

```verilog
wire [7:0] rx_data;
wire       rx_valid, busy;

uart_rx #(.CLK_HZ(CLK_HZ), .BAUD(115_200)) rx0 (
    .clk(clk), .rx(uart_rx), .data(rx_data), .valid(rx_valid));

uart_tx #(.CLK_HZ(CLK_HZ), .BAUD(115_200)) tx0 (
    .clk(clk), .start(rx_valid), .data(rx_data), .tx(uart_tx), .busy(busy));
```

## Терминал на Mac

```sh
ls /dev/cu.usbserial-*                       # найти порт
picocom -b 115200 /dev/cu.usbserial-XXXX     # выход: Ctrl+A, затем Ctrl+X
```

Перед `make prog` терминал нужно закрыть.

::: tip Перевод строки
Терминалу нужны два байта: `8'h0D` (`\r`, курсор в начало строки) и `8'h0A` (`\n`, строка вниз). `"\r"` в Verilog-2005 писать нельзя.
:::
