local C = ...
local v, theme = C.v, C.theme
local CW, CH, GAP = 84, 116, 14
local NAMES = {"Т", "2", "3", "4", "5", "6", "7", "8", "9", "10", "В", "Д", "К"}
-- hearts, diamonds, clubs, spades

return {name = "Косинка", color = 0x2C7A4B, new = function()
  local w = {w = 7 * (CW + GAP) + GAP, h = 660, fixed = true}
  local function red(c) return c.s < 3 end
  function w:new()
    local d = {}
    for s = 1, 4 do for n = 1, 13 do table.insert(d, math.random(#d + 1), {s = s, n = n}) end end
    self.piles, self.home, self.waste, self.moves, self.sel, self.undo, self.won = {}, {{}, {}, {}, {}}, {}, 0, nil, {}, false
    for i = 1, 7 do
      self.piles[i] = {}
      for k = 1, i do local c = table.remove(d) c.up = k == i self.piles[i][k] = c end
    end
    self.stock = d
  end
  local function suit(x, y, k, s)
    local c = s < 3 and 0xD63B3B or 0x23262E
    if s == 2 then v.polygon(c, 1, x, y - k, x + k * 0.75, y, x, y + k, x - k * 0.75, y)
    elseif s == 1 then v.circle(x - k * 0.42, y - k * 0.3, k * 0.5, c) v.circle(x + k * 0.42, y - k * 0.3, k * 0.5, c) v.polygon(c, 1, x - k * 0.86, y - k * 0.08, x + k * 0.86, y - k * 0.08, x, y + k)
    elseif s == 4 then v.circle(x - k * 0.42, y + k * 0.2, k * 0.48, c) v.circle(x + k * 0.42, y + k * 0.2, k * 0.48, c) v.polygon(c, 1, x - k * 0.84, y + k * 0.02, x, y - k, x + k * 0.84, y + k * 0.02) v.polygon(c, 1, x, y, x + k * 0.4, y + k, x - k * 0.4, y + k)
    else v.circle(x, y - k * 0.45, k * 0.46, c) v.circle(x - k * 0.48, y + k * 0.22, k * 0.46, c) v.circle(x + k * 0.48, y + k * 0.22, k * 0.46, c) v.polygon(c, 1, x, y - k * 0.2, x + k * 0.4, y + k, x - k * 0.4, y + k) end
  end
  local function empty(x, y, s) v.outline(x, y, CW, CH, 0xFFFFFF, 2, 9, 0.25) if s then v.text(x + CW / 2 - v.textWidth(s, 26, "bold") / 2, y + CH / 2 - 18, s, 0xFFFFFF, 26, "bold", 0.25) end end
  local function card(x, y, c, picked)
    if not c.up then
      v.fill(x, y, CW, CH, 0xF1ECE6, 1, 9) v.fill(x + 4, y + 4, CW - 8, CH - 8, 0x7A4A2E, 1, 6)
      for i = 1, 3 do v.outline(x + 4 + i * 8, y + 4 + i * 8, CW - 8 - i * 16, CH - 8 - i * 16, 0xE7A867, 1, 4, 0.6) end
      return
    end
    v.fill(x, y, CW, CH, 0xFBF9F5, 1, 9)
    v.outline(x, y, CW, CH, picked and 0xFFC94D or 0x000000, picked and 4 or 1, 9, picked and 1 or 0.25)
    local col = red(c) and 0xD63B3B or 0x23262E
    v.text(x + 8, y + 5, NAMES[c.n], col, 20, "bold")
    suit(x + CW - 17, y + 17, 9, c.s)
    suit(x + CW / 2, y + CH / 2 + 12, 24, c.s)
  end

  local function save()
    local function copy(l) local r = {} for i, c in ipairs(l) do r[i] = {s = c.s, n = c.n, up = c.up} end return r end
    local s = {piles = {}, home = {}, stock = copy(w.stock), waste = copy(w.waste)}
    for i = 1, 7 do s.piles[i] = copy(w.piles[i]) end
    for i = 1, 4 do s.home[i] = copy(w.home[i]) end
    w.undo[#w.undo + 1] = s
    if #w.undo > 60 then table.remove(w.undo, 1) end
    w.moves = w.moves + 1
  end
  local function onHome(c, h) return #h == 0 and c.n == 1 or #h > 0 and h[#h].s == c.s and h[#h].n == c.n - 1 end
  local function onPile(c, p) local t = p[#p] return not t and c.n == 13 or t and t.up and t.n == c.n + 1 and red(t) ~= red(c) end
  local function list(k) return k == "w" and w.waste or type(k) == "number" and w.piles[k] or w.home[tonumber(k:sub(2))] end
  -- from a place, beginning with a card, to a place
  local function move(from, i, to)
    local a, b = list(from), list(to)
    if a == b or not a[i] then return false end
    if type(to) == "number" and not onPile(a[i], b) then return false end
    if type(to) == "string" and (to == "w" or i ~= #a or not onHome(a[i], b)) then return false end
    save()
    a, b = list(from), list(to)
    local n = #a
    for k = i, n do b[#b + 1] = a[k] end
    for k = n, i, -1 do a[k] = nil end
    if #a > 0 and type(from) == "number" then a[#a].up = true end
    local all = 0
    for k = 1, 4 do all = all + #w.home[k] end
    if all == 52 then w.won = true C.beep(1200, 0.1) C.beep(1600, 0.2) C.best("cards", C.best("cards", 0) + 1, true) end
    return true
  end
  local function best(from, i)
    local a = list(from)
    if i == #a then for k = 1, 4 do if move(from, i, "h" .. k) then return true end end end
    for k = 1, 7 do if #w.piles[k] > 0 and k ~= from and move(from, i, k) then return true end end
    if not (type(from) == "number" and i == 1) then for k = 1, 7 do if #w.piles[k] == 0 and move(from, i, k) then return true end end end
  end
  local function deal()
    save()
    if #w.stock > 0 then local c = table.remove(w.stock) c.up = true w.waste[#w.waste + 1] = c
    else for k = #w.waste, 1, -1 do local c = w.waste[k] c.up = false w.stock[#w.stock + 1] = c end w.waste = {} end
  end

  local function steps(p, room)
    local up = 0
    for _, c in ipairs(p) do if c.up then up = up + 1 end end
    local a, b = 12, 30
    while (#p - up) * a + math.max(0, up - 1) * b + CH > room and b > 12 do b = b - 1 if a > 6 and b % 3 == 0 then a = a - 1 end end
    return a, b
  end
  -- what lies under a point: the place and the number of the card
  local function under(x, y)
    for k = #w.spots, 1, -1 do local s = w.spots[k] if x >= s[1] and y >= s[2] and x < s[1] + CW and y < s[2] + CH then return s[3], s[4] end end
    local col = (x - w.x0 - GAP) // (CW + GAP) + 1
    if y > w.y0 + CH + 70 and col >= 1 and col <= 7 then return col // 1, #w.piles[col // 1] end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 24, 0x1F6B45)
    v.fill(x, y + height - 40, width, 40, 0x1F6B45, 1, 12)
    self.x0, self.y0, self.spots = x, y, {}
    local function spot(px, py, k, i) self.spots[#self.spots + 1] = {px, py, k, i} end
    local sx, sy = x + GAP, y + 52
    v.text(x + GAP, y + 14, "Ходів: " .. self.moves .. "    Перемог: " .. C.best("cards", 0), 0xFFFFFF, 16, "bold", 0.9)
    if #self.stock > 0 then card(sx, sy, self.stock[#self.stock]) else empty(sx, sy, "↻") end
    spot(sx, sy, "s", 0)
    local out = self.hand and self.sel and self.sel[1]
    if #self.waste > (out == "w" and 1 or 0) then card(sx + CW + GAP, sy, self.waste[#self.waste - (out == "w" and 1 or 0)], not out and self.sel and self.sel[1] == "w") spot(sx + CW + GAP, sy, "w", #self.waste) else empty(sx + CW + GAP, sy) end
    for k = 1, 4 do
      local px, h = sx + (k + 2) * (CW + GAP), self.home[k]
      local gone = out == "h" .. k and 1 or 0
      if #h > gone then card(px, sy, h[#h - gone], gone == 0 and self.sel and self.sel[1] == "h" .. k) else empty(px, sy, "Т") end
      spot(px, sy, "h" .. k, #h)
    end
    for k = 1, 7 do
      local px, py, p = sx + (k - 1) * (CW + GAP), sy + CH + 22, self.piles[k]
      if #p == 0 then empty(px, py) spot(px, py, k, 0) end
      local a, b = steps(p, height - 24 - CH - 90)
      if self.hand and self.sel and self.sel[1] == k and self.sel[2] == 1 then empty(px, py) end
      for i, c in ipairs(p) do if not (self.hand and self.sel and self.sel[1] == k and i >= self.sel[2]) then card(px, py, c, self.sel and self.sel[1] == k and i >= self.sel[2]) end spot(px, py, k, i) py = py + (c.up and b or a) end
    end
    C.press(self, x + width - 110, y + 9, 96, 32, "Заново", function() C.ask {title = "Косинка", text = "Почати нову гру?", ok = "Так", done = function() self:new() C.draw(self) end} end, 0x174F33, 0xFFFFFF)
    if #self.undo > 0 then C.press(self, x + width - 214, y + 9, 96, 32, "Назад", function() self:back() end, 0x174F33, 0xFFFFFF) end
    if self.won then
      v.fill(x + width / 2 - 170, y + 270, 340, 100, 0x0E1014, 0.88, 16)
      C.middle(x + width / 2 - 170, y + 284, 340, 40, "Розклав!", 0xFFC94D, 30, "bold")
      C.middle(x + width / 2 - 170, y + 326, 340, 26, "Ходів: " .. self.moves, 0xFFFFFF, 16)
    end
  end
  -- the cards in the hand are a layer of their own and go with the mouse
  local function lift(x, y)
    local s = w.sel
    if not s or not v.newLayer then return end
    local at
    for _, q in ipairs(w.spots) do if q[3] == s[1] and q[4] == s[2] then at = q end end
    if not at then return end
    local l = list(s[1])
    local _, step = steps(l, w.h - 38 - 24 - CH - 90)
    local n = type(s[1]) == "number" and #l - s[2] + 1 or 1
    local sx, sy = C.at(w, at[1] - 6, at[2] - 6)
    local ok, layer = pcall(v.newLayer, sx // 1, sy // 1, CW + 16, CH + (n - 1) * step + 18)
    if not ok then return end
    w.hand = {layer = layer, dx = x - at[1] + 6, dy = y - at[2] + 6}
    local z = C.zoom(w)
    if z ~= 1 then v.scaleLayer(layer, z) end
    if v.carryLayer then v.carryLayer(layer, C.user() or "", w.hand.dx * z // 1, w.hand.dy * z // 1) end
    v.setLayer(layer)
    v.fill(9, 11, CW, CH + (n - 1) * step, 0x000000, 0.3, 9)
    for i = 0, n - 1 do card(6, 6 + i * step, l[s[2] + i]) end
    C.draw(w)
  end
  function w:move(x, y, b)
    -- no button is down: a card that was only clicked stays where it lies
    if b == 0 then
      self.from = nil
      if self.hand then self:drop() self.sel = nil C.draw(self) end
      return
    end
    if not self.from or not self.sel then return end
    if not self.hand then
      if math.abs(x - self.from[1]) + math.abs(y - self.from[2]) < 8 then return end
      lift(self.from[1], self.from[2])
    end
    if self.hand then local sx, sy = C.at(self, x - self.hand.dx, y - self.hand.dy) v.moveLayer(self.hand.layer, sx // 1, sy // 1) end
  end
  function w:drop() if self.hand then pcall(v.freeLayer, self.hand.layer) self.hand = nil end end
  function w:closed() self:drop() end
  function w:lost() self.hand = nil end
  function w:back()
    local s = table.remove(self.undo)
    if s then self.piles, self.home, self.stock, self.waste, self.sel, self.won = s.piles, s.home, s.stock, s.waste, nil, false C.draw(self) end
  end
  function w:down(x, y)
    self:drop()
    if self.won then return end
    local k, i = under(x, y)
    self.from = nil
    if k == "s" then self.sel = nil deal() C.draw(self) return end
    if not k then if self.sel then self.sel = nil C.draw(self) end return end
    if self.sel then
      local s = self.sel
      self.sel = nil
      if s[1] == k and s[2] == i then best(k, i) else if not move(s[1], s[2], k) and i > 0 and list(k)[i] and list(k)[i].up then self.sel = {k, i} self.from = {x, y} end end
      C.draw(self)
      return
    end
    local c = i > 0 and list(k)[i]
    if c and c.up then self.sel, self.from = {k, i}, {x, y} C.draw(self) end
  end
  -- or dragged: let go over another place
  function w:up(x, y)
    local held = self.hand
    if not self.from or not self.sel or not held and math.abs(x - self.from[1]) + math.abs(y - self.from[2]) < 24 then self.from = nil return end
    self:drop()
    local s = self.sel
    -- the middle of the card in the hand tells where it goes, then the mouse
    local k = held and under(x - held.dx + 6 + CW / 2, y - held.dy + 6 + 30)
    if not k or k == "s" or k == s[1] then k = under(x, y) end
    self.sel, self.from = nil, nil
    if k and k ~= "s" then move(s[1], s[2], k) end
    C.draw(self)
  end
  function w:key(k) if k == 259 or k == 90 then self:back() elseif k == 32 and not self.won then self.sel = nil deal() C.draw(self) end end
  w:new()
  return w
end}
