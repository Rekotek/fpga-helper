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

# --- Запись кода, generate, директивы, системные задачи, железо (2026-11-17) ---
synm () { yosys -q -p "read_verilog $*; synth_gowin -top top -family gw2a"; }
S=docs/snippets/ref
expect comment         "bad_comment.v:2: error: Possible nested comment." ivl $D/bad_comment.v
expect cyr-name        "bad_cyr_name.v:2: syntax error"             ivl $D/bad_cyr_name.v
expect cyr-name-2      "I give up."                                 ivl $D/bad_cyr_name.v
expect genvar          "genvar is missing for generate \"loop\" variable 'i'." ivl $D/bad_genvar.v
expect genvar-yosys    "is not a genvar!"                           syn $D/bad_genvar.v
expect genport         "bad_genport.v:5: warning: Port 2 (d) of sync2 expects 1 bits, got 4." ivl $D/bad_genport.v $S/sync2.v
expect genport-yosys   "Warning: Resizing cell port top.g_sync[3].s0.d from 4 bits to 1 bits." synm $D/bad_genport.v $S/sync2.v
expect order-yosys     "Warning: multiple conflicting drivers for top.\\btn [0]" synm $D/bad_order.v $S/sync2.v
expect define          "bad_define.v:2: error: Unable to bind parameter \`WIDTH' in \`top'" ivl $D/bad_define.v
expect define-semi     "bad_define2.v:2: syntax error"              ivl $D/bad_define2.v
expect define-semi-y   "syntax error, unexpected ';'"               syn $D/bad_define2.v
expect undef           "bad_undef.v:2: warning: macro WIDTHH undefined (and assumed null) at this point." ivl $D/bad_undef.v
expect undef-yosys     "undefined macro \`WIDTHH."                  syn $D/bad_undef.v
expect include         "bad_include.v:2: Include file board.vh not found" ivl $D/bad_include.v
expect include-yosys   "Can't open include file \`board.vh'!"       syn $D/bad_include.v
expect nettype         "bad_nettype.v:3: error: Net ledd is not defined in this context." ivl $D/bad_nettype.v
expect nettype-yosys   "is implicitly declared and \`default_nettype is set to none." syn $D/bad_nettype.v
expect fmt             "bad_fmt.v:2: missing argument for \$display<%d>." sim $D/bad_fmt.v
expect fmt-out         "a=          5 b=<%d>"                        sim $D/bad_fmt.v
expect partsel         "Part select expressions must be constant."  ivl $D/bad_partsel.v
expect partsel-k       "A reference to a wire or reg (\`k') is not allowed in a constant expression." ivl $D/bad_partsel.v
expect partsel-w       "Indexed part widths must be constant and greater than zero." ivl $D/bad_partsel_w.v
expect range           "part select d[3:0] is out of order."        ivl $D/bad_range.v
expect async           "bad_async.v:2: ERROR:Found non-synthesizable event list!" syn $D/bad_async.v
expect while           "ERROR:While loops are only allowed in constant functions!" syn $D/bad_while.v
expect wait-syn        "ERROR:Can't resolve task name \`\\wait'."   syn $D/bad_wait.v
expect module-missing  "ERROR: Module \`\\FOOBAR' referenced in module \`\\top' in cell \`\\u0' is not part of the design." syn $D/bad_module.v
expect readmem-yosys-2 "ERROR:Can not open file \`nofile.hex\` for \\\$readmemh." syn $D/bad_readmem.v

# Синтез молча выбрасывает задержку: ни одного предупреждения
if syn $D/bad_delay.v 2>&1 | grep -q .; then echo "delay: есть сообщения"; fail=1; else echo "delay: OK (молча)"; fi
# Без $finish симуляция не кончается (timeout = код 124)
iverilog -g2005 -o "$T/n.vvp" $D/bad_nofinish.v && (cd "$T" && timeout 3 vvp -n n.vvp >/dev/null); [ $? = 124 ] && echo "nofinish: OK (висит)" || { echo "nofinish: ОШИБКА"; fail=1; }
# Кириллица в reg-строке портится
iverilog -g2005 -o "$T/c.vvp" $D/bad_cyr.v && (cd "$T" && vvp -n c.vvp) | grep -q '^\[ля\]$' && { echo "cyr: строка цела?"; fail=1; } || echo "cyr: OK (испорчена)"

rm -rf "$T"
[ $fail = 0 ] && echo "СПРАВОЧНИК ЯЗЫКА: ОШИБКИ ВОСПРОИЗВЕДЕНЫ" || { echo "СПРАВОЧНИК ЯЗЫКА: ЕСТЬ РАСХОЖДЕНИЯ"; exit 1; }
