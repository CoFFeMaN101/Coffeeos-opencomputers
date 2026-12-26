local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local colors = {0xF1ECE6, 0xE5534B, 0xE7A867, 0xF2D16B, 0x4FB477, 0x4C8DDE, 0x9B6FD8, 0x1A191D}

return {name = "Малювання", color = 0x7C6BF0, new = function(file)
  local w = {w = 950, h = 560, least = {950, 320}, trails = true, strokes = {}, color = colors[1], thick = 5}
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    for i, c in ipairs(colors) do
      local cx = x + 32 + (i - 1) * 40
      if c == self.color then v.circle(cx, y + 28, 17, 0xFFFFFF, 0.35) end
      v.circle(cx, y + 28, 13, c)
      v.outline(cx - 13, y + 15, 26, 26, 0xFFFFFF, 1, 13, 0.3)
      C.hit(self, cx - 20, y + 8, 40, 40, function() self.color = c C.draw(self) end)
    end
    for i, t in ipairs {3, 5, 12, 30} do
      local bx = x + 360 + (i - 1) * 44
      v.fill(bx, y + 10, 36, 36, self.thick == t and theme.accent or theme.title, 1, 9)
      v.circle(bx + 18, y + 28, math.min(13, math.ceil(t / 2) + 1), 0xFFFFFF)
      C.hit(self, bx, y + 10, 36, 36, function() self.thick = t C.draw(self) end)
    end
    C.press(self, x + width - 104, y + 11, 90, 34, "Стерти", function() self.strokes = {} C.draw(self) end, theme.title)
    C.press(self, x + width - 202, y + 11, 90, 34, "Зберегти", function() self:save() end)
    if C.canPrint(".paint") then C.press(self, x + width - 300, y + 11, 90, 34, "Друк", function() self:save(true) end, theme.title) end
    C.press(self, x + width - 398, y + 11, 90, 34, "Назад", function() self:undo() end, theme.title)
    self.area = {x + 14, y + 58, width - 28, height - 72}
    v.fill(self.area[1], self.area[2], self.area[3], self.area[4], theme.field)
    if v.setPen then v.setPen(self.layer, self.area[1], self.area[2], self.area[3], self.area[4], self.color, self.thick) end
    v.clip(table.unpack(self.area))
    for _, s in ipairs(self.strokes) do self:stroke(s) end
  end
  function w:stroke(s) v.line(self.area[1] + s[1], self.area[2] + s[2], self.area[1] + s[3], self.area[2] + s[4], s[5], s[6]) end
  function w:dot(x, y)
    if #self.strokes >= 4000 then return end
    local ax, ay = x - self.area[1], y - self.area[2]
    local s = {self.lx or ax, self.ly or ay, ax, ay, self.color, self.thick, not self.lx}
    self.lx, self.ly = ax, ay
    self.strokes[#self.strokes + 1] = s
    v.setLayer(self.layer)
    v.clip(table.unpack(self.area))
    self:stroke(s)
    v.clip()
  end
  function w:down(x, y) if C.inside(x, y, self.area) then self.pen = true self:dot(x, y) end end
  function w:move(x, y) if self.pen then self:dot(x, y) end end
  -- a picture is a list of lines; the last one drawn in one go can be taken back
  function w:undo()
    while #self.strokes > 0 do if table.remove(self.strokes)[7] then break end end
    C.draw(self)
  end
  function w:save(print)
    C.ask {title = print and "Зберегти й надрукувати" or "Зберегти малюнок", text = "Назва:", input = self.name or "малюнок", ok = "Зберегти", done = function(n)
      n = n:gsub("[/\\:*?\"<>|]", "")
      if n == "" then return end
      local l = {}
      for _, s in ipairs(self.strokes) do l[#l + 1] = string.format("%d %d %d %d %d %d %d", s[1], s[2], s[3], s[4], s[5], s[6], s[7] and 1 or 0) end
      local ok, why = fs.write(fs.home(), "pictures/" .. n .. ".paint", table.concat(l, "\n"))
      if not ok then C.message("Не збереглося", why) return end
      self.name = n
      C.title(self, n .. " — Малювання")
      if print then C.printFile("pictures/" .. n .. ".paint") else C.notify("Малюнок збережено", "pictures/" .. n .. ".paint", "files") end
    end}
  end
  function w:load(f)
    self.strokes = {}
    for l in (fs.read(f.disk, f.path) or ""):gmatch("[^\n]+") do
      local s = {}
      for n in l:gmatch("-?%d+") do s[#s + 1] = tonumber(n) end
      if #s == 7 then s[7] = s[7] == 1 self.strokes[#self.strokes + 1] = s end
    end
    self.name = f.path:match("([^/]*)%.paint$")
    C.title(self, (self.name or "Малюнок") .. " — Малювання")
  end
  function w:receive(f) self:load(f) C.draw(self) end
  function w:key(k, mods) if k == 90 and mods // 2 % 2 == 1 then self:undo() end end
  function w:up() self.pen, self.lx, self.ly = nil, nil, nil end
  if file then w:load(file) end
  return w
end}
