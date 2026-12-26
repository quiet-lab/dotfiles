-- Перевод одиночных кириллических букв без langmap.
--
-- Обработчик vim.on_key получает клавишу после применения привязок (:h vim.on_key):
-- поэтому пользовательские и плагиновые привязки, включая кириллические дубли
-- keymap.lua, уже сработали, а в обработчик попадает только набранная буква без
-- привязки. Исходная клавиша отбрасывается возвратом "", латинская пара той же
-- физической клавиши подаётся как набранная; так её видят встроенные команды,
-- команды с продолжением (f, t, g, m, ' и другие) и operator-pending.
--
-- Обработчик переводит только одиночные буквы без модификатора. Сочетания с
-- Ctrl, Alt и Shift ведёт chords.lua привязками до on_key; одиночная заглавная
-- буква приходит как `<S-кир>` и переводится здесь же. В i, c, t, s буквы без
-- модификатора не переводятся: русский текст вводится как набран. При
-- воспроизведении макроса @ (macro.lua) клавиша приходит с пустым typed; на это
-- время macro.lua поднимает M.replaying.
local tr = require("ru-layout.tr")

local M = {}

-- Флаг воспроизведения макроса: on_key переводит и клавиши из регистра макроса.
M.replaying = false
-- Следующая клавиша вводится буквально после Ctrl-V в ожидании символа замены.
local literal = false

local ns
local augroup
local rec_maps = {}

local DESC_REC = "ru-layout: перевод при записи макроса"

-- Есть ли клавиша среди левых частей пар пользовательского langmap: такие
-- клавиши Neovim переводит сам, обработчик их не трогает, чтобы не перевести
-- дважды. Остальные кириллические буквы переводит обработчик.
local function langmap_has(key)
  local lm = vim.o.langmap
  if lm == "" then
    return false
  end
  for entry in lm:gmatch("[^,]+") do
    local chars = {}
    for ch in entry:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
      chars[#chars + 1] = ch
    end
    local half = math.floor(#chars / 2)
    for i = 1, half do
      if chars[i] == key then
        return true
      end
    end
  end
  return false
end

-- no — normal с ожидающим оператором, ni — normal из `i` (одноразовая команда
-- `<C-o>`), v/V/\22 — visual, включая блочный; select (s) не переводится.
local function normal_like(mode)
  return mode == "n" or mode:sub(1, 2) == "no" or mode:sub(1, 2) == "ni" or mode == "v" or mode == "V" or mode == "\22"
end

-- Клавиша с одним Shift (`<S-В>`): Neovim 0.13 шлёт её как клавишу с
-- модификатором; переводим в заглавную латинскую букву той же клавиши.
local function shift_key(key)
  if key:byte(1) ~= 0x80 then
    return nil
  end
  local c = vim.fn.keytrans(key):match("^<S%-([^%-<>]+)>$")
  local us = c and tr.ru2us[c]
  if us and us:match("^%l$") then
    us = us:upper()
  end
  return us
end

function M.on_key(key, typed)
  if key == "\22" and vim.api.nvim_get_mode().mode == "R" then
    literal = true
    return
  end
  if literal then
    literal = false
    return
  end
  local us = tr.ru2us[key] or shift_key(key)
  if not us then
    return
  end
  if vim.fn.keytrans(key) == key and vim.fn.strchars(key) ~= 1 then
    return
  end
  if not normal_like(vim.api.nvim_get_mode().mode) then
    return
  end
  -- Клавишу, которую переводит пользовательский langmap, не переводим
  -- повторно: её переведёт Neovim. Остальные кириллические буквы переводит
  -- обработчик. Клавиши воспроизводимого макроса langmap не видит (langremap
  -- выключен), поэтому при replaying переводим их по таблице.
  if not M.replaying and langmap_has(key) then
    return
  end
  if not M.replaying and typed ~= key then
    return
  end
  vim.api.nvim_feedkeys(us, "int", false)
  return ""
end

local function raw_set(mode, lhs, rhs, opts)
  local ok, keymap = pcall(require, "ru-layout.keymap")
  return (ok and keymap.raw_set or vim.api.nvim_set_keymap)(mode, lhs, rhs, opts)
end

local function rec_delete()
  for _, e in ipairs(rec_maps) do
    local ok, keymap = pcall(require, "ru-layout.keymap")
    local del = ok and keymap.raw_del or vim.api.nvim_del_keymap
    pcall(del, e[1], e[2])
  end
  rec_maps = {}
end

-- При записи макроса переводим буквы привязками, а не on_key: тогда в регистр
-- попадает исходная кириллическая клавиша (как и при langmap), а команда
-- выполняется сразу; on_key на время записи видит уже латинскую клавишу.
-- Низкоуровневый ввод срабатывает после остатка очереди и нарушил бы порядок.
local function rec_install()
  rec_delete()
  for ru, us in pairs(tr.ru2us) do
    for _, m in ipairs({ "n", "x", "o" }) do
      if vim.fn.maparg(ru, m) == "" then
        raw_set(m, ru, us, { noremap = true, silent = true, desc = DESC_REC })
        rec_maps[#rec_maps + 1] = { m, ru }
      end
    end
  end
end

function M.install()
  M.replaying = false
  literal = false
  ns = vim.on_key(M.on_key, ns)
  augroup = vim.api.nvim_create_augroup("ru-layout.keys", { clear = true })
  vim.api.nvim_create_autocmd("RecordingEnter", {
    group = augroup,
    desc = "ru-layout: привязки перевода на время записи макроса",
    callback = rec_install,
  })
  vim.api.nvim_create_autocmd("RecordingLeave", {
    group = augroup,
    desc = "ru-layout: снять привязки перевода после записи макроса",
    callback = rec_delete,
  })
end

function M.uninstall()
  if ns then
    vim.on_key(nil, ns)
    ns = nil
  end
  if augroup then
    pcall(vim.api.nvim_del_augroup_by_id, augroup)
    augroup = nil
  end
  rec_delete()
end

return M
