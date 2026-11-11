# Счётчики и тик

## Blink — минимальный полный проект

Три файла: схема, выводы, тайминг.

::: code-group
<<< @/snippets/blink/top.v{verilog} [top.v]
<<< @/snippets/blink/top.cst{text} [top.cst]
<<< @/snippets/blink/top.sdc{tcl} [top.sdc]
:::

Тестбенч к нему — на странице [Тестбенч](/verilog/testbench).

### Арифметика «частота → такты → биты»

| Хотим | Тактов (27 МГц) | `LAST` = такты − 1 | Бит |
| --- | --- | --- | --- |
| 1 с | 27 000 000 | 26 999 999 | 25 |
| 0,5 с | 13 500 000 | 13 499 999 | 24 |
| 10 мс | 270 000 | 269 999 | 19 |
| 1 мс | 27 000 | 26 999 | 15 |
| 1 бит UART 115 200 | 234 | 233 | 8 |

Счёт идёт с нуля, поэтому сравниваем с `N − 1`. Ширину проверяем: 2<sup>бит</sup> должно быть больше `LAST`.

## Генератор тика

Тик — импульс длиной в один такт, N раз в секунду. Его подают на **разрешение**, а схема остаётся на одном такте `clk`.

<<< @/snippets/tick_gen.v{verilog}

```verilog
wire tick_8hz;
tick_gen #(.CLK_HZ(CLK_HZ), .TICK_HZ(8)) t8 (.clk(clk), .tick(tick_8hz));

always @(posedge clk)
    if (tick_8hz) ring <= {ring[4:0], ring[5]};   // бегущий огонь, 8 шагов/с
```

## Сдвиговый регистр и бегущий огонь

```verilog
reg [5:0] ring = 6'b000001;           // одна единица — один огонёк

always @(posedge clk)
    if (tick) ring <= {ring[4:0], ring[5]};   // влево по кругу

assign led = ~ring;
```

## Счётчик с насыщением

```verilog
localparam [3:0] MAX = 4'd15;

always @(posedge clk) begin
    if (up_press && level != MAX)        level <= level + 1'b1;
    else if (down_press && level != 0)   level <= level - 1'b1;
end
```

Без проверки краёв 15 + 1 в четырёх битах станет 0.
