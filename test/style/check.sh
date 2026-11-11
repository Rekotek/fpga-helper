#!/bin/sh
# Примеры «плохо → хорошо» со страницы «Стиль кода»: плохие дают указанное сообщение,
# хорошие собираются без предупреждений. Запуск из корня: sh test/style/check.sh
cd "$(dirname "$0")"
fail=0
# Синтез в JSON (предупреждения идут в stderr даже с -q), отчёт — отдельной командой, как make report
syn() {
  yosys -q -p "read_verilog $1.v; synth_gowin -top $1 -family gw2a -json $1.json" 2>&1
  yosys -p "read_json $1.json; stat" 2>&1 | sed -n '/cells$/,/^$/p'
  rm -f "$1.json"
}
want() {  # $1 модуль, $2 что должно найтись (grep -E)
  if syn "$1" | grep -Eq "$2"; then echo "$1: OK ($2)"; else echo "$1: НЕТ «$2»"; fail=1; fi
}
clean() { # $1 модуль, $2 ожидаемая строка stat
  out=$(syn "$1")
  if echo "$out" | grep -q "Warning"; then echo "$1: ЛИШНЕЕ ПРЕДУПРЕЖДЕНИЕ"; echo "$out" | grep Warning; fail=1;
  elif echo "$out" | grep -Eq "$2"; then echo "$1: OK, без предупреждений ($2)"; else echo "$1: НЕТ «$2»"; fail=1; fi
}
want  bad_latch    "Latch inferred for signal"
want  bad_latch    "^ +1 +DL$"
clean good_latch   "^ +1 +LUT[0-9]$"
want  bad_sync     "^ +1 +DFF$"
clean good_sync    "^ +2 +DFF$"
want  bad_drivers  "multiple conflicting drivers"
clean good_drivers "^ +4 +DFFRE$"
want  bad_width    "Literal has a width of 3 bit, but value requires 4 bit"
if iverilog -g2005 -o /dev/null bad_width.v 2>&1 | grep -q "Numeric constant truncated to 3 bits"; then echo "bad_width: OK (Icarus)"; else echo "bad_width: Icarus молчит"; fail=1; fi
# Шаблон top.v: симуляция и синтез без предупреждений
S=../../docs/snippets/style
T=$(mktemp -d)
cp $S/top.v $S/top.cst "$T"/
(cd "$T" && yosys -q -p "read_verilog top.v; synth_gowin -top top -family gw2a -json top.json" 2>"$T/y.err" \
  && ! grep -q Warning "$T/y.err" \
  && nextpnr-himbaechel --json top.json --write pnr.json --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27 2>pnr.log \
  && gowin_pack -d GW2A-18C -o top.fs pnr.json) && echo "шаблон: top.fs OK, без предупреждений" || { echo "шаблон: ОШИБКА"; cat "$T/y.err"; fail=1; }
iverilog -g2005 -Wall -o "$T/t.vvp" $S/tb_top.v $S/top.v 2>&1 | grep -v timescale | grep . && fail=1
(cd "$T" && vvp -n t.vvp) | grep -E "ТЕСТ|ОШИБ"
rm -rf "$T"
[ $fail = 0 ] && echo "СТИЛЬ: ВСЁ СХОДИТСЯ" || { echo "СТИЛЬ: ЕСТЬ РАСХОЖДЕНИЯ"; exit 1; }
