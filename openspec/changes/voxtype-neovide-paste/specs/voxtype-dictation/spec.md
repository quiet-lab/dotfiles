# Spec Delta: voxtype-dictation

## MODIFIED Requirements

### Requirement: Целостная вставка распознанного текста
VoxType MUST копировать распознанный текст в буфер обмена и вставлять его одним сочетанием клавиш (`mode = "paste"`), а не печатать посимвольно через `wtype`. Сочетание MUST отправлять `ydotool` (`driver_order = ["ydotool"]`). После вставки прежнее содержимое буфера MUST восстанавливаться.

#### Scenario: Русская фраза в адресной строке браузера
- **WHEN** VoxType распознал «Потеря первой буквы.» и выводит этот текст в адресную строку Chromium
- **THEN** в строке появляется именно «Потеря первой буквы.», включая первую букву, окончание и точку, без удаления других символов
- **AND** окно истории уведомлений не открывается

#### Scenario: Вставка в графическое приложение
- **WHEN** распознанный текст выводится в поле браузера или другого графического приложения, кроме Neovide
- **THEN** VoxType вставляет текст сочетанием `Ctrl+V`

#### Scenario: Вставка в терминал
- **WHEN** распознанный текст выводится в окно терминала
- **THEN** VoxType вставляет текст сочетанием `Ctrl+Shift+V`

#### Scenario: Окно herdr распознаётся как терминал
- **WHEN** VoxType определяет тип окна класса `wezterm-herdr` перед вставкой
- **THEN** окно имеет тег Hyprland `terminal` или `terminal*`, и VoxType выбирает `Ctrl+Shift+V`

#### Scenario: Прежний буфер обмена
- **WHEN** до диктовки в буфере обмена находился другой текст и вставка распознанной фразы завершилась
- **THEN** прежний текст снова находится в буфере обмена

#### Scenario: Настройки вывода в источнике chezmoi
- **WHEN** разбирается `dot_config/voxtype/config.toml.tmpl`
- **THEN** раздел `[output]` содержит `mode = "paste"`, `driver_order = ["ydotool"]`, `paste_keys = "auto"` и `restore_clipboard = true`

## ADDED Requirements

### Requirement: Окно Neovide распознаётся как терминал
Окно Neovide в Hyprland MUST иметь тег `terminal`, чтобы VoxType с
`paste_keys = "auto"` выбирал для него сочетание вставки терминала
`Ctrl+Shift+V`. Правило окна MUST быть в `dot_config/hypr/hyprland.lua`
и совпадать с классом окна `neovide`.

#### Scenario: Тег окна Neovide
- **WHEN** в сессии открыто окно класса `neovide`
- **THEN** `hyprctl clients -j` показывает у этого окна тег `terminal` или `terminal*`

#### Scenario: VoxType выбирает вставку терминала
- **WHEN** фокус находится на окне Neovide и VoxType выводит распознанный
  текст с `paste_keys = "auto"`
- **THEN** VoxType отправляет сочетание `Ctrl+Shift+V`, а не `Ctrl+V`

#### Scenario: Правило окна в источнике
- **WHEN** разбирается `dot_config/hypr/hyprland.lua`
- **THEN** в нём есть правило окна с `match = { class = "^neovide$" }` и
  `tag = "+terminal"`

### Requirement: Вставка по Ctrl+Shift+V в Neovim под Neovide
В Neovide Neovim MUST вставлять содержимое регистра `+` по нажатию
`<C-S-v>` в режимах normal и insert через `nvim_paste`, а в командной
строке — через `<C-r>+`. Привязки MUST ставиться только при
`vim.g.neovide`; поведение `<C-v>` MUST NOT меняться. При русской
раскладке сочетание MUST работать через перевод `ru-layout`.

#### Scenario: Вставка в режиме вставки
- **WHEN** в Neovide Neovim находится в режиме вставки, в буфере обмена
  лежит текст, и приходит нажатие `Ctrl+Shift+V`
- **THEN** текст вставляется в позицию курсора, а режим вставки остаётся

#### Scenario: Вставка в normal
- **WHEN** в Neovide Neovim находится в normal и приходит
  нажатие `Ctrl+Shift+V`
- **THEN** содержимое регистра `+` вставляется в позицию курсора

#### Scenario: Вставка в командной строке
- **WHEN** в Neovide открыта командная строка и приходит нажатие
  `Ctrl+Shift+V`
- **THEN** содержимое регистра `+` вставляется в строку ввода, а перевод
  строки в многострочном тексте становится символом `^M`

#### Scenario: Русская раскладка
- **WHEN** в Neovide включена русская раскладка и приходит физическое
  `Ctrl+Shift+V` в форме `<C-М>` или `<C-S-М>`
- **THEN** `ru-layout` переводит сочетание в `<C-S-v>` и вставка происходит
  так же, как при латинской раскладке

#### Scenario: Ctrl+V не меняется
- **WHEN** в Neovide Neovim в режиме вставки нажато `Ctrl+V`, затем символ
- **THEN** вставляется этот символ буквально, а не содержимое буфера;
  в normal `Ctrl+V` по-прежнему начинает визуальный блок

#### Scenario: Привязка только для Neovide
- **WHEN** Neovim запущен в терминале wezterm
- **THEN** привязок `<C-S-v>` в нём нет: терминал сам обрабатывает вставку

#### Scenario: Привязка в источнике
- **WHEN** разбирается `dot_config/nvim/lua/config/options.lua`
- **THEN** внутри условия `if vim.g.neovide then` заданы привязки
  `<C-S-v>`: в normal и insert — вызов `nvim_paste`, в командной строке —
  `<C-r>+`
