#!/bin/sh
# После test/ui_test.py: (1) pll.v, скопированный со страницы калькулятора, собирается до top.fs;
# (2) строки INIT LUT-конструктора совпадают с тем, что выдаёт yosys для тех же функций.
set -e
T=$(mktemp -d)
cp test/ui_pll.v $T/pll.v
cat > $T/top.v <<'V'
module top (input wire clk, output wire led0);
    wire clko, lock;
    pll p0 (.clkin(clk), .clkout(clko), .lock(lock));
    reg [3:0] c = 4'd0;
    always @(posedge clko) c <= c + 1'b1;
    assign led0 = ~(c[3] & lock);
endmodule
V
printf 'IO_LOC "clk" 4;\nIO_PORT "clk" IO_TYPE=LVCMOS33;\nIO_LOC "led0" 15;\nIO_PORT "led0" IO_TYPE=LVCMOS33;\n' > $T/top.cst
(cd $T && yosys -q -p "read_verilog top.v pll.v; synth_gowin -top top -family gw2a -json top.json" \
  && nextpnr-himbaechel --json top.json --write p.json --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27 2>pnr.log \
  && gowin_pack -d GW2A-18C -o top.fs p.json && echo "pll.v со страницы: top.fs OK ($(grep -o 'FBDIV_SEL *([0-9]*)' pll.v))")

lut() { # имя, выражение, ожидаемый INIT
  printf 'module top(input wire a, input wire b, input wire c, input wire d, output wire y);\n  assign y = %s;\nendmodule\n' "$2" > $T/l.v
  got=$(cd $T && yosys -q -p "read_verilog l.v; synth_gowin -top top -family gw2a -json l.json" && yosys -p "read_json l.json; dump t:LUT*" | grep -o "INIT [0-9]*'[01]*" | head -1 | sed "s/INIT [0-9]*'//")
  [ "$got" = "$3" ] && echo "LUT $1: yosys INIT $got = конструктор" || { echo "LUT $1: ОШИБКА yosys $got, конструктор $3"; exit 1; }
}
lut and2 "a & b" "$(python3 -c "import json;print(json.load(open('test/ui_lut.json'))['and2'])")"
lut two4 "(a&b&~c&~d)|(a&~b&c&~d)|(a&~b&~c&d)|(~a&b&c&~d)|(~a&b&~c&d)|(~a&~b&c&d)" "$(python3 -c "import json;print(json.load(open('test/ui_lut.json'))['two4'])")"
lut lock "a & ~b & c & ~d" "$(python3 -c "import json;print(json.load(open('test/ui_lut.json'))['lock'])")"
rm -rf $T
