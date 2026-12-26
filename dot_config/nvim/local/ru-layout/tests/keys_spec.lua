-- Перевод одиночных кириллических букв без langmap (ru-layout.keys): в
-- normal/visual/operator-pending буква заменяется латинской парой до встроенных
-- команд и команд с продолжением, в insert не переводится, пользовательский
-- langmap не затирается и не удваивает перевод.
-- Запуск: cd <корень плагина> && nvim --headless --clean -u NONE -l tests/keys_spec.lua
local here = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h")
local D = dofile(here .. "/harness/drv.lua")

D.start({ hypr = "ru" })
D.lua([[
  require("ru-layout.keymap").install()
  require("ru-layout").setup()
  local L = require("ru-layout.layout")
  vim.wait(2 ^ 31 - 1, function() return L.get() == "ru" end, 1)
]])

D.check("langmap после setup пуст", "", D.lua("return vim.o.langmap"))

D.case("вв = dd", "вв", { "вторая" }, D.lines, { lines = { "строка", "вторая" } })
D.case("вц = dw в normal", "вц", { "def" }, D.lines, { lines = { "abc def" } })
D.case("о = j", "о", 2, function()
  return D.cursor()[1]
end, { lines = { "один", "два" } })
D.case("пп = gg", "пп", { 1, 0 }, D.cursor, {
  lines = { "1", "2", "3" },
  cur = { 3, 0 },
})
D.case("аф = fa", "аф", { 1, 4 }, D.cursor, {
  lines = { "zzz a" },
  cur = { 1, 0 },
})
D.case("пв = gd", "пв", { 1, 0 }, D.cursor, {
  lines = { "foo", "foo" },
  cur = { 2, 0 },
})
D.case("ьф = ma (метка a)", "ьф", { 0, 1, 2, 0 }, function()
  return D.lua("return vim.fn.getpos(\"'a'\")")
end, { lines = { "abc" }, cur = { 1, 1 } })
D.case('Эф = "a (регистр a)', "Эфp", { "REG" }, D.lines, {
  lines = { "" },
  pre = 'vim.fn.setreg("a", "REG")',
})
D.case("Ф = A (заглавная даёт Shift)", "Ф!", { "abc!" }, D.lines, { lines = { "abc" } })
D.case("ф = a (строчная)", "ф!", { "a!bc" }, D.lines, { lines = { "abc" } })
D.case("dц = dw в operator-pending", "dц", { "def" }, D.lines, { lines = { "abc def" } })
D.case(
  "В = D (верхний регистр сохранён)",
  "В",
  { "" },
  D.lines,
  { lines = { "abc def" }, cur = { 1, 0 } }
)
D.case('Эфнн = "ayy', "Эфнн", "строка\n", function()
  return D.lua("return vim.fn.getreg('a')")
end, { lines = { "строка", "вторая" } })
D.case("fв = fd", "fв", { 1, 4 }, D.cursor, {
  lines = { "abc d e" },
  cur = { 1, 0 },
})
D.case("tф = ta", "tф", { 1, 3 }, D.cursor, {
  lines = { "zzz a" },
  cur = { 1, 0 },
})
D.case("Fф = Fa", "Fф", { 1, 0 }, D.cursor, {
  lines = { "abc def" },
  cur = { 1, 5 },
})
D.case("Tф = Ta", "Tф", { 1, 1 }, D.cursor, {
  lines = { "abc def" },
  cur = { 1, 5 },
})
D.case("mв и 'в (метка d)", "mвl'в", 0, function()
  return D.cursor()[2]
end, { lines = { "abc" }, cur = { 1, 0 } })
D.case("mфG`ф (переход по метке)", "mфG`ф", { 1, 3 }, D.cursor, {
  lines = { "abcdef", "def", "ghi" },
  cur = { 1, 3 },
})
D.case("ъъ = ]] (следующая секция)", "ъъ", { 3, 0 }, D.cursor, {
  lines = { "a", "b", "{", "d" },
  cur = { 1, 0 },
})
D.case("хх = [[ (предыдущая секция)", "хх", { 3, 0 }, D.cursor, {
  lines = { "a", "b", "{", "d" },
  cur = { 4, 0 },
})
D.case("vв удаляет выделение", "vв", { "bcdef" }, D.lines, { lines = { "abcdef" } })
D.case("vо = vj в visual", "vоd", { "ef" }, D.lines, {
  lines = { "abc", "def" },
  cur = { 1, 0 },
})
D.case(
  "русский текст в insert не переводится",
  "iх ъ ж э б ю Э .<Esc>",
  { "х ъ ж э б ю Э ." },
  D.lines,
  {
    lines = { "" },
  }
)

-- Команда q с кириллическим именем регистра: запись в регистр a.
D.reset({ "abc" }, { 1, 0 })
D.lua([[vim.fn.setreg("a", "")]])
D.input("qфxq")
D.sync()
D.row(
  "qф = qa: запись в регистр a",
  "qфxq",
  { { "bc" }, "x" },
  { D.lines(), D.lua("return vim.fn.getreg('a')") }
)

-- Команды с продолжением z: 50 строк, чтобы выделить верхнюю строку окна.
local many = {}
for i = 1, 50 do
  many[i] = tostring(i)
end
D.case("zе = zt (строка курсора наверху)", "zе", 50, function()
  return D.lua("return vim.fn.winsaveview().topline")
end, { lines = many, cur = { 50, 0 } })

-- Приоритет привязок пользователя: дубль keymap на gcc и grn срабатывает до
-- обработчика; снятие привязки возвращает перевод, повторная установка — дубль.
D.lua([[
  _G.HITS = 0
  vim.keymap.set("n", "gcc", function() _G.HITS = _G.HITS + 1 end)
  vim.keymap.set("n", "grn", function() _G.HITS = _G.HITS + 10 end)
]])
D.reset({ "abc" }, { 1, 0 })
D.input("псс")
D.sync()
D.check("псс = gcc (приоритет привязки gcc)", 1, D.lua("return _G.HITS"))
D.reset({ "abc" }, { 1, 0 })
D.input("пкт")
D.sync()
D.check("пкт = grn (приоритет привязки grn)", 11, D.lua("return _G.HITS"))
D.lua([[vim.keymap.del("n", "gcc")]])
D.reset({ "abc" }, { 1, 0 })
D.input("псс")
D.sync()
D.check("после снятия gcc псс не вызывает привязку", 11, D.lua("return _G.HITS"))
D.lua([[vim.keymap.set("n", "gcc", function() _G.HITS = _G.HITS + 1 end)]])
D.reset({ "abc" }, { 1, 0 })
D.input("псс")
D.sync()
D.check(
  "после повторной установки gcc псс снова вызывает привязку",
  12,
  D.lua("return _G.HITS")
)
D.lua([[vim.keymap.del("n", "gcc"); vim.keymap.del("n", "grn")]])

-- r — встроенная команда, читающая аргумент мимо on_key: точечная обёртка
-- rchar.lua переводит замену над латинской буквой и оставляет буквальный <C-v>.
D.case("rв = rd по правилу rchar", "rв", { "dbc" }, D.lines, { lines = { "abc" } })
D.case("r<C-v>ф — буквально", "r<C-v>ф", { "фbc" }, D.lines, { lines = { "abc" } })

-- Пользовательский langmap не затирается и не удваивает перевод: Neovim сам
-- переводит «в» в «z» до привязок, поэтому «вв» — это «zz», а не «dd»; прочие
-- кириллические буквы, которых нет в langmap, переводит обработчик.
D.lua('vim.o.langmap = "вz,ВZ"')
D.lua('require("ru-layout").setup()')
D.check("пользовательский langmap сохранён", "вz,ВZ", D.lua("return vim.o.langmap"))
D.case(
  "чужой langmap без двойного перевода",
  "вв",
  { "строка", "вторая" },
  D.lines,
  {
    lines = { "строка", "вторая" },
  }
)
D.case(
  "не переведённая langmap буква переводится обработчиком",
  "ф!",
  { "a!bc" },
  D.lines,
  {
    lines = { "abc" },
  }
)

-- Z — встроенная команда с продолжением: ZЯ = ZZ (сохранение и выход).
D.stop()
local tmp = vim.fn.tempname() .. ".txt"
vim.fn.writefile({ "old" }, tmp)
D.start({})
D.lua([[require("ru-layout").setup()]])
D.lua(
  [[
  local path = ...
  vim.cmd("edit " .. vim.fn.fnameescape(path))
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "new" })
  vim.bo.modified = true
]],
  tmp
)
D.input("ZЯ")
local code = vim.fn.jobwait({ D.ch }, 5000)[1]
D.row(
  "ZЯ = ZZ сохраняет файл и закрывает Neovim",
  "ZЯ",
  { 0, { "new" } },
  { code, vim.fn.readfile(tmp) }
)
D.ch = nil
D.stop()
os.remove(tmp)
D.finish()
