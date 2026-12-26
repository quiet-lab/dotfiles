-- Рабочий конфиг Hyprland (изменение OpenSpec hyprland-config).
-- Источник: ~/.local/share/chezmoi/dot_config/hypr/hyprland.lua, в $HOME
-- попадает через `chezmoi apply`. Запуск: greetd с tuigreet (изменение
-- greetd-login, конфиг system/greetd/config.toml, команда start-hyprland).
-- Перезагрузка: `hyprctl reload`.
-- Разделы: монитор, окружение, ввод, вид, рабочие столы, правила окон,
-- привязки, автозапуск.

local HOME = os.getenv("HOME")

------------------
---- МОНИТОР ----
------------------

-- DP-2, 3840×2160, родная частота 120 Гц. Она годится, только пока драйверу
-- NVIDIA скрыты возможности VRR монитора (conceal_vrr_caps=1): без параметра
-- панель при 120 Гц уходит в Adaptive-Sync и портит изображение, поэтому
-- тогда выбирается 60 Гц. См. docs/decisions/0006-nvidia-conceal-vrr-caps.md.
local function vrr_concealed()
    local f = io.open("/sys/module/nvidia_modeset/parameters/conceal_vrr_caps")
    if not f then
        return false
    end
    local value = f:read("*l")
    f:close()
    return value == "Y"
end

hl.monitor({
    output   = "DP-2",
    mode     = vrr_concealed() and "3840x2160@120" or "3840x2160@60",
    position = "0x0",
    scale    = 1,
})
-- Запасное правило для любых других выходов.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

--------------------
---- ОКРУЖЕНИЕ ----
--------------------

-- NVIDIA: набор из вики Hyprland, подтверждён проверкой hyprland-nvidia-check.
hl.env("LIBVA_DRIVER_NAME", "nvidia")
hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
hl.env("NVD_BACKEND", "direct")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto")
-- Без этого Firefox на NVIDIA не включает VA-API (вместе с настройками профиля).
hl.env("MOZ_DISABLE_RDD_SANDBOX", "1")
-- Тема Qt (раньше задавалась в ~/.xprofile сессии X11).
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
-- GTK-приложения и Firefox (режим «auto») выбирают файлы через портал, а портал
-- FileChooser отдан yazi (~/.config/xdg-desktop-portal/hyprland-portals.conf).
hl.env("GTK_USE_PORTAL", "1")
hl.env("LESSHISTFILE", "/dev/null")
-- Программа запроса пароля для `sudo -A`: окно Quickshell askpass (спецификация
-- qs-askpass). Тот же путь записан строкой «Path askpass» в /etc/sudo.conf
-- (system/sudo/sudo.conf), переменная нужна программам, которые читают только её.
hl.env("SUDO_ASKPASS", HOME .. "/.local/bin/handmade-scripts/sudo-askpass")
-- Редактор для всей сессии: привязок Hyprland, демона workspaced и его приложений,
-- оболочек в терминалах (greetd даёт EDITOR=/usr/bin/vim, .bash_profile до
-- приложений вне login-оболочки не доходит). VISUAL без --fork: Neovide
-- по умолчанию блокирующий, как ждут git и Claude Code по Ctrl-G.
hl.env("EDITOR", "nvim")
hl.env("VISUAL", "neovide")
-- greetd не задаёт тип сессии, а Hyprland 0.56 эту переменную не выставляет;
-- по ней клиенты (Qt, Electron, портал) отличают Wayland-сессию.
hl.env("XDG_SESSION_TYPE", "wayland")
-- ~/.local/bin (wezterm, workspaced), ~/.bun/bin и shims mise (herdr, nvim для
-- neovide, jq для панели, yazi для портала): greetd запускает сессию без
-- login-оболочки, ~/.profile он читает, а .bashrc с `mise activate` — нет,
-- поэтому PATH дополняется здесь.
-- Каталог добавляется только если его ещё нет: hl.env меняет окружение самого
-- Hyprland, и без проверки каждый `hyprctl reload` удлинял бы PATH повторами.
local path = os.getenv("PATH") or "/usr/local/bin:/usr/bin"
local extra_dirs = { HOME .. "/.bun/bin", HOME .. "/.local/bin", HOME .. "/.local/bin/handmade-scripts", HOME .. "/.local/share/mise/shims" }
for i = #extra_dirs, 1, -1 do
    if not (":" .. path .. ":"):find(":" .. extra_dirs[i] .. ":", 1, true) then
        path = extra_dirs[i] .. ":" .. path
    end
end
hl.env("PATH", path)

---------------
---- ВВОД ----
---------------

-- Карта XKB целиком из файла. Переключение раскладок делает сама карта:
-- Win+Пробел по кругу, Win+Alt+E фиксирует US, Win+Alt+R фиксирует RU.
-- Ни одна привязка ниже не должна занимать эти сочетания.
hl.config({
    input = {
        kb_file      = HOME .. "/.config/X11/xkb_custom",
        -- Фокус только кликом по окну, как в Openbox: наведение курсора фокус не
        -- переводит (2 — курсор и клавиатурный фокус разделены, колесо идёт окну под
        -- курсором), переход между плавающими окнами наведением тоже выключен.
        follow_mouse = 2,
        float_switch_override_focus = 0,
        sensitivity  = 0,
    },
    -- Курсор не переносится к окну при смене фокуса (активация из плитки стола,
    -- Alt+Tab): он остаётся там, где был.
    cursor = {
        no_warps = true,
    },
    -- Слой с клавиатурой «по требованию» (поле фильтра панели) не удерживает
    -- клавиатуру при клике по окну: клик по окну возвращает ему ввод.
    layers = {
        layers_hog_keyboard_focus = false,
    },
    misc = {
        -- Запрос активации от приложения (xdg-activation: клик по уведомлению
        -- Telegram, ссылка из другой программы) переводит фокус на его окно
        -- и стол; иначе запрос остаётся без ответа.
        -- Настройка общая, правила окон с `focus_on_activate` нет намеренно:
        -- композитор проверяет токен активации только на существование
        -- и не отличает запрос по входящему сообщению от запроса по клику
        -- по уведомлению, поэтому правило для Telegram отняло бы и переход
        -- к окну по клику. Самопроизвольное поднятие окна при сообщении
        -- убрано в самом Telegram настройкой «Подсветка окна»
        -- (изменение telegram-no-focus-steal, см. docs/host-state.md).
        focus_on_activate = true,
    },
})

-------------
---- ВИД ----
-------------

hl.config({
    general = {
        gaps_in     = 6,
        gaps_out    = 12,
        -- Рамка 1 px, как у плиток панели (Tile.qml, border.width).
        border_size = 1,
        -- Рамка активного окна того же цвета, что рамки плиток панели (yellow
        -- Tokyo Night, Theme.tileBorder); неактивная — тёмно-зелёная.
        col = {
            active_border   = "rgba(e0af68ee)",
            inactive_border = "rgba(2d6a4fee)",
        },
        -- Раскладка dwindle задана, но окна плавающие (правило ниже),
        -- как в Openbox.
        layout = "dwindle",
    },
    -- Прозрачность, размытие и тени повторяют прежние правила picom из
    -- X11-сессии (удалена): обычное окно в фокусе 0.8 (в picom было 0.9),
    -- без фокуса 0.6 (было 0.7), полноэкранное непрозрачное; скругление 8;
    -- тень радиусом 40, плотностью 0.5 со смещением −27; размытие у обычных
    -- окон только в фокусе; исключения перечислены в правилах ниже;
    -- сильнее, чем в picom (dual_kawase 1.3): size 1 в четыре прохода
    -- (решение пользователя 23.10.2026). Сила размытия растёт как
    -- size × 2^passes; size 9 в один проход двоил картинку — шаг отсчётов
    -- слишком велик. Размытие панели и окна askpass задаётся теми же числами.
    decoration = {
        rounding           = 8,
        active_opacity     = 0.8,
        inactive_opacity   = 0.6,
        fullscreen_opacity = 1.0,
        shadow = {
            enabled      = true,
            -- Вчетверо короче тени picom (40) и со смещением вниз и вправо.
            range        = 10,
            render_power = 2,
            offset       = { 7, 7 },
            color        = 0x80000000,
        },
        blur = {
            enabled        = true,
            size           = 1,
            passes         = 4,
            ignore_opacity = true,
            popups         = false,
        },
    },
    animations = {
        enabled = true,
    },
    cursor = {
        -- Аппаратный курсор проверен без артефактов.
        no_hardware_cursors = false,
    },
    render = {
        -- Автоматический HDR для полноэкранных окон выключен: при полном
        -- экране Chromium композитор переводил монитор DP-2 в режим HDR
        -- («[CM] Auto HDR: changing monitor cm to 4», «Wide color gamut is
        -- enabled but the display is not in 10bit mode»), дисплей оставался
        -- 8-битным, и SDR-видео выглядело белёсым и пересвеченным (решение
        -- пользователя 08.11.2026).
        cm_auto_hdr = 0,
    },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
    },
    -- Подробный журнал на переходный период: без него в hyprland.log нет окон,
    -- Xwayland и клавиатуры. Файл: $XDG_RUNTIME_DIR/hypr/<сигнатура>/hyprland.log.
    debug = {
        disable_logs = false,
    },
    xwayland = {
        enabled = true,
    },
    dwindle = {
        preserve_split = true,
    },
})

-- Кривые и анимации из примера Hyprland. В 0.56.2 параметр пружины
-- называется dampening (в примере из main уже damping).
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1} } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1} } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1} } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1} } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1} } })
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true, speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true, speed = 7,    bezier = "quick" })

-----------------------
---- РАБОЧИЕ СТОЛЫ ----
-----------------------

-- Четыре стола «1»…«4» на DP-2: столько же, сколько столов у демона workspaced
-- (ключ desktops в ~/.config/workspaced/config.toml). persistent: стол
-- существует до первого перехода на него.
for i = 1, 4 do
    hl.workspace_rule({
        workspace  = tostring(i),
        monitor    = "DP-2",
        persistent = true,
        default    = (i == 1),
    })
end

----------------------
---- ПРАВИЛА ОКОН ----
----------------------

-- Все окна открываются плавающими, как в Openbox; по ячейкам workspace их
-- расставляет демон workspaced (спецификация ws-daemon), собственная
-- раскладка зон не планируется.
hl.window_rule({
    name  = "float-by-default",
    match = { class = ".*" },
    float = true,
})

-- VoxType с paste_keys = "auto" отличает терминалы по классу или тегу
-- terminal. Собственный класс herdr не входит в его список классов.
hl.window_rule({
    name  = "terminal-herdr",
    match = { class = "^wezterm-herdr$" },
    tag   = "+terminal",
})

-- Neovide не терминал, но VoxType вставляет в него через Ctrl+Shift+V, как
-- в терминал; Neovim в Neovide принимает это сочетание привязкой
-- в dot_config/nvim/lua/config/options.lua.
hl.window_rule({
    name  = "terminal-neovide",
    match = { class = "^neovide$" },
    tag   = "+terminal",
})

-- Прозрачность и размытие как в picom. Правила применяются сверху вниз,
-- нижнее перекрывает верхнее.
-- Окно без фокуса: прозрачность 0.6 без размытия; окно в фокусе: 0.8
-- с размытием (decoration.blur выше) — у всех обычных окон, не только
-- у терминалов (решение пользователя 23.10.2026). Непрозрачные окна ниже
-- размытие отключают. У Neovide в фокусе непрозрачен только основной фон:
-- полупрозрачность и размытие внутренних всплывающих окон сохраняются.
hl.window_rule({
    name    = "no-blur-default",
    match   = { class = ".*" },
    no_blur = true,
})
hl.window_rule({
    name    = "blur-focused",
    match   = { class = ".*", focus = true },
    no_blur = false,
})
-- У Neovide в фокусе непрозрачен основной фон. Размытие не отключается:
-- внутренние всплывающие окна остаются полупрозрачными, а содержимое
-- под ними размывается (настройки в nvim/lua/config/options.lua).
-- Без фокуса остаётся общая непрозрачность 0.6.
hl.window_rule({
    name    = "opaque-neovide-focused",
    match   = { class = "^neovide$", focus = true },
    opacity = "1.0 override",
})
-- Браузеры без размытия всегда; в фокусе непрозрачные (страница не должна
-- просвечивать), без фокуса 0.6, как у всех окон (решение пользователя 23.10.2026),
-- в полноэкранном режиме непрозрачные. Браузеры узнаются по подстроке
-- класса (chrom — google-chrome, google-chrome-ai, google-chrome-ai2, chromium,
-- Chromium-browser под Xwayland и любой новый профиль с собственным классом;
-- firefox; yandex — yandex-browser), приложения Chrome — crx_<id>. Zen —
-- только по началу класса (zen, zen-browser): подстрока zen зацепила бы
-- zenity, окно запроса пароля.
hl.window_rule({
    name    = "browsers",
    match   = {
        class = "(?i)^(.*(chrom|firefox|yandex).*|zen(-.*)?|cachy-browser|crx_.*)$",
    },
    opacity = "1.0 override 0.6 override 1.0 override",
    no_blur = true,
})
-- Видеоплееры непрозрачные и без размытия всегда: видео не должно просвечивать.
hl.window_rule({
    name    = "opaque-media",
    match   = { class = "(?i)^(mpv|vlc|smplayer|mplayer|gnome-mplayer)$" },
    opacity = "1.0 override",
    no_blur = true,
})
-- Игры непрозрачные и без размытия всегда, в фокусе и без него. force_rgbx
-- отключает альфа-канал буфера: игры под Xwayland (Manor Lords) рисуют с альфой,
-- и без этого окно просвечивает. Выражение класса должно покрывать строку
-- целиком: Hyprland сравнивает класс с ним полностью, и `^steam_app_` без
-- хвоста `.*` не совпадает.
hl.window_rule({
    name       = "opaque-games",
    match      = { class = "(?i)^(gamescope|steam_app_.*|.*[.]exe)$" },
    opacity    = "1.0 override",
    force_rgbx = true,
    no_blur    = true,
})
-- Диалоги («Вы уверены?») непрозрачные, как tooltip, menu и dialog в picom.
hl.window_rule({
    name    = "opaque-modal",
    match   = { modal = true },
    opacity = "1.0 override",
    no_blur = true,
})

-- Окно yazi для выбора файла (xdg-desktop-portal-termfilechooser): по центру.
-- Прозрачность и размытие как у wezterm: правило blur-focused общее.
hl.window_rule({
    name   = "termfilechooser",
    match  = { class = "^termfilechooser$" },
    float  = true,
    center = true,
    size   = { 1100, 700 },
})

-- Postman открывается окном 1920×1080 по центру рабочей области: сам он
-- восстанавливает размер прошлого сеанса, а с масштабом интерфейса 1.5 окно
-- выходит слишком большим. Правило center, как и диспетчер центрирования,
-- считает центр по монитору без зоны, которую объявила панель (330 px слева).
hl.window_rule({
    name   = "postman-centered",
    match  = { class = "^Postman$" },
    float  = true,
    center = true,
    size   = { 1920, 1080 },
})

-- Из примера Hyprland: убирает проблемы с перетаскиванием пустых окон Xwayland.
hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

----------------
---- ОБХОДЫ ----
----------------

-- Браузеры на Chromium при выходе из полноэкранного видео шлют композитору
-- два запроса подряд: снять fullscreen и тут же развернуть окно (maximized),
-- и плавающее окно остаётся на весь экран через раз (обсуждение Hyprland
-- #13322; на 0.56.2 события fullscreen 0 и 1 приходят в одну миллисекунду).
-- Переход в maximized в первые 50 мс после выхода из fullscreen отменяется,
-- и окно возвращается к прежним положению и размеру.
local fullscreen_just_left = false
hl.on("window.fullscreen", function(w)
    local mode = w.fullscreen
    if mode == 0 then
        fullscreen_just_left = true
        -- WARNING: таймер вместо события. Признак fullscreen_just_left нужно снять,
        -- когда повторный запрос Chromium (maximized) уже не придёт, но Hyprland
        -- такого события не шлёт: оба запроса приходят в одну миллисекунду, а
        -- отличить повторный запрос от настоящего включения maximized позже
        -- нечем. Поэтому окно защиты ограничено 50 мс. Заменить, когда
        -- в Hyprland появится событие или признак источника запроса
        -- (повторный запрос того же клиента) либо будет исправлен сам
        -- порядок запросов (обсуждение Hyprland #13322). Запись: todo.md,
        -- раздел «Hyprland».
        hl.timer(function() fullscreen_just_left = false end, { timeout = 50, type = "oneshot" })
    elseif mode == 1 and fullscreen_just_left then
        fullscreen_just_left = false
        hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = 0, action = "set", window = w }))
    end
end)

-----------------------
---- ПРАВИЛА СЛОЁВ ----
-----------------------

-- Панель Quickshell (пространство имён panel, спецификация qs-shell): размытие
-- под плитками. Заливка плиток имеет альфу 0.8, промежутки между ними полностью
-- прозрачны; порог ignore_alpha ниже альфы плиток, поэтому промежутки не
-- размываются и не затемняются. Непрозрачность слоя правилом не задаётся —
-- её несёт заливка плиток.
hl.layer_rule({
    name         = "panel-blur",
    match        = { namespace = "^panel$" },
    blur         = true,
    ignore_alpha = 0.2,
})

-- Окно ввода пароля sudo (пространство имён askpass, спецификация qs-askpass):
-- то же правило, что у панели. Окно оформлено как плитка панели, заливка с той
-- же альфой 0.8, поэтому размытие и порог прозрачности совпадают.
hl.layer_rule({
    name         = "askpass-blur",
    match        = { namespace = "^askpass$" },
    blur         = true,
    ignore_alpha = 0.2,
})

------------------
---- ПРИВЯЗКИ ----
------------------

-- Все привязки и цепочки клавиш сессии задаёт ~/.config/workspaced/config.toml
-- (спецификации hyprland-binds и ws-config); собственных hl.bind в этом файле
-- нет. Код Lua печатает `workspaced keys --lua`, удачный результат команда
-- сохраняет в ~/.local/state/workspaced/keys.lua. Если команда недоступна или
-- конфиг демона сломан, загружается сохранённая копия, причина уходит в журнал
-- (`hyprctl rollinglog`, метка [Lua]) и в уведомление; без копии сессия остаётся
-- без привязок, о чём тоже сообщает уведомление. Ошибка привязок не должна
-- ломать перезагрузку остального конфига.
do
    local function notify(msg, icon)
        print("workspaced: " .. msg)
        hl.notification.create({ text = "workspaced: " .. msg, timeout = 8000, icon = icon or "error" })
    end
    local env = setmetatable({ hl = hl }, { __index = _G })
    -- Выполнить код привязок; nil при успехе, иначе текст ошибки. Сообщение
    -- демона или оболочки об ошибке разбором как Lua не пройдёт и попадёт в текст.
    local function run(code, name)
        local chunk, err = load(code, name, "t", env)
        if not chunk then return (code:match("^[^\n]*") or tostring(err)) end
        local ok, rerr = pcall(chunk)
        if not ok then return tostring(rerr) end
        return nil
    end
    -- Код завершения команды недоступен: Hyprland сам подбирает дочерние
    -- процессы, и pclose получает ECHILD, поэтому признак успеха — вывод.
    local pipe = io.popen(HOME .. "/.local/bin/workspaced keys --lua 2>&1")
    local code = pipe and pipe:read("a") or ""
    if pipe then pipe:close() end
    local err
    if code == "" then
        err = "workspaced keys --lua ничего не вернула"
    else
        err = run(code, "workspaced keys")
    end
    if err then
        local f = io.open(HOME .. "/.local/state/workspaced/keys.lua", "r")
        local copy = f and f:read("a") or ""
        if f then f:close() end
        if copy == "" then
            notify("привязки не загружены, копии нет: " .. err)
        else
            local cerr = run(copy, "workspaced keys.lua")
            if cerr then
                notify("привязки не загружены, копия тоже с ошибкой: " .. cerr)
            else
                notify("загружена копия привязок, конфиг с ошибкой: " .. err, "warning")
            end
        end
    end
end

--------------------
---- АВТОЗАПУСК ----
--------------------

-- hyprland.start срабатывает один раз при старте композитора и не срабатывает
-- при `hyprctl reload`, поэтому защита от дублей не нужна.
--
-- Hyprland 0.56.2 импортирует WAYLAND_DISPLAY и другие переменные в systemd
-- пользователя, но graphical-session.target сам не поднимает. Это делает
-- собственная цель hyprland-session.target (~/.config/systemd/user/).
-- Через неё стартуют юниты hyprpaper, hypridle, hyprpolkitagent, voxtype.
-- Когда обновление Hyprland принесёт встроенную интеграцию (см. вики,
-- «Systemd startup»), цель удаляется командой
-- `systemctl --user revert hyprland-session.target`, а два обработчика ниже
-- (start и stop) убираются.

hl.on("hyprland.start", function()
    -- Переменные, заданные выше через hl.env, Hyprland в окружение пользовательского
    -- systemd не передаёт (сам он передаёт только WAYLAND_DISPLAY, DISPLAY и
    -- XDG_CURRENT_DESKTOP). Демон workspaced и его приложения (браузеры, neovide)
    -- живут в этом окружении, поэтому без передачи они не видели ни типа сессии,
    -- ни переменных NVIDIA, ни настроек Qt и портала, ни программы запроса пароля sudo.
    hl.exec_cmd("systemctl --user import-environment XDG_SESSION_TYPE LIBVA_DRIVER_NAME __GLX_VENDOR_LIBRARY_NAME NVD_BACKEND ELECTRON_OZONE_PLATFORM_HINT MOZ_DISABLE_RDD_SANDBOX QT_QPA_PLATFORMTHEME GTK_USE_PORTAL SUDO_ASKPASS EDITOR VISUAL")
    hl.exec_cmd("systemctl --user start hyprland-session.target")
    -- Апплет NetworkManager как StatusNotifier: значок появится с панелью,
    -- агент секретов работает и без неё.
    hl.exec_cmd("nm-applet --indicator")
    -- Отдельный диагностический профиль Alibaba с CDP только на loopback.
    -- Desktop-файл задаёт собственный user-data-dir и класс окна, поэтому
    -- основной Chromium и профили claude1/2/3 не разделяют этот порт.
    hl.exec_cmd("gtk-launch chromium-cdp")
    -- История буфера обмена: текст и изображения.
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- Окна для работы открывает демон workspaced, поднимая стартовый
    -- workspace из своего конфига ([startup]); терминал и браузер здесь не нужны.
end)

hl.on("hyprland.shutdown", function()
    os.execute("systemctl --user stop graphical-session.target")
end)
