local C = ...
local v, theme = C.v, C.theme
local COLS, ROWS, MINES, S = 14, 10, 22, 36
local colors = {0x6FA8F5, 0x6CC58E, 0xF07F78, 0xB692EE, 0xE7A867, 0x67C6D0, 0xF1ECE6, 0xA59D96}

return {name = "Сапер", color = 0x9B6FD8, new = function()
  local w = {w = COLS * S + 28, h = ROWS * S + 118, fixed = true}
  local function around(i, f)
    local c, r = (i - 1) % COLS, (i - 1) // COLS
    for y = math.max(0, r - 1), math.min(ROWS - 1, r + 1) do
      for x = math.max(0, c - 1), math.min(COLS - 1, c + 1) do if x ~= c or y ~= r then f(y * COLS + x + 1) end end
    end
  end
  function w:new() self.mine, self.seen, self.flag, self.count, self.over, self.left = nil, {}, {}, {}, nil, COLS * ROWS - MINES end
  function w:lay(first)
    self.mine = {}
    local safe = {[first] = true}
    around(first, function(k) safe[k] = true end)
    local n = 0
    while n < MINES do
      local k = math.random(COLS * ROWS)
      if not self.mine[k] and not safe[k] then self.mine[k] = true n = n + 1 end
    end
    for i = 1, COLS * ROWS do
      local c = 0
      around(i, function(k) if self.mine[k] then c = c + 1 end end)
      self.count[i] = c
    end
  end
  function w:dig(i)
    if self.over or self.flag[i] or self.seen[i] then return end
    if not self.mine then self:lay(i) end
    if self.mine[i] then self.over = "lost" self.seen[i] = true C.beep(200, 0.4) return end
    local q = {i}
    self.seen[i] = true
    while #q > 0 do
      local k = table.remove(q)
      self.left = self.left - 1
      if self.count[k] == 0 then around(k, function(n) if not self.seen[n] and not self.flag[n] then self.seen[n] = true q[#q + 1] = n end end) end
    end
    if self.left == 0 then self.over = "won" C.beep(1500, 0.2) end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    local flags = 0
    for _ in pairs(self.flag) do flags = flags + 1 end
    v.text(x + 18, y + 17, self.over == "lost" and "Бабах!" or self.over == "won" and "Перемога!" or "Мін: " .. MINES - flags, self.over == "lost" and theme.red or self.over and theme.green or theme.text, 18, "bold")
    v.text(x + 140, y + 19, "права кнопка — прапорець", theme.dim, 14)
    C.press(self, x + width - 114, y + 10, 100, 34, "Заново", function() self:new() C.draw(self) end)
    for i = 1, COLS * ROWS do
      local cx, cy = x + 14 + (i - 1) % COLS * S, y + 54 + (i - 1) // COLS * S
      local mine = self.over and self.mine[i]
      v.fill(cx + 1, cy + 1, S - 2, S - 2, self.seen[i] and (mine and theme.red or theme.field) or theme.line, 1, 5)
      if mine then v.circle(cx + S / 2, cy + S / 2, 8, 0x101014)
      elseif self.flag[i] then
        v.line(cx + 13, cy + 8, cx + 13, cy + 28, theme.text, 2)
        v.polygon(theme.red, 1, cx + 14, cy + 8, cx + 27, cy + 13, cx + 14, cy + 19)
      elseif self.seen[i] and self.count[i] > 0 then C.middle(cx, cy, S, S, tostring(self.count[i]), colors[self.count[i]], 18, "bold") end
    end
    self.ox, self.oy = x + 14, y + 54
  end
  function w:down(x, y, b)
    local c, r = (x - self.ox) // S, (y - self.oy) // S
    if c < 0 or r < 0 or c >= COLS or r >= ROWS then return end
    local i = r * COLS + c + 1
    if b == 1 then if not self.seen[i] and not self.over then self.flag[i] = not self.flag[i] or nil end else self:dig(i) end
    C.draw(self)
  end
  w:new()
  return w
end}
