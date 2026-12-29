-- CoffeeOS
local component, computer, unicode = component, computer, unicode

local card = component.list("hdvideo", true)()
if not card then error("CoffeeOS needs an HD graphics card and an HD monitor", 0) end
local v = component.proxy(card)
local invoke = component.invoke

local VERSION = "2.60"
local W, H, generation
-- the bottom of the cards on the right; the window that fills the screen, and what ends that
local cover = {cards = 0}
local theme = {}
local DARK = {panel = 0x1C1A1E, window = 0x26242A, title = 0x322F37, field = 0x1A191D, text = 0xF1ECE6, dim = 0xA59D96, line = 0x45404A, red = 0xE5534B, green = 0x4FB477, blue = 0x4C8DDE, light = false}
local LIGHT = {panel = 0xECE8E3, window = 0xF7F4F0, title = 0xE5DFD8, field = 0xFFFFFF, text = 0x2A2624, dim = 0x7A716A, line = 0xCFC7BE, red = 0xD23F37, green = 0x2E9259, blue = 0x2F6FC4, light = true}
local BAR, TITLE = 52, 38
local M = 26                -- room for the shadow around a window

local windows = {}          -- from the bottom to the top
local apps = {}
local menu, drag, focus, resize, popup
local showLock
local running, reboot = true, false
local message, notify
local icon = function() end

-- ------------------------------------------------------------------ helpers

local function inside(x, y, r) return r and x >= r[1] and y >= r[2] and x < r[1] + r[3] and y < r[2] + r[4] end

local function middle(x, y, w, h, text, color, size, font)
  size = size or 16
  v.text(x + (w - v.textWidth(text, size, font)) / 2, y + (h - size * 1.2) / 2, text, color, size, font)
end

local function button(x, y, w, h, text, color, textColor)
  v.fill(x, y, w, h, color or theme.accent, 1, 9)
  if not textColor then textColor = (color == theme.title or color == theme.field or color == theme.line) and theme.text or 0xFFFFFF end
  middle(x, y, w, h, text, textColor, 16, "bold")
end

-- the clickable parts a window has drawn
local function hit(w, x, y, width, h, f) w.hits[#w.hits + 1] = {x, y, width, h, f = f} end
local function press(w, x, y, width, h, text, f, color, textColor)
  button(x, y, width, h, text, color, textColor)
  hit(w, x, y, width, h, f)
end

-- ------------------------------------------------------------------ disks

local fs = {}

function fs.disks()
  local tmp, list = computer.tmpAddress(), {}
  for a in component.list("filesystem", true) do
    if a ~= tmp then
      local label = invoke(a, "getLabel")
      local ro = invoke(a, "isReadOnly")
      list[#list + 1] = {address = a, readOnly = ro, name = label and label ~= "" and label or (ro and "Дискета " or "Диск ") .. a:sub(1, 4)}
    end
  end
  table.sort(list, function(x, y) if x.readOnly ~= y.readOnly then return y.readOnly end return x.address < y.address end)
  return list
end

-- where settings and notes are kept
function fs.home()
  local boot = computer.getBootAddress()
  if boot and component.type(boot) == "filesystem" and not invoke(boot, "isReadOnly") then return boot end
  local d = fs.disks()[1]
  return d and not d.readOnly and d.address or nil
end

function fs.read(d, name)
  if not d or not invoke(d, "exists", name) or invoke(d, "isDirectory", name) then return nil, "Файл не знайдено" end
  local f, why = invoke(d, "open", name, "r")
  if not f then return nil, tostring(why) end
  local t = {}
  while true do
    local p = invoke(d, "read", f, 4096)
    if not p then break end
    t[#t + 1] = p
  end
  invoke(d, "close", f)
  return table.concat(t)
end

-- what lies in a folder of the main disk
function fs.names(dir)
  local t = {}
  if fs.home() and invoke(fs.home(), "exists", dir) then for _, n in ipairs(invoke(fs.home(), "list", dir) or {}) do t[n] = true end end
  return t
end
function fs.write(d, name, text)
  if not d then return false, "Немає диска для запису" end
  if invoke(d, "isReadOnly") then return false, "Цей диск лише для читання" end
  local dir = name:match("^(.*)/[^/]*$")
  if dir and dir ~= "" and not invoke(d, "exists", dir) then invoke(d, "makeDirectory", dir) end
  local f, why = invoke(d, "open", name, "w")
  if not f then return false, tostring(why) end
  for i = 1, #text, 2048 do
    local ok, done = pcall(invoke, d, "write", f, text:sub(i, i + 2047))
    if not ok or not done then invoke(d, "close", f) return false, "На диску немає місця" end
  end
  invoke(d, "close", f)
  return true
end

function fs.copy(from, a, to, b)
  if invoke(from, "isDirectory", a) then
    if not invoke(to, "exists", b) then invoke(to, "makeDirectory", b) end
    for _, n in ipairs(invoke(from, "list", a) or {}) do
      n = n:gsub("/$", "")
      local ok, why = fs.copy(from, a .. "/" .. n, to, b .. "/" .. n)
      if not ok then return false, why end
    end
    return true
  end
  local text, why = fs.read(from, a)
  if not text then return false, why end
  return fs.write(to, b, text)
end

-- what is deleted stays in the bin for a while: coffee/bin/<number>, and a list of where it was
fs.bin = {}
local BIN, LIST = "coffee/bin/", "coffee/bin.txt"
function fs.bin.list()
  local l = {}
  for id, dir, path in (fs.read(fs.home(), LIST) or ""):gmatch("(%d+)\t(%d)\t([^\n]+)") do l[#l + 1] = {id = tonumber(id), dir = dir == "1", path = path, name = path:match("([^/]*)$")} end
  return l
end
local function keepBin(l)
  local t = {}
  for i, q in ipairs(l) do t[i] = q.id .. "\t" .. (q.dir and 1 or 0) .. "\t" .. q.path end
  return fs.write(fs.home(), LIST, table.concat(t, "\n"))
end
function fs.bin.clear(q)
  local d, l = fs.home(), {}
  for _, o in ipairs(fs.bin.list()) do if not q or o.id == q.id then invoke(d, "remove", BIN .. o.id) else l[#l + 1] = o end end
  keepBin(l)
end
function fs.bin.put(path)
  local d, l = fs.home(), fs.bin.list()
  local id = 1
  for _, q in ipairs(l) do id = math.max(id, q.id + 1) end
  local dir = invoke(d, "isDirectory", path)
  if not invoke(d, "exists", BIN) then invoke(d, "makeDirectory", BIN) end
  if not invoke(d, "rename", path, BIN .. id) then return false, "Диск не дозволив" end
  table.insert(l, 1, {id = id, dir = dir, path = path})
  -- the oldest make room
  while #l > 40 do invoke(d, "remove", BIN .. table.remove(l).id) end
  keepBin(l)
  return true
end
function fs.bin.back(q)
  local d, l = fs.home(), {}
  local to, k = q.path, 1
  while invoke(d, "exists", to) do
    k = k + 1
    local a, b = q.path:match("^(.+)(%.[^./]*)$")
    to = (a or q.path) .. " " .. k .. (b or "")
  end
  local dir = to:match("^(.*)/[^/]*$")
  if dir and dir ~= "" and not invoke(d, "exists", dir) then invoke(d, "makeDirectory", dir) end
  if not invoke(d, "rename", BIN .. q.id, to) then return false, "Диск не дозволив" end
  for _, o in ipairs(fs.bin.list()) do if o.id ~= q.id then l[#l + 1] = o end end
  keepBin(l)
  return true, to
end

local settings = {wallpaper = "1", accent = "1", sound = "1", cookies = "1", theme = "dark", apps = "", wclock = "1", wweather = "1", wenergy = "1", wnote = "0", wtodo = "1", pins = "", idle = "0"}
local accents = {{0xC8803C, 0xE7A867}, {0x4C7FDE, 0x8DB2F5}, {0x3E9E6B, 0x7FD1A3}, {0x8A5FD0, 0xBC9CF0}, {0xC94F6D, 0xEE8FA6}, {0x5B6472, 0x98A2B3}}

local function applySettings()
  local a = accents[tonumber(settings.accent) or 1] or accents[1]
  for k, c in pairs(settings.theme == "light" and LIGHT or DARK) do theme[k] = c end
  theme.accent, theme.accent2 = a[1], settings.theme == "light" and a[1] or a[2]
end

applySettings()

local function loadSettings()
  for k, x in (fs.read(fs.home(), "coffee/settings.txt") or ""):gmatch("(%w+)=([^\n]*)") do settings[k] = x end
  applySettings()
end

local function saveSettings()
  local t = {}
  for k, x in pairs(settings) do t[#t + 1] = k .. "=" .. x end
  table.sort(t)
  return fs.write(fs.home(), "coffee/settings.txt", table.concat(t, "\n") .. "\n")
end

-- the beep of a computer stops all of it for that long; the sound of the monitor does not
local function beep(f, t) if settings.sound == "1" then if not pcall(invoke, v.getMonitor(), "tone", f, math.max(0.05, t)) then computer.beep(f, t) end end end

-- ------------------------------------------------------------------ desktop

local barLayer, menuLayer
local barHits, menuHits, icons = {}, {}, {}

local wallpapers = {
  {name = "Захід сонця", 0x2B1B2E, 0x7A3F2B, 0xFFD9A6, {0x5A2E33, 0x3E2230, 0x281827}, 0.74, 0.36},
  {name = "Ніч", 0x0B1026, 0x25375F, 0xE8ECF7, {0x1C2A4A, 0x141F39, 0x0C1428}, 0.62, 0.24, stars = true},
  {name = "Ліс", 0x9CC9B5, 0xE9E3B9, 0xFFF6D5, {0x5E9477, 0x3C7159, 0x22493C}, 0.40, 0.34},
  {name = "Океан", 0x12466B, 0x5FB7C4, 0xF7F3D4, {0x2B87A0, 0x1B6484, 0x0F4566}, 0.62, 0.30},
  {name = "Лаванда", 0x4B3B73, 0xD79BB6, 0xFFE3E8, {0x8A6299, 0x634881, 0x3F2F60}, 0.68, 0.38},
  {name = "Графіт", 0x23262D, 0x3A3F49, 0x4A505C, {0x2C3038, 0x23262D, 0x1A1C22}, 0.70, 0.36},
}
local picture
do
local BASE, HIGH, SHIFT = {0.80, 0.92, 1.02}, {0.20, 0.18, 0.16}, {0.4, 2.6, 4.4}

-- on the current layer; small ones are for the settings
function picture(x, y, w, h, p)
  v.gradient(x, y, w, h, p[1], p[2], true)
  if p.stars then
    for i = 1, 70 do
      local a, b = math.sin(i * 12.9898) * 43758.5453 % 1, math.sin(i * 78.233) * 12543.123 % 1
      local k = math.max(1, w // 700 + i % 2)
      v.fill(x + a * (w - 3), y + b * h * 0.7, k, k, 0xFFFFFF, 0.3 + i % 5 / 8)
    end
  end
  local cx, cy = x + w * p[5], y + h * p[6]
  v.circle(cx, cy, h * 0.13, p[3], 0.25)
  v.circle(cx, cy, h * 0.10, p[3], 0.9)
  local step = math.max(4, w // 90)
  for i, c in ipairs(p[4]) do
    local t, k = {}, 0
    while true do
      local q = math.min(k, w)
      t[#t + 1] = math.floor(x + q)
      t[#t + 1] = math.floor(math.min(y + h, y + h * BASE[i] - h * HIGH[i] * (0.5 + 0.5 * math.sin(q / w * 6.3 + SHIFT[i]))))
      if k >= w then break end
      k = k + step
    end
    t[#t + 1] = math.floor(x + w) t[#t + 1] = math.floor(y + h) t[#t + 1] = math.floor(x) t[#t + 1] = math.floor(y + h)
    v.polygon(c, 1, table.unpack(t))
  end
end
end

-- programs without a picture of their own get their first letter
local function appIcon(a, x, y, size)
  if a.icon then a.icon(x, y, size) elseif not icon(a.id, x, y, size, a.tint) then
    v.fill(x + 1, y + 1, size - 2, size - 2, a.tint or a.color or theme.accent, 1, math.floor(size / 4))
    middle(x, y, size, size, a.letter or unicode.sub(a.name, 1, 1), 0xFFFFFF, math.floor(size / 2), "bold")
  end
end

-- width and height of a JPEG
local function jpegSize(d)
  local i = 3
  while i < #d - 9 do
    if d:byte(i) ~= 0xFF then return end
    local m = d:byte(i + 1)
    if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then return d:byte(i + 7) * 256 + d:byte(i + 8), d:byte(i + 5) * 256 + d:byte(i + 6) end
    i = i + 2 + d:byte(i + 2) * 256 + d:byte(i + 3)
  end
end
-- fills a rectangle with a photo, cutting off what is too much; or shows all of it
local function photo(d, x, y, w, h, whole)
  local pw, ph = jpegSize(d)
  if not pw then return false end
  local k = (whole and math.min or math.max)(w / pw, h / ph)
  v.image(x + (w - pw * k) / 2, y + (h - ph * k) / 2, pw * k, ph * k, d)
  return true
end
-- a drawing made in the paint program
local function drawing(text, x, y, w, h)
  local l, mx, my = {}, 1, 1
  for line in text:gmatch("[^\n]+") do
    local s = {}
    for n in line:gmatch("-?%d+") do s[#s + 1] = tonumber(n) end
    if #s == 7 then l[#l + 1] = s mx = math.max(mx, s[1], s[3]) my = math.max(my, s[2], s[4]) end
  end
  mx, my = math.max(mx, 832), math.max(my, 450)
  local k = math.min(w / mx, h / my)
  local ox, oy = x + (w - mx * k) / 2, y + (h - my * k) / 2
  v.fill(x, y, w, h, 0x1A191D)
  for _, s in ipairs(l) do v.line(ox + s[1] * k, oy + s[2] * k, ox + s[3] * k, oy + s[4] * k, s[5], math.max(1, s[6] * k)) end
end
local cached, cachedName
-- any wallpaper: the number of a made one or the file of a picture
local function anyPicture(x, y, w, h, name)
  if wallpapers[tonumber(name)] then picture(x, y, w, h, wallpapers[tonumber(name)]) return end
  if cachedName ~= name then cached, cachedName = fs.read(fs.home(), name), name end
  if not cached then picture(x, y, w, h, wallpapers[1])
  elseif name:find("%.paint$") then drawing(cached, x, y, w, h)
  elseif not photo(cached, x, y, w, h) then picture(x, y, w, h, wallpapers[1]) end
end

local drawDesk, deskLayer
local function wallpaper()
  v.setLayer(0)
  v.clear(0)
  v.clip(0, 0, W, H)
  anyPicture(0, 0, W, H, settings.wallpaper)
  v.clip()
  local n = "CoffeeOS " .. VERSION:gsub("(%d)0$", "%1")
  v.text(W - 20 - v.textWidth(n, 15), H - BAR - 30, n, 0xFFFFFF, 15, "regular", 0.55)
  drawDesk()
end

local function clock()
  local t = os.date("*t")
  return string.format("%02d:%02d", t.hour, t.min)
end

-- ------------------------------------------------------------------ the monitor and what is linked with it

local function monitor(name, ...)
  local m = v.getMonitor()
  if not m then return nil, "Немає монітора" end
  return invoke(m, name, ...)
end
local known, knownAt = {}, -1
-- the linked devices; asked for once a second, however many programs want them
local function devices(now)
  if now or computer.uptime() - knownAt >= 0.9 then known, knownAt = monitor("getDevices") or {}, computer.uptime() end
  return known
end
-- EU for each tick from every kind of source
local function production()
  local t = {all = 0, stored = 0, max = 0}
  -- a reactor already counts the turbines around it
  local steam
  for _, d in ipairs(devices()) do if d.kind == "reactor" and d.state == "ok" and (d.steam or 0) > 0 then steam = true end end
  for _, d in ipairs(devices()) do
    local n, k = nil, nil
    if d.state == "ok" then
      if d.kind == "reactor" then n, k = d.output or 0, "reactor"
        if d.rodsLeft then t.rods = math.min(t.rods or math.huge, d.rodsLeft) elseif d.rods == 0 then t.norods = true end
      elseif d.kind == "source" then if d.by ~= "steam" then n, k = d.made or d.out or 0, d.by or "other" elseif not steam then n, k = d.made or d.out or 0, "reactor" end
      elseif d.kind == "store" and d.unit == "EU" then t.stored, t.max = t.stored + d.stored, t.max + d.max end
    end
    if k then local g = t[k] or {n = 0, eu = 0} t[k] = g g.n, g.eu = g.n + 1, g.eu + n t.all = t.all + n end
  end
  return t
end
-- 12 345 678 -> 12,3 млн
local function short(n)
  local a = math.abs(n)
  local function f(k, s) local t = string.format(a / k < 100 and "%.1f" or "%.0f", n / k):gsub("%.0$", ""):gsub("%.", ",") return t .. s end
  if a >= 1e9 then return f(1e9, " млрд") elseif a >= 1e6 then return f(1e6, " млн") elseif a >= 1e4 then return f(1e3, " тис") end
  if a < 100 and n % 1 ~= 0 then return f(1, "") end
  return string.format("%d", n // 1)
end
-- a name that fits; the number at its end stays: "Кінетичний ген… 2"
local function fit(t, width, size, font)
  if v.textWidth(t, size, font) <= width then return t end
  local a, n = t:match("^(.-)( %d+)$")
  a, n = a or t, n or ""
  while unicode.len(a) > 1 and v.textWidth(a .. "…" .. n, size, font) > width do a = unicode.sub(a, 1, -2) end
  return a:gsub("%s+$", "") .. "…" .. n
end
local function long(s)
  s = math.floor(s)
  if s >= 172800 then return s // 86400 .. " дн" elseif s >= 3600 then return string.format("%d год %d хв", s // 3600, s // 60 % 60) elseif s >= 60 then return s // 60 .. " хв" end
  return s .. " с"
end


-- ------------------------------------------------------------------ what lies on the desktop

local open, openFile, openPopup, drawBar, close
local coffee
-- {kind = app, file, site or dir, key, c, r = the cell, name, color, inside = the folder it is in}
local desk, selected, lifted, target = {}, {}, {}, nil
local grab, band, byId, loadDesk, find, label, contents, itemIcon, changed, put, newDir, pinned, pin, shortcut, itemMenu, chosen, groupMenu, hold, carry, letGo, tidyDesk, into
do
local DESK = "coffee/desktop.txt"
local KINDS = {txt = "text", md = "text", cfg = "text", log = "text", lua = "lua", paint = "picture", jpg = "picture", jpeg = "picture"}
local TINTS = {{"Як була"}, {"Синій", 0x4C7FDE}, {"Блакитний", 0x3FA7B5}, {"Зелений", 0x3E9E6B}, {"Жовтий", 0xD9A02A}, {"Помаранчевий", 0xD9702B}, {"Червоний", 0xD9534F}, {"Рожевий", 0xC94F8D}, {"Фіолетовий", 0x8A5FD0}, {"Сірий", 0x6B7280}}

function byId(id) for _, a in ipairs(apps) do if a.id == id then return a end end end
function loadDesk()
  desk = {}
  for l in (fs.read(fs.home(), DESK) or ""):gmatch("[^\n]+") do
    local p = {}
    for q in (l .. "\t"):gmatch("([^\t]*)\t") do p[#p + 1] = q end
    if p[2] then desk[#desk + 1] = {kind = p[1], key = p[2], c = tonumber(p[3] or ""), r = tonumber(p[4] or ""), name = p[5] ~= "" and p[5] or nil, color = tonumber(p[6] or ""), inside = p[7] ~= "" and p[7] or nil} end
  end
end
local function saveDesk()
  local l = {}
  for _, i in ipairs(desk) do
    l[#l + 1] = table.concat({i.kind, (i.key:gsub("[\t\n]", " ")), i.c and string.format("%d", i.c) or "", i.r and string.format("%d", i.r) or "", ((i.name or ""):gsub("[\t\n]", " ")), i.color and string.format("%d", i.color) or "", i.inside or ""}, "\t")
  end
  return fs.write(fs.home(), DESK, table.concat(l, "\n"))
end
function find(kind, key) for _, i in ipairs(desk) do if i.kind == kind and i.key == key then return i end end end
local function forget(it) for i, k in ipairs(desk) do if k == it then table.remove(desk, i) return end end end
function label(it)
  if it.name then return it.name end
  if it.kind == "app" then local a = byId(it.key) return a and a.name or it.key end
  if it.kind == "file" then return it.key:match("[^/]*$") end
  if it.kind == "site" then return it.key:gsub("^https?://", ""):gsub("^www%.", ""):match("^[^/]*") end
  return "Папка"
end
local function present(it)
  if it.kind == "app" then local a = byId(it.key) return a and not a.hidden end
  if it.kind == "file" then local d = fs.home() return d and invoke(d, "exists", it.key) end
  return true
end
function contents(dir) local l = {} for _, i in ipairs(desk) do if i.inside == dir.key and present(i) then l[#l + 1] = i end end return l end
local function cells() return math.max(1, (W - 24) // 116), math.max(1, (H - BAR - 8) // 100) end
function itemIcon(it, x, y, size)
  if it.kind == "app" then local a = byId(it.key) if a then appIcon(a, x, y, size) end
  elseif it.kind == "file" then icon(KINDS[it.key:match("%.([^.]+)$") or ""] or "file", x, y, size)
  elseif it.kind == "site" then
    icon("site", x, y, size, it.color)
    middle(x, y - size * 0.02, size, size, unicode.upper(unicode.sub(label(it), 1, 1)), 0xFFFFFF, math.floor(size * 0.5), "bold")
  else
    v.fill(x + 1, y + 1, size - 2, size - 2, it.color or 0xFFFFFF, it.color and 0.75 or 0.28, math.floor(size / 4))
    local m = (size - 10) / 2 - 2
    for i, q in ipairs(contents(it)) do
      if i > 4 then break end
      if m >= 8 then itemIcon(q, math.floor(x + 5 + (i - 1) % 2 * (m + 4)), math.floor(y + 5 + (i - 1) // 2 * (m + 4)), math.floor(m)) end
    end
  end
end

-- what the cards on the right cover now
local function covered(c, r) return W >= 900 and 24 + (c - 1) * 116 + 108 > W - 316 and 24 + (r - 1) * 100 < cover.cards + 6 end
-- everything gets a cell of its own; what has none, or lies outside, goes to the first free one
local function arrange()
  local known = {}
  for _, i in ipairs(desk) do if i.kind == "app" then known[i.key] = i end end
  for _, a in ipairs(apps) do
    if not a.hidden and not known[a.id] then known[a.id] = {kind = "app", key = a.id} desk[#desk + 1] = known[a.id] end
    a.tint, a.label = known[a.id] and known[a.id].color, known[a.id] and known[a.id].name
  end
  local cols, rows = cells()
  local taken, wait, list = {}, {}, {}
  for _, i in ipairs(desk) do
    if i.inside and not find("dir", i.inside) then i.inside = nil end
    if not i.inside and present(i) then
      list[#list + 1] = i
      local k = i.c and i.r and i.c * 100 + i.r
      if not k or i.c > cols or i.r > rows or taken[k] or covered(i.c, i.r) then wait[#wait + 1] = i else taken[k] = i i.at = {i.c, i.r} end
    end
  end
  local c, r = 1, 1
  for _, i in ipairs(wait) do
    while c <= cols and (taken[c * 100 + r] or covered(c, r)) do r = r + 1 if r > rows then c, r = c + 1, 1 end end
    -- on a smaller monitor the place on the bigger one is kept
    if c > cols then i.at = nil else taken[c * 100 + r] = i i.at = {c, r} if not i.c or i.c <= cols and i.r <= rows then i.c, i.r = c, r end end
  end
  return list
end
function drawDesk()
  if deskLayer then v.setLayer(deskLayer) v.clear() else v.setLayer(0) end
  icons = {}
  for _, it in ipairs(arrange()) do
    if it.at and not lifted[it] then
      local x, y = 24 + (it.at[1] - 1) * 116, 24 + (it.at[2] - 1) * 100
      if selected[it] then v.fill(x, y - 6, 108, 92, theme.accent, 0.4, 12) v.outline(x, y - 6, 108, 92, 0xFFFFFF, 1, 12, 0.35) end
      if target == it then v.fill(x + 17, y - 8, 74, 74, 0xFFFFFF, 0.3, 18) end
      itemIcon(it, x + 26, y, 56)
      local t = fit(label(it), 110, 14)
      local tw = v.textWidth(t, 14)
      v.text(x + 55 - tw / 2, y + 63, t, 0x000000, 14, "regular", 0.6)
      v.text(x + 54 - tw / 2, y + 62, t, 0xFFFFFF, 14)
      icons[#icons + 1] = {x, y, 108, 84, it = it}
    end
  end
end
function changed() saveDesk() drawDesk() for _, w in ipairs(windows) do if w.app.id == "folder" and w.layer then w:look() end end end

-- puts something in a cell; what was there moves on to the next one
function put(it, c, r)
  local cols, rows = cells()
  c, r = math.max(1, math.min(cols, c)), math.max(1, math.min(rows, r))
  while covered(c, r) do if r < rows then r = r + 1 else c, r = math.max(1, c - 1), 1 end end
  local was
  for _, i in ipairs(desk) do if i ~= it and not i.inside and i.c == c and i.r == r and present(i) then was = i end end
  it.inside, it.c, it.r = nil, c, r
  if was then
    if r < rows then put(was, c, r + 1) elseif c < cols then put(was, c + 1, 1) else was.c, was.r = nil, nil end
  end
end
function newDir(name)
  local n = 1
  while find("dir", "f" .. n) do n = n + 1 end
  local d = {kind = "dir", key = "f" .. n, name = name or "Папка"}
  desk[#desk + 1] = d
  return d
end
function into(dir, items) for _, i in ipairs(items) do if i.kind ~= "dir" then i.inside, i.c, i.r = dir.key, nil, nil end end end
function pinned(id) return ("," .. settings.pins .. ","):find("," .. id .. ",", 1, true) ~= nil end
function pin(id, on)
  local l = {}
  for k in settings.pins:gmatch("[^,]+") do if k ~= id then l[#l + 1] = k end end
  if on then l[#l + 1] = id end
  settings.pins = table.concat(l, ",")
  saveSettings()
  drawBar()
end
local function openItem(it)
  if it.kind == "app" then open(it.key) elseif it.kind == "file" then openFile(it.key) elseif it.kind == "site" then open("web", it.key) else open("folder", it) end
end
local function renameItem(it)
  coffee.ask {title = "Перейменувати", text = "Нова назва:", input = label(it), done = function(t)
    t = t:gsub("^%s+", ""):gsub("%s+$", "")
    if it.kind == "file" then
      t = t:gsub("[/\\:*?\"<>|]", "")
      if t == "" or t == label(it) then return end
      local dir, ext = it.key:match("^(.*/)") or "", it.key:match("%.[^./]+$") or ""
      if not t:find("%.") then t = t .. ext end
      local d = fs.home()
      if invoke(d, "exists", dir .. t) then message("Не вийшло", "«" .. t .. "» вже існує") return end
      if not invoke(d, "rename", it.key, dir .. t) then message("Не вийшло", "Диск не дозволив") return end
      it.key, it.name = dir .. t, nil
    else it.name = t ~= "" and t or nil end
    changed()
    drawBar()
  end}
end
local function tintMenu(it, x, y)
  local l = {}
  for _, t in ipairs(TINTS) do l[#l + 1] = {t[1], function() it.color = t[2] changed() drawBar() for _, w in ipairs(windows) do if w.app.id == it.key then coffee.reframe(w) end end end, dot = t[2]} end
  openPopup(x, y, l)
end
function shortcut(it, x, y)
  coffee.ask {title = it and "Адреса сайту" or "Ярлик на сайт", text = "Адреса:", input = it and it.key or "https://", ok = it and "Добре" or "Далі", done = function(u)
    u = u:gsub("%s", "")
    if not u:find("^%a+://") then u = "https://" .. u end
    if not u:find("^https?://.+%..+") then message("Не та адреса", "Наприклад: https://www.twitch.tv") return end
    if it then it.key = u changed() return end
    coffee.ask {title = "Ярлик на сайт", text = "Назва:", input = label {kind = "site", key = u}, done = function(n)
      local s = {kind = "site", key = u, name = n:find("%S") and n or nil}
      desk[#desk + 1] = s
      if x then put(s, (x - 24) // 116 + 1, (y - 24) // 100 + 1) end
      changed()
    end}
  end}
end
function itemMenu(it, x, y)
  local l = {{"Відкрити", function() openItem(it) end}, {"Перейменувати", function() renameItem(it) end}}
  local function add(...) l[#l + 1] = {...} return l[#l] end
  if it.kind == "site" then add("Змінити адресу", function() shortcut(it) end) end
  if it.kind ~= "file" then add("Колір іконки", function() tintMenu(it, x, y) end) end
  if it.kind == "app" then
    local on = pinned(it.key)
    add(on and "Відкріпити від панелі" or "Закріпити на панелі", function() pin(it.key, not on) end)
  elseif it.kind == "file" then
    if coffee.canPrint(it.key) then add("Друкувати", function() coffee.printFile(it.key) end) end
    add("Показати у «Файлах»", function() open("files", it.key:match("^(.*)/[^/]*$") or "") end)
    add("Прибрати зі столу", function() forget(it) changed() end)
  end
  if it.inside then add("Дістати з папки", function() it.inside = nil changed() end) end
  if it.kind == "dir" then
    l[#l + 1] = false
    add("Розібрати папку", function() for _, i in ipairs(desk) do if i.inside == it.key then i.inside = nil end end forget(it) changed() end)
  elseif it.kind == "site" then l[#l + 1] = false add("Видалити", function() forget(it) changed() end).red = true
  elseif it.kind == "app" and coffee.catalog[it.key] then l[#l + 1] = false add("Видалити", function() coffee.remove(it.key) end).red = true
  elseif it.kind == "file" then
    l[#l + 1] = false
    add("Видалити файл", function()
      coffee.ask {title = "Видалити файл", text = "Перемістити «" .. label(it) .. "» в кошик? Повернути можна у «Файлах».", ok = "Видалити", danger = true, done = function()
        if fs.bin.put(it.key) then forget(it) changed() else message("Не вийшло", "Диск не дозволив") end
      end}
    end).red = true
  end
  openPopup(x, y, l)
end
function chosen() local l = {} for _, h in ipairs(icons) do if selected[h.it] then l[#l + 1] = h.it end end return l end
function groupMenu(x, y)
  local l, loose = chosen(), false
  for _, i in ipairs(l) do if i.kind ~= "dir" then loose = true end end
  openPopup(x, y, {
    loose and {"Скласти в папку", function() local a = l[1].at local d = newDir() into(d, l) selected = {} if a then put(d, a[1], a[2]) end changed() end} or {#l .. " папки"},
    false,
    {"Прибрати зі столу", function()
      selected = {}
      for _, i in ipairs(l) do if i.kind == "app" then if coffee.catalog[i.key] then coffee.remove(i.key) end elseif i.kind ~= "dir" then forget(i) end end
      changed()
    end, red = true},
  })
end

-- dragging: the picture of what is held is a layer of its own
local function overIcon(x, y) for _, h in ipairs(icons) do if inside(x, y, {h[1] + 20, h[2] - 4, 68, 64}) and not lifted[h.it] then return h.it end end end
function hold(it, items, x, y, dx, dy) grab = {it = it, items = items, x = x, y = y, dx = dx, dy = dy} end
function carry(x, y)
  local g = grab
  if not g.moved then
    if math.abs(x - g.x) + math.abs(y - g.y) < 9 then return end
    local ok, layer = pcall(v.newLayer, x - g.dx, y - g.dy, 120, 80)
    if not ok then grab = nil return end
    g.moved, g.layer = true, layer
    if v.carryLayer then v.carryLayer(layer, coffee.user() or "", g.dx, g.dy) end
    v.setLayer(layer)
    itemIcon(g.it, 32, 8, 56)
    if #g.items > 1 then v.circle(90, 14, 12, theme.accent) middle(78, 4, 24, 20, tostring(#g.items), 0xFFFFFF, 14, "bold") end
    for _, i in ipairs(g.items) do lifted[i] = true end
    drawDesk()
  end
  v.moveLayer(g.layer, x - g.dx, y - g.dy)
  local t = g.it.kind ~= "dir" and not coffee.under(x, y) and overIcon(x, y) or nil
  if t ~= target then target = t drawDesk() end
end
function letGo(x, y)
  local g = grab
  grab, lifted = nil, {}
  local t = target
  target = nil
  if not g.moved then
    if next(selected) then selected = {} drawDesk() end
    openItem(g.it)
    return
  end
  v.freeLayer(g.layer)
  local w = coffee.under(x, y)
  if w then
    if w.app.id == "folder" and w.dir ~= g.it then into(w.dir, g.items) end
  elseif y >= H - BAR then if g.it.kind == "app" then pin(g.it.key, true) end
  elseif t then
    if t.kind ~= "dir" then
      local d = newDir()
      d.c, d.r = t.at[1], t.at[2]
      into(d, {t})
      t = d
    end
    into(t, g.items)
  else
    local c, r = (x - 24) // 116 + 1, (y - 20) // 100 + 1
    local from = g.it.at and not g.it.inside and {g.it.at[1], g.it.at[2]} or {c, r}
    local l = {}
    for _, i in ipairs(g.items) do l[#l + 1] = {i, i.at and not i.inside and i.at[1] - from[1] or 0, i.at and not i.inside and i.at[2] - from[2] or 0} end
    for _, q in ipairs(l) do q[1].c, q[1].r = nil, nil end
    for _, q in ipairs(l) do put(q[1], c + q[2], r + q[3]) end
  end
  changed()
end
function tidyDesk()
  local rank, n = {app = 1, dir = 2, site = 3, file = 4}, {}
  for k, i in ipairs(desk) do n[i] = k i.c, i.r = nil, nil end
  table.sort(desk, function(a, b) if rank[a.kind] ~= rank[b.kind] then return (rank[a.kind] or 9) < (rank[b.kind] or 9) end return n[a] < n[b] end)
  changed()
end
end
local todo = {}
function todo.load()
  local l = {}
  for x in (fs.read(fs.home(), "coffee/todo.txt") or ""):gmatch("[^\n]+") do local d, t = x:match("^([01])\t(.*)$") if t then l[#l + 1] = {t, d == "1"} end end
  return l
end
function todo.save(l)
  local o = {}
  for _, i in ipairs(l) do o[#o + 1] = (i[2] and "1" or "0") .. "\t" .. i[1]:gsub("[\t\n]", " ") end
  return fs.write(fs.home(), "coffee/todo.txt", table.concat(o, "\n"))
end

-- ------------------------------------------------------------------ widgets: cards on the right side of the desktop

local widgetLayer, widgetHits, widgetsAre
local COLS = {{"wind", "Вітряки", 0x7CC4E8}, {"reactor", "Реактор", 0xF08A3C}, {"sun", "Сонячні", 0xF2C14E}, {"water", "Водяні", 0x4C8DDE}, {"other", "Інші", 0xA59D96}}
local DAYS = {"неділя", "понеділок", "вівторок", "середа", "четвер", "п'ятниця", "субота"}
local MONTHS = {"січня", "лютого", "березня", "квітня", "травня", "червня", "липня", "серпня", "вересня", "жовтня", "листопада", "грудня"}
local trend = {}
local function drawWidgets(again)
  if not W or W < 900 then return end
  local L, sig = {}, {}
  if settings.wclock == "1" then
    local t = os.date("*t")
    L[#L + 1] = {"clock", 104, clock(), DAYS[t.wday] .. ", " .. t.day .. " " .. MONTHS[t.month]}
  end
  if settings.wweather == "1" then
    local w = monitor("getWorld")
    if w then
      local m = (w.time + 6000) % 24000
      local night = w.time > 12800 and w.time < 23200
      L[#L + 1] = {"weather", w.season and 112 or 84, w.dim ~= "overworld" and "Інший вимір" or w.thunder and "Гроза" or w.rain and "Дощ" or night and "Ясна ніч" or "Ясно", string.format("День %d, у світі %02d:%02d", w.day, m // 1000, m % 1000 * 60 // 1000 // 10 * 10), kind = w.thunder and "thunder" or w.rain and "rain" or night and "night" or "sun"}
      if w.season then
        local NAMES, NEXT = {spring = "весна", summer = "літо", autumn = "осінь", winter = "зима"}, {spring = "літа", summer = "осені", autumn = "зими", winter = "весни"}
        local PART = {early = {"рання ", "раннє "}, mid = {"", ""}, late = {"пізня ", "пізнє "}}
        local n = (PART[w.part] or PART.mid)[w.season == "summer" and 2 or 1] .. (NAMES[w.season] or w.season)
        L[#L].season, L[#L].line = w.season, n .. ", до " .. (NEXT[w.season] or "кінця") .. string.format(" %d дн.", w.daysLeft)
      end
    end
  end
  if settings.wenergy == "1" and #devices() > 0 then
    local p = production()
    local rows = {}
    for _, c in ipairs(COLS) do if p[c[1]] then rows[#rows + 1] = {c[2] .. (p[c[1]].n > 1 and " (" .. p[c[1]].n .. ")" or ""), short(p[c[1]].eu // 0.1 / 10) .. " EU/т", c[3]} end end
    if #rows > 0 then
      if (trend.at or -99) + 5 <= computer.uptime() then trend.at = computer.uptime() trend[#trend + 1] = p.all if #trend > 60 then table.remove(trend, 1) end end
      if p.norods then rows[#rows + 1] = {"Стрижні", "закінчились", theme.red} elseif p.rods then rows[#rows + 1] = {"Стрижні", "ще " .. long(p.rods // 60 * 60), p.rods < 600 and theme.red or theme.dim} end
      if p.max > 0 then rows[#rows + 1] = {"Заряд", math.floor(p.stored / p.max * 100) .. "%", p.stored / p.max < 0.1 and theme.red or theme.green} end
      L[#L + 1] = {"energy", 112 + #rows * 26, short(p.all // 0.1 / 10) .. " EU/т", rows, #trend}
    end
  end
  if settings.wtodo == "1" and coffee.has("todo") then
    local all, rows = todo.load(), {}
    for i, t in ipairs(all) do if not t[2] and #rows < 6 then rows[#rows + 1] = {t[1], i} end end
    local left = 0
    for _, t in ipairs(all) do if not t[2] then left = left + 1 end end
    L[#L + 1] = {"todo", 50 + math.max(1, #rows) * 28, left > 0 and "Список справ: " .. left or "Список справ", rows, #all}
  end
  if settings.wnote == "1" then L[#L + 1] = {"note", 130, fs.read(fs.home(), "coffee/sticker.txt") or ""} end
  for _, c in ipairs(L) do for _, x in ipairs(c) do if type(x) == "table" then for _, q in ipairs(x) do sig[#sig + 1] = q[1] .. q[2] end else sig[#sig + 1] = tostring(x) end end end
  sig = table.concat(sig, "|")
  if sig == widgetsAre and not again then return end
  widgetsAre = sig
  if not widgetLayer then
    widgetLayer = v.newLayer(W - 316, 12, 304, H - BAR - 60)
    if deskLayer then v.raiseLayer(widgetLayer) end
    for _, w in ipairs(windows) do if w.layer then v.raiseLayer(w.layer) end end
  end
  widgetHits = {}
  v.setLayer(widgetLayer)
  v.clear()
  local y = 4
  for _, c in ipairs(L) do
    if y + c[2] > H - BAR - 64 then break end
    if c[1] == "note" then v.fill(4, y, 296, c[2], 0xF7E08A, 0.95, 14)
    else v.fill(4, y, 296, c[2], theme.panel, 0.86, 16) v.outline(4, y, 296, c[2], 0xFFFFFF, 1, 16, 0.12) end
    if c[1] == "clock" then
      v.text(22, y + 10, c[3], theme.text, 46, "bold")
      v.text(24, y + 70, c[4], theme.dim, 16)
    elseif c[1] == "weather" then
      local ix, iy = 46, y + 40
      if c.kind == "sun" then
        v.circle(ix, iy, 13, 0xF2C14E)
        for i = 0, 7 do local a = i * math.pi / 4 v.line(ix + 18 * math.cos(a), iy + 18 * math.sin(a), ix + 23 * math.cos(a), iy + 23 * math.sin(a), 0xF2C14E, 3) end
      elseif c.kind == "night" then
        v.circle(ix, iy, 17, 0xD9E0F2) v.circle(ix + 7, iy - 5, 14, theme.panel)
      else
        v.circle(ix - 9, iy, 10, 0xA9B4C4) v.circle(ix + 3, iy - 6, 13, 0xC3CCD9) v.fill(ix - 18, iy - 2, 38, 13, 0xC3CCD9, 1, 6)
        if c.kind == "thunder" then v.polygon(0xF2C14E, 1, ix + 2, iy + 8, ix - 6, iy + 20, ix, iy + 20, ix - 3, iy + 30, ix + 8, iy + 16, ix + 2, iy + 16)
        else for i = -1, 1 do v.line(ix + i * 10 + 2, iy + 15, ix + i * 10 - 2, iy + 24, 0x5FA8E8, 3) end end
      end
      v.text(86, y + 18, c[3], theme.text, 20, "bold")
      v.text(86, y + 46, c[4], theme.dim, 15)
      if c.season then
        local COLORS = {spring = 0x7BD67B, summer = 0xF2C14E, autumn = 0xE8853A, winter = 0x9FD8F5}
        v.circle(47, y + 88, 5, COLORS[c.season] or theme.dim)
        v.text(86, y + 78, fit(unicode.upper(unicode.sub(c.line, 1, 1)) .. unicode.sub(c.line, 2), 200, 15), COLORS[c.season] or theme.dim, 15)
      end
    elseif c[1] == "energy" then
      v.text(22, y + 12, "Вироблення", theme.dim, 14)
      v.text(22, y + 30, c[3], theme.text, 28, "bold")
      local top = 1
      for _, n in ipairs(trend) do top = math.max(top, n) end
      for i = 2, #trend do v.line(22 + (i - 2) * 4.4, y + 98 - trend[i - 1] / top * 26, 22 + (i - 1) * 4.4, y + 98 - trend[i] / top * 26, theme.accent2, 2) end
      for i, q in ipairs(c[4]) do
        local ry = y + 80 + i * 26
        v.circle(28, ry + 9, 5, q[3])
        v.text(42, ry, q[1], theme.text, 15)
        v.text(284 - v.textWidth(q[2], 15, "bold"), ry, q[2], theme.text, 15, "bold")
      end
    elseif c[1] == "todo" then
      v.text(22, y + 12, c[3], theme.dim, 14, "bold")
      if #c[4] == 0 then v.text(22, y + 40, c[5] > 0 and "Усе зроблено" or "Клацни, щоб додати справу", theme.text, 15) end
      for i, q in ipairs(c[4]) do
        local ry = y + 10 + i * 28
        v.outline(22, ry + 1, 16, 16, theme.dim, 2, 5)
        v.text(48, ry, fit(q[1], 238, 15), theme.text, 15)
        widgetHits[#widgetHits + 1] = {W - 312, 12 + ry - 5, 44, 28, what = "done", n = q[2], text = q[1]}
      end
    else
      v.clip(16, y + 8, 272, c[2] - 14)
      local text, ty = c[3] ~= "" and c[3] or "Клацни, щоб написати нотатку", y + 14
      for line in (text .. "\n"):gmatch("(.-)\n") do
        local cur = ""
        for word in (line .. " "):gmatch("%S+%s*") do
          if cur ~= "" and v.textWidth(cur .. word, 16) > 262 then v.text(20, ty, cur, 0x4A3D12, 16) ty = ty + 21 cur = "" end
          cur = cur .. word
        end
        v.text(20, ty, cur, 0x4A3D12, 16) ty = ty + 21
      end
      v.clip()
    end
    widgetHits[#widgetHits + 1] = {W - 312, 12 + y, 296, c[2], what = c[1]}
    y = y + c[2] + 12
  end
  local was = cover.cards
  cover.cards = #L > 0 and y or 0
  if was ~= cover.cards and next(icons) then drawDesk() end
end

local shownClock, shownPower
local unread, passed = 0, {}
local locked
function drawBar()
  if locked then return end
  v.setLayer(barLayer)
  v.clear()
  v.fill(0, 0, W, BAR, theme.panel, 0.94)
  v.line(0, 0, W, 0, 0xFFFFFF, 1, 0.08)
  v.fill(8, 7, 38, 38, menu and theme.accent2 or theme.accent, 1, 10)
  -- a cup
  v.fill(18, 20, 14, 13, 0xFFFFFF, 1, 4)
  v.outline(29, 22, 8, 8, 0xFFFFFF, 2, 4)
  v.line(21, 13, 21, 17, 0xFFFFFF, 2, 0.8)
  v.line(26, 13, 26, 17, 0xFFFFFF, 2, 0.8)
  barHits = {{8, 7, 38, 38, menu = true}}
  local x = 60
  local list, mini = {}, nil
  for _, w in ipairs(windows) do if w.mini and w.min and W >= 900 then mini = w else list[#list + 1] = w end end
  table.sort(list, function(a, b) return a.order < b.order end)
  -- programs that always stay here, with their windows in the same place
  local row, seen = {}, {}
  for id in settings.pins:gmatch("[^,]+") do
    local a, n = byId(id), 0
    if a then
      for _, w in ipairs(list) do if w.app == a then row[#row + 1] = {w = w} seen[w] = true n = n + 1 end end
      if n == 0 and not (mini and mini.app == a) then row[#row + 1] = {a = a} end
    end
  end
  for _, w in ipairs(list) do if not seen[w] then row[#row + 1] = {w = w} end end
  local pins = 0
  for _, q in ipairs(row) do if q.a then pins = pins + 1 end end
  local most = math.min(220, math.max(52, (W - 270 - pins * 46 - (mini and 422 or 0)) // math.max(1, #row - pins) - 8))
  for _, q in ipairs(row) do
    local w = q.w
    if q.a then
      v.fill(x, 8, 38, 36, theme.light and 0x000000 or 0xFFFFFF, 0.05, 9)
      appIcon(q.a, x + 6, 13, 26)
      barHits[#barHits + 1] = {x, 8, 38, 36, app = q.a.id, pin = true}
      x = x + 46
    else
      local width = math.min(most, math.ceil(v.textWidth(w.title, 15)) + 58)
      v.fill(x, 8, width, 36, w == focus and theme.accent or theme.light and 0x000000 or 0xFFFFFF, w == focus and 0.55 or w.min and 0.03 or 0.09, 9)
      appIcon(w.app, x + 8, 13, 26)
      v.clip(x, 8, width - 10, 36)
      v.text(x + 42, 17, w.title, w.min and theme.dim or theme.text, 15)
      v.clip()
      barHits[#barHits + 1] = {x, 8, width, 36, window = w}
      x = x + width + 8
    end
  end
  if mini then
    -- the radio while its window is put away
    local s, width = mini:mini(), 404
    local ink = theme.light and 0x000000 or 0xFFFFFF
    x = W - 200 - width
    v.fill(x, 8, width, 36, ink, 0.09, 9)
    appIcon(mini.app, x + 8, 13, 26)
    v.text(x + 42, 17, fit(s.text, 158, 14), theme.text, 14)
    local function key(cx, f, paint) paint(cx, 26) barHits[#barHits + 1] = {cx - 15, 8, 30, 36, f = f} end
    key(x + 220, s.back, function(cx, cy) v.polygon(theme.text, 1, cx + 7, cy - 7, cx - 3, cy, cx + 7, cy + 7) v.fill(cx - 7, cy - 7, 3, 14, theme.text) end)
    key(x + 252, s.toggle, function(cx, cy) if s.on then v.fill(cx - 6, cy - 7, 4, 14, theme.text) v.fill(cx + 2, cy - 7, 4, 14, theme.text) else v.polygon(theme.text, 1, cx - 5, cy - 8, cx + 8, cy, cx - 5, cy + 8) end end)
    key(x + 284, s.next, function(cx, cy) v.polygon(theme.text, 1, cx - 7, cy - 7, cx + 3, cy, cx - 7, cy + 7) v.fill(cx + 4, cy - 7, 3, 14, theme.text) end)
    v.polygon(theme.dim, 1, x + 308, 23, x + 312, 23, x + 317, 18, x + 317, 34, x + 312, 29, x + 308, 29)
    v.fill(x + 326, 24, 64, 4, ink, 0.25, 2)
    if s.loud > 2 then v.fill(x + 326, 24, 64 * s.loud / 100, 4, theme.accent2, 1, 2) end
    v.circle(x + 326 + 64 * s.loud / 100, 26, 5, theme.accent2)
    for i = 0, 8 do barHits[#barHits + 1] = {x + 322 + i * 8, 8, 8, 36, f = function() s.volume(i * 12.5) end} end
    barHits[#barHits + 1] = {x, 8, 204, 36, window = mini}
  end
  shownClock = clock()
  local cw = v.textWidth(shownClock, 18, "bold")
  v.text(W - 16 - cw, 15, shownClock, theme.text, 18, "bold")
  -- how much power there is
  local max = computer.maxEnergy()
  local part = max > 0 and math.max(0, math.min(1, computer.energy() / max)) or 0
  shownPower = part * 20 // 1
  local bx = math.floor(W - cw - 66)
  v.outline(bx, 18, 32, 17, theme.dim, 2, 4)
  v.fill(bx + 33, 23, 3, 7, theme.dim)
  if part > 0.05 then v.fill(bx + 4, 22, 24 * part, 9, part > 0.2 and theme.green or theme.red, 1, 2) end
  barHits[#barHits + 1] = {bx - 6, 8, 48, 36, app = "system"}
  -- a bell for what has been missed
  local gx = bx - 32
  v.fill(gx - 6, 18, 13, 13, theme.dim, 1, 6) v.fill(gx - 6, 24, 13, 8, theme.dim) v.fill(gx - 9, 31, 19, 3, theme.dim, 1, 1) v.fill(gx - 2, 35, 5, 3, theme.dim, 1, 1)
  if unread > 0 then v.circle(gx + 7, 19, 7, theme.red) middle(gx, 11, 15, 16, unread > 9 and "9+" or tostring(unread), 0xFFFFFF, 10, "bold") end
  barHits[#barHits + 1] = {gx - 14, 8, 30, 36, app = "center"}
end

local lock
local function closeMenu()
  if menu then menu = nil if menuLayer then v.freeLayer(menuLayer) menuLayer = nil end drawBar() end
end

local search = ""
-- names of the files on the main disk, looked through once every time the menu opens
local files
local function searchFiles()
  if files then return files end
  files = {}
  local d = fs.home()
  local function look(dir, deep)
    for _, n in ipairs(invoke(d, "list", dir == "" and "/" or dir) or {}) do
      if #files >= 300 then return end
      if n:sub(-1) == "/" then
        n = n:sub(1, -2)
        if deep < 4 and not (dir == "" and n == "coffee") then look(dir == "" and n or dir .. "/" .. n, deep + 1) end
      elseif dir ~= "" or n ~= "init.lua" then files[#files + 1] = {dir, n} end
    end
  end
  if d then pcall(look, "", 0) end
  return files
end
-- the letters typed while the menu is open pick the programs
local function openMenu(text)
  if menuLayer then v.freeLayer(menuLayer) menuLayer = nil end
  if not text then files = nil end
  menu, search = true, text or ""
  local found, low = {}, unicode.lower(search)
  for _, a in ipairs(apps) do if low == "" and not a.hidden or low ~= "" and (unicode.lower(a.name):find(low, 1, true) or a.label and unicode.lower(a.label):find(low, 1, true)) then found[#found + 1] = {name = a.label or a.name, app = a} end end
  if low ~= "" then
    for _, i in ipairs(monitor("getItems", low, 1, 6) or {}) do found[#found + 1] = {name = i.name, sub = string.format("%s шт. на складі", short(i.count)), item = i.id, act = function() open("stock", i.name) end} end
    for _, f in ipairs(searchFiles()) do
      if #found >= 24 then break end
      if unicode.lower(f[2]):find(low, 1, true) then found[#found + 1] = {name = f[2], sub = f[1] == "" and "файл" or "файл у " .. f[1], file = true, act = function() openFile(f[1] == "" and f[2] or f[1] .. "/" .. f[2]) end} end
    end
  end
  local rows = math.max(1, math.min(math.ceil(#found / 2), (H - BAR - 170) // 52))
  local h = rows * 52 + 128
  local top = H - BAR - h - 8
  menuLayer = v.newLayer(0, top, 460, h)
  v.setLayer(menuLayer)
  v.fill(8, 0, 444, h, theme.window, 0.98, 16)
  v.outline(8, 0, 444, h, 0xFFFFFF, 1, 16, 0.12)
  v.fill(22, 14, 416, 38, theme.field, 1, 10)
  v.outline(34, 25, 13, 13, theme.dim, 2, 7)
  v.line(45, 36, 50, 41, theme.dim, 2)
  v.text(60, 23, search == "" and "Програма, файл або предмет" or search, search == "" and theme.dim or theme.text, 16)
  menuHits = {}
  for i, a in ipairs(found) do
    if i > rows * 2 then break end
    local x, y = 18 + (i - 1) % 2 * 212, 62 + (i - 1) // 2 * 52
    if i == 1 and search ~= "" then v.fill(x, y, 210, 50, theme.accent, 0.35, 10) end
    if a.app then appIcon(a.app, x + 8, y + 7, 36) elseif a.item then v.item(x + 10, y + 9, 32, a.item) else icon("file", x + 8, y + 7, 36) end
    v.clip(x + 50, y, 156, 50)
    v.text(x + 54, y + (a.sub and 7 or 16), a.name, theme.text, 16)
    if a.sub then v.text(x + 54, y + 28, a.sub, theme.dim, 12) end
    v.clip()
    menuHits[#menuHits + 1] = {x, top + y, 210, 50, app = a.app, act = a.act}
  end
  if #found == 0 then middle(8, 62, 444, 52, "Нічого не знайдено", theme.dim, 16) end
  local y = h - 58
  v.line(22, y, 438, y, theme.line)
  v.outline(30, y + 21, 18, 18, theme.red, 2, 9)
  v.fill(37, y + 17, 4, 12, theme.window) v.line(39, y + 17, 39, y + 27, theme.red, 2)
  v.text(58, y + 20, "Вимкнути", theme.red, 17)
  v.text(434 - v.textWidth("Перезапуск", 17), y + 20, "Перезапуск", theme.dim, 17)
  menuHits[#menuHits + 1] = {18, top + y, 150, 56, off = "off"}
  menuHits[#menuHits + 1] = {320, top + y, 125, 56, off = "reboot"}
  do middle(170, y + 10, 150, 38, "Заблокувати", theme.text, 17) menuHits[#menuHits + 1] = {170, top + y, 150, 56, act = function() lock() end} end
  drawBar()
end

-- a short list next to the mouse: {{text, function, red = true}, ...}; false draws a line
local popLayer
local function closePopup() if popup then popup = nil v.freeLayer(popLayer) popLayer = nil end end
function openPopup(x, y, items)
  if cover.full then cover.off() end
  closePopup()
  local width, h = 160, 12
  for _, i in ipairs(items) do
    if i then width = math.max(width, math.ceil(v.textWidth(i[1], 16)) + 44) h = h + 34 else h = h + 11 end
  end
  x, y = math.min(x, W - width - 6), y + h > H - BAR - 6 and math.max(4, y - h) or y
  popLayer = v.newLayer(x - 20, y - 20, width + 40, h + 44)
  v.setLayer(popLayer)
  v.shadow(20, 24, width, h, 10, 16, 0.5)
  v.fill(20, 20, width, h, theme.title, 1, 10)
  v.outline(20, 20, width, h, 0xFFFFFF, 1, 10, 0.12)
  popup = {}
  local iy = 26
  for _, i in ipairs(items) do
    if i then
      if i.dot then v.circle(38, iy + 17, 6, i.dot) end
      v.text(i.dot and 54 or 42, iy + 7, i[1], i.red and theme.red or i[2] and theme.text or theme.dim, 16)
      popup[#popup + 1] = {x, y + iy - 20, width, 34, f = i[2]}
      iy = iy + 34
    else v.line(34, iy + 5, 6 + width, iy + 5, theme.line) iy = iy + 11 end
  end
end

-- notices in the corner that go away by themselves
local toasts = {}
local draw
local function layoutToasts() for i, t in ipairs(toasts) do t.y = H - BAR - 14 - i * 82 v.moveLayer(t.layer, W - 356, t.y - 14) end end
function notify(title, text, app, arg)
  local t = os.date("*t")
  table.insert(passed, 1, {title = title, text = text or "", app = app, arg = arg, time = string.format("%02d:%02d", t.hour, t.min)})
  if #passed > 60 then passed[61] = nil end
  unread = unread + 1
  if locked then showLock() return end
  for _, w in ipairs(windows) do if w.app.id == "center" and not w.min then draw(w) end end
  drawBar()
  if #toasts >= 3 then v.freeLayer(toasts[1].layer) table.remove(toasts, 1) end
  local ok, layer = pcall(v.newLayer, W - 356, H - BAR - 110, 370, 110)
  if not ok then return end
  v.setLayer(layer)
  v.shadow(14, 18, 328, 72, 12, 14, 0.5)
  v.fill(14, 14, 328, 72, theme.title, 0.98, 12)
  v.outline(14, 14, 328, 72, 0xFFFFFF, 1, 12, 0.12)
  icon(app or "ask", 26, 28, 44)
  v.clip(82, 14, 250, 72)
  v.text(82, 28, title, theme.text, 16, "bold")
  v.text(82, 52, text or "", theme.dim, 15)
  toasts[#toasts + 1] = {layer = layer, till = computer.uptime() + 5, app = app, arg = arg}
  layoutToasts()
end
local function dropToast(i) v.freeLayer(toasts[i].layer) table.remove(toasts, i) layoutToasts() end

-- ------------------------------------------------------------------ windows

local function frame(w)
  local on, round = w == focus, w.back and 0 or 12
  v.setLayer(w.layer)
  v.clear()
  if not w.back then v.shadow(M, M + 6, w.w, w.h, 12, 20, on and 0.55 or 0.3) end
  v.fill(M, M, w.w, w.h, theme.window, 1, round)
  v.fill(M, M, w.w, TITLE, theme.title, 1, round)
  v.fill(M, M + TITLE - 12, w.w, 12, theme.title)
  local cx = M + w.w - 21
  v.circle(cx, M + 19, 8, on and theme.red or theme.line)
  v.line(cx - 3, M + 16, cx + 3, M + 22, 0xFFFFFF, 2, 0.85)
  v.line(cx + 3, M + 16, cx - 3, M + 22, 0xFFFFFF, 2, 0.85)
  if not w.fixed or w.grows then
    v.circle(cx - 26, M + 19, 8, on and theme.green or theme.line)
    v.outline(cx - 30, M + 15, 8, 8, 0xFFFFFF, 2, 1, 0.85)
  end
  local mx = w.fixed and not w.grows and cx - 26 or cx - 52
  v.circle(mx, M + 19, 8, on and 0xD9A441 or theme.line)
  v.line(mx - 4, M + 19, mx + 4, M + 19, 0xFFFFFF, 2, 0.85)
  appIcon(w.app, M + 10, M + 7, 24)
  v.clip(M, M, w.w - 96, TITLE)
  v.text(M + 42, M + 10, w.title, on and theme.text or theme.dim, 16, "bold")
  v.clip()
  if not w.fixed and not w.back then for i = 0, 2 do v.line(M + w.w - 7 - i * 4, M + w.h - 4, M + w.w - 4, M + w.h - 7 - i * 4, theme.dim, 1, 0.7) end end
end

-- a window draws itself with the given place of its content on the layer
function draw(w)
  if not w.layer then return end
  v.setLayer(w.layer)
  v.clip(M, M + TITLE, w.w, w.h - TITLE)
  w.hits = {}
  w:paint(M, M + TITLE, w.w, w.h - TITLE)
  v.clip()
end

local function redraw(w) frame(w) draw(w) end

-- a layer for a window, and the title as the place it is dragged by
local function place(w)
  w.layer = nil
  w.layer = v.newLayer(w.x - M, w.y - M, w.w + 2 * M, w.h + 2 * M)
  -- a maximised one can't be dragged, but the grip still tells windows from other layers
  v.setGrip(w.layer, M, M, w.back and 0 or w.w - (w.fixed and not w.grows and 64 or 90), TITLE, 80 - w.w - M, -M, W - 80 - M, H - BAR - TITLE - M)
end

-- what always stays over the windows
local function above()
  v.raiseLayer(barLayer)
  if menuLayer then v.raiseLayer(menuLayer) end
  for _, t in ipairs(toasts) do v.raiseLayer(t.layer) end
end

-- a game fills the screen: its window is shown bigger, and nothing in it has to know
function cover.off()
  local f = cover.full
  if not f then return end
  cover.full = nil
  v.freeLayer(f.behind)
  if f.w.layer then
    v.scaleLayer(f.w.layer, 1)
    v.moveLayer(f.w.layer, f.w.x - M, f.w.y - M)
    v.setGrip(f.w.layer, M, M, f.w.w - 90, TITLE, 80 - f.w.w - M, -M, W - 80 - M, H - BAR - TITLE - M)
  end
end
local function zoom(w)
  if cover.full then cover.off() return end
  local ok, behind = pcall(v.newLayer, 0, 0, W // 8 + 1, H // 8 + 1)
  if not ok then return end
  v.setLayer(behind)
  v.clear(0x0C0A0E)
  v.scaleLayer(behind, 8)
  local k = math.min(W / w.w, H / w.h, 8)
  cover.full = {w = w, k = k, x = (W - w.w * k) // 2, y = (H - w.h * k) // 2, behind = behind}
  v.setGrip(w.layer, 0, 0, 0, 0, 0, 0, 0, 0)
  v.scaleLayer(w.layer, k)
  v.moveLayer(w.layer, (cover.full.x - M * k) // 1, (cover.full.y - M * k) // 1)
  v.raiseLayer(w.layer)
end
-- from the screen to where the window thinks it is
local function inFull(x, y) if not cover.full then return x, y end return (x - cover.full.x) / cover.full.k + cover.full.w.x, (y - cover.full.y) / cover.full.k + cover.full.w.y end

local function raise(w)
  if cover.full and cover.full.w ~= w then cover.off() end
  if focus == w and not w.min then return end
  local old = focus
  focus = w
  if w.min then w.min = nil v.showLayer(w.layer, true) end
  for i, k in ipairs(windows) do if k == w then table.remove(windows, i) break end end
  windows[#windows + 1] = w
  v.raiseLayer(w.layer)
  above()
  if old and old ~= w and old.layer then redraw(old) end
  redraw(w)
  drawBar()
end

local function raiseTop()
  for i = #windows, 1, -1 do if not windows[i].min then raise(windows[i]) return end end
  drawBar()
end

local function minimize(w)
  if cover.full then cover.off() end
  w.min = true
  v.showLayer(w.layer, false)
  if focus == w then focus = nil redraw(w) end
  raiseTop()
end

local opened = 0
function open(app, arg)
  if type(app) == "string" then
    local id = app
    app = byId(id)
    if not app then
      local c = coffee.catalog[id]
      if not c then message("Немає програми", id) return end
      coffee.ask {title = c[1], text = "Для цього потрібна програма «" .. c[1] .. "». Встановити її?", ok = "Встановити", done = function()
        local ok, why = coffee.install(id)
        if not ok then message("Не встановилось", why) end
        if byId(id) then open(id, arg) end
      end}
      return
    end
  end
  if not app.many then
    for _, w in ipairs(windows) do
      if w.app == app then
        raise(w)
        if arg ~= nil and w.receive then w:receive(arg) end
        return w
      end
    end
  end
  local ok, w = pcall(app.new, arg)
  if not ok then message("Програма не запустилась", w) return end
  w.app, w.title, w.hits = app, w.title or app.name, {}
  w.grows = w.fixed and coffee.games[app.id] and v.scaleLayer and true or nil
  opened = opened + 1
  w.order = opened
  w.w, w.h = math.min(w.w, W - 20), math.min(w.h, H - BAR - 10)
  local n = (w.center or w.right) and 0 or #windows % 5
  w.x = math.floor((W - w.w) / 2 + (w.center and 0 or n * 36 - 40))
  w.y = math.floor((H - BAR - w.h) / 2 + (w.center and 0 or n * 30 - 40))
  w.x, w.y = math.max(10, math.min(w.x, W - w.w - 10)), math.max(5, math.min(w.y, H - BAR - w.h - 5))
  if w.right then w.x, w.y = W - w.w - 12, H - BAR - w.h - 12 end
  if not pcall(place, w) then beep(300, 0.2) return end -- too many windows for the card
  windows[#windows + 1] = w
  -- one that fails at once must not take the computer with it
  local fine, why = pcall(raise, w)
  if not fine then
    local _, _, g = v.getSize()
    if g ~= generation then error(why, 0) end
    close(w)
    message("Програма впала", why)
    return
  end
  return w
end

-- another place and size, on a new layer; false if the card has no room for it
local function shape(w, x, y, width, h, back)
  local old = {w.x, w.y, w.w, w.h, w.back}
  local layer = w.layer
  w.x, w.y, w.w, w.h, w.back = x, y, width, h, back
  if not pcall(place, w) then
    w.x, w.y, w.w, w.h, w.back = table.unpack(old, 1, 5)
    w.layer = layer
    beep(300, 0.2)
    return false
  end
  above()
  redraw(w)
  v.freeLayer(layer)
  return true
end

-- side: nil for the whole screen, "l" or "r" for a half
local function maximize(w, side)
  if w.grows then zoom(w) return end
  if w.fixed then return end
  if w.back and not side then shape(w, table.unpack(w.back)) return end
  local back = w.back or {w.x, w.y, w.w, w.h}
  if side == "l" then shape(w, 0, 0, W // 2, H - BAR, back)
  elseif side == "r" then shape(w, W // 2, 0, W - W // 2, H - BAR, back)
  else shape(w, 0, 0, W, H - BAR, back) end
end

-- the outline that shows where a window is going to be
local ghost
local function preview(x, y, width, h)
  if ghost and x and ghost.x == x and ghost.y == y and ghost.w == width and ghost.h == h then return end
  if ghost then v.freeLayer(ghost.layer) ghost = nil end
  if not x then return end
  local ok, layer = pcall(v.newLayer, x, y, width, h)
  if not ok then return end
  v.setLayer(layer)
  v.fill(4, 4, width - 8, h - 8, theme.accent, 0.25, 14)
  v.outline(4, 4, width - 8, h - 8, theme.accent2, 3, 14, 0.9)
  ghost = {x = x, y = y, w = width, h = h, layer = layer}
  above()
end

function close(w)
  if not w.layer then return end
  if cover.full and cover.full.w == w then cover.off() end
  v.freeLayer(w.layer)
  w.layer = nil
  if w.closed then w:closed() end
  for i, k in ipairs(windows) do if k == w then table.remove(windows, i) break end end
  if focus == w then focus = nil end
  if drag and drag.window == w then drag = nil end
  if focus then drawBar() else raiseTop() end
end

-- ------------------------------------------------------------------ switching on, and the lock

local booted, bare, lockLayer
local function cup(x, y, k, color)
  v.fill(x, y + 20 * k, 44 * k, 40 * k, color, 1, math.floor(11 * k))
  v.outline(x + 36 * k, y + 26 * k, 24 * k, 24 * k, color, math.floor(6 * k), math.floor(12 * k))
  for i = 0, 2 do v.line(x + (10 + i * 12) * k, y, x + (10 + i * 12) * k, y + 12 * k, color, math.floor(5 * k), 0.6) end
end
local function boot()
  local cx, cy = W / 2, H / 2 - 40
  v.setLayer(0)
  if v.hold then v.hold(false) end
  v.clear(0)
  v.gradient(0, 0, W, H, 0x17120F, 0x2C1E16, true)
  v.circle(cx, cy, 150, 0xC8803C, 0.07) v.circle(cx, cy, 105, 0xC8803C, 0.08)
  cup(cx - 46, cy - 64, 1.7, 0xF1E3D3)
  middle(0, cy + 72, W, 44, "CoffeeOS", 0xF1E3D3, 34, "bold")
  middle(0, cy + 118, W, 22, "версія " .. VERSION, 0xA08C7C, 15)
  v.fill(cx - 130, cy + 168, 260, 6, 0xFFFFFF, 0.12, 3)
  for i = 1, 12 do
    v.fill(cx - 130, cy + 168, math.max(6, 260 * math.min(1, i / 12 + math.sin(i) / 30)), 6, theme.accent2, 1, 3)
    computer.pullSignal(0.1)
  end
end

-- enough to keep a friend out, not a thief: the disk itself isn't encrypted
local function digest(salt, text)
  local h = 0x3BF29CE484222325
  for i = 1, 300 do
    local s = salt .. text .. i
    for k = 1, #s do h = (h ~ s:byte(k)) * 0x100000001B3 h = h ~ (h >> 29) end
  end
  return string.format("%016x", h)
end
local function passRight(t)
  local salt, h = (settings.pass or ""):match("^(%w+):(%w+)$")
  return not salt or digest(salt, t) == h
end
local typed, wrong, tries, waitTill = "", false, 0, 0
local lockBase
local function dropLock() for _, l in ipairs {lockLayer or false, lockBase or false} do if l then pcall(v.freeLayer, l) end end lockLayer, lockBase = nil, nil end
function showLock()
  if not lockLayer then
    lockBase = v.newLayer(0, 0, W, H)
    v.setLayer(lockBase)
    v.clear(0x120E0C)
    anyPicture(0, 0, W, H, settings.wallpaper)
    v.fill(0, 0, W, H, 0x000000, 0.55)
    lockLayer = v.newLayer(0, 0, W, H)
  end
  v.setLayer(lockLayer)
  v.clear()
  local cx, cy = W // 2, H // 2
  local d = os.date("*t")
  middle(0, cy - 262, W, 90, clock(), 0xFFFFFF, 76, "bold")
  middle(0, cy - 170, W, 26, DAYS[d.wday] .. ", " .. d.day .. " " .. MONTHS[d.month], 0xD8D0C8, 19)
  cup(cx - 26, cy - 116, 1, 0xF1E3D3)
  if settings.pass then
    v.fill(cx - 160, cy - 26, 320, 48, 0x000000, 0.45, 14)
    v.outline(cx - 160, cy - 26, 320, 48, wrong and theme.red or 0xFFFFFF, 2, 14, wrong and 1 or 0.35)
    local n = unicode.len(typed)
    if n == 0 then middle(cx - 160, cy - 26, 320, 48, "Пароль", 0xBBB3AC, 18)
    else for i = 1, math.min(n, 18) do v.circle(cx - math.min(n, 18) * 8 + i * 16 - 8, cy - 2, 5, 0xFFFFFF) end end
    local left = math.ceil(waitTill - computer.uptime())
    middle(0, cy + 32, W, 24, left > 0 and "Забагато спроб, зачекай " .. left .. " с" or wrong and "Неправильний пароль" or "Enter — увійти", wrong and 0xF29A94 or 0xD8D0C8, 16)
  else middle(0, cy - 14, W, 24, "Клацни або натисни будь-яку клавішу", 0xD8D0C8, 17) end
  -- what has come while nobody was looking
  local rows = math.min(4, unread, #passed, (H - cy - 90) // 62)
  for i = 1, rows do
    local n, y = passed[i], cy + 70 + (i - 1) * 62
    v.fill(cx - 210, y, 420, 54, 0x000000, 0.45, 12)
    icon(n.app or "ask", cx - 200, y + 9, 36)
    v.text(cx + 198 - v.textWidth(n.time, 13), y + 8, n.time, 0xBBB3AC, 13)
    v.text(cx - 152, y + 7, fit(n.title, 290, 15, "bold"), 0xFFFFFF, 15, "bold")
    v.text(cx - 152, y + 29, fit(n.text, 340, 14), 0xCFC7BF, 14)
  end
  if unread > rows then middle(0, H - 40, W, 22, "Ще сповіщень: " .. unread - rows, 0xD8D0C8, 14) end
end
function lock()
  if grab and grab.layer then pcall(v.freeLayer, grab.layer) end
  grab, band, lifted, target, drag, resize = nil, nil, {}, nil, nil, nil
  preview()
  closePopup()
  closeMenu()
  locked, typed, wrong = true, "", false
  showLock()
end
local start
local function unlock()
  locked, typed, wrong, tries = nil, "", false, 0
  beep(1300, 0.08)
  if bare then start() else dropLock() drawWidgets(true) drawDesk() drawBar() end
end
local lockKeys = {}
function lockKeys.hd_char(c)
  if not settings.pass then unlock() return end
  if computer.uptime() >= waitTill and unicode.len(typed) < 40 then typed, wrong = typed .. c, false showLock() end
end
function lockKeys.hd_down() if not settings.pass then unlock() end end
function lockKeys.hd_key(k)
  if not settings.pass then unlock() return end
  if k == 259 then typed = unicode.len(typed) > 1 and unicode.sub(typed, 1, -2) or "" showLock()
  elseif (k == 257 or k == 335) and computer.uptime() >= waitTill and typed ~= "" then
    if passRight(typed) then unlock() return end
    typed, wrong, tries = "", true, tries + 1
    beep(300, 0.2)
    if tries % 5 == 0 then waitTill = computer.uptime() + 15 end
    showLock()
  end
end

function start()
  W, H, generation = v.getSize()
  if not W then return false end
  if not booted then booted = true loadSettings() boot() locked = settings.pass ~= nil end
  loadSettings()
  loadDesk()
  dropLock()
  widgetLayer, widgetsAre, widgetHits, deskLayer = nil, nil, {}, nil
  grab, band, lifted, target, selected = nil, nil, {}, nil, {}
  if locked then
    toasts, bare = {}, true
    for _, w in ipairs(windows) do w.layer = nil end
    showLock()
    return true
  end
  bare, cover.full = false, nil
  drag, resize, menu, menuLayer, popup, popLayer, ghost = nil, nil, nil, nil, nil, nil, nil
  toasts = {}
  for _, w in ipairs(windows) do w.layer = nil end -- those are gone with the old picture
  local fine, l = pcall(v.newLayer, 0, 0, W, H - BAR)
  deskLayer = fine and l or nil
  wallpaper()
  drawWidgets(true)
  for _, w in ipairs(windows) do
    w.back = nil
    if w.lost then w:lost() end
    w.w, w.h = math.min(w.w, W - 20), math.min(w.h, H - BAR - 10)
    w.x, w.y = math.max(0, math.min(w.x, W - w.w)), math.max(0, math.min(w.y, H - BAR - w.h))
    place(w)
    if w.min then v.showLayer(w.layer, false) end
    redraw(w)
  end
  barLayer = v.newLayer(0, H - BAR, W, BAR)
  drawBar()
  return true
end

-- ------------------------------------------------------------------ programs

-- one line to type in: {text, limit, changed = function(), select = true}
local function field(o)
  local f = {text = o.text or "", limit = o.limit or 1000, off = 0}
  local function cut(a, b) if b < a then return "" end return unicode.sub(f.text, a, b) end
  local function len() return unicode.len(f.text) end
  f.at = len()
  if o.select and f.at > 0 then f.from = 0 end
  function f:pick() if self.from and self.from ~= self.at then return math.min(self.from, self.at), math.max(self.from, self.at) end end
  function f:set(t) self.text = t self.at, self.from = len(), nil end
  function f:put(t)
    local a, b = self:pick()
    a, b = a or self.at, b or self.at
    local room = self.limit - (len() - (b - a))
    if unicode.len(t) > room then t = room > 0 and unicode.sub(t, 1, room) or "" end
    local before, after = cut(1, a), cut(b + 1, len())
    self.text, self.at, self.from = before .. t .. after, a + unicode.len(t), nil
    if o.changed then o.changed() end
  end
  -- the beginning of a word to the left, or its end to the right
  local function word(d)
    local p, n = f.at, len()
    local function letter(i) return not cut(i, i):find("[%s%p]") end
    if d < 0 then
      while p > 0 and not letter(p) do p = p - 1 end
      while p > 0 and letter(p) do p = p - 1 end
    else
      while p < n and not letter(p + 1) do p = p + 1 end
      while p < n and letter(p + 1) do p = p + 1 end
    end
    return p
  end
  local function go(p, shift)
    if shift then f.from = f.from or f.at else f.from = nil end
    f.at = math.max(0, math.min(len(), p))
  end
  function f:char(c) self:put(c) end
  function f:paste(t) self:put((t:gsub("[\r\n].*", ""))) end
  -- true when the key was for the text
  function f:key(k, mods)
    mods = mods or 0
    local shift, ctrl = mods % 2 == 1, mods // 2 % 2 == 1
    local a, b = self:pick()
    if k == 263 then if a and not shift then go(a) else go(ctrl and word(-1) or self.at - 1, shift) end
    elseif k == 262 then if a and not shift then go(b) else go(ctrl and word(1) or self.at + 1, shift) end
    elseif k == 268 then go(0, shift)
    elseif k == 269 then go(len(), shift)
    elseif k == 259 or k == 261 then
      if not a then self.from = math.max(0, math.min(len(), ctrl and word(k == 259 and -1 or 1) or self.at + (k == 259 and -1 or 1))) end
      if self:pick() then self:put("") else self.from = nil end
    elseif ctrl and k == 65 then self.from, self.at = 0, len()
    elseif ctrl and (k == 67 or k == 88) then
      if a then monitor("copy", coffee.user() or "", cut(a + 1, b)) if k == 88 then self:put("") end end
    else return false end
    return true
  end
  -- the letter under the mouse
  function f:to(mx, shift)
    local x, lo, hi = mx - self.x + self.off, 0, len()
    while lo < hi do
      local m = (lo + hi) // 2
      if (v.textWidth(cut(1, m), self.size, self.font) + v.textWidth(cut(1, m + 1), self.size, self.font)) / 2 < x then lo = m + 1 else hi = m end
    end
    go(lo, shift)
  end
  -- only between x and x + width; the clip of the window has to be set again after it
  function f:paint(w, x, y, width, size, color, font)
    self.x, self.size, self.font, self.width = x, size, font, width
    local all, cx = v.textWidth(self.text, size, font), v.textWidth(cut(1, self.at), size, font)
    self.off = math.max(math.min(self.off, cx, math.max(0, all - width + 3)), cx - width + 3, 0)
    v.clip(x, y - 6, width, size * 1.3 + 12)
    local a, b = self:pick()
    if a then
      local l, r = v.textWidth(cut(1, a), size, font), v.textWidth(cut(1, b), size, font)
      l, r = math.max(l, self.off), math.min(r, self.off + width)
      v.fill(x - self.off + l, y - 1, math.max(1, r - l), size * 1.3, theme.accent, 0.55)
    end
    if self.text ~= "" then v.text(x - self.off, y, self.text, color or theme.text, size, font) end
    v.fill(x - self.off + cx, y, 2, size * 1.2, theme.accent2)
    v.clip()
    w.line_ = self
    hit(w, x - 8, y - 9, width + 16, size * 1.3 + 18, function(_, mx) self:to(mx) self.held = true draw(w) end)
  end
  return f
end

-- a small question or notice: {title, text, input = "", ok = "Так", danger = true, done = function(text), cancel = function()}
local dialog = {id = "ask", name = "Повідомлення", many = true}
function dialog.new(d)
  local lines = {}
  for line in (tostring(d.text or "") .. "\n"):gmatch("(.-)\n") do
    local cur = ""
    for word in line:gmatch("%S+%s*") do
      if cur ~= "" and v.textWidth(cur .. word, 16) > 405 then lines[#lines + 1] = cur cur = "" end
      cur = cur .. word
    end
    if #lines < 8 then lines[#lines + 1] = cur end
  end
  local w = {w = 450, h = 118 + #lines * 23 + (d.input and 50 or 0), title = d.title, center = true, fixed = true, input = d.input and field {text = d.input}}
  local finished
  function w:closed() if not finished and d.cancel then d.cancel() end end
  local function finish() finished = true close(w) if d.done then d.done(w.input and w.input.text) end end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    for i, l in ipairs(lines) do v.text(x + 20, y + 14 + (i - 1) * 23, l, theme.text, 16) end
    if self.input then
      local fy = y + 18 + #lines * 23
      v.fill(x + 20, fy, width - 40, 38, theme.field, 1, 9)
      v.outline(x + 20, fy, width - 40, 38, theme.accent, 2, 9)
      self.input:paint(self, x + 32, fy + 9, width - 64, 17)
    end
    local by = y + height - 50
    press(self, x + width - 130, by, 110, 34, d.ok or "Добре", finish, d.danger and theme.red)
    if d.done and not d.single then press(self, x + width - 250, by, 110, 34, "Скасувати", function() close(self) end, theme.title) end
  end
  function w:char(c) if self.input then self.input:char(c) draw(self) end end
  function w:paste(t) if self.input then self.input:paste(t) draw(self) end end
  function w:key(k, mods)
    if k == 257 or k == 335 then finish() elseif self.input and self.input:key(k, mods) then draw(self) end
  end
  return w
end
function message(title, text) return open(dialog, {title = title, text = text}) end

-- what programs get
local user, wanted
local lastTouch = 0
local bests, sounds, pixels = {}, {}, setmetatable({}, {__mode = "v"})
coffee = {
  jobs = {},
  windows = function() return windows end,
  -- the record of a game; with keep it goes to the disk
  best = function(name, n, keep)
    bests[name] = bests[name] or tonumber(fs.read(fs.home(), "coffee/" .. name .. ".txt") or "") or 0
    if n > bests[name] and keep then bests[name] = n fs.write(fs.home(), "coffee/" .. name .. ".txt", string.format("%d", n // 1)) end
    return math.floor(math.max(n, bests[name]))
  end,
  user = function() return user end,
  v = v, theme = theme, fs = fs, settings = settings, accents = accents, wallpapers = wallpapers, version = VERSION, picture = picture,
  inside = inside, middle = middle, hit = hit, press = press, draw = draw, open = open, close = close, message = message,
  -- a small picture made of letters, "w=FFFFFF,k=000000|.kk./kwwk", every letter k by k points
  pix = function(x, y, k, art, flip)
    x, y = x // 1, y // 1
    local a = pixels[art]
    if not a then
      a = {colors = {}, rows = {}}
      for c, n in art:match("^[^|]*"):gmatch("(.)=(%x+)") do a.colors[c] = tonumber(n, 16) end
      for r in art:match("|(.*)$"):gmatch("[^/]+") do a.rows[#a.rows + 1] = r end
      pixels[art] = a
    end
    if v.pixels then v.pixels(x, y, #a.rows[1] * k, #a.rows * k, art, flip or false) return end
    for j, r in ipairs(a.rows) do
      if flip then r = r:reverse() end
      local i = 1
      while i <= #r do
        local c, n = r:sub(i, i), i
        while r:sub(n + 1, n + 1) == c do n = n + 1 end
        if a.colors[c] then v.fill(x + (i - 1) * k, y + (j - 1) * k, (n - i + 1) * k, k, a.colors[c]) end
        i = n + 1
      end
    end
  end,
  -- a sound holds everything up for a moment, so it waits until the picture is done
  beep = function(f, d) if #sounds < 4 then sounds[#sounds + 1] = {f, d} end end,
  saveSettings = saveSettings, icon = function(...) return icon(...) end, popup = function(x, y, items) openPopup(x, y, items) end, notify = function(...) notify(...) end,
  -- from a place on a window's layer to the screen
  at = function(w, x, y) if cover.full and cover.full.w == w then return cover.full.x + (x - M) * cover.full.k, cover.full.y + (y - M) * cover.full.k end return w.x - M + x, w.y - M + y end,
  zoom = function(w) return cover.full and cover.full.w == w and cover.full.k or 1 end,
  ask = function(d) return open(dialog, d) end, field = field,
  size = function() return W, H end,
  title = function(w, t) if w.title ~= t then w.title = t if w.layer then redraw(w) drawBar() end end end,
  refresh = function()
    applySettings()
    wallpaper()
    drawWidgets(true)
    for _, w in ipairs(windows) do redraw(w) end
    drawBar()
  end,
  restart = function() running, reboot = false, true end,
  monitor = monitor, devices = devices, production = production, short = short, long = long, fit = fit, photo = photo, anyPicture = anyPicture, drawing = drawing,
  bar = function() drawBar() end, todo = todo, widgets = function() drawWidgets(true) end, reframe = function(w) if w.layer then redraw(w) end end,
  passed = passed, seen = function() unread = 0 end,
  openFile = function(p, d) openFile(p, d) end,
  -- a picture or a text of the main disk goes on a sheet in the editor, ready to be printed
  canPrint = function(p) return v.print and (p:find("%.paint$") or p:find("%.jpe?g$") or p:find("%.page$") or p:find("%.txt$") or p:find("%.md$") or p:find("%.log$") or p:find("%.lua$") or p:find("%.cfg$")) and true or nil end,
  printFile = function(p) if p:find("%.paint$") or p:find("%.jpe?g$") then coffee.printPhoto(p) else open("printer", {path = p, print = true}) end end,
  layOut = function(p) open("printer", {path = p, print = true}) end,
  -- nothing but the picture, without edges; the sheet gets its shape
  printPhoto = function(p)
    local a = component.list("hdprinter", true)()
    if not a then message("Принтера не видно", "Постав блок «Принтер» поруч з комп'ютером, під'єднай кабелем або бездротовим мостом") return end
    local d = fs.read(fs.home(), p)
    if not d then message("Не друкується", "Файл не відкрився") return end
    local pw, ph = 832, 450
    if p:find("%.jpe?g$") then pw, ph = jpegSize(d)
    else for x, y, x2, y2 in d:gmatch("(-?%d+) (-?%d+) (-?%d+) (-?%d+) %d+ %d+ %d") do pw, ph = math.max(pw, tonumber(x), tonumber(x2)), math.max(ph, tonumber(y), tonumber(y2)) end end
    if not pw or pw < 1 or ph < 1 then message("Не друкується", "Це не картинка JPEG") return end
    local k = 1000 / math.max(pw, ph)
    local w, h = math.max(100, math.floor(pw * k)), math.max(100, math.floor(ph * k))
    coffee.ask {title = "Друкувати картинку", text = "Без полів і тексту. Скільки копій?", input = "1", ok = "Друкувати", done = function(t)
      local n = math.max(1, math.min(32, math.floor(tonumber(t) or 1)))
      local l = v.newLayer(0, 0, w, h)
      v.showLayer(l, false)
      v.setLayer(l)
      anyPicture(0, 0, w, h, p)
      local ok, why = v.print(l, a, (p:match("([^/]*)%.[^.]*$") or "Картинка"), n, 1, 1, w, h)
      v.freeLayer(l)
      if ok then notify("Принтер", n == 1 and "Друкую картинку" or "Друкую копій: " .. n, "printer") else message("Не друкується", why or "?") end
    end}
  end, lock = function() lock() end,
  setPassword = function(t)
    if t then
      local salt = ""
      for _ = 1, 8 do salt = salt .. string.char(math.random(97, 122)) end
      settings.pass = salt .. ":" .. digest(salt, t)
    else settings.pass = nil end
    return saveSettings()
  end,
  passRight = passRight,
  -- a column of settings that can be longer than its place: rows put themselves one under another. Its window calls C.slide(self, x) in move,
  -- self.held = nil in up and C.turn(self, d) in scroll
  panel = function(w, x, y, width, height, key)
    w.tops, w.falls = w.tops or {}, w.falls or {}
    local p = {x = x, width = width, y = y - (w.tops[key] or 0)}
    local function seen(h) return p.y + h > y and p.y < y + height end
    local function click(cx, cy, cw, ch, f)
      local a, b = math.max(cy, y), math.min(cy + ch, y + height)
      if b > a then hit(w, cx, a, cw, b - a, f) end
    end
    v.clip(x - 4, y, width + 8, height)
    function p.gap(n) p.y = p.y + n end
    function p.head(t) if seen(24) then v.text(x, p.y + 6, fit(t, width, 13, "bold"), theme.dim, 13, "bold") end p.y = p.y + 27 end
    function p.words(t)
      local cur = ""
      local function out() if seen(20) then v.text(x, p.y, cur, theme.dim, 13) end p.y = p.y + 18 end
      for word in t:gmatch("%S+%s*") do if cur ~= "" and v.textWidth(cur .. word, 13) > width then out() cur = "" end cur = cur .. word end
      out()
      p.y = p.y + 6
    end
    local function key_(cx, cy, cw, ch, t, f, on, size)
      v.fill(cx, cy, cw, ch, on and theme.accent or theme.title, 1, 9)
      middle(cx, cy, cw, ch, fit(t, cw - 8, size or 15), on and 0xFFFFFF or theme.text, size or 15)
      click(cx, cy, cw, ch, function(_, a, b) f(a, b) if w.layer then draw(w) end end)
    end
    function p.button(t, f, on, h) h = h or 32 if seen(h) then key_(x, p.y, width, h, t, f, on) end p.y = p.y + h + 6 end
    -- several in a line: {name, f, on}
    function p.line(l, cols)
      cols = cols or #l
      local cw = (width - (cols - 1) * 6) / cols
      for i, b in ipairs(l) do
        if (i - 1) % cols == 0 and i > 1 then p.y = p.y + 36 end
        if seen(30) then key_(x + (i - 1) % cols * (cw + 6), p.y, cw, 30, b[1], b[2], b[3], cw < 60 and 14 or nil) end
      end
      p.y = p.y + 38
    end
    function p.step(name, now, set, least, most, by, write)
      if seen(30) then
        v.text(x, p.y + 6, fit(name, width - 104, 15), theme.text, 15)
        v.fill(x + width - 98, p.y, 98, 28, theme.title, 1, 9)
        middle(x + width - 70, p.y, 42, 28, write and write(now) or tostring(now), theme.text, 14)
        for i, d in ipairs {-1, 1} do
          local bx = x + width - (i == 1 and 98 or 30)
          middle(bx, p.y, 30, 27, d < 0 and "−" or "+", theme.text, 17)
          click(bx, p.y, 30, 28, function() set(math.max(least, math.min(most, now + d * (by or 1)))) if w.layer then draw(w) end end)
        end
      end
      p.y = p.y + 34
    end
    -- one of many: l is a list of {value, name}
    function p.pick(name, l, now, set)
      if seen(56) then
        v.text(x, p.y, name, theme.dim, 13, "bold")
        local t = "?"
        for _, o in ipairs(l) do if o[1] == now then t = o[2] end end
        v.fill(x, p.y + 20, width, 32, theme.title, 1, 9)
        v.text(x + 12, p.y + 27, fit(t, width - 40, 15), theme.text, 15)
        local ax, ay = x + width - 20, p.y + 36
        v.line(ax - 5, ay - 2, ax, ay + 3, theme.dim, 2)
        v.line(ax, ay + 3, ax + 5, ay - 2, theme.dim, 2)
        click(x, p.y + 20, width, 32, function()
          local m = {}
          for _, o in ipairs(l) do m[#m + 1] = {o[2], function() set(o[1]) if w.layer then draw(w) end end} end
          local sx, sy = coffee.at(w, x, ay + 20)
          openPopup(sx, sy, m)
        end)
      end
      p.y = p.y + 60
    end
    function p.slider(name, now, least, most, set)
      if seen(44) then
        v.text(x, p.y, name, theme.dim, 13, "bold")
        local k = math.max(0, math.min(1, (now - least) / (most - least)))
        v.fill(x, p.y + 28, width, 5, theme.title, 1, 2)
        v.fill(x, p.y + 28, width * k, 5, theme.accent, 1, 2)
        v.circle(x + width * k, p.y + 30, 8, 0xFFFFFF)
        click(x - 6, p.y + 18, width + 12, 26, function(_, mx)
          w.held_ = function(q) set(least + math.max(0, math.min(1, (q - x) / width)) * (most - least)) end
          w.held_(mx)
          if w.layer then draw(w) end
        end)
      end
      p.y = p.y + 50
    end
    function p.switch(name, on, set)
      if seen(28) then
        v.text(x, p.y + 4, fit(name, width - 56, 15), theme.text, 15)
        v.fill(x + width - 46, p.y, 46, 24, on and theme.accent or theme.line, 1, 12)
        v.circle(x + width - (on and 12 or 34), p.y + 12, 9, 0xFFFFFF)
        click(x, p.y - 2, width, 28, function() set(not on) if w.layer then draw(w) end end)
      end
      p.y = p.y + 34
    end
    -- squares of colour or pictures of items: l is a list of {value, colour or item}
    function p.squares(l, now, set, cols)
      cols = cols or 6
      local s = (width - (cols - 1) * 5) / cols
      for i, o in ipairs(l) do
        local cx, cy = x + (i - 1) % cols * (s + 5), p.y + (i - 1) // cols * (s + 5)
        if cy + s > y and cy < y + height then
          if type(o[2]) == "number" then v.fill(cx, cy, s, s, o[2], 1, 7) else v.fill(cx, cy, s, s, theme.title, 1, 7) v.item(cx + (s - 32) // 2, cy + (s - 32) // 2, 32, o[2]) end
          if o[1] == now then v.outline(cx - 1, cy - 1, s + 2, s + 2, 0xFFFFFF, 3, 8) end
          click(cx, cy, s, s, function() set(o[1], o) if w.layer then draw(w) end end)
        end
      end
      p.y = p.y + math.ceil(#l / cols) * (s + 5) + 6
    end
    function p.custom(h, f) if seen(h) then f(p.y, click) end p.y = p.y + h end
    function p.done()
      v.clip()
      local all = p.y + (w.tops[key] or 0) - y
      w.falls[key] = {x - 8, y, width + 16, height, math.max(0, all - height)}
      if (w.tops[key] or 0) > w.falls[key][5] then w.tops[key] = w.falls[key][5] end
      if all > height then v.fill(x + width + 3, y + height * (w.tops[key] or 0) / all, 3, height * height / all, theme.line, 1, 1) end
    end
    return p
  end,
  -- the wheel over one of its panels
  turn = function(w, d, mx)
    for k, f in pairs(w.falls or {}) do if mx and mx >= f[1] and mx < f[1] + f[3] then w.tops[k] = math.max(0, math.min(f[5], (w.tops[k] or 0) - d * 60)) draw(w) return true end end
  end,
  -- the mouse goes on with a slider in its hand; true while there is one
  slide = function(w, mx)
    if not w.held_ then return end
    w.held_(mx)
    if computer.uptime() - (w.drawnAt or 0) > 0.05 then w.drawnAt = computer.uptime() draw(w) end
    return true
  end,
  -- some programs come in two editions: the newer one needs a newer mod
  file = function(id)
    local new = {holo = {"hd_holo", "hologram"}, print3d = {"maker", "cubes"}, printer = {"page", "print"}}
    return new[id] and v[new[id][2]] and new[id][1] or id
  end,
  -- a picture from the internet; done(name of the file) once it is on the disk
  fetch = function(address, done)
    if address:sub(1, 5) == "data:" or #address > 4000 then return false, "Це не адреса, а сама картинка, зашита в текст (так робить пошук Google). Відкрий картинку на її сайті й скопіюй адресу там" end
    local ok, why = monitor("fetchPicture", user or "", address)
    if not ok then return false, "Картинку завантажує гра гравця біля комп'ютера, а поряд нікого немає" end
    wanted = done
    return true
  end,
}

do
  local f = load(fs.read(computer.getBootAddress(), "coffee/apps/icons.lua") or "", "=icons")
  icon = f and f(v, coffee) or icon
end

-- games that are only read when somebody starts them: their name, their color, and whether they are too fast for the computer itself
coffee.plays = {
  chess = {"Шахи", 0x8C5F3B}, checkers = {"Шашки", 0xA83E30}, sea = {"Морський бій", 0x2F6CA8}, guns = {"Артилерія", 0x5C8FB0, true}, hockey = {"Аерохокей", 0x8FB6CF, true},
  td = {"Оборона бази", 0x4F8146, true}, brick = {"Арканоїд", 0x5A3A86, true}, space = {"Космос", 0x332B5E, true}, race = {"Гонки", 0xB8604A, true}, farm = {"Кавова ферма", 0x7A5A34, true},
  bubble = {"Кульки", 0x4A86A8, true}, sudoku = {"Судоку", 0xC79A63}, pool = {"Більярд", 0x236B4E, true},
  surge = {"Кролик Сьордж", 0x2E9BD6, true},
}
-- what they stand on
function coffee.kit(id)
  local f, why = load(fs.read(computer.getBootAddress(), "coffee/apps/kit.lua") or "error('no kit.lua', 0)", "=kit")
  if not f then error(why, 0) end
  return f(coffee, id)
end

local function loadApp(disk, name, id)
  -- the cellar has always been here, and runs with its player where the mod can do it
  if id == "cellar" and v.games then
    for _, n in ipairs(v.games()) do if n == id then
      local a = {name = coffee.catalog[id][1], color = 0x7A2E2E, id = id}
      function a.new()
        local f, why = load(fs.read(computer.getBootAddress(), "coffee/apps/play.lua") or "error('no play.lua', 0)", "=play")
        if not f then error(why, 0) end
        return f(coffee, id, a.name, fs.read(computer.getBootAddress(), "coffee/apps/cellar.lua") or "")
      end
      apps[#apps + 1] = a
      return a
    end end
  end
  if coffee.plays[id] then
    local a = {name = coffee.plays[id][1], color = coffee.plays[id][2], id = id}
    function a.new()
      if coffee.plays[id][3] and v.play then
        local f, why = load(fs.read(computer.getBootAddress(), "coffee/apps/play.lua") or "error('no play.lua', 0)", "=play")
        if not f then error(why, 0) end
        return f(coffee, id, a.name, fs.read(computer.getBootAddress(), "coffee/apps/" .. id .. ".lua") or "")
      end
      -- a computer with ordinary memory has room for one of them
      if computer.totalMemory() < 3 << 20 then
        for _, w in ipairs({table.unpack(windows)}) do
          if coffee.plays[w.app.id] and w.app ~= a then notify(w.app.name .. ": закрито", "Бракує пам'яті на дві гри", w.app.id) close(w) end
        end
      end
      -- the others that nobody plays now make room
      for _, q in ipairs(apps) do
        local used = q == a
        for _, w in ipairs(windows) do used = used or w.app == q end
        if not used then q.real = nil end
      end
      if not a.real then
        local ok, why = pcall(function()
          local f, bad = load(fs.read(computer.getBootAddress(), "coffee/apps/" .. id .. ".lua") or "error('Немає файла гри', 0)", "=" .. id)
          if not f then error(bad, 0) end
          a.real = f(coffee)
        end)
        if not ok then
          a.real = nil
          if tostring(why):find("not enough memory", 1, true) then why = "Комп'ютеру бракує пам'яті. Закрий інші вікна або постав HD-пам'ять" end
          error(why, 0)
        end
      end
      local w = a.real.new()
      return w
    end
    apps[#apps + 1] = a
    return a
  end
  local text, why = fs.read(disk, name)
  local f, a
  if text then f, why = load(text, "=" .. id) end
  if f then f, a = pcall(f, coffee) why = a end
  if not f or type(a) ~= "table" or not a.name or not a.new then return nil, tostring(why) end
  a.id = id
  apps[#apps + 1] = a
  return a
end

-- programs that are put in from the store: name, what it is for
coffee.catalog = {
  web = {"Браузер", "Сайти, YouTube і Twitch просто в грі"},
  energy = {"Пристрої", "Реактор, МФСУ, генератори, графіки"},
  stock = {"Склад", "Що й скільки лежить у скринях"},
  home = {"Дім", "Світло, важелі й автоматика"},
  drone = {"Дрон", "Політ від першої особи"},
  holo = {"Голограма", "Ялинка, база, батарея, планета, своя модель"},
  turret = {"Захист", "Турелі, свої й чужі, тривога"},
  robot = {"Робот", "Копає, будує й доглядає ліс"},
  sorter = {"Сортувальник", "Перетягни річ на скриню, і це вже правило"},
  geo = {"Геоаналізатор", "Що під землею, шар за шаром"},
  radar = {"Радар", "Хто рухається біля датчика"},
  guard = {"Охорона", "Хто приходив і хто відкривав скрині"},
  notes = {"Нотатки", "Редактор текстів і програм"},
  todo = {"Список справ", "Спільні справи з галочками й карткою на столі"},
  paint = {"Малювання", "Намалюй що завгодно, навіть шпалери"},
  calc = {"Калькулятор", "Рахує й пам'ятає"},
  radio = {"Радіо", "Лише звук. Грає з монітора й колонок"},
  printer = {"Редактор", "Тексти з картинками: набери й надрукуй"},
  print3d = {"3D-принтер", "Склади свій блок і надрукуй"},
  tetris = {"Тетріс", "Класика: стрілки рухають, пробіл кидає"},
  g2048 = {"2048", "Складай однакові числа стрілками"},
  mines = {"Сапер", "Знайди всі міни й не підірвись"},
  snake = {"Змійка", "Їж яблука й не врізайся"},
  cellar = {"Підвал", "Стрілялка від першої особи"},
  tanks = {"Танчики", "Захисти каву, можна удвох"},
  maze = {"Лабіринт", "Збери зерна, втечи від жуків"},
  runner = {"Біг", "Стрибай через цукор і ложки"},
  cards = {"Косинка", "Пасьянс на вечір"},
  spider = {"Павук", "Пасьянс на дві колоди, 1, 2 або 4 масті"},
  words = {"Словко", "Вгадай слово за шість спроб"},
  pong = {"Понг", "Проти компа або удвох"},
  chess = {"Шахи", "Проти комп'ютера або удвох"},
  checkers = {"Шашки", "Бити треба обов'язково"},
  sea = {"Морський бій", "Класика або з технікою"},
  guns = {"Артилерія", "Кут, сила, вітер. Можна удвох"},
  hockey = {"Аерохокей", "Мишкою, до семи голів"},
  td = {"Оборона бази", "Башти, хвилі й боси"},
  brick = {"Арканоїд", "Із власним редактором рівнів"},
  space = {"Космос", "Хвилі, покращення й боси"},
  race = {"Гонки", "Три траси й рекорди кола"},
  farm = {"Кавова ферма", "Росте, навіть коли гра закрита"},
  bubble = {"Кульки", "Три однакові зникають"},
  sudoku = {"Судоку", "Підказка пояснює кожен хід"},
  pool = {"Більярд", "Вісімка проти комп'ютера або удвох"},
  surge = {"Кролик Сьордж", "Платформер на швидкість: петлі, труби, вода"},
  clock = {"Годинник", "Таймер, секундомір і будильник"},
  tasks = {"Диспетчер", "Пам'ять, вікна й робота у фоні"},
  piano = {"Піаніно", "Грай і записуй мелодії"},
  convert = {"Конвертер", "Незер, енергія, стаки, час"},
}
coffee.shelf = {"web", "energy", "stock", "home", "turret", "robot", "sorter", "geo", "holo", "radar", "drone", "guard", "notes", "todo", "paint", "calc", "radio", "printer", "print3d", "clock", "convert", "tasks", "piano", "cellar", "tanks", "maze", "runner", "cards", "spider", "words", "pong", "tetris", "g2048", "mines", "snake", "surge", "chess", "checkers", "sea", "guns", "hockey", "td", "brick", "space", "race", "farm", "bubble", "sudoku", "pool"}
coffee.games = {piano = true, paint = true, cellar = true, tanks = true, maze = true, runner = true, cards = true, spider = true, words = true, pong = true, tetris = true, g2048 = true, mines = true, snake = true}
for id in pairs(coffee.plays) do coffee.games[id] = true end
-- what the mod of the monitor can do; a program that needs more isn't offered
function coffee.can(name)
  local m = v.getMonitor()
  local ok, l = pcall(component.methods, m)
  return ok and l and l[name] ~= nil or v[name] ~= nil
end
do
  local NEEDS = {turret = "getTurrets", robot = "getRobots", drone = "getDrones", cellar = "view", tanks = "pixels"}
  for id in pairs(coffee.plays) do NEEDS[id] = "scene" end NEEDS.surge = "games"
  for i = #coffee.shelf, 1, -1 do local n = NEEDS[coffee.shelf[i]] if n and not coffee.can(n) then table.remove(coffee.shelf, i) end end
end
function coffee.has(id) return ("," .. settings.apps .. ","):find("," .. id .. ",", 1, true) ~= nil end
-- started from a floppy that somebody has taken out since
function coffee.lost() local ok, t = pcall(component.type, computer.getBootAddress()) return not (ok and t) end
function coffee.install(id)
  if byId(id) or not coffee.catalog[id] then return true end
  local a, why = loadApp(computer.getBootAddress(), "coffee/apps/" .. coffee.file(id) .. ".lua", id)
  if not a then return false, coffee.lost() and "Диск або дискету, з якої запущено CoffeeOS, від'єднано. Поверни її або перезапусти комп'ютер" or why end
  if not coffee.has(id) then settings.apps = settings.apps == "" and id or settings.apps .. "," .. id end
  local ok, e = saveSettings()
  changed()
  drawWidgets(true)
  drawBar()
  return ok, e
end
-- it only goes from the desktop and the menu; what it has saved stays, and what is counted in the background goes on
function coffee.remove(id)
  local l = {}
  for k in settings.apps:gmatch("[^,]+") do if k ~= id then l[#l + 1] = k end end
  settings.apps = table.concat(l, ",")
  for _, w in ipairs({table.unpack(windows)}) do if w.app.id == id then close(w) end end
  for i, a in ipairs(apps) do if a.id == id then table.remove(apps, i) break end end
  local ok, e = saveSettings()
  changed()
  drawWidgets(true)
  drawBar()
  return ok, e
end
-- a shortcut made by a program
function coffee.toDesk(kind, key, name)
  local it = find(kind, key)
  if it then it.inside = nil else desk[#desk + 1] = {kind = kind, key = key, name = name} end
  changed()
  notify("Додано на робочий стіл", name or label {kind = kind, key = key})
end
function coffee.under(x, y)
  for i = #windows, 1, -1 do
    local w = windows[i]
    if not w.min and inside(x, y, {w.x, w.y, w.w, w.h}) then return w end
  end
end

for _, id in ipairs {"files", "term", "store", "settings", "system", "center", "view", "news"} do
  local a, why = loadApp(computer.getBootAddress(), "coffee/apps/" .. coffee.file(id) .. ".lua", id)
  if not a then error("CoffeeOS: " .. id .. ": " .. why, 0) end
end

-- a folder of the desktop, opened
apps[#apps + 1] = {id = "folder", name = "Папка", hidden = true, icon = function(x, y, size) icon("dir", x, y, size) end, new = function(dir)
  local w = {w = 500, h = 372, fixed = true, center = true, dir = dir, title = label(dir), top = 0}
  function w:receive(d) self.dir, self.top = d, 0 self:look() end
  function w:look()
    if not find("dir", self.dir.key) then close(self) return end
    coffee.title(self, label(self.dir))
    draw(self)
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    local l = contents(self.dir)
    self.top = math.max(0, math.min(self.top, math.ceil(#l / 4) - 3))
    if #l == 0 then middle(x, y, width, height - 20, "Порожньо. Перетягни сюди іконку", theme.dim, 16) end
    for i = 1, math.min(12, #l - self.top * 4) do
      local it = l[i + self.top * 4]
      local ix, iy = x + 18 + (i - 1) % 4 * 117, y + 20 + (i - 1) // 4 * 102
      itemIcon(it, ix + 28, iy, 56)
      local t = fit(label(it), 110, 14)
      v.text(ix + 56 - v.textWidth(t, 14) / 2, iy + 62, t, theme.text, 14)
      hit(self, ix, iy - 6, 112, 92, function(b, mx, my)
        local sx, sy = coffee.at(self, mx, my)
        if b == 1 then itemMenu(it, sx, sy) else hold(it, {it}, sx, sy, mx - ix - 28 + 32, my - iy + 8) end
      end)
    end
  end
  function w:scroll(d) self.top = self.top - d draw(self) end
  return w
end}

loadSettings()
if settings.base ~= "1" then
  -- before 1.0 these were a part of the system: whoever had them keeps them
  local d = fs.home()
  local before = d and invoke(d, "exists", "coffee/settings.txt") or #devices() > 0
  settings.base = "1"
  if before then settings.apps = "web,energy,stock,guard,notes,paint,calc" .. (settings.apps ~= "" and "," .. settings.apps or "") end
  saveSettings()
end
for id in settings.apps:gmatch("[^,]+") do if coffee.catalog[id] and not byId(id) then loadApp(computer.getBootAddress(), "coffee/apps/" .. coffee.file(id) .. ".lua", id) end end

function openFile(p, d)
  d = d or fs.home()
  local f = {disk = d, path = p}
  if p:find("%.paint$") then open("paint", f)
  elseif p:find("%.jpe?g$") then open("view", f)
  elseif p:find("%.3dm$") and d == fs.home() then open("print3d", f)
  elseif p:find("%.page$") and d == fs.home() and v.print then open("printer", f)
  elseif (invoke(d, "size", p) or 0) > 65536 then message("Завеликий файл", "Редактор відкриває файли до 64 КБ")
  else open("notes", f) end
end

-- the user's own programs: files in the folder apps of the main disk
local broken = {}
do
  local d = fs.home()
  if d and invoke(d, "isDirectory", "apps") then
    for _, n in ipairs(invoke(d, "list", "apps") or {}) do
      if n:find("%.lua$") then
        local a, why = loadApp(d, "apps/" .. n, "my:" .. n)
        if not a then broken[#broken + 1] = {n, why} end
      end
    end
  end
end

-- ------------------------------------------------------------------ mouse and keyboard

local on = {}

local under = coffee.under

local lastTitle, lastTime

local function desktopMenu(x, y)
  openPopup(x, y, {
    {"Нова папка", function() local d = newDir() put(d, (x - 24) // 116 + 1, (y - 24) // 100 + 1) changed() end},
    {"Нова нотатка", function()
      local d, n = fs.home(), 1
      if not d then message("Немає диска", "Встав жорсткий диск, щоб зберігати файли") return end
      while invoke(d, "exists", "notes/Нотатка " .. n .. ".txt") do n = n + 1 end
      local p = "notes/Нотатка " .. n .. ".txt"
      local ok, why = fs.write(d, p, "")
      if not ok then message("Не вийшло", why) return end
      local it = {kind = "file", key = p}
      desk[#desk + 1] = it
      put(it, (x - 24) // 116 + 1, (y - 24) // 100 + 1)
      changed()
      openFile(p)
    end},
    {"Ярлик на сайт", function() shortcut(nil, x, y) end},
    {"Впорядкувати іконки", tidyDesk},
    false,
    {"Шпалери й вигляд", function() open("settings", 1) end},
    {"Віджети", function() open("settings", 2) end},
    false,
    {"Згорнути все", function() for _, w in ipairs({table.unpack(windows)}) do if not w.min then minimize(w) end end end},
    {"Закрити все", function() for _, w in ipairs({table.unpack(windows)}) do close(w) end end, red = true},
  })
end

-- takes hold of a side of a window, from a little outside of it too
local function edge(x, y)
  for i = #windows, 1, -1 do
    local w = windows[i]
    if w.layer and not w.min then
      local l, r, low = x - w.x, w.x + w.w - x, w.y + w.h - y
      if not w.fixed and not w.back and y > w.y + TITLE and l > -9 and r > -9 and low > -9 then
        local corner = low < 32 and r < 42
        local left, right, down = l < 4 or low < 13 and l < 32, r < 4 or corner, low < 13 or corner
        if left or right or down then
          raise(w)
          resize = {window = w, l = l, r = r, low = low, left = left, right = right and not left, down = down}
          return true
        end
      end
      if l >= 0 and r > 0 and low > 0 and y >= w.y then return false end
    end
  end
end

-- a program that turns with the mouse has it to itself, without the edges of the screen
local mouseAt
local function catching()
  local w = not locked and not popup and focus and not focus.min and focus.layer and focus.catches and focus:catches() and focus or nil
  if w == mouseAt and w or not w and mouseAt == false then return end
  local ok, got = pcall(invoke, v.getMonitor(), "catchMouse", w and user or nil)
  mouseAt = ok and got and w or false
end
function on.hd_turn(_, x, y) if mouseAt and mouseAt == focus and focus.turned then focus:turned(x / 1000, y / 1000) end end
function on.hd_open() mouseAt = nil end

function on.hd_down(_, x, y, b)
  if mouseAt and mouseAt == focus then focus:down(0, 0, b) return end
  if cover.full and not popup then
    local lx, ly = inFull(x, y)
    local w = cover.full.w
    if not inside(lx, ly, {w.x, w.y, w.w, w.h}) then return end
    x, y = lx, ly
  elseif popup then
    local p = popup
    closePopup()
    for _, h in ipairs(p) do if inside(x, y, h) then if h.f then h.f() end return end end
    if b ~= 1 then return end
  end
  for i, t in ipairs(toasts) do
    if inside(x, y, {W - 342, t.y, 328, 72}) then
      local a, g = t.app, t.arg
      dropToast(i)
      if a then open(a, g) end
      return
    end
  end
  if menu then
    for _, h in ipairs(menuHits) do
      if inside(x, y, h) then
        closeMenu()
        if h.off then running, reboot = false, h.off == "reboot" elseif h.act then h.act() else open(h.app) end
        return
      end
    end
    closeMenu()
    if inside(x, y - (H - BAR), barHits[1]) then return end
  end
  if y >= H - BAR and not cover.full then
    for _, h in ipairs(barHits) do
      if inside(x, y - (H - BAR), h) then
        local w = h.window
        if h.menu then openMenu()
        elseif h.f then h.f() drawBar()
        elseif h.pin and b == 1 then openPopup(x, H - BAR - 4, {{"Відкрити", function() open(h.app) end}, {"Відкріпити від панелі", function() pin(h.app, false) end}})
        elseif h.app then open(h.app)
        elseif b == 1 then
          openPopup(x, H - BAR - 4, {
            w.min and {"Розгорнути", function() raise(w) end} or {"Згорнути", function() minimize(w) end},
            not w.app.hidden and {pinned(w.app.id) and "Відкріпити від панелі" or "Закріпити на панелі", function() pin(w.app.id, not pinned(w.app.id)) end} or false,
            {"Закрити", function() close(w) end, red = true},
          })
        elseif w == focus and not w.min then minimize(w)
        else raise(w) end
        return
      end
    end
    return
  end
  if b == 0 and not cover.full and edge(x, y) then return end
  local w = cover.full and cover.full.w or under(x, y)
  if not w then
    for _, h in ipairs(widgetHits or {}) do
      if inside(x, y, h) then
        if h.what == "energy" then open("energy")
        elseif h.what == "todo" then open("todo")
        elseif h.what == "done" then
          local l = todo.load()
          if l[h.n] and l[h.n][1] == h.text then l[h.n][2] = true todo.save(l) drawWidgets(true) for _, q in ipairs(windows) do if q.app.id == "todo" then q:receive() end end end
        elseif h.what == "note" then
          coffee.ask {title = "Нотатка на столі", text = "Що написати?", input = fs.read(fs.home(), "coffee/sticker.txt") or "", done = function(t) fs.write(fs.home(), "coffee/sticker.txt", t) drawWidgets(true) end}
        else open("settings", 2) end
        return
      end
    end
    for _, h in ipairs(icons) do
      if inside(x, y, h) then
        local n = #chosen()
        if b == 1 then
          if selected[h.it] and n > 1 then groupMenu(x, y) else if n > 0 then selected = {} drawDesk() end itemMenu(h.it, x, y) end
        else
          if not selected[h.it] and n > 0 then selected = {} drawDesk() end
          hold(h.it, selected[h.it] and chosen() or {h.it}, x, y, x - h[1] - 26 + 32, y - h[2] + 8)
        end
        return
      end
    end
    if b == 1 then desktopMenu(x, y) return end
    if next(selected) then selected = {} drawDesk() end
    band = {x, y}
    return
  end
  raise(w)
  local right = w.x + w.w
  if y < w.y + TITLE then
    if x > right - 34 then close(w)
    elseif x > right - 60 then if w.fixed and not w.grows then minimize(w) else maximize(w) end
    elseif x > right - 86 and (not w.fixed or w.grows) then minimize(w)
    elseif b == 1 then
      openPopup(x, y, {
        {"Згорнути", function() minimize(w) end},
        {"На весь екран", (not w.fixed or w.grows) and function() maximize(w) end or nil},
        {"Ліва половина", not w.fixed and function() maximize(w, "l") end or nil},
        {"Права половина", not w.fixed and function() maximize(w, "r") end or nil},
        false,
        {"Закрити", function() close(w) end, red = true},
      })
    elseif lastTitle == w and computer.uptime() - lastTime < 0.5 then lastTitle = nil maximize(w)
    elseif cover.full then lastTitle, lastTime = w, computer.uptime()
    else
      lastTitle, lastTime = w, computer.uptime()
      drag = {window = w, dx = x - w.x, dy = y - w.y, x = x, y = y}
    end
    return
  end
  local lx, ly = x - w.x + M, y - w.y + M
  for k = #w.hits, 1, -1 do
    if inside(lx, ly, w.hits[k]) then w.hits[k].f(b, lx, ly) return end
  end
  if w.down then w:down(lx, ly, b) end
end

function on.hd_move(_, x, y, b, trail)
  x, y = inFull(x, y)
  if grab then carry(x, y)
  elseif band then
    local x1, y1, x2, y2 = math.min(x, band[1]), math.min(y, band[2]), math.max(x, band[1]), math.min(H - BAR, math.max(y, band[2]))
    if x2 - x1 < 14 or y2 - y1 < 14 then return end
    preview(x1, y1, x2 - x1, y2 - y1)
    local new = false
    for _, h in ipairs(icons) do
      local is = h[1] + 82 > x1 and h[1] + 26 < x2 and h[2] + 56 > y1 and h[2] < y2 or nil
      if is ~= selected[h.it] then selected[h.it], new = is, true end
    end
    if new then drawDesk() end
  elseif resize then
    local w = resize.window
    local least, lowest = w.least and w.least[1] or 380, w.least and w.least[2] or 260
    resize.x, resize.w, resize.h = w.x, w.w, w.h
    if resize.right then resize.w = math.max(least, math.min(W - w.x, x + resize.r - w.x)) end
    if resize.left then
      resize.x = math.max(0, math.min(w.x + w.w - least, x - resize.l))
      resize.w = w.x + w.w - resize.x
    end
    if resize.down then resize.h = math.max(lowest, math.min(H - BAR - w.y, y + resize.low - w.y)) end
    preview(resize.x, w.y, resize.w, resize.h)
  elseif drag then
    local w = drag.window
    if w.back then
      -- a window pulled off its place gets its old size under the mouse
      if math.abs(x - drag.x) + math.abs(y - drag.y) < 12 then return end
      local o = w.back
      drag.dx = math.floor(math.min(o[3] - 100, drag.dx * o[3] / w.w))
      if not shape(w, x - drag.dx, math.max(0, y - drag.dy), o[3], o[4]) then drag = nil return end
    end
    w.x = math.max(80 - w.w, math.min(W - 80, x - drag.dx))
    w.y = math.max(0, math.min(H - BAR - TITLE, y - drag.dy))
    v.moveLayer(w.layer, w.x - M, w.y - M)
    drag.side = nil
    if not w.fixed then
      if x <= 3 then drag.side = "l" preview(0, 0, W // 2, H - BAR)
      elseif x >= W - 4 then drag.side = "r" preview(W // 2, 0, W - W // 2, H - BAR)
      elseif y <= 3 then drag.side = "full" preview(0, 0, W, H - BAR)
      else preview() end
    end
  elseif focus and focus.line_ and focus.line_.held then
    -- selecting with the mouse
    local f = focus.line_
    local was = f.at
    f:to(math.max(f.x - 20, math.min(f.x + f.width + 20, x - focus.x + M)), true)
    if f.at ~= was then draw(focus) end
  elseif focus and focus.move then
    -- the points in between, for whoever draws with them
    if focus.trails and type(trail) == "string" then
      for a, c in trail:gmatch("(%d+),(%d+)") do a, c = inFull(tonumber(a), tonumber(c)) focus:move(a - focus.x + M, c - focus.y + M, b) end
    end
    focus:move(x - focus.x + M, y - focus.y + M, b)
  end
end

function on.hd_up(_, x, y, b)
  if mouseAt and mouseAt == focus then if focus.up then focus:up(0, 0, b) end return end
  x, y = inFull(x, y)
  if grab then letGo(x, y) return end
  if band then band = nil preview() return end
  local d, r = drag, resize
  drag, resize = nil, nil
  preview()
  if r then if r.w then shape(r.window, r.x, r.window.y, r.w, r.h) end return end
  if d then if d.side and d.window.layer then maximize(d.window, d.side ~= "full" and d.side or nil) end return end
  if focus and focus.line_ and focus.line_.held then focus.line_.held = nil return end
  if focus and focus.up then focus:up(x - focus.x + M, y - focus.y + M, b) end
end
function on.hd_web(_, id, what, value) for _, w in ipairs({table.unpack(windows)}) do if w.web and w:web(id, what, value) then return end end end
function on.hd_scroll(_, x, y, d) x, y = inFull(x, y) local w = cover.full and cover.full.w or under(x, y) if w and w.scroll then w:scroll(d, x - w.x + M, y - w.y + M) end end
function on.hd_post(_, from, text) if from ~= v.address then for _, w in ipairs({table.unpack(windows)}) do if w.post then w:post(from, text) end end end end
-- a pilot has changed something in the air: the computer remembers it for the next flight
function on.hd_drone(_, user, kv)
  local k, n = tostring(kv):match("^(%l+)=([%d.]+)$")
  if not k then return end
  local t = {}
  for a, b in (settings.drone or ""):gmatch("(%w+)=([%d.]+)") do if a ~= k then t[#t + 1] = a .. "=" .. b end end
  t[#t + 1] = k .. "=" .. n
  settings.drone = table.concat(t, ";")
  saveSettings()
  for _, w in ipairs({table.unpack(windows)}) do if w.drone then coffee.draw(w) end end
end
function on.hd_keyup(_, k) if focus and focus.keyup then focus:keyup(k) end end
function on.hd_close()
  mouseAt = nil
  on.hd_up(nil, 0, 0, 0)
  for _, w in ipairs(windows) do if w.release then w:release() end end
end
function on.hd_char(_, c)
  if menu then openMenu(search .. c) return end
  if focus and focus.char then focus:char(c) end
end
function on.hd_paste(_, s) if focus and focus.paste then focus:paste((s:gsub("\r", ""))) end end
function on.hd_key(_, k, mods)
  if menu then
    if k == 257 or k == 335 then
      local h = menuHits[1]
      if h and (h.app or h.act) then closeMenu() if h.act then h.act() else open(h.app) end end
    elseif k == 259 and search ~= "" then openMenu(unicode.len(search) > 1 and unicode.sub(search, 1, -2) or "") end
    return
  end
  if focus and focus.key then focus:key(k, mods) end
end
-- a disk was put in or taken out
local function disks(name) return function(_, address, kind)
  if kind ~= "filesystem" then return end
  if name == "removed" and coffee.lost() then notify("Диск системи від'єднано", "Поверни його або перезапусти комп'ютер", "settings") end
  if name == "added" then
    for _, d in ipairs(fs.disks()) do if d.address == address then notify("Під'єднано диск", d.name, "files") end end
  end
  for _, w in ipairs(windows) do if w.app.id == "files" then w:show(true) elseif w.app.id == "settings" then draw(w) end end
end end
on.component_added, on.component_removed = disks("added"), disks("removed")

-- blocks linked with the scanner
function on.hd_devices()
  local all = devices(true)
  local id, name = "energy", "«Пристрої»"
  if #all > 0 and all[#all].kind == "switch" then id, name = "home", "«Дім»" end
  for _, w in ipairs(windows) do if w.app.id == id then draw(w) return end end
  notify("Нові пристрої", coffee.has(id) and "Дивись у програмі " .. name or "Натисни, щоб встановити " .. name, id)
end
function on.motion(...) if coffee.motion then coffee.motion(...) end end
function on.hd_alarm(_, id, name, what, value, who, left)
  if what == "guest" then notify(who .. " поруч", name .. ", за " .. math.floor(value + 0.5) .. " блоків", "guard") beep(900, 0.1) beep(700, 0.15) return
  elseif what == "chest" then notify("Відкрили: " .. name, who, "guard") beep(700, 0.1) return
  elseif what == "rods" then notify("Стрижні закінчуються", name .. ": ще " .. long(value), "energy", id) beep(500, 0.2) return
  elseif what == "dheat" or what == "dshield" then notify(what == "dheat" and "Драконічний реактор гарячий!" or "Поле реактора слабне!", name .. ": " .. math.floor(value * 100) .. "%", "energy", id) for _ = 1, 4 do beep(1900, 0.12) end return
  elseif what == "turret" then notify(name .. " помітила чужого", who, "turret") beep(1500, 0.1) beep(1100, 0.1) return
  elseif what == "alarm" then coffee.alarm = true notify("Тривога!", who, "turret") if coffee.jobs.home then coffee.jobs.home() end return
  elseif what == "calm" then coffee.alarm = nil notify("Відбій тривоги", "", "turret") return
  elseif what == "ammo" then notify(name .. ": закінчуються набої", value < 1 and "Стріляти вже нічим" or "Лишилось пострілів: " .. value // 1, "turret") beep(600, 0.15) beep(450, 0.2) return
  elseif what == "robot" then notify("Робот " .. name, who, "robot") beep(900, 0.1) beep(1200, 0.15) return
  elseif what == "made" then notify("Черга готова", name .. ": " .. who, "energy", id) beep(900, 0.1) beep(1200, 0.15) return
  elseif what == "part" then notify("Компонент перегрівається", name .. ": " .. who .. ", " .. math.floor(value * 100) .. "%" .. (left and left ~= "" and ", згорить через " .. left .. " с" or ""), "energy", id) for _ = 1, 2 do beep(1500, 0.15) end return
  elseif what == "stop" then notify("Аварійна зупинка", name .. ": " .. who, "energy", id) for _ = 1, 4 do beep(1900, 0.12) end return
  elseif what == "norods" then notify("Реактор без стрижнів", name, "energy", id) beep(300, 0.3) return end
  local p = math.floor(value * 100)
  if what == "hot" then notify("Реактор перегрівається!", name .. ": нагрів " .. p .. "%", "energy") for _ = 1, 3 do beep(1800, 0.15) end
  elseif what == "low" then notify("Закінчується енергія", name .. ": лишилось " .. p .. "%", "energy") beep(500, 0.2)
  elseif what == "gone" then notify("Пристрій зник", name .. ": блока немає на місці", "energy") beep(300, 0.2) end
end

local WHY = {["out of paper"] = "закінчився папір", ["out of name tags"] = "немає бірок", ["out of black ink"] = "закінчилось чорне чорнило", ["out of color ink"] = "закінчилось кольорове чорнило", ["output tray full"] = "лоток повний, забери надруковане", ["no power"] = "немає живлення", ["out of empty maps"] = "немає порожніх карт", ["out of writable books"] = "немає книги з пером"}
coffee.printerWhy = function(w) return WHY[w] or w end
function on.openprinter_job(_, _, state, why)
  if state == "blocked" then notify("Принтер чекає", coffee.printerWhy(why), "printer") elseif state == "complete" then notify("Надруковано", "Забери аркуш із принтера", "printer") end
  for _, w in ipairs(windows) do if w.app.id == "printer" and not w.min then draw(w) end end
end
function on.hd_browser(_, who, now, all)
  coffee.browser = {who = who, now = now, all = all}
  for _, w in ipairs(windows) do if w.app.id == "settings" then draw(w) end end
end
-- a picture from the internet, or one dropped on the game's window
function on.hd_blocks(_, words, lines) if coffee.blocks then coffee.blocks(words, lines) end end
-- what the radio begins with
coffee.stations = {
  {"Хіт FM", "http://online.hitfm.ua/HitFM"},
  {"Радіо ROKS", "http://online.radioroks.ua/RadioROKS"},
  {"Kiss FM", "http://online.kissfm.ua/KissFM"},
  {"Радіо Relax", "http://online.radiorelax.ua/RadioRelax"},
  {"Мелодія FM", "http://online.melodiafm.ua/MelodiaFM"},
  {"SomaFM: спокійне", "https://ice1.somafm.com/groovesalad-128-mp3"},
  {"SomaFM: 80-ті", "https://ice1.somafm.com/u80s-128-mp3"},
}
-- a click on the monitor with a player in the hand: the stations of the radio go into it
function on.hd_player(_, who)
  local text, l = fs.read(fs.home(), "coffee/radio.txt") or "", {}
  for n, u in text:gmatch("([^\t\n]+)\t([^\n]+)") do l[#l + 1] = n .. "\t" .. u end
  if text:sub(1, 4) ~= "all\n" then for _, s in ipairs(coffee.stations) do l[#l + 1] = s[1] .. "\t" .. s[2] end end
  monitor("givePlayer", who, table.concat(l, "\n"))
end
-- a program that needs another size, kept about where it is
function coffee.resize(w, width, h)
  if not w.layer then w.w, w.h = width, h return end
  if cover.full then cover.off() end
  width, h = math.min(width, W - 20), math.min(h, H - BAR - 10)
  local x = math.max(10, math.min(math.floor(w.x + (w.w - width) / 2), W - width - 10))
  local y = math.max(5, math.min(w.y, H - BAR - h - 5))
  shape(w, x, y, width, h, w.back)
end
function on.hd_printed() notify("Надруковано", "Забери аркуші з принтера", "printer") end
function on.hd_picture(_, ok, name)
  local done = wanted
  wanted = nil
  if not ok then message("Картинка не завантажилась", name ~= "" and name or "Підходять JPG і PNG до 32 МБ. Перевір адресу: вона має вести на саму картинку, а не на сторінку.") return end
  local d, home = monitor("takePicture"), fs.home()
  if not d or not home then return end
  name = name:gsub("[/\\:*?\"<>|\n]", "")
  if name == "" then name = "картинка" end
  local n, k = name, 1
  while invoke(home, "exists", "pictures/" .. n .. ".jpg") do k = k + 1 n = name .. " " .. k end
  local path = "pictures/" .. n .. ".jpg"
  local good, why = fs.write(home, path, d)
  if not good then pcall(invoke, home, "remove", path) message("Картинка не збереглася", why) return end
  if done then done(path) return end
  coffee.ask {title = "Картинку збережено", text = path .. "\nЗробити її шпалерами?", ok = "Так", done = function() settings.wallpaper = path saveSettings() coffee.refresh() end}
end

-- ------------------------------------------------------------------ updates from GitHub

do
  local BASE = "https://raw.githubusercontent.com/CoFFeMaN101/Coffeeos-opencomputers/main/"
  local FRESH, OLD = "coffee/new", "coffee/old"
  local up = {state = "idle", at = -math.huge}
  coffee.update = up

  -- things that take a while run piece by piece, between everything else
  local jobs = {}
  local function job(f, bad)
    jobs[#jobs + 1] = coroutine.create(function() local ok, why = pcall(f) if not ok then bad(tostring(why):gsub("^[^:]*:%d+: ", "")) end end)
  end
  function coffee.busy() return #jobs > 0 end
  function coffee.work()
    for i = #jobs, 1, -1 do
      coroutine.resume(jobs[i])
      if coroutine.status(jobs[i]) == "dead" then table.remove(jobs, i) end
    end
  end

  local function changed() coffee.updated() end
  local function stop(why) error(why, 0) end

  function up.card() return component.list("internet", true)() end
  function up.disk()
    local b = computer.getBootAddress()
    return b and component.type(b) == "filesystem" and not invoke(b, "isReadOnly") and b or nil
  end

  local function fetch(path, some)
    local card = up.card() or stop("Немає інтернет-карти")
    local r, why = invoke(card, "request", (up.disk() and fs.read(up.disk(), "coffee/source.txt") or BASE):gsub("%s+$", "") .. path)
    if not r then stop("Немає зв'язку: " .. tostring(why)) end
    local till = computer.uptime() + 20
    while true do
      local ok, bad = r.finishConnect()
      if ok then break end
      if ok == nil or computer.uptime() > till then pcall(r.close) stop("GitHub не відповідає" .. (bad and ": " .. tostring(bad) or "")) end
      coroutine.yield()
    end
    local code = r.response()
    if code and code ~= 200 then pcall(r.close) stop(code == 404 and "На GitHub немає такого файлу: " .. path or "GitHub відповів " .. math.floor(code)) end
    local t, n = {}, 0
    while true do
      local p, bad = r.read(8192)
      if not p then if bad then pcall(r.close) stop("Завантаження обірвалося") end break end
      if #p > 0 then
        t[#t + 1], n, till = p, n + #p, computer.uptime() + 20
        if n > 1048576 then pcall(r.close) stop("Файл завеликий") end
        if some then some(n) end
      elseif computer.uptime() > till then pcall(r.close) stop("Завантаження обірвалося") end
      if #p == 0 or #t % 4 == 0 then coroutine.yield() end
    end
    pcall(r.close)
    return table.concat(t)
  end

  -- a text next to the updates, such as the list of radio stations; done(text), or bad(why)
  function coffee.online(path, done, bad) job(function() done(fetch(path)) end, bad) end

  local crcs
  local function crc(s)
    if not crcs then
      crcs = {}
      for i = 0, 255 do local c = i for _ = 1, 8 do c = c & 1 == 1 and 0xEDB88320 ~ c >> 1 or c >> 1 end crcs[i] = c end
    end
    local c = 0xFFFFFFFF
    for i = 1, #s, 4096 do
      for _, b in ipairs({s:byte(i, i + 4095)}) do c = crcs[(c ~ b) & 255] ~ c >> 8 end
      if i // 4096 % 4 == 3 then coroutine.yield() end
    end
    return string.format("%08x", c ~ 0xFFFFFFFF)
  end

  -- the list: "key=value" lines, then "file <size> <crc> <where in the repository> <where on the disk>"
  local function list(text)
    local l = {files = {}, news = {}}
    for line in text:gmatch("[^\r\n]+") do
      local size, sum, from, to = line:match("^file (%d+) (%x+) (%S+) (%S+)$")
      if size then
        if to:find("..", 1, true) or not (to == "init.lua" or to:find("^coffee/[%w_/.]+$")) then stop("Зіпсований список файлів") end
        l.files[#l.files + 1] = {size = tonumber(size), crc = sum, from = from, to = to}
      else
        local k, x = line:match("^(%w+)=(.*)$")
        if k == "news" then l.news[#l.news + 1] = x elseif k then l[k] = x end
      end
    end
    if not tonumber(l.version) or #l.files == 0 then stop("Зіпсований список файлів") end
    return l
  end

  local function older(a, b)
    local p, q = {}, {}
    for n in tostring(a):gmatch("%d+") do p[#p + 1] = tonumber(n) end
    for n in tostring(b):gmatch("%d+") do q[#q + 1] = tonumber(n) end
    for i = 1, math.max(#p, #q) do if (p[i] or 0) ~= (q[i] or 0) then return (p[i] or 0) < (q[i] or 0) end end
    return false
  end

  function up.have() return tonumber(fs.read(up.disk(), "coffee/version") or "") or tonumber(VERSION) end

  function up.check(quiet)
    if up.state == "busy" then return end
    up.state, up.note, up.at = "busy", "Дивлюсь, що нового…", computer.uptime()
    changed()
    job(function()
      local mod, game = monitor("mod")
      up.latest = list(fetch((game or "1.21.1") .. ".txt"))
      up.state, up.note = "idle", nil
      local new = tonumber(up.latest.version) > up.have()
      up.needs = new and up.latest.mod and older(mod or "0", up.latest.mod) and up.latest.mod or nil
      up.ready = new and not up.needs
      if new and quiet then notify("Є оновлення CoffeeOS " .. up.latest.version, "Натисни, щоб подивитись", "settings", 5) end
      changed()
    end, function(why) up.state, up.note = "idle", not quiet and why or nil changed() end)
  end

  local function dir(d, name)
    local p = name:match("^(.*)/[^/]*$")
    if p and not invoke(d, "exists", p) then invoke(d, "makeDirectory", p) end
  end
  local function move(d, a, b)
    dir(d, b)
    if invoke(d, "exists", b) then invoke(d, "remove", b) end
    if not invoke(d, "rename", a, b) then stop("Диск не дав перемістити " .. a) end
  end

  -- files change places at the very end, the one that starts the system last
  local function swap(d, names, from, to)
    table.sort(names, function(a, b) if (a == "init.lua") ~= (b == "init.lua") then return b == "init.lua" end return a < b end)
    if invoke(d, "exists", to) then invoke(d, "remove", to) end
    for _, n in ipairs(names) do
      if invoke(d, "exists", n) then move(d, n, to .. "/" .. n) end
      move(d, from .. "/" .. n, n)
    end
    invoke(d, "remove", from)
  end

  local function files(d, at, p, r)
    r, p = r or {}, p or ""
    for _, n in ipairs(invoke(d, "list", at .. "/" .. p) or {}) do
      if type(n) == "string" then if n:sub(-1) == "/" then files(d, at, p .. n, r) else r[#r + 1] = p .. n end end
    end
    return r
  end

  function up.start()
    local d, l = up.disk(), up.latest
    if up.state == "busy" or not l or not up.ready or not d then return end
    up.state, up.part = "busy", 0
    job(function()
      up.note = "Порівнюю файли…" changed()
      local need, all = {}, 0
      for _, f in ipairs(l.files) do
        local have = fs.read(d, f.to)
        if not have or #have ~= f.size or crc(have) ~= f.crc then need[#need + 1], all = f, all + f.size end
      end
      if invoke(d, "exists", FRESH) then invoke(d, "remove", FRESH) end
      if invoke(d, "exists", OLD) then invoke(d, "remove", OLD) end
      if invoke(d, "spaceTotal") - invoke(d, "spaceUsed") < all * 1.2 + 65536 then stop("На диску замало місця") end
      local done = 0
      for i, f in ipairs(need) do
        up.note = string.format("Завантажую %d з %d…", i, #need)
        local shown = 0
        local text = fetch(f.from, function(n) up.part = (done + n) / all if computer.uptime() - shown > 0.3 then shown = computer.uptime() changed() end end)
        if #text ~= f.size or crc(text) ~= f.crc then stop("Файл прийшов не такий, як у списку. Спробуй за кілька хвилин") end
        local ok, why = fs.write(d, FRESH .. "/" .. f.to, text)
        if not ok then stop(why) end
        done = done + f.size
      end
      local names = {}
      for _, f in ipairs(need) do names[#names + 1] = f.to end
      up.note = "Встановлюю…" changed()
      swap(d, names, FRESH, OLD)
      up.state, up.note, up.part, up.ready, up.done = "idle", nil, nil, false, l.version
      changed()
    end, function(why)
      pcall(invoke, d, "remove", FRESH)
      up.state, up.note, up.part = "idle", why, nil
      changed()
    end)
  end

  -- the version before, if it is still there
  function up.before() local d = up.disk() return d and tonumber(fs.read(d, OLD .. "/coffee/version") or "") end
  function up.back()
    local d = up.disk()
    if up.state == "busy" or not up.before() then return end
    local was = up.before()
    local ok, why = pcall(function()
      if invoke(d, "exists", FRESH) then invoke(d, "remove", FRESH) end
      if not invoke(d, "rename", OLD, FRESH) then stop("Диск не дав повернути файли") end
      swap(d, files(d, FRESH), FRESH, OLD)
    end)
    if ok then up.done, up.ready = was, false else up.note = tostring(why) end
    changed()
  end

  -- once after the start, then every hour
end

-- ------------------------------------------------------------------ main loop

-- an error in a program closes that program, not the whole computer
local function try(w, f, ...)
  local ok, why = pcall(f, ...)
  if ok then return true end
  local _, _, g = v.getSize()
  if g ~= generation then return false end -- the monitor was rebuilt halfway; everything gets drawn again
  if not w or not w.layer then error(why, 0) end
  close(w)
  message("Програма впала", why)
  beep(300, 0.2)
  return false
end

function coffee.updated() for _, w in ipairs(windows) do if w.app.id == "settings" and w.layer and not w.min and not locked then try(w, draw, w) end end end

while not try(nil, start) or not W do computer.pullSignal(0.5) end
beep(900, 0.08)
beep(1300, 0.08)

for _, b in ipairs(broken) do message("Програма " .. b[1] .. " не запускається", b[2]) end
-- a disk with a newer CoffeeOS than the one that runs
pcall(function()
  for _, d in ipairs(fs.disks()) do
    local n = d.readOnly and tonumber(fs.read(d.address, "coffee/version") or "")
    if n and n > tonumber(VERSION) then notify("Є оновлення CoffeeOS " .. n, "Натисни, щоб відкрити Налаштування", "settings") end
  end
end)

-- only these end with the name of the player who did it
local byPlayer = {hd_turn = true, hd_down = true, hd_up = true, hd_move = true, hd_scroll = true, hd_key = true, hd_keyup = true, hd_char = true, hd_paste = true, hd_open = true, hd_close = true}
local nextTick, low, shownLock, soundAt = 0, false, nil, 0
while running do
  -- programs with a clock of their own (games) want to be woken sooner
  local wait, now = coffee.busy() and 0.05 or 0.5, computer.uptime()
  for _, w in ipairs(windows) do if w.tick and not w.min then wait = math.min(wait, math.max(0.05, (w.next or 0) - now)) end end
  if sounds[1] then wait = 0.05 end
  -- what has been drawn since the last time is shown at once
  if v.hold then v.hold(false) end
  local e = table.pack(computer.pullSignal(wait))
  if v.hold then v.hold(true) end
  local _, _, g = v.getSize()
  if not g then
    repeat computer.pullSignal(0.5) until v.getSize()
    generation = nil
    try(nil, start)
  elseif g ~= generation then try(nil, start)
  else
    if e[1] and byPlayer[e[1]] then user, lastTouch = e[e.n], computer.uptime() end
    if locked and e[1] and e[1]:find("^hd_") and e[1] ~= "hd_alarm" and e[1] ~= "hd_web" and e[1] ~= "hd_close" then
      if lockKeys[e[1]] then try(nil, lockKeys[e[1]], table.unpack(e, 3, e.n)) end
    elseif e[1] and on[e[1]] then try(focus, on[e[1]], table.unpack(e, 2, e.n)) end
    coffee.work()
    try(focus, catching)
    now = computer.uptime()
    for _, w in ipairs({table.unpack(windows)}) do
      -- a game waits while its player is busy with another window
      local away = w ~= focus and coffee.games[w.app.id]
      if away and w.release then w:release() end
      if w.tick and not away and not w.min and now >= (w.next or 0) then w.next = now + w.every try(w, w.tick, w) end
    end
    if not locked and settings.seen ~= VERSION and now > waitTill + 2 then
      -- a system that has never been used says hello, a renewed one tells what is new
      local fresh = not settings.seen and settings.apps == ""
      settings.seen = VERSION
      saveSettings()
      try(nil, open, "news", fresh and "hello" or nil)
    end
    if sounds[1] and now >= soundAt then local s = table.remove(sounds, 1) soundAt = now + s[2] beep(s[1], s[2]) end
    if now >= nextTick then
      nextTick = now + 1
      for _, j in pairs(coffee.jobs) do try(nil, j) end
      local max = computer.maxEnergy()
      local part = max > 0 and computer.energy() / max or 1
      -- left alone: the screen locks itself, but not while something is playing
      local idle = tonumber(settings.idle) or 0
      if idle > 0 and not locked then
        for _, w in ipairs(windows) do if w.playing and w:playing() then lastTouch = now end end
        if now - lastTouch > idle * 60 then try(nil, lock) end
      end
      if locked then if clock() ~= shownLock or now < waitTill + 1 then shownLock = clock() try(nil, showLock) end
      else try(nil, drawWidgets) end
      if clock() ~= shownClock or math.abs(part * 20 // 1 - shownPower) >= 1 then try(nil, drawBar) end
      if part < 0.15 and not low then low = true notify("Мало енергії", "Під'єднай живлення, бо комп вимкнеться", "system") elseif part > 0.3 then low = false end
      for i = #toasts, 1, -1 do if now > toasts[i].till then try(nil, dropToast, i) end end
      for _, w in ipairs({table.unpack(windows)}) do if w.every and not w.tick and not w.min then try(w, draw, w) end end
    end
  end
end
computer.shutdown(reboot)
