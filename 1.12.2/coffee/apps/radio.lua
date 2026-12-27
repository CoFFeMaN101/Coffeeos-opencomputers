local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local FILE = "coffee/radio.txt"

return {name = "Радіо", color = 0xC94F8D, new = function()
  local w = {w = 480, h = 640, fixed = true, every = 1, top = 0, at = 1}
  local list = {}

  local function save()
    local l = {}
    for _, s in ipairs(list) do l[#l + 1] = s[1]:gsub("[\t\n]", " ") .. "\t" .. s[2] end
    local ok, why = fs.write(fs.home(), FILE, "all\n" .. table.concat(l, "\n"))
    if not ok then C.message("Не збереглося", why) end
  end
  local function restore() for _, s in ipairs(C.stations or {}) do list[#list + 1] = {s[1], s[2]} end end
  do
    local text = fs.read(fs.home(), FILE)
    for l in (text or ""):gmatch("[^\n]+") do local n, u = l:match("^(.-)\t(.+)$") if u then list[#list + 1] = {n, u} end end
    -- the file of the version before had only the stations the player had added
    if not text or text:sub(1, 4) ~= "all\n" then restore() end
  end
  local loud = math.max(0, math.min(100, tonumber(C.settings.radio) or 70))

  local function stop() if w.id then pcall(v.webClose, w.id) end w.id, w.live, w.since = nil, nil, nil end
  local function volume() if w.id then v.webDo(w.id, "volume", tostring(loud / 100)) end end
  -- guest: a station of the catalogue that is only listened to
  -- near: the part of the catalogue it was picked from, where back and next go
  local guest, catalog, near
  local function now() return guest or list[w.at] end
  local function play(i, q)
    stop()
    guest = q
    if not q and #list == 0 then return end
    if not q then w.at = (i - 1) % #list + 1 end
    -- the page of a station has nothing to look at, so it lies far off the screen; only its sound is needed
    local id = v.webOpen(w.layer, 0, -5000, 64, 64, now()[2]:gsub("#.*", "") .. "#radio", C.user() or "")
    if not id then C.message("Радіо не грає", "Його вмикає гра гравця біля комп'ютера, а поряд нікого немає") return end
    w.id, w.since, w.fail, w.push, w.song = id, computer.uptime(), nil, nil, nil
    volume()
  end
  local function toggle() if w.id then stop() else play(w.at, guest) end C.draw(w) if catalog then C.draw(catalog) end end
  -- through the list that the station has come from: the catalogue or the own one
  local function step(d)
    if guest and near and #near > 0 then
      local at = d > 0 and 0 or 1
      for i, q in ipairs(near) do if q[2] == guest[2] then at = i end end
      local q = near[(at + d - 1) % #near + 1]
      if w.id or w.fail then play(1, q) else guest = q end
      if catalog then C.draw(catalog) end
    elseif w.id or w.fail then guest = nil play(w.at + d)
    elseif #list > 0 then guest = nil w.at = (w.at + d - 1) % #list + 1 end
    C.draw(w)
  end
  local function setLoud(n) loud = math.floor(math.max(0, math.min(100, n)) + 0.5) volume() C.draw(w) end
  local function keep() if tostring(loud) ~= C.settings.radio then C.settings.radio = tostring(loud) C.saveSettings() end end

  -- on the bar, while the window is put away
  function w:mini()
    return {on = self.id ~= nil, loud = loud, toggle = toggle, next = function() step(1) end, back = function() step(-1) end, volume = function(n) setLoud(n) keep() end,
      text = self.fail or self.id and self.live and self.song or now() and now()[1] or "Радіо"}
  end
  function w:playing() return self.id ~= nil and self.live end
  function w:web(id, what, value)
    if id ~= self.id then return false end
    if what == "gone" then stop() self.fail = "Браузер закрився" C.draw(self)
    elseif what == "sound" then self.live = value ~= "" if self.live then self.fail = nil volume() end C.draw(self)
    elseif what == "title" then self.song = value ~= "" and value or nil C.draw(self)
    elseif what == "error" then stop() self.fail = value C.draw(self) end
    if self.min then C.bar() end
    if catalog and guest then C.draw(catalog) end
    return true
  end
  function w:closed() keep() stop() if catalog then local c = catalog catalog = nil C.close(c) end end
  function w:lost() self.id, self.live, self.since = nil, nil, nil end

  local function edit(i, x, y)
    local s = list[i]
    local function move(d)
      local now = list[w.at]
      list[i], list[i + d] = list[i + d], list[i]
      for k, q in ipairs(list) do if q == now then w.at = k end end
      save() C.draw(w)
    end
    C.popup(x, y, {
      {"Змінити назву", function() C.ask {title = "Назва станції", text = "Нова назва:", input = s[1], done = function(t) if t:find("%S") then s[1] = t save() C.draw(w) end end} end},
      {"Змінити адресу", function() C.ask {title = "Адреса потоку", text = "Пряма адреса (не сторінка сайту):", input = s[2], done = function(t)
        if not t:find("^https?://.+%..+") then C.message("Не та адреса", "Вона має починатися з https://") return end
        s[2] = t save()
        if w.id and now() == s then play(w.at) end
        C.draw(w)
      end} end},
      {"Вище", i > 1 and function() move(-1) end or nil},
      {"Нижче", i < #list and function() move(1) end or nil},
      false,
      {"Видалити", function()
        if i == w.at and not guest then stop() end
        table.remove(list, i)
        if w.at > i or w.at > #list then w.at = math.max(1, w.at - 1) end
        save() C.draw(w)
      end, red = true},
    })
  end
  local function add()
    C.ask {title = "Нова станція", text = "Пряма адреса потоку (зазвичай закінчується на .mp3, .aac або /stream):", input = "https://", ok = "Далі", done = function(u)
      if not u:find("^https?://.+%..+") then C.message("Не та адреса", "Вона має починатися з https://") return end
      C.ask {title = "Нова станція", text = "Назва:", input = "", done = function(n) list[#list + 1] = {n:find("%S") and n or u, u} save() w.top = #list C.draw(w) end}
    end}
  end

  -- the stations that are kept on GitHub: listen to one, or take it into the own list
  local ONLINE
  ONLINE = {id = "stations", name = "Станції з мережі", hidden = true, color = 0xC94F8D, icon = function(x, y, size) C.icon("radio", x, y, size) end, new = function()
    local c = {w = 660, h = 640, least = {520, 340}, top = 0}
    local tabs, tab, note, rows = nil, 1, nil, {}
    local opened, words = {}, ""
    local unicode = unicode
    local function has(u) for _, s in ipairs(list) do if s[2] == u then return true end end end
    -- the stations of the tab, or those of them that were looked for, with no regard to what is folded
    local function around()
      local l, ws = {}, {}
      for q in unicode.lower(words):gmatch("%S+") do ws[#ws + 1] = q end
      for _, g in ipairs(tabs and tabs[tab] or {}) do for _, q in ipairs(g) do
        local fits = true
        for _, x in ipairs(ws) do if not q.find:find(x, 1, true) then fits = false break end end
        if fits then l[#l + 1] = {q[1], q[2]} end
      end end
      return l
    end
    -- what is seen: the groups of the tab, long tabs folded; or everything with the words that are looked for
    local function look()
      rows = {}
      local t = tabs and tabs[tab]
      if not t then return end
      local w = {}
      for q in unicode.lower(words):gmatch("%S+") do w[#w + 1] = q end
      local fold = #w == 0 and t.count > 60
      for _, g in ipairs(t) do
        local open = not fold or opened[t.name .. g.name]
        local head, found = {head = g.name, fold = fold, open = open, key = t.name .. g.name, count = #g}, 0
        rows[#rows + 1] = head
        for _, q in ipairs(g) do
          local fits = open
          for _, x in ipairs(w) do if not q.find:find(x, 1, true) then fits = false break end end
          if fits then rows[#rows + 1], found = q, found + 1 end
        end
        if #w > 0 then if found == 0 then rows[#rows] = nil else head.count = found end end
      end
    end
    local function load_()
      tabs, note = nil, "Завантажую список…"
      C.draw(c)
      C.online("stations.txt", function(text)
        local all, t, g, n = {}, nil, nil, 0
        for line in text:gmatch("[^\r\n]+") do
          local name = line:match("^@(.+)$")
          if name then t, g = {name = name, count = 0}, nil all[#all + 1] = t
          elseif line:sub(1, 1) ~= "#" then
            local group, title, u, genre = line:match("^([^\t]+)\t([^\t]+)\t(https?://[^%s]+)\t?(.*)$")
            if u and n < 3000 then
              n = n + 1
              if not t then t = {name = "Станції", count = 0} all[#all + 1] = t end
              if not g or g.name ~= group then g = {name = group} t[#t + 1] = g end
              g[#g + 1] = {title, u, genre ~= "" and genre or nil, find = unicode.lower(title .. " " .. genre .. " " .. group)}
              t.count = t.count + 1
            end
          end
          if n % 100 == 99 then coroutine.yield() end
        end
        tabs, note = all, #all == 0 and "Список порожній" or nil
        tab = math.min(tab, math.max(1, #all))
        look()
        if c.layer then C.draw(c) end
      end, function(why) note = why if c.layer then C.draw(c) end end)
    end
    c.line = C.field {text = "", limit = 60, changed = function() words, c.top = c.line.text, 0 look() end}
    function c:char(q) self.line:char(q) C.draw(self) end
    function c:paste(q) self.line:paste(q) C.draw(self) end
    function c:paint(x, y, width, height)
      height = height - 12
      v.fill(x, y, width, height, theme.window)
      v.fill(x, y + height - 12, width, 24, theme.window, 1, 12)
      local tx = x + 14
      for i, t in ipairs(tabs or {}) do
        local tw = v.textWidth(t.name, 15, "bold") + 26
        if tx + tw > x + width - 14 then break end
        C.press(self, tx, y + 10, tw, 32, t.name, function() tab, self.top = i, 0 look() C.draw(self) end, i == tab and theme.accent or theme.title, i == tab and 0xFFFFFF or theme.text)
        tx = tx + tw + 8
      end
      -- the search
      v.fill(x + 14, y + 50, width - 142, 34, theme.field, 1, 9)
      v.outline(x + 26, y + 60, 12, 12, theme.dim, 2, 6) v.line(x + 36, y + 70, x + 41, y + 75, theme.dim, 2)
      if words == "" then v.text(x + 56, y + 57, "Назва, жанр або країна", theme.dim, 15) end
      self.line:paint(self, x + 52, y + 57, width - 220, 16)
      if words ~= "" then
        local cx = x + width - 150
        v.line(cx, y + 62, cx + 9, y + 71, theme.dim, 2) v.line(cx + 9, y + 62, cx, y + 71, theme.dim, 2)
        C.hit(self, cx - 10, y + 50, 30, 34, function() self.line:set("") words, self.top = "", 0 look() C.draw(self) end)
      end
      C.press(self, x + width - 120, y + 50, 106, 34, "Оновити", load_, theme.title, theme.text)
      if not tabs then C.middle(x + 20, y + 90, width - 40, height - 150, C.fit(note or "", width - 60, 16), theme.dim, 16) return end
      if #rows == 0 then C.middle(x + 20, y + 90, width - 40, height - 150, note or "Нічого не знайшлося", theme.dim, 16) end
      local ly, H = y + 94, 40
      local n = (height - 106) // H
      self.most = math.max(0, #rows - n)
      self.top = math.max(0, math.min(self.top, self.most))
      for i = 1, math.min(n, #rows) do
        local q, ry = rows[i + self.top], ly + (i - 1) * H
        if q.head then
          if q.fold then
            v.fill(x + 14, ry, width - 28, H - 5, theme.title, 0.55, 9)
            if q.open then v.polygon(theme.accent2, 1, x + 27, ry + 14, x + 41, ry + 14, x + 34, ry + 23) else v.polygon(theme.accent2, 1, x + 30, ry + 11, x + 39, ry + 18, x + 30, ry + 25) end
            v.text(x + 54, ry + 8, q.head, theme.text, 16, "bold")
            C.hit(self, x + 14, ry, width - 28, H - 5, function() opened[q.key] = not opened[q.key] or nil look() C.draw(self) end)
          else v.text(x + 18, ry + 12, q.head, theme.accent2, 15, "bold") end
          v.text(x + width - 28 - v.textWidth(tostring(q.count), 14), ry + (q.fold and 9 or 13), tostring(q.count), theme.dim, 14)
        else
          local on, mine = guest and guest[2] == q[2], has(q[2])
          v.fill(x + 14, ry, width - 28, H - 5, on and theme.accent or theme.title, on and 0.6 or 1, 9)
          if on and w.id then v.fill(x + 28, ry + 11, 4, 14, theme.text) v.fill(x + 36, ry + 11, 4, 14, theme.text) else v.polygon(theme.accent2, 1, x + 28, ry + 10, x + 40, ry + 17, x + 28, ry + 25) end
          local more = on and (w.fail or w.id and not w.live and "під'єднуюсь…" or w.id and "грає") or q[3] or ""
          more = C.fit(more, 190, 13)
          local mw = v.textWidth(more, 13)
          v.text(x + 54, ry + 8, C.fit(q[1], width - 150 - mw, 16), theme.text, 16)
          v.text(x + width - 74 - mw, ry + 10, more, on and theme.text or theme.dim, 13)
          C.hit(self, x + 14, ry, width - 80, H - 5, function() if on and w.id then stop() else near = around() play(1, {q[1], q[2]}) end C.draw(w) C.draw(self) end)
          local mx, my = x + width - 40, ry + 17
          if mine then v.line(mx - 7, my, mx - 2, my + 6, theme.accent2, 3) v.line(mx - 2, my + 6, mx + 8, my - 6, theme.accent2, 3)
          else v.fill(mx - 7, my - 1, 15, 3, theme.text) v.fill(mx - 1, my - 7, 3, 15, theme.text) end
          C.hit(self, x + width - 62, ry, 48, H - 5, function()
            if mine then return end
            list[#list + 1] = {q[1], q[2]}
            save()
            C.draw(w) C.draw(self)
          end)
        end
      end
      if self.most > 0 then v.fill(x + width - 8, ly + n * H * self.top / #rows, 4, math.max(14, n * H * n / #rows), theme.line, 1, 2) end
    end
    function c:scroll(d) self.top = self.top - d * 2 C.draw(self) end
    function c:key(k, mods)
      if k == 265 then self:scroll(1) elseif k == 264 then self:scroll(-1) elseif k == 266 then self:scroll(5) elseif k == 267 then self:scroll(-5)
      elseif self.line:key(k, mods) then C.draw(self) end
    end
    function c:closed() catalog = nil end
    c.start = load_
    return c
  end}
  local function online()
    if not C.update.card() then C.message("Потрібна інтернет-карта", "Встав її в комп'ютер: список станцій береться з GitHub") return end
    local new = not catalog
    catalog = C.open(ONLINE) or nil
    if new and catalog then catalog.start() end
  end

  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    local px, pw = x + 14, width - 28
    v.gradient(px, y + 14, pw, 226, 0xC94F8D, 0x5B3A9E, true, 16)
    -- silence: give it a push, and leave a line about it in the log of the game
    if self.id and not self.live then
      local t = computer.uptime() - self.since
      if t > 4 and not self.push or t > 12 and self.push == 1 then self.push = (self.push or 0) + 1 v.webDo(self.id, "wake") end
    end
    local s = now()
    C.middle(px + 16, y + 22, pw - 32, 36, s and C.fit(s[1], pw - 40, 27, "bold") or "Станцій немає", 0xFFFFFF, 27, "bold")
    local note = "Пауза"
    if self.fail then note = self.fail
    elseif self.id and self.live then note = "В ефірі " .. C.long(computer.uptime() - self.since)
    elseif self.id then note = computer.uptime() - self.since > 20 and "Звуку немає: перевір адресу станції" or "Під'єднуюсь…" end
    C.middle(px, y + 57, pw, 20, note, 0xF3D9E8, 15)
    if self.id and self.live and self.song then C.middle(px + 16, y + 76, pw - 32, 20, C.fit(self.song, pw - 40, 15), 0xFFFFFF, 15) end
    for i = 0, 23 do
      local h = self.live and 5 + 15 * math.abs(math.sin(computer.uptime() * 1.9 + i * 1.1)) or 3
      v.fill(px + pw / 2 - 118 + i * 10, y + 120 - h, 6, h, 0xFFFFFF, self.live and 0.7 or 0.3, 2)
    end
    -- the buttons
    local cx, cy = px + pw / 2, y + 156
    v.circle(cx, cy, 30, 0xFFFFFF)
    local ink = 0x7B3C96
    if self.id then v.fill(cx - 11, cy - 12, 8, 24, ink, 1, 2) v.fill(cx + 3, cy - 12, 8, 24, ink, 1, 2) else v.polygon(ink, 1, cx - 9, cy - 14, cx + 15, cy, cx - 9, cy + 14) end
    C.hit(self, cx - 32, cy - 32, 64, 64, toggle)
    for _, d in ipairs {-1, 1} do
      local bx = cx + d * 78
      v.circle(bx, cy, 22, 0xFFFFFF, 0.22)
      v.polygon(0xFFFFFF, 1, bx - d * 7, cy - 9, bx + d * 6, cy, bx - d * 7, cy + 9)
      v.fill(bx + d * 6 - (d < 0 and 3 or 0), cy - 9, 3, 18, 0xFFFFFF)
      C.hit(self, bx - 24, cy - 24, 48, 48, function() step(d) end)
    end
    -- the volume
    local vx, vw, vy = px + 56, pw - 124, y + 214
    v.polygon(0xFFFFFF, 1, px + 20, vy - 4, px + 26, vy - 4, px + 34, vy - 11, px + 34, vy + 11, px + 26, vy + 4, px + 20, vy + 4)
    if loud == 0 then v.line(px + 38, vy - 5, px + 46, vy + 5, 0xFFFFFF, 2) v.line(px + 46, vy - 5, px + 38, vy + 5, 0xFFFFFF, 2) end
    C.hit(self, px + 14, vy - 14, 34, 28, function() if loud > 0 then self.was = loud setLoud(0) else setLoud(self.was or 70) end keep() end)
    v.fill(vx, vy - 3, vw, 6, 0xFFFFFF, 0.3, 3)
    if loud > 1 then v.fill(vx, vy - 3, vw * loud / 100, 6, 0xFFFFFF, 1, 3) end
    v.circle(vx + vw * loud / 100, vy, 9, 0xFFFFFF)
    v.text(vx + vw + 16, vy - 9, loud .. "%", 0xFFFFFF, 14, "bold")
    self.bar = {vx - 8, vy - 14, vw + 16, 28}

    -- the stations
    local ly, rows = y + 254, (height - 254 - 58) // 42
    self.most = math.max(0, #list - rows)
    self.top = math.max(0, math.min(self.top, self.most))
    self.listAt = ly
    for i = 1, math.min(rows, #list) do
      local k = i + self.top
      local ry, on = ly + (i - 1) * 42, k == self.at and not guest
      v.fill(px, ry, pw, 37, on and theme.accent or theme.title, on and 0.6 or 1, 9)
      v.polygon(on and theme.text or theme.accent2, 1, px + 14, ry + 11, px + 26, ry + 18, px + 14, ry + 26)
      v.text(px + 40, ry + 9, C.fit(list[k][1], pw - 100, 16), theme.text, 16)
      for d = 0, 2 do v.circle(px + pw - 28 + d * 7, ry + 18, 2, theme.dim) end
      C.hit(self, px, ry, pw - 44, 37, function(b, mx, my)
        if b == 1 then edit(k, C.at(self, mx, my)) return end
        if k == self.at and self.id and not guest then stop() else play(k) end
        C.draw(self)
        if catalog then C.draw(catalog) end
      end)
      C.hit(self, px + pw - 44, ry, 44, 37, function(_, mx, my) edit(k, C.at(self, mx, my)) end)
    end
    if self.most > 0 then v.fill(x + width - 9, ly + rows * 42 * self.top / #list, 4, rows * 42 * rows / #list, theme.line, 1, 2) end
    local third = (pw - 16) / 3
    C.press(self, px, y + height - 48, third, 36, "+ Станція", add, theme.title)
    C.press(self, px + third + 8, y + height - 48, third, 36, "З мережі…", online, theme.accent, 0xFFFFFF)
    C.press(self, px + 2 * third + 16, y + height - 48, third, 36, "Початкові", function()
      C.ask {title = "Початкові станції", text = "Прибрати твій список і повернути той, що був спочатку?", ok = "Повернути", danger = true, done = function() stop() guest = nil for i = #list, 1, -1 do list[i] = nil end restore() self.at = 1 save() C.draw(self) end}
    end, theme.title)
  end
  function w:down(x, y) if self.bar and C.inside(x, y, self.bar) then self.hold = true self:move(x) end end
  function w:move(x) if self.hold then local n = (x - self.bar[1] - 8) / (self.bar[3] - 16) * 100 if math.abs(n - loud) >= 1 then setLoud(n) end end end
  function w:up() if self.hold then self.hold = nil keep() end end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  function w:key(k)
    if k == 32 then toggle() elseif k == 263 then step(-1) elseif k == 262 then step(1) elseif k == 265 then setLoud(loud + 5) keep() elseif k == 264 then setLoud(loud - 5) keep() end
  end
  return w
end}
