local C = ...
local v, theme = C.v, C.theme
local FW, FH, GROUND = 1000, 300, 242
local CUP = "s=cfc4bb,w=fff6ea,b=7a4526,k=2a1a14,h=e8dcc8|"
local BODY = "/.wwwwwwww.../.wbbbbbbww../.wwwwwwww.w./.wwwkwwkw.w./.wwwkwwkw.w./"
local FACES = {CUP .. "...s..s...../..s..s....../...s..s....." .. BODY .. ".wwwwkkwww../.hwwwwwww.../..hwwwww....", CUP .. "..s..s....../...s..s...../..s..s......" .. BODY .. ".wwwwkkwww../.hwwwwwww.../..hwwwww....", CUP .. "............/............/............/.wwwwwwww.../.wbbbbbbww../.wkwkkwkw.w./.wwkwwkww.w./.wkwkkwkw.w./.wwwkkwww../.hwwwwwww.../..hwwwww...."}
local BIRD = {"b=7a4a8c,l=c79ad8,k=1a1020,o=ffb84a|.....ll...../.....lll..../......lll.../..bb..llbb../obkbbbbbbbbb/..bbbbbbbbb./....bbbb..../............/............", "b=7a4a8c,l=c79ad8,k=1a1020,o=ffb84a|............/............/............/..bb....bb../obkbbbbbbbbb/..bbbllbbbb./....lllb..../.....ll...../.....l......"}

return {name = "Біг", color = 0xC98B4B, new = function()
  local w = {w = FW + 28, h = FH + 108, fixed = true, every = 0.05, held = {}}
  function w:new()
    self.high, self.vy, self.dist, self.speed, self.things, self.gap, self.over, self.go, self.clock = 0, 0, 0, 11, {}, 40, false, false, 0
  end
  local function mix(a, b, k) local r = 0 for s = 16, 0, -8 do local p, q = a >> s & 255, b >> s & 255 r = r << 8 | (p + (q - p) * k + 0.5) // 1 end return r end
  local function hero(x, y)
    local run = w.go and w.high == 0
    local step = run and math.sin(w.dist * 0.07) * 8 // 1 or w.high > 0 and 5 or 0
    v.line(x + 22, y - 14, x + 22 + step, y - 3, 0x7A4526, 6) v.line(x + 41, y - 14, x + 41 - step, y - 3, 0x7A4526, 6)
    C.pix(x, y - 78 + (run and w.clock // 3 % 2 * 2 or 0), 6, FACES[w.over and 3 or w.clock // 4 % 2 + 1])
  end
  local function hills(way, step, tall, color, ox, oy, shift)
    for i = -1, FW // step + 1 do
      local x = ox + (i * step - w.dist * way + shift) % ((FW // step + 2) * step) - step
      local p = {}
      for k = 0, 12 do local a = k / 12 p[#p + 1] = x - step * 0.25 + a * step * 1.5 p[#p + 1] = oy + GROUND - math.sin(a * math.pi) * (tall + i % 3 * tall * 0.25) end
      v.polygon(color, 1, table.unpack(p))
    end
  end
  local function thing(t, ox, gy, night)
    local x = (ox + t.x) // 1
    if t.kind == 1 then
      for i = 0, t.n - 1 do v.fill(x + i * 31, gy - 30, 29, 30, mix(0xFFFAF2, 0xB8B4D8, night), 1, 4) v.fill(x + i * 31 + 22, gy - 27, 5, 24, mix(0xE4D8CA, 0x8C88B4, night)) v.fill(x + i * 31 + 4, gy - 26, 8, 4, 0xFFFFFF, 0.8) end
      if t.n == 3 then v.fill(x + 16, gy - 58, 29, 28, mix(0xFFFAF2, 0xB8B4D8, night), 1, 4) v.fill(x + 38, gy - 55, 5, 22, mix(0xE4D8CA, 0x8C88B4, night)) end
    elseif t.kind == 2 then
      v.fill(x + 10, gy - 58, 8, 60, 0xAEB6C4, 1, 3) v.fill(x + 12, gy - 58, 2, 58, 0xE8EDF4)
      v.fill(x, gy - 80, 28, 40, 0xAEB6C4, 1, 14) v.fill(x + 5, gy - 75, 9, 22, 0xE8EDF4, 1, 5)
    else C.pix(x, gy - t.h - 26, 4, BIRD[t.x // 40 % 2 + 1]) end
  end
  function w:field()
    local ox, oy = self.ox, self.oy
    v.clip(ox, oy, FW, FH)
    -- the day goes over into the night slowly
    local p = self.dist / 7000 % 2
    local night = p < 0.85 and 0 or p < 1 and (p - 0.85) / 0.15 or p < 1.85 and 1 or (2 - p) / 0.15
    v.gradient(ox, oy, FW, GROUND, mix(0xEE8F5A, 0x141830, night), mix(0xFBDCAE, 0x5A3A6B, night), true)
    if night > 0.3 then for i = 1, 26 do v.fill(ox + i * 211 % FW, oy + 10 + i * 67 % 130, 3, 3, 0xFFFFFF, night * (0.35 + (i + self.clock // 10) % 4 * 0.15)) end end
    local a = p % 1
    v.circle(ox + 800, oy + 76 + (night > 0 and night < 1 and math.sin(night * math.pi) * 120 or 0), 36, night > 0.5 and 0xE8ECF2 or 0xFFF1C4)
    if night > 0.5 then local y = oy + 76 + (night < 1 and math.sin(night * math.pi) * 120 or 0) for _, q in ipairs {{-12, -8, 8}, {10, 6, 11}, {-6, 18, 5}, {14, -16, 5}} do v.circle(ox + 800 + q[1], y + q[2], q[3], 0xC4CAD8) end end
    hills(0.1, 260, 100, mix(0xE59A64, 0x3A2A52, night), ox, oy, 0)
    hills(0.24, 200, 58, mix(0xC97545, 0x2A2042, night), ox, oy, 120)
    v.fill(ox, oy + GROUND, FW, FH - GROUND, mix(0x7A4428, 0x1C1530, night))
    v.fill(ox, oy + GROUND, FW, 5, mix(0x9A5C38, 0x3E305A, night))
    for i = 0, 14 do v.fill(ox + (i * 76 - self.dist) % (FW + 76) - 40, oy + GROUND + 18 + i % 3 * 12, 30, 4, mix(0x9A5C38, 0x32284C, night)) end
    for _, t in ipairs(self.things) do thing(t, ox, oy + GROUND, night) end
    hero(ox + 90, (oy + GROUND - self.high) // 1)
    -- dust from under the feet
    if self.go and self.high == 0 then for i = 0, 2 do v.fill(ox + 84 - (self.clock * 7 + i * 13) % 34, oy + GROUND - 6 - (self.clock * 3 + i * 5) % 9, 4, 4, mix(0xFFE8C8, 0x8C88B4, night), 0.6) end end
    local s = string.format("%d", self.dist // 10)
    local lit = self.flash and self.flash > 0 and self.flash // 3 % 2 == 1
    if not lit then v.text(ox + FW - 20 - v.textWidth(s, 30, "bold"), oy + 12, s, mix(0x5A2C1A, 0xFFFFFF, night), 30, "bold") end
    v.text(ox + 20, oy + 16, "Рекорд " .. C.best("runner", 0), mix(0x5A2C1A, 0xE0D4F0, night), 17)
    if not self.go then
      v.fill(ox + FW / 2 - 190, oy + 70, 380, 100, 0x2A1410, 0.86, 14)
      C.middle(ox + FW / 2 - 190, oy + 80, 380, 44, self.over and "Розлив каву!" or "Готовий?", 0xFFF1C4, 30, "bold")
      C.middle(ox + FW / 2 - 190, oy + 130, 380, 24, self.over and "Enter або пробіл — ще раз" or "Пробіл — побігли", 0xFBDCAE, 16)
    end
    v.clip()
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    v.text(x + 18, y + FH + 22, "Пробіл або ↑ — стрибок, тримай — вище. ↓ — швидше вниз", theme.dim, 15)
    self.ox, self.oy = x + 14, y + 12
    self:field()
  end
  function w:tick()
    self.clock = self.clock + 1
    if not self.ox or not self.go then return end
    local was = self.dist // 1000
    self.dist = self.dist + self.speed
    if self.dist // 1000 > was then self.flash = 18 C.beep(1000, 0.02) C.beep(1400, 0.03) end
    self.flash = math.max(0, (self.flash or 0) - 1)
    self.speed = math.min(27, 11 + self.dist / 2400)
    local up = self.held[32] or self.held[265] or self.held[87] or self.mouseUp
    if self.high > 0 or self.vy > 0 then
      self.vy = self.vy - (self.held[264] and 8 or up and self.vy > 0 and 2.2 or 3.7)
      self.high = math.max(0, self.high + self.vy)
      if self.high == 0 then self.vy = 0 end
    elseif up then self.vy, self.high = 25, 25 C.beep(620, 0.01) end
    self.gap = self.gap - 1
    if self.gap <= 0 then
      local k = self.dist > 5000 and math.random(3) or math.random(2)
      table.insert(self.things, {x = FW + 10, kind = k, n = math.random(math.min(3, 1 + self.dist // 3500)), h = ({12, 74, 118})[math.random(3)]})
      self.gap = math.random(23, 44)
    end
    for i = #self.things, 1, -1 do
      local t = self.things[i]
      t.x = t.x - self.speed - (t.kind == 3 and 4 or 0)
      local tw = t.kind == 1 and t.n * 31 - 2 or t.kind == 2 and 28 or 48
      local low, high = t.kind == 3 and t.h - 2 or 0, t.kind == 1 and (t.n == 3 and 54 or 27) or t.kind == 2 and 74 or t.h + 18
      if t.x < 90 + 50 and t.x + tw > 90 + 12 and self.high < high and self.high + 56 > low then
        self.over, self.go, self.ended = true, false, self.clock
        C.best("runner", self.dist // 10, true)
        C.beep(300, 0.06) C.beep(180, 0.2)
        C.draw(self)
        return
      end
      if t.x < -110 then table.remove(self.things, i) end
    end
    v.setLayer(self.layer)
    self:field()
  end
  function w:key(k)
    self.held[k] = true
    if self.over then if k == 257 or k == 32 and self.clock > self.ended + 10 then self:new() self.go = true C.draw(self) end
    elseif not self.go and (k == 32 or k == 265 or k == 87) then self.go = true end
  end
  function w:keyup(k) self.held[k] = nil end
  function w:down(_, _, b) if b == 0 then if self.go then self.mouseUp = true else self:key(32) self.held[32] = nil end end end
  function w:up() self.mouseUp = nil end
  function w:release() self.held = {} self.mouseUp = nil end
  w:new()
  return w
end}
