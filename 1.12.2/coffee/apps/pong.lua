local C = ...
local v, theme = C.v, C.theme
local FW, FH, PH = 780, 440, 84

return {name = "Понг", color = 0x2B6CB0, new = function()
  local w = {w = FW + 28, h = FH + 112, fixed = true, every = 0.05, held = {}, two = false}
  local function serve(dir) w.bx, w.by, w.wait = FW / 2, FH / 2, 14 local a = (math.random() - 0.5) * 0.9 w.vx, w.vy = dir * 13 * math.cos(a), 13 * math.sin(a) end
  function w:new() self.a, self.b, self.sa, self.sb, self.over, self.pause = FH / 2, FH / 2, 0, 0, nil, false serve(math.random(2) * 2 - 3) end
  function w:field()
    local ox, oy = self.ox, self.oy
    v.fill(ox, oy, FW, FH, 0x1C1420, 1, 12)
    v.clip(ox, oy, FW, FH)
    for i = 0, 8 do v.fill(ox + FW / 2 - 4, oy + 12 + i * 49, 8, 28, 0xFFFFFF, 0.14) end
    v.text(ox + FW / 2 - 40 - v.textWidth(tostring(self.sa), 84, "bold"), oy + 12, tostring(self.sa), 0x4CC3FF, 84, "bold")
    v.text(ox + FW / 2 + 40, oy + 12, tostring(self.sb), 0xFF8A5B, 84, "bold")
    v.fill(ox + 14, oy + self.a - PH / 2, 16, PH, 0x4CC3FF, 1, 7)
    v.fill(ox + FW - 30, oy + self.b - PH / 2, 16, PH, 0xFF8A5B, 1, 7)
    if not self.over then v.circle(ox + self.bx - self.vx * 0.5, oy + self.by - self.vy * 0.5, 7, 0xFFFFFF, 0.2) v.circle(ox + self.bx, oy + self.by, 9, 0xFFFFFF) end
    if self.over or self.pause then
      C.middle(ox, oy + 170, FW, 50, self.over or "Пауза", 0xFFFFFF, 34, "bold")
      C.middle(ox, oy + 222, FW, 30, self.over and "Enter — ще раз" or "P — далі", 0xC9CDD6, 16)
    end
    v.clip()
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    for i, t in ipairs {"Проти компа", "Удвох"} do local on = self.two == (i == 2) C.press(self, x + 14 + (i - 1) * 136, y + 8, 130, 32, t, function() self.two = i == 2 self:new() C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    v.text(x + 300, y + 15, self.two and "Синій: W S.  Помаранчевий: стрілки ↑ ↓" or "Ти синій: W S або стрілки.  До 7 очок", theme.dim, 15)
    self.ox, self.oy = x + 14, y + 48
    self:field()
  end
  function w:tick()
    if self.over or self.pause or not self.ox then return end
    local h, S = self.held, 13
    local function go(p, up, down) return math.max(PH / 2, math.min(FH - PH / 2, p + (h[down] and S or 0) - (h[up] and S or 0))) end
    self.a = go(self.a, 87, 83)
    if self.two then self.b = go(self.b, 265, 264)
    else
      self.a = go(self.a, 265, 264)
      -- it is only as good as it can see
      local aim = self.vx > 0 and self.bx > FW * 0.35 and self.by + (self.slip or 0) or FH / 2
      self.b = math.max(PH / 2, math.min(FH - PH / 2, self.b + math.max(-9, math.min(9, aim - self.b))))
    end
    if self.wait > 0 then self.wait = self.wait - 1
    else
      for _ = 1, 2 do
        self.bx, self.by = self.bx + self.vx / 2, self.by + self.vy / 2
        if self.by < 9 then self.by, self.vy = 9, math.abs(self.vy) elseif self.by > FH - 9 then self.by, self.vy = FH - 9, -math.abs(self.vy) end
        local left = self.vx < 0
        local p, edge = left and self.a or self.b, left and 38 or FW - 38
        if (left and self.bx <= edge and self.bx > 8 or not left and self.bx >= edge and self.bx < FW - 8) and math.abs(self.by - p) < PH / 2 + 8 then
          local s = math.min(27, math.sqrt(self.vx ^ 2 + self.vy ^ 2) * 1.05)
          local a = (self.by - p) / (PH / 2 + 8) * 1.0
          self.vx, self.vy, self.bx = (left and 1 or -1) * s * math.cos(a), s * math.sin(a), edge
          self.slip = (math.random() - 0.5) * PH * 1.15
        end
      end
      if self.bx < -10 or self.bx > FW + 10 then
        if self.bx < 0 then self.sb = self.sb + 1 else self.sa = self.sa + 1 end
        C.beep(400, 0.05)
        serve(self.bx < 0 and 1 or -1)
        if self.sa == 7 or self.sb == 7 then self.over = self.two and (self.sa == 7 and "Виграв синій!" or "Виграв помаранчевий!") or self.sa == 7 and "Ти виграв!" or "Комп виграв" end
      end
    end
    v.setLayer(self.layer)
    self:field()
  end
  function w:key(k)
    self.held[k] = true
    if self.over then if k == 257 then self:new() C.draw(self) end elseif k == 80 then self.pause = not self.pause C.draw(self) end
  end
  function w:keyup(k) self.held[k] = nil end
  function w:release() self.held = {} end
  w:new()
  return w
end}
