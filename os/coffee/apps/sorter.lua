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
        local n = c == "@" and 1 or c == "*" and 2 or 3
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
    local st = state[a] or {moved = 0, full = {}}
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

return {name = "Сортувальник", color = 0xE0715A, new = function()
  local w = {w = 860, h = 560, least = {760, 480}, every = 2}
  local seen, seenAt = {}, {}

  local function title(x)
    local c = x:sub(1, 1)
    if c == "@" then return "мод " .. x:sub(2) end
    if c == "*" then return names[x:sub(2)] and names[x:sub(2)][2] or x end
    return "«" .. x .. "»"
  end
  local function rule(a) local r = read()[a] if not r then r = {to = {}} rules[a] = r end return r end
  local function add(a, s, x)
    x = unicode.lower(x):gsub("[;:#/,]", " "):gsub("^%s+", ""):gsub("%s+$", "")
    if x == "" then return end
    local r = rule(a)
    r.to[s] = r.to[s] or {}
    for _, y in ipairs(r.to[s]) do if x == y then return end end
    table.insert(r.to[s], x)
    if state[a] then state[a].full = {} end
    keep()
    C.draw(w)
  end
  -- the mods whose things lie in any of the chests
  local function mods(a)
    local have, l = {}, {}
    for s = 0, 5 do
      local all = call(a, "getAllStacks", s)
      for _, x in ipairs(all and all.getAll and all.getAll() or {}) do
        local m = x.name and x.name:match("^[^:]*")
        if m and m ~= "minecraft" and not have[m] then have[m] = true l[#l + 1] = m end
      end
    end
    table.sort(l)
    return l
  end
  local function menu(a, s, mx, my)
    local x, y = C.at(w, mx, my)
    local l = {
      {"За назвою…", function() C.ask {title = SIDES[s], text = "Частина назви речі, наприклад «скло» або «copper»:", input = "", done = function(t) add(a, s, t) end} end},
      {"За модом…", function()
        local k = {}
        for _, m in ipairs(mods(a)) do if #k < 16 then k[#k + 1] = {m, function() add(a, s, "@" .. m) end} end end
        k[#k + 1] = {"Написати самому…", function() C.ask {title = SIDES[s], text = "Назва мода латиницею, наприклад ic2 або botania:", input = "", done = function(t) add(a, s, "@" .. t) end} end}
        C.popup(x, y, k)
      end},
      false,
    }
    for _, k in ipairs(KINDS) do l[#l + 1] = {k[2], function() add(a, s, "*" .. k[1]) end} end
    C.popup(x, y, l)
  end

  function w:paint(x, y, width, height)
    -- asking takes time, so all of it comes before the first stroke
    local l = {}
    for a in component.list("transposer", true) do l[#l + 1] = a end
    table.sort(l)
    local a = l[1]
    for _, b in ipairs(l) do if b == self.which then a = b end end
    self.which = a
    -- sides where a chest stands, looked at now and then
    if a and (not seenAt[a] or computer.uptime() - seenAt[a] > 5) then
      seen[a], seenAt[a] = {}, computer.uptime()
      for s = 0, 5 do local n = call(a, "getInventorySize", s) if n and n > 0 then seen[a][s] = {n, call(a, "getInventoryName", s)} end end
    end
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    if #l == 0 then
      C.icon("sorter", x + width / 2 - 40, y + height / 2 - 130, 80)
      C.middle(x, y + height / 2 - 30, width, 30, "Транспозера не видно", theme.text, 19, "bold")
      for i, t in ipairs {"Постав Transposer з OpenComputers і під'єднай його кабелем до комп'ютера", "Навколо нього, впритул, постав скрині: з однієї він забирає, по інших розкладає"} do C.middle(x, y + height / 2 - 4 + i * 24, width, 24, t, theme.dim, 15) end
      return
    end
    local on = C.settings.sorting ~= "0"
    local tx = x + 16
    if #l > 1 then for i, b in ipairs(l) do C.press(self, tx, y + 12, 96, 32, "Блок " .. i, function() self.which = b C.draw(self) end, a == b and theme.accent or theme.title, a == b and 0xFFFFFF or theme.text) tx = tx + 102 end end
    local r, st = rule(a), state[a]
    v.text(tx + 4, y + 18, C.fit(not r.from and "Обери, з якої скрині забирати" or st and st.moved > 0 and "Розкладено речей: " .. C.short(st.moved) .. ", останнє: " .. (st.last or "?") or "Чекає на речі", x + width - 190 - tx, 15), r.from and theme.dim or theme.accent2, 15)
    v.fill(x + width - 64, y + 16, 46, 24, on and theme.accent or theme.line, 1, 12)
    v.circle(x + width - 64 + (on and 34 or 12), y + 28, 9, 0xFFFFFF)
    v.text(x + width - 146, y + 19, on and "Працює" or "Стоїть", on and theme.green or theme.dim, 15)
    C.hit(self, x + width - 150, y + 8, 140, 40, function() C.settings.sorting = on and "0" or "1" C.saveSettings() C.draw(self) end)
    local cw, ch = (width - 52) / 3, (height - 76) / 2
    for i, s in ipairs {1, 2, 5, 0, 3, 4} do
      local cx, cy = x + 16 + (i - 1) % 3 * (cw + 10), y + 56 + (i - 1) // 3 * (ch + 10)
      local box, from = seen[a][s], r.from == s
      v.fill(cx, cy, cw, ch, theme.title, box and 1 or 0.45, 14)
      if from then v.outline(cx, cy, cw, ch, theme.accent2, 2, 14) end
      v.text(cx + 14, cy + 10, SIDES[s], box and theme.text or theme.dim, 17, "bold")
      if not box then v.text(cx + 14, cy + 34, "Порожнє місце", theme.dim, 14)
      else
        v.text(cx + 14, cy + 34, box[1] // 1 .. " слотів" .. (st and (st.full[s] or 0) > computer.uptime() and ", повна" or ""), st and (st.full[s] or 0) > computer.uptime() and theme.red or theme.dim, 14)
        if from then
          C.icon("stock", cx + cw / 2 - 24, cy + ch / 2 - 30, 48)
          C.middle(cx, cy + ch / 2 + 26, cw, 22, "Звідси забирає", theme.accent2, 16, "bold")
        else
          -- what goes here
          local qx, qy = cx + 14, cy + 60
          for n, t in ipairs(r.to[s] or {}) do
            local name = C.fit(title(t), cw - 60, 14)
            local tw = v.textWidth(name, 14) + 34
            if qx + tw > cx + cw - 10 then qx, qy = cx + 14, qy + 32 end
            if qy + 28 > cy + ch - 46 then v.text(cx + cw - 30, qy - 26, "…", theme.dim, 16) break end
            v.fill(qx, qy, tw, 26, theme.accent, 0.35, 13)
            v.text(qx + 11, qy + 5, name, theme.text, 14)
            v.line(qx + tw - 17, qy + 9, qx + tw - 9, qy + 17, theme.dim, 2)
            v.line(qx + tw - 9, qy + 9, qx + tw - 17, qy + 17, theme.dim, 2)
            C.hit(self, qx, qy, tw, 26, function() table.remove(r.to[s], n) keep() C.draw(self) end)
            qx = qx + tw + 6
          end
          if r.rest == s then v.text(cx + 14, qy + (r.to[s] and #r.to[s] > 0 and 32 or 4), "Усе інше", theme.green, 15, "bold") end
          C.press(self, cx + cw - 46, cy + 10, 34, 30, "+", function(_, mx, my) menu(a, s, mx, my) end)
        end
        local by, bw = cy + ch - 40, (cw - 34) / 2
        C.press(self, cx + 14, by, bw, 30, from and "Не звідси" or "Забирати", function()
          r.from = not from and s or nil
          keep()
          C.draw(self)
        end, theme.field, theme.text)
        if not from then C.press(self, cx + 20 + bw, by, bw, 30, r.rest == s and "Не сюди" or "Усе інше", function() r.rest = r.rest ~= s and s or nil keep() C.draw(self) end, theme.field, theme.text) end
      end
    end
  end
  return w
end}
