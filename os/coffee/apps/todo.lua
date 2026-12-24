local C = ...
local v, theme = C.v, C.theme

return {name = "Список справ", color = 0x4C8DDE, new = function()
  local w = {w = 520, h = 580, least = {380, 300}, top = 0, list = C.todo.load()}
  local ROW = 42
  w.input = C.field {text = "", limit = 200}

  local function save()
    local ok, why = C.todo.save(w.list)
    if not ok then C.message("Не збереглося", why) end
    C.widgets()
    C.draw(w)
  end
  local function add()
    local t = w.input.text:gsub("^%s+", ""):gsub("%s+$", "")
    if t == "" then return end
    local at = #w.list + 1
    for i, q in ipairs(w.list) do if q[2] then at = i break end end
    table.insert(w.list, at, {t, false})
    w.input:set("")
    w.top = math.max(0, at - (w.rows or 1))
    save()
  end
  function w:receive() self.list = C.todo.load() C.draw(self) end

  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    v.fill(x + 14, y + 12, width - 140, 40, theme.field, 1, 10)
    v.outline(x + 14, y + 12, width - 140, 40, theme.accent, 2, 10)
    if self.input.text == "" then v.text(x + 32, y + 22, "Що треба зробити?", theme.dim, 17) end
    self.input:paint(self, x + 26, y + 22, width - 164, 17)
    v.clip(x, y, width, height)
    C.press(self, x + width - 116, y + 12, 102, 40, "Додати", add)
    self.rows = math.max(1, (height - 118) // ROW)
    self.top = math.max(0, math.min(self.top, #self.list - self.rows))
    local done = 0
    for _, q in ipairs(self.list) do if q[2] then done = done + 1 end end
    if #self.list == 0 then C.middle(x, y + 60, width, height - 130, "Список порожній", theme.dim, 17) end
    for i = 1, math.min(self.rows, #self.list - self.top) do
      local n = i + self.top
      local q, ry = self.list[n], y + 64 + (i - 1) * ROW
      v.fill(x + 14, ry, width - 28, ROW - 6, n == self.held and theme.accent or theme.title, n == self.held and 0.5 or 1, 9)
      if q[2] then
        v.fill(x + 26, ry + 8, 20, 20, theme.green, 1, 6)
        v.line(x + 31, ry + 18, x + 35, ry + 23, 0xFFFFFF, 2) v.line(x + 35, ry + 23, x + 42, ry + 13, 0xFFFFFF, 2)
      else v.outline(x + 26, ry + 8, 20, 20, theme.dim, 2, 6) end
      local t = C.fit(q[1], width - 130, 16)
      v.text(x + 58, ry + 8, t, q[2] and theme.dim or theme.text, 16)
      if q[2] then v.line(x + 58, ry + 18, x + 58 + v.textWidth(t, 16), ry + 18, theme.dim, 1) end
      -- the text drags it to another place, the box ticks it
      C.hit(self, x + 14, ry, width - 28, ROW - 6, function(b, mx, my)
        if b == 1 then
          local sx, sy = C.at(self, mx, my)
          C.popup(sx, sy, {
            {"Змінити", function() C.ask {title = "Справа", text = "Текст:", input = q[1], done = function(s) if s:find("%S") then q[1] = s save() end end} end},
            {"На початок", function() table.remove(self.list, n) table.insert(self.list, 1, q) save() end},
            false, {"Видалити", function() table.remove(self.list, n) save() end, red = true}})
        else self.held, self.listY = n, y + 64 C.draw(self) end
      end)
      C.hit(self, x + 14, ry, 44, ROW - 6, function() q[2] = not q[2] save() end)
      local cx = x + width - 32
      v.line(cx - 5, ry + 13, cx + 5, ry + 23, theme.dim, 2) v.line(cx + 5, ry + 13, cx - 5, ry + 23, theme.dim, 2)
      C.hit(self, cx - 14, ry, 30, ROW - 6, function() table.remove(self.list, n) save() end)
    end
    if #self.list > self.rows then local k = self.rows * ROW v.fill(x + width - 9, y + 64 + k * self.top / #self.list, 4, k * self.rows / #self.list, theme.line, 1, 2) end
    v.text(x + 18, y + height - 34, done .. " з " .. #self.list .. " зроблено", theme.dim, 15)
    if done > 0 then C.press(self, x + width - 194, y + height - 44, 180, 34, "Прибрати зроблені", function()
      for i = #self.list, 1, -1 do if self.list[i][2] then table.remove(self.list, i) end end
      save()
    end, theme.title) end
  end
  function w:move(_, y)
    if not self.held then return end
    local n = math.max(1, math.min(#self.list, (y - self.listY) // ROW + 1 + self.top))
    if n ~= self.held then table.insert(self.list, n, table.remove(self.list, self.held)) self.held, self.moved = n, true C.draw(self) end
  end
  function w:up() if self.held then self.held = nil if self.moved then self.moved = nil save() else C.draw(self) end end end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  function w:char(c) self.input:char(c) C.draw(self) end
  function w:paste(t) self.input:paste(t) C.draw(self) end
  function w:key(k, mods) if k == 257 or k == 335 then add() elseif self.input:key(k, mods) then C.draw(self) end end
  return w
end}
