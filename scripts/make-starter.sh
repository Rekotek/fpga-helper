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
