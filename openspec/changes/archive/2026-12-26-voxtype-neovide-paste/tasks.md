# Tasks

## 1. Окно Neovide и привязка в Neovim

- [x] 1.1 В `dot_config/hypr/hyprland.lua` добавить правило окна
  `terminal-neovide` с `match = { class = "^neovide$" }` и
  `tag = "+terminal"`, рядом с правилом `terminal-herdr`, с комментарием
  о VoxType. Проверка: `luac -p` или перечитывание конфига Hyprland без
  ошибок; `hyprctl clients -j` у окна `neovide` содержит тег `terminal` или `terminal*`.
- [x] 1.2 В `dot_config/nvim/lua/config/options.lua` внутри
  `if vim.g.neovide then` добавить привязки `<C-S-v>`: в режимах `n` и
  `i` с обработчиком `vim.api.nvim_paste(vim.fn.getreg("+"), true, -1)`,
  в режиме `c` — на `<C-r>+`. Проверка: `nvim --headless -u NONE --cmd
  'let g:neovide=1'` с загрузкой `options.lua` показывает `maparg`
  привязок в `n`, `i`, `c`; без `g:neovide` привязок нет; headless-проверка
  вставки регистра `+` в командной строке через `<C-r>+` вставляет
  однострочный текст и `^M` для перевода строки. Поведение `<C-v>`
  и вставка в `n`/`i` проверяются на живом Neovide.
- [x] 1.3 Обновить раздел voxtype в `docs/media-and-portals.md`: пометить
  Neovide тегом `terminal` и назвать привязку `<C-S-v>`, сослаться на
  спецификацию `voxtype-dictation`. Проверка: текст раздела не повторяет
  требование, а описывает устройство и проверку.

## 2. Проверка вживую

- [x] 2.1 Проверить русскую раскладку в Neovide: при включённой RU
  физическое `Ctrl+Shift+V` (ydotool) вставляет текст из буфера обмена
  в режиме вставки и в normal, а `Ctrl+V` по-прежнему вставляет
  следующий символ буквально. Проверка: содержимое буфера и строки
  буфера Neovide после нажатий; тесты `ru-layout` остаются зелёными
  (`bash tests/run-all.sh`).
- [x] 2.2 Проверить диктовку VoxType в Neovide: при фокусе на окне
  Neovide VoxType выбирает `Ctrl+Shift+V` и вставляет распознанный текст,
  буфер обмена после вставки восстановлен. Проверка: журнал VoxType или
  фактический текст в буфере Neovide после диктовки.
- [x] 2.3 Пользователь проверяет физическую клавишу диктовки (F18) в
  открытом Neovide: продиктованная фраза появляется в буфере на позиции
  курсора.

## Workflow follow-up

- После проверок отметить задачи, выполнить `openspec validate
  voxtype-neovide-paste --strict`, заархивировать изменение
  `openspec archive voxtype-neovide-paste -y`, закоммитить и отправить.
