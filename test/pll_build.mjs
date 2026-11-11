// Сборка до top.fs проекта с PLL для разных частот: gowin_pack проверяет делители rPLL
// (при недопустимых — Exception). Запуск: node test/pll_build.mjs (нужны yosys, nextpnr-himbaechel, gowin_pack).
import { pllSearch, pllVerilog, sdcPeriod } from '../docs/.vitepress/theme/calc.js'
import { execSync } from 'node:child_process'
import { mkdirSync, writeFileSync, mkdtempSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'

const targets = [[81, false], [100, false], [50, false], [125, false], [74.25, false], [371.25, false],
                 [27.648, true], [12.288, true], [4.5, false], [600, false], [148.5, false], [33.333, false]]
const root = mkdtempSync(join(tmpdir(), 'pllb-'))
let fails = 0
for (const [f, sd] of targets) {
  const c = pllSearch(27, f, { useSdiv: sd }).best
  const d = join(root, String(f)); mkdirSync(d)
  writeFileSync(join(d, 'pll.v'), pllVerilog(c))
  writeFileSync(join(d, 'top.v'), `module top (input wire clk, output wire led0, output wire led5);
    wire clko, lock;
    pll p0 (.clkin(clk), .clkout(clko), .lock(lock));
    reg [3:0] cnt = 4'd0;
    always @(posedge clko) cnt <= cnt + 1'b1;
    assign led0 = ~cnt[3];
    assign led5 = ~lock;
endmodule
`)
  writeFileSync(join(d, 'top.cst'), `IO_LOC "clk" 4;\nIO_PORT "clk" IO_TYPE=LVCMOS33;\nIO_LOC "led0" 15;\nIO_PORT "led0" IO_TYPE=LVCMOS33;\nIO_LOC "led5" 20;\nIO_PORT "led5" IO_TYPE=LVCMOS33;\n`)
  writeFileSync(join(d, 'top.sdc'), `create_clock -name clk -period 37.037 [get_ports {clk}]\ncreate_clock -name clko -period ${sdcPeriod(c.f)} [get_nets {clko}]\n`)
  try {
    execSync(`cd ${d} && yosys -q -p "read_verilog top.v pll.v; synth_gowin -top top -family gw2a -json top.json" && nextpnr-himbaechel --json top.json --write pnr.json --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27 --sdc top.sdc 2> pnr.log && gowin_pack -d GW2A-18C -o top.fs pnr.json`, { stdio: 'pipe' })
    const mf = execSync(`grep "Max frequency for clock" ${d}/pnr.log | tail -2 | grep -o "PASS at [0-9.]* MHz\\|FAIL at [0-9.]* MHz" | tr '\\n' ' '`, { encoding: 'utf8' })
    console.log(`${String(f).padStart(7)} МГц → ${c.f.toFixed(6)} (${c.IDIV_SEL}/${c.FBDIV_SEL}/${c.ODIV_SEL}${c.SDIV > 1 ? '/SDIV ' + c.SDIV : ''}, VCO ${c.vco.toFixed(1)})  top.fs OK  ${mf}`)
  } catch (e) {
    fails++
    console.log(`${f} МГц: ОШИБКА СБОРКИ\n${String(e.stderr || e.stdout).split('\n').slice(-6).join('\n')}`)
  }
}
console.log(fails ? `ОШИБОК: ${fails}` : 'PLL: все конфигурации собраны до top.fs')
process.exit(fails ? 1 : 0)
