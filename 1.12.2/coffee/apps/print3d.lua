local C = ...
local component, unicode = component, unicode
local v, theme, fs = C.v, C.theme, C.fs
local invoke = component.invoke
local MOST = 32 -- boxes in one look

-- {name, texture, item for the picture, colour for the drawing}
local SKINS = {
  {"Дуб", "planks_oak", "planks", 0xA88554}, {"Ялина", "planks_spruce", "planks:1", 0x745531}, {"Темний дуб", "planks_big_oak", "planks:5", 0x432B14}, {"Береза", "planks_birch", "planks:2", 0xC5B27C},
  {"Камінь", "stone", nil, 0x7E7E7E}, {"Гладкий камінь", "stone_slab_top", "stone_slab", 0x9F9F9F}, {"Кам'яна цегла", "stonebrick", nil, 0x7A797A}, {"Цегла", "brick", "brick_block", 0x976253},
  {"Залізо", "iron_block", nil, 0xDCDCDC}, {"Золото", "gold_block", nil, 0xF6D03E}, {"Діамант", "diamond_block", nil, 0x62EEE5}, {"Смарагд", "emerald_block", nil, 0x2BCB58},
  {"Лазурит", "lapis_block", nil, 0x1F438C}, {"Редстоун", "redstone_block", nil, 0xB01905}, {"Світлокамінь", "glowstone", nil, 0xAC8354}, {"Обсидіан", "obsidian", nil, 0x1A1326},
  {"Кварц", "quartz_block_side", "quartz_block", 0xECE6DF}, {"Скло", "glass", nil, 0xC4E4EA}, {"Білий бетон", "concrete_white", "concrete", 0xCFD5D6}, {"Чорний бетон", "concrete_black", "concrete:15", 0x181A1F},
  {"Червоний бетон", "concrete_red", "concrete:14", 0x8E2121}, {"Синій бетон", "concrete_blue", "concrete:11", 0x2D2F8F}, {"Зелений бетон", "concrete_lime", "concrete:5", 0x5EA919}, {"Біла вовна", "wool_colored_white", "wool", 0xEAECED},
}
local TINTS = {false, 0xE5534B, 0xF2A33A, 0xF2D94E, 0x5FC76B, 0x4C8DDE, 0x8A5FD0, 0xE07BB0, 0x3A3A40}
local function skin(t) t = t:gsub("^minecraft:", ""):gsub("^blocks?/", "") for _, s in ipairs(SKINS) do if s[2] == t then return s end end end

local SAMPLES = {
  {"Стіл", {{0, 14, 0, 16, 16, 16, "planks_oak"}, {1, 0, 1, 3, 14, 3, "planks_big_oak"}, {13, 0, 1, 15, 14, 3, "planks_big_oak"}, {1, 0, 13, 3, 14, 15, "planks_big_oak"}, {13, 0, 13, 15, 14, 15, "planks_big_oak"}}},
  {"Стілець", {{3, 7, 3, 13, 9, 13, "planks_oak"}, {3, 9, 11, 13, 16, 13, "planks_oak"}, {3, 0, 3, 5, 7, 5, "planks_spruce"}, {11, 0, 3, 13, 7, 5, "planks_spruce"}, {3, 0, 11, 5, 7, 13, "planks_spruce"}, {11, 0, 11, 13, 7, 13, "planks_spruce"}}},
  {"Полиця", {{0, 0, 10, 1, 16, 16, "planks_spruce"}, {15, 0, 10, 16, 16, 16, "planks_spruce"}, {1, 0, 10, 15, 1, 16, "planks_spruce"}, {1, 7, 10, 15, 8, 16, "planks_spruce"}, {1, 15, 10, 15, 16, 16, "planks_spruce"}, {2, 1, 11, 5, 6, 15, "concrete_red"}, {5, 1, 11, 7, 5, 15, "concrete_blue"}, {9, 8, 11, 12, 13, 15, "concrete_lime"}}},
  {"Лампа", {{5, 0, 5, 11, 1, 11, "concrete_black"}, {7, 1, 7, 9, 8, 9, "iron_block"}, {4, 8, 4, 12, 14, 12, "wool_colored_white"}, {5, 0, 5, 11, 1, 11, "concrete_black", on = true}, {7, 1, 7, 9, 8, 9, "iron_block", on = true}, {4, 8, 4, 12, 14, 12, "glowstone", on = true}}, light = 8},
  {"Кнопка", {{4, 0, 4, 12, 1, 12, "stone"}, {5, 1, 5, 11, 4, 11, "concrete_red"}, {4, 0, 4, 12, 1, 12, "stone", on = true}, {5, 1, 5, 11, 2, 11, "concrete_red", on = true}}, button = true, redstone = true},
  {"Телевізор", {{0, 3, 12, 16, 14, 14, "concrete_black"}, {1, 4, 11, 15, 13, 12, "concrete_blue"}, {6, 0, 11, 10, 1, 15, "concrete_black"}, {7, 1, 12, 9, 3, 14, "concrete_black"}}},
  {"Кубок", {{5, 0, 5, 11, 2, 11, "concrete_black"}, {7, 2, 7, 9, 7, 9, "gold_block"}, {5, 7, 5, 11, 14, 11, "gold_block"}, {3, 9, 7, 5, 13, 9, "gold_block"}, {11, 9, 7, 13, 13, 9, "gold_block"}}},
}
-- which coordinates go across, up and into the picture
local VIEWS = {{"Спереду", 1, 2, 3}, {"Зверху", 1, 3, 2}, {"Збоку", 3, 2, 1}}

local function mul(c, k, t)
  local r = 0
  for i = 0, 2 do
    local q = (c >> i * 8 & 255) * k
    if t then q = q * (t >> i * 8 & 255) / 255 end
    r = r | math.floor(math.min(255, q)) << i * 8
  end
  return r
end

return {name = "3D-принтер", color = 0xA8432F, new = function(arg)
  local w = {w = 1032, h = 680, fixed = true, every = 2, view = 1, on = false, a = 0, b = 16, turn = 0, top = 0, count = 1, skin = "planks_oak", tint = false}
  local m
  local function fresh() m = {name = "", shapes = {}, light = 0} w.pick = nil end
  fresh()

  local function printer() return component.list("printer3d", true)() end
  local function look() local l = {} for i, s in ipairs(m.shapes) do if (s.on or false) == w.on then l[#l + 1] = {s, i} end end return l end
  local function picked() return w.pick and m.shapes[w.pick] end
  local function sample(q)
    fresh()
    m.name, m.light, m.button, m.redstone = q[1], q.light or 0, q.button, q.redstone
    for _, s in ipairs(q[2]) do local n = {} for k, x in pairs(s) do n[k] = x end m.shapes[#m.shapes + 1] = n end
    w.on, w.top = false, 0
  end

  -- the common format of 3D models for OpenComputers
  local function encode()
    local l = {"{", string.format("  label = %q,", m.name)}
    if m.light > 0 then l[#l + 1] = "  lightLevel = " .. m.light .. "," end
    if m.redstone then l[#l + 1] = "  emitRedstone = true," end
    if m.button then l[#l + 1] = "  buttonMode = true," end
    if m.ghost then l[#l + 1] = "  collidable = {false, false}," end
    l[#l + 1] = "  shapes = {"
    for _, s in ipairs(m.shapes) do
      l[#l + 1] = string.format("    {%d, %d, %d, %d, %d, %d, texture = %q%s%s},", s[1], s[2], s[3], s[4], s[5], s[6], s[7], s.on and ", state = true" or "", s.tint and string.format(", tint = 0x%06X", s.tint) or "")
    end
    l[#l + 1] = "  }"
    l[#l + 1] = "}"
    return table.concat(l, "\n")
  end
  local function decode(t)
    -- only a table of values: there is nothing in it that could be called
    local f, why = load("return " .. t, "=model", "t", {})
    if not f then return why end
    local ok, d = pcall(f)
    if not ok or type(d) ~= "table" or type(d.shapes) ~= "table" then return "Це не модель" end
    fresh()
    m.name, m.light = tostring(d.label or ""), math.max(0, math.min(15, math.floor(tonumber(d.lightLevel) or 0)))
    m.redstone, m.button = d.emitRedstone and true or nil, d.buttonMode and true or nil
    if type(d.collidable) == "table" and d.collidable[1] == false then m.ghost = true end
    for _, s in ipairs(d.shapes) do
      if type(s) == "table" and #s >= 6 then
        local n = {}
        for i = 1, 6 do n[i] = math.max(0, math.min(16, math.floor(tonumber(s[i]) or 0))) end
        for i = 1, 3 do if n[i] > n[i + 3] then n[i], n[i + 3] = n[i + 3], n[i] end end
        n[7], n.on, n.tint = tostring(s.texture or ""), s.state and true or nil, tonumber(s.tint) and math.floor(s.tint) & 0xFFFFFF or nil
        if n[1] < n[4] and n[2] < n[5] and n[3] < n[6] then m.shapes[#m.shapes + 1] = n end
      end
    end
    w.on, w.top = false, 0
  end
  local function file(p) local why = decode(fs.read(fs.home(), p) or "") if why then C.message("Не відкрилось", why) end C.draw(w) end
  function w:receive(a) if type(a) == "table" and a.path then file(a.path) end end

  local function cost()
    local vol, area, on, off = 0, 0, 0, 0
    for _, s in ipairs(m.shapes) do
      local a, b, c = s[4] - s[1], s[5] - s[2], s[6] - s[3]
      vol, area = vol + a * b * c, area + 2 * (a * b + b * c + a * c)
      if s.on then on = on + 1 else off = off + 1 end
    end
    return math.max(1, vol // 2) * (m.ghost and 2 or 1), math.max(1, area // 6), off, on
  end
  local function start()
    local a = printer()
    if not a then C.message("Принтера немає", "Постав 3D-принтер впритул до комп'ютера або з'єднай їх кабелем OpenComputers") return end
    local _, _, off, on = cost()
    if off == 0 then C.message("Немає форми", on > 0 and "Намалюй ще звичайний вигляд, не лише увімкнений" or "Спершу намалюй хоч один брусок") return end
    w.busy = true
    C.draw(w)
    local ok, why = pcall(function()
      invoke(a, "reset")
      if m.name ~= "" then invoke(a, "setLabel", m.name) end
      if m.light > 0 then invoke(a, "setLightLevel", m.light) end
      if m.redstone then invoke(a, "setRedstoneEmitter", true) end
      if m.button then invoke(a, "setButtonMode", true) end
      if m.ghost then invoke(a, "setCollidable", false, false) end
      for _, s in ipairs(m.shapes) do
        local t = s[7]
        local good, no
        if s.tint then good, no = invoke(a, "addShape", s[1], s[2], s[3], s[4], s[5], s[6], t, s.on or false, s.tint)
        else good, no = invoke(a, "addShape", s[1], s[2], s[3], s[4], s[5], s[6], t, s.on or false) end
        if not good then error(no, 0) end
      end
      local good, no = invoke(a, "commit", w.count)
      if not good then error(no, 0) end
    end)
    w.busy = nil
    if ok then C.notify("3D-принтер", "Друкую: " .. (m.name ~= "" and m.name or "без назви"), "print3d")
    else C.message("Не друкується", tostring(why):find("complex") and "Забагато брусків" or tostring(why)) end
    C.draw(w)
  end

  local GX, GY, CELL = 16, 56, 24
  local function preview(x, y, size)
    v.fill(x, y, size, size, theme.field, 1, 10)
    v.clip(x, y, size, size)
    local k, cx, cy = size / 27, x + size / 2, y + size / 2 + size * 0.24
    local function turn(px, pz) for _ = 1, w.turn do px, pz = pz, 16 - px end return px, pz end
    local function P(X, Y, Z)
      return math.floor(cx + (X - 8 + Z - 8) * 0.707 * k + 0.5), math.floor(cy - (Y * 0.816 + ((Z - 8) - (X - 8)) * 0.408) * k + 0.5)
    end
    local function face(c, al, ...)
      local p, q = {...}, {}
      for i = 1, #p, 3 do q[#q + 1], q[#q + 2] = P(p[i], p[i + 1], p[i + 2]) end
      v.polygon(c, al, table.unpack(q))
    end
    face(theme.line, 0.45, 0, 0, 0, 16, 0, 0, 16, 0, 16, 0, 0, 16)
    -- the front of the block
    do local ax, az = turn(4, 0) local bx, bz = turn(12, 0) local x1, y1 = P(ax, 0, az) local x2, y2 = P(bx, 0, bz) v.line(x1, y1, x2, y2, theme.accent2, 3) end
    local l = {}
    for _, q in ipairs(look()) do
      local s = q[1]
      local x1, z1 = turn(s[1], s[3])
      local x2, z2 = turn(s[4], s[6])
      if x1 > x2 then x1, x2 = x2, x1 end
      if z1 > z2 then z1, z2 = z2, z1 end
      l[#l + 1] = {x1, s[2], z1, x2, s[5], z2, s = s, i = q[2]}
    end
    -- from the back to the front: one may be drawn when nothing left is behind it
    local function behind(a, b) return a[4] <= b[1] or a[3] >= b[6] or a[5] <= b[2] end
    while #l > 0 do
      local at
      for i, a in ipairs(l) do
        local free = true
        for j, b in ipairs(l) do if i ~= j and behind(b, a) and not behind(a, b) then free = false break end end
        if free then at = i break end
      end
      local q = table.remove(l, at or 1)
      local s = q.s
      local sk = skin(s[7])
      local c, al = sk and sk[4] or 0xB0B4BC, s[7] == "glass" and 0.45 or 1
      local x1, y1, z1, x2, y2, z2 = table.unpack(q, 1, 6)
      face(mul(c, 1, s.tint), al, x1, y2, z1, x2, y2, z1, x2, y2, z2, x1, y2, z2)
      face(mul(c, 0.8, s.tint), al, x1, y1, z1, x2, y1, z1, x2, y2, z1, x1, y2, z1)
      face(mul(c, 0.6, s.tint), al, x2, y1, z1, x2, y1, z2, x2, y2, z2, x2, y2, z1)
      if q.i == w.pick then
        local e = {{x1, y2, z1, x2, y2, z1}, {x2, y2, z1, x2, y2, z2}, {x2, y2, z2, x1, y2, z2}, {x1, y2, z2, x1, y2, z1}, {x1, y1, z1, x2, y1, z1}, {x2, y1, z1, x2, y1, z2}, {x1, y1, z1, x1, y2, z1}, {x2, y1, z1, x2, y2, z1}, {x2, y1, z2, x2, y2, z2}}
        for _, p in ipairs(e) do local ax, ay = P(p[1], p[2], p[3]) local bx, by = P(p[4], p[5], p[6]) v.line(ax, ay, bx, by, theme.accent2, 2) end
      end
    end
    v.clip()
  end

  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    local V = VIEWS[self.view]
    -- the views and the squared paper
    for i, q in ipairs(VIEWS) do C.press(self, x + GX + (i - 1) * 118, y + 12, 112, 34, q[1], function() self.view = i C.draw(self) end, i ~= self.view and theme.title or nil) end
    local gx, gy, S = x + GX, y + GY, CELL * 16
    self.grid = {gx, gy, S, S}
    v.fill(gx, gy, S, S, theme.field)
    for i = 0, 16 do local al = i % 4 == 0 and 0.9 or 0.35 v.line(gx + i * CELL, gy, gx + i * CELL, gy + S, theme.line, 1, al) v.line(gx, gy + i * CELL, gx + S, gy + i * CELL, theme.line, 1, al) end
    for _, q in ipairs(look()) do
      local s = q[1]
      local a1, a2, b1, b2, d1, d2 = s[V[2]], s[V[2] + 3], s[V[3]], s[V[3] + 3], s[V[4]], s[V[4] + 3]
      local sk = skin(s[7])
      local near = d1 < self.b and d2 > self.a
      local X, Y, WW, HH = gx + a1 * CELL, gy + (16 - b2) * CELL, (a2 - a1) * CELL, (b2 - b1) * CELL
      v.fill(X + 1, Y + 1, WW - 2, HH - 2, mul(sk and sk[4] or 0xB0B4BC, 1, s.tint), near and 0.75 or 0.18, 2)
      v.outline(X, Y, WW, HH, q[2] == self.pick and theme.accent2 or 0x000000, q[2] == self.pick and 3 or 1, 2, q[2] == self.pick and 1 or 0.5)
    end
    if self.draft then
      local d = self.draft
      local a1, a2, b1, b2 = math.min(d[1], d[3]), math.max(d[1], d[3]) + 1, math.min(d[2], d[4]), math.max(d[2], d[4]) + 1
      v.fill(gx + a1 * CELL, gy + (16 - b2) * CELL, (a2 - a1) * CELL, (b2 - b1) * CELL, theme.accent, 0.5, 2)
      v.outline(gx + a1 * CELL, gy + (16 - b2) * CELL, (a2 - a1) * CELL, (b2 - b1) * CELL, theme.accent2, 2, 2)
    end
    -- how deep
    local dy = gy + S + 12
    local names = {"Глибина", "Висота", "Ширина"}
    v.text(gx, dy + 7, names[self.view], theme.text, 16, "bold")
    local s = picked()
    local function depth(bx, k)
      local val = s and s[V[4] + (k == "b" and 3 or 0)] or self[k]
      local function set(n)
        local lo, hi = s and s[V[4]] or self.a, s and s[V[4] + 3] or self.b
        if k == "a" then lo = math.max(0, math.min(hi - 1, n)) else hi = math.max(lo + 1, math.min(16, n)) end
        if s then s[V[4]], s[V[4] + 3] = lo, hi end
        self.a, self.b = lo, hi
        C.draw(self)
      end
      C.press(self, bx, dy, 30, 32, "−", function() set(val - 1) end, theme.title)
      C.middle(bx + 30, dy, 34, 32, tostring(val), theme.text, 17, "bold")
      C.press(self, bx + 64, dy, 30, 32, "+", function() set(val + 1) end, theme.title)
    end
    v.text(gx + 88, dy + 7, "від", theme.dim, 15) depth(gx + 118, "a")
    v.text(gx + 224, dy + 7, "до", theme.dim, 15) depth(gx + 252, "b")
    v.text(gx, dy + 42, s and "Стрілки рухають брусок, Shift+стрілки змінюють розмір, Delete видаляє" or "Проведи мишкою по сітці, щоб додати брусок", theme.dim, 12.5 // 1)

    -- what it is made of
    local ty = dy + 66
    local cur = s and s[7] or self.skin
    for i, q in ipairs(SKINS) do
      local bx, by = gx + (i - 1) % 12 * 32, ty + (i - 1) // 12 * 34
      if skin(cur) == q then v.fill(bx - 1, by - 1, 30, 30, theme.accent, 1, 6) end
      v.item(bx + 2, by + 2, 24, "minecraft:" .. (q[3] or q[2]))
      C.hit(self, bx, by, 29, 31, function() self.skin = q[2] if s then s[7] = q[2] end C.draw(self) end)
    end
    ty = ty + 74
    for i, c in ipairs(TINTS) do
      local bx = gx + 12 + (i - 1) * 30
      if (s and s.tint or not s and self.tint or false) == c then v.circle(bx, ty + 12, 14, theme.text, 0.4) end
      if c then v.circle(bx, ty + 12, 10, c) else v.outline(bx - 10, ty + 2, 20, 20, theme.dim, 2, 10) v.line(bx - 6, ty + 18, bx + 6, ty + 6, theme.dim, 2) end
      C.hit(self, bx - 14, ty - 2, 29, 28, function() self.tint = c if s then s.tint = c or nil end C.draw(self) end)
    end
    v.text(gx + 284, ty + 4, skin(cur) and skin(cur)[1] or C.fit(cur, 90, 13), theme.dim, 13)

    -- the look of it
    local px, size = gx + S + 18, 300
    for i, q in ipairs {{false, "Звичайний"}, {true, "Увімкнений"}} do
      C.press(self, px + (i - 1) * 126, y + 12, 120, 34, q[2], function() self.on, self.pick, self.top = q[1], nil, 0 C.draw(self) end, q[1] ~= self.on and theme.title or nil)
    end
    C.press(self, px + 256, y + 12, 44, 34, "⟳", function() self.turn = (self.turn + 1) % 4 C.draw(self) end, theme.title)
    preview(px, gy, size)
    v.clip(x, y, width, height)
    if #look() == 0 and self.on then C.middle(px, gy + 250, size, 30, "Вигляд після клацання або редстоуну", theme.dim, 13) end

    -- the boxes
    local ly, all = gy + size + 10, look()
    local rows = (y + height - 14 - ly) // 30
    self.top = math.max(0, math.min(self.top, #all - rows))
    self.listAt = {px, ly, size, rows * 30}
    if #all == 0 then v.text(px, ly + 6, "Брусків ще немає", theme.dim, 14) end
    for i = 1, math.min(rows, #all - self.top) do
      local q, n = table.unpack(all[i + self.top])
      local ry = ly + (i - 1) * 30
      v.fill(px, ry, size, 27, n == self.pick and theme.accent or theme.title, n == self.pick and 0.6 or 1, 7)
      v.fill(px + 8, ry + 6, 15, 15, mul(skin(q[7]) and skin(q[7])[4] or 0xB0B4BC, 1, q.tint), 1, 3)
      v.text(px + 32, ry + 5, (skin(q[7]) and skin(q[7])[1] or C.fit(q[7], 120, 14)), theme.text, 14)
      local t = string.format("%d×%d×%d", q[4] - q[1], q[5] - q[2], q[6] - q[3])
      v.text(px + size - 34 - v.textWidth(t, 13), ry + 6, t, theme.dim, 13)
      C.hit(self, px, ry, size - 28, 27, function() self.pick = self.pick ~= n and n or nil local z = picked() if z then self.a, self.b = z[V[4]], z[V[4] + 3] end C.draw(self) end)
      local cx = px + size - 15
      v.line(cx - 4, ry + 9, cx + 4, ry + 17, theme.dim, 2) v.line(cx + 4, ry + 9, cx - 4, ry + 17, theme.dim, 2)
      C.hit(self, cx - 13, ry, 28, 27, function() table.remove(m.shapes, n) self.pick = nil C.draw(self) end)
    end

    -- the model
    local rx = px + size + 18
    local rw = x + width - 16 - rx
    local half = (rw - 8) / 2
    C.press(self, rx, y + 12, half, 34, "Зразки", function(_, mx, my)
      local ax, ay = C.at(self, mx, my)
      local l = {}
      for _, q in ipairs(SAMPLES) do l[#l + 1] = {q[1], function() sample(q) C.draw(self) end} end
      C.popup(ax, ay, l)
    end, theme.title)
    C.press(self, rx + half + 8, y + 12, half, 34, "Нова", function() fresh() C.draw(self) end, theme.title)
    C.press(self, rx, gy, half, 34, "Відкрити", function(_, mx, my)
      local ax, ay = C.at(self, mx, my)
      local home, l = fs.home(), {}
      if home and invoke(home, "isDirectory", "models") then for _, n in ipairs(invoke(home, "list", "models") or {}) do if n:find("%.3dm$") and #l < 14 then l[#l + 1] = {(n:gsub("%.3dm$", "")), function() file("models/" .. n) end} end end end
      if #l == 0 then C.message("Моделей немає", "Збережені моделі лежать у папці models. Туди ж можна покласти чужі файли .3dm") else C.popup(ax, ay, l) end
    end, theme.title)
    C.press(self, rx + half + 8, gy, half, 34, "Зберегти", function()
      C.ask {title = "Зберегти модель", text = "Назва:", input = m.name, done = function(t)
        t = t:gsub("[/\\:*?\"<>|\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if t == "" then return end
        m.name = t
        local ok, why = fs.write(fs.home(), "models/" .. t .. ".3dm", encode())
        if ok then C.notify("Модель збережено", "models/" .. t .. ".3dm", "files") else C.message("Не збереглося", why) end
        C.draw(self)
      end}
    end, theme.title)
    local ry = gy + 44
    C.press(self, rx, ry, rw, 34, C.fit(m.name == "" and "Назва: немає" or m.name, rw - 24, 16, "bold"), function()
      C.ask {title = "Назва блока", text = "Як він зватиметься в інвентарі (до 24 літер):", input = m.name, done = function(t) m.name = unicode.sub(t, 1, 24) C.draw(self) end}
    end, theme.title)
    ry = ry + 48
    local function switch(name, k)
      v.text(rx, ry + 3, name, theme.text, 15)
      v.fill(rx + rw - 46, ry, 46, 25, m[k] and theme.accent or theme.line, 1, 12)
      v.circle(rx + rw - (m[k] and 13 or 33), ry + 12, 9, 0xFFFFFF)
      C.hit(self, rx, ry - 4, rw, 33, function() m[k] = not m[k] or nil C.draw(self) end)
      ry = ry + 36
    end
    switch("Сигнал редстоуну", "redstone")
    switch("Сама вимикається", "button")
    switch("Можна пройти крізь", "ghost")
    v.text(rx, ry + 5, "Світіння", theme.text, 15)
    C.press(self, rx + rw - 96, ry, 28, 28, "−", function() m.light = math.max(0, m.light - 1) C.draw(self) end, theme.title)
    C.middle(rx + rw - 68, ry, 40, 28, tostring(m.light), theme.text, 16, "bold")
    C.press(self, rx + rw - 28, ry, 28, 28, "+", function() m.light = math.min(8, m.light + 1) C.draw(self) end, theme.title)
    ry = ry + 44
    local mat, ink, off, on = cost()
    v.fill(rx, ry, rw, 92, theme.title, 1, 10)
    v.text(rx + 12, ry + 9, "Потрібно на " .. self.count .. " шт.", theme.dim, 13)
    if off + on > 0 then
      v.text(rx + 12, ry + 30, "Хамелій: " .. math.ceil(mat * self.count / 2000), theme.text, 15)
      v.text(rx + 12, ry + 50, "Барвники: " .. math.ceil(ink * self.count / 5000), theme.text, 15)
      v.text(rx + 12, ry + 70, "Брусків: " .. (self.on and on or off) .. " з " .. MOST, theme.dim, 13)
    end
    ry = ry + 104
    C.press(self, rx, ry, 34, 40, "−", function() self.count = math.max(1, self.count - 1) C.draw(self) end, theme.title)
    C.middle(rx + 34, ry, rw - 68, 40, self.count .. " шт.", theme.text, 17, "bold")
    C.press(self, rx + rw - 34, ry, 34, 40, "+", function() self.count = math.min(64, self.count + 1) C.draw(self) end, theme.title)
    ry = ry + 48
    C.press(self, rx, ry, rw, 44, self.busy and "Надсилаю…" or "Друкувати", start, off == 0 and theme.line or nil)
    ry = ry + 56
    local a = printer()
    if not a then
      v.text(rx, ry, "Принтера немає", theme.red, 15, "bold")
      v.text(rx, ry + 20, "Постав його впритул до", theme.dim, 13) v.text(rx, ry + 37, "комп'ютера або з'єднай кабелем", theme.dim, 13)
    elseif not self.busy then
      local ok, st, part = pcall(invoke, a, "status")
      if ok and st == "busy" then
        v.text(rx, ry, "Друкую…", theme.text, 15)
        v.fill(rx, ry + 24, rw, 8, theme.field, 1, 4)
        local p = math.max(0, math.min(1, tonumber(part) and (part > 1 and part / 100 or part) or 0))
        if p > 0.03 then v.fill(rx, ry + 24, rw * p, 8, theme.accent2, 1, 4) end
      else v.text(rx, ry, "Принтер вільний", theme.dim, 14) end
    end
  end

  local function cell(x, y) local g = w.grid return math.max(0, math.min(15, (x - g[1]) // CELL)), 15 - math.max(0, math.min(15, (y - g[2]) // CELL)) end
  function w:down(x, y, b)
    if not self.grid or not C.inside(x, y, self.grid) then return end
    local a, c = cell(x, y)
    if b == 1 then
      -- the right button chooses what is under it
      local V, found = VIEWS[self.view], nil
      for _, q in ipairs(look()) do local s = q[1] if a >= s[V[2]] and a < s[V[2] + 3] and c >= s[V[3]] and c < s[V[3] + 3] then found = q[2] end end
      self.pick = found
      local s = picked()
      if s then self.a, self.b = s[V[4]], s[V[4] + 3] end
    else self.pick, self.draft = nil, {a, c, a, c} end
    C.draw(self)
  end
  function w:move(x, y)
    local d = self.draft
    if not d then return end
    local a, c = cell(x, y)
    if a ~= d[3] or c ~= d[4] then d[3], d[4] = a, c C.draw(self) end
  end
  function w:up()
    local d = self.draft
    if not d then return end
    self.draft = nil
    if #look() >= MOST then C.message("Забагато", "В одному вигляді може бути " .. MOST .. " бруски") return end
    local V, s = VIEWS[self.view], {0, 0, 0, 0, 0, 0, self.skin, on = self.on or nil, tint = self.tint or nil}
    s[V[2]], s[V[2] + 3] = math.min(d[1], d[3]), math.max(d[1], d[3]) + 1
    s[V[3]], s[V[3] + 3] = math.min(d[2], d[4]), math.max(d[2], d[4]) + 1
    s[V[4]], s[V[4] + 3] = self.a, self.b
    for i = 1, 6 do s[i] = math.floor(s[i]) end
    m.shapes[#m.shapes + 1] = s
    self.pick = #m.shapes
    C.draw(self)
  end
  function w:key(k, mods)
    local s, V = picked(), VIEWS[self.view]
    if not s then return end
    local d = ({[263] = {V[2], -1}, [262] = {V[2], 1}, [264] = {V[3], -1}, [265] = {V[3], 1}})[k]
    if d then
      local a, b = s[d[1]], s[d[1] + 3]
      if (mods or 0) % 2 == 1 then b = b + d[2] else a, b = a + d[2], b + d[2] end
      if a >= 0 and b <= 16 and b > a then s[d[1]], s[d[1] + 3] = a, b end
    elseif k == 261 or k == 259 then table.remove(m.shapes, self.pick) self.pick = nil
    else return end
    C.draw(self)
  end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  if type(arg) == "table" and arg.path then file(arg.path) end
  return w
end}
