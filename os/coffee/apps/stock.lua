local C = ...
local v, theme = C.v, C.theme

return {name = "Склад", color = 0xB98A5E, new = function(first)
  local w = {w = 900, h = 620, least = {620, 400}, every = 3, search = first or "", top = 0}
  local SORT = {{"count", "спершу багато"}, {"few", "спершу мало"}, {"name", "за назвою"}, {"mod", "за модом"}}
  local function sorted() for _, s in ipairs(SORT) do if s[1] == C.settings.stocksort then return s end end return SORT[1] end
  local CW, CH = 92, 100

  local function light(ids)
    local ok = C.monitor("highlight", C.user() or "", ids, 10)
    C.notify(ok and "Підсвічую на 10 секунд" or "Не видно звідси", ok and "Скриню видно крізь стіни" or "Скриня в іншому вимірі", "stock")
  end

  local function choose(id, name) w.mod, w.modName, w.top = id, name, 0 C.draw(w) end
  local function sorts(b, mx, my)
    local x, y = C.at(w, mx, my)
    local l = {}
    for _, s in ipairs(SORT) do l[#l + 1] = {s[2]:gsub("^спершу", "Спершу"):gsub("^за", "За"), function() C.settings.stocksort = s[1] C.saveSettings() w.top = 0 C.draw(w) end, dot = s == sorted() and theme.accent2 or theme.line} end
    C.popup(x, y, l)
  end
  -- only the mods that something here comes from
  local function mods(b, mx, my, from)
    local x, y = C.at(w, mx, my)
    local all = C.monitor("getMods", w.search) or {}
    from = from or 1
    local l = {}
    if from == 1 then l[1] = {"Усі моди", function() choose() end, dot = not w.mod and theme.accent2 or theme.line} l[2] = false end
    for i = from, #all do
      local m = all[i]
      if i - from >= 16 and i < #all then l[#l + 1] = {string.format("Ще %d…", #all - i + 1), function() mods(b, mx, my, i) end} break end
      l[#l + 1] = {C.fit(m.name, 260, 16) .. string.format("  (%d)", m.kinds), function() choose(m.id, m.name) end, dot = w.mod == m.id and theme.accent2 or theme.line}
    end
    C.popup(x, y, l)
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    height = height - 12
    local side = self.pick and 250 or 0
    local gw = width - side
    v.fill(x + 14, y + 12, gw - 28, 38, theme.field, 1, 10)
    v.outline(x + 14, y + 12, gw - 28, 38, theme.line, 1, 10)
    v.outline(x + 27, y + 23, 13, 13, theme.dim, 2, 7) v.line(x + 38, y + 34, x + 43, y + 39, theme.dim, 2)
    if self.search == "" then v.text(x + 60, y + 21, "Почни друкувати назву", theme.dim, 17) end
    self.line:paint(self, x + 54, y + 21, gw - 28 - 84, 17)
    v.clip(x, y, width, height)
    if self.search ~= "" then
      local cx = x + gw - 14 - 26
      v.line(cx, y + 26, cx + 10, y + 36, theme.dim, 2) v.line(cx + 10, y + 26, cx, y + 36, theme.dim, 2)
      C.hit(self, cx - 10, y + 14, 32, 34, function() self.line:set("") self.search, self.top = "", 0 C.draw(self) end)
    end
    local half = math.min(260, (gw - 38) // 2)
    local order = sorted()
    C.press(self, x + 14, y + 58, half, 32, C.fit("Порядок: " .. order[2], half - 16, 15, "bold"), sorts, theme.title, theme.text)
    C.press(self, x + 24 + half, y + 58, half, 32, C.fit("Мод: " .. (self.mod and self.modName or "усі"), half - 16, 15, "bold"), mods, self.mod and theme.accent or theme.title, self.mod and 0xFFFFFF or theme.text)

    local cols = math.max(1, (gw - 24) // CW)
    local ox = x + (gw - cols * CW) // 2
    local groups = {}
    local kinds, total = 0, 0
    for _, m in ipairs(C.monitor("getMods", self.search) or {}) do
      if not self.mod or m.id == self.mod then groups[#groups + 1] = m kinds, total = kinds + m.kinds, total + m.count end
    end
    -- rows: a name of a mod, or a line of items
    local byMod = order[1] == "mod"
    if not byMod then groups = kinds > 0 and {{kinds = kinds}} or {} end
    local rows, n = {}, 1
    for _, m in ipairs(groups) do
      if byMod then rows[#rows + 1] = {h = 34, mod = m} end
      for i = 0, (m.kinds - 1) // cols do rows[#rows + 1] = {h = CH, from = n + i * cols, count = math.min(cols, m.kinds - i * cols)} end
      n = n + m.kinds
    end
    local top, room = y + 98, height - 98 - 34
    self.most = #rows
    local left = room
    while self.most > 0 and left >= rows[self.most].h do left = left - rows[self.most].h self.most = self.most - 1 end
    self.top = math.max(0, math.min(self.top, self.most)) // 1
    local at, first, last, ry = {}, nil, 0, top
    for i = self.top + 1, #rows do
      local r = rows[i]
      if ry + r.h > top + room and i > self.top + 1 then break end
      if r.mod then
        local name = C.fit(r.mod.name, gw - 260, 16, "bold")
        v.text(ox + 6, ry + 8, name, theme.text, 16, "bold")
        v.text(ox + 16 + v.textWidth(name, 16, "bold"), ry + 9, string.format("видів: %d, ", r.mod.kinds) .. C.short(r.mod.count) .. " шт.", theme.dim, 14)
      else
        first, last = first or r.from, r.from + r.count - 1
        for k = 0, r.count - 1 do at[r.from + k] = {ox + k * CW, ry} end
      end
      ry = ry + r.h
    end
    local list = first and C.monitor("getItems", self.search, first, last - first + 1, order[1], self.mod or "") or {}
    if #rows == 0 then
      local some = false
      for _, d in ipairs(C.devices()) do some = some or d.kind == "chest" or d.kind == "me" end
      C.middle(x, y + height / 2 - 40, gw, 30, some and "Нічого не знайдено" or "Склад порожній", theme.text, 20, "bold")
      if not some then C.middle(x, y + height / 2, gw, 24, "Клацни зчитувачем по скринях, а потім по цьому монітору", theme.dim, 16) end
    end
    for i, e in ipairs(list) do
      local cx, cy = at[first + i - 1][1], at[first + i - 1][2]
      local on = self.pick and self.pick.key == e.key
      v.fill(cx + 3, cy + 3, CW - 6, CH - 6, on and theme.accent or theme.title, on and 0.5 or 1, 10)
      v.item(cx + CW // 2 - 24, cy + 9, 48, e.id)
      local n = C.short(e.count)
      local nw = v.textWidth(n, 15, "bold")
      v.fill(cx + CW - 12 - nw, cy + 46, nw + 6, 18, 0x000000, 0.55, 5)
      v.text(cx + CW - 9 - nw, cy + 46, n, 0xFFFFFF, 15, "bold")
      v.clip(cx + 7, cy + 68, CW - 14, 22)
      local tw = v.textWidth(e.name, 12)
      v.text(cx + math.max(7, (CW - tw) / 2), cy + 70, e.name, theme.dim, 12)
      v.clip(x, y, width, height)
      C.hit(self, cx + 3, cy + 3, CW - 6, CH - 6, function() self.pick = not on and e or nil C.draw(self) end)
    end
    v.text(x + 18, y + height - 26, string.format("Видів: %d, усього: ", kinds) .. C.short(total) .. " шт.", theme.dim, 14)
    if self.most > 0 then local k = #rows - self.most v.fill(x + gw - 7, top + room * self.top / #rows, 4, room * k / #rows, theme.line, 1, 2) end

    if not self.pick then return end
    -- where it lies
    local px, e = x + gw, self.pick
    v.fill(px, y, side, height, theme.panel)
    v.item(px + side // 2 - 32, y + 18, 64, e.id)
    v.clip(px + 10, y, side - 20, height)
    local ty, cur = y + 94, ""
    for word in e.name:gmatch("%S+%s*") do
      if cur ~= "" and v.textWidth(cur .. word, 17, "bold") > side - 24 then C.middle(px, ty, side, 22, cur, theme.text, 17, "bold") ty = ty + 22 cur = "" end
      cur = cur .. word
    end
    C.middle(px, ty, side, 22, cur, theme.text, 17, "bold")
    local places, sum = C.monitor("getPlaces", e.key) or {}, 0
    local ids = {}
    for _, p in ipairs(places) do sum = sum + p.count ids[#ids + 1] = p.id end
    C.middle(px, ty + 24, side, 20, string.format("%d шт.", sum) .. (sum >= 64 and string.format(" (%d ст.)", sum // 64) or ""), theme.dim, 15)
    ty = ty + 56
    if #ids > 0 then C.press(self, px + 14, ty, side - 28, 36, "Підсвітити", function() light(ids) end) end
    ty = ty + 48
    for i, p in ipairs(places) do
      if ty + 50 > y + height then v.text(px + 16, ty, string.format("і ще %d", #places - i + 1), theme.dim, 14) break end
      v.fill(px + 10, ty, side - 20, 46, theme.title, 1, 8)
      local n = C.short(p.count)
      v.text(px + side - 20 - v.textWidth(n, 15, "bold"), ty + 5, n, theme.text, 15, "bold")
      v.clip(px + 10, ty, side - 90, 46)
      v.text(px + 20, ty + 5, p.name, theme.text, 15)
      v.text(px + 20, ty + 25, string.format("%d %d %d", p.x, p.y, p.z), theme.dim, 13)
      v.clip(px + 10, y, side - 20, height)
      C.hit(self, px + 10, ty, side - 20, 46, function() light({p.id}) end)
      ty = ty + 52
    end
    v.clip(x, y, width, height)
  end
  function w:scroll(d) self.top = math.max(0, math.min(self.most or 0, self.top - d)) // 1 C.draw(self) end
  w.line = C.field {text = w.search, limit = 100, changed = function() w.search, w.top = w.line.text, 0 end}
  function w:char(c) self.line:char(c) C.draw(self) end
  function w:paste(t) self.line:paste(t) C.draw(self) end
  function w:key(k, mods)
    if self.line:key(k, mods) then C.draw(self)
    elseif k == 256 then self.pick = nil C.draw(self) end
  end
  function w:receive(t) self.line:set(t) self.search, self.top, self.pick = t, 0, nil C.draw(self) end
  return w
end}
