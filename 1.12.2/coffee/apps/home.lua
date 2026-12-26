local C = ...
local v, theme, component = C.v, C.theme, component

-- switches of the furniture mod and levers, by rooms; what turns them by itself works in the monitor, even with the computer off
-- outputs of the redstone block during an alarm; the computer has to be on for these
local held
C.jobs.home = function()
  local on = C.alarm
  if not on and not held then return end
  if on and not held then
    held = {}
    for a, s, n in (C.settings.wirealarm or ""):gmatch("([%x-]+):(%d)=(%d);") do
      local ok, was = pcall(component.invoke, a, "getOutput", tonumber(s))
      if ok then held[#held + 1] = {a, tonumber(s), tonumber(n), was} end
    end
  end
  for _, h in ipairs(held) do pcall(component.invoke, h[1], "setOutput", h[2], not on and h[4] or (h[3] == 1 or h[3] == 3 and computer.uptime() % 2 < 1) and 15 or 0) end
  if not on then held = nil end
end
return {name = "Дім", color = 0xF2B84B, new = function()
  local w = {w = 860, h = 560, least = {520, 340}, every = 1, top = 0}
  local LIT = 0xFFC94D
  local TH, HEAD, GAP = 92, 40, 10

  -- sides of the redstone block or card of OpenComputers; names and rooms are kept in the settings: address:side|name|room;
  local SIDES, CARD = {"знизу", "зверху", "північ", "південь", "захід", "схід"}, {"знизу", "зверху", "ззаду", "спереду", "справа", "зліва"}
  local function outputs()
    local l = {}
    for a, s, n, r in (C.settings.redstone or ""):gmatch("([%x-]+):(%d)|([^|;]*)|([^|;]*);") do l[#l + 1] = {id = a .. ":" .. s, address = a, side = tonumber(s), name = n, group = r, kind = "switch", wire = true} end
    return l
  end
  local function keep(l)
    local t = {}
    for _, o in ipairs(l) do t[#t + 1] = o.id .. "|" .. o.name:gsub("[|;\n]", " ") .. "|" .. o.group:gsub("[|;\n]", " ") .. ";" end
    C.settings.redstone = table.concat(t)
    C.saveSettings()
    C.draw(w)
  end
  local function edit(id, f) local l = outputs() for i, o in ipairs(l) do if o.id == id then if f(o) == false then table.remove(l, i) end break end end keep(l) end
  local function all()
    local l = {table.unpack(C.devices())}
    for _, o in ipairs(outputs()) do
      local ok, n = pcall(component.invoke, o.address, "getOutput", o.side)
      o.state, o.active = ok and "ok" or "gone", ok and n > 0
      l[#l + 1] = o
    end
    return l
  end
  local function wire(mx, my)
    local x, y = C.at(w, mx, my)
    local l, have = {}, {}
    for _, o in ipairs(outputs()) do have[o.id] = true end
    for a in component.list("redstone", true) do
      local card = component.slot(a) >= 0
      for s = 0, 5 do
        if not have[a .. ":" .. s] and #l < 18 then l[#l + 1] = {(card and "Плата: " or "Блок: ") .. (card and CARD or SIDES)[s + 1], function()
          C.ask {title = "Вихід редстоуну", text = "Як назвати? Наприклад, «Ворота»:", input = "", done = function(t)
            if not t:find("%S") then return end
            local q = outputs() q[#q + 1] = {id = a .. ":" .. s, name = t, group = "Редстоун"} keep(q)
          end}
        end} end
      end
    end
    C.popup(x, y, l)
  end

  local function find(id) for _, d in ipairs(C.devices()) do if d.id == id then return d end end end
  local function done() C.devices(true) C.draw(w) end
  local function turn(what, on)
    local ids, wires = {}, 0
    for _, id in ipairs(type(what) == "table" and what or {what}) do
      if type(id) == "string" then local a, s = id:match("(.+):(%d)") if pcall(component.invoke, a, "setOutput", tonumber(s), on and 15 or 0) then wires = wires + 1 end else ids[#ids + 1] = id end
    end
    if #ids == 0 then if wires == 0 then C.notify("Не вийшло", "Редстоун-блок не відповідає", "home") end C.draw(w) return end
    what = ids
    local n = C.monitor("setSwitch", what, on) or 0
    if n == 0 then C.notify("Не вийшло", "Вимикач далеко або його вже немає", "home") end
    done()
  end
  local function change(d, name, group) if d.wire then edit(d.id, function(o) o.name, o.group = name, group end) return end C.monitor("setDevice", d.id, name, group) done() end
  local function rule(d, ...) C.monitor("setRule", d.id, ...) done() end

  local function energy(d, x, y)
    local l = {}
    for _, o in ipairs(C.devices()) do
      if (o.max or 0) > 0 or (o.fluidMax or 0) > 0 then
        l[#l + 1] = {C.fit(o.name, 300, 16), function()
          local low = {}
          for _, a in ipairs {5, 10, 20, 30, 50} do low[#low + 1] = {"Увімкнути, коли менше " .. a .. "%", function()
            local high = {}
            for _, b in ipairs {30, 60, 80, 95, 99} do if b > a then high[#high + 1] = {"Вимкнути, коли більше " .. b .. "%", function() rule(d, "energy", 6, o.id, a, b) end} end end
            C.popup(x, y, high)
          end} end
          C.popup(x, y, low)
        end}
        if #l == 20 then break end
      end
    end
    if #l == 0 then C.message("Немає за чим стежити", "Спершу додай зчитувачем МФСУ, реактор чи бак.") return end
    C.popup(x, y, l)
  end
  local function near(d, kind, x, y)
    local l = {}
    for _, n in ipairs {4, 6, 10, 16, 32} do l[#l + 1] = {"За " .. n .. (n == 4 and " блоки" or n == 32 and " блоки" or " блоків"), function() rule(d, kind, n) end, dot = d.rule == kind and d.near == n and theme.accent2 or theme.line} end
    C.popup(x, y, l)
  end
  local function auto(d, x, y)
    local function dot(k) return (d.rule or "") == k and theme.accent2 or theme.line end
    C.popup(x, y, {
      {"Тільки вручну", function() rule(d, "") end, dot = dot("")},
      {"Вночі", function() rule(d, "night") end, dot = dot("night")},
      {"Коли хтось поруч…", function() near(d, "near", x, y) end, dot = dot("near")},
      {"Вночі, коли хтось поруч…", function() near(d, "nightnear", x, y) end, dot = dot("nightnear")},
      {"За рівнем енергії чи рідини…", function() energy(d, x, y) end, dot = dot("energy")},
    })
  end
  local function alarm(d, x, y)
    local now = d.wire and tonumber((C.settings.wirealarm or ""):match(d.id:gsub("%-", "%%-") .. "=(%d)")) or d.alarm or 0
    local l = {}
    for i, t in ipairs {"Нічого не робити", "Увімкнути", "Вимкнути", "Блимати"} do
      l[i] = {t, function()
        if d.wire then
          local s = (C.settings.wirealarm or ""):gsub(d.id:gsub("%-", "%%-") .. "=%d;", "")
          C.settings.wirealarm = i > 1 and s .. d.id .. "=" .. i - 1 .. ";" or s
          C.saveSettings()
        else C.monitor("setAlarmRule", d.id, i - 1) end
        done()
      end, dot = now == i - 1 and theme.accent2 or theme.line}
    end
    C.popup(x, y, l)
  end
  local function room(d, x, y)
    local l, seen = {}, {}
    for _, o in ipairs(all()) do
      if o.kind == "switch" and not seen[o.group] then seen[o.group] = true l[#l + 1] = {o.group, function() change(d, d.name, o.group) end, dot = o.group == d.group and theme.accent2 or theme.line} end
    end
    l[#l + 1] = false
    l[#l + 1] = {"Нова кімната…", function() C.ask {title = "Нова кімната", text = "Як її назвати?", input = "", done = function(t) if t:find("%S") then change(d, d.name, t) end end} end}
    C.popup(x, y, l)
  end
  local function menu(d, mx, my)
    local x, y = C.at(w, mx, my)
    if d.wire then
      C.popup(x, y, {
        {"Назва…", function() C.ask {title = "Перейменувати", text = "Нова назва:", input = d.name, done = function(t) if t:find("%S") then change(d, t, d.group) end end} end},
        {"Кімната…", function() room(d, x, y) end},
        C.can("setAlarmRule") and {"Під час тривоги…", function() alarm(d, x, y) end} or false,
        {"Прибрати", function() turn(d.id, false) edit(d.id, function() return false end) end},
      })
      return
    end
    C.popup(x, y, {
      {"Автоматично…", function() auto(d, x, y) end},
      C.can("setAlarmRule") and {"Під час тривоги…", function() alarm(d, x, y) end} or false,
      {"Назва…", function() C.ask {title = "Перейменувати", text = "Нова назва:", input = d.name, done = function(t) if t:find("%S") then change(d, t, d.group) end end} end},
      {"Кімната…", function() room(d, x, y) end},
      {"Показати крізь стіни", function()
        local ok = C.monitor("highlight", C.user() or "", {d.id}, 10)
        C.notify(ok and "Підсвічую на 10 с" or "Не видно звідси", d.name .. string.format(": %d %d %d", d.x or 0, d.y or 0, d.z or 0), "home")
      end},
      false,
      {"Прибрати", function() C.ask {title = "Прибрати", text = "Прибрати «" .. d.name .. "» зі списку? Сам вимикач лишиться на місці.", ok = "Прибрати", danger = true, done = function() C.monitor("removeDevice", d.id) done() end} end},
    })
  end
  local function why(d)
    if d.rule == "night" then return "Авто: вночі" end
    if d.rule == "near" then return "Авто: поруч " .. d.near .. " бл." end
    if d.rule == "nightnear" then return "Авто: вночі й поруч " .. d.near .. " бл." end
    if d.rule == "energy" then local o = find(d.source) return "Авто: " .. (o and o.name or "?") .. " < " .. d.below .. "%" end
  end

  local function tile(d, x, y, tw)
    local on, there = d.active, d.state == "ok"
    v.fill(x, y, tw, TH, theme.title, 1, 12)
    if on then v.fill(x, y, tw, TH, LIT, 0.16, 12) v.outline(x, y, tw, TH, LIT, 1.5, 12) end
    local cx, cy = x + 30, y + 32
    if on then v.circle(cx, cy, 20, LIT, 0.25) end
    if d.lamps then
      v.circle(cx, cy - 3, 11, on and LIT or theme.line)
      v.fill(cx - 5, cy + 7, 10, 7, on and LIT or theme.line, 1, 2)
    else
      v.fill(cx - 11, cy + 4, 22, 9, theme.line, 1, 3)
      v.line(cx, cy + 5, cx + (on and 9 or -9), cy - 12, on and LIT or theme.dim, 5)
    end
    v.text(x + 60, y + 14, C.fit(d.name, tw - 60 - 40, 16, "bold"), theme.text, 16, "bold")
    local t = d.state == "gone" and "Немає на місці" or d.state == "far" and "Далеко" or (on and "Увімкнено" or "Вимкнено") .. (d.lamps and ", ламп: " .. math.floor(d.lamps) or "")
    v.text(x + 60, y + 36, C.fit(t, tw - 70, 14), d.state == "gone" and theme.red or on and there and LIT or theme.dim, 14)
    v.text(x + 16, y + 66, C.fit(d.wire and "Вихід редстоуну" or d.alarm and "Тривога: " .. ({"увімкнеться", "вимкнеться", "блиматиме"})[d.alarm] .. (why(d) and ", " .. why(d) or "") or why(d) or "Вручну", tw - 32, 13), d.rule and theme.accent2 or theme.dim, 13)
    C.hit(w, x, y, tw, TH, function() if w.clean then if d.wire then edit(d.id, function() return false end) else C.monitor("removeDevice", d.id) done() end elseif there then turn(d.id, not on) else C.notify(d.name, t, "home") end end)
    if w.clean then
      v.circle(x + tw - 22, y + 22, 13, theme.red)
      v.line(x + tw - 27, y + 17, x + tw - 17, y + 27, 0xFFFFFF, 2) v.line(x + tw - 17, y + 17, x + tw - 27, y + 27, 0xFFFFFF, 2)
      return
    end
    for i = -1, 1 do v.circle(x + tw - 22 + i * 6, y + 20, 2, theme.dim) end
    C.hit(w, x + tw - 40, y, 40, 40, function(_, mx, my) menu(d, mx, my) end)
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    local rooms, by, lights, lit, lamps = {}, {}, {}, 0, 0
    for _, d in ipairs(all()) do
      if d.kind == "switch" then
        if not by[d.group] then by[d.group] = {name = d.group, on = 0, ids = {}} rooms[#rooms + 1] = by[d.group] end
        local r = by[d.group]
        r[#r + 1] = d
        r.ids[#r.ids + 1] = d.id
        if d.active then r.on = r.on + 1 end
        if d.lamps then lights[#lights + 1] = d.id if d.active then lit, lamps = lit + 1, lamps + d.lamps end end
      end
    end
    local cx = x + width - 16 - 104
    if #rooms > 0 then C.press(self, cx, y + height - 60, 104, 32, self.clean and "Готово" or "Прибрати…", function() self.clean = not self.clean C.draw(self) end, self.clean and theme.accent or theme.title, self.clean and 0xFFFFFF or theme.text) else self.clean = nil end
    if component.list("redstone", true)() then C.press(self, x + width - 16 - (#lights > 0 and (width > 640 and 460 or 310) or 150), y + 10, #lights > 0 and 140 or 150, 34, "+ Редстоун", function(_, mx, my) wire(mx, my) end, theme.title, theme.text) end
    if #rooms == 0 then
      C.icon("home", x + width / 2 - 40, y + height / 2 - 140, 80)
      C.middle(x, y + height / 2 - 40, width, 30, "Тут ще немає вимикачів", theme.text, 20, "bold")
      for i, t in ipairs {"1. Візьми в руки Зчитувач", "2. Клацни по вимикачу світла або важелю", "3. Клацни по цьому монітору", "Присядь і клацни, щоб узяти одразу всі сусідні"} do C.middle(x, y + height / 2 + i * 28 - 20, width, 26, t, theme.dim, 16) end
      return
    end
    v.text(x + 18, y + 16, #lights == 0 and "Важелі й редстоун" or lit == 0 and "Світло вимкнене" or string.format("Світить %d з %d, ламп: %d", lit, #lights, math.floor(lamps)), theme.text, 18, "bold")
    if #lights > 0 then
      C.press(self, x + width - 16 - 150, y + 10, 150, 34, "Усе вимкнути", function() turn(lights, false) end, theme.title, theme.text)
      if width > 640 then C.press(self, x + width - 26 - 300, y + 10, 150, 34, "Усе ввімкнути", function() turn(lights, true) end, theme.title, theme.text) end
    end

    local cols = math.max(2, (width - 32 + GAP) // 260)
    local tw = (width - 32 - (cols - 1) * GAP) // cols
    local rows = {}
    for _, r in ipairs(rooms) do
      rows[#rows + 1] = {h = HEAD, room = r}
      for i = 1, #r, cols do rows[#rows + 1] = {h = TH + GAP, r = r, from = i} end
    end
    local top, room = y + 56, height - 66 - 44
    if self.clean then v.text(x + 18, y + height - 52, "Клацай по тому, що зайве. Самі вимикачі лишаться на місці", theme.dim, 15) end
    self.most = #rows
    local left = room
    while self.most > 0 and left >= rows[self.most].h do left = left - rows[self.most].h self.most = self.most - 1 end
    self.top = math.max(0, math.min(self.top, self.most)) // 1
    local ry = top
    for i = self.top + 1, #rows do
      local r = rows[i]
      if ry + r.h > top + room and i > self.top + 1 then break end
      if r.room then
        local name = C.fit(r.room.name, width - 330, 16, "bold")
        v.text(x + 18, ry + 11, name, theme.text, 16, "bold")
        v.text(x + 30 + v.textWidth(name, 16, "bold"), ry + 12, string.format("%d з %d", r.room.on, #r.room), theme.dim, 14)
        if #rooms > 1 and #r.room > 1 then
          C.press(self, x + width - 16 - 104, ry + 5, 104, 28, "Вимкнути", function() turn(r.room.ids, false) end, theme.title, theme.text)
          C.press(self, x + width - 24 - 208, ry + 5, 104, 28, "Увімкнути", function() turn(r.room.ids, true) end, theme.title, theme.text)
        end
      else for k = 0, cols - 1 do local d = r.r[r.from + k] if d then tile(d, x + 16 + k * (tw + GAP), ry, tw) end end end
      ry = ry + r.h
    end
    if self.most > 0 then local k = #rows - self.most v.fill(x + width - 7, top + room * self.top / #rows, 4, room * k / #rows, theme.line, 1, 2) end
  end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  return w
end}
