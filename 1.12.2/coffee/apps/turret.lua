local C = ...
local v, theme = C.v, C.theme

-- turrets near the monitor and the alarm; both work in the mod, with the computer off, too
local MODES = {[0] = {"Спить", "Не стріляє"}, {"Моби", "Ворожі моби"}, {"Моби й чужі", "Ворожі моби й незнайомі гравці"}, {"Лише чужі", "Незнайомі гравці"}, {"Попереджає", "Каже чужим іти геть, не стріляє"}}

return {name = "Захист", color = 0xD24B4B, new = function()
  local w = {w = 880, h = 600, least = {800, 540}, every = 1}
  local function set(id, ...)
    local ok, why = C.monitor("setTurret", id, ...)
    if not ok and why then C.notify("Захист", why, "turret") end
    C.draw(w)
  end
  local function alarm(...) C.monitor("setAlarm", ...) C.draw(w) end

  local function switch(x, y, width, name, on, f)
    v.fill(x, y, 46, 24, on and theme.accent or theme.line, 1, 12)
    v.circle(x + (on and 34 or 12), y + 12, 9, 0xFFFFFF)
    v.text(x + 58, y + 3, C.fit(name, width - 58, 15), theme.text, 15)
    C.hit(w, x - 4, y - 4, width, 32, function() f(not on) end)
  end
  local function choose(x, y, name, list, now, write, f, bw)
    v.text(x, y + 7, name, theme.text, 15)
    for i, n in ipairs(list) do
      local on = n == now
      C.press(w, x + 104 + (i - 1) * (bw + 6), y, bw, 30, write(n), function() f(n) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
  end

  function w:paint(x, y, width, height)
    local a, byTurret, byGuard = C.monitor("getAlarm")
    local l = a and C.monitor("getTurrets") or {}
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    if not a then C.middle(x, y + height / 2 - 20, width, 30, "Потрібен новіший мод Coffee PC", theme.dim, 17) return end
    for i, t in ipairs(l) do if t.name == "Турель" and #l > 1 then t.name = "Турель " .. i end end
    -- the alarm
    local lw = 264
    v.fill(x, y, lw, height, theme.panel)
    local blink = a.on and computer.uptime() % 2 < 1
    v.fill(x + 16, y + 16, lw - 32, 118, a.on and theme.red or theme.title, blink and 0.75 or 1, 14)
    C.middle(x + 16, y + 32, lw - 32, 30, a.on and "ТРИВОГА" or "Спокійно", a.on and 0xFFFFFF or theme.green, 24, "bold")
    C.middle(x + 16, y + 64, lw - 32, 22, a.on and C.fit((a.who ~= "" and a.who .. ", " or "") .. "ще " .. a.left // 1 .. " с", lw - 50, 15) or "Чужих немає", a.on and 0xFFFFFF or theme.dim, 15)
    C.press(self, x + 60, y + 92, lw - 120, 32, a.on and "Відбій" or "Підняти тривогу", function() alarm("on", not a.on, C.user() or "") end, a.on and 0xFFFFFF or theme.field, a.on and 0xB02A2A or theme.text)
    local ay = y + 154
    v.text(x + 18, ay, "Починається, коли", theme.dim, 14)
    switch(x + 18, ay + 26, lw - 30, "турель бачить чужого", byTurret, function(n) alarm("turret", n) end)
    switch(x + 18, ay + 60, lw - 30, "бачить «Охорона»", byGuard, function(n) alarm("guard", n) end)
    v.text(x + 18, ay + 102, "Під час тривоги", theme.dim, 14)
    switch(x + 18, ay + 128, lw - 30, "звук сирени", a.siren, function(n) alarm("siren", n) end)
    v.text(x + 18, ay + 168, "Триває", theme.text, 15)
    for i, n in ipairs {15, 30, 60, 180} do local on = a.length == n C.press(self, x + 18 + (i - 1) * 58, ay + 192, 54, 30, n < 180 and n .. " с" or "3 хв", function() alarm("length", n) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    for i, t in ipairs {"Світло й двері налаштуй", "у «Домі»: три крапки", "на вимикачі, «Під час", "тривоги…»"} do v.text(x + 18, ay + 236 + (i - 1) * 19, t, theme.dim, 14) end

    local cx, cw = x + lw + 18, width - lw - 36
    if #l == 0 then
      C.icon("turret", cx + cw / 2 - 40, y + height / 2 - 150, 80)
      C.middle(cx, y + height / 2 - 50, cw, 30, "Турелей поруч немає", theme.text, 19, "bold")
      for i, t in ipairs {"Постав турель не далі 64 блоків від монітора,", "на підлогу або під стелю.", "Їй потрібен кабель IC2 (200 EU за постріл)", "або скриня зі стрілами впритул."} do C.middle(cx, y + height / 2 - 24 + i * 22, cw, 22, t, theme.dim, 15) end
      return
    end
    local t = l[1]
    for _, q in ipairs(l) do if q.id == self.who then t = q end end
    self.who = t.id
    -- as many as fit; the arrows go to the others
    local names, all, at = {}, 0, 1
    for i, q in ipairs(l) do
      local name = C.fit(q.name, 130, 15)
      names[i] = {name, v.textWidth(name, 15) + 34}
      all = all + names[i][2] + 8
      if q == t then at = i end
    end
    local tx, stop, first = cx, cx + cw, 1
    if all - 8 > cw then
      local function go(d) return function() self.who = l[(at + d - 1) % #l + 1].id C.draw(self) end end
      C.press(self, cx, y + 14, 34, 32, "<", go(-1), theme.title, theme.text)
      C.press(self, cx + cw - 34, y + 14, 34, 32, ">", go(1), theme.title, theme.text)
      local s = at .. "/" .. #l
      local sw = v.textWidth(s, 14)
      v.text(cx + cw - 44 - sw, y + 22, s, theme.dim, 14)
      tx, stop = cx + 42, cx + cw - 54 - sw
      local room = stop - tx - names[at][2]
      first = at
      while first > 1 and room >= names[first - 1][2] + 8 do first = first - 1 room = room - names[first][2] - 8 end
    end
    for i = first, #l do
      local q, name, tw = l[i], names[i][1], names[i][2]
      if tx + tw > stop then break end
      v.fill(tx, y + 14, tw, 32, q == t and theme.accent or theme.title, 1, 10)
      v.circle(tx + 14, y + 30, 4, q.target and theme.red or q.mode == 0 and theme.dim or theme.green)
      v.text(tx + 24, y + 21, name, q == t and 0xFFFFFF or theme.text, 15)
      C.hit(self, tx, y + 14, tw, 32, function() self.who = q.id C.draw(self) end)
      tx = tx + tw + 8
    end
    local ry = y + 60
    v.fill(cx, ry, cw, 92, theme.title, 1, 14)
    local cost = t.cost or 200
    local shots = t.arms == 2 and 0 or t.energy < cost and (t.energy >= 200 and 1 or 0) or t.energy // cost
    if t.arms == 1 then t.arrows = 0 end
    v.text(cx + 18, ry + 12, t.target and "Бачить: " .. C.fit(t.target, 250, 19, "bold") or t.steered and "Керують вручну" or t.mode == 0 and "Спить" or t.rests and "Чекає ночі" or "Пильнує", t.target and theme.red or (t.mode == 0 or t.rests) and theme.dim or theme.green, 19, "bold")
    v.text(cx + 18, ry + 40, string.format("Збито: %d, до неї %d м, поставив %s", t.kills, t.far // 1, t.owner), theme.dim, 14)
    local empty = shots == 0 and t.arrows == 0
    v.text(cx + 18, ry + 62, C.fit(empty and "Немає ні енергії, ні стріл" or (t.max > 0 and string.format("Енергія: %s EU (%d пострілів)", C.short(t.energy // 1), shots) or "") .. (t.arrows > 0 and (t.max > 0 and ", " or "") .. "стріл: " .. t.arrows // 1 or ""), cw - (#l > 1 and 312 or 172), 15), empty and theme.red or theme.text, 15)
    C.press(self, cx + cw - 146, ry + 14, 130, 34, "Керувати", function()
      local ok, why = C.monitor("steerTurret", C.user() or "", t.id)
      if not ok then C.notify(t.name, why or "Не вийшло", "turret") end
    end)
    if #l > 1 then C.press(self, cx + cw - 286, ry + 52, 132, 28, "Усім так само", function()
      C.ask {title = "Турелі", text = "Дати всім турелям (" .. #l .. ") такі самі налаштування, як у «" .. t.name .. "»?", ok = "Дати", done = function()
        for _, q in ipairs(l) do if q ~= t then C.monitor("setTurret", q.id, "like", t.id) end end
        C.draw(self)
      end}
    end, theme.field, theme.text) end
    C.press(self, cx + cw - 146, ry + 52, 130, 28, "Назва…", function() C.ask {title = "Турель", text = "Як її назвати?", input = t.name, done = function(n) if n:find("%S") then set(t.id, "name", n) end end} end, theme.field, theme.text)
    ry = ry + 108
    local bw = (cw - 32) / 5
    for i, m in ipairs {0, 1, 2, 3, 4} do local on = t.mode == m C.press(self, cx + (i - 1) * (bw + 8), ry, bw, 36, MODES[m][1], function() set(t.id, "mode", m) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    v.text(cx, ry + 46, C.fit(MODES[t.mode][2] .. (t.mode >= 2 and t.mode < 4 and not t.pvp and ". У світі вимкнено PvP, тож по гравцях не стріляє" or ""), cw, 14), t.mode >= 2 and t.mode < 4 and not t.pvp and theme.accent2 or theme.dim, 14)
    ry = ry + 78
    choose(cx, ry, "Бачить на", t.most and {8, 16, 24, 32, 48, 64} or {8, 16, 24, 32, 48}, t.radius, function(n) return n .. " м" end, function(n) set(t.id, "radius", n) end, 64)
    choose(cx, ry + 38, "Чекає", {0, 3, 5, 10, 20}, t.grace, function(n) return n .. " с" end, function(n) set(t.id, "grace", n) end, 64)
    ry = ry + 78
    if t.night ~= nil then
      switch(cx, ry, 220, "лише вночі", t.night, function(n) set(t.id, "night", n) end)
      local bx = cx + cw
      for _, p in ipairs {{"log", "Кого збила", 112}, {"arms", "Зброя", 80, t.powers}, {"own", "Свої", 72}} do
        if p[4] or p[1] ~= "arms" then
          local on = (self.page or "own") == p[1]
          bx = bx - p[3]
          C.press(self, bx, ry - 3, p[3], 30, p[2], function() self.page = p[1] C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
          bx = bx - 6
        end
      end
      ry = ry + 42
    end
    if self.page == "arms" and t.powers then
      choose(cx, ry, "Стріляє", {0, 1, 2}, t.arms, function(n) return ({[0] = "Лазер і стріли", "Лише лазер", "Лише стріли"})[n] end, function(n) set(t.id, "arms", n) end, 132)
      ry = ry + 42
      -- a slider for everybody it may meet; its places are not even, as the powers are not
      for _, k in ipairs {{"mobs", "Моби"}, {"men", "Гравці"}, {"bosses", "Боси"}} do
        local at, tx, tw = 1, cx + 66, 170
        for i, p in ipairs(t.powers) do if p.n == t[k[1]] then at = i end end
        local p, dim = t.powers[at], t.arms == 2
        v.text(cx, ry + 3, k[2], dim and theme.dim or theme.text, 15)
        v.fill(tx, ry + 10, tw, 6, theme.line, 1, 3)
        local step = tw / (#t.powers - 1)
        if at > 1 then v.fill(tx, ry + 10, step * (at - 1), 6, dim and theme.dim or theme.accent, 1, 3) end
        for i = 1, #t.powers do v.circle(tx + step * (i - 1), ry + 13, 3, theme.dim) end
        v.circle(tx + step * (at - 1), ry + 13, 9, dim and theme.dim or 0xFFFFFF)
        for i, q in ipairs(t.powers) do
          C.hit(self, tx + step * (i - 1.5), ry - 4, step, 34, function()
            local function go() set(t.id, k[1], q.n // 1) end
            if q.n > 10 and q.n > t[k[1]] then C.ask {title = k[2] .. ": потужність ×" .. q.n // 1, text = "Один постріл забере " .. C.short(q.cost // 1) .. " EU. Увімкнути?", ok = "Увімкнути", done = go} else go() end
          end)
        end
        v.text(tx + tw + 18, ry + 3, C.fit(string.format("×%d: %d %s, %s EU", p.n // 1, p.n * 3 // 1, p.n == 1 and "серця" or "сердець", C.short(p.cost // 1)), cw - tw - 90, 14), dim and theme.dim or theme.text, 14)
        ry = ry + 33
      end
      return
    end
    if self.page == "log" and t.log then
      local function ago(s) return s < 60 and "щойно" or s < 3600 and s // 60 .. " хв тому" or s < 86400 and s // 3600 .. " год тому" or s // 86400 .. " дн тому" end
      if #t.log == 0 then v.text(cx, ry, "Поки нікого", theme.dim, 15) end
      for i, q in ipairs(t.log) do
        if ry + 24 > y + height - 14 then break end
        v.text(cx, ry, C.fit(q.who .. (q.many > 1 and " ×" .. q.many // 1 or ""), cw - 130, 15), theme.text, 15)
        local s = ago(q.ago // 1)
        v.text(cx + cw - v.textWidth(s, 14), ry + 1, s, theme.dim, 14)
        ry = ry + 25
      end
      return
    end
    if t.safe ~= nil and t.wire then
      switch(cx, ry, cw, "чужі не зламають турель" .. (t.wire > 0 and " і її кабель (" .. t.wire // 1 .. " бл.)" or " і її кабель"), t.safe, function(n) set(t.id, "safe", n) end)
      ry = ry + 42
    end
    v.text(cx, ry, "Свої", theme.text, 16, "bold")
    v.text(cx + 48, ry + 2, "по них жодна турель не стріляє. Господар свій завжди", theme.dim, 14)
    local fx, fy = cx, ry + 30
    for _, n in ipairs(t.friends) do
      local tw = v.textWidth(n, 15) + 36
      if fx + tw > cx + cw then fx, fy = cx, fy + 36 end
      if fy > y + height - 40 then break end
      v.fill(fx, fy, tw, 30, theme.accent, 0.35, 15)
      v.text(fx + 12, fy + 6, n, theme.text, 15)
      v.line(fx + tw - 18, fy + 11, fx + tw - 10, fy + 19, theme.dim, 2)
      v.line(fx + tw - 10, fy + 11, fx + tw - 18, fy + 19, theme.dim, 2)
      C.hit(self, fx, fy, tw, 30, function() for _, q in ipairs(l) do C.monitor("setTurret", q.id, "stranger", n) end C.draw(self) end)
      fx = fx + tw + 8
    end
    if fx + 110 > cx + cw then fx, fy = cx, fy + 36 end
    C.press(self, fx, fy, 104, 30, "+ Додати", function() C.ask {title = "Свій", text = "Нік гравця, якого не чіпати:", input = "", done = function(n)
      n = n:gsub("%s", "")
      if n ~= "" then for _, q in ipairs(l) do C.monitor("setTurret", q.id, "friend", n) end C.draw(self) end
    end} end, theme.title, theme.text)
  end
  return w
end}
