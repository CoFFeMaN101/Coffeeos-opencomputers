local C = ...
local v, theme = C.v, C.theme

-- icon, name, one line, and what the mod has to know for it; opens by itself once after an update
local NEW = {
  {"spider", "Павук", "Новий пасьянс на 1, 2 або 4 масті."},
  {"surge", "Кролик Сьордж", "Нова гра: петлі, труби й вода.", "games"},
  {"cellar", "Підвал", "Плавно, чітко й легше для очей.", "games"},
  {"guard", "Охорона", "У журналі видно, хто пробував відкрити замкнене."},
}
local HELLO = {
  {"store", "Магазин", "Програми та ігри на будь-який смак."},
  {"energy", "Пристрої", "Генератори, сховища й реактори бази на одному екрані."},
  {"web", "Браузер і радіо", "Сайти, відео й музика просто у світі."},
  {"settings", "Налаштування", "Шпалери, тема, пароль та оновлення системи."},
}
-- only what comes with the system itself: blocks and items come with the mod
local OLD = {
  {"2.57", "Виправлення шахів і шашок, новий «Підвал»."},
  {"2.56", "Нова зброя в «Підвалі», виправлення «Радіо»."},
  {"2.55", "Плавніші ігри, нічия в шашках, підказки в більярді."},
  {"2.54", "Тринадцять нових ігор, гра з другом."},
  {"2.53", "Виправлення робочого столу."},
  {"2.52", "Нові можливості «Робота», покращення роботи турелей, зупинка реактора."},
  {"2.51", "Нові складності «Сапера», кошик і резервна копія."},
  {"2.5", "Керування роботом, каталог радіо, «Редактор» замість «Принтера», ігри на весь екран."},
  {"2.3", "Нові програми «Голограма» та «3D-принтер», друк на папері."},
  {"2.2", "Сім нових ігор. Годинник, Конвертер, Диспетчер і Піаніно."},
  {"2.1", "Програма «Захист» і система тривоги."},
  {"2.0", "Програми «Робот» і «Геоаналізатор». Підтримка Botania, Draconic Evolution і Galacticraft."},
  {"1.x", "Дім, Радар, Голограма, склад і реактор. Оновлення через інтернет."},
}

return {name = "Що нового", color = 0xE07A45, hidden = true, icon = function(x, y, size) C.icon("news", x, y, size) end, new = function(arg)
  local hello, past = arg == "hello", false
  local items = {}
  for _, s in ipairs(hello and HELLO or NEW) do if not s[4] or C.can(s[4]) then items[#items + 1] = s end end
  local ROW = 74
  local w = {w = 720, h = (hello and 292 or 222) + #items * ROW, least = {480, 360}, center = true, top = 0, title = hello and "Вітання" or nil}
  local function wrap(t, width)
    local l, now = {}, ""
    for word in t:gmatch("%S+") do
      local n = now == "" and word or now .. " " .. word
      if v.textWidth(n, 15) > width and now ~= "" then l[#l + 1], now = now, word else now = n end
    end
    l[#l + 1] = now
    return l
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    local room = height - 62
    v.clip(x, y, width, room)
    local cy = y + 24 - self.top
    if hello then
      v.fill(x + 26, cy + 17, 40, 34, theme.accent, 1, 9)
      v.outline(x + 58, cy + 23, 20, 20, theme.accent, 5, 10)
      for i = 0, 2 do v.line(x + 35 + i * 11, cy, x + 35 + i * 11, cy + 9, theme.accent, 4) end
      cy = cy + 70
    end
    v.text(x + 26, cy, hello and "Вітаємо в CoffeeOS" or past and "Минулі версії" or "CoffeeOS " .. C.version:gsub("(%d)0$", "%1"), theme.text, 28, "bold")
    if not past then v.text(x + 26, cy + 38, hello and "Кілька речей, з яких варто почати." or "Систему оновлено.", theme.dim, 16) end
    cy = cy + (past and 52 or 72)
    if past then
      for _, o in ipairs(OLD) do
        v.text(x + 26, cy, o[1], theme.accent2, 16, "bold")
        for _, t in ipairs(wrap(o[2], width - 110)) do v.text(x + 74, cy + 1, t, theme.text, 15) cy = cy + 21 end
        cy = cy + 14
      end
    else
      for i, s in ipairs(items) do
        if i > 1 then v.line(x + 26, cy, x + width - 26, cy, theme.line, 1) end
        C.icon(s[1], x + 26, cy + 15, 44)
        v.text(x + 86, cy + 16, s[2], theme.text, 17, "bold")
        v.text(x + 86, cy + 39, C.fit(s[3], width - 112, 15), theme.dim, 15)
        cy = cy + ROW
      end
    end
    self.most = math.max(0, cy + self.top - (y + room))
    v.clip()
    v.line(x, y + room, x + width, y + room, theme.line, 1)
    local by = y + room + 12
    C.press(self, x + width - 146, by, 130, 38, hello and "Почати" or "Готово", function() C.close(self) end, theme.accent, 0xFFFFFF)
    if hello then C.press(self, x + width - 302, by, 146, 38, "До магазину", function() C.close(self) C.open("store") end, theme.title, theme.text)
    else C.press(self, x + 16, by, 156, 38, past and "Назад" or "Минулі версії", function() past, self.top = not past, 0 C.draw(self) end, theme.title, theme.text) end
  end
  function w:scroll(d) self.top = math.max(0, math.min(self.most or 0, self.top - d * 60)) C.draw(self) end
  return w
end}
