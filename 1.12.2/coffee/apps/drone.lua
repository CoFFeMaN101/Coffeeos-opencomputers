local C = ...
local v, theme = C.v, C.theme

-- the eyes of a drone; flying itself is done by the mod
return {name = "Дрон", color = 0x5B6B86, new = function()
  local w = {w = 720, h = 640, least = {700, 610}, every = 2, page = 1, drone = true}
  local FAR = {250, 500, 1000, 2000, 5000} -- the last one: as far as the antenna reaches
  local was = {}
  -- key, name, what it can be, how it is written
  local SET = {
    {"far", "Дальність зв'язку", FAR, function(n) return n == 5000 and "Макс" or n .. " м" end, 5000},
    {"sens", "Мишка", {0.4, 0.7, 1, 1.5, 2.2}, function(n) return string.format("%d%%", (n * 100 + 0.5) // 1) end, 1},
    {"power", "Мотори", {0.6, 0.8, 1, 1.3, 1.6}, function(n) return string.format("%d%%", (n * 100 + 0.5) // 1) end, 1},
    {"tilt", "Кут камери в акро", {0, 10, 20, 30, 45}, function(n) return n .. "°" end, 20},
    {"fov", "Поле зору", {0, 75, 90, 105, 120}, function(n) return n == 0 and "Авто" or n .. "°" end, 0},
    {"bat", "Батарея", {1, 2, 4, 8, 0}, function(n) return n == 0 and "Без меж" or n == 1 and "Звичайна" or "×" .. n end, 1},
    {"guard", "Захист дому від ТНТ", {0, 25, 50, 100, 200}, function(n) return n == 0 and "Ні" or n .. " м" end, 50},
  }
  local function get(k, usual) return tonumber((C.settings.drone or ""):match("%f[%w]" .. k .. "=([%d.]+)")) or usual end
  local function set(k, n)
    local t = {}
    for a, b in (C.settings.drone or ""):gmatch("(%w+)=([%d.]+)") do if a ~= k then t[#t + 1] = a .. "=" .. b end end
    t[#t + 1] = k .. "=" .. n
    C.settings.drone = table.concat(t, ";")
    C.saveSettings()
    C.monitor("setDrones", C.user() or "", C.settings.drone)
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
    local far = get("far", 5000)
    local ry = y
    local n, reach = C.monitor("getAntenna")
    reach = tonumber(reach) or 5000
    v.text(x + 18, ry, string.format("Зв'язок на %d м. ", math.min(far, reach)) .. (n == 0 and "Антена на даху збільшить його до 5000" or n == 6 and "Антена на повну висоту" or string.format("Антена %d з 6 блоків: вища дістане далі", n or 0)), theme.dim, 14)
    ry = ry + 26
    -- why it isn't as far as the player expects
    local _, _, apart, hidden = C.monitor("getAntenna")
    if (apart or 0) > 1 and n < 6 then v.text(x + 18, ry, C.fit(string.format("Антен окремо: %d, а рахується лише найвища. Постав їх одну на одну", apart // 1), width - 36, 14), theme.accent2, 14) ry = ry + 24
    elseif (hidden or 0) > 0 and n < 6 then v.text(x + 18, ry, C.fit("Є антена, над якою не чисте небо. Прибери блоки над нею", width - 36, 14), theme.accent2, 14) ry = ry + 24 end
    if far < reach then v.text(x + 18, ry, C.fit("Далі не пускає дальність у налаштуваннях дрона: " .. far .. " м", width - 36, 14), theme.dim, 14) ry = ry + 24 end
    -- on its way or left somewhere, near or far: back into the hands
    local function take(d)
      local ok, no
      if d.lost then ok, no = C.monitor("catchDrone", C.user() or "", d.lost, far, C.settings.drone or "") else ok, no = C.monitor("fly", C.user() or "", d.id, far, C.settings.drone or "") end
      if not ok then C.notify("Не вийшло", no or "Потрібен новіший мод Coffee PC", "drone") end
    end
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
      local dn = C.fit(d.name, 230, 16, "bold")
      v.text(x + 76, ry + 9, dn, theme.text, 16, "bold")
      -- a pencil: a click on the name gives another one
      if d.id then local px = x + 86 + v.textWidth(dn, 16, "bold") v.line(px, ry + 23, px + 9, ry + 14, theme.dim, 2) v.line(px - 1, ry + 25, px + 2, ry + 24, theme.dim, 2) end
      local pc = part * 100 // 1
      local way = d.state == 1 and string.format("Повертається додому, лишилось %d м, ще ", (d.left or 0) // 1) .. C.long(d.time or 0)
      if way then
        v.text(x + 76, ry + 32, C.fit(way .. string.format(", заряд %d%%", pc), width - 250, 14), theme.accent2, 14)
        C.press(w, x + width - 158, ry + 11, 126, 36, "Керувати", function() take(d) end)
      elseif d.lost then
        v.text(x + 76, ry + 32, C.fit(string.format(d.state == 2 and "Чекає в повітрі на %d %d %d" or "Лежить на %d %d %d", d.x, d.y, d.z) .. (d.far and string.format(", %d м звідси", d.far // 1) or ", інший вимір") .. (pc < 2 and ", розряджений" or string.format(", заряд %d%%", pc)), width - 90 - 306, 14), theme.accent2, 14)
        C.press(w, x + width - 316, ry + 11, 92, 36, "Додому", function()
          local ok, no = C.monitor("recallDrone", d.lost, C.user() or "")
          if not ok then C.notify("Не полетить", no or "Потрібен новіший мод Coffee PC", "drone") end
          C.draw(w)
        end)
        C.press(w, x + width - 218, ry + 11, 94, 36, "Показати", function()
          local ok = d.far and C.monitor("showPlace", C.user() or "", d.x, d.y, d.z, 30)
          C.notify(ok and "Підсвічую на 30 с" or "Він в іншому вимірі", string.format("%d %d %d", d.x, d.y, d.z), "drone")
        end, theme.field, theme.text)
        if d.state == 2 then C.press(w, x + width - 118, ry + 11, 90, 36, "Керувати", function() take(d) end)
        else C.press(w, x + width - 118, ry + 11, 90, 36, "Забути", function() C.monitor("forgetDrone", d.lost) C.draw(w) end, theme.field, theme.text) end
      else
        -- how fast it fills up
        local o = was[d.id]
        if not o or now - o.at > 8 then was[d.id] = {at = now, e = d.energy, rate = o and (d.energy - o.e) / (now - o.at) or 0} o = was[d.id] end
        local t = string.format("Заряд %d%%, до нього %d м", pc, d.far // 1)
        if d.charger == "off" and part < 0.95 then t = t .. ". Зарядник вимкнений, дай редстоун" elseif d.charger == "empty" and part < 0.95 then t = t .. ". У зарядника нема енергії" end
        if d.state == 2 then t = "Чекає в повітрі. " .. t end
        if part > 0.995 then t = string.format("Заряджений, до нього %d м", d.far // 1) elseif o.rate > 1 then t = t .. ", повний через " .. C.long((d.max - d.energy) / o.rate) end
        v.text(x + 76, ry + 32, C.fit(t, width - 250, 14), part < 0.2 and theme.red or o.rate > 1 and theme.green or theme.dim, 14)
        if d.busy then v.text(x + width - 130, ry + 20, "У повітрі", theme.accent2, 15, "bold")
        else C.press(w, x + width - 158, ry + 11, 126, 36, "Полетіли", function()
          local ok, no = C.monitor("fly", C.user() or "", d.id, far, C.settings.drone or "")
          if not ok then C.notify("Не злетів", no or "Не вийшло", "drone") end
        end) end
      end
      if d.id then C.hit(w, x + 72, ry + 4, 260, 26, function()
        C.ask {title = "Дрон", text = "Як його назвати?", input = d.name, done = function(n)
          if n:find("%S") and not C.monitor("nameDrone", tostring(d.id // 1), n) then C.notify("Не вийшло", "Потрібен новіший мод Coffee PC", "drone") end
          C.draw(w)
        end}
      end) end
      ry = ry + 66
    end
    local hy = y + height - 100
    v.line(x + 18, hy - 8, x + width - 18, hy - 8, theme.line, 1)
    for i, t in ipairs {"F міняє «Кіно» на FPV. Кіно: W A S D і стрілки, кнопки мишкою, 1 сісти, 2 додому, 3 режими, R фото", "FPV: W A S D і мишка, пробіл і Shift — вище й нижче, Ctrl — швидше, H — додому, 1 звичайний, 2 акро", "M — карта, N — нічне бачення, E — вантаж, B — запалений ТНТ, Esc — вийти", "Зарядник OpenComputers поруч (з редстоуном) заряджає дрон сам"} do v.text(x + 18, hy + (i - 1) * 24, C.fit(t, width - 36, 14), theme.dim, 14) end
  end

  local function options(x, y, width)
    for i, s in ipairs(SET) do row(x + 18, y + (i - 1) * 60, s[2], s[3], get(s[1], s[5]), s[4], function(n) set(s[1], n) end) end
    local n, reach = C.monitor("getAntenna")
    if tonumber(reach) then
      v.text(x + 170, y + 1, string.format(n == 0 and "без антени до %d м" or "антена %d бл., до %d м", table.unpack(n == 0 and {reach} or {n, reach})), theme.accent2, 13)
      -- what the antenna doesn't reach
      for k, m in ipairs(FAR) do if m > reach and m < 5000 then v.fill(x + 18 + (k - 1) * 84, y + 23, 78, 30, theme.window, 0.65) end end
    end
    local by = y + #SET * 60 + 6
    for i, o in ipairs {{"auto", "Сам повертається, коли заряду лише на дорогу назад", 1}, {"acro", "Злітати одразу в акро", 0}, {"map", "Карта в кутку (M розгортає її)", 1}} do
      local on = get(o[1], o[3]) ~= 0
      v.fill(x + 18, by, 46, 24, on and theme.accent or theme.line, 1, 12)
      v.circle(x + 18 + (on and 34 or 12), by + 12, 9, 0xFFFFFF)
      v.text(x + 76, by + 3, o[2], theme.text, 15)
      C.hit(w, x + 14, by - 4, 460, 32, function() set(o[1], on and 0 or 1) end)
      by = by + 34
    end
    -- what it tells its pilot, and only him
    local nx = x + 460
    v.text(nx, y, "Сповіщення, лише тобі", theme.text, 15, "bold")
    for i, o in ipairs {{"charge", "Мало заряду, розрядився"}, {"way", "Повертається, долетів"}, {"ready", "Зарядився чи не може"}, {"hands", "Хтось забрав"}} do
      local on, oy = get(o[1], 1) ~= 0, y + 28 + (i - 1) * 38
      v.fill(nx, oy, 46, 24, on and theme.accent or theme.line, 1, 12)
      v.circle(nx + (on and 34 or 12), oy + 12, 9, 0xFFFFFF)
      v.text(nx + 56, oy + 3, C.fit(o[2], width - 460 - 64, 14), theme.text, 14)
      C.hit(w, nx - 4, oy - 4, width - 462, 32, function() set(o[1], on and 0 or 1) end)
    end
    -- numbers with a step; in the air they are under the three dots
    for i, o in ipairs {{"rth", "Висота повернення", 30, 10, 100, 10, " м"}, {"ceil", "Попередити, коли вище", 120, 30, 250, 10, " м"}, {"crit", "Критичний заряд", 10, 5, 30, 5, "%"}, {"low", "Малий заряд", 25, 10, 50, 5, "%"}} do
      local n, oy = get(o[1], o[3]), y + 196 + (i - 1) * 60
      v.text(nx, oy, o[2], theme.text, 15, "bold")
      C.press(w, nx, oy + 23, 34, 30, "−", function() set(o[1], string.format("%d", math.max(o[4], n - o[6]))) end, theme.title, theme.text)
      C.middle(nx + 34, oy + 23, 86, 30, string.format("%d", n) .. o[7], theme.text, 16)
      C.press(w, nx + 120, oy + 23, 34, 30, "+", function() set(o[1], string.format("%d", math.min(o[5], n + o[6]))) end, theme.title, theme.text)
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
