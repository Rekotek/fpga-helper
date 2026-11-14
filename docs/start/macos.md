# Установка на macOS 27.2

Для Mac с чипом Apple (M1 и новее). Всё займёт около часа, большая часть — загрузки. После установки переходите к [первому проекту](/start/first-project).

::: info Коротко
1. Терминал, Command Line Tools (`make`, `git`), Homebrew.
2. OSS CAD Suite: распаковать в `~/Applications/oss-cad-suite`, снять карантин, добавить в PATH.
3. VS Code с расширениями Verilog и Surfer.
4. picocom — терминал UART.
5. Gowin EDA Education — по желанию, для IP-блоков.
:::

## 1. Подготовка Mac

### Проверить систему

Яблоко → **Об этом Mac**. ✅ «Чип: Apple M…», macOS 27.x. ❌ «Процессор Intel» — эта инструкция не подойдёт.

### Терминал

<kbd>⌘</kbd> <kbd>Пробел</kbd> → `Терминал` → <kbd>Return</kbd>. Проверка:

```sh
uname -m
```

✅ `arm64`. ❌ `x86_64` — Терминал запущен через Rosetta: Finder → Программы → Утилиты → Терминал → <kbd>⌘</kbd> <kbd>I</kbd> → снять галочку «Открывать с помощью Rosetta».

::: tip Правила Терминала
- Пароль при вводе **не виден** — ни точек, ни звёздочек. Наберите вслепую и нажмите Return.
- Команда закончилась, когда снова появился знак `%`.
- Остановить команду — <kbd>⌃</kbd> <kbd>C</kbd>. Предыдущая команда — <kbd>↑</kbd>.
:::

### Command Line Tools

Базовые программы разработчика: `make`, `git`, компилятор. Сам Xcode не нужен.

```sh
xcode-select --install
```

В окне нажмите **Установить** → **Согласен**, ждать 5–15 минут. Если написано `already installed` — уже стоит. Проверка:

```sh
make --version
```

✅ `GNU Make 3.81` (или новее).

### Homebrew

«Магазин программ для Терминала».

```sh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

В конце будет раздел **Next steps** с двумя-тремя командами — **выполните их**. Обычно это:

```sh
echo >> ~/.zprofile
echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
eval "$(/opt/homebrew/bin/brew shellenv)"
```

Проверка: `brew --version` → ✅ `Homebrew 4.…`. ❌ `command not found: brew` — не выполнены команды Next steps.

## 2. OSS CAD Suite

Один архив со всеми открытыми инструментами курса.

### Скачать

[Страница выпусков OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build/releases/latest) → раздел **Assets** → файл `oss-cad-suite-darwin-arm64-ГГГГММДД.tgz`.

❌ Не берите `darwin-x64` (для Intel) и `linux-…`.

### Распаковать в «Программы»

Ставим в `~/Applications` — папку программ пользователя, чтобы не засорять домашнюю папку. Путь без пробелов, это важно для Makefile.

```sh
mkdir -p ~/Applications
cd ~/Downloads
ls -d oss-cad-suite*
```

- Напечатан файл `.tgz` → распакуйте (1–3 минуты, без сообщений):

  ```sh
  tar -xzf oss-cad-suite-darwin-arm64-*.tgz -C ~/Applications
  ```

- Напечатан файл `.tar` без `.gz` (Safari снял сжатие, но не распаковал) → распакуйте без ключа `z`:

  ```sh
  tar -xf oss-cad-suite-darwin-arm64-*.tar -C ~/Applications
  ```

- Напечатана папка `oss-cad-suite` (Safari распаковал сам) → перенесите:

  ```sh
  mv ~/Downloads/oss-cad-suite ~/Applications/
  ```

- Напечатано `….download` → загрузка ещё идёт, дождитесь конца.

❌ `zsh: no matches found` — в папке нет файла с таким именем. Ещё раз `ls -d oss-cad-suite*` и выберите строку выше по тому, что напечатано.

Проверка: `ls ~/Applications/oss-cad-suite/bin | head` → ✅ список программ (`aigand`, `aigbmc`, …). Архив в загрузках после этого можно удалить (около 2 ГБ).

### Снять карантин

macOS помечает скачанные файлы «карантином», и сотни программ набора будут спотыкаться о запрет. Снимаем со всей папки:

```sh
xattr -dr com.apple.quarantine ~/Applications/oss-cad-suite
```

✅ Команда ничего не пишет — это успех.

### Добавить в PATH

PATH — список папок, где Терминал ищет программы. Выполнить **один раз**:

```sh
echo 'export PATH="$HOME/Applications/oss-cad-suite/bin:$PATH"' >> ~/.zshrc
source ~/.zshrc
```

### Проверить

```sh
which yosys
yosys -V
nextpnr-himbaechel --version
openFPGALoader --Version
iverilog -V 2>&1 | head -1
which gowin_pack
```

✅ `which` показывает путь внутри `~/Applications/oss-cad-suite/bin`, остальные команды — номера версий. Первый запуск может длиться несколько секунд.

Так выглядел ответ на настоящем Mac (macOS 27, ноябрь 2026); у вас версии могут быть новее:

```text
/Users/имя/Applications/oss-cad-suite/bin/yosys
Yosys 0.71+34 (git sha1 e419c4eef, Release, …)
"nextpnr-himbaechel" -- Next Generation Place and Route (Version nextpnr-0.11.1-92-g5e2718b6)
openFPGALoader v1.2.0
Icarus Verilog version 14.0 (devel) (s20260301-…)
```

Проверить, что строка PATH одна и путь верный: `grep oss-cad-suite ~/.zshrc`.

❌ `command not found` — закройте Терминал полностью (<kbd>⌘</kbd> <kbd>Q</kbd>) и откройте снова. ❌ «Не удалось проверить разработчика» или `killed` — повторите снятие карантина.

## 3. VS Code

```sh
brew install --cask visual-studio-code
code --install-extension mshr-h.veriloghdl
code --install-extension surfer-project.surfer
```

✅ `code --version` печатает номер, а установка расширения заканчивается строкой `Extension '…' was successfully installed`. Строка `DeprecationWarning: url.parse()` — не ошибка: это внутреннее предупреждение самого VS Code, его можно не замечать.

❌ VS Code стоял раньше, а `code: command not found` — откройте VS Code, <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>P</kbd> → `Shell Command: Install 'code' command in PATH`.

| Расширение | Зачем |
| --- | --- |
| `mshr-h.veriloghdl` | подсветка Verilog и проверка ошибок через iverilog |
| `surfer-project.surfer` | временные диаграммы симуляции (`make wave`) |

::: warning Открывайте VS Code из Терминала
Если VS Code был запущен до настройки PATH, он не найдёт `yosys`. Закройте его (<kbd>⌘</kbd> <kbd>Q</kbd>) и откройте из папки проекта командой `code .`
:::

## 4. picocom — терминал UART

```sh
brew install picocom
```

Проверка: `picocom --help | head -1` → ✅ `picocom v…`.

## 5. Подключить плату

1. Подключите плату кабелем USB-C **напрямую** к Mac. ✅ На плате загорелись светодиоды — это заводская прошивка.
2. На MacBook появится вопрос «Разрешить подключение аксессуара?» → **Разрешить**. ❌ Нажали «Не разрешать» — вытащите и снова вставьте кабель.
3. Проверка:

```sh
openFPGALoader --scan-usb
openFPGALoader -b tangnano20k --detect
ls /dev/cu.usbserial-*
```

✅ В `--scan-usb` есть устройство, в `--detect` — `manufacturer Gowin` и `GW2A(R)-18`, а `ls` показывает одно или два имени `/dev/cu.usbserial-…`. Драйвер на macOS не нужен — проверено на macOS 27: плата видна как `SIPEED USB Debugger`, `--detect` показывает `GW2A(R)-18(C)`, портов два. Первый `--scan-usb` может идти больше минуты, пока macOS ждёт ответа в окне «Разрешить подключение аксессуара».

❌ Таблица пустая — другой кабель, другой порт, «Разрешить» в диалоге. Не помогло — обновить прошивку отладчика BL616 ([инструкция Sipeed](https://wiki.sipeed.com/hardware/en/tang/common-doc/update_debugger.html)).

### Заводская консоль

```sh
picocom -b 115200 /dev/cu.usbserial-XXXX
```

Вместо `XXXX` — ваше имя; если имён два, начните со второго. Нажмите Return пару раз и попробуйте:

| Команда | Что видно |
| --- | --- |
| `leds 0` | горят все шесть светодиодов |
| `leds 63` | все погашены |
| `leds 1` | погас только LED0 — ближний к кнопкам, у края платы |
| `leds 32` | погас только LED5 — ближний к центру |

Бит, равный 1, **гасит** светодиод: светодиоды платы горят по нулю, и заводская прошивка пишет число прямо в выводы. Тот же ноль увидите в каждом уроке: `assign led = ~…`. Выход: <kbd>⌃</kbd> <kbd>A</kbd>, затем <kbd>⌃</kbd> <kbd>X</kbd>.

## 6. Gowin EDA Education (по желанию)

Нужна для IP-блоков (rPLL, SDRAM), анализатора GAO и отчётов. Уроки 0–15 проходятся без неё.

1. Зарегистрируйтесь на [gowinsemi.com](https://www.gowinsemi.com/en/) и войдите.
2. **Support → Download**. Сборки для macOS — на вкладке **Software for Linux**.
3. Скачайте **Gowin V1.9.11.03 Education (macOS)**. ❌ Не берите версии без слова **Education** (например, V1.9.12.04 или «TUV Certified»): это Standard, она требует лицензию.
4. Откройте `.dmg` и перетащите Gowin в «Программы».
5. Первый запуск блокируется (приложение не подписано). Нажмите **Готово**, затем Системные настройки → **Конфиденциальность и безопасность** → внизу **Всё равно открыть** → пароль.
6. Проверка: **File → New → FPGA Design Project**, фильтры Series **GW2AR**, Package **QN88**, Speed **C8/I7**, Device Version **C** → ✅ в списке есть **GW2AR-LV18QN88C8/I7**.

::: warning Rosetta
⚠️ Не проверено, собрана ли macOS-версия Gowin для чипа Apple. Если при запуске macOS просит поставить Rosetta — поставьте: `softwareupdate --install-rosetta --agree-to-license`. macOS 27 — последняя версия с полной поддержкой Rosetta, поэтому основной путь курса — открытые инструменты.
:::

## Проверка «всё готово»

Откройте **новое** окно Терминала и проверьте:

- [ ] `make --version`, `yosys -V`, `nextpnr-himbaechel --version` отвечают версией;
- [ ] `openFPGALoader -b tangnano20k --detect` видит GW2A-18;
- [ ] `code .` открывает VS Code;
- [ ] picocom показывает заводскую консоль, `leds` меняет светодиоды.

Дальше — [первый проект](/start/first-project).

## Если не работает

| Что видно | Причина | Что делать |
| --- | --- | --- |
| `command not found: yosys` | не прописан PATH или папка не в `~/Applications/oss-cad-suite` | шаг «Добавить в PATH»; `ls ~/Applications/oss-cad-suite/bin`; `grep oss-cad-suite ~/.zshrc` |
| `command not found: brew` | не выполнены Next steps | команды из раздела Homebrew |
| «Не удалось проверить разработчика», `killed` | карантин | `xattr -dr com.apple.quarantine ~/Applications/oss-cad-suite` |
| Gowin требует лицензию | скачана Standard | скачать Education |
| Плата светится, `--scan-usb` пустой | кабель без данных, хаб, «Не разрешать» | другой кабель напрямую, «Разрешить» |
| Прошивка висит | открыт picocom или Gowin Programmer | закрыть их, переподключить кабель |
| В picocom мусор или тишина | не тот порт, скорость, старая прошивка BL616 | второй порт, `-b 115200`, обновить BL616 |
