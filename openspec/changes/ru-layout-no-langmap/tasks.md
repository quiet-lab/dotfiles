# Tasks

## 1. Оснастка и тесты без langmap

- [ ] 1.1 В `tests/harness/drv.lua` и `tests/harness/init.lua` убрать
  установку `langmap` и переменную `EXP_LANGMAP`; в `tests/smoke_spec.lua`
  заменить проверку `#vim.o.langmap > 0` на неизменность значения: до
  `setup()` пусто — после пусто; пользовательское значение сохраняется.
  Проверка: `nvim --headless --clean -u NONE -l tests/smoke_spec.lua`.
- [ ] 1.2 В `tests/table_spec.lua` убрать установку `vim.o.langmap`; проверку
  пар и знаков оставить, принимаемость `langmap` Neovim заменить проверкой
  таблицы без `langmap`. Проверка: `tests/table_spec.lua` зелёный.
- [ ] 1.3 Добавить `tests/keys_spec.lua`: в normal набраны `вв`, `вц`, `о`,
  `пп`, `аф`, `пв`, `ьф`, `Эф` (`"a`); заглавная `В` действует как `D`; в
  visual (`v`) — `о` и `в`; в operator-pending — `вц`; пользовательская
  привязка `gcc` на `псс`; русский текст в insert (`х ъ ж э б ю Э .`) не
  меняется; проверить `vim.o.langmap == ""` и сохранение пользовательского
  `langmap` без двойного перевода. Проверка: до реализации сценарии падают.
- [ ] 1.4 Дополнить `tests/chords_spec.lua`: `<C-в>` в normal выполняет
  `<C-d>`, `<C-М>` и `<C-S-М>` выполняют `<C-S-v>`, `<C-v>` остаётся
  `<C-v>`, `<C-в>` и `<C-М>` различаются; полный перечень `index.txt`
  проходит в `n`, `x`, `o`, `i`, `c`; проверить, что `vim.o.langmap == ""`.
  Проверка: до реализации новые строки падают.

## 2. Модуль перевода и удаление langmap

- [ ] 2.1 Добавить `lua/ru-layout/keys.lua`: `install()` ставит обработчик
  `vim.on_key` с переводом одной кириллической буквы по таблице после
  привязок (`keytrans(key) == key`, `strchars(key) == 1`, `typed == key` или
  `keys.replaying`) в режимах `nvim_get_mode().mode`: `n`, `no`, `v`, `V`,
  `\22` (normal, visual и operator-pending; select `s` не переводится).
  Возврат `""` отбрасывает исходную клавишу по `:h vim.on_key`, латинская
  пара подаётся `nvim_feedkeys(us, "int", false)`; заглавная кириллица даёт
  заглавную латинскую. Проверка: все сценарии 1.3 и 1.4, приоритет
  `псс`/`gcc`, `gr…`, снятие и повторная установка привязки.
- [ ] 2.2 В `init.lua` убрать установку `langmap`, вызывать `keys.install()`
  после `keymap.sweep()` и `chords.setup()`; в `table.lua` и `gen-table.lua`
  убрать `langmap` и перегенерировать таблицу; в `macro.lua` убрать
  включение `langremap`, на время встроенного `@` поднимать
  `keys.replaying`, при котором `keys.lua` переводит клавиши макроса; обновить
  комментарии `chords.lua`, `getchar.lua`, `dialogs.lua`. Проверка:
  `tests/table_spec.lua`, `tests/keys_spec.lua`, `tests/chords_spec.lua`,
  `tests/macro_spec.lua`, включая макрос, записанный при русской раскладке.
- [ ] 2.3 Проверить команды с продолжением без обёрток: `g`, `z`, `f`, `t`,
  `F`, `T`, `m`, `'`, `` ` ``, `q`, `Z`, `[`, `]`, `"` на кириллической
  клавише-продолжении дают те же состояния, что и латинская; найти
  встроенные команды, читающие клавишу мимо `on_key`, и для каждой поставить
  точечную обёртку с тестом в `tests/keys_spec.lua`. Проверка: сценарии
  `tests/keys_spec.lua` и все записи `tests/chords_spec.lua`, включая
  многоклавишные `<C-w>…`, `i_CTRL-X_…`, `c_CTRL-R_…` и `v_g_CTRL-A`.

## 3. Существующие модули и полный набор

- [ ] 3.1 Проверить и исправить места, где `rchar`, `macro`, `punct`,
  `flash`, `keymap`, `getchar`, `terminal`, `dialogs` ожидали перевод
  продолжения от `langmap`; из `punct.lua` не удалять перевод знаков.
  Проверка: `rchar_spec`, `macro_spec`, `punct_spec`, `flash_spec`,
  `keymap_spec`, `getchar_spec`, `terminal_spec`, `dialogs_spec`.
- [ ] 3.2 Прогнать `bash tests/run-all.sh`; падения разбирать по разделу
  «Починка падающего набора тестов», каждое исправление проверять
  профильным тестом. Проверка: `ALL OK`.

## 4. Документация, живая проверка и архивация

- [ ] 4.1 Обновить `docs/ru-layout.md` и упоминания модуля в `AGENTS.md`:
  описать перевод `vim.on_key` без `langmap`, приоритет привязок и проверку
  на Neovim 0.13. Проверка: в `docs/ru-layout.md` нет действующих требований
  к `langmap`.
- [ ] 4.2 Живая проверка в Neovide на Neovim 0.13: русская раскладка,
  `Ctrl+Shift+V` вставляет в normal/insert, `Ctrl+V` не изменился,
  `<C-в>` в normal работает; затем отметить 2.1 `voxtype-neovide-paste`.
  Проверка: текст в буфере Neovide и журнал `ru-layout`.
- [ ] 4.3 `openspec validate ru-layout-no-langmap --strict`, архивация
  `openspec archive ru-layout-no-langmap -y`, коммит и push. Проверка:
  изменение в архиве, рабочее дерево без незакоммиченных правок модуля.
