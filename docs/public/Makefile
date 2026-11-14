# Универсальный Makefile курса FPGA (Tang Nano 20K, открытый toolchain).
#   make         собрать top.fs (синтез -> P&R -> упаковка)
#   make sim     симуляция: tb_top.v + SIM_SRC -> tb_top.vcd
#   make wave    открыть tb_top.vcd в VS Code (Surfer)
#   make prog    прошить в SRAM (до выключения питания)
#   make flash   прошить во Flash (навсегда, заводская прошивка сотрётся)
#   make report  ячейки, LUT4, ALU, DFF, BSRAM и Max frequency
#   make clean   удалить всё, что сделала сборка
# Работает с GNU Make 3.81 из macOS. Команды под целью начинаются с ТАБА.

DEVICE  = GW2AR-LV18QN88C8/I7
FAMILY  = GW2A-18C
FREQ    = 27

# --- Поменять под свой проект ---
SRC     = top.v                 # файлы схемы: top.v uart_tx.v ...
SIM_SRC = $(SRC)                # для симуляции (с PLL: top.v pll_sim.v ...)
HEX     =                       # файлы памяти: font.hex text.hex
SDC     = $(wildcard top.sdc)    # top.sdc, если он есть в папке; без такта файл не нужен

SDC_OPT = $(if $(strip $(SDC)),--sdc $(SDC),)

all: top.fs

top.json: $(SRC) $(HEX)
	yosys -q -p "read_verilog $(SRC); synth_gowin -top top -family gw2a -json top.json"

top_pnr.json: top.json top.cst $(SDC)
	nextpnr-himbaechel --json top.json --write top_pnr.json \
	  --device $(DEVICE) --vopt family=$(FAMILY) \
	  --vopt cst=top.cst --freq $(FREQ) $(SDC_OPT) 2> pnr.log || { grep ERROR pnr.log; exit 1; }
	@sed -n '/Routing complete/,$$p' pnr.log | grep "Max frequency" || echo "Max frequency: в схеме нет такта — проверять нечего"

top.fs: top_pnr.json
	gowin_pack -d $(FAMILY) -o top.fs top_pnr.json

sim: tb_top.vcd

tb_top.vcd: tb_top.v $(SIM_SRC) $(HEX)
	iverilog -g2005 -o tb.vvp tb_top.v $(SIM_SRC)
	vvp -n tb.vvp

wave: tb_top.vcd
	code tb_top.vcd

prog: top.fs
	openFPGALoader -b tangnano20k top.fs

flash: top.fs
	openFPGALoader -b tangnano20k -f top.fs

report: top.fs
	@yosys -p "read_json top.json; stat" | sed -n '/cells$$/,/^$$/p'
	@grep -E "(LUT4|ALU|DFF|BSRAM|rPLL|CLKDIV|IOLOGICO): +[0-9]+/" pnr.log
	@sed -n '/Routing complete/,$$p' pnr.log | grep "Max frequency" || echo "Max frequency: в схеме нет такта — проверять нечего"

clean:
	rm -f top.json top_pnr.json pnr.log top.fs tb.vvp tb_top.vcd

.PHONY: all sim wave prog flash report clean
.DELETE_ON_ERROR:
