local C = ...
local v, theme, component = C.v, C.theme, component

-- transposers of OpenComputers put things in order: from one chest to the others round the same block, by rules.
-- kept in the settings: address;from;the rest;side:rule,rule/side:rule#next transposer
local SIDES = {[0] = "Знизу", "Зверху", "Північ", "Південь", "Захід", "Схід"}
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
    for s = 0, 5 do if r.to[s] and #r.to[s] > 0 then l[#l + 1] = s .. ":" .. table.concat(r.to[s], ",") end end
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
C.jobs.sorter = function()
  if C.settings.sorting == "0" then return end
  for a, r in pairs(read()) do
    local st = state[a] or {moved = 0, full = {}, log = {}}
    state[a] = st
    if r.from and component.type(a) == "transposer" then
      local all = call(a, "getAllStacks", r.from)
      local l = all and all.getAll and all.getAll()
      if l then
        local done, stuck = 0, false
        local first = l[0] and 0 or 1
        for i = first, #l do
          local s = l[i]
          if s and s.name and (s.size or 0) > 0 and s.name ~= "minecraft:air" then
            local to = where(r, s)
            if to and computer.uptime() > (st.full[to] or 0) then
              local n = call(a, "transferItem", r.from, to, s.size, i + 1 - first)
              n = n == true and s.size or tonumber(n) or 0
              if n > 0 then
                st.moved, st.last, done = st.moved + n, s.label, done + 1
                st.flow = {from = r.from, to = to, item = s.name .. ((s.damage or 0) > 0 and (s.maxDamage or 0) == 0 and ":" .. s.damage // 1 or ""), at = computer.uptime()}
                table.insert(st.log, 1, {s.label, n // 1, to})
                if #st.log > 12 then table.remove(st.log) end
                if done >= 6 then break end
              else
                st.full[to] = computer.uptime() + 20
                if not st.told or computer.uptime() - st.told > 600 then st.told = computer.uptime() C.notify("Скриня повна", (SIDES[to] or "?") .. ": нікуди класти " .. s.label, "sorter") end
              end
            end
          end
        end
      end
    end
  end
end
local names_
local PLACE = {[1] = {0, 0}, [2] = {1, 0}, [4] = {0, 1}, [5] = {2, 1}, [0] = {0, 2}, [3] = {1, 2}}
local FACE = {ore = "minecraft:iron_ore", ingot = "minecraft:iron_ingot", dust = "minecraft:glowstone_dust", gem = "minecraft:diamond", wood = "minecraft:log", stone = "minecraft:cobblestone", food = "minecraft:bread", mob = "minecraft:bone"}

return {name = "Сортувальник", color = 0xE0715A, new = function()
  local w = {w = 1000, h = 690, least = {860, 600}, every = 1, first = 0}
  local seen, seenAt = {}, {}
  local ghost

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
    for s = 0, 5 do
      local n = call(a, "getInventorySize", s)
      if n and n > 0 then
        local all = call(a, "getAllStacks", s)
        local l, used = all and all.getAll and all.getAll() or {}, 0
        local box = {n, things = {}}
        t[s] = box
        for i = l[0] and 0 or 1, #l do
          local x = l[i]
          if x and x.name and x.name ~= "minecraft:air" and (x.size or 0) > 0 then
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
  local function menu(a, s, mx, my)
    local x, y = C.at(w, mx, my)
    local r = rule(a)
    local from = r.from == s
    local l = {{from and "Більше не забирати звідси" or "Забирати речі звідси", function() r.from = not from and s or nil if r.rest == r.from then r.rest = nil end keep() C.draw(w) end}}
    if not from then
      l[#l + 1] = {r.rest == s and "Решту сюди не класти" or "Усю решту класти сюди", function() r.rest = r.rest ~= s and s or nil keep() C.draw(w) end}
      l[#l + 1] = false
      l[#l + 1] = {"За назвою…", function() C.ask {title = SIDES[s], text = "Частина назви речі, наприклад «скло» або «мідь»:", input = "", done = function(t) add(a, s, t) end} end}
      l[#l + 1] = {"Усе з одного мода…", function()
        local k = {}
        for _, m in ipairs(mods(a)) do if #k < 16 then k[#k + 1] = {m, function() add(a, s, "@" .. m) end} end end
        k[#k + 1] = {"Написати самому…", function() C.ask {title = SIDES[s], text = "Назва мода латиницею, наприклад ic2 або botania:", input = "", done = function(t) add(a, s, "@" .. t) end} end}
        C.popup(x, y, k)
      end}
      if r.to[s] and #r.to[s] > 0 then l[#l + 1] = false l[#l + 1] = {"Забути правила цієї скрині", function() r.to[s] = nil keep() C.draw(w) end, red = true} end
    end
    C.popup(x, y, l)
  end
  -- whatever lies in a chest already belongs there
  local function learn(a)
    local r, t, n = rule(a), look(a), 0
    for s = 0, 5 do if t[s] and s ~= r.from then local k = 0 for id in pairs(t[s].things) do if k < 24 then add(a, s, "=" .. id, true) k = k + 1 n = n + 1 end end end end
    keep()
    C.notify("Сортувальник", n > 0 and "Запам'ятав, де що лежить: правил " .. n or "Скрині порожні, вчитись нема з чого", "sorter")
    C.draw(w)
  end

  function w:paint(x, y, width, height)
    -- asking takes time, so all of it comes before the first stroke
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
    self.boxes = {}
    if #l == 0 then
      C.icon("sorter", x + width / 2 - 40, y + height / 2 - 130, 80)
      C.middle(x, y + height / 2 - 30, width, 30, "Транспозера не видно", theme.text, 19, "bold")
      for i, q in ipairs {"Постав Transposer з OpenComputers, під'єднай кабелем або бездротовим мостом", "Навколо нього, впритул, постав скрині: з однієї він забирає, по інших розкладає"} do C.middle(x, y + height / 2 - 4 + i * 24, width, 24, q, theme.dim, 15) end
      return
    end
    local on, r, st = C.settings.sorting ~= "0", rule(a), state[a]
    local bx = x + 16
    if #l > 1 then for i, b in ipairs(l) do C.press(self, bx, y + 10, 92, 32, "Блок " .. i, function() self.which = b C.draw(self) end, a == b and theme.accent or theme.title, a == b and 0xFFFFFF or theme.text) bx = bx + 98 end end
    C.press(self, x + width - 130, y + 10, 116, 32, on and "Пауза" or "Почати", function() C.settings.sorting = on and "0" or "1" C.saveSettings() C.draw(self) end, on and theme.title or theme.accent, on and theme.text or 0xFFFFFF)
    C.press(self, x + width - 408, y + 10, 270, 32, "Навчити з того, що вже лежить", function() learn(a) end, theme.title, theme.text)
    local say = not r.from and "Клацни по скрині, з якої забирати" or not on and "Стоїть на паузі" or st and st.moved > 0 and "Розкладено речей: " .. C.short(st.moved) or "Чекає на речі"
    v.text(bx + 4, y + 17, C.fit(say, x + width - 420 - bx, 15), r.from and theme.dim or theme.accent2, 15)

    local shelf = 128
    local mx, my, mw, mh = x + 16, y + 52, width - 32, height - 52 - shelf - 12
    local cw, ch = (mw - 28) / 3, (mh - 20) / 3
    local function spot(s) local p = PLACE[s] return mx + p[1] * (cw + 14), my + p[2] * (ch + 10) end
    -- the block in the middle and the ways to it
    local tx, ty = mx + cw + 14 + cw / 2, my + ch + 10 + ch / 2
    for s = 0, 5 do
      if t[s] then
        local cx, cy = spot(s)
        local live = st and st.flow and computer.uptime() - st.flow.at < 3 and (st.flow.from == s or st.flow.to == s)
        v.line((cx + cw / 2) // 1, (cy + ch / 2) // 1, tx // 1, ty // 1, live and theme.accent or theme.line, live and 5 or 3)
      end
    end
    v.fill(tx - 62, ty - 40, 124, 80, theme.title, 1, 14)
    v.outline(tx - 62, ty - 40, 124, 80, theme.line, 2, 14)
    if st and st.flow and computer.uptime() - st.flow.at < 6 then v.item((tx - 24) // 1, (ty - 32) // 1, 48, st.flow.item) else C.icon("sorter", tx - 22, ty - 32, 44) end
    C.middle(tx - 62, ty + 14, 124, 22, "Транспозер", theme.dim, 13)
    for s = 0, 5 do
      local cx, cy = spot(s)
      local box, from = t[s], r.from == s
      if box then
        self.boxes[#self.boxes + 1] = {cx, cy, cw, ch, s = s, from = from}
        local over = self.over == s and not from
        v.fill(cx, cy, cw, ch, over and theme.field or theme.title, 1, 12)
        v.outline(cx, cy, cw, ch, over and theme.accent or from and theme.accent2 or theme.line, over and 3 or 2, 12)
        v.text(cx + 12, cy + 8, SIDES[s], theme.text, 16, "bold")
        local full = st and (st.full[s] or 0) > computer.uptime()
        local q = full and "повна" or string.format("%d з %d", box[2], box[1])
        v.text(cx + cw - 40 - v.textWidth(q, 13), cy + 11, q, full and theme.red or theme.dim, 13)
        for i = 0, 2 do v.circle((cx + cw - 20) // 1, (cy + 13 + i * 6) // 1, 2, theme.dim) end
        C.hit(self, cx, cy, cw, ch, function(_, px, py) menu(a, s, px, py) end)
        if from then
          v.text(cx + 12, cy + 34, "Звідси забирає", theme.accent2, 15, "bold")
          local i = 0
          for id in pairs(box.things) do if i < (cw - 24) // 34 then v.item((cx + 12 + i * 34) // 1, (cy + 60) // 1, 30, id) i = i + 1 end end
          if i == 0 then v.text(cx + 12, cy + 60, "Поки порожня. Клади сюди все підряд", theme.dim, 13) end
        else
          local qx, qy, hidden = cx + 10, cy + 34, 0
          local function chip(name, item, f, green)
            name = C.fit(name, cw - 90, 13)
            local tw = v.textWidth(name, 13) + (item and 30 or 10) + (f and 20 or 8)
            if qx + tw > cx + cw - 8 then qx, qy = cx + 10, qy + 28 end
            if qy + 26 > cy + ch - 4 then hidden = hidden + 1 return end
            v.fill(qx, qy, tw, 24, green and theme.green or theme.accent, green and 0.3 or 0.28, 8)
            if item then v.item((qx + 5) // 1, (qy + 3) // 1, 18, item) end
            v.text(qx + (item and 27 or 9), qy + 4, name, theme.text, 13)
            if f then
              local ex = (qx + tw - 11) // 1
              v.line(ex - 3, qy + 9, ex + 3, qy + 15, theme.dim, 2)
              v.line(ex + 3, qy + 9, ex - 3, qy + 15, theme.dim, 2)
              C.hit(self, qx, qy, tw, 24, f)
            end
            qx = qx + tw + 5
          end
          for n, k in ipairs(r.to[s] or {}) do
            local c = k:sub(1, 1)
            chip(title(k), c == "=" and k:sub(2) or c == "*" and FACE[k:sub(2)] or nil, function() table.remove(r.to[s], n) keep() C.draw(self) end)
          end
          if r.rest == s then chip("Уся решта", nil, function() r.rest = nil keep() C.draw(self) end, true) end
          if hidden > 0 then v.text(cx + cw - 38, cy + ch - 20, "+" .. hidden, theme.dim, 13, "bold")
          elseif not r.to[s] and r.rest ~= s or r.to[s] and #r.to[s] == 0 and r.rest ~= s then v.text(cx + 12, cy + 38, "Перетягни сюди річ знизу", theme.dim, 14) end
        end
      else
        v.outline(cx, cy, cw, ch, theme.line, 1, 12, 0.5)
        v.text(cx + 12, cy + 8, SIDES[s], theme.dim, 15)
        v.text(cx + 12, cy + 30, "Скрині нема", theme.dim, 13)
      end
    end
    -- the last few moves where the grid has a free corner
    local jx, jy = mx + 2 * (cw + 14), my
    v.text(jx + 4, jy + 8, "Що пішло", theme.dim, 13, "bold")
    for i, g in ipairs(st and st.log or {}) do if i <= (ch - 34) // 19 then v.text(jx + 4, jy + 10 + i * 19, C.fit(g[1], cw - 130, 13), theme.text, 13) local q = "×" .. g[2] .. "  " .. SIDES[g[3]] v.text(jx + cw - 4 - v.textWidth(q, 13), jy + 10 + i * 19, q, theme.dim, 13) end end
    local hx, hy = mx + 2 * (cw + 14), my + 2 * (ch + 10)
    for i, q in ipairs {"Тягни річ на скриню, і це вже правило.", "Клац по скрині: звідки забирати,", "куди решту, правило за назвою чи модом."} do v.text(hx + 4, hy + ch - 66 + i * 19, C.fit(q, cw, 13), theme.dim, 13) end

    -- things and whole kinds, to be dragged
    local sy = y + height - shelf - 2
    v.fill(x, sy, width, shelf, theme.title, 0.6)
    self.things, self.shelf = {}, {x, sy, width, shelf}
    local kx = x + 14
    for _, k in ipairs(KINDS) do
      local tw = v.textWidth(k[2], 14) + 40
      v.fill(kx, sy + 8, tw, 32, theme.window, 1, 9)
      v.item((kx + 7) // 1, (sy + 13) // 1, 22, FACE[k[1]])
      v.text(kx + 34, sy + 15, k[2], theme.text, 14)
      self.things[#self.things + 1] = {kx, sy + 8, tw, 32, rule = "*" .. k[1], item = FACE[k[1]]}
      kx = kx + tw + 6
    end
    local fit = (width - 28) // 74
    self.most = math.max(0, #t.all - fit)
    self.first = math.max(0, math.min(self.first, self.most))
    if #t.all == 0 then v.text(x + 16, sy + 70, "Поклади щось у скрині, і речі з'являться тут", theme.dim, 14) end
    for i = 1, math.min(fit, #t.all - self.first) do
      local q = t.all[i + self.first]
      local qx = x + 14 + (i - 1) * 74
      v.fill(qx, sy + 48, 68, 70, theme.window, 1, 9)
      v.item((qx + 16) // 1, (sy + 52) // 1, 36, q[1])
      local n = C.fit(q[2], 62, 11)
      v.text(qx + 34 - v.textWidth(n, 11) / 2, sy + 96, n, theme.text, 11)
      self.things[#self.things + 1] = {qx, sy + 48, 68, 70, rule = "=" .. q[1], item = q[1]}
    end
    if self.most > 0 then local all = #t.all v.fill(x + 14 + (width - 28) * self.first / all, sy + shelf - 5, (width - 28) * fit / all, 3, theme.dim, 1, 1) end
  end
  local function drop() if ghost then pcall(v.freeLayer, ghost.layer) ghost = nil end end
  function w:down(mx, my)
    for _, q in ipairs(self.things or {}) do
      if C.inside(mx, my, q) then
        drop()
        local gx, gy = C.at(self, mx, my)
        local l = v.newLayer((gx - 24) // 1, (gy - 24) // 1, 48, 48)
        v.setLayer(l)
        v.item(0, 0, 48, q.item)
        v.setLayer(0)
        ghost = {layer = l, rule = q.rule}
        return
      end
    end
  end
  function w:move(mx, my)
    if not ghost then return end
    local gx, gy = C.at(self, mx, my)
    v.moveLayer(ghost.layer, (gx - 24) // 1, (gy - 24) // 1)
    local over
    for _, b in ipairs(self.boxes or {}) do if C.inside(mx, my, b) and not b.from then over = b.s end end
    if over ~= self.over then self.over = over C.draw(self) v.raiseLayer(ghost.layer) end
  end
  function w:up()
    if not ghost then return end
    local r, to = ghost.rule, self.over
    drop()
    self.over = nil
    if to then add(self.which, to, r) end
    C.draw(self)
  end
  function w:scroll(d, _, my) if self.shelf and my and my >= self.shelf[2] then self.first = math.max(0, math.min(self.most or 0, self.first - d * 3)) C.draw(self) end end
  function w:closed() drop() end
  return w
end}
