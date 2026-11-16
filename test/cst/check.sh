#!/bin/sh
# Страница «Файлы .cst и .sdc»: базовый .cst собирается до top.fs, а каждое
# сообщение из таблиц воспроизводится здесь. Запуск из корня репозитория.
# Нужны yosys, nextpnr-himbaechel и gowin_pack.
S=docs/snippets/cst
T=$(mktemp -d ./tmp_cst.XXXXXX)   # внутри репозитория: yowasp видит только текущую папку
fail=0
DEV="--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C"

yosys -q -p "read_verilog $S/top.v; synth_gowin -top top -family gw2a -json $T/top.json" 2>"$T/y.log" \
  || { cat "$T/y.log"; exit 1; }

pnr () {   # pnr файл.cst [ключи] — вывод nextpnr в $T/out
    c=$1; shift
    nextpnr-himbaechel --json "$T/top.json" --write "$T/p.json" $DEV --vopt cst="$c" "$@" >"$T/out" 2>&1
}
pack () { pnr "$@" && gowin_pack -d GW2A-18C -o "$T/top.fs" "$T/p.json" >>"$T/out" 2>&1; }
expect () {  # expect имя образец команда…
    name=$1; pat=$2; shift 2
    "$@"
    if grep -qF -- "$pat" "$T/out"; then echo "$name: OK ($pat)"
    else echo "$name: НЕТ «$pat»"; tail -5 "$T/out"; fail=1; fi
}
# variant «что заменить» «на что» — копия базового .cst с одной правкой
variant () { sed "s|$1|$2|" $S/top.cst >"$T/v.cst"; }

# 1. Базовый файл собирается
if pack $S/top.cst --freq 27; then echo "базовый top.cst: top.fs OK"; else echo "базовый top.cst: ОШИБКА"; cat "$T/out"; fail=1; fi

# 2. Две команды на одной строке: вторая пропадает
variant 'IO_LOC  "led\[5\]" 20;' 'IO_LOC  "led[4]" 19; IO_LOC  "led[5]" 20;'
sed -i '0,/IO_LOC  "led\[4\]" 19;$/{/IO_LOC  "led\[4\]" 19;$/d}' "$T/v.cst"
expect одна-строка "ERROR: Unconstrained IO:led_OBUF_O" pnr "$T/v.cst" --freq 27

# 3. Пробелы вокруг = : IO_TYPE молча пропал → конфликт банка
variant 'IO_PORT "led\[0\]" IO_TYPE=LVCMOS33' 'IO_PORT "led[0]" IO_TYPE = LVCMOS33'
expect пробелы "Different IO standard for bank" pack "$T/v.cst" --freq 27

# 4. Нет IO_TYPE у одного порта
variant 'IO_PORT "led\[0\]" IO_TYPE=LVCMOS33 ' 'IO_PORT "led[0]" '
expect без-io-type "sets LVCMOS18" pack "$T/v.cst" --freq 27

# 5. Строчные, без ;, #, exclusive, INS_LOC → Invalid constraint
variant 'IO_LOC  "ws2812" 79;' 'io_loc  "ws2812" 79;'
expect строчные 'Warning: Invalid constraint: io_loc' pnr "$T/v.cst" --freq 27
variant 'IO_LOC  "ws2812" 79;' 'IO_LOC  "ws2812" 79'
expect нет-точки-с-запятой 'Warning: Invalid constraint: IO_LOC  "ws2812" 79' pnr "$T/v.cst" --freq 27
variant '^// ---- Цветной' '# ---- Цветной'
expect решётка 'Warning: Invalid constraint: #' pnr "$T/v.cst" --freq 27
variant 'IO_LOC  "ws2812" 79;' 'IO_LOC  "ws2812" 79 exclusive;'
expect exclusive 'Warning: Invalid constraint: IO_LOC  "ws2812" 79 exclusive;' pnr "$T/v.cst" --freq 27
cp $S/top.cst "$T/v.cst"; echo 'INS_LOC "c_0" R2C2;' >>"$T/v.cst"
expect ins_loc 'Warning: Invalid constraint: INS_LOC' pnr "$T/v.cst" --freq 27

# 6. Номер вывода: нет такого, занят
variant 'IO_LOC  "ws2812" 79;' 'IO_LOC  "ws2812" 999;'
expect нет-вывода 'ERROR: Pin 999 not found (pin# style)' pnr "$T/v.cst" --freq 27
variant 'IO_LOC  "ws2812" 79;' 'IO_LOC  "ws2812" 15;'
expect занят "because it's already taken by" pnr "$T/v.cst" --freq 27

# 7. Значения атрибутов
variant 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=8;' 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=32;'
expect drive-32 "KeyError: '32'" pack "$T/v.cst" --freq 27
variant 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=8;' 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 BANK_VCCIO=1.8;'
expect bank-vccio "Exception: Conflict bank VCC at" pack "$T/v.cst" --freq 27
variant 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=8;' 'IO_PORT "ws2812" IO_TYPE=LVCMOS33 DRIVE=4 SLEW_RATE=SLOW OPEN_DRAIN=OFF HYSTERESIS=NONE PULL_MODE=KEEPER;'
if pack "$T/v.cst" --freq 27; then echo "атрибуты из таблиц: top.fs OK"; else echo "атрибуты из таблиц: ОШИБКА"; tail -5 "$T/out"; fail=1; fi

# 8. HDMI в стиле Sipeed (33,34)
sed -e 's|IO_LOC  "tmds_d_p\[2\]" 39;|IO_LOC  "tmds_d_p[2]" 39,40;|' -e '/"tmds_d_n\[2\]"/d' $S/top.cst >"$T/v.cst"
expect hdmi-sipeed "ERROR: Unconstrained IO:tmds_d_n_OBUF_O" pnr "$T/v.cst" --freq 27

# 9. .sdc
echo 'create_clock -name clk -period 37.037 [get_ports {clk}]' >"$T/a.sdc"
expect sdc-get_ports "PASS at 12.00 MHz" pnr $S/top.cst --sdc "$T/a.sdc"
expect sdc-freq     "PASS at 27.00 MHz" pnr $S/top.cst --freq 27 --sdc "$T/a.sdc"
printf '%s\n' 'create_clock -name clk -period 37.037 [get_ports {clk}]' 'set_input_delay -clock clk 2 [get_ports {btn_s1}]' >"$T/b.sdc"
expect sdc-unsupported "ERROR: Unsupported SDC command 'set_input_delay'" pnr $S/top.cst --sdc "$T/b.sdc"
echo 'create_clock -name clk -period 37.037 -waveform {0 18.5} [get_ports {clk}]' >"$T/c.sdc"
expect sdc-waveform "ERROR: unsupported argument '-waveform' to create_clock" pnr $S/top.cst --sdc "$T/c.sdc"

rm -rf "$T"
[ $fail = 0 ] && echo ".CST И .SDC: ВСЁ СХОДИТСЯ" || { echo ".CST И .SDC: ЕСТЬ РАСХОЖДЕНИЯ"; exit 1; }
