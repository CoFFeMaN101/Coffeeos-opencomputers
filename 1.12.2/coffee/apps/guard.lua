local C = ...
local v, theme = C.v, C.theme

return {name = "Охорона", color = 0x4C6FA8, new = function()
  local w = {w = 880, h = 560, least = {700, 380}, every = 2, top = 0, from = 0}
  local SIDE = 320
  local function set(d, r) C.monitor("setRadius", d.id, math.max(0, math.min(256, r))) C.devices(true) C.draw(w) end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    height = height - 12
    v.fill(x, y, SIDE, height, theme.panel)
    v.text(x + 18, y + 14, "Під охороною", theme.text, 18, "bold")
    local list, ids = {}, {}
    for _, d in ipairs(C.devices()) do if d.radius and d.radius > 0 or d.kind == "place" then list[#list + 1] = d ids[#ids + 1] = d.id end end
    if #ids > 0 then C.press(self, x + SIDE - 118, y + 10, 104, 30, "Показати", function()
      local ok = C.monitor("highlight", C.user() or "", ids, 20)
      C.notify(ok and "Показую зони 20 секунд" or "Не видно звідси", ok and "Блоки й межі видно крізь стіни" or "Вони в іншому вимірі", "guard")
    end, theme.title) end
    local ROW = 78
    local rows = math.max(1, (height - 60) // ROW)
    self.most = math.max(0, #list - rows)
    self.top = math.max(0, math.min(self.top, self.most))
    if #list == 0 then
      for i, t in ipairs {"Присядь і клацни зчитувачем", "по будь-якому блоку, а потім", "по цьому монітору.", "", "Або вибери «Охорона» на", "картці в «Пристроях»."} do v.text(x + 18, y + 38 + i * 22, t, theme.dim, 15) end
    end
    for i = 1, math.min(rows, #list) do
      local d = list[i + self.top]
      local ry = y + 54 + (i - 1) * ROW
      v.fill(x + 10, ry, SIDE - 20, ROW - 8, theme.title, 1, 10)
      if d.inside and d.inside > 0 then v.outline(x + 10, ry, SIDE - 20, ROW - 8, theme.red, 2, 10) end
      v.clip(x + 10, ry, SIDE - 60, ROW)
      v.text(x + 22, ry + 8, d.name, theme.text, 16, "bold")
      v.clip(x, y, width, height)
      v.text(x + 22, ry + 34, d.radius > 0 and string.format("%d блоків", d.radius) or "вимкнено", d.radius > 0 and theme.text or theme.dim, 15)
      v.text(x + 22, ry + 52, string.format("%d %d %d", d.x or 0, d.y or 0, d.z or 0), theme.dim, 12)
      local step = d.radius >= 32 and 16 or d.radius >= 8 and 8 or 4
      C.press(self, x + SIDE - 140, ry + 34, 34, 28, "−", function() set(d, d.radius - (d.radius > 32 and 16 or d.radius > 8 and 8 or 4)) end, theme.field)
      C.press(self, x + SIDE - 100, ry + 34, 34, 28, "+", function() set(d, d.radius + step) end, theme.field)
      C.press(self, x + SIDE - 54, ry + 34, 34, 28, "×", function()
        if d.kind == "place" then C.monitor("removeDevice", d.id) C.devices(true) C.draw(w) else set(d, 0) end
      end, theme.field, theme.red)
      C.hit(self, x + 10, ry, SIDE - 150, 30, function()
        C.ask {title = "Перейменувати", text = "Нова назва:", input = d.name, done = function(t) if t:find("%S") then C.monitor("setDevice", d.id, t, d.group) C.devices(true) C.draw(w) end end}
      end)
    end

    -- the journal
    local X, R = x + SIDE + 18, x + width - 16
    v.text(X, y + 14, "Журнал візитів", theme.text, 18, "bold")
    local n = math.max(1, (height - 62) // 46)
    local l, all = C.monitor("getVisits", self.from + 1, n)
    l, all = l or {}, all or 0
    self.all, self.n = all, n
    if all > 0 then C.press(self, R - 100, y + 10, 100, 30, "Очистити", function()
      C.ask {title = "Очистити журнал", text = "Стерти всі записи?", ok = "Стерти", danger = true, done = function() C.monitor("clearVisits") C.draw(w) end}
    end, theme.title) end
    if all == 0 then v.text(X, y + 60, "Поки що ніхто не приходив", theme.dim, 16) end
    for i, e in ipairs(l) do
      local ry = y + 54 + (i - 1) * 46
      v.line(X, ry + 42, R, ry + 42, theme.line, 1, 0.6)
      v.circle(X + 8, ry + 14, 5, e.what == "chest" and theme.accent2 or (e.what == "gone" or e.what == "turret" or e.what == "lock") and theme.red or theme.blue)
      local a = e.what == "lock" and e.who .. (e.more == "break" and " хотів зламати «" or e.more == "place" and " хотів поставити блок біля «" or " хотів відкрити «") .. e.device .. "»" or e.what == "chest" and e.who .. " відкриває «" .. e.device .. "»" or e.what == "gone" and "Зник блок: " .. e.device or e.what == "turret" and "«" .. e.device .. "» помітила: " .. e.who or e.who .. " біля «" .. e.device .. "»" .. (e.more ~= "" and ", за " .. e.more .. " бл." or "")
      v.clip(X, ry, R - X - 96, 44)
      v.text(X + 24, ry + 3, a, theme.text, 15)
      if e.what == "chest" then v.text(X + 24, ry + 22, e.more ~= "" and e.more or "нічого не взяв і не поклав", theme.dim, 13) end
      v.clip(x, y, width, height)
      v.text(R - v.textWidth(e.time, 13), ry + 5, e.time, theme.dim, 13)
    end
    self.sx = x + SIDE
  end
  function w:move(x) self.mx = x end
  function w:scroll(d)
    if (self.mx or 0) < (self.sx or 0) then self.top = self.top - d else self.from = math.max(0, math.min((self.all or 0) - (self.n or 1), self.from - d * 3)) // 1 self.from = math.max(0, self.from) end
    C.draw(self)
  end
  return w
end}
