# Makefile

Makefile из курса: собирает, симулирует, прошивает и показывает отчёт. Работает с GNU Make 3.81, который есть в macOS.

::: danger Табы
Строки команд под целью (`yosys …`, `iverilog …`) должны начинаться с **настоящего таба**, а не с пробелов. При копировании из браузера табы часто превращаются в пробелы, и `make` пишет `missing separator`. Скачайте файл кнопкой ниже или проверьте в VS Code: в строке состояния должно быть `Tab Size`, а не `Spaces`.
:::

<a href="/Makefile" download="Makefile" target="_blank">Скачать Makefile</a>

<<< @/public/Makefile{make}

## Что менять под свой проект

| Переменная | Что это |
| --- | --- |
| `SRC` | все файлы схемы: `top.v` и модули |
| `SIM_SRC` | файлы для симуляции (если есть PLL — `pll_sim.v` вместо `pll.v`) |
| `HEX` | файлы памяти для `$readmemh` (пересобрать, если поменялись) |
| `FREQ` | частота `clk` в МГц для проверки тайминга |

Если в проекте нет `.sdc`, уберите `top.sdc` из зависимостей и `--sdc top.sdc` из команды nextpnr.

## Сборка в VS Code

<kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>B</kbd> запускает задачу сборки из `.vscode/tasks.json`:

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

Остальные задачи запускаются через <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>P</kbd> → **Tasks: Run Task**.

## Проверено

Этот Makefile собирает blink с этого сайта до `top.fs` (Yosys + nextpnr-himbaechel + Apicula), `make sim` пишет `ТЕСТ ПРОЙДЕН`, `make report` показывает `DFF: 25` и `PASS at 27.00 MHz`.
