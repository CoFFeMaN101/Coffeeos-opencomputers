local C = ...
local v, theme = C.v, C.theme
-- a timer and a stopwatch by real seconds, alarms by the time of the world; all of it goes on with the window closed
C.time = C.time or {watch = 0}
local T = C.time
local function alarms() local l = {} for h, m, on in (C.settings.alarms or ""):gmatch("(%d+):(%d+)=(%d)") do l[#l + 1] = {tonumber(h), tonumber(m), on == "1"} end return l end
local function keep(l) local t = {} for _, a in ipairs(l) do t[#t + 1] = string.format("%02d:%02d=%d", a[1], a[2], a[3] and 1 or 0) end C.settings.alarms = table.concat(t, ",") C.saveSettings() end
local function ring(title, text) T.ring = 8 C.notify(title, text, "clock") end
C.jobs.clock = function()
  if T.till and computer.uptime() >= T.till then T.till = nil ring("Час вийшов!", "Таймер на " .. C.long(T.set or 0)) end
  if (T.ring or 0) > 0 then T.ring = T.ring - 1 computer.beep(1400, 0.08) computer.beep(1400, 0.08) end
  local w = C.monitor("getWorld")
  if not w then return end
  local now = ((w.time + 6000) % 24000) / 1000 * 60 // 1
  if T.was and T.was ~= now then
    for _, a in ipairs(alarms()) do
      local at = a[1] * 60 + a[2]
      if a[3] and (T.was < at and at <= now or T.was > now and now - T.was < -600 and (at > T.was or at <= now)) then ring("Будильник", string.format("У світі %02d:%02d", a[1], a[2])) end
    end
  end
  T.was = now
end
return {name = "Годинник", color = 0x4A6FA5, new = function()
  local w = {w = 560, h = 520, fixed = true, page = 1, every = 0.25}
  local function hms(s, small) s = math.max(0, s) local h, m = s // 3600, s // 60 % 60 return (h > 0 and string.format("%d:", h) or "") .. string.format("%02d:%02d", m // 1, s // 1 % 60) .. (small and string.format(".%d", s * 10 // 1 % 10) or "") end
  function w:paint(x, y, width, height)
    local world = C.monitor("getWorld")
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    for i, t in ipairs {"Таймер", "Секундомір", "Будильник"} do local on = self.page == i C.press(self, x + 16 + (i - 1) * 178, y + 14, 170, 36, t, function() self.page = i C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    local now = computer.uptime()
    if self.page == 1 then
      local left = T.till and T.till - now or T.rest or 0
      C.middle(x, y + 80, width, 90, hms(math.ceil(left)), T.till and theme.accent2 or theme.text, 74, "bold")
      if T.set and left > 0 then v.fill(x + 60, y + 190, width - 120, 8, theme.line, 1, 4) local n = (width - 120) * left / T.set if n > 8 then v.fill(x + 60, y + 190, math.min(width - 120, n), 8, theme.accent2, 1, 4) end end
      for i, m in ipairs {1, 3, 5, 10, 15, 20, 30, 60} do
        C.press(self, x + 40 + (i - 1) % 4 * 122, y + 224 + (i - 1) // 4 * 48, 114, 40, m .. " хв", function() T.set, T.till, T.rest = m * 60, computer.uptime() + m * 60, nil C.draw(self) end, theme.title, theme.text)
      end
      C.press(self, x + 40, y + 330, 236, 42, "Свій час…", function() C.ask {title = "Таймер", text = "Скільки хвилин? Можна 1.5 або 2:30", input = "", done = function(t)
        local m, s = t:match("^%s*(%d+):(%d+)%s*$")
        local n = m and m * 60 + s or tonumber((t:gsub(",", "."))) and tonumber((t:gsub(",", "."))) * 60
        if n and n > 0 and n < 360000 then T.set, T.till, T.rest = n, computer.uptime() + n, nil C.draw(self) end
      end} end, theme.title, theme.text)
      if T.till or T.rest then
        C.press(self, x + 284, y + 330, 114, 42, T.till and "Пауза" or "Далі", function() if T.till then T.rest, T.till = T.till - computer.uptime(), nil else T.till, T.rest = computer.uptime() + T.rest, nil end C.draw(self) end)
        C.press(self, x + 406, y + 330, 114, 42, "Скинути", function() T.till, T.rest, T.set, T.ring = nil, nil, nil, 0 C.draw(self) end, theme.title, theme.text)
      end
      C.middle(x, y + 400, width, 24, "Вікно можна закрити, таймер цокає далі", theme.dim, 14)
    elseif self.page == 2 then
      local n = T.watch + (T.from and now - T.from or 0)
      C.middle(x, y + 90, width, 90, hms(n, true), T.from and theme.green or theme.text, 74, "bold")
      C.press(self, x + 100, y + 210, 170, 44, T.from and "Стоп" or "Старт", function() if T.from then T.watch, T.from = T.watch + computer.uptime() - T.from, nil else T.from = computer.uptime() end C.draw(self) end)
      C.press(self, x + 290, y + 210, 170, 44, T.from and "Коло" or "Скинути", function() if T.from then T.laps = T.laps or {} table.insert(T.laps, 1, T.watch + computer.uptime() - T.from) else T.watch, T.laps = 0, nil end C.draw(self) end, theme.title, theme.text)
      for i, l in ipairs(T.laps or {}) do
        if i > 7 then break end
        local before = T.laps[i + 1] or 0
        v.text(x + 110, y + 254 + i * 26, "Коло " .. #T.laps - i + 1, theme.dim, 16) v.text(x + 230, y + 254 + i * 26, hms(l - before, true), theme.text, 16) v.text(x + 370, y + 254 + i * 26, hms(l, true), theme.dim, 16)
      end
    else
      local t = world and (world.time + 6000) % 24000 / 1000 * 60 // 1 or 0
      C.middle(x, y + 66, width, 60, string.format("%02d:%02d", t // 60, t % 60), theme.text, 46, "bold")
      C.middle(x, y + 124, width, 22, "Час у світі гри. Доба триває 20 хвилин", theme.dim, 14)
      local l = alarms()
      for i, a in ipairs(l) do
        if i > 5 then break end
        local ry = y + 158 + (i - 1) * 48
        v.fill(x + 40, ry, width - 80, 42, theme.title, 1, 10)
        v.text(x + 58, ry + 8, string.format("%02d:%02d", a[1], a[2]), a[3] and theme.text or theme.dim, 22, "bold")
        v.fill(x + width - 190, ry + 9, 46, 24, a[3] and theme.accent or theme.line, 1, 12) v.circle(x + width - 190 + (a[3] and 34 or 12), ry + 21, 9, 0xFFFFFF)
        C.hit(self, x + width - 200, ry, 66, 42, function() a[3] = not a[3] keep(l) C.draw(self) end)
        C.press(self, x + width - 128, ry + 6, 78, 30, "Прибрати", function() table.remove(l, i) keep(l) C.draw(self) end, theme.field, theme.red)
      end
      local function add(h, m) if #l < 5 then l[#l + 1] = {h, m, true} keep(l) C.draw(self) end end
      for i, q in ipairs {{"Світанок", 6, 0}, {"Полудень", 12, 0}, {"Вечір", 18, 30}} do C.press(self, x + 40 + (i - 1) * 118, y + 408, 112, 38, q[1], function() add(q[2], q[3]) end, theme.title, theme.text) end
      C.press(self, x + 394, y + 408, 126, 38, "+ Свій час", function() C.ask {title = "Будильник", text = "Година у світі, наприклад 19:20", input = "", done = function(s) local h, m = s:match("(%d+)[:%.](%d+)") h, m = tonumber(h), tonumber(m) if h and h < 24 and m < 60 then add(h, m) end end} end)
    end
  end
  return w
end}
