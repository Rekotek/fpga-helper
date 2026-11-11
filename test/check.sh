#!/bin/sh
# Проверка кода справочника: симуляция (Icarus Verilog) и синтез (Yosys).
# Запуск из корня репозитория: sh test/check.sh
# Нужны iverilog и yosys (OSS CAD Suite). Синтез пропускается, если yosys нет.
set -e
S=docs/snippets
T=$(mktemp -d)

echo "== Симуляция шаблонов"
iverilog -g2005 -o "$T/t.vvp" test/tb_snippets.v \
  $S/tick_gen.v $S/button.v $S/pwm.v $S/fsm.v $S/uart_tx.v $S/uart_rx.v $S/pulse_sync.v
(cd "$T" && vvp -n t.vvp) | grep -E "ТЕСТ|ОШИБ|:"

echo "== Симуляция blink"
iverilog -g2005 -o "$T/b.vvp" $S/blink/tb_top.v $S/blink/top.v
(cd "$T" && vvp -n b.vvp) | grep "ТЕСТ"

echo "== Фрагменты со страниц"
iverilog -g2005 -o "$T/i.vvp" test/inline_check.v && echo "inline_check: OK"

if command -v yosys >/dev/null 2>&1; then
  echo "== Синтез (synth_gowin)"
  for m in tick_gen button pwm fsm uart_tx uart_rx pulse_sync pll; do
    if yosys -q -p "read_verilog $S/$m.v; synth_gowin -top $m -family gw2a" >"$T/$m.log" 2>&1; then
      echo "$m: OK"
    else
      echo "$m: ОШИБКА"; cat "$T/$m.log"; exit 1
    fi
  done
fi
rm -rf "$T"
