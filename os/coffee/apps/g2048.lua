local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local BEST = "coffee/2048.txt"
local S, G = 100, 10
local colors = {[2] = 0xEEE4DA, [4] = 0xEDE0C8, [8] = 0xF2B179, [16] = 0xF59563, [32] = 0xF67C5F, [64] = 0xF65E3B, [128] = 0xEDCF72, [256] = 0xEDCC61, [512] = 0xEDC850, [1024] = 0xEDC53F, [2048] = 0xEDC22E}

return {name = "2048", color = 0xEDC22E, new = function()
  local w = {w = 4 * S + 5 * G + 28, h = 4 * S + 5 * G + 130, fixed = true}
  local best = tonumber(fs.read(fs.home(), BEST) or "") or 0
  local function add()
    local free = {}
    for i = 1, 16 do if w.c[i] == 0 then free[#free + 1] = i end end
    if #free > 0 then local i = free[math.random(#free)] w.c[i] = math.random(10) == 1 and 4 or 2 w.fresh = i end
  end
  function w:new() self.c, self.score, self.over = {}, 0, false for i = 1, 16 do self.c[i] = 0 end add() add() end
  local function can()
    for i = 1, 16 do
      if w.c[i] == 0 or i % 4 ~= 0 and w.c[i] == w.c[i + 1] or i <= 12 and w.c[i] == w.c[i + 4] then return true end
    end
  end
  -- first: the cell of each row that things fall to; step: away from it
  local function push(first, along, step)
    local moved = false
    for r = 0, 3 do
      local l, was = {}, {}
      for k = 0, 3 do local n = w.c[first + r * along + k * step] was[k] = n if n > 0 then l[#l + 1] = n end end
      local o, i = {}, 1
      while i <= #l do
        if l[i] == l[i + 1] then o[#o + 1] = l[i] * 2 w.score = w.score + l[i] * 2 i = i + 2 else o[#o + 1] = l[i] i = i + 1 end
      end
      for k = 0, 3 do local n = o[k + 1] or 0 if n ~= was[k] then moved = true end w.c[first + r * along + k * step] = n end
    end
    return moved
  end
  local moves = {[263] = {1, 4, 1}, [262] = {4, 4, -1}, [265] = {1, 1, 4}, [264] = {13, 1, -4}}
  moves[65], moves[68], moves[87], moves[83] = moves[263], moves[262], moves[265], moves[264]
  function w:key(k)
    if self.over then if k == 257 then self:new() C.draw(self) end return end
    if moves[k] and push(table.unpack(moves[k])) then
      add()
      if self.score > best then best = self.score self.dirty = true end
      if not can() then self.over = true C.beep(250, 0.3) end
      if self.dirty and self.over then fs.write(fs.home(), BEST, tostring(best)) self.dirty = nil end
      C.draw(self)
    end
  end
  function w:closed() if self.dirty then fs.write(fs.home(), BEST, tostring(best)) end end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.text(x + 18, y + 10, "Рахунок: " .. math.floor(self.score), theme.text, 18, "bold")
    v.text(x + 18, y + 34, "Рекорд: " .. math.floor(best), theme.dim, 14)
    C.press(self, x + width - 114, y + 12, 100, 34, "Заново", function() self:new() C.draw(self) end)
    local bx, by = x + 14, y + 60
    v.fill(bx, by, 4 * S + 5 * G, 4 * S + 5 * G, 0x8F8176, 1, 14)
    for i = 1, 16 do
      local cx, cy, n = bx + G + (i - 1) % 4 * (S + G), by + G + (i - 1) // 4 * (S + G), math.floor(self.c[i])
      v.fill(cx, cy, S, S, n == 0 and 0xFFFFFF or colors[n] or 0x3C3A32, n == 0 and 0.18 or 1, 10)
      if n > 0 then C.middle(cx, cy, S, S, tostring(n), n <= 4 and 0x776E65 or 0xFFFFFF, n < 100 and 44 or n < 1000 and 38 or 30, "bold") end
    end
    if self.over then
      v.fill(bx, by, 4 * S + 5 * G, 4 * S + 5 * G, 0x1A1512, 0.75, 14)
      C.middle(bx, by + 160, 4 * S + 5 * G, 50, "Ходів немає", 0xFFFFFF, 32, "bold")
      C.middle(bx, by + 214, 4 * S + 5 * G, 30, "Enter — ще раз", 0xE8DDD2, 17)
    end
  end
  w:new()
  return w
end}
