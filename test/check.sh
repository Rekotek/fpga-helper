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

echo "== Проекты уроков 10–16: компиляция для симуляции"
T2=$(mktemp -d)
iverilog -g2005 -o "$T2/ws.vvp"  $S/ws2812/top.v $S/ws2812/ws2812_tx.v && echo "ws2812: OK"
iverilog -g2005 -o "$T2/i2s.vvp" $S/i2s/top.v $S/i2s/i2s_tx.v && echo "i2s: OK"
iverilog -g2005 -o "$T2/hd.vvp"  -s top $S/hdmi/top.v $S/hdmi/video_timing.v $S/hdmi/dvi_tx.v $S/hdmi/tmds_enc.v $S/hdmi/pll_sim.v $S/hdmi/gowin_sim.v && echo "hdmi (sim models): OK"
iverilog -g2005 -o "$T2/tx.vvp"  -s top $S/text/top.v $S/rom.v $S/hdmi/video_timing.v $S/hdmi/dvi_tx.v $S/hdmi/tmds_enc.v $S/hdmi/pll_sim.v $S/hdmi/gowin_sim.v && echo "text: OK"
iverilog -g2005 -o "$T2/pk.vvp"  $S/packet/top.v $S/packet/packet_rx.v $S/packet/packet_tx.v $S/uart_rx.v $S/uart_tx.v && echo "packet: OK"
iverilog -g2005 -o "$T2/lp.vvp"  test/tb_packet.v $S/packet/packet_rx.v $S/packet/packet_tx.v $S/uart_rx.v $S/uart_tx.v && (cd "$T2" && vvp -n lp.vvp) | grep -E "ПАКЕТ|ОШИБ"
echo "== Отладка и внешние устройства"
iverilog -g2005 -o "$T2/fr.vvp" test/debug_frag.v && (cd "$T2" && vvp -n fr.vvp) | grep -E "поймал|пропустил|bus"
iverilog -g2005 -o "$T2/dbg.vvp" $S/debug/tb_top.v $S/debug/top.v $S/debug/hex_tx.v $S/debug/pulse_stretch.v $S/button.v $S/uart_tx.v $S/uart_rx.v && (cd "$T2" && vvp -n dbg.vvp) | grep -E "ТЕСТ|ОШИБ|ТАЙМАУТ"
iverilog -g2005 -o "$T2/ext.vvp" $S/external/tb_top.v $S/external/top.v && (cd "$T2" && vvp -n ext.vvp) | grep -E "ТЕСТ|ОШИБ"
if command -v nextpnr-himbaechel >/dev/null 2>&1 && command -v gowin_pack >/dev/null 2>&1; then
  for p in debug external; do
    D="$T2/b_$p"; mkdir -p "$D"; cp $S/$p/*.v $S/$p/top.cst $S/button.v $S/uart_tx.v "$D"; rm -f "$D/tb_top.v"
    (cd "$D" && yosys -q -p "read_verilog $(cd "$D" && ls *.v | tr '\n' ' '); synth_gowin -top top -family gw2a -json top.json" 2>/dev/null \
      && nextpnr-himbaechel --json top.json --write pnr.json --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27 2>pnr.log \
      && gowin_pack -d GW2A-18C -o top.fs pnr.json) && echo "$p: top.fs OK, $(grep -o 'PASS at 27.00 MHz' "$D/pnr.log" | tail -1)" || { echo "$p: ОШИБКА СБОРКИ"; exit 1; }
  done
fi
rm -rf "$T2"

echo "== Tang Nano 9K: первый проект и две платы по UART"
T4=$(mktemp -d); W=$S/twoboard
iverilog -g2005 -o "$T4/b9.vvp" $S/board9k/tb_top.v $S/board9k/top.v $S/button.v && (cd "$T4" && vvp -n b9.vvp) | grep -E "ТЕСТ|ОШИБ"
iverilog -g2005 -o "$T4/tw.vvp" $W/tb_link.v $W/link_ping.v $W/link_echo.v $S/uart_rx.v $S/uart_tx.v
for pm in 0 20 -20; do (cd "$T4" && vvp -n tw.vvp +permille=$pm) | grep -E "ТЕСТ|ошибка связи" | sed "s/^/  $pm промилле: /"; done
(cd "$T4" && vvp -n tw.vvp +permille=60) | grep -q "ТЕСТ НЕ ПРОЙДЕН" && echo "  60 промилле: связь ломается, как и ждём" || { echo "  60 промилле: тест не заметил сбоя"; exit 1; }
if command -v nextpnr-himbaechel >/dev/null 2>&1 && command -v gowin_pack >/dev/null 2>&1; then
  # имя;файлы;устройство;семейство;family для synth_gowin
  for cfg in "board9k;$S/board9k/top.v $S/button.v;GW1NR-LV9QN88PC6/I5;GW1N-9C;gw1n;$S/board9k" \
             "twoboard_9k;$W/9k/top.v $W/link_echo.v $S/uart_rx.v $S/uart_tx.v;GW1NR-LV9QN88PC6/I5;GW1N-9C;gw1n;$W/9k" \
             "twoboard_20k;$W/20k/top.v $W/link_ping.v $S/uart_rx.v $S/uart_tx.v;GW2AR-LV18QN88C8/I7;GW2A-18C;gw2a;$W/20k"; do
    n=${cfg%%;*}; r=${cfg#*;}; src=${r%%;*}; r=${r#*;}; dev=${r%%;*}; r=${r#*;}; fam=${r%%;*}; r=${r#*;}; yf=${r%%;*}; dir=${r#*;}
    D="$T4/$n"; mkdir -p "$D"; cp $src $dir/top.cst "$D"
    (cd "$D" && yosys -q -p "read_verilog $(cd "$D" && ls *.v | tr '\n' ' '); synth_gowin -top top -family $yf -json top.json" 2>/dev/null \
      && nextpnr-himbaechel --json top.json --write pnr.json --device $dev --vopt family=$fam --vopt cst=top.cst --freq 27 2>pnr.log \
      && gowin_pack -d $fam -o top.fs pnr.json) && echo "$n: top.fs OK, $(grep -o 'PASS at 27.00 MHz' "$D/pnr.log" | tail -1)" || { echo "$n: ОШИБКА СБОРКИ"; exit 1; }
  done
fi
rm -rf "$T4"

echo "== Справочник языка: примеры"
T3=$(mktemp -d); R=docs/snippets/ref
cp $R/ram.hex "$T3"; cp $R/ram.hex "$T3/prog.hex"
iverilog -g2005 -Wall -o "$T3/r.vvp" $R/tb_ref.v $R/blocks.v $R/ram32.v $R/mac.v $R/relu_sat.v $R/sign_ext.v $R/gates.v 2>&1 | grep -v timescale | grep . && exit 1
(cd "$T3" && vvp -n r.vvp) | grep -E "ТЕСТ|ОШИБ"
if command -v yosys >/dev/null 2>&1; then
  for m in blocks ram32 mac relu_sat sign_ext gates; do
    cp $R/$m.v "$T3"
    if (cd "$T3" && yosys -q -p "read_verilog $m.v; synth_gowin -top $m -family gw2a" >"$m.log" 2>&1) && ! grep -q Warning "$T3/$m.log"; then
      echo "$m: OK, без предупреждений"
    else
      echo "$m: ОШИБКА"; cat "$T3/$m.log"; exit 1
    fi
  done
fi
rm -rf "$T3"

echo "== Справочник языка: ошибки"
sh test/ref/check.sh >/tmp/ref_check.log 2>&1 || { cat /tmp/ref_check.log; exit 1; }
tail -1 /tmp/ref_check.log

echo "== Стиль кода: плохо → хорошо"
sh test/style/check.sh

echo "== Шпаргалка A4"
python3 test/cheatsheet_check.py
