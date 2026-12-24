local C = ...
local v, theme = C.v, C.theme

return {name = "Склад", color = 0xB98A5E, new = function(first)
  local w = {w = 900, h = 620, least = {620, 400}, every = 3, search = first or "", top = 0, names = false}
  local CW, CH = 92, 100

  local function light(ids)
    local ok = C.monitor("highlight", C.user() or "", ids, 10)
    C.notify(ok and "Підсвічую на 10 секунд" or "Не видно звідси", ok and "Скриню видно крізь стіни" or "Скриня в іншому вимірі", "stock")
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    height = height - 12
    local side = self.pick and 250 or 0
    local gw = width - side
    v.fill(x + 14, y + 12, gw - 28 - 150, 38, theme.field, 1, 10)
    v.outline(x + 14, y + 12, gw - 28 - 150, 38, theme.line, 1, 10)
    v.outline(x + 27, y + 23, 13, 13, theme.dim, 2, 7) v.line(x + 38, y + 34, x + 43, y + 39, theme.dim, 2)
    if self.search == "" then v.text(x + 60, y + 21, "Почни друкувати назву", theme.dim, 17) end
    self.line:paint(self, x + 54, y + 21, gw - 28 - 150 - 84, 17)
    v.clip(x, y, width, height)
    if self.search ~= "" then
      local cx = x + gw - 14 - 150 - 26
      v.line(cx, y + 26, cx + 10, y + 36, theme.dim, 2) v.line(cx + 10, y + 26, cx, y + 36, theme.dim, 2)
      C.hit(self, cx - 10, y + 14, 32, 34, function() self.line:set("") self.search, self.top = "", 0 C.draw(self) end)
    end
    C.press(self, x + gw - 150, y + 12, 136, 38, self.names and "За назвою" or "За кількістю", function() self.names, self.top = not self.names, 0 C.draw(self) end, theme.title)

    local cols = math.max(1, (gw - 24) // CW)
    local ox = x + (gw - cols * CW) // 2
    local rows = math.max(1, (height - 96) // CH)
    local list, kinds, total = C.monitor("getItems", self.search, self.top * cols + 1, cols * rows, self.names)
    list, kinds, total = list or {}, kinds or 0, total or 0
    self.most = math.max(0, math.ceil(kinds / cols) - rows)
    if self.top > self.most then self.top = self.most // 1 return self:paint(x, y, width, height + 12) end
    if #list == 0 then
      local some = false
      for _, d in ipairs(C.devices()) do some = some or d.kind == "chest" or d.kind == "me" end
      C.middle(x, y + height / 2 - 40, gw, 30, some and "Нічого не знайдено" or "Склад порожній", theme.text, 20, "bold")
      if not some then C.middle(x, y + height / 2, gw, 24, "Клацни зчитувачем по скринях, а потім по цьому монітору", theme.dim, 16) end
    end
    for i, e in ipairs(list) do
      local cx, cy = ox + (i - 1) % cols * CW, y + 62 + (i - 1) // cols * CH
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
    if self.most > 0 then local k = rows * CH v.fill(x + gw - 7, y + 62 + k * self.top / (self.most + rows), 4, k * rows / (self.most + rows), theme.line, 1, 2) end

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
