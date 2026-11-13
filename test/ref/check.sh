#!/bin/sh
# Справочник языка, раздел «Ошибка»: каждое сообщение на страницах
# docs/verilog/ref/*.md воспроизводится здесь. Запуск из корня репозитория.
D=test/ref
T=$(mktemp -d)
fail=0

# expect "имя" "образец" команда... — вывод команды должен содержать образец
expect () {
    name=$1; pat=$2; shift 2
    if "$@" >"$T/out" 2>&1 && false; then :; fi
    if grep -qF -- "$pat" "$T/out"; then echo "$name: OK ($pat)"
    else echo "$name: НЕТ «$pat»"; cat "$T/out"; fail=1; fi
}
ivl ()  { iverilog -g2005 -o "$T/a.vvp" "$@"; }
ivlw () { iverilog -g2005 -Wall -o "$T/a.vvp" "$@"; }
sim ()  { iverilog -g2005 -o "$T/a.vvp" "$@" && (cd "$T" && timeout 10 vvp -n a.vvp); }
syn ()  { yosys -q -p "read_verilog $1; synth_gowin -top top -family gw2a"; }

expect implicit-yosys  "Identifier \`\\ledd' is implicitly declared" syn $D/bad_implicit.v
expect implicit-ivl-W  "implicit definition of wire 'ledd'"         ivlw $D/bad_implicit.v
expect lvalue          "led0 is not a valid l-value"               ivl $D/bad_lvalue.v
expect assign-reg      "cannot be driven by primitives or continuous assignment" ivl $D/bad_assign_reg.v
expect localparam      "Cannot override localparam"                ivl $D/bad_localparam.v
expect port-ivl        "port \`\`startt'' is not a port of s0"     ivl $D/bad_port.v
expect port-yosys      "does not have a port named 'startt'"       syn $D/bad_port.v
expect prim            "Unknown module type: rPLL"                 ivl $D/bad_prim.v
expect index-ivl-W     "Constant bit select [8] is after vector data[7:0]" ivlw $D/bad_index.v
expect index-yosys     "Range select out of bounds"                syn $D/bad_index.v
expect concat          "has indefinite width"                      ivl $D/bad_concat.v
expect repeat         "Syntax error between internal '}' and closing '}' of repeat concatenation" ivl $D/bad_repeat.v
expect width-d        "[          5] [5]"                     sim $D/tb_width.v
expect string-cr       "код 72"                                    sim $D/bad_string.v
expect array         "Array mem needs an array index here"     ivl $D/bad_array.v
expect readmem-ivl     "Unable to open nofile.hex for reading"     sim $D/bad_readmem.v $D/tb_readmem.v
expect readmem-ivl-x   "mem[0] = xx"                               sim $D/bad_readmem.v $D/tb_readmem.v
expect readmem-yosys   "Can not open file \`nofile.hex\` for \\\$readmemh" syn $D/bad_readmem.v
expect mixsign         "w*x = -6, w*u = 506"                       sim $D/bad_mixsign.v
expect shift           ">>> 2: -250, >> 2: 16134"                  sim $D/bad_shift.v
expect satcmp        "sh > 8'd127: 1, sh > 127: 0"            sim $D/bad_satcmp.v
expect for-const       "2nd expression of procedural for-loop is not constant" syn $D/bad_for.v
expect hier            "Identifier \`\\s0.q' is implicitly declared" syn $D/bad_hier.v
expect timescale       "timescale for top inherited from another file" ivlw $D/bad_ts_tb.v $D/bad_ts_dut.v
expect func-wait      "functions cannot have event statements"  ivl $D/bad_func_wait.v
expect noinit          "clk = x"                                   sim $D/bad_noinit.v
expect neq             "!= пропустил"                              sim $D/bad_neq.v

# Синтез молча выбрасывает задержку: ни одного предупреждения
if syn $D/bad_delay.v 2>&1 | grep -q .; then echo "delay: есть сообщения"; fail=1; else echo "delay: OK (молча)"; fi
# Без $finish симуляция не кончается (timeout = код 124)
iverilog -g2005 -o "$T/n.vvp" $D/bad_nofinish.v && (cd "$T" && timeout 3 vvp -n n.vvp >/dev/null); [ $? = 124 ] && echo "nofinish: OK (висит)" || { echo "nofinish: ОШИБКА"; fail=1; }
# Кириллица в reg-строке портится
iverilog -g2005 -o "$T/c.vvp" $D/bad_cyr.v && (cd "$T" && vvp -n c.vvp) | grep -q '^\[ля\]$' && { echo "cyr: строка цела?"; fail=1; } || echo "cyr: OK (испорчена)"

rm -rf "$T"
[ $fail = 0 ] && echo "СПРАВОЧНИК ЯЗЫКА: ОШИБКИ ВОСПРОИЗВЕДЕНЫ" || { echo "СПРАВОЧНИК ЯЗЫКА: ЕСТЬ РАСХОЖДЕНИЯ"; exit 1; }
