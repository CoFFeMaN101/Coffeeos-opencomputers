local C = ...
local v, theme = C.v, C.theme

-- the eyes of a drone; flying itself is done by the mod
return {name = "Дрон", color = 0x5B6B86, new = function()
  local w = {w = 680, h = 540, least = {600, 480}, every = 2, page = 1}
  local FAR = {250, 500, 1000, 2000, 5000}
  local was = {}
  -- key, name, what it can be, how it is written
  local SET = {
    {"sens", "Мишка", {0.4, 0.7, 1, 1.5, 2.2}, function(n) return string.format("%d%%", (n * 100 + 0.5) // 1) end, 1},
    {"power", "Мотори", {0.6, 0.8, 1, 1.3, 1.6}, function(n) return string.format("%d%%", (n * 100 + 0.5) // 1) end, 1},
    {"tilt", "Кут камери в акро", {0, 10, 20, 30, 45}, function(n) return n .. "°" end, 20},
    {"fov", "Поле зору", {0, 75, 90, 105, 120}, function(n) return n == 0 and "Авто" or n .. "°" end, 0},
    {"guard", "Захист дому від ТНТ", {0, 25, 50, 100, 200}, function(n) return n == 0 and "Ні" or n .. " м" end, 50},
  }
  local function get(k, usual) return tonumber((C.settings.drone or ""):match("%f[%w]" .. k .. "=([%d.]+)")) or usual end
  local function set(k, n)
    local t = {}
    for a, b in (C.settings.drone or ""):gmatch("(%w+)=([%d.]+)") do if a ~= k then t[#t + 1] = a .. "=" .. b end end
    t[#t + 1] = k .. "=" .. n
    C.settings.drone = table.concat(t, ";")
    C.saveSettings()
    C.draw(w)
  end

  local function row(x, y, name, l, now, write, choose)
    v.text(x, y, name, theme.text, 15, "bold")
    for i, n in ipairs(l) do
      local on = n == now
      C.press(w, x + (i - 1) * 84, y + 23, 78, 30, write(n), function() choose(n) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
  end

  local function list(x, y, width, height, l)
    local far = get("far", 1000)
    row(x + 18, y, "Дальність зв'язку", FAR, far, function(n) return n .. " м" end, function(n) set("far", n) end)
    local ry = y + 68
    if not l then C.middle(x, ry + 60, width, 30, "Потрібен новіший мод Coffee PC", theme.dim, 17) return end
    if #l == 0 then
      C.icon("drone", x + width / 2 - 36, ry + 16, 72)
      C.middle(x, ry + 100, width, 28, "Дронів поруч не видно", theme.text, 18, "bold")
      C.middle(x, ry + 128, width, 24, "Збери дрон OpenComputers і постав не далі 64 блоків від монітора", theme.dim, 15)
    end
    local now = computer.uptime()
    for i, d in ipairs(l) do
      if ry + 66 > y + height - 112 then break end
      local part = d.max > 0 and d.energy / d.max or 0
      v.fill(x + 18, ry, width - 36, 58, theme.title, 1, 12)
      C.icon("drone", x + 28, ry + 11, 36)
      v.text(x + 76, ry + 9, C.fit(d.name, width - 330, 16, "bold"), theme.text, 16, "bold")
      local pc = part * 100 // 1
      if d.lost then
        v.text(x + 76, ry + 32, C.fit(string.format("Лежить на %d %d %d", d.x, d.y, d.z) .. (d.far and string.format(", %d м звідси", d.far // 1) or ", інший вимір") .. (pc < 2 and ", розряджений" or string.format(", заряд %d%%", pc)), width - 330, 14), theme.accent2, 14)
        C.press(w, x + width - 230, ry + 11, 104, 36, "Показати", function()
          local ok = d.far and C.monitor("showPlace", C.user() or "", d.x, d.y, d.z, 30)
          C.notify(ok and "Підсвічую на 30 с" or "Він в іншому вимірі", string.format("%d %d %d", d.x, d.y, d.z), "drone")
        end, theme.field, theme.text)
        C.press(w, x + width - 118, ry + 11, 90, 36, "Забути", function() C.monitor("forgetDrone", d.lost) C.draw(w) end, theme.field, theme.text)
      else
        -- how fast it fills up
        local o = was[d.id]
        if not o or now - o.at > 8 then was[d.id] = {at = now, e = d.energy, rate = o and (d.energy - o.e) / (now - o.at) or 0} o = was[d.id] end
        local t = string.format("Заряд %d%%, до нього %d м", pc, d.far // 1)
        if part > 0.995 then t = string.format("Заряджений, до нього %d м", d.far // 1) elseif o.rate > 1 then t = t .. ", повний через " .. C.long((d.max - d.energy) / o.rate) end
        v.text(x + 76, ry + 32, C.fit(t, width - 250, 14), part < 0.2 and theme.red or o.rate > 1 and theme.green or theme.dim, 14)
        if d.busy then v.text(x + width - 130, ry + 20, "У повітрі", theme.accent2, 15, "bold")
        else C.press(w, x + width - 158, ry + 11, 126, 36, "Полетіли", function()
          local ok, no = C.monitor("fly", C.user() or "", d.id, far, C.settings.drone or "")
          if not ok then C.notify("Не злетів", no or "Не вийшло", "drone") end
        end) end
      end
      ry = ry + 66
    end
    local hy = y + height - 100
    v.line(x + 18, hy - 8, x + width - 18, hy - 8, theme.line, 1)
    for i, t in ipairs {"W A S D — летіти, мишка — дивитись, пробіл і Shift — вище й нижче, Ctrl — швидше", "M — акро, H — додому, N — нічне бачення, Esc — закінчити", "E — підібрати або скинути вантаж, B — скинути запалений ТНТ", "Зарядник OpenComputers поруч (з редстоуном) заряджає дрон сам"} do v.text(x + 18, hy + (i - 1) * 24, C.fit(t, width - 36, 14), theme.dim, 14) end
  end

  local function options(x, y, width)
    for i, s in ipairs(SET) do row(x + 18, y + (i - 1) * 64, s[2], s[3], get(s[1], s[5]), s[4], function(n) set(s[1], n) end) end
    local by = y + #SET * 64 + 4
    for i, o in ipairs {{"auto", "Сам повертається, коли заряду лише на дорогу назад", 1}, {"acro", "Злітати одразу в акро", 0}} do
      local on = get(o[1], o[3]) ~= 0
      v.fill(x + 18, by, 46, 24, on and theme.accent or theme.line, 1, 12)
      v.circle(x + 18 + (on and 34 or 12), by + 12, 9, 0xFFFFFF)
      v.text(x + 76, by + 3, o[2], theme.text, 15)
      C.hit(w, x + 14, by - 4, 460, 32, function() set(o[1], on and 0 or 1) end)
      by = by + 36
    end
  end

  function w:paint(x, y, width, height)
    local l = self.page == 1 and C.monitor("getDrones")
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    for i, t in ipairs {"Політ", "Налаштування"} do
      local on = self.page == i
      C.press(self, x + 18 + (i - 1) * 146, y + 14, 138, 32, t, function() self.page = i C.draw(w) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    if self.page == 1 then list(x, y + 60, width, height - 60, l) else options(x, y + 62, width) end
  end
  return w
end}
