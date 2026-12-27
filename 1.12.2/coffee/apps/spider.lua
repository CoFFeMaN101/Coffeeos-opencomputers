local C = ...
local v, theme = C.v, C.theme
local NAMES = {"Т", "2", "3", "4", "5", "6", "7", "8", "9", "10", "В", "Д", "К"}
-- hearts, diamonds, clubs, spades; the first one, two or four of this order are played
local SUITS = {4, 1, 3, 2}
local LEVELS = {{1, "1 масть"}, {2, "2 масті"}, {4, "4 масті"}}

return {name = "Павук", color = 0x245C6B, new = function()
  local GAP = 12
  local CW = math.min(84, ((C.size()) - 24) // 10 - GAP)
  local CH = CW * 116 // 84
  local w = {w = 10 * (CW + GAP) + GAP, h = 700, fixed = true, level = 1}
  local function red(c) return c.s < 3 end
  function w:new()
    local d = {}
    -- always eight rows from the king to the ace
    for k = 0, 7 do local s = SUITS[k % self.level + 1] for n = 1, 13 do table.insert(d, math.random(#d + 1), {s = s, n = n}) end end
    self.piles, self.done, self.moves, self.sel, self.undo, self.won, self.say = {}, {}, 0, nil, {}, false, nil
    for i = 1, 10 do
      self.piles[i] = {}
      for k = 1, i < 5 and 6 or 5 do local c = table.remove(d) c.up = k == (i < 5 and 6 or 5) self.piles[i][k] = c end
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
  local function empty(x, y) v.outline(x, y, CW, CH, 0xFFFFFF, 2, 9, 0.25) end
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
    local s = {piles = {}, done = {table.unpack(w.done)}, stock = copy(w.stock)}
    for i = 1, 10 do s.piles[i] = copy(w.piles[i]) end
    w.undo[#w.undo + 1] = s
    if #w.undo > 60 then table.remove(w.undo, 1) end
    w.moves = w.moves + 1
    w.say = nil
  end
  local function list(k) return w.piles[k] end
  -- cards of one suit in a row go together
  local function row(p, i)
    if not p[i] or not p[i].up then return false end
    for k = i + 1, #p do if p[k].s ~= p[i].s or p[k].n ~= p[k - 1].n - 1 then return false end end
    return true
  end
  local function onPile(c, p) local t = p[#p] return not t or t.n == c.n + 1 end
  -- a whole row from the king to the ace goes away
  local function gather(k)
    local p = w.piles[k]
    if #p < 13 or p[#p].n ~= 1 or p[#p - 12].n ~= 13 or not row(p, #p - 12) then return end
    w.done[#w.done + 1] = p[#p].s
    for _ = 1, 13 do table.remove(p) end
    if #p > 0 then p[#p].up = true end
    C.beep(900, 0.05) C.beep(1200, 0.08)
    if #w.done == 8 then w.won = true C.beep(1200, 0.1) C.beep(1600, 0.2) C.best("spider" .. w.level, C.best("spider" .. w.level, 0) + 1, true) end
  end
  local function move(from, i, to)
    local a, b = list(from), list(to)
    if a == b or not row(a, i) or not onPile(a[i], b) then return false end
    save()
    local n = #a
    for k = i, n do b[#b + 1] = a[k] end
    for k = n, i, -1 do a[k] = nil end
    if #a > 0 then a[#a].up = true end
    gather(to)
    return true
  end
  -- two clicks: first to the same suit, then to any card, then to an empty place
  local function best(from, i)
    local c = list(from)[i]
    for try = 1, 3 do for k = 1, 10 do
      local t = k ~= from and w.piles[k][#w.piles[k]]
      if k ~= from and (try == 1 and t and t.s == c.s or try == 2 and t or try == 3 and not t and i > 1) and move(from, i, k) then return true end
    end end
  end
  local function deal()
    if #w.stock == 0 then return end
    for k = 1, 10 do if #w.piles[k] == 0 then w.say = "Спершу поклади щось на порожнє місце" C.beep(180, 0.03) return end end
    save()
    for k = 1, 10 do local c = table.remove(w.stock) c.up = true w.piles[k][#w.piles[k] + 1] = c end
    for k = 1, 10 do gather(k) end
  end

  local function steps(p, room)
    local up = 0
    for _, c in ipairs(p) do if c.up then up = up + 1 end end
    local a, b = 12, 30
    while (#p - up) * a + math.max(0, up - 1) * b + CH > room and b > 10 do b = b - 1 if a > 5 and b % 3 == 0 then a = a - 1 end end
    return a, b
  end
  local function room() return w.h - 38 - 24 - 60 - CH - 18 end
  local function under(x, y)
    for k = #w.spots, 1, -1 do local s = w.spots[k] if x >= s[1] and y >= s[2] and x < s[1] + CW and y < s[2] + CH then return s[3], s[4] end end
    local col = (x - w.x0 - GAP) // (CW + GAP) + 1
    if y > w.y0 + 56 and y < w.bottom and col >= 1 and col <= 10 then return col // 1, #w.piles[col // 1] end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 24, 0x1C5266)
    v.fill(x, y + height - 40, width, 40, 0x1C5266, 1, 12)
    self.x0, self.y0, self.spots = x, y, {}
    local function spot(px, py, k, i) self.spots[#self.spots + 1] = {px, py, k, i} end
    local bx = x + GAP
    for _, l in ipairs(LEVELS) do
      C.press(self, bx, y + 9, 86, 32, l[2], function()
        if self.level == l[1] then return end
        local function go() self.level = l[1] self:new() C.draw(self) end
        if self.moves > 0 and not self.won then C.ask {title = "Павук", text = "Почати нову гру?", ok = "Так", done = go} else go() end
      end, self.level == l[1] and 0xD08A45 or 0x153E4E, 0xFFFFFF)
      bx = bx + 92
    end
    v.text(bx + 12, y + 16, self.say or "Ходів: " .. self.moves .. "    Перемог: " .. C.best("spider" .. self.level, 0), self.say and 0xFFC94D or 0xFFFFFF, 16, "bold", 0.9)
    C.press(self, x + width - 110, y + 9, 96, 32, "Заново", function() C.ask {title = "Павук", text = "Почати нову гру?", ok = "Так", done = function() self:new() C.draw(self) end} end, 0x153E4E, 0xFFFFFF)
    if #self.undo > 0 then C.press(self, x + width - 214, y + 9, 96, 32, "Назад", function() self:back() end, 0x153E4E, 0xFFFFFF) end
    local sx, sy = x + GAP, y + 56
    for k = 1, 10 do
      local px, py, p = sx + (k - 1) * (CW + GAP), sy, self.piles[k]
      if #p == 0 or self.hand and self.sel and self.sel[1] == k and self.sel[2] == 1 then empty(px, py) end
      if #p == 0 then spot(px, py, k, 0) end
      local a, b = steps(p, room())
      for i, c in ipairs(p) do if not (self.hand and self.sel and self.sel[1] == k and i >= self.sel[2]) then card(px, py, c, self.sel and self.sel[1] == k and i >= self.sel[2]) end spot(px, py, k, i) py = py + (c.up and b or a) end
    end
    -- below: the rows that are done, and what is still to be dealt
    local by = y + height - 24 - CH - 4
    self.bottom = by
    for i, s in ipairs(self.done) do card(x + GAP + (i - 1) * 26, by, {s = s, n = 13, up = true}) end
    if #self.done == 0 then v.text(x + GAP, by + CH - 26, "Збери ряд однієї масті від короля до туза", 0xFFFFFF, 14, nil, 0.6) end
    local n = #self.stock // 10
    for i = 1, n do local px = x + width - GAP - CW - (n - i) * 22 card(px, by, {up = false}) spot(px, by, "s", 0) end
    if n == 0 then empty(x + width - GAP - CW, by) end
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
    local _, step = steps(l, room())
    local n = #l - s[2] + 1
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
    if s then self.piles, self.done, self.stock, self.sel, self.won, self.say = s.piles, s.done, s.stock, nil, false, nil C.draw(self) end
  end
  function w:down(x, y)
    self:drop()
    if self.won then return end
    local k, i = under(x, y)
    self.from = nil
    if k == "s" then self.sel = nil deal() C.draw(self) return end
    if not k then if self.sel then self.sel = nil C.draw(self) end return end
    local can = i > 0 and row(self.piles[k], i)
    if self.sel then
      local s = self.sel
      self.sel = nil
      if s[1] == k and s[2] == i then best(k, i) elseif not move(s[1], s[2], k) and can then self.sel, self.from = {k, i}, {x, y} end
      C.draw(self)
    elseif can then self.sel, self.from = {k, i}, {x, y} C.draw(self) end
  end
  function w:up(x, y)
    local held = self.hand
    if not self.from or not self.sel or not held and math.abs(x - self.from[1]) + math.abs(y - self.from[2]) < 24 then self.from = nil return end
    self:drop()
    local s = self.sel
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
