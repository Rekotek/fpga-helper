# Шпаргалка: фрагменты <pre data-part="top|tb|cst"> склеиваются в проект и проверяются:
# симуляция (тест самопроверяющийся), синтез без предупреждений, сборка до top.fs.
# Запуск из корня: python3 test/cheatsheet_check.py (нужны iverilog, yosys, nextpnr-himbaechel, gowin_pack)
import html, re, subprocess, sys, tempfile, os
src = open('docs/public/cheatsheet.html', encoding='utf-8').read()
parts = {'top': [], 'tb': [], 'cst': []}
for kind, body in re.findall(r'<pre data-part="(\w+)">(.*?)</pre>', src, re.S):
    parts[kind].append(html.unescape(re.sub(r'<[^>]+>', '', body)))
d = tempfile.mkdtemp()
w = lambda n, t: open(os.path.join(d, n), 'w').write(t)
w('top.v', '\n'.join(parts['top']) + '\n')
w('tb_top.v', '\n'.join(parts['tb']) + '\n')
cst = '\n'.join(parts['cst']) + '\n'
for i in range(1, 6):   # на листе только led[0]; остальные — по справочнику, выводы 16..20
    cst += f'IO_LOC  "led[{i}]" {15 + i};\nIO_PORT "led[{i}]" IO_TYPE=LVCMOS33 DRIVE=8;\n'
w('top.cst', cst)
def run(cmd):
    r = subprocess.run(cmd, shell=True, cwd=d, capture_output=True, text=True)
    return r.returncode, r.stdout + r.stderr
fail = 0
rc, out = run('iverilog -g2005 -Wall -o t.vvp tb_top.v top.v && vvp -n t.vvp')
res = [l for l in out.splitlines() if 'ТЕСТ' in l or 'ОШИБ' in l or 'warning' in l.lower() and 'timescale' not in l]
print('симуляция:', ' | '.join(res) or out[-300:])
if rc or not any('ТЕСТ ПРОЙДЕН' in l for l in res) or any('warning' in l.lower() for l in res): fail = 1
rc, out = run('yosys -q -p "read_verilog top.v; synth_gowin -top top -family gw2a -json top.json"')
if rc or 'Warning' in out: print('синтез: ПРЕДУПРЕЖДЕНИЯ\n' + out); fail = 1
else: print('синтез: без предупреждений')
rc, out = run('yosys -p "read_json top.json; stat" | sed -n "/cells$/,/^$/p"')
print('отчёт:', ' '.join(l.split()[1] + ' ' + l.split()[0] for l in out.splitlines()[1:] if l.strip()))
rc, out = run('nextpnr-himbaechel --json top.json --write pnr.json --device GW2AR-LV18QN88C8/I7 '
              '--vopt family=GW2A-18C --vopt cst=top.cst --freq 27 && gowin_pack -d GW2A-18C -o top.fs pnr.json')
m = re.findall(r"Max frequency for clock '[^']+': ([0-9.]+) MHz \((PASS|FAIL)", out)
print('сборка:', 'top.fs OK' if rc == 0 and os.path.exists(os.path.join(d, 'top.fs')) else 'ОШИБКА', m[-1] if m else '')
if rc or not m or m[-1][1] != 'PASS': fail = 1
# Печать: ровно одна страница A4, ни один блок кода не обрезан
pdf = os.path.join(d, 'sheet.pdf')
subprocess.run(['google-chrome', '--headless=new', '--no-sandbox', '--disable-gpu', '--no-pdf-header-footer',
                '--print-to-pdf=' + pdf, 'file://' + os.path.abspath('docs/public/cheatsheet.html')], capture_output=True)
pages = len(re.findall(rb'/Type\s*/Page[^s]', open(pdf, 'rb').read())) if os.path.exists(pdf) else 0
print('PDF: страниц', pages)
if pages != 1: fail = 1
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b = p.chromium.launch(executable_path='/usr/bin/google-chrome')
    pg = b.new_page(viewport={'width': 733, 'height': 1050})   # A4 минус поля 8 мм: 194 мм
    pg.goto('file://' + os.path.abspath('docs/public/cheatsheet.html'))
    pg.emulate_media(media='print')
    cut = pg.evaluate("[...document.querySelectorAll('pre')].filter(e => e.scrollWidth > e.clientWidth + 1).map(e => e.textContent.split('\\n')[0])")
    b.close()
print('обрезанных блоков кода:', len(cut), cut)
if cut: fail = 1
print('ШПАРГАЛКА: ВСЁ СХОДИТСЯ' if not fail else 'ШПАРГАЛКА: ЕСТЬ РАСХОЖДЕНИЯ')
sys.exit(fail)
