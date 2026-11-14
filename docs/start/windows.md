# Установка на Windows 11

Для ПК с 64-битной Windows 11. После установки переходите к [первому проекту](/start/first-project): команды курса (`make sim`, `make`, `make prog`) будут работать так же, как на Mac.

::: warning Эта инструкция ещё не проверена в классе
Путь собран по документации OSS CAD Suite, Sipeed и openFPGALoader. Пункты, которые надо подтвердить на настоящем компьютере, помечены ⚠️. Если что-то выглядит иначе — сообщите преподавателю.
:::

::: info Коротко
1. Git for Windows (терминал **Git Bash**), `make`, VS Code, PuTTY — одной командой через `winget`.
2. OSS CAD Suite: распаковать в `C:\oss-cad-suite` и добавить в PATH для Git Bash.
3. Драйвер WinUSB для прошивки через openFPGALoader (Zadig).
4. Gowin EDA Education — по желанию; в ней же Gowin Programmer.
:::

## Почему Git Bash

Makefile курса написан для командной оболочки Unix (`sh`): в нём `sed`, `grep`, `rm`. В обычной командной строке Windows (CMD, PowerShell) этих команд нет. **Git Bash** ставится вместе с Git и даёт ту же оболочку, что на Mac. Поэтому на Windows все команды курса вводим в **Git Bash**.

::: details А WSL?
Авторы OSS CAD Suite советуют для Windows WSL — Linux внутри Windows. Это тоже рабочий путь, но тогда плату по USB нужно отдельно «пробрасывать» в WSL (программа usbipd-win). Для начала проще путь ниже.
:::

## 1. Программы через winget

`winget` — встроенный в Windows 11 установщик программ. Нажмите <kbd>Win</kbd>, напечатайте `Терминал` (Windows Terminal) → откройте. Выполните команды по одной; на вопрос о соглашениях ответьте `Y`:

```powershell
winget install --id Git.Git -e
winget install --id ezwinports.make -e
winget install --id Microsoft.VisualStudioCode -e
winget install --id PuTTY.PuTTY -e
```

| Пакет | Что это |
| --- | --- |
| `Git.Git` | Git и терминал **Git Bash** |
| `ezwinports.make` | GNU Make для Windows |
| `Microsoft.VisualStudioCode` | редактор VS Code |
| `PuTTY.PuTTY` | терминал UART |

После установки **закройте все окна терминала** — новые программы появятся только в новых окнах.

## 2. OSS CAD Suite

### Скачать

[Страница выпусков OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases/latest) → **Assets** → файл `oss-cad-suite-windows-x64-ГГГГММДД.exe`.

### Распаковать в `C:\`

1. Запустите скачанный `.exe`. Это самораспаковывающийся архив.
2. Если Windows пишет «Система Windows защитила ваш компьютер» → **Подробнее** → **Выполнить в любом случае**.
3. Папка распаковки: `C:\` — получится `C:\oss-cad-suite`. В пути **не должно быть пробелов и русских букв**.
4. ✅ В Проводнике есть папка `C:\oss-cad-suite\bin`.

### Добавить в PATH для Git Bash

Нажмите <kbd>Win</kbd> → `Git Bash` → откройте. Выполните **один раз**:

```sh
echo 'export PATH="/c/oss-cad-suite/bin:/c/oss-cad-suite/lib:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

::: tip Пути в Git Bash
`C:\oss-cad-suite` в Git Bash пишется как `/c/oss-cad-suite`, а косые черты — прямые `/`.
:::

### Проверить

В Git Bash:

```sh
make --version
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
iverilog -V 2>&1 | head -1
which gowin_pack
```

✅ Каждая команда отвечает версией или путём. ⚠️ Проверить, что `gowin_pack` и `iverilog` находятся этим способом.

::: details Если что-то не находится
У OSS CAD Suite есть свой скрипт окружения для командной строки Windows: `C:\oss-cad-suite\start.bat` открывает окно CMD, где все инструменты уже доступны. Проверьте в нём `yosys -V` и `where gowin_pack`. Если там работает, а в Git Bash нет — значит, в PATH не хватает папки; посмотрите, какие папки добавляет `C:\oss-cad-suite\environment.bat`, и добавьте их в строку `export PATH=…` в `~/.bashrc`.
:::

## 3. VS Code

В Git Bash:

```sh
code --install-extension mshr-h.veriloghdl
code --install-extension surfer-project.surfer
```

Сделать Git Bash терминалом VS Code по умолчанию: <kbd>Ctrl</kbd> <kbd>⇧</kbd> <kbd>P</kbd> → `Terminal: Select Default Profile` → **Git Bash**. Тогда <kbd>Ctrl</kbd> <kbd>⇧</kbd> <kbd>B</kbd> и `make` в терминале VS Code работают как на Mac.

## 4. Подключить плату

Подключите плату кабелем USB-C **напрямую**. Windows 11 ставит драйвер сама: в **Диспетчере устройств** (<kbd>Win</kbd> → `Диспетчер устройств`) появляются:

- в разделе **Порты (COM и LPT)** — хотя бы один `USB Serial Port (COMx)`: это UART;
- устройство(а) отладчика `JTAG Debugger` (⚠️ проверить точное имя и раздел).

Запишите номер COM-порта.

### Заводская консоль через PuTTY

1. Запустите PuTTY. **Connection type: Serial**, **Serial line**: `COM5` (ваш номер), **Speed**: `115200` → **Open**.
2. Нажмите Enter пару раз, введите `leds 0` → ✅ горят все светодиоды, `leds 63` → все погашены (светодиоды горят по нулю).
3. Если портов несколько и консоль молчит — попробуйте другой COM.

Перед прошивкой окно PuTTY **закрывайте**: пока порт открыт, прошить плату нельзя.

## 5. Драйвер для openFPGALoader (Zadig)

Стандартный драйвер Windows не подходит openFPGALoader. Для прошивки командой `make prog` у отладчика нужно заменить драйвер **только у интерфейса 0** (JTAG) на **WinUSB**. Интерфейс 1 — это UART, его не трогаем.

1. Скачайте Zadig: [zadig.akeo.ie](https://zadig.akeo.ie/) и запустите.
2. Меню **Options → List All Devices**.
3. В списке выберите **JTAG Debugger (Interface 0)**.
4. Справа от зелёной стрелки должен быть **WinUSB** (если нет — выберите стрелками).
5. **Replace Driver** (или **Install Driver**) → ждать 1–2 минуты.
6. Проверка в Git Bash:

```sh
openFPGALoader --scan-usb
openFPGALoader -b tangnano20k --detect
```

✅ В ответе `--detect` есть `manufacturer Gowin` и `GW2A(R)-18`.

::: warning Zadig и Gowin Programmer
Gowin Programmer работает со стандартным драйвером FTDI. После замены драйвера он может перестать видеть плату (⚠️ проверить). Вернуть стандартный драйвер: Диспетчер устройств → устройство интерфейса 0 → **Удалить устройство** с галочкой «Удалить драйвер» → переподключить плату.
:::

::: details Без Zadig: прошивка через Gowin Programmer
Если менять драйвер не хочется, прошивайте Gowin Programmer (ставится вместе с Gowin EDA, шаг 6): **Access Mode → SRAM Program**, файл `top.fs` из папки проекта → **Program/Configure**. Собирать при этом можно открытыми инструментами (`make`).
:::

## 6. Gowin EDA Education (по желанию)

1. Зарегистрируйтесь на [gowinsemi.com](https://www.gowinsemi.com/en/) и войдите.
2. **Support → Download** → вкладка **Software for Windows**.
3. Скачайте сборку со словом **Education** в названии (в курсе используется V1.9.11.03 Education). ❌ Версии без «Education» требуют лицензию.
4. Установите, **отметив все компоненты** — среди них Gowin Programmer.
5. Проверка: **File → New → FPGA Design Project**, фильтры Series **GW2AR**, Package **QN88**, Speed **C8/I7**, Device Version **C** → ✅ есть **GW2AR-LV18QN88C8/I7**.

## Проверка «всё готово»

В **новом** окне Git Bash:

- [ ] `make --version`, `yosys -V`, `nextpnr-himbaechel --version` отвечают версией;
- [ ] `openFPGALoader -b tangnano20k --detect` видит GW2A-18 (после Zadig);
- [ ] `code .` открывает VS Code, терминал в нём — Git Bash;
- [ ] PuTTY на 115200 показывает заводскую консоль.

Дальше — [первый проект](/start/first-project).

## Если не работает

| Что видно | Причина | Что делать |
| --- | --- | --- |
| `bash: make: command not found` | окно Git Bash открыто до установки | закрыть все окна, открыть Git Bash заново |
| `bash: yosys: command not found` | нет строки PATH в `~/.bashrc` или папка не `C:\oss-cad-suite` | шаг «Добавить в PATH»; `ls /c/oss-cad-suite/bin` |
| `make: *** missing separator` | Makefile с пробелами вместо табов | скачать Makefile со страницы [Makefile](/tools/makefile) |
| `make` пишет, что нет `sed` или `grep` | `make` запущен в CMD или PowerShell | запускать в Git Bash |
| `--scan-usb` не видит отладчик / `JTAG init failed` | не заменён драйвер интерфейса 0, хаб | Zadig, подключение напрямую |
| Gowin Programmer не видит плату | после Zadig у интерфейса 0 драйвер WinUSB | вернуть драйвер (см. выше) |
| PuTTY: «Unable to open connection to COMx» | порт занят или не тот номер | закрыть другие терминалы, проверить номер в Диспетчере устройств |

## Источники

- [OSS CAD Suite: установка](https://github.com/YosysHQ/oss-cad-suite-build/blob/main/README.md)
- [Sipeed: первое включение Tang Nano 20K](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/example/unbox.html)
- [Lushay Labs: Zadig и интерфейс 0](https://learn.lushaylabs.com/getting-setup-with-the-tang-nano-9k/)
- [openFPGALoader: решение проблем](https://trabucayre.github.io/openFPGALoader/guide/troubleshooting.html)
