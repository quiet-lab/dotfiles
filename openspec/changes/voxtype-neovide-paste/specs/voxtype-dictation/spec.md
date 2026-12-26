# Spec Delta: voxtype-dictation

## ADDED Requirements

### Requirement: Окно Neovide распознаётся как терминал
Окно Neovide в Hyprland MUST иметь тег `terminal`, чтобы VoxType с
`paste_keys = "auto"` выбирал для него сочетание вставки терминала
`Ctrl+Shift+V`. Правило окна MUST быть в `dot_config/hypr/hyprland.lua`
и совпадать с классом окна `neovide`.

#### Scenario: Тег окна Neovide
- **WHEN** в сессии открыто окно класса `neovide`
- **THEN** `hyprctl clients -j` показывает у этого окна тег `terminal`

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
`<C-S-v>` в режимах normal, insert и command-line. Привязка MUST ставиться
только при `vim.g.neovide`; поведение `<C-v>` в Neovim MUST NOT меняться.
При русской раскладке сочетание MUST работать через перевод `ru-layout`.

#### Scenario: Вставка в режиме вставки
- **WHEN** в Neovide Neovim находится в режиме вставки, в буфере обмена
  лежит текст, и приходит нажатие `Ctrl+Shift+V`
- **THEN** текст вставляется в позицию курсора, а режим вставки остаётся

#### Scenario: Вставка в normal и командной строке
- **WHEN** в Neovide приходит `Ctrl+Shift+V` в normal или в командной строке
- **THEN** содержимое регистра `+` вставляется в текущую позицию или
  в строку ввода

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
- **THEN** привязки `<C-S-v>` в нём нет: терминал сам обрабатывает вставку

#### Scenario: Привязка в источнике
- **WHEN** разбирается `dot_config/nvim/lua/config/options.lua`
- **THEN** внутри условия `if vim.g.neovide then` задана привязка `<C-S-v>`
  для режимов normal, insert и command-line
