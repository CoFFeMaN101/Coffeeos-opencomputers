-- The window of a game that runs with its player: the computer only hands out the files, keeps the records and shows the frame.
local C, id, name, text = ...
local v, theme, fs = C.v, C.theme, C.fs
local W, H, HELP = 940, 620, 34
if id == "cellar" then W, H, HELP = 800, 500, 0 end

-- what makes a small computer of the player's side
local BOOT = [==[
local id = ...
local files = host_files
computer = {uptime = host_clock}
os = {clock = host_clock, time = host_time}
local E
local C = {theme = {}, time = host_time, beep = function(f, d) host_tone(f, f, d, 0, 0.4) end, fit = function(s) return s end, message = function() end, size = function() return 1920, 1080 end}
C.v = {scene = true, textWidth = function(s, z, f) return host_width(s, z, f == "bold" and 1 or 0) end}
C.user = function() return files.user end
C.fs = {home = function() return 1 end, read = function(_, p) return files["f:" .. p] end, write = function(_, p, s) files["f:" .. p] = s host_tell("save", p .. "\n" .. s) return true end}
C.kit = function(i) E = load(files.kit, "=kit")(C, i) E.sfx = host_tone return E end
load(files.game, "=" .. id)(C)
local g, k, saved = E.cur(), 1, 0
g.made = true
g:start()
function play_frame(dt, w)
  k = w / 940
  E.tick_()
  if host_clock() - saved > 5 then saved = host_clock() E.flush() end
  return E.frame(dt)
end
function play_input(kind, x, y, code) E.input(kind, x / k, y / k, x // 1, code // 1) end
function play_release() E.release() E.flush() end
]==]

-- the cellar is older than the others: it draws with the words of the graphics card, twenty steps a second. Here its words are caught, and between two steps everything is shown on its way
if id == "cellar" then BOOT = [==[
local files = host_files
local W, H, P = 800, 500, string.pack
computer = {uptime = host_clock}
os = {clock = host_clock, time = host_time}
play_width = W
local out, quiet = {}, true
local function put(s) if not quiet then out[#out + 1] = s end end
local function at(n) return math.max(-32000, math.min(32000, n * 8 // 1 | 0)) end
local function color(c, a) return (math.max(0, math.min(255, (a or 1) * 255 // 1)) | 0) << 24 | (c & 0xFFFFFF) end
local function words(x, y, s, c, z, font, how) put(P(">Bi2i2i2BI4s2", 7, at(x), at(y), at(z), how | (font == "bold" and 4 or 0), color(c), s)) end
local v = {scene = true, clip = function() end, setLayer = function() end}
function v.fill(x, y, w, h, c, a, r) put(P(">Bi2i2i2i2i2I4", 1, at(x), at(y), at(w), at(h), at(r or 0), color(c, a))) end
function v.circle(x, y, r, c, a) put(P(">Bi2i2i2I4", 3, at(x), at(y), at(r), color(c, a))) end
function v.text(x, y, s, c, z, font) z = z or 16 words(x, y + z * 0.6, s, c, z, font, 0) end
-- as fine as the window, not in big points: that is easier on the eyes
function v.view(x, y, w, h, a, b, s) a, b = w, h put(P(">Bi2i2i2i2I2I2s4", 29, at(x), at(y), at(w), at(h), a, b, s)) end
local C = {v = v, theme = {window = 0x262329}, user = function() return files.user end, draw = function() end}
function C.beep(f, d) host_tone(f, f * 0.8, math.max(0.04, d * 1.6), f < 260 and 3 or 0, f < 260 and 0.9 or 0.35) end
function C.best(_, n) host_tell("best", tostring(n)) return n end
function C.middle(x, y, w, h, s, c, z, font) words(x + w / 2, y + h / 2, s, c, z or 16, font, 1) end
local sizes = {}
function C.pix(x, y, k, s)
  local q = sizes[s]
  if not q then
    local rows, w = 0, 0
    for l in s:sub((s:find("|", 1, true) or 0) + 1):gmatch("[^/]+") do rows, w = rows + 1, math.max(w, #l) end
    q = {w, rows}
    sizes[s] = q
  end
  put(P(">Bi2i2i2i2Bs2", 8, at(x), at(y), at(q[1] * k), at(q[2] * k), 0, s))
end
local w, was, k = nil, {}, 1
function C.near(x) was.a = (was.a or 0) + x end
w = load(files.game, "=cellar")(C).new()
w.layer = 1
local rest, caught = 0, false
local function step()
  was.X, was.Y, was.a, was.walk = w.X, w.Y, w.a, w.walk or 0
  for _, t in ipairs(w.things) do t.x0, t.y0 = t.x, t.y end
  for _, d in pairs(w.doors) do d.o0 = d.open end
  quiet = true
  w:tick()
  if math.abs(w.X - was.X) > 1 or math.abs(w.Y - was.Y) > 1 then was.X, was.Y, was.a = w.X, w.Y, w.a end
end
function play_frame(dt, wide)
  k = wide / W
  rest = math.min(0.2, rest + dt)
  if not w.ox then quiet = true w:paint(-14, -10, W + 28, H + 34) end
  while rest >= 0.05 do step() rest = rest - 0.05 end
  local f, X, Y, a, walk = rest / 0.05, w.X, w.Y, w.a, w.walk
  local go = w:catches()
  if go and was.X then
    local function on(p, q) return p + (q - p) * f end
    w.X, w.Y, w.a, w.walk = on(was.X, X), on(was.Y, Y), on(was.a, a), on(was.walk, walk or 0)
    for _, t in ipairs(w.things) do t.x1, t.y1 = t.x, t.y if t.x0 then t.x, t.y = on(t.x0, t.x), on(t.y0, t.y) end end
    for _, d in pairs(w.doors) do d.o1 = d.open if d.o0 then d.open = on(d.o0, d.open) end end
  end
  out, quiet = {}, false
  local ok, why = pcall(w.paint, w, -14, -10, W + 28, H + 34)
  quiet = true
  if go and was.X then
    w.X, w.Y, w.a, w.walk = X, Y, a, walk
    for _, t in ipairs(w.things) do t.x, t.y = t.x1, t.y1 end
    for _, d in pairs(w.doors) do d.open = d.o1 end
  end
  if not ok then error(why, 0) end
  if go ~= caught then caught = go host_tell("catch", go and "1" or "") end
  return table.concat(out)
end
function play_input(kind, x, y, code)
  code = code // 1
  if kind == 10 then w:turned(x / 1000)
  elseif kind == 0 then w:down(x / k, y / k, code)
  elseif kind == 1 then w:up(x / k, y / k, code)
  elseif kind == 2 then w:move(x / k, y / k)
  elseif kind == 4 then w:key(code)
  elseif kind == 5 then w:keyup(code) end
end
function play_release() w:release() rest, caught = 0, false host_tell("catch", "") end
]==] end

local sw, sh = C.size()
local k = math.min(1, (sw - 20) / W, (sh - 52 - 10 - 38 - 12 - HELP) / H)
local pw, ph = math.floor(W * k), math.floor(H * k)
local w = {w = pw, h = ph + 38 + 12 + HELP, fixed = true, every = 0.2, host = C.user() or ""}
local help = text:match('help="(.-)",') or ""
local page, where, still, note

local function give(what, s)
  local i = 1
  while i <= #s do
    local e = math.min(#s, i + 3899)
    -- a letter must not be cut in two
    while e < #s and s:byte(e + 1) >= 128 and s:byte(e + 1) < 192 do e = e - 1 end
    v.webDo(page, "+" .. what, s:sub(i, e))
    i = e + 1
  end
end
local function files()
  if id ~= "surge" then
  give("boot", BOOT)
  if id ~= "cellar" then give("kit", fs.read(computer.getBootAddress(), "coffee/apps/kit.lua") or "") end
  give("game", text)
  end
  give("user", w.host ~= "" and w.host or "?")
  for f in pairs(fs.names and fs.names("coffee/play") or {}) do
    if f:sub(1, #id + 1) == id .. "-" then local s = fs.read(fs.home(), "coffee/play/" .. f) if s then give("f:coffee/play/" .. f, s) end end
  end
  v.webDo(page, "start", id)
end
local function drop() if page then pcall(v.webClose, page) page = nil end end
local function start(x, y)
  drop()
  still, note = nil, nil
  local n, why = v.play(w.layer, x, y, pw, ph, w.host)
  page = n
  if not n then note = why == "no such player near" and "Клацни, щоб грати" or tostring(why) end
  where = w.layer .. " " .. x .. " " .. y
end
function w:paint(x, y, width, height)
  self.ox, self.oy = x, y
  v.fill(x, y, width, height - 12, theme.window)
  v.fill(x, y, pw, ph, theme.field)
  if self.layer and not page and not note then start(x, y) end
  if page and where ~= self.layer .. " " .. x .. " " .. y then where = self.layer .. " " .. x .. " " .. y v.webPlace(page, self.layer, x, y, pw, ph) end
  C.middle(x, y, pw, ph, note or "Завантаження…", theme.dim, 20)
  v.text(x + 14, y + ph + 9, C.fit(help, width - 28, 14), theme.dim, 14)
end
function w:web(n, what, value)
  if n ~= page then return end
  if what == "new" then files()
  elseif what == "save" then
    local p, s = value:match("^(coffee/play/[%w%-_]+%.txt)\n(.*)$")
    if p then fs.write(fs.home(), p, s) end
  elseif what == "catch" then w.caught = value == "1"
  elseif what == "best" then C.best(id, tonumber(value) or 0, true)
  elseif what == "here" then w.away = value ~= "1"
  elseif what == "gone" then w.caught = false page, note = nil, "Клацни, щоб грати" C.draw(w)
  elseif what == "broken" then drop() note = C.fit("Гра зупинилась: " .. value, pw - 40, 20) C.draw(w) end
  return true
end
-- whoever clicks a game that nobody plays now has it with him from then on
function w:down(x, y)
  if y > self.oy + ph then return end
  local who = C.user() or ""
  if not page or w.away and who ~= w.host then w.host = who note = nil start(self.ox, self.oy) C.draw(self) end
end
function w:tick() if still and page then still = nil v.webDo(page, "still", "0") end end
function w:release() if not still and page then still = true v.webDo(page, "still", "1") end end
function w:closed() drop() end
-- a game that turns a head has the mouse for itself
function w:catches() return page ~= nil and w.caught and not w.away end
return w
