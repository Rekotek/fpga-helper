import { defineConfig } from 'vitepress'

export default defineConfig({
  lang: 'ru-RU',
  title: 'FPGA под рукой',
  description: 'Справочник по Verilog и плате Sipeed Tang Nano 20K для учеников курса',
  cleanUrls: true,
  lastUpdated: true,
  srcExclude: ['snippets/**'],
  head: [['link', { rel: 'icon', href: '/favicon.svg', type: 'image/svg+xml' }]],
  markdown: {
    lineNumbers: false,
    theme: { light: 'github-light', dark: 'github-dark' },
  },
  themeConfig: {
    logo: '/favicon.svg',
    nav: [
      { text: 'Verilog', link: '/verilog/basics' },
      { text: 'Шаблоны', link: '/patterns/' },
      { text: 'Плата', link: '/board/pinout' },
      { text: 'Команды', link: '/tools/commands' },
      { text: 'Ошибки', link: '/errors' },
    ],
    sidebar: [
      {
        text: 'Язык Verilog',
        items: [
          { text: 'Основы: модуль, сигналы, числа', link: '/verilog/basics' },
          { text: 'always, <= и =, case', link: '/verilog/always' },
          { text: 'Операторы', link: '/verilog/operators' },
          { text: 'Тестбенч', link: '/verilog/testbench' },
          { text: 'С Arduino на Verilog', link: '/verilog/arduino' },
        ],
      },
      {
        text: 'Шаблоны схем',
        items: [
          { text: 'Обзор', link: '/patterns/' },
          { text: 'Счётчики и тик', link: '/patterns/counters' },
          { text: 'Кнопки', link: '/patterns/buttons' },
          { text: 'Конечный автомат', link: '/patterns/fsm' },
          { text: 'ШИМ', link: '/patterns/pwm' },
          { text: 'UART', link: '/patterns/uart' },
          { text: 'Память: ROM и RAM', link: '/patterns/memory' },
          { text: 'PLL и два такта', link: '/patterns/clocks' },
        ],
      },
      {
        text: 'Плата Tang Nano 20K',
        items: [
          { text: 'Распиновка', link: '/board/pinout' },
          { text: 'Файлы .cst и .sdc', link: '/board/constraints' },
          { text: 'Безопасность: 3,3 В', link: '/board/safety' },
        ],
      },
      {
        text: 'Инструменты',
        items: [
          { text: 'Команды', link: '/tools/commands' },
          { text: 'Makefile', link: '/tools/makefile' },
          { text: 'Горячие клавиши', link: '/tools/keys' },
        ],
      },
      {
        text: 'Когда что-то не так',
        items: [
          { text: 'Ошибка → причина → исправление', link: '/errors' },
          { text: 'Словарик', link: '/glossary' },
        ],
      },
    ],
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
