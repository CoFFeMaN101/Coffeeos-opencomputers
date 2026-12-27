local C = ...
local v, theme, component = C.v, C.theme, component

-- transposers of OpenComputers put things in order: from one chest to the others round the same block, by rules.
-- kept in the settings: address;from;the rest;side:rule,rule/side:rule#next transposer
local SIDES = {[0] = "Знизу", "Зверху", "Північ", "Південь", "Захід", "Схід", "МЕ-система"}
local KINDS = {
  {"ore", "Руди", {"ore", "руда"}}, {"ingot", "Злитки", {"ingot", "злиток", "слиток"}}, {"dust", "Пил", {"dust", "пил", "пыль"}},
  {"gem", "Самоцвіти", {"diamond", "emerald", "алмаз", "смарагд", "изумруд", "ruby", "sapphire", "quartz", "кварц"}},
  {"wood", "Дерево", {"log", "wood", "plank", "колода", "дошки", "дерев", "доски", "sapling", "саджан"}},
  {"stone", "Каміння й земля", {"stone", "dirt", "gravel", "sand", "камін", "кругляк", "земля", "гравій", "пісок", "камень", "булыжник"}},
  {"food", "Їжа", {"bread", "beef", "pork", "apple", "carrot", "potato", "хліб", "ялови", "свинин", "яблуко", "морква", "картоп", "wheat", "пшениц", "chicken", "куряти"}},
  {"mob", "З мобів", {"rotten", "bone", "string", "gunpowder", "ender pearl", "гнила", "кіст", "нитка", "порох", "перлина"}},
}
local names = {}
for _, k in ipairs(KINDS) do names[k[1]] = k end

local rules
local function read()
  if rules then return rules end
  rules = {}
  for one in (C.settings.sorter or ""):gmatch("[^#]+") do
    local a, from, rest, all = one:match("^([^;]*);([^;]*);([^;]*);(.*)$")
    if a then
      local r = {from = tonumber(from), rest = tonumber(rest), to = {}}
      for s, l in all:gmatch("(%d):([^/]*)") do local t = {} for x in l:gmatch("[^,]+") do t[#t + 1] = x end r.to[tonumber(s)] = t end
      rules[a] = r
    end
  end
  return rules
end
local function keep()
  local t = {}
  for a, r in pairs(rules) do
    local l = {}
    for s = 0, 6 do if r.to[s] and #r.to[s] > 0 then l[#l + 1] = s .. ":" .. table.concat(r.to[s], ",") end end
    if r.from or r.rest or #l > 0 then t[#t + 1] = a .. ";" .. (r.from or "") .. ";" .. (r.rest or "") .. ";" .. table.concat(l, "/") end
  end
  table.sort(t)
  C.settings.sorter = table.concat(t, "#")
  C.saveSettings()
end

local function fits(rule, s)
  -- just this thing and no other
  if rule:sub(1, 1) == "=" then return rule == "=" .. s.name .. ((s.damage or 0) > 0 and (s.maxDamage or 0) == 0 and ":" .. s.damage // 1 or "") end
  if rule:sub(1, 1) == "@" then return s.name:match("^[^:]*") == rule:sub(2) end
  local label = unicode.lower(s.label or "")
  local k = rule:sub(1, 1) == "*" and names[rule:sub(2)]
  if k then for _, x in ipairs(k[3]) do if label:find(x, 1, true) then return true end end return false end
  return label:find(rule, 1, true) ~= nil or s.name:find(rule, 1, true) ~= nil
end
local function where(r, s)
  -- a name says more than a kind, and a kind more than a mod
  local best, side = 0
  for to, l in pairs(r.to) do
    if to ~= r.from then
      for _, x in ipairs(l) do
        local c = x:sub(1, 1)
        local n = c == "@" and 1 or c == "*" and 2 or c == "=" and 4 or 3
        if n > best and fits(x, s) then best, side = n, to end
      end
    end
  end
  return side or r.rest ~= r.from and r.rest or nil
end

-- what it has done since the start, for the window
local state = {}
local function call(a, ...) local ok, x, y = pcall(component.invoke, a, ...) if ok then return x, y end end
-- what lies on a side, and how many slots there are; the mod tells it at once, older ones leave it to the transposer
local function things(a, side)
  local all = C.monitor("getSides", a)
  if all then local t = all[side] if t then return t.things, t.slots, t.x and {t.x, t.y, t.z} end return end
  local n = call(a, "getInventorySize", side)
  if not n or n < 1 then return end
  local l, r = call(a, "getAllStacks", side), {}
  l = l and l.getAll and l.getAll() or {}
  local first = l[0] and 0 or 1
  for i = first, #l do
    local s = l[i]
    if s and s.name and (s.size or 0) > 0 and s.name ~= "minecraft:air" then
      s.slot, s.label = i + 1 - first, (s.label or s.name):gsub("^%[(.*)%]$", "%1")
      r[#r + 1] = s
    end
  end
  return r, n
end
C.jobs.sorter = function()
  if C.settings.sorting == "0" then return end
  for a, r in pairs(read()) do
    local st = state[a] or {moved = 0, full = {}, log = {}}
    state[a] = st
    if r.from and component.type(a) == "transposer" then
      local l = things(a, r.from)
      if l then
        local done, stuck = 0, false
        for _, s in ipairs(l) do
          do
            local to = where(r, s)
            if to and computer.uptime() > (st.full[to] or 0) then
              local n
              if to == 6 then n = C.monitor("toNet", a, r.from, s.slot // 1, math.min(64, s.size // 1)) else n = call(a, "transferItem", r.from, to, s.size, s.slot) end
              n = n == true and s.size or tonumber(n) or 0
              if n > 0 then
                st.moved, st.last, done = st.moved + n, s.label, done + 1
                st.flow = {from = r.from, to = to, item = s.name .. ((s.damage or 0) > 0 and (s.maxDamage or 0) == 0 and ":" .. s.damage // 1 or ""), at = computer.uptime()}
                table.insert(st.log, 1, {s.label, n // 1, to})
                if #st.log > 12 then table.remove(st.log) end
                if done >= 6 then break end
              else
                st.full[to] = computer.uptime() + 20
                if not st.told or computer.uptime() - st.told > 600 then st.told = computer.uptime() C.notify(to == 6 and "МЕ не приймає" or "Скриня повна", (SIDES[to] or "?") .. ": нікуди класти " .. s.label, "sorter") end
              end
            end
          end
        end
      end
    end
  end
end
local names_
local FACE = {ore = "minecraft:iron_ore", ingot = "minecraft:iron_ingot", dust = "minecraft:glowstone_dust", gem = "minecraft:diamond", wood = select(2, C.monitor("mod")) == "1.12.2" and "minecraft:log" or "minecraft:oak_log", stone = "minecraft:cobblestone", food = "minecraft:bread", mob = "minecraft:bone"}

return {name = "Сортувальник", color = 0xE0715A, new = function()
  local w = {w = 1000, h = 690, least = {860, 520}, every = 1}
  local seen, seenAt = {}, {}

  local function rule(a) local r = read()[a] if not r then r = {to = {}} rules[a] = r end return r end
  local function add(a, s, x, quiet)
    if x:sub(1, 1) ~= "=" then x = unicode.lower(x):gsub("[;:#/,=]", " "):gsub("^%s+", ""):gsub("%s+$", "") end
    if x == "" or x:find("[;#/,]") then return end
    local r = rule(a)
    -- a thing goes to one place only
    if x:sub(1, 1) == "=" or x:sub(1, 1) == "*" then for _, l in pairs(r.to) do for i = #l, 1, -1 do if l[i] == x then table.remove(l, i) end end end end
    r.to[s] = r.to[s] or {}
    for _, y in ipairs(r.to[s]) do if x == y then return end end
    table.insert(r.to[s], x)
    if state[a] then state[a].full = {} end
    if not quiet then keep() C.draw(w) end
  end
  local function look(a)
    if seenAt[a] and computer.uptime() - seenAt[a] < 4 then return seen[a] end
    local t = {all = {}}
    seen[a], seenAt[a] = t, computer.uptime()
    local have = {}
    for s = 0, 6 do
      local l, n, where_ = things(a, s)
      if l then
        local used, box = 0, {n, things = {}, at = where_}
        t[s] = box
        for _, x in ipairs(l) do
          do
            used = used + 1
            local id = x.name .. ((x.damage or 0) > 0 and (x.maxDamage or 0) == 0 and ":" .. x.damage // 1 or "")
            if not box.things[id] then box.things[id] = x.label or id end
            if not have[id] then have[id] = true t.all[#t.all + 1] = {id, x.label or id, x.name:match("^[^:]*")} end
          end
        end
        box[2] = used
      end
    end
    table.sort(t.all, function(p, q) return p[2] < q[2] end)
    for _, x in ipairs(t.all) do names_ = names_ or {} names_[x[1]] = x[2] end
    return t
  end
  local function title(x)
    local c, q = x:sub(1, 1), x:sub(2)
    if c == "@" then return "мод " .. q elseif c == "*" then return names[q] and names[q][2] or q elseif c == "=" then return names_ and names_[q] or q:match("([^:]*)$") end
    return "«" .. x .. "»"
  end
  local function mods(a) local have, l = {}, {} for _, x in ipairs(look(a).all) do if x[3] ~= "minecraft" and not have[x[3]] then have[x[3]] = true l[#l + 1] = x[3] end end table.sort(l) return l end
  -- chests can have names of their own: address:side=name;
  local function called(a, s) return (C.settings.sortnames or ""):match((a .. ":" .. s):gsub("%-", "%%-") .. "=([^;]*)") or s == 6 and SIDES[6] or "Скриня: " .. unicode.lower(SIDES[s]) end
  local function call_(a, s)
    C.ask {title = "Назва скрині", text = "Наприклад, «Руди» або «Лут»:", input = (called(a, s):gsub("^Скриня: .*$", "")), done = function(t)
      local l = (C.settings.sortnames or ""):gsub((a .. ":" .. s):gsub("%-", "%%-") .. "=[^;]*;", "")
      t = t:gsub("[;\n]", " ")
      C.settings.sortnames = t:find("%S") and l .. a .. ":" .. s .. "=" .. t .. ";" or l
      C.saveSettings()
      C.draw(w)
    end}
  end
  local function show(box, name)
    if not box.at then return end
    C.monitor("showPlace", C.user() or "", box.at[1], box.at[2], box.at[3], 10)
    C.notify("Дивись у світ", name .. " світиться 10 секунд", "sorter")
  end
  -- whatever lies in a chest already belongs there
  local function learn(a)
    local r, t, n = rule(a), look(a), 0
    for s = 0, 5 do if t[s] and s ~= r.from then local k = 0 for id in pairs(t[s].things) do if k < 24 then add(a, s, "=" .. id, true) k = k + 1 n = n + 1 end end end end
    keep()
    C.notify("Сортувальник", n > 0 and "Запам'ятав, де що лежить: правил " .. n or "Скрині порожні, вчитись нема з чого", "sorter")
    C.draw(w)
  end

  -- what may go into a chest
  local function choose(a, s, mx, my)
    local x, y = C.at(w, mx, my)
    local r, l = rule(a), {}
    for _, k in ipairs(KINDS) do l[#l + 1] = {k[2], function() add(a, s, "*" .. k[1]) end} end
    l[#l + 1] = false
    l[#l + 1] = {"Конкретну річ…", function()
      local k = {}
      for _, q in ipairs(look(a).all) do if #k < 22 then k[#k + 1] = {C.fit(q[2], 300, 16), function() add(a, s, "=" .. q[1]) end} end end
      if #k == 0 then C.message("Скрині порожні", "Поклади цю річ у будь-яку зі скринь, і вона з'явиться в списку") else C.popup(x, y, k) end
    end}
    l[#l + 1] = {"За словом у назві…", function() C.ask {title = "За назвою", text = "Частина назви, наприклад «скло» або «мідь»:", input = "", done = function(t) add(a, s, t) end} end}
    l[#l + 1] = {"Усе з одного мода…", function()
      local k = {}
      for _, m in ipairs(mods(a)) do if #k < 16 then k[#k + 1] = {m, function() add(a, s, "@" .. m) end} end end
      k[#k + 1] = {"Написати самому…", function() C.ask {title = "Мод", text = "Назва мода латиницею, наприклад ic2 або botania:", input = "", done = function(t) add(a, s, "@" .. t) end} end}
      C.popup(x, y, k)
    end}
    l[#l + 1] = {r.rest == s and "Решту сюди більше не класти" or "Усе, що нікуди не підійшло", function() r.rest = r.rest ~= s and s or nil keep() C.draw(w) end}
    C.popup(x, y, l)
  end

  function w:paint(x, y, width, height)
    local l = {}
    for a in component.list("transposer", true) do l[#l + 1] = a end
    table.sort(l)
    local a = l[1]
    for _, b in ipairs(l) do if b == self.which then a = b end end
    self.which = a
    local t = a and look(a)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    v.fill(x, y + height - 12, width, 24, theme.window, 1, 12)
    if #l == 0 then
      C.icon("sorter", x + width / 2 - 40, y + 60, 80)
      C.middle(x, y + 158, width, 30, "Як зібрати сортувальник", theme.text, 22, "bold")
      for i, q in ipairs {"1. Постав блок Transposer з OpenComputers", "2. Впритул до нього з різних боків постав скрині, до шести", "3. Під'єднай його до комп'ютера кабелем або бездротовим мостом", "4. Тут обери, з якої скрині забирати і що куди класти", "Прив'язана зчитувачем МЕ-мережа теж з'явиться серед скринь"} do C.middle(x, y + 190 + i * 32, width, 26, q, theme.dim, 17) end
      return
    end
    local on, r, st = C.settings.sorting ~= "0", rule(a), state[a] or {full = {}, log = {}, moved = 0}
    local chests, targets = {}, 0
    for _, s in ipairs {1, 2, 3, 4, 5, 0, 6} do if t[s] then chests[#chests + 1] = s if s ~= r.from and (r.to[s] and #r.to[s] > 0 or r.rest == s) then targets = targets + 1 end end end
    if r.from and not t[r.from] then r.from = nil end

    -- one sentence about what is going on
    local waits = 0
    if r.from then for _ in pairs(t[r.from].things) do waits = waits + 1 end end
    local stuck
    for s, till in pairs(st.full) do if till > computer.uptime() then stuck = s end end
    local say, color
    if #chests < 2 then say, color = "Біля транспозера треба хоча б дві скрині", theme.red
    elseif not r.from then say, color = "Крок 1: обери зліва, з якої скрині забирати", theme.accent2
    elseif targets == 0 then say, color = "Крок 2: додай праворуч, що куди класти", theme.accent2
    elseif not on then say, color = "Пауза", theme.accent2
    elseif stuck then say, color = stuck == 6 and "МЕ-система не приймає: немає місця або енергії" or "Повна: " .. called(a, stuck), theme.red
    elseif waits > 0 and st.flow and computer.uptime() - st.flow.at < 4 then say, color = "Розкладаю", theme.green
    elseif waits > 0 then say, color = "Лишилось те, для чого немає правила", theme.accent2
    else say, color = "Усе розкладено, чекаю на нові речі", theme.green end
    v.circle(x + 26, y + 27, 7, color)
    v.text(x + 42, y + 16, C.fit(say, width - 330, 18, "bold"), theme.text, 18, "bold")
    C.press(self, x + width - 130, y + 10, 116, 34, on and "Пауза" or "Почати", function() C.settings.sorting = on and "0" or "1" C.saveSettings() C.draw(self) end, on and theme.title or theme.accent, on and theme.text or 0xFFFFFF)
    if #l > 1 then C.press(self, x + width - 284, y + 10, 146, 34, "Транспозер " .. (function() for i, b in ipairs(l) do if a == b then return i end end end)() .. " з " .. #l, function(_, mx, my)
      local px, py = C.at(self, mx, my)
      local m = {}
      for i, b in ipairs(l) do m[i] = {"Транспозер " .. i, function() self.which = b C.draw(self) end, dot = a == b and theme.accent2 or theme.line} end
      C.popup(px, py, m)
    end, theme.title, theme.text) end

    local lw, top, low = 268, y + 58, height - 58 - 52
    -- where from
    v.fill(x + 14, top, lw, low, theme.panel, 1, 14)
    v.text(x + 30, top + 14, "Звідки забирати", theme.dim, 14, "bold")
    local cy = top + 42
    for _, s in ipairs(chests) do
      if s == 6 then break end
      local from = r.from == s
      v.fill(x + 26, cy, lw - 24, 46, from and theme.accent or theme.title, 1, 10)
      v.circle(x + 46, cy + 23, 8, from and 0xFFFFFF or theme.line)
      if from then v.circle(x + 46, cy + 23, 4, theme.accent) end
      v.text(x + 64, cy + 6, C.fit(called(a, s), lw - 80, 15, "bold"), from and 0xFFFFFF or theme.text, 15, "bold")
      v.text(x + 64, cy + 25, string.format("зайнято %d з %d", t[s][2], t[s][1]), from and 0xFFFFFF or theme.dim, 12)
      C.hit(self, x + 26, cy, lw - 24, 46, function() r.from = not from and s or nil if r.rest == s then r.rest = nil end keep() C.draw(self) end)
      cy = cy + 52
    end
    if r.from and cy + 60 < top + low then
      v.text(x + 30, cy + 8, waits > 0 and "Чекає там" or "Зараз там порожньо", theme.dim, 13)
      local i = 0
      for id in pairs(t[r.from].things) do
        local ix, iy = x + 28 + i % 6 * 40, cy + 30 + i // 6 * 40
        if iy + 36 > top + low then break end
        v.item(ix // 1, iy // 1, 32, id)
        i = i + 1
      end
    end

    -- where to
    local rx, rw = x + lw + 26, width - lw - 40
    local rows = {}
    for _, s in ipairs(chests) do if s ~= r.from then rows[#rows + 1] = s end end
    local rh = math.min(150, (low + 8) // math.max(1, #rows) - 8)
    for n, s in ipairs(rows) do
      local ry, box, full = top + (n - 1) * (rh + 8), t[s], (st.full[s] or 0) > computer.uptime()
      local live = st.flow and st.flow.to == s and computer.uptime() - st.flow.at < 3
      v.fill(rx, ry, rw, rh, theme.title, 1, 14)
      if live or full then v.outline(rx, ry, rw, rh, full and theme.red or theme.green, 2, 14) end
      local name = C.fit(called(a, s), rw - 330, 17, "bold")
      v.text(rx + 16, ry + 11, name, theme.text, 17, "bold")
      v.text(rx + 26 + v.textWidth(name, 17, "bold"), ry + 14, full and (s == 6 and "не приймає" or "повна") or s == 6 and "" or box[2] .. " з " .. box[1], full and theme.red or theme.dim, 13)
      if s ~= 6 then C.press(self, rx + rw - 104, ry + 8, 94, 28, "Назвати", function() call_(a, s) end, theme.window, theme.text) end
      if box.at then C.press(self, rx + rw - 204, ry + 8, 94, 28, "Де вона?", function() show(box, called(a, s)) end, theme.window, theme.text) end
      -- what goes in, and one more
      local qx, qy, hidden = rx + 14, ry + 44, 0
      local function chip(text, item, f, kind)
        text = C.fit(text, 210, 15)
        local tw = v.textWidth(text, 15) + (item and 34 or 14) + (f and kind ~= "add" and 24 or 12)
        if qx + tw > rx + rw - 10 then qx, qy = rx + 14, qy + 36 end
        if qy + 32 > ry + rh - 4 then hidden = hidden + 1 return end
        v.fill(qx, qy, tw, 31, kind == "add" and theme.accent or kind == "rest" and theme.green or theme.window, kind == "rest" and 0.35 or 1, 9)
        if item then v.item((qx + 7) // 1, (qy + 5) // 1, 21, item) end
        v.text(qx + (item and 33 or 12), qy + 6, text, kind == "add" and 0xFFFFFF or theme.text, 15)
        if kind ~= "add" then
          local ex, ey = (qx + tw - 14) // 1, qy + 15
          v.line(ex - 4, ey - 4, ex + 4, ey + 4, theme.dim, 2)
          v.line(ex + 4, ey - 4, ex - 4, ey + 4, theme.dim, 2)
        end
        C.hit(self, qx, qy, tw, 31, f)
        qx = qx + tw + 6
      end
      chip("+ Додати", nil, function(_, mx, my) choose(a, s, mx, my) end, "add")
      if r.rest == s then chip("Усе інше", nil, function() r.rest = nil keep() C.draw(self) end, "rest") end
      for i, k in ipairs(r.to[s] or {}) do
        local c = k:sub(1, 1)
        chip(title(k), c == "=" and k:sub(2) or c == "*" and FACE[k:sub(2)] or nil, function() table.remove(r.to[s], i) keep() C.draw(self) end)
      end
      if hidden > 0 then v.text(rx + rw - 44, ry + rh - 22, "+" .. hidden, theme.dim, 14, "bold") end
      if r.rest ~= s and not (r.to[s] and #r.to[s] > 0) then v.text(qx + 8, qy + 7, "поки нічого, скриня стоїть осторонь", theme.dim, 14) end
    end

    -- the last one, and the help
    local by = y + height - 40
    local g = st.log[1]
    v.text(x + 20, by + 5, g and C.fit(string.format("Останнє: %s ×%d, сюди: %s. Разом розклав %s", g[1], g[2], called(a, g[3]), C.short(st.moved)), width - 330, 14) or "Правило прибирається кліком по ньому", theme.dim, 14)
    C.press(self, x + width - 290, by - 3, 276, 32, "Навчити з того, що вже лежить", function() learn(a) end, theme.title, theme.text)
  end
  return w
end}
