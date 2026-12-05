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
- **WHEN** `firefox-front` и `firefox-back` имеют `chain = "SUPER+A b"` и оба входят в `dev-front` с одним режимом клавиши
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает одну привязку `SUPER+A b` с источниками обоих приложений: клавиша ведёт общий цикл по их окнам; если у одной из записей задан другой `mode`, проверка завершается ошибкой «workspace dev-front: приложения … имеют общую цепочку "SUPER+A b", но разные режимы клавиши; у записей с общей цепочкой режим должен быть один»

#### Scenario: Переопределение клавиши в workspace
- **WHEN** у `chrome-ai` задано `chain = "SUPER+SHIFT+V"`, а в разделе `surf` — `chrome-ai = { cell = "right", chain = "SUPER+V" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает для `SUPER+V` действие `key SUPER+V` с источником `workspaces.surf.apps.chrome-ai`, для `SUPER+SHIFT+V` — действие `key SUPER+SHIFT+V` с источником `apps.chrome-ai`

#### Scenario: Переопределение освобождает собственную клавишу
- **WHEN** у `chrome` задано `chain = "SUPER+B"`, у `chrome-ai` — `chain = "SUPER+V"`, а в разделе `surf` записаны `chrome = { cell = "left", chain = "SUPER+V" }` и `chrome-ai = { cell = "right", chain = "SUPER+B" }`
- **THEN** `workspaced check` завершается успешно: ключи в `surf` различаются

#### Scenario: Переопределение совпадает с клавишей другого приложения workspace
- **WHEN** у `chrome` задано `chain = "SUPER+B"`, в разделе `surf` записаны `chrome = "left"` и `chrome-ai = { cell = "right", chain = "SUPER+B" }`
- **THEN** `workspaced check` завершается успешно, а `workspaced keys --list` показывает одну привязку Super+B с источниками `apps.chrome,workspaces.surf.apps.chrome-ai`: в `surf` она ведёт общий цикл по окнам `chrome` и `chrome-ai`

#### Scenario: Две записи workspace с общим ключом
- **WHEN** в разделе `surf` записаны `chrome-ai = { cell = "right", chain = "SUPER+V" }` и `chrome-ai2 = { cell = "right", chain = "SUPER+V" }`
- **THEN** `workspaced check` завершается успешно, `workspaced keys --list` показывает одну привязку Super+V с действием `key SUPER+V` и источниками `workspaces.surf.apps.chrome-ai,workspaces.surf.apps.chrome-ai2`, а цепочка с выходом `[sticky.apps]` наследует букву V один раз

#### Scenario: Разные режимы у записей с общим ключом
- **WHEN** в разделе `surf` (режим `stack`) записаны `chrome-ai = { cell = "right", chain = "SUPER+V" }` и `chrome-ai2 = { cell = "right", chain = "SUPER+V", mode = "swap" }`
- **THEN** `workspaced check` завершается с ошибкой, называющей `surf`, `chrome-ai`, `chrome-ai2` и цепочку `SUPER+V`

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
- **WHEN** в разделе `surf` у нескольких записей приложений один и тот же ключ, в том числе у одной — переопределением, у другой — собственной клавишей
- **THEN** `workspaced check` завершается успешно: клавиша ведёт общий цикл по окнам этих приложений (спецификация ws-daemon, «Цепочка приложения»), поэтому режим клавиши (поле `mode` записи, а без него — режим workspace) у записей должен совпадать; иначе конфиг отклоняется с ошибкой, называющей `surf`, оба приложения и цепочку; одна цепочка у приложений из разных workspace допустима, как и общее первое звено у двух цепочек с разными последующими
