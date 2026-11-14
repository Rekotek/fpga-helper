#!/bin/sh
# Собирает docs/public/fpga-start.zip — шаблон первого проекта (blink).
# Источник файлов: docs/snippets/blink и docs/public/Makefile. Запуск из корня репозитория.
set -e
T=$(mktemp -d)
P="$T/lesson00_blink"
mkdir -p "$P/.vscode"
cp docs/snippets/blink/top.v docs/snippets/blink/top.cst docs/snippets/blink/top.sdc docs/snippets/blink/tb_top.v "$P/"
cp docs/public/Makefile "$P/Makefile"
cat > "$P/.vscode/tasks.json" <<'J'
{
  "version": "2.0.0",
  "tasks": [
    { "label": "1. Симуляция (make sim)",      "type": "shell", "command": "make sim",
      "group": { "kind": "test", "isDefault": true }, "problemMatcher": [] },
    { "label": "2. Диаграмма (make wave)",     "type": "shell", "command": "make wave",    "problemMatcher": [] },
    { "label": "3. Сборка (make)",             "type": "shell", "command": "make",
      "group": { "kind": "build", "isDefault": true }, "problemMatcher": [] },
    { "label": "4. Отчёт (make report)",       "type": "shell", "command": "make report",  "problemMatcher": [] },
    { "label": "5. Прошить в SRAM (make prog)", "type": "shell", "command": "make prog",   "problemMatcher": [] },
    { "label": "6. Прошить во Flash (make flash)", "type": "shell", "command": "make flash", "problemMatcher": [] },
    { "label": "Очистить (make clean)",        "type": "shell", "command": "make clean",   "problemMatcher": [] }
  ]
}
J
cat > "$P/.vscode/settings.json" <<'J'
{
  "verilog.linting.linter": "iverilog",
  "[makefile]": { "editor.insertSpaces": false }
}
J
rm -f docs/public/fpga-start.zip
(cd "$T" && zip -qr - lesson00_blink) > docs/public/fpga-start.zip
rm -rf "$T"
unzip -l docs/public/fpga-start.zip
