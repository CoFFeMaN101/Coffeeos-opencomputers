local C = ...
local v, theme, fs = C.v, C.theme, C.fs
-- a piano of the monitor; with an older mod the beep of the computer, one note at a time
local WHITE, BLACK = {0, 2, 4, 5, 7, 9, 11, 12, 14, 16, 17, 19, 21, 23, 24}, {[1] = 1, [2] = 3, [4] = 6, [5] = 8, [6] = 10, [8] = 13, [9] = 15, [11] = 18, [12] = 20, [13] = 22}
local NAMES = {"до", "ре", "мі", "фа", "соль", "ля", "сі"}
local KEYS = {[90] = 0, [83] = 1, [88] = 2, [68] = 3, [67] = 4, [86] = 5, [71] = 6, [66] = 7, [72] = 8, [78] = 9, [74] = 10, [77] = 11, [81] = 12, [50] = 13, [87] = 14, [51] = 15, [69] = 16, [82] = 17, [53] = 18, [84] = 19, [54] = 20, [89] = 21, [55] = 22, [85] = 23, [73] = 24}
local HINT = {}
for k, n in pairs(KEYS) do HINT[n] = string.char(k) end
local FILE = "coffee/melody.txt"
return {name = "Піаніно", color = 0x2B2B33, new = function()
  local w = {w = 860, h = 420, fixed = true, every = 0.05, oct = 0}
  local song = {}
  for t, n in (fs.read(fs.home(), FILE) or ""):gmatch("([%d%.]+) (%-?%d+)") do song[#song + 1] = {tonumber(t), tonumber(n)} end
  local KW, WH, BH = 55, 250, 156
  -- only: these keys and nothing else, so that a quick player does not wait for the whole keyboard
  local function draw(n, only)
    v.setLayer(w.layer)
    for i, k in ipairs(WHITE) do
      local near = not only or only[k] or only[k - 1] or only[k + 1]
      if near then
      local kx = w.ox + (i - 1) * KW
      v.fill(kx + 1, w.oy, KW - 2, WH, n == k and 0xE7A867 or 0xFBF9F5, 1, 7)
      v.text(kx + KW / 2 - v.textWidth(NAMES[(i - 1) % 7 + 1], 13) / 2, w.oy + WH - 26, NAMES[(i - 1) % 7 + 1], 0x8A8078, 13)
      if HINT[k] then v.text(kx + KW / 2 - v.textWidth(HINT[k], 15, "bold") / 2, w.oy + WH - 50, HINT[k], 0xC9BFB4, 15, "bold") end
      end
    end
    for i, k in pairs(BLACK) do
      local kx = w.ox + i * KW - 17
      if not only or only[k] or only[k - 1] or only[k + 1] or only[k - 2] or only[k + 2] then
      v.fill(kx, w.oy, 34, BH, n == k and 0xB86B2C or 0x1D1B22, 1, 5)
      if HINT[k] then v.text(kx + 17 - v.textWidth(HINT[k], 13, "bold") / 2, w.oy + BH - 26, HINT[k], 0x77717F, 13, "bold") end
      end
    end
  end
  local function play(n, quiet)
    local was = w.lit
    w.lit, w.litTill = n, computer.uptime() + 0.18
    draw(n, {[n] = true, [was or n] = true})
    if w.rec and not quiet then song[#song + 1] = {computer.uptime() - w.rec, n + w.oct * 12} end
    local f = 261.63 * 2 ^ ((n + w.oct * 12) / 12)
    if C.can("tone") then C.monitor("tone", f, 0.2, "piano") else computer.beep(math.max(20, math.min(2000, f)), 0.12) end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    self.ox, self.oy = x + 18, y + 66
    C.press(self, x + 18, y + 14, 130, 36, self.rec and "Зупинити" or "Записати", function()
      if self.rec then self.rec = nil local t = {} for _, s in ipairs(song) do t[#t + 1] = string.format("%.2f %d", s[1], s[2]) end fs.write(fs.home(), FILE, table.concat(t, "\n"))
      else song, self.rec, self.play = {}, computer.uptime(), nil end
      C.draw(self)
    end, self.rec and theme.red or theme.accent, 0xFFFFFF)
    if #song > 0 and not self.rec then C.press(self, x + 156, y + 14, 130, 36, self.play and "Стоп" or "Програти", function() self.play = not self.play and {1, computer.uptime() - song[1][1] + 0.3} or nil C.draw(self) end, theme.title, theme.text) end
    v.text(x + 304, y + 24, self.rec and "Записую, грай…" or #song > 0 and "Нот у записі: " .. #song or "Грай мишкою або клавішами", theme.dim, 15)
    -- between the two buttons: which octave it is now, and no further than the last one
    for i, t in ipairs {{"Нижче", -1}, {"Вище", 1}} do
      local can = math.abs(self.oct + t[2]) <= 2
      C.press(self, x + width - (i == 1 and 322 or 116), y + 14, 98, 36, t[1], function() if can then self.oct = self.oct + t[2] C.draw(self) end end, theme.title, can and theme.text or theme.line)
    end
    local mx = x + width - 170
    C.middle(mx - 52, y + 11, 104, 20, self.oct == 0 and "Звичайна" or string.format("%s%d окт.", self.oct > 0 and "+" or "−", math.abs(self.oct)), self.oct == 0 and theme.dim or theme.accent, 13, "bold")
    for i = -2, 2 do v.circle(mx + i * 17, y + 41, i == self.oct and 6 or 4, i == self.oct and theme.accent or theme.title) end
    draw(self.lit)
    for i, k in ipairs(WHITE) do C.hit(self, self.ox + (i - 1) * KW, self.oy, KW, WH, function() play(k) end) end
    for i, k in pairs(BLACK) do C.hit(self, self.ox + i * KW - 17, self.oy, 34, BH, function() play(k) end) end
  end
  function w:tick()
    if not self.ox then return end
    if self.lit and computer.uptime() > self.litTill then local was = self.lit self.lit = nil draw(nil, {[was] = true}) end
    local p = self.play
    if p then
      local s = song[p[1]]
      if not s then self.play = nil C.draw(self) return end
      if computer.uptime() - p[2] >= s[1] then p[1] = p[1] + 1 local n = s[2] - self.oct * 12 play(n, true) end
    end
  end
  function w:key(k) if KEYS[k] then play(KEYS[k]) end end
  return w
end}
