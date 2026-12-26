local C = ...
local component, unicode = component, unicode
local v, theme, fs = C.v, C.theme, C.fs
local invoke = component.invoke
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local N = 16

-- {name, texture, item for its picture}
-- the newer game has given many of them other names
local NEW = {planks_oak = "oak_planks", planks_big_oak = "dark_oak_planks", planks_birch = "birch_planks", planks_spruce = "spruce_planks", brick = "bricks", concrete_white = "white_concrete", concrete_black = "black_concrete",
  concrete_gray = "gray_concrete", concrete_red = "red_concrete", concrete_blue = "blue_concrete", concrete_lime = "lime_concrete", concrete_yellow = "yellow_concrete", wool_colored_pink = "pink_wool", leaves_oak = "oak_leaves"}
local newer = select(2, C.monitor("mod")) ~= "1.12.2"
local function full(t) return newer and "minecraft:block/" .. (NEW[t] or t) or "minecraft:blocks/" .. t end
local function B(n, t, i) return {n, full(t), "minecraft:" .. (newer and (NEW[t] or i or t) or i or t)} end
local USUAL = {
  B("Дуб", "planks_oak", "planks"), B("Темний дуб", "planks_big_oak", "planks:5"), B("Береза", "planks_birch", "planks:2"), B("Ялина", "planks_spruce", "planks:1"), B("Камінь", "stone"), B("Кварц", "quartz_block_side", "quartz_block"),
  B("Залізо", "iron_block"), B("Золото", "gold_block"), B("Діамант", "diamond_block"), B("Лазурит", "lapis_block"), B("Редстоун", "redstone_block"), B("Світлокамінь", "glowstone"),
  B("Скло", "glass"), B("Обсидіан", "obsidian"), B("Цегла", "brick", "brick_block"), B("Білий бетон", "concrete_white", "concrete"), B("Чорний бетон", "concrete_black", "concrete:15"), B("Сірий бетон", "concrete_gray", "concrete:7"),
  B("Червоний бетон", "concrete_red", "concrete:14"), B("Синій бетон", "concrete_blue", "concrete:11"), B("Зелений бетон", "concrete_lime", "concrete:5"), B("Жовтий бетон", "concrete_yellow", "concrete:4"), B("Рожева вовна", "wool_colored_pink", "wool:6"), B("Листя", "leaves_oak", "leaves"),
}
local NAME, ITEM = {}, {}
for _, m in ipairs(USUAL) do NAME[m[2]], ITEM[m[2]] = m[1], m[3] end
local OAK, DARK, STONE, QUARTZ, IRON, GOLD, LAPIS, RED, GLOW, BLACK, WHITE, REDC, BLUE, GREEN = "planks_oak", "planks_big_oak", "stone", "quartz_block_side", "iron_block", "gold_block", "lapis_block", "redstone_block", "glowstone", "obsidian", "concrete_white", "concrete_red", "concrete_blue", "concrete_lime"

-- things with sizes: what can be changed (name, key, least, most, usual), what is painted, and how it is put together
local THINGS = {
  {"Стіл", {{"Ширина", "w", 6, 16, 16}, {"Глибина", "d", 6, 16, 12}, {"Висота", "h", 4, 16, 12}, {"Товщина ніжок", "l", 1, 4, 2}}, {{"Стільниця", OAK}, {"Ніжки", DARK}}, function(q, b)
    local x, z = (N - q.w) // 2, (N - q.d) // 2
    b(x, q.h - 2, z, q.w, 2, q.d, 1)
    for _, i in ipairs {x, x + q.w - q.l} do for _, k in ipairs {z, z + q.d - q.l} do b(i, 0, k, q.l, q.h - 2, q.l, 2) end end
  end},
  {"Стілець", {{"Ширина", "w", 6, 14, 10}, {"Висота сидіння", "h", 4, 10, 7}, {"Висота спинки", "s", 0, 9, 8}}, {{"Сидіння", REDC}, {"Ніжки", DARK}, {"Спинка", OAK}}, function(q, b)
    local x = (N - q.w) // 2
    for _, i in ipairs {x, x + q.w - 2} do for _, k in ipairs {x, x + q.w - 2} do b(i, 0, k, 2, q.h - 1, 2, 2) end end
    b(x, q.h - 1, x, q.w, 2, q.w, 1)
    b(x, q.h + 1, x + q.w - 2, q.w, q.s, 2, 3)
  end},
  {"Лампа", {{"Висота", "h", 8, 16, 15}, {"Абажур", "w", 4, 14, 10}, {"Висота абажура", "s", 2, 7, 5}}, {{"Основа", BLACK}, {"Ніжка", GOLD}, {"Абажур", GLOW}}, function(q, b)
    local x = (N - q.w) // 2
    b(4, 0, 4, 8, 1, 8, 1)
    b(7, 1, 7, 2, q.h - 1, 2, 2)
    b(x, q.h - q.s, x, q.w, q.s, q.w, 3)
  end},
  {"Полиця", {{"Ширина", "w", 8, 16, 16}, {"Глибина", "d", 4, 16, 6}, {"Полиць", "n", 2, 5, 3}}, {{"Боки", DARK}, {"Полиці", OAK}, {"Речі", BLUE}}, function(q, b)
    local x, z = (N - q.w) // 2, N - q.d
    b(x, 0, z, 1, 16, q.d, 1)
    b(x + q.w - 1, 0, z, 1, 16, q.d, 1)
    for i = 0, q.n - 1 do
      local y = floor(i * 15 / (q.n - 1) + 0.5)
      b(x + 1, y, z, q.w - 2, 1, q.d, 2)
      if i < q.n - 1 then
        local h = max(1, floor(15 / (q.n - 1) + 0.5) - 2)
        for k = 0, q.w - 5, 2 do if (k * 3 + i) % 5 > 0 then b(x + 2 + k, y + 1, z + 1, 1, max(1, h - (k * 3 + i) % 3), q.d - 2, 3) end end
      end
    end
  end},
  {"Ваза", {{"Висота", "h", 5, 12, 9}, {"Ширина", "w", 4, 12, 8}, {"Квітка", "k", 0, 1, 1}}, {{"Ваза", BLUE}, {"Стебло", GREEN}, {"Квітка", RED}}, function(q, b)
    local r = q.w / 2
    for y = 0, q.h - 1 do
      local k = floor((q.w - (y == q.h - 1 and 2 or abs(y / q.h - 0.45) * r * 1.3)) / 2 + 0.5) * 2
      b((N - k) // 2, y, (N - k) // 2, k, 1, k, 1)
    end
    if q.k == 1 then
      local y = min(13, q.h + 3) - 1
      b(7, q.h, 7, 1, min(3, 13 - q.h), 1, 2)
      b(6, y, 6, 3, 3, 3, 3)
      b(5, y + 1, 7, 5, 1, 1, 3)
      b(7, y + 1, 5, 1, 1, 5, 3)
    end
  end},
  {"Паркан", {{"Висота", "h", 6, 16, 13}, {"Дощок", "n", 2, 5, 4}, {"Гострі верхи", "k", 0, 1, 1}}, {{"Дошки", WHITE}, {"Перекладини", DARK}}, function(q, b)
    b(0, 3, 8, 16, 2, 1, 2)
    b(0, q.h - 4, 8, 16, 2, 1, 2)
    local wide = q.n > 4 and 2 or 16 // q.n - 1
    for i = 0, q.n - 1 do
      local x = floor(i * 16 / q.n + (16 / q.n - wide) / 2 + 0.5)
      b(x, 0, 7, wide, q.h - q.k, 1, 1)
      if q.k == 1 then b(x + (wide > 2 and 1 or 0), q.h - 1, 7, max(1, wide - (wide > 2 and 2 or 1)), 1, 1, 1) end
    end
  end},
  {"Телевізор", {{"Ширина", "w", 8, 16, 16}, {"Висота", "h", 6, 14, 11}, {"Підставка", "k", 0, 1, 1}}, {{"Корпус", BLACK}, {"Екран", BLUE}}, function(q, b)
    local x, y = (N - q.w) // 2, q.k * 2
    b(x, y, 12, q.w, q.h, 2, 1)
    b(x + 1, y + 1, 11, q.w - 2, q.h - 2, 1, 2)
    if q.k == 1 then b(5, 0, 10, 6, 1, 6, 1) b(7, 1, 12, 2, 1, 2, 1) end
  end},
  {"Сходинка", {{"Сходинок", "n", 1, 4, 2}, {"Ширина", "w", 4, 16, 16}}, {{"Сходи", STONE}}, function(q, b)
    local h = 16 // q.n
    for i = 0, q.n - 1 do b((N - q.w) // 2, i * h, i * h, q.w, h, 16 - i * h, 1) end
  end},
}
local THING = {}
for _, t in ipairs(THINGS) do THING[t[1]] = t end
local FORMS = {
  {"Брусок", {{0, 0, 0, 6, 6, 6}}}, {"Плитка", {{0, 0, 0, 16, 1, 16}}}, {"Стовпчик", {{0, 0, 0, 3, 14, 3}}}, {"Сходинки", {{0, 0, 0, 12, 4, 12}, {0, 4, 4, 12, 4, 8}, {0, 8, 8, 12, 4, 4}}},
  {"Рамка", {{0, 0, 0, 16, 2, 2}, {0, 14, 0, 16, 2, 2}, {0, 2, 0, 2, 12, 2}, {14, 2, 0, 2, 12, 2}}}, {"Кругле", {{3, 0, 0, 6, 3, 12}, {0, 0, 3, 12, 3, 6}, {1, 0, 1, 10, 3, 10}}},
}
local KIND = {box = "Форма", thing = "Річ", plan = "Креслення", cubes = "Кубики"}
local TOOLS = {"Рухати", "Ставити кубики", "Прибирати", "Фарбувати"}
local HINTS = {"Тягни деталь, щоб посунути. Крапка змінює розмір, стрілка піднімає", "Клацни або веди по моделі. Крутити: порожнє місце або права кнопка", "Клацни те, що прибрати", "Клацни те, що пофарбувати", "Малюй на плані зліва. Праворуч вигляд можна крутити"}
local function idx(x, y, z) return y * 256 + z * 16 + x end
local function inb(x, y, z) return x >= 0 and y >= 0 and z >= 0 and x < N and y < N and z < N end

-- every cube of a part: f(x, y, z, texture)
local function each(p, f)
  local ox, oy, oz = p.o[1], p.o[2], p.o[3]
  local function box(x, y, z, a, h, d, m) for j = y, y + h - 1 do for k = z, z + d - 1 do for i = x, x + a - 1 do f(i + ox, j + oy, k + oz, m) end end end end
  if p.k == "box" then for _, b in ipairs(p.l) do box(b[1], b[2], b[3], b[4], b[5], b[6], p.m) end
  elseif p.k == "plan" then for i in pairs(p.a) do for y = 0, p.t - 1 do f(i % 16 + ox, y + oy, i // 16 + oz, p.m) end end
  elseif p.k == "cubes" then for i, m in pairs(p.c) do f(i % 16 + ox, i // 256 + oy, i // 16 % 16 + oz, m) end
  else
    -- a later piece covers an earlier one, then all of it is turned
    local t = {}
    THING[p.t][4](p.q, function(x, y, z, a, h, d, c) for j = y, y + h - 1 do for k = z, z + d - 1 do for i = x, x + a - 1 do if inb(i, j, k) then t[idx(i, j, k)] = c end end end end end)
    for i, c in pairs(t) do
      local x, y, z = i % 16, i // 256, i // 16 % 16
      for _ = 1, p.turn do x, z = 15 - z, x end
      f(x + ox, y + oy, z + oz, p.c[c])
    end
  end
end
local function bounds(p)
  local a, b, c, d, e, g = 99, 99, 99, -99, -99, -99
  each(p, function(x, y, z) a, b, c, d, e, g = min(a, x), min(b, y), min(c, z), max(d, x + 1), max(e, y + 1), max(g, z + 1) end)
  if a < 90 then return {a, b, c, d - a, e - b, g - c} end
end
local function shift(p, dx, dy, dz)
  local u, d = bounds(p), {dx, dy, dz}
  if u then for i = 1, 3 do p.o[i] = p.o[i] + max(-u[i], min(N - u[i] - u[i + 3], d[i])) end end
end
local function copy(t) if type(t) ~= "table" then return t end local r = {} for k, x in pairs(t) do r[k] = copy(x) end return r end
local function bake(p)
  local c = {}
  each(p, function(x, y, z, m) if inb(x, y, z) then c[idx(x, y, z)] = m end end)
  local n = p.n
  for k in pairs(p) do p[k] = nil end
  p.k, p.n, p.c, p.o = "cubes", n, c, {0, 0, 0}
end

-- cubes of one kind grow together into as few boxes as they can
local function merge(g)
  local t, l = {}, {}
  for i, m in pairs(g) do t[i] = m end
  for i = 0, 4095 do
    local m = t[i]
    if m then
      local x, y, z = i % 16, i // 256, i // 16 % 16
      local a, d, h = 1, 1, 1
      while x + a < N and t[i + a] == m do a = a + 1 end
      local function row(yy, zz) for q = x, x + a - 1 do if t[idx(q, yy, zz)] ~= m then return false end end return true end
      while z + d < N and row(y, z + d) do d = d + 1 end
      local function lay(yy) for q = z, z + d - 1 do if not row(yy, q) then return false end end return true end
      while y + h < N and lay(y + h) do h = h + 1 end
      for j = y, y + h - 1 do for k = z, z + d - 1 do for q = x, x + a - 1 do t[idx(q, j, k)] = nil end end end
      l[#l + 1] = {x, y, z, x + a, y + h, z + d, m}
    end
  end
  return l
end

-- a picture or a file of the whole: "16 16 16|paint,paint|cells"
local function pack(g)
  local paints, at, t = {}, {}, {}
  local last, n
  for i = 0, 4096 do
    local k = i < 4096 and (g[i] or "") or nil
    if k == last then n = n + 1
    else
      if last then
        local q = 0
        if last ~= "" then q = at[last] if not q then if #paints < 57 then paints[#paints + 1] = last end q = #paints at[last] = q end end
        t[#t + 1] = (n > 1 and n or "") .. string.char(65 + q)
      end
      last, n = k, 1
    end
  end
  return "16 16 16|" .. table.concat(paints, ",") .. "|" .. table.concat(t)
end

-- printing goes on with the window closed; a big model is many blocks, one after another
local queue, busyWith = {}, nil
local function printer() return component.list("printer3d", true)() end
local function send(a, q)
  invoke(a, "reset")
  invoke(a, "setLabel", unicode.sub(q.name, 1, 24))
  if q.light > 0 then invoke(a, "setLightLevel", q.light) end
  if q.redstone then invoke(a, "setRedstoneEmitter", true) end
  if q.button then invoke(a, "setButtonMode", true) end
  if q.ghost then invoke(a, "setCollidable", false, false) end
  for state, l in ipairs(q.shapes) do
    for _, s in ipairs(l) do
      local ok, why = invoke(a, "addShape", s[1], s[2], s[3], s[4], s[5], s[6], s[7], state == 2)
      if not ok then error(why or "?", 0) end
    end
  end
  local ok, why = invoke(a, "commit", q.count)
  if not ok then error(why or "?", 0) end
end
C.jobs.maker = function()
  if #queue == 0 and not busyWith then return end
  local a = printer()
  if not a then return end
  local ok, st = pcall(invoke, a, "status")
  if not ok or st == "busy" then return end
  if busyWith then busyWith = nil if #queue == 0 then C.notify("3D-принтер", "Готово, забирай", "print3d") return end end
  busyWith = table.remove(queue, 1)
  local good, why = pcall(send, a, busyWith)
  if not good then queue, busyWith = {}, nil C.message("Не друкується", tostring(why):find("complex") and "Забагато брусків для принтера" or tostring(why)) end
end

return {name = "3D-принтер", color = 0xA8432F, new = function(arg)
  local w = {w = 1120, h = 690, least = {980, 560}, every = 2, tool = 1, pen = 2, size = 1, m = full(OAK), cut = 16, yaw = 0.7, pitch = 0.45, zoom = 22, look = 1, count = 1, big = 1, slice = 16, found = false}
  local M -- parts of both looks, and what the block can do
  local G, O, dirty = {}, {}, true
  local past = {}
  local function plan(n, f, o, t, m) local a = {} for i = 0, 255 do if f(i % 16, i // 16) then a[i] = true end end return {k = "plan", n = n, a = a, o = o, t = t, m = m} end
  local function thing(n) local t, q, c = THING[n], {}, {} for _, p in ipairs(t[2]) do q[p[2]] = p[5] end for i, p in ipairs(t[3]) do c[i] = full(p[2]) end return {k = "thing", n = n, t = n, q = q, c = c, part = 1, turn = 0, o = {0, 0, 0}} end
  local function first()
    local t = thing("Стіл")
    t.q.w, t.q.d, t.q.h = 16, 14, 8
    local f = {}
    local function put(x, y, z, a, h, d, m) for j = 0, h - 1 do for k = 0, d - 1 do for i = 0, a - 1 do f[idx(x + i, y + j, z + k)] = full(m) end end end end
    put(9, 8, 9, 3, 2, 3, "brick") put(10, 10, 10, 1, 2, 1, GREEN) put(9, 12, 10, 3, 1, 1, REDC) put(10, 12, 9, 1, 1, 3, REDC) put(10, 13, 10, 1, 1, 1, GOLD)
    M = {name = "Столик", light = 0, looks = {{t, plan("Чашка", function(x, z) local d = math.sqrt((x - 3.5) ^ 2 + (z - 5.5) ^ 2) return d <= 2.6 and d > 1.6 or z >= 5 and z <= 6 and x == 7 end, {0, 8, 0}, 4, full(QUARTZ)), {k = "box", n = "Книга", l = {{0, 0, 0, 5, 2, 4}}, o = {10, 8, 2}, m = full(REDC)}, {k = "cubes", n = "Квітка", c = f, o = {0, 0, 0}}}, {}}}
    w.i = 2
  end
  first()
  local function parts() return M.looks[w.look] end
  local function sel() return parts()[w.i] end
  local function save() past[#past + 1] = {copy(M), w.i, w.look} if #past > 40 then table.remove(past, 1) end end
  local function undo() local h = table.remove(past) if h then M, w.i, w.look = h[1], h[2], h[3] end if w.tool == 5 and not (sel() and sel().k == "plan") then w.tool = 1 end dirty = true end
  -- everything together; a later part covers an earlier one
  local function redo()
    if not dirty then return end
    dirty = false
    G, O = {}, {}
    for i, p in ipairs(parts()) do
      shift(p, 0, 0, 0)
      each(p, function(x, y, z, m) if inb(x, y, z) then local q = idx(x, y, z) G[q], O[q] = m, i end end)
    end
    w.packed, w.boxes = nil, nil
  end
  local function packed() redo() if w.cut_ ~= w.show then w.packed = nil end w.packed = w.packed or pack(G) return w.packed end
  local function boxes() redo() w.boxes = w.boxes or merge(G) return w.boxes end
  -- down to what is under it, or on top of everything when it is new
  local function rest(p, high)
    local u = bounds(p)
    if not u then return end
    local g = {}
    for _, o in ipairs(parts()) do if o ~= p then each(o, function(x, y, z) if inb(x, y, z) then g[idx(x, y, z)] = true end end) end end
    local mine = {}
    each(p, function(x, y, z) mine[#mine + 1] = {x, y - u[2], z} end)
    local function free(y) for _, c in ipairs(mine) do if c[2] + y > 15 or g[idx(c[1], c[2] + y, c[3])] then return false end end return true end
    local y
    if high then
      y = 0
      while y + u[5] <= N do
        local ok = true
        for k = y, N - u[5] do if not free(k) then ok = false break end end
        if ok then break end
        y = y + 1
      end
      if y + u[5] > N then y = 0 end
    else y = u[2] while y > 0 and free(y - 1) do y = y - 1 end end
    p.o[2] = p.o[2] + y - u[2]
  end
  local function add(p, middle)
    save()
    local l = parts()
    if middle then local u = bounds(p) shift(p, floor((N - u[4]) / 2 + 0.5) - u[1], 0, floor((N - u[6]) / 2 + 0.5) - u[3]) end
    l[#l + 1] = p
    w.i = #l
    if middle then rest(p, true) end
    dirty = true
  end
  local function del() if not sel() then return end save() table.remove(parts(), w.i) w.i = max(1, w.i - 1) if w.tool == 5 then w.tool = 1 end dirty = true end

  -- ---------------------------------------------------------------- files

  local function encode()
    local t = {string.format("{\n  label = %q,", M.name)}
    if M.light > 0 then t[#t + 1] = "  lightLevel = " .. M.light .. "," end
    if M.redstone then t[#t + 1] = "  emitRedstone = true," end
    if M.button then t[#t + 1] = "  buttonMode = true," end
    if M.ghost then t[#t + 1] = "  collidable = {false, false}," end
    t[#t + 1] = "  shapes = {"
    for look = 1, 2 do
      local was = w.look
      w.look, dirty = look, true
      for _, s in ipairs(boxes()) do t[#t + 1] = string.format("    {%d, %d, %d, %d, %d, %d, texture = %q%s},", s[1], s[2], s[3], s[4], s[5], s[6], s[7], look == 2 and ", state = true" or "") end
      w.look, dirty = was, true
    end
    t[#t + 1] = "  },"
    -- the parts themselves, for this program
    local function put(x)
      if type(x) == "string" then return string.format("%q", x) elseif type(x) ~= "table" then return tostring(x) end
      local l = {}
      for k, y in pairs(x) do l[#l + 1] = (type(k) == "string" and k or "[" .. k .. "]") .. "=" .. put(y) end
      return "{" .. table.concat(l, ",") .. "}"
    end
    t[#t + 1] = "  parts = " .. put(M.looks) .. "\n}"
    return table.concat(t, "\n")
  end
  local function whole(n, a, b, usual) n = tonumber(n) return n and max(a, min(b, floor(n))) or usual end
  local function good(p)
    if type(p) ~= "table" or type(p.o) ~= "table" or not KIND[p.k] then return false end
    p.n = tostring(p.n or KIND[p.k])
    for i = 1, 3 do p.o[i] = whole(p.o[i], -16, 16, 0) end
    if p.k == "thing" then return THING[p.t] and type(p.q) == "table" and type(p.c) == "table" end
    if p.k == "cubes" then return type(p.c) == "table" end
    if type(p.m) ~= "string" then return false end
    if p.k == "plan" then p.t = whole(p.t, 1, 16, 1) return type(p.a) == "table" end
    return type(p.l) == "table" and #p.l > 0
  end
  local function decode(t)
    -- only a table of values: there is nothing in it that could be called
    local f, why = load("return " .. t, "=model", "t", {})
    if not f then return why end
    local ok, d = pcall(f)
    if not ok or type(d) ~= "table" or type(d.shapes) ~= "table" then return "Це не модель" end
    local m = {name = tostring(d.label or ""), light = whole(d.lightLevel, 0, 15, 0), redstone = d.emitRedstone and true or nil, button = d.buttonMode and true or nil, ghost = type(d.collidable) == "table" and d.collidable[1] == false or nil, looks = {{}, {}}}
    if type(d.parts) == "table" then for i = 1, 2 do for _, p in ipairs(type(d.parts[i]) == "table" and d.parts[i] or {}) do if good(p) then table.insert(m.looks[i], p) end end end
    else
      for _, s in ipairs(d.shapes) do
        if type(s) == "table" and #s >= 6 then
          local n = {}
          for i = 1, 6 do n[i] = whole(s[i], 0, 16, 0) end
          for i = 1, 3 do if n[i] > n[i + 3] then n[i], n[i + 3] = n[i + 3], n[i] end end
          local tex = tostring(s.texture or "stone")
          if not tex:find("[:/]") then tex = full(tex) end
          if n[4] > n[1] and n[5] > n[2] and n[6] > n[3] then local l = m.looks[s.state and 2 or 1] l[#l + 1] = {k = "box", n = NAME[tex] or "Брусок", l = {{0, 0, 0, n[4] - n[1], n[5] - n[2], n[6] - n[3]}}, o = {n[1], n[2], n[3]}, m = tex} end
        end
      end
    end
    M, w.i, w.look, w.tool, past, dirty = m, 1, 1, 1, {}, true
  end
  local function file(p) local why = decode(fs.read(fs.home(), p) or "") if why then C.message("Не відкрилось", why) end C.draw(w) end
  function w:receive(a) if type(a) == "table" and a.path then file(a.path) end end

  local function start()
    local a = printer()
    if not a then C.message("Принтера немає", "Постав 3D-принтер OpenComputers поруч, під'єднай кабелем або бездротовим мостом") return end
    local shapes = {}
    for look = 1, 2 do local was = w.look w.look, dirty = look, true shapes[look] = boxes() w.look, dirty = was, true end
    -- a click changes nothing when both looks are the same
    local same = #shapes[1] == #shapes[2]
    for i, s in ipairs(shapes[1]) do for k = 1, 7 do same = same and s[k] == shapes[2][i][k] end end
    if same or not w.turns then shapes[2] = {} end
    if #shapes[1] == 0 then C.message("Друкувати нічого", "У моделі ще немає жодної деталі") return end
    local most = select(2, pcall(invoke, a, "getMaxShapeCount"))
    most = tonumber(most) or 128
    local name, n = M.name ~= "" and M.name or "Модель", w.big
    local l, over = {}, 0
    for by = 0, n - 1 do for bz = 0, n - 1 do for bx = 0, n - 1 do
      -- the piece of the model that falls into this block
      local q = {name = n == 1 and name or string.format("%s %d-%d-%d", unicode.sub(name, 1, 16), by + 1, bz + 1, bx + 1), count = w.count, light = M.light, redstone = M.redstone, button = M.button, ghost = M.ghost, shapes = {{}, {}}}
      for look = 1, 2 do
        for _, s in ipairs(shapes[look]) do
          local t, at = {}, {bx * 16, by * 16, bz * 16}
          for i = 1, 3 do t[i], t[i + 3] = max(0, s[i] * n - at[i]), min(16, s[i + 3] * n - at[i]) end
          if t[4] > t[1] and t[5] > t[2] and t[6] > t[3] then t[7] = s[7] table.insert(q.shapes[look], t) end
        end
        over = max(over, #q.shapes[look])
      end
      if #q.shapes[1] > 0 then l[#l + 1] = q end
    end end end
    if over > most then C.message("Забагато брусків", string.format("Модель складається з %d брусків, а принтер бере %d в один блок. Менше дрібних деталей різного кольору, і все вийде", over, most // 1)) return end
    for _, q in ipairs(l) do queue[#queue + 1] = q end
    C.notify("3D-принтер", n == 1 and "Друкую: " .. name or string.format("Друкую %d блоків. У назві: поверх, ряд, місце", #l), "print3d")
    C.jobs.maker()
    C.draw(w)
  end

  -- ---------------------------------------------------------------- the camera: the same numbers as in the card

  local FAR = 70
  local cam
  local function aim(x, y, width, height, mx, my, zoom) cam = {x = x, y = y, w = width, h = height, mx = mx, my = my, zoom = zoom, cy = math.cos(w.yaw), sy = math.sin(w.yaw), cp = math.cos(w.pitch), sp = math.sin(w.pitch)} end
  local function P(px, py, pz)
    local x, y, z = px - 8, py - 6, pz - 8
    local X, Z = x * cam.cy - z * cam.sy, x * cam.sy + z * cam.cy
    local Y, D = y * cam.cp + Z * cam.sp, Z * cam.cp - y * cam.sp
    local k = cam.zoom * FAR / (FAR + D)
    return cam.x + cam.mx + X * k, cam.y + cam.my - Y * k, D
  end
  local function ray(sx, sy)
    local function back(X, Y, D) local y, Z = Y * cam.cp - D * cam.sp, Y * cam.sp + D * cam.cp return X * cam.cy + Z * cam.sy + 8, y + 6, -X * cam.sy + Z * cam.cy + 8 end
    local ax, ay, az = back(0, 0, -FAR)
    local bx, by, bz = back((sx - cam.x - cam.mx) / cam.zoom, (cam.my - sy + cam.y) / cam.zoom, 0)
    return {ax, ay, az}, {bx - ax, by - ay, bz - az}
  end
  -- the first cube on the way: x, y, z and the side as a step out of it; the floor when there is none
  local function hit(sx, sy, top)
    local o, d = ray(sx, sy)
    for i = 1, 3 do if abs(d[i]) < 1e-9 then d[i] = 1e-9 end end
    local lim = {N, min(N, top or N), N}
    local near, far, side = 0, 1e9, 2
    for i = 1, 3 do local a, b = -o[i] / d[i], (lim[i] - o[i]) / d[i] if min(a, b) > near then near, side = min(a, b), i end far = min(far, max(a, b)) end
    if near < far then
      local c, t = {}, {}
      for i = 1, 3 do
        c[i] = i == side and (d[i] > 0 and 0 or lim[i] - 1) or max(0, min(lim[i] - 1, floor(o[i] + d[i] * near)))
        t[i] = (c[i] + (d[i] > 0 and 1 or 0) - o[i]) / d[i]
      end
      while true do
        local q = idx(c[1], c[2], c[3])
        if G[q] then local n = {0, 0, 0} n[side] = d[side] > 0 and -1 or 1 return {x = c[1], y = c[2], z = c[3], n = n, i = O[q], at = q} end
        side = t[1] < t[2] and (t[1] < t[3] and 1 or 3) or t[2] < t[3] and 2 or 3
        c[side] = c[side] + (d[side] > 0 and 1 or -1)
        if c[side] < 0 or c[side] >= lim[side] then break end
        t[side] = t[side] + abs(1 / d[side])
      end
    end
    local k = -o[2] / d[2]
    local fx, fz = floor(o[1] + d[1] * k), floor(o[3] + d[3] * k)
    if k > 0 and fx >= 0 and fz >= 0 and fx < N and fz < N then return {x = fx, y = -1, z = fz, n = {0, 1, 0}, floor = true} end
  end
  local function level(sx, sy, y) local o, d = ray(sx, sy) local k = (y - o[2]) / (abs(d[2]) < 1e-9 and 1e-9 or d[2]) return o[1] + d[1] * k, o[3] + d[3] * k end

  -- the cubes that a brush covers
  local function brush(h)
    local rub, q, l = w.tool > 2, w.size, {}
    local a, o = rub and {h.x, h.y, h.z} or {h.x + h.n[1], h.y + h.n[2], h.z + h.n[3]}, {}
    for i = 1, 3 do local s = rub and -h.n[i] or h.n[i] o[i] = s > 0 and a[i] or s < 0 and a[i] - q + 1 or a[i] - q // 2 end
    for y = o[2], o[2] + q - 1 do for z = o[3], o[3] + q - 1 do for x = o[1], o[1] + q - 1 do
      if inb(x, y, z) then l[#l + 1] = {x, y, z} if w.mirror and x ~= 15 - x then l[#l + 1] = {15 - x, y, z} end end
    end end end
    return l
  end
  local function dab(h)
    if not h or w.tool > 2 and h.floor then return end
    for _, c in ipairs(brush(h)) do
      local q = idx(c[1], c[2], c[3])
      if w.tool == 2 then
        local p = sel()
        if p.o[1] ~= 0 or p.o[2] ~= 0 or p.o[3] ~= 0 then bake(p) end
        p.c[q] = w.m
        G[q], O[q] = w.m, w.i
      else
        local p = parts()[O[q] or 0]
        if p then
          -- whatever is rubbed or painted turns into cubes
          if p.k ~= "cubes" or p.o[1] ~= 0 or p.o[2] ~= 0 or p.o[3] ~= 0 then bake(p) end
          if w.tool == 3 then p.c[q] = nil else p.c[q] = w.m end
        end
      end
    end
    dirty = true
  end

  -- ---------------------------------------------------------------- painting

  local CELL, handles = 20, {}
  local function line(a, b, c, t, al) v.line(floor(a[1] + 0.5), floor(a[2] + 0.5), floor(b[1] + 0.5), floor(b[2] + 0.5), c, t or 2, al) end
  local function at3(...) local x, y = P(...) return {x, y} end
  local function sides(b, f)
    for i = 1, 3 do for hi = 0, 1 do
      local m = {b[1] + b[4] / 2, b[2] + b[5] / 2, b[3] + b[6] / 2}
      m[i] = b[i] + hi * b[i + 3]
      local _, _, D = P(m[1], m[2], m[3])
      local e = {m[1], m[2], m[3]}
      e[i] = e[i] + (hi == 1 and 0.01 or -0.01)
      local _, _, E = P(e[1], e[2], e[3])
      if E < D then f(i, hi, m) end
    end end
  end
  local function frame(b, c, t)
    sides(b, function(i, hi)
      local u, q, l = i % 3 + 1, (i + 1) % 3 + 1, {}
      for _, k in ipairs {{0, 0}, {1, 0}, {1, 1}, {0, 1}} do local m = {} m[i] = b[i] + hi * b[i + 3] m[u] = b[u] + k[1] * b[u + 3] m[q] = b[q] + k[2] * b[q + 3] l[#l + 1] = at3(m[1], m[2], m[3]) end
      for k = 1, 4 do line(l[k], l[k % 4 + 1], c, t) end
    end)
  end
  local function stage(self, x, y, width, height)
    local plan = self.tool == 5 and not self.printing
    v.fill(x, y, width, height, self.printing and 0x1C1A20 or 0x2C2832)
    local zoom = self.zoom * min(width / 700, height / 650) * (plan and 0.66 or 1)
    aim(x, y, width, height, (plan and width * 0.75 or width / 2) // 1, (height * 0.555) // 1, zoom)
    -- the table it stands on
    for i = 0, 16 do local al = i % 4 == 0 and 0.25 or 0.09 line(at3(i, 0, 0), at3(i, 0, 16), 0xFFFFFF, 1, al) line(at3(0, 0, i), at3(16, 0, i), 0xFFFFFF, 1, al) end
    local cur = not self.printing and self.tool == 1 and sel()
    local b = cur and bounds(cur)
    if b and b[2] > 0 then
      local l = {}
      for _, k in ipairs {{0, 0}, {1, 0}, {1, 1}, {0, 1}} do local q = at3(b[1] + k[1] * b[4], 0, b[3] + k[2] * b[6]) l[#l + 1] = q[1] // 1 l[#l + 1] = q[2] // 1 end
      v.polygon(0xFFB35C, 0.2, table.unpack(l))
    end
    local top = self.printing and self.slice or self.tool > 1 and self.tool < 5 and self.cut or 16
    if next(G) then v.cubes(x, y, width, height, self.yaw, self.pitch, zoom, 8, 6, 8, packed(), top, self.tool > 1 and self.tool < 5 and not self.printing, cam.mx, cam.my) end
    handles = {}
    if b then
      frame(b, 0xFFB35C, 2)
      local tx, ty = P(b[1] + b[4] / 2, b[2] + b[5], b[3] + b[6] / 2)
      local ex, ey = P(b[1] + b[4] / 2, b[2] + b[5] + 1, b[3] + b[6] / 2)
      tx, ty = tx // 1, ty // 1
      v.line(tx, ty - 14, tx, ty - 58, 0x6FE07A, 4)
      v.polygon(0x6FE07A, 1, tx, ty - 76, tx - 11, ty - 57, tx + 11, ty - 57)
      handles[1] = {lift = true, i = 2, hx = tx, hy = ty - 64, dx = ex - tx, dy = ey - ty}
      if cur.k == "box" and #cur.l == 1 or cur.k == "plan" then
        sides(b, function(i, hi, m)
          if cur.k == "plan" and i ~= 2 then return end
          local sx, sy = P(m[1], m[2], m[3])
          m[i] = m[i] + (hi == 1 and 1 or -1)
          local qx, qy = P(m[1], m[2], m[3])
          if abs(qx - sx) + abs(qy - sy) < 4 then return end
          v.circle(sx // 1, sy // 1, 10, 0x2C2832)
          v.circle(sx // 1, sy // 1, 7, 0xFFFFFF)
          handles[#handles + 1] = {i = i, hi = hi, hx = sx, hy = sy, dx = qx - sx, dy = qy - sy}
        end)
      end
      if self.drag and self.drag.saved then
        local h = self.drag.h
        local t = h and (h.lift and "Висота над підлогою: " .. b[2] // 1 or ({"Ширина", "Висота", "Глибина"})[h.i] .. ": " .. b[h.i + 3] // 1) or string.format("Місце: %d, %d", b[1], b[3])
        local tw = v.textWidth(t, 15, "bold")
        v.fill(tx - tw / 2 - 10, ty - 112, tw + 20, 28, 0x17131A, 0.9, 7)
        v.text(tx - tw / 2, ty - 107, t, 0xF1E9E2, 15, "bold")
      end
    end
    local h = self.over
    if h and self.tool > 1 and self.tool < 5 and not self.printing and not (self.tool > 2 and h.floor) then
      local a, z = {99, 99, 99}, {-1, -1, -1}
      for _, c in ipairs(brush(h)) do if not self.mirror or c[1] // 8 == (h.x + h.n[1]) // 8 then for i = 1, 3 do a[i], z[i] = min(a[i], c[i]), max(z[i], c[i] + 1) end end end
      if a[1] < 99 then frame({a[1], a[2], a[3], z[1] - a[1], z[2] - a[2], z[3] - a[3]}, self.tool == 3 and 0xFF8A78 or 0xFFFFFF, 2) end
    end
    if plan and sel() then
      local p = sel()
      CELL = min(24, (width / 2 - 36) // 16, (height - 130) // 16)
      local gx, gy = x + 20, y + (height - CELL * 16) // 2
      self.grid = {gx, gy, CELL * 16, CELL * 16}
      v.fill(gx - 8, gy - 8, CELL * 16 + 16, CELL * 16 + 16, 0x221E27, 1, 8)
      -- what lies on this height already
      for z = 0, 15 do
        local from
        for q = 0, 16 do
          local on = false
          if q < 16 then for _, Y in ipairs {max(0, p.o[2] - 1), p.o[2]} do local k = idx(q, Y, z) if G[k] and O[k] ~= self.i then on = true end end end
          if on and not from then from = q elseif from and not on then v.fill(gx + from * CELL, gy + z * CELL, (q - from) * CELL, CELL, 0xFFFFFF, 0.1) from = nil end
        end
        from = nil
        for q = 0, 16 do
          local on = q < 16 and p.a[z * 16 + q]
          if on and not from then from = q elseif from and not on then v.fill(gx + from * CELL, gy + z * CELL, (q - from) * CELL, CELL, theme.accent) from = nil end
        end
      end
      for i = 0, 16 do local al = i % 4 == 0 and 0.28 or 0.1 v.line(gx + i * CELL, gy, gx + i * CELL, gy + CELL * 16, 0xFFFFFF, 1, al) v.line(gx, gy + i * CELL, gx + CELL * 16, gy + i * CELL, 0xFFFFFF, 1, al) end
      v.text(gx, gy - 36, C.fit("План зверху: " .. p.n, CELL * 16, 16, "bold"), 0xF1E9E2, 16, "bold")
      v.text(x + width * 0.62, gy - 36, "Уся модель", 0xF1E9E2, 16, "bold")
    else self.grid = nil end
    if self.look == 2 then
      local t = "Це другий вигляд: блок стане таким, коли по ньому клацнути"
      local tw = v.textWidth(t, 14, "bold")
      v.fill(x + (width - tw) // 2 - 12, y + 10, tw + 24, 28, theme.accent, 1, 8)
      v.text(x + (width - tw) // 2, y + 15, t, 0xFFFFFF, 14, "bold")
    end
    v.text(x + 16, y + height - 26, self.printing and "Шар " .. self.slice .. " з 16" or HINTS[self.tool], 0xC9BFCA, 14)
  end

  local function turn(p)
    save()
    local u = bounds(p)
    if not u then return end
    if p.k == "thing" then p.turn = (p.turn + 1) % 4
    elseif p.k == "box" then local l = {} for i, b in ipairs(p.l) do l[i] = {u[6] - (b[3] + p.o[3] - u[3]) - b[6], b[2], b[1] + p.o[1] - u[1], b[6], b[5], b[4]} end p.l = l p.o[1], p.o[3] = u[1], u[3]
    elseif p.k == "plan" then local a = {} for i in pairs(p.a) do a[i % 16 * 16 + 15 - i // 16] = true end p.a = a
    else local c = {} for i, m in pairs(p.c) do c[idx(15 - i // 16 % 16, i // 256, i % 16)] = m end p.c = c end
    local n = bounds(p)
    p.o[1], p.o[3] = p.o[1] + floor(u[1] + (u[4] - n[4]) / 2 + 0.5) - n[1], p.o[3] + floor(u[3] + (u[6] - n[6]) / 2 + 0.5) - n[3]
    dirty = true
  end

  local function materials(p, now, set)
    p.head("Матеріал: " .. (NAME[now] or now:match("([^/]*)$")))
    p.button(w.found and "Усі знайдені: " .. #w.found .. ". Шукати ще" or "Пошук серед усіх блоків гри", function()
      C.ask {title = "Матеріал", text = "Назва блока або її частина. Є блоки всіх модів, наприклад «мідь», «мармур», «скло»:", input = "", ok = "Шукати", done = function(t)
        if t == "" then w.found = false C.draw(w) return end
        C.blocks = function(_, lines)
          w.found = {}
          for n, tex, item in lines:gmatch("([^\t\n]*)\t([^\t\n]*)\t([^\n]*)") do w.found[#w.found + 1] = {n, tex, item} NAME[tex], ITEM[tex] = NAME[tex] or n, item end
          if #w.found == 0 then w.found = false C.notify("3D-принтер", "Такого блока не знайшлося", "print3d") end
          C.draw(w)
        end
        C.monitor("findBlocks", C.user() or "", t)
      end}
    end)
    if w.found then p.button("Назад до звичайних", function() w.found = false end) end
    local l = {}
    for i, m in ipairs(w.found or USUAL) do if i <= 60 then l[i] = {m[2], m[3]} end end
    p.squares(l, now, function(t) w.m = t set(t) end, 6)
  end

  function w:paint(x, y, width, height)
    height = height - 12
    redo()
    v.fill(x, y, width, height, theme.window)
    v.fill(x, y + height - 12, width, 24, theme.window, 1, 12)
    local lx, rx, rw = x + 16, x + width - 262, 246
    local sx, sw = x + 188, width - 188 - 278
    local bar = y + 46
    self.at = {sx, bar, sw, height - 46}
    for i, t in ipairs {"1. Модель", "2. Друк"} do
      local on = (self.printing and 2 or 1) == i
      C.press(self, x + width - 262 + (i - 1) * 126, y + 8, 120, 31, t, function() self.printing, self.slice, self.over = i == 2, 16, nil if i == 2 then self.tool = 1 end C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    local bx = lx
    for _, q in ipairs {{"Відкрити", function(_, mx, my)
      local ax, ay = C.at(self, mx, my)
      local home, l = fs.home(), {}
      if home and invoke(home, "isDirectory", "models") then for _, n in ipairs(invoke(home, "list", "models") or {}) do if n:find("%.3dm$") and #l < 16 then l[#l + 1] = {(n:gsub("%.3dm$", "")), function() file("models/" .. n) end} end end end
      if #l == 0 then C.message("Моделей немає", "Збережені моделі лежать у папці models. Туди ж можна покласти чужі файли .3dm") else C.popup(ax, ay, l) end
    end}, {"Зберегти", function()
      C.ask {title = "Зберегти модель", text = "Назва:", input = M.name, done = function(t)
        t = t:gsub("[/\\:*?\"<>|\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if t == "" then return end
        M.name = t
        local ok, why = fs.write(fs.home(), "models/" .. t .. ".3dm", encode())
        if ok then C.notify("Модель збережено", "models/" .. t .. ".3dm", "files") else C.message("Не збереглося", why) end
        C.draw(self)
      end}
    end}, {"Нова", function() save() M = {name = "", light = 0, looks = {{}, {}}} self.i, self.look, self.tool, dirty = 1, 1, 1, true C.draw(self) end}, {"Скасувати", function() undo() C.draw(self) end}, {"На голограму", function()
      if not component.list("hdhologram", true)() then C.message("Голограма", "HD-проєктора голограм не видно") return end
      fs.write(fs.home(), "coffee/holo.txt", "model=" .. packed() .. "\n")
      C.settings.holomodel, C.settings.hdholo = "coffee/holo.txt", "model"
      C.saveSettings()
      pcall(invoke, component.list("hdhologram", true)(), "show", "model", "", packed())
      C.notify("Голограма", "Модель уже світиться над проєктором", "holo")
    end}} do
      local tw = v.textWidth(q[1], 15) + 26
      C.press(self, bx, y + 8, tw, 31, q[1], q[2], theme.title, theme.text)
      bx = bx + tw + 6
    end
    v.text(bx + 10, y + 15, C.fit(M.name == "" and "Без назви" or M.name, max(20, x + width - 280 - bx), 15), theme.dim, 15)
    stage(self, sx, bar, sw, height - 46)
    v.clip()

    local l, p = C.panel(self, lx, bar + 4, 152, height - 58, "left"), sel()
    if self.printing then
      l.words("Модель нарізана на шари. Повзунок праворуч показує кожен.")
      l.done()
      local r = C.panel(self, rx, bar + 4, rw, height - 58, "right")
      local n = #boxes()
      local vol, area = 0, 0
      for _, s in ipairs(boxes()) do local a, b, c = s[4] - s[1], s[5] - s[2], s[6] - s[3] vol, area = vol + a * b * c, area + 2 * (a * b + b * c + a * c) end
      local many = self.count * self.big ^ 3
      r.slider("Перегляд шарів", self.slice, 1, 16, function(k) self.slice = floor(k + 0.5) end)
      r.button(M.name == "" and "Назва: немає" or "Назва: " .. M.name, function() C.ask {title = "Назва блока", text = "Як він зватиметься в інвентарі (до 24 літер):", input = M.name, done = function(t) M.name = unicode.sub(t, 1, 24) C.draw(self) end} end)
      r.step("Копій", self.count, function(k) self.count = k end, 1, 64)
      r.pick("Розмір у світі", {{1, "1 блок"}, {2, "2 × 2 × 2 блоки"}, {3, "3 × 3 × 3 блоки"}}, self.big, function(k) self.big = k end)
      if self.big > 1 then r.words("Модель сама розріжеться. У назві кожного шматка: поверх, ряд, місце.") end
      r.head("Що вміє блок")
      r.step("Світіння", M.light, function(k) M.light = k end, 0, 15)
      r.switch("Сигнал редстоуну", M.redstone, function(on) M.redstone = on or nil end)
      r.switch("Сам вимикається", M.button, function(on) M.button = on or nil end)
      r.switch("Можна пройти крізь", M.ghost, function(on) M.ghost = on or nil end)
      if #M.looks[2] > 0 then
        r.switch("Міняється від клацання", self.turns, function(on) self.turns = on end)
        r.words(not self.turns and "У моделі є другий вигляд, але блок його не матиме: клац нічого не змінить." or "Клацнеш по блоку або даси редстоун, і він стане таким, як у вкладці «Після клацання». Ще раз, і повернеться.")
      end
      r.head("Піде на друк")
      r.words(string.format("Брусків: %d. Хамелій: %d. Барвники: %d.", n, math.ceil(max(1, vol // 2) * (M.ghost and 2 or 1) * many / 2000), math.ceil(max(1, area // 6) * many / 5000)))
      local a = printer()
      if not a then r.words("3D-принтера не видно. Постав його поруч, під'єднай кабелем або бездротовим мостом.")
      else
        local ok, st, part = pcall(invoke, a, "status")
        if ok and st == "busy" then r.words("Друкую" .. (tonumber(part) and string.format(", %d%%", floor(part > 1 and part or part * 100)) or "") .. (#queue > 0 and ". Ще в черзі: " .. #queue or "")) else r.words("Принтер вільний") end
      end
      r.button("Друкувати", start, true, 40)
      if #queue > 0 then r.button("Скасувати чергу", function() queue = {} end) end
      r.done()
      return
    end
    l.head("Інструмент")
    for i, t in ipairs(TOOLS) do l.button(t, function() self.tool, self.over = i, nil end, self.tool == i, 30) end
    if self.tool > 1 and self.tool < 5 then
      l.head("Пензель")
      local q = {}
      for i, n in ipairs {1, 2, 4} do q[i] = {tostring(n), function() self.size = n end, self.size == n} end
      l.line(q)
      l.button("Дзеркало", function() self.mirror = not self.mirror end, self.mirror, 30)
    end
    if self.tool == 5 then
      l.head("Чим малювати")
      for i, t in ipairs {"Олівець", "Прямокутник", "Коло", "Гумка"} do l.button(t, function() self.pen = i end, self.pen == i, 30) end
      l.head("План")
      l.button("Симетрія", function() save() for i = 0, 255 do if p.a[i] then p.a[i // 16 * 16 + 15 - i % 16] = true end end dirty = true end, false, 30)
      l.button("Лише контур", function()
        save()
        local a = copy(p.a)
        for z = 1, 14 do for q = 1, 14 do local i = z * 16 + q if a[i] and a[i - 1] and a[i + 1] and a[i - 16] and a[i + 16] then p.a[i] = nil end end end
        dirty = true
      end, false, 30)
      l.button("Очистити", function() save() p.a = {} dirty = true end, false, 30)
    else
      l.head("Додати")
      local function choose(list, f) return function(mx, my) local ax, ay = C.at(self, mx, my) local m = {} for _, q in ipairs(list) do m[#m + 1] = {q[1], function() add(f(q), true) self.tool = 1 C.draw(self) end} end C.popup(ax, ay, m) end end
      l.button("Форму…", choose(FORMS, function(q) return {k = "box", n = q[1], l = copy(q[2]), o = {0, 0, 0}, m = self.m} end), false, 30)
      l.button("Готову річ…", choose(THINGS, function(q) return thing(q[1]) end), false, 30)
      l.button("Креслення", function()
        local top = 0
        for i in pairs(G) do top = max(top, i // 256 + 1) end
        add({k = "plan", n = "Креслення", a = {}, o = {0, top > 12 and 0 or top, 0}, t = 3, m = self.m})
        self.tool, self.pen = 5, 2
      end, false, 30)
    end
    l.head("Вигляд блока")
    l.button("Звичайний", function() self.look, self.i, self.tool, dirty = 1, 1, 1, true end, self.look == 1, 30)
    l.button("Після клацання", function()
      if #M.looks[2] == 0 then save() M.looks[2] = copy(M.looks[1]) C.notify("3D-принтер", "Це вигляд після клацання або редстоуну. Зміни в ньому що треба", "print3d") end
      self.look, self.i, self.tool, dirty = 2, 1, 1, true
    end, self.look == 2, 30)
    if self.look == 2 then l.button("Без другого вигляду", function() save() M.looks[2] = {} self.look, dirty = 1, true end, false, 30) end
    l.done()

    local r = C.panel(self, rx, bar + 4, rw, height - 58, "right")
    r.head("Деталі моделі")
    for i, q in ipairs(parts()) do
      r.custom(32, function(cy, click)
        local on = i == self.i
        local m = q.k == "thing" and q.c[1] or q.k == "cubes" and select(2, next(q.c)) or q.m
        if on then v.fill(rx, cy, rw, 30, theme.accent, 0.35, 8) end
        if m and ITEM[m] then v.item(rx + 6, cy + 5, 20, ITEM[m]) else v.fill(rx + 6, cy + 5, 20, 20, theme.line, 1, 5) end
        v.text(rx + 34, cy + 6, C.fit(q.n, rw - 130, 15), theme.text, 15)
        v.text(rx + rw - 8 - v.textWidth(KIND[q.k], 13), cy + 8, KIND[q.k], theme.dim, 13)
        click(rx, cy, rw, 30, function() self.i = i if self.tool == 5 then self.tool = 1 end C.draw(self) end)
      end)
    end
    if #parts() == 0 then r.words("Поки порожньо. Додай щось зліва.") end
    r.gap(6)
    if self.tool > 1 and self.tool < 5 then
      if self.tool ~= 3 then materials(r, self.m, function() end) end
      r.slider("Видно шарів, щоб зазирнути всередину", self.cut, 1, 16, function(k) self.cut = floor(k + 0.5) end)
    elseif p then
      if self.tool == 5 then r.button("Готово, до всієї моделі", function() self.tool = 1 if not next(p.a) then del() end end, true)
      else
        r.line({{"Копія", function() local q = copy(p) add(q) shift(q, 2, 0, 0) dirty = true end}, {"Повернути", function() turn(p) end}, {"Опустити", function() save() rest(p) dirty = true end}, {"Видалити", del}}, 2)
        if p.k == "plan" then r.button("Змінити план", function()
          if p.o[1] ~= 0 or p.o[3] ~= 0 then local a = {} for i in pairs(p.a) do a[(i // 16 + p.o[3]) * 16 + i % 16 + p.o[1]] = true end p.a, p.o[1], p.o[3] = a, 0, 0 end
          self.tool = 5
        end) end
        if p.k == "cubes" then r.button("Додавати кубики сюди", function() self.tool = 2 end) end
      end
      if p.k == "box" and #p.l == 1 then for i, n in ipairs {"Ширина", "Висота", "Глибина"} do r.step(n, p.l[1][i + 3], function(k) save() p.l[1][i + 3] = k dirty = true end, 1, 16) end end
      if p.k == "plan" then
        r.step("Висота від", p.o[2], function(k) save() p.o[2] = min(k, 16 - p.t) dirty = true end, 0, 15)
        r.step("Товщина", p.t, function(k) save() p.t = min(k, 16 - p.o[2]) dirty = true end, 1, 16)
      end
      if p.k == "thing" then
        local t = THING[p.t]
        for _, q in ipairs(t[2]) do
          if q[3] == 0 and q[4] == 1 then r.switch(q[1], p.q[q[2]] == 1, function(on) save() p.q[q[2]] = on and 1 or 0 dirty = true end)
          else r.step(q[1], p.q[q[2]], function(k) save() p.q[q[2]] = k dirty = true end, q[3], q[4]) end
        end
        r.head("Що фарбуємо")
        local q = {}
        for i, c in ipairs(t[3]) do q[i] = {c[1], function() p.part = i end, p.part == i} end
        r.line(q, 2)
        materials(r, p.c[p.part], function(m) save() p.c[p.part] = m dirty = true end)
      elseif p.k ~= "cubes" then materials(r, p.m, function(m) save() p.m = m dirty = true end) end
    end
    r.words("Брусків для принтера: " .. #boxes())
    r.done()
  end

  -- ---------------------------------------------------------------- the mouse

  local function soon() if computer.uptime() - (w.drawnAt or 0) > 0.05 then w.drawnAt = computer.uptime() C.draw(w) end end
  local function cell(x, y) local g = w.grid local a, b = (x - g[1]) // CELL, (y - g[2]) // CELL return max(0, min(15, a)) // 1, max(0, min(15, b)) // 1 end
  local function shape(a, o, x, z)
    local x0, x1, z0, z1 = min(o[1], x), max(o[1], x), min(o[2], z), max(o[2], z)
    for k = z0, z1 do for i = x0, x1 do
      local r, q = (x1 - x0 + 1) / 2, (z1 - z0 + 1) / 2
      if w.pen ~= 3 or ((i + 0.5 - x0 - r) / r) ^ 2 + ((k + 0.5 - z0 - q) / q) ^ 2 <= 1.02 then a[k * 16 + i] = true end
    end end
  end
  function w:down(x, y, b)
    if not self.at or not C.inside(x, y, self.at) then return end
    self.over = nil
    if b ~= 1 and not self.printing then
      if self.tool == 1 then
        for _, h in ipairs(handles) do if abs(x - h.hx) < 17 and abs(y - h.hy) < 17 then self.drag = {h = h, x = x, y = y, p = copy(sel())} return end end
        local h = hit(x, y)
        if h and not h.floor then
          self.i = h.i
          local lx, lz = level(x, y, h.y + 0.5)
          self.drag = {y = h.y + 0.5, lx = lx, lz = lz, p = copy(sel())}
          C.draw(self)
          return
        end
      elseif self.tool == 5 then
        if self.grid and C.inside(x, y, self.grid) then
          save()
          local a, z = cell(x, y)
          local p = sel()
          self.stroke = {o = {a, z}, was = copy(p.a)}
          if self.pen == 1 then p.a[z * 16 + a] = true elseif self.pen == 4 then p.a[z * 16 + a] = nil else shape(p.a, {a, z}, a, z) end
          dirty = true
          C.draw(self)
          return
        end
      else
        local h = hit(x, y, self.cut)
        if h and not (self.tool > 2 and h.floor) then
          save()
          if self.tool == 2 and not (sel() and sel().k == "cubes") then local l = parts() l[#l + 1] = {k = "cubes", n = "Кубики", c = {}, o = {0, 0, 0}} self.i = #l end
          -- the stroke goes over the model as it was when it began
          self.stroke = {last = h.x .. h.y .. h.z, g = copy(G), o = copy(O)}
          dab(h)
          C.draw(self)
          return
        end
      end
    end
    self.from = {x, y, self.yaw, self.pitch}
  end
  function w:move(x, y)
    if C.slide(self, x) then return end
    local f, d, s = self.from, self.drag, self.stroke
    if f then self.yaw, self.pitch = f[3] + (x - f[1]) * 0.008, max(0.12, min(1.45, f[4] + (y - f[2]) * 0.008)) soon()
    elseif d then
      local p = copy(d.p)
      if d.h then
        local h = d.h
        local k = floor(((x - d.x) * h.dx + (y - d.y) * h.dy) / (h.dx * h.dx + h.dy * h.dy) + 0.5)
        if h.lift then shift(p, 0, k, 0)
        elseif p.k == "plan" then
          local t = p.t
          p.t = max(1, min(h.hi == 1 and 16 - p.o[2] or t + p.o[2], t + k))
          if h.hi == 0 then p.o[2] = p.o[2] - (p.t - t) end
        else
          local b, i = p.l[1], h.i
          local t = b[i + 3]
          b[i + 3] = max(1, min(h.hi == 1 and 16 - p.o[i] - b[i] or t + p.o[i] + b[i], t + k))
          if h.hi == 0 then p.o[i] = p.o[i] - (b[i + 3] - t) end
        end
      else
        local lx, lz = level(x, y, d.y)
        shift(p, floor(lx - d.lx + 0.5), 0, floor(lz - d.lz + 0.5))
      end
      local q, a, b = sel(), bounds(p), bounds(sel())
      local same = true
      for i = 1, 6 do if a and b and a[i] ~= b[i] then same = false end end
      if not same then
        if not d.saved then d.saved = true for k in pairs(q) do q[k] = nil end for k, z in pairs(copy(d.p)) do q[k] = z end save() end
        parts()[self.i] = p
        dirty = true
        soon()
      end
    elseif s then
      if self.tool == 5 then
        local a, z = cell(x, y)
        if a == s.lx and z == s.lz then return end
        s.lx, s.lz = a, z
        local p = sel()
        if self.pen == 1 then p.a[z * 16 + a] = true elseif self.pen == 4 then p.a[z * 16 + a] = nil else p.a = copy(s.was) shape(p.a, s.o, a, z) end
        dirty = true
        soon()
      else
        local g, o = G, O
        G, O = s.g, s.o
        local h = hit(x, y, self.cut)
        G, O = g, o
        local k = h and h.x .. " " .. h.y .. " " .. h.z .. " " .. h.n[1] .. h.n[2] .. h.n[3]
        if h and k ~= s.last then s.last = k redo() dab(h) soon() end
      end
    elseif not self.printing and self.tool > 1 and self.tool < 5 and self.at and C.inside(x, y, self.at) then
      local h = hit(x, y, self.cut)
      local k = h and h.x .. " " .. h.y .. " " .. h.z .. " " .. h.n[1] .. h.n[2] .. h.n[3]
      if k ~= self.overAt then self.overAt, self.over = k, h soon() end
    end
  end
  function w:up()
    local had = self.drag or self.stroke or self.from or self.held_
    self.drag, self.stroke, self.from, self.held_ = nil, nil, nil, nil
    -- parts that have nothing left in them
    local l = parts()
    for i = #l, 1, -1 do if l[i].k == "cubes" and not next(l[i].c) then table.remove(l, i) if self.i >= i then self.i = max(1, self.i - 1) end dirty = true end end
    if had then C.draw(self) end
  end
  function w:scroll(d, mx)
    if C.turn(self, d, mx) then return end
    self.zoom = max(9, min(70, self.zoom * (d > 0 and 1.1 or 0.91)))
    C.draw(self)
  end
  function w:key(k, mods)
    if k == 90 and (mods or 0) // 2 % 2 == 1 then undo() C.draw(self) return end
    local p = sel()
    if self.printing or self.tool ~= 1 or not p then return end
    local d = ({[262] = {1, 0}, [263] = {-1, 0}, [265] = {0, 1}, [264] = {0, -1}})[k]
    if d then
      -- the way it looks on the screen
      local a = floor(self.yaw / (math.pi / 2) + 0.49) * math.pi / 2
      local c, s = floor(math.cos(a) + 0.5), floor(math.sin(a) + 0.5)
      save()
      shift(p, d[1] * c + d[2] * s, 0, -d[1] * s + d[2] * c)
    elseif k == 266 or k == 267 then save() shift(p, 0, k == 266 and 1 or -1, 0)
    elseif k == 261 then del()
    else return end
    dirty = true
    C.draw(self)
  end
  if type(arg) == "table" and arg.path then file(arg.path) end
  return w
end}
