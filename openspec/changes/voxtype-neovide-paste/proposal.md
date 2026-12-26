# Proposal

## Why

VoxType вставляет распознанный текст в Neovide сочетанием `Ctrl+V`, потому что
окно `neovide` не считается терминалом. Neovide передаёт это сочетание в Neovim
как обычную клавишу: в режиме вставки `Ctrl+V` вводит следующий символ буквально,
в normal — начинает визуальный блок. В терминале wezterm вставку перехватывает
сам терминал по `Ctrl+Shift+V`, поэтому диктовка там работает. В результате
продиктованный текст в Neovide не появляется.

## What Changes

- Окно Neovide получает в `hyprland.lua` тег `terminal`: VoxType с
  `paste_keys = "auto"` выбирает для него терминальное сочетание `Ctrl+Shift+V`.
- В `dot_config/nvim/lua/config/options.lua` при `vim.g.neovide` ставится
  привязка `<C-S-v>` в режимах normal, insert и command-line: в normal и
  insert она вставляет содержимое регистра `+` через `nvim_paste`, в
  командной строке — через `<C-r>+`. Поведение `Ctrl+V` (визуальный блок
  в normal, буквальный ввод в insert) не меняется.
- При русской раскладке существующий модуль `ru-layout` переводит пришедшее
  от Neovide `<C-М>` или `<C-S-М>` в `<C-S-v>`, поэтому привязка работает без
  определения хоста и без переключения раскладки.
- Документируется в разделе voxtype `docs/media-and-portals.md`; текст
  поведения находится в спецификации `voxtype-dictation`.

## Capabilities

### New Capabilities

Нет.

### Modified Capabilities

- `voxtype-dictation`: добавляется требование о вставке распознанного текста
  в окно Neovide: окно помечается тегом `terminal`, VoxType выбирает
  `Ctrl+Shift+V`, а Neovim в Neovide вставляет содержимое буфера обмена по
  этому сочетанию, включая русскую раскладку.

## Impact

- `dot_config/hypr/hyprland.lua`: правило окна `terminal-neovide`.
- `dot_config/nvim/lua/config/options.lua`: привязка `<C-S-v>` при
  `vim.g.neovide`.
- `docs/media-and-portals.md`: раздел voxtype.
- `openspec/specs/voxtype-dictation/spec.md` после архивации изменения.
