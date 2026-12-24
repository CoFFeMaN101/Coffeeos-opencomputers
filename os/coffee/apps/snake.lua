local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local COLS, ROWS, S = 24, 16, 26
local BEST = "coffee/snake.txt"

return {name = "Змійка", color = 0x3B4252, new = function()
  local w = {w = COLS * S + 28, h = ROWS * S + 118, fixed = true, every = 0.15}
  local best = tonumber(fs.read(fs.home(), BEST) or "") or 0

  local function apple()
    local free = {}
    for i = 0, COLS * ROWS - 1 do if not w.body[i] then free[#free + 1] = i end end
    w.apple = free[math.random(#free)]
  end
  function w:new()
    self.snake, self.body, self.turns = {}, {}, {}
    for i = 0, 3 do local p = ROWS // 2 * COLS + 6 + i self.snake[#self.snake + 1] = p self.body[p] = true end
    self.dx, self.dy, self.over, self.pause, self.score = 1, 0, false, true, 0
    apple()
  end
  local function cell(p, kind)
    local x, y = w.ox + p % COLS * S, w.oy + p // COLS * S
    v.fill(x, y, S, S, (p % COLS + p // COLS) % 2 == 0 and 0x1D2129 or 0x20252E)
    if kind == "apple" then
      v.circle(x + S / 2, y + S / 2 + 1, 9, theme.red)
      v.line(x + S // 2, y + 6, x + S // 2 + 4, y + 2, 0x67D38A, 2)
    elseif kind then v.fill(x + 1, y + 1, S - 2, S - 2, kind == "head" and 0x9BF0B4 or 0x67D38A, 1, 8) end
    if kind == "head" then v.circle(x + 9, y + 9, 2, 0x15181F) v.circle(x + 17, y + 9, 2, 0x15181F) end
  end
  local function top(x, y, width)
    v.fill(x, y, width, 52, theme.window)
    v.text(x + 16, y + 16, "Рахунок: " .. w.score, theme.text, 18, "bold")
    v.text(x + 180, y + 18, "Рекорд: " .. best, theme.dim, 15)
    v.text(x + width - 300, y + 18, w.pause and "стрілки — старт" or "пробіл — пауза", theme.dim, 14)
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    self.px, self.py, self.pw = x, y, width
    top(x, y, width)
    C.press(self, x + width - 114, y + 9, 100, 34, "Заново", function() self:new() C.draw(self) end)
    self.ox, self.oy = x + 14, y + 54
    for p = 0, COLS * ROWS - 1 do if not self.body[p] and p ~= self.apple then cell(p) end end
    for i, p in ipairs(self.snake) do cell(p, i == #self.snake and "head" or "body") end
    cell(self.apple, "apple")
    if self.over then
      local mx, my = x + width / 2 - 130, self.oy + ROWS * S / 2 - 45
      v.fill(mx, my, 260, 90, 0x0E1014, 0.85, 14)
      C.middle(mx, my + 8, 260, 44, "Врізалась!", theme.red, 26, "bold")
      C.middle(mx, my + 48, 260, 30, "Enter — ще раз", theme.text, 15)
    end
  end
  -- three times faster than the desktop needs: only what has changed is drawn
  function w:tick()
    if self.over or self.pause or not self.ox then return end
    local t = table.remove(self.turns, 1)
    if t and not (t[1] == -self.dx and t[2] == -self.dy) then self.dx, self.dy = t[1], t[2] end
    local head = self.snake[#self.snake]
    local cx, cy = head % COLS + self.dx, head // COLS + self.dy
    local p = cy * COLS + cx
    local eat = p == self.apple
    local tail = self.snake[1]
    if cx < 0 or cy < 0 or cx >= COLS or cy >= ROWS or self.body[p] and p ~= tail then
      self.over = true
      if self.score > best then best = self.score fs.write(fs.home(), BEST, tostring(best)) end
      C.beep(200, 0.3)
      C.draw(self)
      return
    end
    v.setLayer(self.layer)
    if not eat then
      table.remove(self.snake, 1)
      self.body[tail] = nil
      if tail ~= p then cell(tail) end
    end
    self.snake[#self.snake + 1] = p
    self.body[p] = true
    cell(head, "body")
    cell(p, "head")
    if eat then
      self.score = self.score + 1
      self.every = math.max(0.1, 0.15 - self.score * 0.002)
      apple()
      cell(self.apple, "apple")
      top(self.px, self.py, self.pw)
      C.draw(self)
      C.beep(1200, 0.05)
    end
  end
  local dirs = {[262] = {1, 0}, [263] = {-1, 0}, [264] = {0, 1}, [265] = {0, -1}, [68] = {1, 0}, [65] = {-1, 0}, [83] = {0, 1}, [87] = {0, -1}}
  function w:key(k)
    if self.over then if k == 257 then self:new() self.pause = false C.draw(self) end return end
    if dirs[k] then
      if #self.turns < 3 then self.turns[#self.turns + 1] = dirs[k] end
      if self.pause then self.pause = false C.draw(self) end
    elseif k == 32 then self.pause = not self.pause C.draw(self) end
  end
  w:new()
  return w
end}
