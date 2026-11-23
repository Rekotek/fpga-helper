import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'ru-RU',
  title: 'FPGA под рукой',
  description: 'Справочник по Verilog и плате Sipeed Tang Nano 20K для учеников курса',
  cleanUrls: true,
  lastUpdated: true,
  srcExclude: ['snippets/**'],
  head: [
    ['link', { rel: 'icon', href: '/favicon.ico', sizes: '32x32' }],
    ['link', { rel: 'icon', href: '/favicon.svg', type: 'image/svg+xml' }],
    ['link', { rel: 'apple-touch-icon', href: '/apple-touch-icon.png' }],
  ],
  markdown: {
    lineNumbers: false,
    theme: { light: 'github-light', dark: 'github-dark' },
  },
  themeConfig: {
    logo: '/logo.svg',
    nav: [
      { text: 'Начало', link: '/start/', activeMatch: '^/start/' },
      { text: 'Плата', link: '/board/fpga', activeMatch: '^/board/' },
      { text: 'Verilog', link: '/verilog/basics', activeMatch: '^/verilog/' },
      { text: 'Шаблоны', link: '/patterns/', activeMatch: '^/patterns/' },
      { text: 'Инструменты', link: '/tools/commands', activeMatch: '^/tools/' },
      { text: 'Ошибки', link: '/help/errors', activeMatch: '^/help/' },
    ],
    // Слева — только страницы текущего раздела
    sidebar: {
      '/start/': [
        {
          text: 'Начало',
          items: [
            { text: 'С чего начать', link: '/start/' },
            { text: 'Установка на macOS 27.2', link: '/start/macos' },
            { text: 'Установка на Windows 11', link: '/start/windows' },
            { text: 'Первый проект: основы работы', link: '/start/first-project' },
            { text: 'Карта курса', link: '/start/course-map' },
          ],
        },
      ],
      '/verilog/': [
        {
          text: 'Язык Verilog',
          items: [
            { text: 'Основы: модель языка, сигналы, числа', link: '/verilog/basics' },
            { text: 'always, <= и =, case', link: '/verilog/always' },
            { text: 'Операторы', link: '/verilog/operators' },
            { text: 'Симулятор вентилей', link: '/verilog/gates' },
            { text: 'Тестбенч', link: '/verilog/testbench' },
            { text: 'Стиль кода и чек-лист', link: '/verilog/style' },
            { text: 'С Arduino на Verilog', link: '/verilog/arduino' },
          ],
        },
        {
          text: 'Справочник языка',
          items: [
            { text: 'Указатель', link: '/verilog/ref/' },
            { text: '1. Запись кода: числа, имена', link: '/verilog/ref/lexical' },
            { text: '2. Модуль и связи', link: '/verilog/ref/module' },
            { text: '3. Числа, шины, склейка', link: '/verilog/ref/data' },
            { text: '4. Операторы', link: '/verilog/ref/operators' },
            { text: '5. always, if, case, for', link: '/verilog/ref/blocks' },
            { text: '6. generate', link: '/verilog/ref/generate' },
            { text: '7. Массивы и память', link: '/verilog/ref/memory' },
            { text: '8. Числа со знаком', link: '/verilog/ref/signed' },
            { text: '9. Директивы: define, ifdef', link: '/verilog/ref/directives' },
            { text: '10. Системные задачи', link: '/verilog/ref/system' },
            { text: '11. Тестбенч: время и печать', link: '/verilog/ref/testbench' },
            { text: '12. Что получится в железе', link: '/verilog/ref/hardware' },
            { text: 'Файлы .cst и .sdc →', link: '/board/constraints' },
          ],
        },
      ],
      '/patterns/': [
        {
          text: 'Шаблоны схем',
          items: [
            { text: 'Обзор', link: '/patterns/' },
            { text: 'Счётчики и тик', link: '/patterns/counters' },
            { text: 'Кнопки', link: '/patterns/buttons' },
            { text: 'Конечный автомат', link: '/patterns/fsm' },
            { text: 'ШИМ', link: '/patterns/pwm' },
            { text: 'UART', link: '/patterns/uart' },
            { text: 'WS2812: цветной светодиод', link: '/patterns/ws2812' },
            { text: 'I2S: звук', link: '/patterns/i2s' },
            { text: 'PLL и два такта', link: '/patterns/clocks' },
            { text: 'HDMI и текст на экране', link: '/patterns/hdmi' },
            { text: 'Память: ROM и RAM', link: '/patterns/memory' },
            { text: 'Связь с ESP32', link: '/patterns/esp32' },
          ],
        },
      ],
      '/board/': [
        {
          text: 'Плата Tang Nano 20K',
          items: [
            { text: 'Что такое ПЛИС', link: '/board/fpga' },
            { text: 'Тайминги: PASS и FAIL', link: '/board/timing' },
            { text: 'LUT-конструктор', link: '/board/lut' },
            { text: 'Распиновка', link: '/board/pinout' },
            { text: 'Файлы .cst и .sdc', link: '/board/constraints' },
            { text: 'Безопасность: 3,3 В', link: '/board/safety' },
            { text: 'Внешние устройства', link: '/board/external' },
            { text: 'Tang Nano 9K', link: '/board/tang-nano-9k' },
          ],
        },
      ],
      '/tools/': [
        {
          text: 'Инструменты',
          items: [
            { text: 'Калькуляторы', link: '/tools/calculators' },
            { text: 'Шпаргалка A4', link: '/tools/cheatsheet' },
            { text: 'Команды', link: '/tools/commands' },
            { text: 'Makefile', link: '/tools/makefile' },
            { text: 'Горячие клавиши', link: '/tools/keys' },
          ],
        },
      ],
      '/help/': [
        {
          text: 'Когда что-то не так',
          items: [
            { text: 'Ошибка → причина → исправление', link: '/help/errors' },
            { text: 'Отладка: как найти ошибку', link: '/help/debug' },
            { text: 'Словарик', link: '/help/glossary' },
          ],
        },
      ],
    },
    outline: { level: [2, 3], label: 'На странице' },
    docFooter: { prev: 'Назад', next: 'Дальше' },
    lastUpdated: { text: 'Обновлено' },
    darkModeSwitchLabel: 'Тема',
    sidebarMenuLabel: 'Меню',
    returnToTopLabel: 'Наверх',
    search: {
      provider: 'local',
      options: {
        translations: {
          button: { buttonText: 'Поиск', buttonAriaLabel: 'Поиск' },
          modal: {
            noResultsText: 'Ничего не найдено',
            resetButtonTitle: 'Сбросить',
            footer: { selectText: 'выбрать', navigateText: 'перейти', closeText: 'закрыть' },
          },
        },
      },
    },
    footer: {
      message: 'Курс FPGA на Sipeed Tang Nano 20K. Код шаблонов проверен симуляцией (Icarus Verilog) и синтезом (Yosys).',
    },
  },
})
