# Горячие клавиши

Клавиши для macOS. На Windows и Linux вместо <kbd>⌘</kbd> обычно <kbd>Ctrl</kbd>, вместо <kbd>⌥</kbd> — <kbd>Alt</kbd>.

## VS Code

### Самое нужное

| Клавиши | Что делает |
| --- | --- |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>B</kbd> | Сборка (задача по умолчанию: `make`) |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>P</kbd> | Палитра команд: любая команда по имени |
| <kbd>⌘</kbd> <kbd>P</kbd> | Быстро открыть файл по имени |
| <kbd>⌃</kbd> <kbd>`</kbd> | Показать/спрятать терминал |
| <kbd>⌘</kbd> <kbd>S</kbd> | Сохранить |
| <kbd>⌘</kbd> <kbd>B</kbd> | Показать/спрятать боковую панель |

### Редактирование

| Клавиши | Что делает |
| --- | --- |
| <kbd>⌘</kbd> <kbd>/</kbd> | Закомментировать / раскомментировать строку |
| <kbd>⌥</kbd> <kbd>↑</kbd> / <kbd>↓</kbd> | Переместить строку вверх/вниз |
| <kbd>⇧</kbd> <kbd>⌥</kbd> <kbd>↓</kbd> | Скопировать строку вниз |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>K</kbd> | Удалить строку |
| <kbd>⌘</kbd> <kbd>D</kbd> | Выделить следующее такое же слово (переименовать несколько сразу) |
| <kbd>⌥</kbd> + клик | Ещё один курсор |
| <kbd>⌥</kbd> <kbd>⇧</kbd> + перетаскивание | Выделить столбец (удобно для выравненного кода) |
| <kbd>⌘</kbd> <kbd>]</kbd> / <kbd>[</kbd> | Сдвинуть строку вправо/влево |
| <kbd>⌘</kbd> <kbd>Z</kbd> / <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>Z</kbd> | Отменить / вернуть |

### Поиск

| Клавиши | Что делает |
| --- | --- |
| <kbd>⌘</kbd> <kbd>F</kbd> | Найти в файле |
| <kbd>⌥</kbd> <kbd>⌘</kbd> <kbd>F</kbd> | Найти и заменить |
| <kbd>⌘</kbd> <kbd>⇧</kbd> <kbd>F</kbd> | Найти во всех файлах папки |
| <kbd>⌃</kbd> <kbd>G</kbd> | Перейти к строке (номер из сообщения `top.v:44`) |
| <kbd>⌘</kbd> + клик по `top.v:44` в терминале | Открыть файл на этой строке |

::: tip Makefile и табы
Справа внизу в строке состояния видно `Spaces: 4` или `Tab Size: 4`. В `Makefile` должно быть `Tab Size`. Щелчок по надписи переключает режим.
:::

## Surfer (временные диаграммы)

Клавиши Surfer по умолчанию ([документация Surfer](https://docs.surfer-project.org/book/configuration/config/index.html)):

| Клавиша | Что делает |
| --- | --- |
| <kbd>Space</kbd> | Строка команд (например, `zoom_fit`) |
| <kbd>⇧</kbd> <kbd>F</kbd> | Показать всю симуляцию |
| <kbd>+</kbd> / <kbd>-</kbd> | Приблизить / отдалить |
| <kbd>⇧</kbd> <kbd>Z</kbd> | Приблизить к курсору |
| <kbd>S</kbd> / <kbd>E</kbd> | В начало / в конец времени |
| <kbd>⌘</kbd> <kbd>G</kbd> | Перейти к моменту времени |
| <kbd>M</kbd> | Поставить маркер |
| <kbd>V</kbd> | Фильтр по имени сигнала |
| <kbd>R</kbd> | Перезагрузить файл (после нового `make sim`) |
| <kbd>B</kbd> | Показать/спрятать боковую панель |
| <kbd>F2</kbd> | Переименовать сигнал на диаграмме |
| <kbd>D</kbd> | Добавить разделитель |
| <kbd>Delete</kbd> или <kbd>X</kbd> | Убрать выделенный сигнал |
| <kbd>U</kbd> или <kbd>⌘</kbd> <kbd>Z</kbd> | Отменить |

::: info Surfer внутри VS Code
`make wave` открывает Surfer как расширение VS Code. Внутри VS Code часть клавиш может перехватывать сам редактор. Если клавиша не сработала, щёлкните по диаграмме или используйте <kbd>Space</kbd> и команду.
:::

Формат шины (двоичный, hex, со знаком, аналоговый вид) меняется через контекстное меню сигнала: правый щелчок по имени.

## Терминалы UART

| Программа | Выход | Справка |
| --- | --- | --- |
| picocom | <kbd>⌃</kbd> <kbd>A</kbd>, затем <kbd>⌃</kbd> <kbd>X</kbd> | <kbd>⌃</kbd> <kbd>A</kbd>, затем <kbd>⌃</kbd> <kbd>H</kbd> |
| screen | <kbd>⌃</kbd> <kbd>A</kbd>, затем <kbd>K</kbd>, затем <kbd>Y</kbd> | <kbd>⌃</kbd> <kbd>A</kbd>, затем <kbd>?</kbd> |

Консоль BL616 из режима UART: <kbd>⌃</kbd> <kbd>X</kbd>, <kbd>⌃</kbd> <kbd>C</kbd>, <kbd>Enter</kbd>.

## Терминал macOS

| Клавиши | Что делает |
| --- | --- |
| <kbd>↑</kbd> | Предыдущая команда |
| <kbd>⌃</kbd> <kbd>R</kbd> | Поиск по истории команд |
| <kbd>Tab</kbd> | Дописать имя файла или папки |
| <kbd>⌃</kbd> <kbd>C</kbd> | Прервать программу |
| <kbd>⌃</kbd> <kbd>L</kbd> | Очистить экран |
| <kbd>⌘</kbd> <kbd>T</kbd> | Новая вкладка |

## Gowin EDA

Порядок работы в IDE: **Synthesize → Place & Route → Programmer** (кнопки на панели инструментов или вкладка Process).

| Действие | Где |
| --- | --- |
| Новый проект | File → New → FPGA Design Project |
| Устройство | Series GW2AR, Package QN88, Speed C8/I7, Device Version C → GW2AR-LV18QN88C8/I7 |
| IP-ядра (rPLL, CLKDIV, FIFO, SDRAM) | IP Core Generator |
| Выводы двойного назначения | Project → Configuration → Place & Route → Dual-Purpose Pin |
| Прошивка | Programmer: Access Mode **SRAM Program** (временно) или **External Flash Mode** (навсегда) |

::: warning Ещё не проверено на Mac
Названия пунктов меню взяты из документации Gowin и Sipeed. В версии V1.9.11.03 Education для macOS они могут немного отличаться.
:::

Если Programmer висит на 0 %, выберите другой интерфейс кабеля (/0 ↔ /1) и закройте терминал UART.
