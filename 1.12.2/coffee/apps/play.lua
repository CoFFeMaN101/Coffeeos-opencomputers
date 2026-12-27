-- The window of a game that runs with its player: the computer only hands out the files, keeps the records and shows the frame.
local C, id, name, text = ...
local v, theme, fs = C.v, C.theme, C.fs
local W, H, HELP = 940, 620, 34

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
  give("kit", fs.read(computer.getBootAddress(), "coffee/apps/kit.lua") or "")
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
  elseif what == "here" then w.away = value ~= "1"
  elseif what == "gone" then page, note = nil, "Клацни, щоб грати" C.draw(w)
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
return w
