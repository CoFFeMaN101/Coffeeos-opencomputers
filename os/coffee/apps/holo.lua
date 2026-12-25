local C = ...
local v, theme, component = C.v, C.theme, component
local X, Y, Z = 48, 32, 48

local function projector() return component.list("hologram", true)() end
local function call(h, ...) local ok, a, b = pcall(component.invoke, h, ...) if ok then return a, b end end

-- a scene is a function of a place that says which of three colours is there; the string goes to the projector at once
local function raw(at)
  local t, n = {}, 0
  local char, rep = string.char, string.rep
  for x = 0, X - 1 do
    for z = 0, Z - 1 do
      local c = {}
      for y = 0, Y - 1 do c[y + 1] = at(x, y, z) or 0 end
      n = n + 1
      t[n] = char(table.unpack(c))
    end
    if x % 12 == 11 then computer.pullSignal(0) end
  end
  return table.concat(t)
end
local function put(h, s, a, b, c, speed)
  local colors = (call(h, "maxDepth") or 1) > 1
  if not colors then s = s:gsub("[\2\3]", "\1") end
  call(h, "clear")
  if colors then for i, k in ipairs {a, b, c} do call(h, "setPaletteColor", i, k) end else call(h, "setPaletteColor", 1, a) end
  call(h, "setRaw", s)
  call(h, "setRotationSpeed", speed or 0, 0, 1, 0)
  if not speed then call(h, "setRotation", 0, 0, 1, 0) end
end

local scenes = {}
scenes.tree = {"Ялинка", "З гірляндою, що блимає", function(h)
  local D = 23.5
  put(h, raw(function(x, y, z)
    local dx, dz = x - D, z - D
    local r = math.sqrt(dx * dx + dz * dz)
    if y >= 28 then -- the star
      local q = y - 29.5
      return (math.abs(dx) + math.abs(q) < 2.6 and math.abs(dz) < 1) and 3 or 0
    end
    if y < 5 then return r < 1.8 and 2 or 0 end
    -- three skirts, one over another
    local top, low = 28, 5
    local k = y < 13 and (13 - y) / 8 * 6 + 9.5 or y < 21 and (21 - y) / 8 * 5.5 + 5.5 or (28 - y) / 7 * 6 + 0.6
    k = k + math.sin(math.atan(dz, dx) * 9 + y) * 0.7
    if r > k or r < k - 2.2 then return 0 end
    local a = (math.atan(dz, dx) / math.pi / 2 + y / 7.5) % 1
    if r > k - 1.4 and a < 0.07 then return (y + x) % 2 == 0 and 2 or 3 end
    return 1
  end), 0x2E9E4F, 0xE23B3B, 0xFFD34D, 12)
end, function(h, n)
  local l = {{0xE23B3B, 0xFFD34D}, {0x4D8DFF, 0xFFF3C4}, {0xFF66C4, 0xFFD34D}, {0xFF8A2A, 0xBFE6FF}}
  local c = l[n % #l + 1]
  call(h, "setPaletteColor", 2, c[1])
  call(h, "setPaletteColor", 3, c[2])
end}
scenes.base = {"Моя база", "Усе довкола монітора, 48 на 48 блоків", function(h)
  local o = {} for n in (C.settings.holoat or "0 0 0"):gmatch("%-?%d+") do o[#o + 1] = tonumber(n) end
  local s, a, b, c = C.monitor("getModel", o[1] or 0, o[2] or 0, o[3] or 0)
  if not s then return "Потрібен новіший мод Coffee PC" end
  put(h, s, a, b, c, 6)
end}
scenes.energy = {"Заряд", "Стовпи сховищ енергії", function(h)
  local l = {}
  for _, d in ipairs(C.devices(true)) do if d.kind == "store" and (d.max or 0) > 0 and #l < 9 then l[#l + 1] = d.stored / d.max end end
  if #l == 0 then return "Додай зчитувачем МФСУ чи інше сховище" end
  local cols = math.ceil(math.sqrt(#l))
  local step = 48 // cols
  local size = math.min(12, step - 3)
  put(h, raw(function(x, y, z)
    local i = z // step * cols + x // step + 1
    local a, b = x % step - (step - size) // 2, z % step - (step - size) // 2
    if x // step >= cols or not l[i] or a < 0 or b < 0 or a >= size or b >= size then return 0 end
    local e = (a == 0 or a == size - 1) and (b == 0 or b == size - 1)
    if y == 0 or y == 31 or e then return 2 end
    if a > 1 and b > 1 and a < size - 2 and b < size - 2 and y <= 1 + l[i] * 29 then return l[i] < 0.2 and 3 or 1 end
    return 0
  end), 0x35C5F0, 0x8A93A3, 0xF04B4B, 0)
end, every = 10}
local ROWS = {["0"] = {7, 5, 5, 5, 7}, ["1"] = {2, 6, 2, 2, 7}, ["2"] = {7, 1, 7, 4, 7}, ["3"] = {7, 1, 7, 1, 7}, ["4"] = {5, 5, 7, 1, 1}, ["5"] = {7, 4, 7, 1, 7}, ["6"] = {7, 4, 7, 5, 7}, ["7"] = {7, 1, 2, 2, 2}, ["8"] = {7, 5, 7, 5, 7}, ["9"] = {7, 5, 7, 1, 7}, [":"] = {0, 2, 0, 2, 0}}
scenes.clock = {"Годинник", "Час у світі великими цифрами", function(h)
  local t = os.date("%H:%M")
  if t == C.holoTime then return end
  C.holoTime = t
  put(h, raw(function(x, y, z)
    if z < 22 or z > 25 or y < 6 or y > 25 or x < 4 or x > 43 then return 0 end
    local i, px, py = (x - 4) // 8 + 1, (x - 4) % 8 // 2, 4 - (y - 6) // 4
    local row = ROWS[t:sub(i, i)][py + 1]
    return px < 3 and row >> (2 - px) & 1 == 1 and (i == 3 and 2 or 1) or 0
  end), 0x45D6FF, 0xFFC94D, 0xFFFFFF)
end, every = 5}
scenes.scout = {"Розвідка", "Земля з висоти, яку ти облетів", function(h)
  local s, a, b, c, across = C.monitor("getScout")
  if not s then return "Ще нічого не розвідано" end
  put(h, s, a, b, c, 6)
end}
local ORDER = {"tree", "base", "energy", "clock"}

-- works with the window closed, too
local ticks, blink = 0, 0
C.jobs.holo = function()
  local s = scenes[C.settings.holo or ""]
  local h = s and projector()
  if not h then return end
  ticks = ticks + 1
  if C.holoNow ~= h .. C.settings.holo then C.holoNow, C.holoTime, ticks = h .. C.settings.holo, nil, 0 s[3](h) return end
  if s.every and ticks % s.every == 0 then s[3](h) end
  if s[4] then blink = blink + 1 if (call(h, "maxDepth") or 1) > 1 then s[4](h, blink) end end
end

return {name = "Голограма", color = 0x4CC3E8, new = function()
  local w = {w = 620, h = 540, least = {540, 520}, every = 3}
  local function show(id)
    local h = projector()
    if not h then return end
    C.settings.holo, C.holoNow, C.holoTime = id, id ~= "" and h .. id or nil, nil
    C.saveSettings()
    C.draw(w)
    if id == "" then call(h, "clear") return end
    local why = scenes[id][3](h)
    if why then C.settings.holo = "" C.saveSettings() C.message("Голограма", why) end
    C.draw(w)
  end
  local function move(i, n)
    local o = {0, 0, 0}
    local k = 0
    for q in (C.settings.holoat or ""):gmatch("%-?%d+") do k = k + 1 o[k] = tonumber(q) end
    o[i] = math.max(-64, math.min(64, o[i] + n))
    C.settings.holoat = table.concat(o, " ")
    show("base")
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    local h = projector()
    if not h then
      C.icon("holo", x + width / 2 - 40, y + height / 2 - 120, 80)
      C.middle(x, y + height / 2 - 20, width, 30, "Проєктора голограм не видно", theme.text, 19, "bold")
      C.middle(x, y + height / 2 + 12, width, 24, "Постав його поруч з комп'ютером або під'єднай кабелем", theme.dim, 15)
      return
    end
    local cw = (width - 46) // 2
    local order = {table.unpack(ORDER)}
    if C.has("drone") and C.monitor("getScout") then order[5] = "scout" end
    for i, id in ipairs(order) do
      local s, on = scenes[id], C.settings.holo == id
      local cx, cy = x + 18 + (i - 1) % 2 * (cw + 10), y + 16 + (i - 1) // 2 * 86
      v.fill(cx, cy, cw, 76, on and theme.accent or theme.title, 1, 12)
      v.text(cx + 16, cy + 14, s[1], on and 0xFFFFFF or theme.text, 18, "bold")
      v.text(cx + 16, cy + 42, C.fit(s[2], cw - 28, 14), on and 0xFFFFFF or theme.dim, 14)
      C.hit(self, cx, cy, cw, 76, function() show(on and "" or id) end)
    end
    local cy = y + 200 + (order[5] and 86 or 0)
    v.text(x + 18, cy, "Розмір", theme.text, 16, "bold")
    local now = call(h, "getScale") or 1
    for i, n in ipairs {0.33, 0.7, 1, 2, 3, 4} do
      local on = math.abs(n - now) < 0.05
      C.press(self, x + 18 + (i - 1) * 68, cy + 26, 62, 32, tostring(n):gsub("%.", ",") .. "", function() call(h, "setScale", n) C.draw(w) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    cy = cy + 74
    local _, up = call(h, "getTranslation")
    up = up or 0
    v.text(x + 18, cy, "Висота", theme.text, 16, "bold")
    C.press(self, x + 18, cy + 26, 96, 32, "Нижче", function() call(h, "setTranslation", 0, math.max(0, up - 0.25), 0) C.draw(w) end, theme.title, theme.text)
    C.press(self, x + 120, cy + 26, 96, 32, "Вище", function() call(h, "setTranslation", 0, up + 0.25, 0) C.draw(w) end, theme.title, theme.text)
    C.press(self, x + width - 158, cy + 26, 140, 32, "Вимкнути", function() show("") end, theme.title, theme.text)
    if C.settings.holo == "base" then
      cy = cy + 74
      v.text(x + 18, cy, "Посунути модель", theme.text, 16, "bold")
      for i, t in ipairs {{"Захід", 1, -8}, {"Схід", 1, 8}, {"Північ", 3, -8}, {"Південь", 3, 8}, {"Вниз", 2, -6}, {"Вгору", 2, 6}} do
        C.press(self, x + 18 + (i - 1) * 86, cy + 26, 80, 32, t[1], function() move(t[2], t[3]) end, theme.title, theme.text)
      end
    end
  end
  return w
end}
