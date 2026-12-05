## MODIFIED Requirements

### Requirement: Цепочки клавиш и привязки
Цепочка MUST записываться строкой сочетаний через пробел в синтаксисе Hyprland; запись `[[binds]]` MUST принимать ровно одно действие из `action`, `exec`, `dispatch` и `lua`; демон MUST при чтении проверять цепочки на совпадение, на начало другой цепочки и на зарезервированные сочетания.

Все цепочки с одним первым сочетанием из любых разделов конфига MUST образовывать режим клавиатуры с выходом на последнем звене (требование «Генерация привязок для Hyprland»).

#### Scenario: Цепочка приложения ведёт цикл
- **WHEN** у приложения `chromium` задано `chain = "SUPER+C"`, оно входит в workspace `work` режима обмена ячеек, и у него два окна
- **THEN** Super+C по очереди выбирает экземпляры `chromium` в главной ячейке, а за последним возвращает расстановку и фокус прежнему главному окну

#### Scenario: Отделение окна в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+SHIFT+Delete"` и `action = "detach"`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для Shift+Super+Delete команду `detach`, а запись с `action = "detahc"` отклоняется как неизвестное действие

#### Scenario: Одна цепочка у двух приложений в разных workspace
- **WHEN** `firefox-front` и `firefox-chat` имеют `chain = "SUPER+A b"`, первое входит в `dev-front`, второе в `chat`
- **THEN** `workspaced check` завершается успешно

#### Scenario: Одна цепочка у двух приложений одного workspace
- **WHEN** `firefox-front` и `firefox-back` имеют `chain = "SUPER+A b"` и оба входят в `dev-front`
- **THEN** `workspaced check` завершается с ошибкой, называющей `dev-front` и оба приложения

#### Scenario: Переопределение клавиши в workspace
- **WHEN** у `chrome-ai` задано `chain = "SUPER+SHIFT+V"`, а в разделе `surf` — `chrome-ai = { cell = "right", chain = "SUPER+V" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для `SUPER+V` действие `key SUPER+V` с источником `workspaces.surf.apps.chrome-ai`, для `SUPER+SHIFT+V` — действие `key SUPER+SHIFT+V` с источником `apps.chrome-ai`

#### Scenario: Переопределение освобождает собственную клавишу
- **WHEN** у `chrome` задано `chain = "SUPER+B"`, у `chrome-ai` — `chain = "SUPER+V"`, а в разделе `surf` записаны `chrome = { cell = "left", chain = "SUPER+V" }` и `chrome-ai = { cell = "right", chain = "SUPER+B" }`
- **THEN** `workspaced check` завершается успешно: ключи в `surf` различаются

#### Scenario: Переопределение совпадает с клавишей другого приложения workspace
- **WHEN** у `chrome` задано `chain = "SUPER+B"`, в разделе `surf` записаны `chrome = "left"` и `chrome-ai = { cell = "right", chain = "SUPER+B" }`
- **THEN** `workspaced check` завершается с ошибкой, называющей `surf`, `chrome`, `chrome-ai` и цепочку `SUPER+B`

#### Scenario: Переопределение совпадает с цепочкой workspace
- **WHEN** у `surf` задано `chain = "SUPER+TAB s"`, а в его разделе записано `chrome-ai = { cell = "right", chain = "SUPER+TAB s" }`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе записи

#### Scenario: Общий префикс у двух цепочек
- **WHEN** в `[keys]` заданы `save_session = "CTRL+SUPER+s CTRL+SUPER+s"` и `save_workspace = "CTRL+SUPER+s CTRL+SUPER+w"`
- **THEN** `workspaced check` завершается успешно, а `hyprctl binds` содержит одну подкарту режима `ws-sticky:SUPER+CTRL+s`, открываемую Ctrl+Super+S, с двумя действиями внутри

#### Scenario: Цепочки разных разделов в одном режиме
- **WHEN** в `[keys]` задано `next_workspace = "SUPER+TAB Tab"`, у workspace `work` — `chain = "SUPER+TAB w"`, у `surf` — `chain = "SUPER+TAB s"`
- **THEN** `workspaced check` завершается успешно и печатает строку режима `SUPER+TAB` с источниками `keys.next_workspace`, `workspaces.surf`, `workspaces.work`; `hyprctl binds` содержит одну подкарту `ws-sticky:SUPER+TAB` с клавишами `Tab`, `s` и `w`

#### Scenario: Escape звеном цепочки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+X Escape"` либо `chain = "SUPER+X SUPER+Escape"`
- **THEN** `workspaced check` завершается с ошибкой, называющей цепочку, запись `binds[N]` и занятость Escape и BackSpace

#### Scenario: Неразличимые звенья
- **WHEN** в `[[binds]]` есть `chain = "SUPER+X w"` и `chain = "SUPER+X SUPER+w"`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе цепочки; с `chain = "SUPER+X SUPER+w"` и `chain = "SUPER+X CTRL+w"` проверка проходит

#### Scenario: Цепочка является началом другой
- **WHEN** у workspace `chain = "SUPER+W f"`, а в `[[binds]]` есть `chain = "SUPER+W f 3"`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе цепочки

#### Scenario: Одиночное сочетание совпадает с началом цепочки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+W"` с `exec = "wezterm-gui"`, а у workspace `chain = "SUPER+W d"`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе записи

#### Scenario: Запуск команды с флагами
- **WHEN** в `[[binds]]` есть `chain = "XF86AudioRaiseVolume"`, `exec = "~/.local/bin/handmade-scripts/change-volume.sh +"`, `locked = true`, `repeating = true`
- **THEN** после `hyprctl reload` удержание клавиши повышает громкость несколько раз подряд, в том числе при экране, закрытом hyprlock

#### Scenario: Серия по диапазону
- **WHEN** в `[[binds]]` есть `chain = "SUPER+$n"`, `range = [1, 4]`, `dispatch = "focus({ workspace = $n })"`
- **THEN** `hyprctl binds` содержит четыре привязки Super+1…Super+4, и Super+3 переводит на стол «3»

#### Scenario: Несколько диспетчеров по порядку
- **WHEN** в `[[binds]]` есть `chain = "ALT+Tab"` и `dispatch = ["window.cycle_next({ next = true })", "window.bring_to_top()"]`
- **THEN** нажатие Alt+Tab переводит фокус на следующее окно стола, и оно оказывается поверх остальных

#### Scenario: Зарезервированное сочетание
- **WHEN** в `[keys]` задано `reserved = ["SUPER+space", "ALT+SUPER+E"]`, а в `[[binds]]` есть `chain = "ALT+SUPER+E"`
- **THEN** `workspaced check` завершается с ошибкой, называющей запись и зарезервированное сочетание

#### Scenario: Развёртывание окна в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+X"` и `action = "maximize"`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для Super+X команду `workspaced maximize`, а запись с `action = "maximise"` отклоняется как неизвестное действие

#### Scenario: Окно заданного размера в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+Return"` и `action = { fit = "1920x1080" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для `SUPER+Return` действие `fit 1920x1080`, а `workspaced keys --lua` — привязку, вызывающую `workspaced fit 1920x1080`

#### Scenario: Неверный размер в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+Return"` и `action = { fit = "1920" }`, либо `fit = "0x1080"`, либо `fit = "1920x-5"`, либо `fit = "1920×1080"` со знаком умножения
- **THEN** `workspaced check` завершается с ошибкой, называющей цепочку `SUPER+Return` и полученное значение, демон продолжает работать с прежним конфигом

#### Scenario: Позиция в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "ALT+SUPER+Home"` и `action = { place = "top-left" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает команду `workspaced place top-left`, а запись с `action = { place = "left" }` отклоняется с перечнем допустимых позиций

#### Scenario: Перенос workspace на стол в записи привязки
- **WHEN** в корне конфига `desktops = 4`, а в `[[binds]]` есть `chain = "CTRL+SUPER+$n"`, `range = [1, 4]` и `action = { move = "$n" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для Ctrl+Super+3 команду `move-desktop 3`, а запись с `move = 5` отклоняется с указанием цепочки, значения 5 и допустимых столов 1…4

#### Scenario: Расстановка окон в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "CTRL+SUPER+space"` и `action = "arrange"`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для Ctrl+Super+Пробел команду `arrange`, а запись с `action = "arange"` отклоняется как неизвестное действие

#### Scenario: Мышь в цепочке
- **WHEN** в `[[binds]]` есть `chain = "SUPER+W mouse:272"` с `mouse = true`
- **THEN** `workspaced check` завершается с ошибкой о том, что флаг `mouse` допустим только у одиночного сочетания

#### Scenario: Перетаскивание в записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+TAB v"` и `action = { app = "chrome-ai", pull = true }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для `SUPER+TAB v` команду `app chrome-ai --pull`, а запись с `action = { workspace = "surf", pull = true }` отклоняется с указанием цепочки и ключа `pull`

#### Scenario: Описание и группа записи привязки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+SHIFT+slash"`, `exec = "qs -c panel ipc call keys toggle"`, `desc = "Подсказка клавиш"` и `group = "Справка"`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --lua` печатает ту же привязку, что и без полей `desc` и `group`, а `workspaced keys --json` показывает строку «Shift+Super+/ — Подсказка клавиш» в группе «Справка»

#### Scenario: Форма цепочки
- **WHEN** в конфиге есть цепочки `"SUPER+W 3 f"`, `"SUPER+Return"`, `"XF86AudioMute"` и `"SUPER+mouse:272"`
- **THEN** первая состоит из трёх сочетаний через пробел, где сочетание — модификаторы и клавиша в синтаксисе Hyprland через `+`; остальные — одиночные сочетания, то есть цепочки из одного звена

#### Scenario: Короткая форма chain
- **WHEN** `chain` задан у workspace, у приложения и у записи приложения в таблице `apps` workspace
- **THEN** у workspace он означает действие «поднять на текущем столе», у приложения и у записи приложения — клавишу приложения: цикл по его экземплярам по правилам спецификации ws-daemon, «Цепочка приложения»

#### Scenario: Ключ приложения в workspace
- **WHEN** у `chrome` задан `chain = "SUPER+B"`, в разделе `surf` записано `chrome = "left"`, а в разделе `work` — `chrome = { cell = "left", chain = "SUPER+V" }`
- **THEN** ключ `chrome` в `surf` — Super+B, в `work` — Super+V: ключом служит `chain` записи в этом workspace, а если его нет, собственный `chain` приложения; `surf` откликается на Super+B, `work` — на Super+V

#### Scenario: Переопределение, совпадающее с собственной клавишей
- **WHEN** у `chrome-ai` задан `chain = "SUPER+V"`, а в разделе `surf` записано `chrome-ai = { cell = "right", chain = "SUPER+V" }`
- **THEN** `workspaced check` завершается успешно, ключ `chrome-ai` в `surf` по-прежнему Super+V: переопределение ничего не меняет

#### Scenario: Одна привязка на цепочку
- **WHEN** у `chrome` задан `chain = "SUPER+B"` и он входит в `work`, а в разделе `surf` записано `chrome-ai = { cell = "right", chain = "SUPER+B" }`
- **THEN** `workspaced keys --list` показывает одну привязку Super+B с действием `key SUPER+B` и источниками `apps.chrome,workspaces.surf.apps.chrome-ai` (`apps.<имя>` для собственной клавиши, `workspaces.<workspace>.apps.<имя>` для ключа в workspace); привязка вызывает команду `workspaced key 'SUPER+B'`, а приложение и workspace выбирает демон при нажатии по активному workspace текущего стола

#### Scenario: Действие с desktop, workspace и app
- **WHEN** в `[[binds]]` записаны `action = { desktop = 3, workspace = "dev-front" }` и `action = { desktop = 2, app = "chrome" }`
- **THEN** `workspaced check` завершается успешно: `action` принимает любое сочетание ключей `desktop` (1…N, где N — ключ `desktops`, требование «Число столов»), `workspace` и `app` и необязательный логический ключ `pull`

#### Scenario: Действие app без workspace
- **WHEN** в `[[binds]]` записаны `action = { app = "chrome" }` и `action = { app = "chrome", pull = true }`
- **THEN** первое вызывает команду `workspaced app chrome` и действует как собственная клавиша приложения; второе вызывает `workspaced app chrome --pull` и перетаскивает окна приложения в активный workspace текущего стола (спецификация ws-daemon, «Цепочка приложения»)

#### Scenario: Ключ pull без app
- **WHEN** в `[[binds]]` есть `chain = "SUPER+TAB v"` и `action = { desktop = 3, pull = true }`
- **THEN** `workspaced check` завершается с ошибкой, называющей цепочку: `pull` допустим только вместе с `app` и без `workspace`

#### Scenario: Действия half, place и move
- **WHEN** в `[[binds]]` записаны `{ half = "left" }` и по одной записи для `"right"`, `"up"`, `"down"`, записи `{ place = … }` для `"top-left"`, `"top-center"`, `"top-right"`, `"bottom-left"`, `"bottom-center"`, `"bottom-right"`, `"center"`, `"full"` и `{ move = 3 }`
- **THEN** `workspaced check` завершается успешно; `move` переносит активный workspace текущего стола на указанный стол 1…N

#### Scenario: Окно заданного размера по центру
- **WHEN** в `[[binds]]` есть `action = { fit = "1920x1080" }`
- **THEN** действие ставит окно заданного размера по центру рабочей области (спецификация ws-daemon, «Окно заданного размера по центру»); значение — два положительных целых через латинскую `x`

#### Scenario: Строковые действия
- **WHEN** в `[[binds]]` записаны действия `"sessions"`, `"save-session"`, `"save-workspace"`, `"next-workspace"`, `"maximize"`, `"arrange"` и `"detach"`
- **THEN** `workspaced check` завершается успешно; `detach` убирает активное окно из активного workspace текущего стола (спецификация ws-daemon, «Отделение окна»)

#### Scenario: Действия exec, dispatch и lua
- **WHEN** в `[[binds]]` записаны `exec = "wezterm-gui"`, `dispatch = "window.close()"` и `lua = "…"`
- **THEN** `exec` — командная строка, запускаемая композитором; `dispatch` — выражение диспетчера Hyprland без префикса `hl.dsp.` либо массив таких выражений, выполняемых по порядку одним вызовом; `lua` — тело функции на Lua, выполняемое композитором при нажатии

#### Scenario: Таблица reserved_desc
- **WHEN** в `[keys]` заданы `reserved = ["SUPER+space"]` и `reserved_desc = { "SUPER+space" = "Следующая раскладка" }`
- **THEN** `workspaced check` завершается успешно: `reserved_desc` сопоставляет сочетание из списка `reserved` его описанию

#### Scenario: Флаги mouse и release
- **WHEN** в `[[binds]]` есть запись `chain = "SUPER+mouse:272"` с `mouse = true` и запись с `release = true`
- **THEN** флаги передаются композитору: `mouse` — привязка к кнопке мыши с удержанием, `release` — срабатывание при отпускании; `locked` и `repeating` передаются так же

#### Scenario: Подстановка в серии
- **WHEN** в `[[binds]]` есть `range = [1, 4]`, а подстрока `$n` стоит в `chain`, `exec`, `dispatch`, значении действия `move` и `desc`
- **THEN** в каждой записи серии `$n` заменяется целым числом из диапазона во всех этих полях

#### Scenario: Значение move в серии
- **WHEN** в `[[binds]]` записаны `action = { move = 3 }` и `action = { move = "3" }`, а также серия с `range = [1, 4]` и `action = { move = "$n" }`
- **THEN** `move` читается числом или строкой и проверяется после разворачивания серии, потому что до неё на месте номера стоит `$n`; стол вне диапазона 1…N (требование «Число столов») приводит к отказу с указанием цепочки и полученного значения

#### Scenario: Цепочки произвольны
- **WHEN** в конфиге есть цепочки `"SUPER+W 3 f"` и `"SUPER+Q x y"`
- **THEN** демон не навязывает смысл сегментам: действие цепочки не выводится из её звеньев

#### Scenario: Совпадающие цепочки
- **WHEN** в двух записях `[[binds]]` одна и та же цепочка
- **THEN** `workspaced check` завершается с ошибкой, называющей обе записи

#### Scenario: Переопределение проходит проверки цепочек
- **WHEN** в разделе `surf` записано `chrome-ai = { cell = "right", chain = "SUPER+W" }` при цепочке `chain = "SUPER+W d"` у другого workspace, либо переопределение занимает сочетание из `reserved`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе записи либо запись и зарезервированное сочетание: цепочка переопределения проходит те же проверки совпадения, начала цепочки и зарезервированных сочетаний, что и остальные

#### Scenario: Зарезервированное сочетание в любой цепочке
- **WHEN** сочетание из списка `reserved` встречается в цепочке workspace, приложения, переопределения или `[keys]`
- **THEN** `workspaced check` завершается с ошибкой, называющей запись и зарезервированное сочетание

#### Scenario: Проверка при чтении
- **WHEN** при перечитывании в файле появилась цепочка, совпадающая с другой записью
- **THEN** демон отклоняет новый конфиг, и ошибка называет обе конфликтующие записи

#### Scenario: Звенья сравниваются как цепочки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+X SUPER+W"` и `chain = "SUPER+X SUPER+w"`
- **THEN** `workspaced check` завершается с ошибкой, называющей обе цепочки: звенья сравниваются так же, как цепочки — модификаторы по порядку, клавиша без учёта регистра

#### Scenario: Промежуточное звено режима
- **WHEN** в `[[binds]]` есть `chain = "SUPER+W 3 f"` и `chain = "SUPER+W 3 g"`
- **THEN** общее звено `3` — вложенное состояние режима `SUPER+W`, а последнее звено каждой цепочки — клавиша выхода

#### Scenario: Режим без признака в записи
- **WHEN** в `[[binds]]` есть запись с цепочкой из двух звеньев и запись с цепочкой из одного звена, без полей о режиме
- **THEN** режимом становится каждая цепочка из двух и более звеньев, отдельного признака режима у записи нет; одиночное сочетание режимом не становится

#### Scenario: BackSpace звеном цепочки
- **WHEN** в `[[binds]]` есть `chain = "SUPER+X BackSpace"` либо `chain = "SUPER+X SHIFT+BackSpace"`
- **THEN** `workspaced check` завершается с ошибкой: звено после первого не может быть клавишей `Escape` или `BackSpace`, с модификаторами или без, потому что в каждом состоянии режима они возвращают назад и закрывают режим

#### Scenario: Звено без модификаторов
- **WHEN** в одном состоянии режима есть звенья `w` и `SUPER+w`
- **THEN** `workspaced check` завершается с ошибкой: звено без модификаторов срабатывает при любых модификаторах, поэтому звенья неразличимы

#### Scenario: Одноимённые подкарты
- **WHEN** имя подкарты режима совпадает с именем подкарты корня цепочки с выходом (требование «Цепочки с выходом»)
- **THEN** `workspaced check` завершается с ошибкой

#### Scenario: Ошибки звеньев называют записи
- **WHEN** цепочка нарушает правило звеньев режима
- **THEN** ошибка называет цепочки и их записи

#### Scenario: Две записи одного workspace
- **WHEN** в разделе `surf` у двух приложений один и тот же ключ, в том числе у одного — переопределением, у другого — собственной клавишей
- **THEN** `workspaced check` завершается с ошибкой, называющей `surf`, оба приложения и цепочку; одна цепочка у приложений из разных workspace допустима, как и общее первое звено у двух цепочек с разными последующими

### Requirement: Генерация привязок для Hyprland
Команда `workspaced keys --lua` MUST печатать код Lua для конфига Hyprland, объявляющий все привязки конфига, в том числе подкарты режимов многозвенных цепочек и цепочек с выходом (требование «Цепочки с выходом»), а команда `workspaced keys --list` MUST печатать таблицу всех привязок конфига.

#### Scenario: Цепочка из трёх сочетаний
- **WHEN** в конфиге есть `[[binds]]` с `chain = "SUPER+W 3 f"` и `action = { desktop = 3, workspace = "dev-front" }`
- **THEN** `hyprctl binds -j` содержит подкарты `ws-sticky:SUPER+W` с переходом по `3` и `ws-sticky:SUPER+W/3` с клавишей `f`; нажатие Super+W, затем 3, затем f поднимает `dev-front` на столе 3 и закрывает режим; Super+W, 3, затем Backspace возвращает в `ws-sticky:SUPER+W`, а Escape ничего не делает и закрывает режим

#### Scenario: Подкарты цепочки с выходом
- **WHEN** в конфиге есть цепочка `[sticky.apps]` из требования «Цепочки с выходом» и выполнена `hyprctl reload`
- **THEN** `hyprctl binds -j` содержит подкарты `ws-sticky:apps`, `ws-sticky:apps/raise` и `ws-sticky:apps/spawn`, в каждой — привязки `BackSpace` и `Escape` и одну привязку с `catch_all: true`; в `ws-sticky:apps/raise` есть привязка `v`

#### Scenario: Режимы цепочек сессии
- **WHEN** в конфиге есть цепочки `SUPER+TAB Tab`, `SUPER+TAB w`, `SUPER+TAB s`, `CTRL+SUPER+s CTRL+SUPER+s` и `CTRL+SUPER+s CTRL+SUPER+w` и выполнена `hyprctl reload config-only`
- **THEN** `hyprctl binds -j` содержит подкарту `ws-sticky:SUPER+TAB` с клавишами `Tab`, `s`, `w` без модификаторов и подкарту `ws-sticky:SUPER+CTRL+s` с клавишами `s` и `w` с модификаторами Super и Ctrl (маска 68), в обеих — `BackSpace`, `Escape` и одна привязка с `catch_all: true`; подкарт с именем на `ws:` нет

#### Scenario: Устаревшая подкарта закрывается при перезагрузке
- **WHEN** командой `hyprctl eval 'hl.dispatch(hl.dsp.submap("ws-sticky:apps/raise"))'` открыта подкарта состояния, затем состояние `raise` удалено из конфига и конфиг перечитан
- **THEN** `hyprctl submap` печатает `default`; если бы состояние осталось в конфиге, подкарта осталась бы открытой

#### Scenario: Перезагрузка при ошибке конфига
- **WHEN** конфиг содержит ошибку и выполнена `hyprctl reload`
- **THEN** `workspaced keys --lua` завершается с ошибкой, `keys.lua` не изменяется, конфиг Hyprland загружает привязки из копии, а в журнале Hyprland есть сообщение об ошибке от `workspaced keys`

#### Scenario: Копия после успешной генерации
- **WHEN** конфиг корректен и выполнена `workspaced keys --lua`
- **THEN** содержимое `~/.local/state/workspaced/keys.lua` совпадает с напечатанным кодом

#### Scenario: Список привязок
- **WHEN** выполнена `workspaced keys --list`
- **THEN** в выводе есть строка с `SUPER+Return`, действием `exec wezterm-gui` и источником `binds`, строка с `SUPER+W d`, действием `raise dots`, флагом `exit` и источником `workspaces.dots`, и строка с `SUPER+CTRL+s SUPER+CTRL+w`, действием `save-workspace`, флагом `exit` и источником `keys.save_workspace`

#### Scenario: Действия демона и композитора
- **WHEN** в конфиге есть привязки с действием демона и привязки с `exec`, `dispatch` и `lua`
- **THEN** действие демона вызывает соответствующую подкоманду, а `exec`, `dispatch` и `lua` выполняются композитором без участия демона

#### Scenario: Код зависит только от конфига
- **WHEN** `workspaced keys --lua` выполнена дважды с одним и тем же файлом
- **THEN** напечатанный код одинаков

#### Scenario: Ошибка конфига в keys --lua
- **WHEN** конфиг содержит ошибку и выполнена `workspaced keys --lua`
- **THEN** команда завершается ненулевым кодом с описанием ошибки в stderr, частичный код не печатается, копия `keys.lua` не изменяется

#### Scenario: Порядок строк списка
- **WHEN** выполнена `workspaced keys --list`
- **THEN** таблица содержит все привязки конфига со столбцами «цепочка», «действие» и «источник» (раздел конфига) в порядке следования в файле

#### Scenario: Корень и состояния цепочки с выходом
- **WHEN** в конфиге есть цепочка с выходом `[sticky.apps]`
- **THEN** сочетание входа — прямая привязка, открывающая подкарту корневого состояния `ws-sticky:apps`, и на каждое состояние объявлена подкарта `ws-sticky:apps/<состояние>/…` по пути от корня

#### Scenario: Клавиши состояния цепочки с выходом
- **WHEN** в состоянии цепочки с выходом есть переход, действие и действие с `exit`
- **THEN** в подкарте состояния привязки клавиш состояния имеют `ignore_mods = true`: переход открывает подкарту дочернего состояния, действие выполняется без закрытия подкарты, действие клавиши с `exit` выполняется и закрывает подкарту

#### Scenario: Закрытие подкарты, которой нет в коде
- **WHEN** открыта подкарта композитора, имя которой начинается с `ws:` (подкарты прежних версий) или `ws-sticky:`, а в сгенерированном коде такой подкарты нет
- **THEN** код заканчивается проверкой текущей подкарты, и она закрывается

#### Scenario: Цепочки с выходом в списке привязок
- **WHEN** выполнена `workspaced keys --list` для цепочки с выходом
- **THEN** сочетание входа выведено с действием `sticky <имя>`, путь до каждого состояния (`SUPER+S r`) — с действием `state <состояние>`, путь до каждой клавиши состояния (`SUPER+S r v`) — с её действием; у клавиши с `exit` в колонке флагов стоит `exit`, источник — `sticky.<имя>` для корня и `sticky.<имя>.<состояние>…` для вложенных состояний

#### Scenario: Прямые привязки и подкарты
- **WHEN** в конфиге есть одиночное сочетание с флагами и многозвенная цепочка
- **THEN** одиночное сочетание объявлено прямой привязкой с его флагами, многозвенная цепочка — режимом (требование «Цепочки клавиш и привязки»)

#### Scenario: Корень и вложенные состояния режима
- **WHEN** в конфиге есть многозвенные цепочки с общим первым сочетанием
- **THEN** первое сочетание даёт одну прямую привязку, открывающую подкарту корня режима `ws-sticky:<первое сочетание>`, а каждое промежуточное звено — подкарту вложенного состояния `ws-sticky:<первое сочетание>/<второе>/…`

#### Scenario: Имя подкарты режима
- **WHEN** звенья цепочек — `SUPER+TAB`, `CTRL+SUPER+s` и `SUPER+W`, `3`
- **THEN** звено в имени подкарты записано в каноническом виде `keys --list`: модификаторы в порядке SUPER, CTRL, ALT, SHIFT через `+` и клавиша (`ws-sticky:SUPER+TAB`, `ws-sticky:SUPER+CTRL+s`, `ws-sticky:SUPER+W/3`)

#### Scenario: Клавиши подкарты режима
- **WHEN** в состоянии режима есть промежуточное звено, звено без модификаторов, звено с модификаторами и последнее звено записи с флагами `locked`, `repeating`, `release`
- **THEN** промежуточное звено открывает подкарту вложенного состояния, последнее выполняет действие своей цепочки и закрывает подкарту; звено без модификаторов привязано с `ignore_mods = true`, звено с модификаторами — с ними и без `ignore_mods`; флаги записи `[[binds]]` сохранены у её последнего звена

#### Scenario: Подкарты режима и цепочек с выходом
- **WHEN** сгенерированы подкарты режима и цепочки с выходом
- **THEN** в каждой из них есть `BackSpace` с `ignore_mods = true`, открывающий подкарту родителя, а в корне закрывающий подкарту; `Escape` с `ignore_mods = true`, закрывающий подкарту на любом уровне; последней — привязка `catchall` с пустым действием (`hl.dsp.no_op()`) и `ignore_mods = true`, поглощающая прочие нажатия

#### Scenario: Пустое действие catchall
- **WHEN** подкарта содержит привязку `catchall`
- **THEN** её действие остаётся пустым: композитор выполняет его и вместе с совпавшей привязкой

#### Scenario: Нет одноразовых подкарт
- **WHEN** сгенерирован код для многозвенной цепочки
- **THEN** подкарт, которые закрываются после последнего звена, но не поглощают посторонние нажатия, нет

#### Scenario: Многозвенная цепочка в списке привязок
- **WHEN** в `[[binds]]` есть `chain = "SUPER+W 3 f"` с `locked = true`
- **THEN** `workspaced keys --list` выводит её одной строкой, как записана в конфиге, а флаг `exit` стоит в колонке флагов после флагов записи (`locked`)

### Requirement: Перечень клавиш для подсказки
Команда `workspaced keys --json` MUST печатать перечень всех привязок конфига в JSON, сгруппированный по группам подсказки, с разделом `sticky` состояний цепочек с выходом и режимов многозвенных цепочек, читая конфиг сама и не требуя работающего демона.

#### Scenario: Группы и подписи
- **WHEN** выполнена `workspaced keys --json` с конфигом сессии
- **THEN** первая группа — «Workspace» со строкой `label` «Super+Tab w» и описанием «Поднять workspace work», в группе «Приложения» есть строка «Super+B — chrome в workspace surf», в группе «Окна» — «Alt+Super+← — Окно в левую половину»

#### Scenario: Цепочка с выходом в перечне
- **WHEN** выполнена `workspaced keys --json` с конфигом сессии, где есть `[sticky.apps]` с подписями «Приложения», «Поднять» и «Новое окно»
- **THEN** группа «Цепочки с выходом» идёт после «Приложения» и содержит строки «Super+S — Приложения», «Super+S r — Поднять», «Super+S r v — Поднять · chrome-ai в workspace surf» и «Super+S s e — Новое окно · Приложение neovide (выход)»; раздел `sticky` содержит запись с `submap` `ws-sticky:apps/raise`, `path` `["Приложения", "Поднять"]` и клавишей `e` с `exit: true`

#### Scenario: Режим цепочек в перечне
- **WHEN** выполнена `workspaced keys --json` с конфигом сессии
- **THEN** раздел `sticky` содержит запись с `submap` `ws-sticky:SUPER+TAB`, `path` `["Super+Tab"]` и клавишами «Tab — Следующий workspace стола», «s — Поднять workspace surf», «w — Поднять workspace work», все с `exit: true`, и запись `ws-sticky:SUPER+CTRL+s` с `path` `["Ctrl+Super+S"]` и клавишами «Ctrl+Super+S — Записать снимок сессии» (`key` `SUPER+CTRL+s`) и «Ctrl+Super+W — Записать workspace в конфиг»; в группе «Workspace» по-прежнему строки «Super+Tab w — Поднять workspace work» и «Ctrl+Super+S Ctrl+Super+W — Записать workspace в конфиг»

#### Scenario: Серия одной строкой
- **WHEN** в `[[binds]]` есть `chain = "CTRL+SUPER+$n"`, `range = [1, 4]`, `action = { move = "$n" }` без `desc`
- **THEN** в группе «Столы» ровно одна строка этой записи: «Ctrl+Super+1…4 — Перенести workspace на стол 1…4 и перейти туда»

#### Scenario: Зарезервированные сочетания
- **WHEN** в `[keys]` заданы `reserved = ["SUPER+space", "ALT+SUPER+space"]` и `reserved_desc = { "SUPER+space" = "Следующая раскладка" }`
- **THEN** в группе «Раскладка» есть строки «Super+Пробел — Следующая раскладка» и «Alt+Super+Пробел — Зарезервировано»

#### Scenario: Ошибка конфига
- **WHEN** привязка занимает зарезервированное сочетание и выполнена `workspaced keys --json`
- **THEN** команда завершается ненулевым кодом, в stderr названы запись и сочетание, stdout пуст

#### Scenario: Форма JSON
- **WHEN** выполнена `workspaced keys --json`
- **THEN** вывод — JSON вида `{ "groups": [ { "name": <группа>, "keys": [ { "chain", "label", "desc", "action", "source" } ] } ], "sticky": [ { "submap", "path", "keys": [ { "key", "label", "desc", "exit" } ] } ] }`

#### Scenario: Цепочка, действие и источник
- **WHEN** выполнены `workspaced keys --json` и `workspaced keys --list` с одним конфигом
- **THEN** `chain` и `action` каждой строки совпадают с цепочкой и действием в выводе `keys --list`, а `source` — раздел конфига (`keys.next_workspace`, `apps.herdr`, `workspaces.surf.apps.chrome`, `workspaces.work`, `binds[N]`, `keys.reserved`, `sticky.apps`, `sticky.apps.raise`)

#### Scenario: Подпись клавиши
- **WHEN** в конфиге есть цепочки `CTRL+ALT+SHIFT+SUPER+w`, `SUPER+TAB w`, `XF86AudioMute`, `SUPER+slash`, `SUPER+space`, `SUPER+Return`, `ALT+SUPER+Left`, `SUPER+mouse:272` и `SUPER+mouse:273`
- **THEN** в `label` модификаторы идут в порядке Ctrl, Alt, Shift, Super, звенья — через пробел, буква с модификаторами заглавная («Ctrl+Alt+Shift+Super+W»); `slash` — «/», `space` — «Пробел», `Return` — «Enter», стрелки — символами, кнопки мыши — «ЛКМ» и «ПКМ», префикс `XF86` не пишется

#### Scenario: Перечень без работающего демона
- **WHEN** демон не запущен
- **THEN** `workspaced keys --json` читает конфиг сама и печатает перечень

#### Scenario: Порядок групп
- **WHEN** в конфиге есть привязки всех групп
- **THEN** группы идут в порядке: Workspace, Столы, Приложения, Цепочки с выходом, Окна, Уведомления, Звук и яркость, Снимки экрана, Раскладка, Сессия и прочее

#### Scenario: Своя группа
- **WHEN** у записи `[[binds]]` в поле `group` задана группа «Справка», которой нет в списке групп
- **THEN** группа идёт после перечисленных в порядке первого появления

#### Scenario: Пустая группа
- **WHEN** в конфиге нет ни одной привязки группы «Уведомления»
- **THEN** группа «Уведомления» не выводится

#### Scenario: Порядок строк
- **WHEN** выполнена `workspaced keys --json`
- **THEN** строки внутри группы идут в порядке `keys --list`, зарезервированные сочетания — последними в группе «Раскладка»

#### Scenario: Серия с описанием
- **WHEN** в `[[binds]]` есть `chain = "SUPER+$n"`, `range = [1, 4]`, `desc = "Стол $n"` и `action = { move = "$n" }`
- **THEN** запись выводится одной строкой, где `$n` в цепочке, описании и действии заменено подписью «от…до»: «Super+1…4 — Стол 1…4»

#### Scenario: Группа Workspace
- **WHEN** у записей без поля `group` — цепочки workspace и служебные цепочки `[keys]`, действия `next-workspace`, `save-session`, `save-workspace`, `sessions`, `arrange` и `{ workspace = … }`
- **THEN** все они выводятся в группе «Workspace»

#### Scenario: Группа Столы
- **WHEN** у записей без поля `group` — `{ move = … }` и `dispatch` с переходом или переносом окна на стол (`workspace = ` без `special:`)
- **THEN** обе выводятся в группе «Столы»

#### Scenario: Группа Приложения
- **WHEN** у записей без поля `group` — клавиши приложений и `{ app = … }`
- **THEN** обе выводятся в группе «Приложения»

#### Scenario: Группа Цепочки с выходом
- **WHEN** в конфиге есть цепочки с выходом, строки которых имеют источник `sticky.*`
- **THEN** они выводятся в группе «Цепочки с выходом»

#### Scenario: Группа Окна
- **WHEN** у записей без поля `group` — `half`, `place`, `maximize`, `detach` и прочие `dispatch`
- **THEN** все они выводятся в группе «Окна»

#### Scenario: Группа Уведомления
- **WHEN** у записи без поля `group` — `exec` с `ipc call notifications`
- **THEN** запись выводится в группе «Уведомления»

#### Scenario: Группа Звук и яркость
- **WHEN** у записей без поля `group` — `exec` громкости, яркости и `playerctl`, цепочки `XF86Audio*` и `XF86MonBrightness*`
- **THEN** все они выводятся в группе «Звук и яркость»

#### Scenario: Группа Снимки экрана
- **WHEN** у записи без поля `group` — `exec` со `screenshot`
- **THEN** запись выводится в группе «Снимки экрана»

#### Scenario: Группа Сессия и прочее
- **WHEN** у записей без поля `group` — `dispatch` с `exit()`, прочие `exec` и `lua`
- **THEN** все они выводятся в группе «Сессия и прочее»

#### Scenario: Описание действий демона
- **WHEN** у записи с действием демона `{ half = "left" }` нет поля `desc`
- **THEN** описание — фраза по-русски («Окно в левую половину»)

#### Scenario: Описание клавиш приложений и workspace
- **WHEN** у записей нет поля `desc`: клавиша приложения `herdr`, клавиша `chrome` в workspace `surf` и цепочка workspace `work`
- **THEN** описания выводятся по источнику: «Приложение herdr», «chrome в workspace surf», «Поднять workspace work»

#### Scenario: Описание exec, dispatch и lua
- **WHEN** у записей с `exec`, `dispatch` и `lua` нет поля `desc`
- **THEN** описание — действие, как в `keys --list`

#### Scenario: Описание строк цепочки с выходом
- **WHEN** у цепочки с выходом заданы `title` корня и состояния и `desc` клавиши состояния, а у другой клавиши `desc` нет
- **THEN** описание сочетания входа — `title` корня, пути до состояния — `title` состояния, клавиши состояния — `title` её состояния и через « · » описание клавиши (`desc`, а без него — описание унаследованной клавиши приложения или описание действия); у клавиши с `exit` к описанию добавляется « (выход)»

#### Scenario: Состояния в разделе sticky
- **WHEN** выполнена `workspaced keys --json` с цепочкой с выходом
- **THEN** раздел `sticky` перечисляет все состояния всех цепочек с выходом: `submap` — имя подкарты состояния (требование «Генерация привязок для Hyprland»), `path` — подписи (`title`) состояний от корня до этого состояния

#### Scenario: Клавиши состояния в разделе sticky
- **WHEN** у состояния есть явные и унаследованные клавиши
- **THEN** `keys` перечисляет клавиши состояния в порядке файла, а унаследованные — после явных в порядке цепочек приложений: `key` — имя клавиши, `label` — подпись по правилам `label`, `desc` — описание клавиши (для перехода — `title` дочернего состояния), `exit` — признак выхода

#### Scenario: Состояния режимов в разделе sticky
- **WHEN** в конфиге есть цепочки с выходом и режимы многозвенных цепочек
- **THEN** раздел `sticky` перечисляет после состояний цепочек с выходом все состояния режимов: `submap` — имя подкарты состояния, `path` — подписи `label` звеньев от первого сочетания до этого состояния («Super+Tab», «Super+W», «3»)

#### Scenario: Звенья состояния режима
- **WHEN** в состоянии режима есть звенья `w` и `SUPER+CTRL+w`
- **THEN** `keys` перечисляет звенья в порядке строк `keys --list`: `key` — звено в каноническом виде `keys --list` (`w`, `SUPER+CTRL+w`), `label` — подпись по правилам `label` («w», «Ctrl+Super+W»), `exit` — `true` у последнего звена

#### Scenario: Описание звена режима
- **WHEN** есть цепочки `SUPER+W 3 f` и `SUPER+W 3 g`
- **THEN** у последнего звена `desc` — описание его цепочки, как у её строки в группах подсказки; у промежуточного звена `3` — «Далее: f, g» (подписи звеньев вложенного состояния через запятую), и `exit` у него не `true`

#### Scenario: Строки режимов в группах подсказки
- **WHEN** в конфиге есть многозвенные цепочки
- **THEN** строки многозвенных цепочек в группах подсказки остаются прежними: одна строка на цепочку в группе по её действию
