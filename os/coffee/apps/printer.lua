local C = ...
local component, unicode = component, unicode
local v, theme, fs = C.v, C.theme, C.fs
local invoke = component.invoke

local WIDE, LINES = 164, 20 -- what a sheet holds
-- how wide the printer thinks the letters are; the others are 5
local thin = {}
for n, s in pairs {[1] = "!',.:;i|", [2] = "`l", [3] = " \"()*I[]t{}", [4] = "<>fk", [6] = "@~"} do for c in s:gmatch(".") do thin[c] = n end end
local function measure(t) local n = 0 for _, c in utf8.codes(t) do n = n + 1 + (c < 128 and thin[string.char(c)] or 5) end return n end
local function sub(t, a, b) if b < a then return "" end return unicode.sub(t, a, b) end
-- breaks a text into lines a sheet can hold
local function wrap(t, out)
  for l in (t:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
    l = l:gsub("\t", "  ")
    while measure(l) > WIDE do
      local n = unicode.len(l)
      while measure(sub(l, 1, n)) > WIDE do n = n - 1 end
      local at = n
      for i = n, math.max(1, n - 24), -1 do if sub(l, i, i) == " " then at = i break end end
      out[#out + 1] = {sub(l, 1, at):gsub("%s+$", ""), 0, "left"}
      l = sub(l, at + 1, unicode.len(l)):gsub("^%s+", "")
    end
    out[#out + 1] = {l, 0, "left"}
  end
  for _, l in ipairs(out) do l[1] = tostring(l[1]) end
  return out
end
local INK = {0x000000, 0xC0392B, 0xD9822B, 0x2E8B57, 0x2467C9, 0x7A3FB5, 0xC2478C, 0x6B7280}

return {name = "Принтер", color = 0x4A5C78, new = function(arg)
  local w = {w = 880, h = 640, fixed = true, every = 2, lines = {{"", 0, "left"}}, cur = 1, copies = 1, name = "", from = 0}
  local K, TOP = 2.35, 26 -- pixels for a unit of the printer's width

  local function printer() return component.list("openprinter", true)() end
  local function call(name, ...)
    local a = printer()
    if not a then return nil, "немає принтера" end
    local ok, r, why = pcall(invoke, a, name, ...)
    if not ok then return nil, tostring(r) end
    return r, why
  end
  local function line() return w.lines[w.cur] end
  local function go(n, at)
    w.cur = math.max(1, math.min(#w.lines, n))
    w.input = C.field {text = line()[1], limit = 400, changed = function() line()[1] = w.input.text end}
    if at then w.input.at = math.max(0, math.min(unicode.len(line()[1]), at)) end
    w.from = (w.cur - 1) // LINES
  end
  local function load(t, name) w.lines = wrap(t, {}) while #w.lines > 1 and w.lines[#w.lines][1] == "" do w.lines[#w.lines] = nil end w.name = name or "" go(1, 0) end
  local function empty() for _, l in ipairs(w.lines) do if l[1] ~= "" then return false end end return true end
  function w:receive(a) if type(a) == "table" and a.text then load(a.text, a.title) C.draw(self) end end
  go(1)
  if arg then if type(arg) == "table" and arg.text then load(arg.text, arg.title) end end

  local function failed(why)
    why = tostring(why)
    local t = {["print queue full"] = "Черга повна, зачекай", ["job exceeds 256 physical pages"] = "Забагато аркушів за один раз", ["book is full"] = "У книзі не лишилось місця"}
    if why:find("only support plain black") then why = "У книгу друкується лише чорний текст: зніми кольори" end
    C.message("Не друкується", t[why] or C.printerWhy(why))
  end
  local function start()
    local l = {}
    for i, q in ipairs(w.lines) do l[i] = {text = q[1], color = q[2], alignment = q[3]} end
    local id, why = call("print", {title = w.name, lines = l}, {copies = w.copies})
    if not id then failed(why) end
    C.draw(w)
  end
  -- a list of files to choose from
  local function choose(x, y, pattern, done)
    local home, l = fs.home(), {}
    local function look(dir, deep)
      for _, n in ipairs(invoke(home, "list", dir == "" and "/" or dir) or {}) do
        if n:sub(-1) == "/" then if deep < 2 and not (dir == "" and (n == "coffee/" or n == "apps/")) then look(dir .. n, deep + 1) end
        elseif #l < 14 then for p in pattern:gmatch("%S+") do if n:find(p) and dir .. n ~= "init.lua" then l[#l + 1] = {dir .. n, function() done(home, dir .. n) end} break end end end
      end
    end
    if home then look("", 0) end
    if #l == 0 then C.message("Немає файлів", "На диску не знайшлося нічого придатного") return end
    C.popup(x, y, l)
  end

  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    local pages = math.ceil(#self.lines / LINES)
    self.from = math.max(0, math.min(self.from, pages - 1))
    -- the sheet
    local sw, sh = WIDE * K + 48, height - 66
    local sx, sy, step = x + 16, y + 14, (sh - TOP * 2) / LINES
    v.fill(sx + 4, sy + 5, sw, sh, 0x000000, 0.25, 4)
    v.fill(sx, sy, sw, sh, 0xFBFAF6, 1, 4)
    self.sheet = {sx, sy, sw, sh}
    for i = 1, LINES do
      local n = i + self.from * LINES
      local l, ly = self.lines[n], sy + TOP + (i - 1) * step
      if l then
        local tx, tw = sx + 24, WIDE * K
        if n == self.cur then
          v.fill(sx + 8, ly - 2, sw - 16, step, 0xC8803C, 0.13, 5)
          self.input:paint(self, tx, ly + 2, tw, 15, l[2])
          v.clip(x, y, width, height)
        else
          local a = l[3] == "center" and (tw - v.textWidth(l[1], 15)) / 2 or l[3] == "right" and tw - v.textWidth(l[1], 15) or 0
          if l[1] ~= "" then v.text(tx + math.max(0, a), ly + 2, C.fit(l[1], tw, 15), l[2], 15) end
          C.hit(self, sx, ly - 2, sw, step, function(_, mx)
            go(n)
            C.draw(self)
            self.input:to(mx - math.max(0, a))
            self.input.held = true
            C.draw(self)
          end)
        end
        if measure(l[1]) > WIDE then v.fill(sx + sw - 12, ly, 5, step - 4, theme.red, 1, 2) end
      end
    end
    local by = y + height - 42
    C.press(self, sx, by, 40, 32, "‹", function() self.from = self.from - 1 go(math.max(1, self.from * LINES + 1), 0) C.draw(self) end, theme.title)
    C.middle(sx + 44, by, 130, 32, "Аркуш " .. self.from + 1 .. " з " .. pages, theme.text, 15)
    C.press(self, sx + 178, by, 40, 32, "›", function() if self.from < pages - 1 then go((self.from + 1) * LINES + 1, 0) C.draw(self) end end, theme.title)
    C.press(self, sx + sw - 180, by, 180, 32, "Очистити", function() self.lines, self.name = {{"", 0, "left"}}, "" go(1) C.draw(self) end, theme.title)

    -- the printer
    local px, pw = sx + sw + 22, width - sw - 54
    local s = call("supplies")
    v.fill(px, y + 14, pw, 112, theme.title, 1, 12)
    if not s then
      v.text(px + 16, y + 26, "Принтера немає", theme.text, 18, "bold")
      v.text(px + 16, y + 56, "Постав принтер документів впритул до", theme.dim, 14)
      v.text(px + 16, y + 76, "комп'ютера або з'єднай їх кабелем", theme.dim, 14)
      v.text(px + 16, y + 96, "OpenComputers", theme.dim, 14)
    else
      local sheets, what = s.paper, "Папір"
      if s.bookPages > 0 then sheets, what = s.bookPages, "Книга, сторінок" elseif s.nameTags > 0 then sheets, what = s.nameTags, "Бірки" elseif s.emptyMaps > 0 then sheets, what = s.emptyMaps, "Карти" end
      for i, q in ipairs {{what, sheets, 0xE8ECF2, 1}, {"Чорне чорнило", s.blackInk, 0x2A2A30, 1}, {"Кольорове чорнило", s.colorInk, 0xC94F8D, 0}, {"Місць у лотку", s.outputFree, 0x4FB477, 1}} do
        local ry = y + 22 + (i - 1) * 25
        v.circle(px + 20, ry + 10, 6, q[3]) v.outline(px + 14, ry + 4, 12, 12, theme.dim, 1, 6)
        v.text(px + 36, ry + 1, q[1], theme.text, 15)
        local t = tostring(math.floor(q[2]))
        v.text(px + pw - 16 - v.textWidth(t, 15, "bold"), ry + 1, t, q[2] < q[4] and theme.red or theme.text, 15, "bold")
      end
    end

    -- the line that is being written
    local ry = y + 138
    for i, c in ipairs(INK) do
      local cx = px + 14 + (i - 1) * 30
      if line()[2] == c then v.circle(cx, ry + 14, 14, theme.text, 0.35) end
      v.circle(cx, ry + 14, 10, c)
      v.outline(cx - 10, ry + 4, 20, 20, 0xFFFFFF, 1, 10, 0.4)
      C.hit(self, cx - 14, ry, 28, 28, function() line()[2] = c C.draw(self) end)
    end
    for i, a in ipairs {"left", "center", "right"} do
      local bx = px + pw - 114 + (i - 1) * 39
      v.fill(bx, ry - 1, 35, 30, line()[3] == a and theme.accent or theme.title, 1, 8)
      for k = 0, 2 do local lw = k == 1 and 11 or 19 v.fill(bx + 8 + (i - 1) * (19 - lw) / 2, ry + 6 + k * 6, lw, 2, line()[3] == a and 0xFFFFFF or theme.text) end
      C.hit(self, bx, ry - 1, 35, 30, function() line()[3] = a C.draw(self) end)
    end
    ry = ry + 42
    local half = (pw - 8) / 2
    C.press(self, px, ry, half, 34, "Відкрити файл", function(_, mx, my)
      local ax, ay = C.at(self, mx, my)
      choose(ax, ay, "%.txt$ %.md$ %.lua$ %.log$ %.cfg$", function(d, p) load(fs.read(d, p) or "", p:match("([^/]*)%.%w+$")) C.draw(self) end)
    end, theme.title)
    C.press(self, px + half + 8, ry, half, 34, "Сканувати", function()
      local d, why = call("scan")
      if type(d) ~= "table" then C.message("Не сканується", tostring(why):find("empty") and "Поклади надрукований аркуш або книгу в слот сканера" or tostring(why)) return end
      local l = {}
      for _, p in ipairs(d.pages or {}) do
        if p.lines then for _, q in ipairs(p.lines) do l[#l + 1] = {q.text or "", math.floor(q.color or 0), q.alignment or "left"} end else wrap(p.text or "", l) end
      end
      self.lines, self.name = #l > 0 and l or {{"", 0, "left"}}, d.title or ""
      go(1, 0)
      C.draw(self)
    end, theme.title)
    ry = ry + 42
    C.press(self, px, ry, pw, 34, C.fit(self.name == "" and "Назва аркуша: немає" or "Назва: " .. self.name, pw - 30, 16, "bold"), function()
      C.ask {title = "Назва", text = "Як підписати аркуш:", input = self.name, done = function(t) self.name = unicode.sub(t, 1, 60) C.draw(self) end}
    end, theme.title)
    ry = ry + 42
    C.press(self, px, ry, 38, 42, "−", function() self.copies = math.max(1, self.copies - 1) C.draw(self) end, theme.title)
    C.middle(px + 40, ry, 44, 42, tostring(self.copies), theme.text, 18, "bold")
    C.press(self, px + 86, ry, 38, 42, "+", function() self.copies = math.min(64, self.copies + 1) C.draw(self) end, theme.title)
    C.press(self, px + 132, ry, pw - 132, 42, "Друкувати", start, (not s or empty()) and theme.line or nil)
    ry = ry + 50
    C.press(self, px, ry, half, 34, "Бірка", function()
      C.ask {title = "Бірка", text = "Поклади в принтер бірки. Що написати?", input = "", ok = "Друкувати", done = function(t)
        if not t:find("%S") then return end
        local id, why = call("printLabel", t, {copies = self.copies})
        if not id then failed(why) end
        C.draw(self)
      end}
    end, theme.title)
    C.press(self, px + half + 8, ry, half, 34, "Картинка", function(_, mx, my)
      local ax, ay = C.at(self, mx, my)
      choose(ax, ay, "%.jpe?g$ %.png$", function(d, p)
        C.ask {title = "Картинка на карті", text = "Друкує «" .. p:match("[^/]*$") .. "» на порожній карті: її можна повісити в рамку. Потрібні порожні карти й 20 кольорового чорнила.", ok = "Друкувати", done = function()
          local id, why = call("printImage", fs.read(d, p) or "", {title = p:match("([^/]*)%.%w+$"), copies = self.copies})
          if not id then failed(why) end
          C.draw(self)
        end}
      end)
    end, theme.title)

    -- the queue
    ry = ry + 46
    local q = s and call("queue") or {}
    v.text(px, ry, #q > 0 and "Черга" or "Черга порожня", theme.dim, 14, "bold")
    ry = ry + 22
    for i, j in ipairs(q) do
      if ry + 46 > y + height then break end
      v.fill(px, ry, pw, 42, theme.title, 1, 9)
      local part = math.max(0, math.min(1, (j.progress or 0) / 100))
      if part > 0.02 then v.fill(px, ry, pw * part, 42, theme.accent, 0.3, 9) end
      local t = (j.title or j.label or "") ~= "" and (j.title or j.label) or "Без назви"
      v.text(px + 12, ry + 4, C.fit(t, pw - 60, 15), theme.text, 15)
      v.text(px + 12, ry + 23, j.state == "blocked" and C.printerWhy(j.reason) or j.state == "printing" and string.format("аркуш %d з %d", math.min(j.pagesTotal, j.pagesComplete + 1), j.pagesTotal) or "чекає", j.state == "blocked" and theme.red or theme.dim, 13)
      local cx = px + pw - 20
      v.line(cx - 5, ry + 16, cx + 5, ry + 26, theme.dim, 2) v.line(cx + 5, ry + 16, cx - 5, ry + 26, theme.dim, 2)
      C.hit(self, cx - 15, ry, 32, 42, function() call("cancel", j.id) C.draw(self) end)
      ry = ry + 48
    end
  end

  function w:char(c)
    self.input:char(c)
    -- a line that has become too long goes on in the next one
    local q = line()
    local n = unicode.len(q[1])
    if self.input.at == n and measure(q[1]) > WIDE and #self.lines < 1280 then
      local at = n - 1
      for i = n - 1, math.max(2, n - 24), -1 do if sub(q[1], i, i) == " " then at = i break end end
      local rest = sub(q[1], at + 1, n)
      q[1] = sub(q[1], 1, at):gsub("%s+$", "")
      table.insert(self.lines, self.cur + 1, {rest, q[2], q[3]})
      go(self.cur + 1)
    end
    C.draw(self)
  end
  function w:paste(t)
    local l = {}
    for p in (t:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do l[#l + 1] = p end
    if #l <= 1 then self.input:paste(t) C.draw(self) return end
    local q, at = line(), self.input.at
    local rest = sub(q[1], at + 1, unicode.len(q[1]))
    local new = wrap(sub(q[1], 1, at) .. t .. rest, {})
    table.remove(self.lines, self.cur)
    for i, k in ipairs(new) do k[2], k[3] = q[2], q[3] table.insert(self.lines, self.cur + i - 1, k) end
    go(self.cur + #new - 1)
    C.draw(self)
  end
  function w:key(k, mods)
    local q, at, n = line(), self.input.at, unicode.len(line()[1])
    if k == 257 or k == 335 then
      if #self.lines >= 1280 then return end
      local rest = sub(q[1], at + 1, n)
      q[1] = sub(q[1], 1, at)
      table.insert(self.lines, self.cur + 1, {rest, q[2], q[3]})
      go(self.cur + 1, 0)
    elseif k == 259 and at == 0 and not self.input:pick() then
      if self.cur == 1 then return end
      local p = self.lines[self.cur - 1]
      local len = unicode.len(p[1])
      p[1] = p[1] .. q[1]
      table.remove(self.lines, self.cur)
      go(self.cur - 1, len)
    elseif k == 261 and at == n and not self.input:pick() then
      if not self.lines[self.cur + 1] then return end
      q[1] = q[1] .. table.remove(self.lines, self.cur + 1)[1]
      go(self.cur, at)
    elseif k == 265 then if self.cur > 1 then go(self.cur - 1, at) end
    elseif k == 264 then if self.cur < #self.lines then go(self.cur + 1, at) end
    elseif not self.input:key(k, mods) then return end
    C.draw(self)
  end
  function w:scroll(d)
    local p = math.max(0, math.min(math.ceil(#self.lines / LINES) - 1, self.from - d))
    if p ~= self.from then go(p * LINES + 1, 0) C.draw(self) end
  end
  return w
end}
