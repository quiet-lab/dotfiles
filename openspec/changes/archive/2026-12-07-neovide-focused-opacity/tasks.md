# Tasks

## 1. Непрозрачный Neovide в фокусе

- [x] 1.1 Добавить правило окна Neovide в `dot_config/hypr/hyprland.lua`, обновить поясняющие комментарии и документ о размытии; проверить синтаксис командой `luac -p dot_config/hypr/hyprland.lua`.
- [x] 1.2 Применить файл через `chezmoi apply`, выполнить `hyprctl reload config-only` и убедиться, что `hyprctl configerrors` пуст, а на снимке экрана сфокусированный Neovide непрозрачен; перевести фокус на другое окно и обратно, чтобы проверить переключение правила. Выполнено: снимки `/tmp/neovide-focused.png`, `/tmp/neovide-unfocused.png` и `/tmp/neovide-refocused.png` подтверждают непрозрачность в фокусе и возврат непрозрачности 0.6 без фокуса.

## Workflow follow-up

- Заархивировать изменение после выполнения проверок.
- Зафиксировать результат в git и отправить в `origin`.
