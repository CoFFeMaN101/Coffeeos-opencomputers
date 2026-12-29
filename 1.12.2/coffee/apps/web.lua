local C = ...
local unicode = unicode
local v, theme, fs = C.v, C.theme, C.fs
local MARKS = "coffee/bookmarks.txt"
local TOP = 88

local colors = {0xD9534F, 0x4C8DDE, 0x8A93A3, 0x8A5FD0, 0x3E9E6B, 0xD9A441, 0x3FA7B5, 0xC94F8D}
local sites = {{"YouTube", "https://www.youtube.com"}, {"Google", "https://www.google.com"}, {"Вікіпедія", "https://uk.wikipedia.org"}, {"Twitch", "https://www.twitch.tv"}, {"Modrinth", "https://modrinth.com"}, {"Reddit", "https://www.reddit.com"}}

local function address(t)
  t = t:gsub("^%s+", ""):gsub("%s+$", "")
  if t == "" then return nil end
  if t:find("^%a[%w+.-]*://") then return t end
  if not t:find("%s") and (t:find("^[%w%-%.]+%.%a%a+$") or t:find("^[%w%-%.]+%.%a%a+[/:?#]")) then return "https://" .. t end
  return "https://duckduckgo.com/?q=" .. t:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", c:byte()) end)
end

return {name = "Браузер", color = 0x3FA7B5, new = function(start)
  local w = {w = 1040, h = 720, tabs = {}, at = 1}
  local marks = {}
  for l in (fs.read(fs.home(), MARKS) or ""):gmatch("[^\n]+") do
    local n, u = l:match("^(.-)\t(.+)$")
    if u then marks[#marks + 1] = {n, u} end
  end

  local function tab() return w.tabs[w.at] end
  local function name(t) return t.secret and "Приватна вкладка" or t.title ~= "" and t.title or t.url ~= "" and t.url:gsub("^https?://", "") or "Нова вкладка" end
  local STRIP = 48
  w.least = {760, 420}
  local function area() return 26, 26 + 38 + TOP, w.w, w.h - 38 - TOP - 12 end

  local function drop(t) t.sound = nil if t.id then pcall(v.webClose, t.id) t.id = nil end end
  -- opens the page of a tab in the browser of whoever is at the computer
  local function load(t, u)
    t.note, t.url, t.title, t.loading = nil, u, "", true
    if t.id then v.webDo(t.id, "go", u) return end
    t.who = C.user() or t.who
    local x, y, ww, hh = area()
    local id, why = v.webOpen(w.layer, x, y, ww, hh, u, t.who or "")
    if not id then t.note, t.loading = "Сторінка відкривається в браузері гравця, а поряд нікого немає", false return end
    t.id, t.place = id, nil
    v.webDo(id, "cookies", C.settings.cookies or "1")
    if t.secret then v.webSecret(id, true) end
    if t.together then v.webTogether(id, true) end
    if t.url:find("^popup:") then t.url = "" end
  end
  local function show()
    for i, t in ipairs(w.tabs) do
      if t.id and t.shown ~= (i == w.at) then t.shown = i == w.at v.webShow(t.id, t.shown) end
    end
  end
  local function add(u, at)
    if #w.tabs >= 7 then C.beep(300, 0.1) return end
    local t = {url = "", title = ""}
    table.insert(w.tabs, at or #w.tabs + 1, t)
    w.at = at or #w.tabs
    w.edit = not u and C.field {} or nil
    if u then load(t, u) end
    show()
  end
  local function shut(i)
    drop(w.tabs[i])
    table.remove(w.tabs, i)
    if #w.tabs == 0 then C.close(w) return false end
    if w.at > i or w.at > #w.tabs then w.at = w.at - 1 end
    w.edit = nil
    show()
    return true
  end
  local function go(u) if u then w.edit = nil load(tab(), u) show() C.draw(w) end end

  local function saveMarks()
    local l = {}
    for _, m in ipairs(marks) do l[#l + 1] = m[1]:gsub("[\t\n]", " ") .. "\t" .. m[2] end
    local ok, why = fs.write(fs.home(), MARKS, table.concat(l, "\n"))
    if not ok then C.message("Закладка не збереглася", why) end
  end
  local function marked(u) for i, m in ipairs(marks) do if m[2] == u then return i end end end

  function w:playing() for _, t in ipairs(self.tabs) do if t.id and t.sound then return true end end end
  function w:lost() for _, t in ipairs(self.tabs) do t.id, t.place, t.shown = nil, nil, nil end self.again = true end

  local function icon(x, y, on, f, paint)
    v.fill(x, y, 34, 34, theme.title, on and 1 or 0.4, 9)
    paint(x + 17, y + 17, on and theme.text or theme.dim)
    if on then C.hit(w, x, y, 34, 34, f) end
  end

  function w:paint(x, y, width, height)
    local t = tab()
    if self.again then
      self.again = false
      if t.url ~= "" then load(t, t.url) end
      show()
    end
    -- tabs
    v.fill(x, y, width, 40, theme.panel)
    local tw = math.min(220, (width - 60) // #self.tabs - 4)
    for i, k in ipairs(self.tabs) do
      local tx = x + 8 + (i - 1) * (tw + 4)
      if i == self.at then v.fill(tx, y + 5, tw, 40, theme.window, 1, 9) else v.fill(tx, y + 6, tw, 30, theme.title, 0.6, 9) end
      v.clip(tx + 8, y, tw - 38, 40)
      v.text(tx + 12, y + 12, (k.loading and "… " or "") .. name(k), i == self.at and theme.text or theme.dim, 14)
      v.clip(x, y, width, height)
      C.hit(self, tx, y + 4, tw, 34, function() self.at, self.edit = i, nil if k.url ~= "" and not k.id then load(k, k.url) end show() C.draw(self) end)
      local cx = tx + tw - 16
      v.line(cx - 4, y + 17, cx + 4, y + 25, theme.dim, 2)
      v.line(cx + 4, y + 17, cx - 4, y + 25, theme.dim, 2)
      C.hit(self, cx - 10, y + 10, 20, 22, function() if shut(i) then C.draw(self) end end)
    end
    local px = x + 8 + #self.tabs * (tw + 4) + 6
    v.line(px + 5, y + 21, px + 17, y + 21, theme.text, 2)
    v.line(px + 11, y + 15, px + 11, y + 27, theme.text, 2)
    C.hit(self, px - 2, y + 8, 28, 28, function() add() C.draw(self) end)

    -- buttons and the address
    v.fill(x, y + 40, width, TOP - 40, theme.window)
    local by, live = y + 47, t.id ~= nil
    icon(x + 10, by, live, function() v.webDo(t.id, "back") end, function(cx, cy, c) v.line(cx - 7, cy, cx + 7, cy, c, 2) v.line(cx - 7, cy, cx - 1, cy - 6, c, 2) v.line(cx - 7, cy, cx - 1, cy + 6, c, 2) end)
    icon(x + 48, by, live, function() v.webDo(t.id, "forward") end, function(cx, cy, c) v.line(cx - 7, cy, cx + 7, cy, c, 2) v.line(cx + 7, cy, cx + 1, cy - 6, c, 2) v.line(cx + 7, cy, cx + 1, cy + 6, c, 2) end)
    icon(x + 86, by, live, function() v.webDo(t.id, t.loading and "stop" or "reload") end, function(cx, cy, c)
      if t.loading then v.line(cx - 5, cy - 5, cx + 5, cy + 5, c, 2) v.line(cx + 5, cy - 5, cx - 5, cy + 5, c, 2)
      else v.outline(cx - 8, cy - 8, 16, 16, c, 2, 8) v.fill(cx + 2, cy - 9, 8, 7, theme.title) v.polygon(c, 1, cx + 2, cy - 10, cx + 9, cy - 3, cx + 1, cy - 2) end
    end)
    icon(x + 124, by, true, function() if t.id then drop(t) end t.url, t.title, t.note, t.loading, self.edit = "", "", nil, false, C.field {} C.draw(self) end, function(cx, cy, c)
      v.polygon(c, 1, cx - 9, cy, cx, cy - 9, cx + 9, cy)
      v.fill(cx - 6, cy, 12, 8, c)
    end)
    local fx, fw = x + 168, width - 168 - 276
    v.fill(fx, by, fw, 34, theme.field, 1, 10)
    if self.edit then v.outline(fx, by, fw, 34, theme.accent, 2, 10) end
    v.clip(fx + 10, by, fw - 20, 34)
    if self.edit then
      if self.edit.text == "" then v.text(fx + 18, by + 8, "Адреса або пошук", theme.dim, 15) end
    else
      local text = t.secret and "Приватно" or t.url
      v.text(fx + 14, by + 8, text == "" and "Адреса або пошук" or text, theme.dim, 15)
    end
    v.clip(x, y, width, height)
    if self.edit then self.edit:paint(self, fx + 14, by + 8, fw - 28, 15) v.clip(x, y, width, height)
    else C.hit(self, fx, by, fw, 34, function() self.edit = C.field {text = t.secret and "" or t.url, select = true, limit = 2000} C.draw(self) end) end
    local bx, star = fx + fw + 8, marked(t.url)
    icon(bx, by, live and t.url ~= "", function(b, mx, my)
      if b == 1 then
        local sx, sy = C.at(self, mx, my)
        C.popup(sx, sy, {{"Ярлик на робочий стіл", function() C.toDesk("site", t.url, t.title ~= "" and unicode.sub(t.title, 1, 40) or nil) end}})
        return
      end
      local i = marked(t.url)
      if i then table.remove(marks, i) else table.insert(marks, {name(t), t.url}) end
      saveMarks()
      C.draw(self)
    end, function(cx, cy, c)
      local p = {}
      for i = 0, 9 do
        local r, a = i % 2 == 0 and 10 or 4.3, math.pi * i / 5 - math.pi / 2
        p[#p + 1] = math.floor(cx + r * math.cos(a) + 0.5) p[#p + 1] = math.floor(cy + r * math.sin(a) + 0.5)
      end
      v.polygon(star and 0xF2C14E or c, 1, table.unpack(p))
    end)
    t.zoom = t.zoom or 100
    local function zoom(d) t.zoom = math.max(50, math.min(300, t.zoom + d)) v.webDo(t.id, "zoom", tostring(t.zoom)) C.draw(self) end
    icon(bx + 38, by, live, function() zoom(-10) end, function(cx, cy, c) v.line(cx - 6, cy, cx + 6, cy, c, 2) end)
    icon(bx + 76, by, live, function() zoom(10) end, function(cx, cy, c) v.line(cx - 6, cy, cx + 6, cy, c, 2) v.line(cx, cy - 6, cx, cy + 6, c, 2) end)
    v.fill(bx + 114, by, 78, 34, t.secret and theme.accent or theme.title, 1, 9)
    C.middle(bx + 114, by, 78, 34, "Приватно", theme.text, 13, "bold")
    C.hit(self, bx + 114, by, 78, 34, function()
      if t.secret and t.id and C.user() ~= t.who then C.beep(300, 0.1) return end -- only its owner shows a private page
      t.secret = not t.secret
      if t.id then v.webSecret(t.id, t.secret) end C.draw(self) end)

    v.fill(bx + 200, by, 62, 34, t.together and theme.accent or theme.title, live and 1 or 0.4, 9)
    C.middle(bx + 200, by, 62, 34, "Разом", live and theme.text or theme.dim, 13, "bold")
    if live then C.hit(self, bx + 200, by, 62, 34, function() t.together = not t.together t.time = nil v.webTogether(t.id, t.together) C.draw(self) end) end

    -- the page
    local cy, ch = y + TOP, height - TOP - (self.back and 0 or 12)
    v.fill(x, cy, width, ch, theme.panel)
    if t.id and t.together then
      -- a strip to steer the common video with
      ch = ch - STRIP
      local sy, m = cy + ch, t.time or {0, 0, true}
      local function clock(s) s = math.floor(s) return s >= 3600 and string.format("%d:%02d:%02d", s // 3600, s // 60 % 60, s % 60) or string.format("%d:%02d", s // 60, s % 60) end
      v.fill(x, sy, width, STRIP, theme.window)
      icon(x + 12, sy + 7, true, function() v.webDo(t.id, "pause") end, function(px, py, c)
        if m[3] then v.polygon(c, 1, px - 5, py - 8, px + 9, py, px - 5, py + 8) else v.fill(px - 7, py - 8, 5, 16, c) v.fill(px + 2, py - 8, 5, 16, c) end
      end)
      C.press(self, x + 54, sy + 7, 50, 34, "−10", function() v.webDo(t.id, "skip", "-10") end, theme.title)
      C.press(self, x + 112, sy + 7, 50, 34, "+10", function() v.webDo(t.id, "skip", "10") end, theme.title)
      local a, b = clock(m[1]), m[2] > 0 and clock(m[2]) or "наживо"
      v.text(x + 176, sy + 15, a, theme.text, 15)
      v.text(x + width - 16 - v.textWidth(b, 15), sy + 15, b, theme.dim, 15)
      local lx, lw = x + 250, width - 340
      v.fill(lx, sy + 21, lw, 6, theme.field, 1, 3)
      if m[2] > 0 then
        local p = math.min(1, m[1] / m[2])
        if p * lw > 6 then v.fill(lx, sy + 21, p * lw, 6, theme.accent2, 1, 3) end
        v.circle(lx + p * lw, sy + 24, 7, theme.accent2)
        C.hit(self, lx, sy + 8, lw, 32, function(_, mx) v.webDo(t.id, "seek", string.format("%.1f", (mx - lx) / lw * m[2])) end)
      end
    end
    if t.id then
      local where = table.concat({self.layer, x, cy, width, ch}, " ")
      if t.place ~= where then t.place = where v.webPlace(t.id, self.layer, x, cy, width, ch) end
      -- under the page: seen until it comes, and by the others when it is private
      C.middle(x, cy, width, ch - 20, t.secret and "Приватний перегляд" or "Завантаження…", theme.dim, 20)
    elseif t.note then
      C.middle(x, cy, width, ch - 80, t.note, theme.dim, 17)
      if t.url ~= "" then C.press(self, x + width / 2 - 80, cy + ch / 2, 160, 38, "Відкрити", function() load(t, t.url) show() C.draw(self) end) end
    else
      C.middle(x, cy + 24, width, 50, "Куди підемо?", theme.text, 28, "bold")
      local all = {}
      for _, s in ipairs(sites) do all[#all + 1] = s end
      for _, s in ipairs(marks) do all[#all + 1] = s end
      local cols = math.min(6, (width - 40) // 150)
      for i = 1, math.min(#all, cols * math.max(1, (ch - 180) // 116)) do
        local s = all[i]
        local n = math.min(cols, #all)
        local sx, sy = x + (width - n * 150) / 2 + (i - 1) % cols * 150, cy + 100 + (i - 1) // cols * 116
        v.fill(sx + 8, sy, 134, 100, theme.window, 1, 12)
        v.fill(sx + 51, sy + 14, 48, 48, colors[(i - 1) % #colors + 1], 1, 12)
        C.middle(sx + 51, sy + 14, 48, 48, unicode.upper(unicode.sub(s[1], 1, 1)), 0xFFFFFF, 24, "bold")
        v.clip(sx + 14, sy, 122, 100)
        local sw = v.textWidth(s[1], 14)
        v.text(math.max(sx + 16, sx + 75 - sw / 2), sy + 71, s[1], theme.text, 14)
        v.clip(x, y, width, height)
        C.hit(self, sx + 8, sy, 134, 100, function(b, mx, my)
          if b ~= 1 then go(s[2]) return end
          local px, py = C.at(self, mx, my)
          C.popup(px, py, {{"Відкрити", function() go(s[2]) end}, {"Ярлик на робочий стіл", function() C.toDesk("site", s[2], s[1]) end}})
        end)
      end
      local on = C.settings.cookies ~= "0"
      local ly = cy + ch - 58
      v.fill(x + 24, ly, 46, 26, on and theme.accent or theme.line, 1, 13)
      v.circle(x + (on and 57 or 37), ly + 13, 9, 0xFFFFFF)
      v.text(x + 82, ly + 3, "Самому натискати «Відхилити» у вікнах про кукі", theme.dim, 15)
      local own = false
      if v.games then for _, n in ipairs(v.games()) do own = own or n == "own" end end
      v.text(x + 24, ly - 34, "F9 — звичайне вікно браузера: увійти в акаунт або пройти «Я не робот». Потім закрий його", theme.dim, 15)
      if own then v.text(x + 24, ly - 58, "F10 — вбудований браузер, якщо відео зупиняється. Ще раз F10 — попередній", theme.dim, 15) end
      C.hit(self, x + 20, ly - 6, 460, 38, function() C.settings.cookies = on and "0" or "1" C.saveSettings() C.draw(self) end)
    end
  end

  function w:web(id, what, value)
    local t, i
    for k, q in ipairs(self.tabs) do if q.id == id then t, i = q, k end end
    if not t then return false end
    if what == "sound" then t.sound = value ~= "" return true
    elseif what == "url" then if value ~= "about:blank" and value ~= t.url then t.url, t.title = value, "" end
    elseif what == "title" then t.title = value
    elseif what == "loading" then t.loading = value ~= ""
    elseif what == "popup" then
      local who = t.who
      add(value, i + 1)
      if self.tabs[i + 1] then self.tabs[i + 1].who = who end
    elseif what == "time" then
      local a, b, p = value:match("^([%d.]+);([%d.]+);(%d)$")
      if a then t.time = {tonumber(a), tonumber(b), p == "1"} end
      if i ~= self.at then return true end
    elseif what == "gone" then drop(t) t.loading, t.shown, t.note = false, nil, "Браузер цієї сторінки закрився"
    elseif what == "error" then t.loading = false C.message("Браузер", value) if t.title == "" and t.url == "" then drop(t) end
    elseif what == "alert" then C.ask {title = "Повідомлення сторінки", text = value, ok = "Добре", single = true, done = function() v.webDo(id, "yes") end, cancel = function() v.webDo(id, "yes") end}
    elseif what == "confirm" or what == "prompt" then
      C.ask {title = "Питання сторінки", text = value, ok = "Так", input = what == "prompt" and "" or nil, done = function(a) v.webDo(id, "yes", a or "") end, cancel = function() v.webDo(id, "no") end}
    end
    C.draw(self)
    return true
  end

  -- keys come here only when the address is being typed; the page takes them itself
  function w:char(c) if self.edit then self.edit:char(c) C.draw(self) end end
  function w:paste(t) if self.edit then self.edit:paste(t) C.draw(self) end end
  function w:key(k, mods)
    if not self.edit then return end
    if k == 257 or k == 335 then go(address(self.edit.text)) elseif self.edit:key(k, mods) then C.draw(self) end
  end
  function w:down() if self.edit then self.edit = nil C.draw(self) end end
  function w:receive(u) add(u) C.draw(self) end

  w.tabs[1] = {url = "", title = ""}
  w.edit = C.field {}
  if type(start) == "string" then w.tabs[1].url, w.again, w.edit = start, true, nil end
  return w
end}
