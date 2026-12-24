local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local BEST = "coffee/tetris.txt"
local COLS, ROWS, S = 10, 20, 28
-- the four cells of every piece around its middle
local shapes = {
  {0x45C4D6, {-1, 0}, {0, 0}, {1, 0}, {2, 0}}, {0xF2C14E, {0, 0}, {1, 0}, {0, 1}, {1, 1}, still = true}, {0x9B6FD8, {-1, 0}, {0, 0}, {1, 0}, {0, -1}},
  {0x4FB477, {-1, 0}, {0, 0}, {0, -1}, {1, -1}}, {0xE5534B, {-1, -1}, {0, -1}, {0, 0}, {1, 0}}, {0x4C8DDE, {-1, -1}, {-1, 0}, {0, 0}, {1, 0}}, {0xE7A867, {1, -1}, {-1, 0}, {0, 0}, {1, 0}},
}

return {name = "Тетріс", color = 0x9B6FD8, new = function()
  local w = {w = COLS * S + 200, h = ROWS * S + 78, fixed = true, every = 0.6}
  local best = tonumber(fs.read(fs.home(), BEST) or "") or 0
  local bag = {}
  local function pick()
    if #bag == 0 then for i = 1, #shapes do table.insert(bag, math.random(#bag + 1), i) end end
    return table.remove(bag)
  end
  local function cells(p, x, y, turn)
    local r = {}
    for i = 2, 5 do
      local a, b = p[i][1], p[i][2]
      if not p.still then for _ = 1, turn do a, b = -b, a end end
      r[#r + 1] = {x + a, y + b}
    end
    return r
  end
  local function fits(p, x, y, turn)
    for _, c in ipairs(cells(p, x, y, turn)) do if c[1] < 0 or c[1] >= COLS or c[2] >= ROWS or c[2] >= 0 and w.f[c[2] * COLS + c[1]] then return false end end
    return true
  end
  local function fresh()
    w.p, w.queue = shapes[w.queue], pick()
    w.col, w.row, w.turn = 4, 1, 0
    if not fits(w.p, w.col, w.row, 0) then
      w.over = true
      if w.score > best then best = w.score fs.write(fs.home(), BEST, tostring(best)) end
      C.beep(200, 0.4)
    end
  end
  function w:new()
    self.f, self.score, self.lines, self.over, self.pause, self.queue, self.every = {}, 0, 0, false, false, pick(), 0.6
    fresh()
  end
  local function land()
    for _, c in ipairs(cells(w.p, w.col, w.row, w.turn)) do if c[2] >= 0 then w.f[c[2] * COLS + c[1]] = w.p[1] end end
    local n = 0
    for r = ROWS - 1, 0, -1 do
      while true do
        local full = true
        for c = 0, COLS - 1 do full = full and w.f[r * COLS + c] end
        if not full then break end
        n = n + 1
        for i = r * COLS + COLS - 1, COLS, -1 do w.f[i] = w.f[i - COLS] end
        for c = 0, COLS - 1 do w.f[c] = nil end
      end
    end
    if n > 0 then
      w.lines, w.score = w.lines + n, w.score + ({100, 300, 500, 800})[n] * (w.lines // 10 + 1)
      w.every = math.max(0.1, 0.6 - w.lines // 10 * 0.06)
      C.beep(700 + n * 200, 0.08)
    end
    fresh()
  end
  local function cell(x, y, c, ghost)
    if ghost then v.outline(x + 2, y + 2, S - 4, S - 4, c, 2, 5, 0.5) return end
    v.fill(x + 1, y + 1, S - 2, S - 2, c, 1, 5)
    v.fill(x + 4, y + 4, S - 8, 4, 0xFFFFFF, 0.25, 2)
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    self.fx, self.fy = x + 14, y + 12
    local X = x + COLS * S + 32
    v.text(X, y + 14, "Рахунок", theme.dim, 14) v.text(X, y + 32, tostring(self.score // 1), theme.text, 26, "bold")
    v.text(X, y + 72, "Рекорд " .. best // 1, theme.dim, 14)
    v.text(X, y + 94, "Ліній " .. self.lines, theme.dim, 14)
    v.text(X, y + 130, "Далі", theme.dim, 14)
    v.fill(X, y + 152, 140, 96, theme.field, 1, 10)
    for _, c in ipairs(cells(shapes[self.queue], 0, 0, 0)) do cell(X + 44 + c[1] * S, y + 188 + c[2] * S, shapes[self.queue][1]) end
    for i, t in ipairs {"← →  рух", "↑  поворот", "↓  швидше", "пробіл  кинути", "P  пауза"} do v.text(X, y + 262 + i * 22, t, theme.dim, 14) end
    C.press(self, X, y + 420, 140, 36, "Заново", function() self:new() C.draw(self) end)
    self:board()
  end
  function w:board()
    local ox, oy = self.fx, self.fy
    v.fill(ox, oy, COLS * S, ROWS * S, 0x15171C)
    for i = 1, COLS - 1 do v.line(ox + i * S, oy, ox + i * S, oy + ROWS * S, 0xFFFFFF, 1, 0.04) end
    for k, c in pairs(self.f) do cell(ox + k % COLS * S, oy + k // COLS * S, c) end
    if not self.over then
      local gy = self.row
      while fits(self.p, self.col, gy + 1, self.turn) do gy = gy + 1 end
      if gy ~= self.row then for _, c in ipairs(cells(self.p, self.col, gy, self.turn)) do if c[2] >= 0 then cell(ox + c[1] * S, oy + c[2] * S, self.p[1], true) end end end
      for _, c in ipairs(cells(self.p, self.col, self.row, self.turn)) do if c[2] >= 0 then cell(ox + c[1] * S, oy + c[2] * S, self.p[1]) end end
    end
    if self.over or self.pause then
      v.fill(ox, oy + 200, COLS * S, 120, 0x0E1014, 0.88)
      C.middle(ox, oy + 212, COLS * S, 50, self.over and "Кінець гри" or "Пауза", 0xFFFFFF, 28, "bold")
      C.middle(ox, oy + 262, COLS * S, 30, self.over and "Enter — ще раз" or "P — далі", 0xC9CDD6, 15)
    end
  end
  -- only the field changes while a piece falls
  local function field() v.setLayer(w.layer) w:board() end
  function w:tick()
    if self.over or self.pause or not self.fx then return end
    if fits(self.p, self.col, self.row + 1, self.turn) then self.row = self.row + 1 field() else land() C.draw(self) end
  end
  function w:key(k)
    if self.over then if k == 257 then self:new() C.draw(self) end return end
    if k == 80 then self.pause = not self.pause field() return end
    if self.pause then return end
    if k == 263 or k == 65 then if fits(self.p, self.col - 1, self.row, self.turn) then self.col = self.col - 1 field() end
    elseif k == 262 or k == 68 then if fits(self.p, self.col + 1, self.row, self.turn) then self.col = self.col + 1 field() end
    elseif k == 264 or k == 83 then if fits(self.p, self.col, self.row + 1, self.turn) then self.row = self.row + 1 self.score = self.score + 1 field() end
    elseif k == 265 or k == 87 then
      local t = (self.turn + 1) % 4
      for _, d in ipairs {0, -1, 1, -2, 2} do if fits(self.p, self.col + d, self.row, t) then self.col, self.turn = self.col + d, t field() break end end
    elseif k == 32 then
      while fits(self.p, self.col, self.row + 1, self.turn) do self.row = self.row + 1 self.score = self.score + 2 end
      land()
      C.draw(self)
    end
  end
  w:new()
  return w
end}
