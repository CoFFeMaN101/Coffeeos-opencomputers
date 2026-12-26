local C = ...
local v, theme = C.v, C.theme
local COLS, ROWS, S = 21, 15, 32
local DIRS = {{0, -1}, {1, 0}, {0, 1}, {-1, 0}}
local BX, BY = 10, 14

-- pictures 16 by 16 points, drawn here once
local function grid() local g = {} for i = 0, 255 do g[i] = "." end return g end
local function rect(g, x, y, a, b, c) for j = math.max(0, y), math.min(15, y + b - 1) do for i = math.max(0, x), math.min(15, x + a - 1) do g[j * 16 + i] = c end end end
local function done(g, colors) local r = {} for y = 0, 15 do r[y + 1] = table.concat(g, "", y * 16, y * 16 + 15) end return colors .. "|" .. table.concat(r, "/") end
local BRICK, STEEL, WATER, BUSH, CUP = nil, nil, {}, nil, nil
do
  local g = grid() rect(g, 0, 0, 16, 16, "m")
  for j = 0, 3 do for i = -1, 2 do local o = i * 8 + j % 2 * 4 local l, r = math.max(0, o), math.min(16, o + 7) if r > l then rect(g, l, j * 4, r - l, 3, "b") rect(g, l, j * 4, r - l, 1, "l") end end end
  BRICK = done(g, "m=5c2415,b=b8502c,l=dc7a4a")
  g = grid() rect(g, 0, 0, 16, 16, "a") rect(g, 3, 3, 13, 13, "d") rect(g, 4, 4, 8, 8, "l")
  STEEL = done(g, "a=8c8a94,d=5c5a64,l=e4e2ea")
  for f = 1, 4 do g = grid() rect(g, 0, 0, 16, 16, "w") for i = 0, 2 do rect(g, (i * 5 + f * 3) % 14, 2 + i * 5, 4, 1, "l") rect(g, (i * 7 + 8 - f * 2) % 14, 4 + i * 5, 3, 1, "m") end WATER[f] = done(g, "w=2458b4,l=7ab0f4,m=3a70cc") end
  g = grid() for i = 0, 43 do rect(g, i * 37 % 15, i * 53 % 14, 3, 3, ({"a", "b", "c"})[i % 3 + 1]) end
  BUSH = done(g, "a=2c6e2c,b=4a9a3c,c=1c4e20")
end
CUP = "w=fff6ea,b=7a4526,k=2a1a14,o=e8a13c|................/...wwwwwwww...../..wbbbbbbbbw..../..wwwwwwwwwwww../..wwwwwwwwww.ww./..wkkwwwwkkw..w./..wwkwwwwkww..w./..wwwwwwwwww.ww./..wwwkkkkwwwww../..wwwwwwwwww..../...wwwwwwww...../....wwwwww....../..oooooooooo..../.oooooooooooo.../................/................"
local SPILT = "b=6b3c20,l=9a5c34,w=d8ccba|................/................/................/................/.......w......../..ww.........w../...w...bbb.ww.../......bbbbbb..../..bbbbbblbbbb.../.bbbllbbbbbbbbb./bbbbbbbbbbbllbbb/.bbwwbbbbbbbbbb./..bbwbbbwwbbb.../....bbbbbb....../................/................"
-- a tank looking up, then turned
local function tankArt(a, b)
  local l = {}
  for f = 0, 1 do
    local g = grid()
    for _, x in ipairs {1, 11} do rect(g, x, 1, 4, 14, "t") for y = 1 + f, 14, 2 do rect(g, x, y, 4, 1, "u") end end
    rect(g, 4, 3, 8, 11, "a") rect(g, 5, 5, 6, 6, "b") rect(g, 6, 6, 4, 4, "c") rect(g, 7, 0, 2, 7, "b") rect(g, 7, 0, 1, 7, "c")
    for d = 1, 4 do
      l[d * 2 - 1 + f] = done(g, "t=2a2a26,u=66665c,a=" .. a .. ",b=" .. b .. ",c=fffbe8")
      local r = {}
      for y = 0, 15 do for x = 0, 15 do r[x * 16 + 15 - y] = g[y * 16 + x] end end
      g = r
    end
  end
  return l
end
local LOOKS = {[0xE7B84B] = tankArt("d9a02c", "ffe08a"), [0x5BC46B] = tankArt("3e9a4c", "a4e89c"), [0x9AA3B2] = tankArt("7a7884", "d0ced8"), [0xE5734B] = tankArt("c8502c", "ffa47c"), [0x9B6FD8] = tankArt("8a3c9c", "f4a4ff")}

return {name = "Танчики", color = 0x6B7A3A, new = function()
  local w = {w = COLS * S + 28, h = ROWS * S + 112, fixed = true, every = 0.05, two = false, held = {}, clock = 0}
  local function at(x, y) if x < 0 or y < 0 or x >= COLS or y >= ROWS then return "s" end return w.map[y * COLS + x] end
  -- every level is made anew, the same on both sides
  local function build()
    w.map = {}
    for y = 0, ROWS - 1 do
      for x = 0, 10 do
        local r, c = math.random(), "."
        if x % 2 == 1 or y % 2 == 1 then c = r < 0.4 and "b" or r < 0.45 and "s" or r < 0.51 and "g" or r < 0.55 and "w" or "." else c = r < 0.12 and "b" or r < 0.17 and "g" or "." end
        if y == 0 or y >= ROWS - 1 and x >= 5 then c = "." end
        w.map[y * COLS + x], w.map[y * COLS + 20 - x] = c, c
      end
    end
    for _, p in ipairs {{9, 14}, {9, 13}, {10, 13}, {11, 13}, {11, 14}} do w.map[p[2] * COLS + p[1]] = "b" end
    w.map[BY * COLS + BX] = "B"
    for _, p in ipairs {{7, 14}, {13, 14}, {7, 13}, {13, 13}} do w.map[p[2] * COLS + p[1]] = "." end
  end
  local function born(n) local p = w.players[n] p.x, p.y, p.d, p.t, p.go, p.cool, p.safe = n == 1 and 7 or 13, 14, 1, 0, false, 0, 40 end
  local function level()
    build()
    w.bots, w.shots, w.booms, w.left, w.spawn = {}, {}, {}, 8 + w.level * 2, 10
    for n in ipairs(w.players) do if w.players[n].lives > 0 then born(n) end end
  end
  function w:new()
    self.players = {{lives = 3, color = 0xE7B84B, mine = true}}
    if self.two then self.players[2] = {lives = 3, color = 0x5BC46B, mine = true} end
    self.level, self.score, self.over, self.pause = 1, 0, nil, false
    level()
  end

  local function cell(x, y)
    local c, px, py = at(x, y), w.ox + x * S, w.oy + y * S
    if x < 0 or y < 0 or x >= COLS or y >= ROWS then return end
    if c == "b" then C.pix(px, py, 2, BRICK) return elseif c == "s" then C.pix(px, py, 2, STEEL) return elseif c == "w" then C.pix(px, py, 2, WATER[(w.clock or 0) // 8 % 4 + 1]) return end
    v.fill(px, py, S, S, 0x14110F)
    if c == "B" then C.pix(px, py, 2, CUP) elseif c == "X" then C.pix(px, py, 2, SPILT) end
  end
  local function bush(x, y) if x >= 0 and x < COLS and at(x, y) == "g" then C.pix(w.ox + x * S, w.oy + y * S, 2, BUSH) end end
  local function pos(k) local d = DIRS[k.d] return k.x + (k.go and d[1] * k.t or 0), k.y + (k.go and d[2] * k.t or 0) end
  local function clean(k) cell(k.x, k.y) if k.go then cell(k.x + DIRS[k.d][1], k.y + DIRS[k.d][2]) end end
  local function tank(k)
    local x, y = pos(k)
    local px, py, d = (w.ox + x * S + S / 2) // 1, (w.oy + y * S + S / 2) // 1, DIRS[k.d]
    local look = LOOKS[k.armor and k.armor > 1 and 0x9B6FD8 or k.armor and k.color == 0x9B6FD8 and 0x9AA3B2 or k.color]
    C.pix(px - 16, py - 16, 2, look[k.d * 2 - 1 + (k.go and w.clock // 2 % 2 or 0)])
    if (k.safe or 0) > 0 and k.safe % 6 < 3 then v.outline(px - 16, py - 16, 32, 32, 0x9FE8FF, 2, 10) end
    bush(k.x, k.y)
    if k.go then bush(k.x + d[1], k.y + d[2]) end
  end
  local function info()
    v.fill(w.px, w.py, w.pw, 46, theme.window)
    v.text(w.px + 280, w.py + 6, "Рівень " .. w.level .. ", ворогів: " .. w.left + #w.bots, theme.text, 16, "bold")
    local t = "Рахунок " .. w.score .. "   Рекорд " .. C.best("tanks", w.score)
    v.text(w.px + 280, w.py + 26, t, theme.dim, 13)
    for n, p in ipairs(w.players) do for i = 1, p.lives do v.fill(w.px + w.pw - 14 - i * 18, w.py + 4 + (n - 1) * 20, 14, 14, p.color, 1, 3) end end
  end
  local function word(a, b)
    v.fill(w.ox + COLS * S / 2 - 200, w.oy + 190, 400, 110, 0x0E1014, 0.9, 16)
    C.middle(w.ox, w.oy + 202, COLS * S, 44, a, 0xFFFFFF, 28, "bold")
    C.middle(w.ox, w.oy + 252, COLS * S, 28, b, 0xC9CDD6, 15)
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    self.px, self.py, self.pw, self.ox, self.oy = x, y, width, x + 14, y + 50
    info()
    for i, t in ipairs {"Один", "Удвох"} do local on = self.two == (i == 2) C.press(self, x + 14 + (i - 1) * 90, y + 8, 84, 32, t, function() self.two = i == 2 self:new() C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    for cy = 0, ROWS - 1 do for cx = 0, COLS - 1 do cell(cx, cy) if at(cx, cy) == "g" then bush(cx, cy) end end end
    for _, p in ipairs(self.players) do if p.lives > 0 then tank(p) end end
    for _, b in ipairs(self.bots) do tank(b) end
    if self.over then word(self.over, "Enter — ще раз") elseif self.pause then word("Пауза", "P — далі. " .. (self.two and "Жовтий: WASD і пробіл, зелений: стрілки й Enter" or "WASD або стрілки, пробіл — вогонь")) end
  end

  local function free(x, y, who)
    local c = at(x, y)
    if c ~= "." and c ~= "g" then return false end
    for _, l in ipairs {w.players, w.bots} do for _, k in ipairs(l) do
      if k ~= who and (k.lives or 1) > 0 and k.x then
        if k.x == x and k.y == y then return false end
        if k.go and k.x + DIRS[k.d][1] == x and k.y + DIRS[k.d][2] == y then return false end
      end
    end end
    return true
  end
  local function fire(k)
    if k.cool > 0 then return end
    local x, y = pos(k)
    k.cool = k.mine and 9 or 26
    w.shots[#w.shots + 1] = {x = x + 0.5 + DIRS[k.d][1] * 0.45, y = y + 0.5 + DIRS[k.d][2] * 0.45, d = k.d, mine = k.mine}
    if k.mine then C.beep(500, 0.02) end
  end
  local function drive(k, want, speed)
    if k.go then
      k.t = k.t + speed
      if k.t >= 1 then k.x, k.y, k.t, k.go = k.x + DIRS[k.d][1], k.y + DIRS[k.d][2], 0, false end
    end
    if not k.go and want then
      k.d = want
      if free(k.x + DIRS[want][1], k.y + DIRS[want][2], k) then k.go = true end
    end
  end
  local function boom(x, y, n) w.booms[#w.booms + 1] = {x, y, n or 6, n and 0.5 or 1} end
  local function lost(t) w.over = t C.best("tanks", w.score, true) C.beep(200, 0.4) end
  local SETS = {{[87] = 1, [68] = 2, [83] = 3, [65] = 4}, {[265] = 1, [262] = 2, [264] = 3, [263] = 4}}
  function w:tick()
    if self.over or self.pause or not self.ox then return end
    v.setLayer(self.layer)
    for _, p in ipairs(self.players) do if p.lives > 0 then clean(p) end end
    for _, b in ipairs(self.bots) do clean(b) end
    -- a shot on the edge of a square leaves its mark on the next one, too
    for _, s in ipairs(self.shots) do for i = -1, 1, 2 do for j = -1, 1, 2 do local a, b = (s.x + i * 0.15) // 1, (s.y + j * 0.15) // 1 cell(a, b) bush(a, b) end end end
    for _, b in ipairs(self.booms) do for i = -1, 1 do for j = -1, 1 do cell(b[1] // 1 + i, b[2] // 1 + j) bush(b[1] // 1 + i, b[2] // 1 + j) end end end
    for i = #self.booms, 1, -1 do if self.booms[i][3] <= 0 then table.remove(self.booms, i) end end
    self.clock = self.clock + 1
    if self.clock % 8 == 0 then for i, c in pairs(self.map) do if c == "w" then cell(i % COLS, i // COLS) end end end
    local changed = false
    -- players
    for n, p in ipairs(self.players) do
      if p.lives > 0 then
        local want
        for i, set in ipairs(SETS) do if self.two and i == n or not self.two then for k, d in pairs(set) do if self.held[k] and (not want or self.held[k] > want[1]) then want = {self.held[k], d} end end end end
        p.cool, p.safe = math.max(0, p.cool - 1), math.max(0, p.safe - 1)
        drive(p, want and want[2], 0.2)
        if self.held[32] and n == 1 or (self.held[257] or self.held[335]) and (n == 2 or not self.two) then fire(p) end
      end
    end
    -- the others
    self.spawn = self.spawn - 1
    if self.left > 0 and #self.bots < (self.two and 6 or 4) and self.spawn <= 0 then
      local x = ({0, 10, 20})[math.random(3)]
      if free(x, 0) then
        local r = math.random()
        local b = {x = x, y = 0, d = 3, t = 0, go = false, cool = 20, armor = r < 0.12 + self.level * 0.03 and 3 or 1, speed = r > 0.8 and 0.17 or 0.09}
        b.color = b.armor > 1 and 0x9B6FD8 or b.speed > 0.1 and 0xE5734B or 0x9AA3B2
        self.bots[#self.bots + 1], self.left, self.spawn, changed = b, self.left - 1, 40, true
      end
    end
    for _, b in ipairs(self.bots) do
      b.cool = math.max(0, b.cool - 1)
      local want = b.d
      if not b.go then
        local ahead = at(b.x + DIRS[b.d][1], b.y + DIRS[b.d][2])
        if math.random() < 0.18 or not free(b.x + DIRS[b.d][1], b.y + DIRS[b.d][2], b) and (ahead ~= "b" or math.random() < 0.1) then
          local r = math.random()
          want = r < 0.4 and 3 or r < 0.65 and (b.x < BX and 2 or 4) or math.random(4)
        end
        if ahead == "b" or ahead == "B" then fire(b) end
      end
      if math.random() < 0.03 then fire(b) end
      drive(b, want, b.speed)
    end
    -- shots go in small steps, so that nothing is jumped over
    for i = #self.shots, 1, -1 do
      local s = self.shots[i]
      for _ = 1, 3 do
        s.x, s.y = s.x + DIRS[s.d][1] * 0.17, s.y + DIRS[s.d][2] * 0.17
        local cx, cy = s.x // 1, s.y // 1
        local c = at(cx, cy)
        local hit = c == "s" or c == "b" or c == "B"
        if c == "b" then self.map[cy * COLS + cx] = "." cell(cx, cy) boom(cx + 0.5, cy + 0.5, 3) elseif c == "s" then boom(s.x, s.y, 2) end
        if c == "B" then self.map[cy * COLS + cx] = "X" boom(s.x, s.y) lost("Каву розлито!") C.draw(self) return end
        if not hit then
          for _, l in ipairs {self.players, self.bots} do
            for k = #l, 1, -1 do
              local t = l[k]
              if not hit and (t.lives or 1) > 0 and (t.mine or false) ~= (s.mine or false) then
                local x, y = pos(t)
                if math.abs(x + 0.5 - s.x) < 0.42 and math.abs(y + 0.5 - s.y) < 0.42 then
                  hit = true
                  if t.mine then
                    if t.safe == 0 then
                      t.lives, changed = t.lives - 1, true
                      boom(x + 0.5, y + 0.5)
                      C.beep(250, 0.1)
                      if t.lives > 0 then born(k) end
                      local alive = false
                      for _, p in ipairs(self.players) do alive = alive or p.lives > 0 end
                      if not alive then lost("Танки скінчились") C.draw(self) return end
                    end
                  else
                    t.armor = t.armor - 1
                    if t.armor <= 0 then boom(x + 0.5, y + 0.5) table.remove(l, k) self.score, changed = self.score + (t.color == 0x9AA3B2 and 100 or 200), true end
                  end
                end
              end
            end
          end
        end
        for k, o in ipairs(self.shots) do if o ~= s and not hit and (o.mine or false) ~= (s.mine or false) and math.abs(o.x - s.x) + math.abs(o.y - s.y) < 0.35 then hit, o.dead = true, true end end
        if hit then s.dead = true break end
      end
      if s.dead then table.remove(self.shots, i) end
    end
    for i = #self.shots, 1, -1 do if self.shots[i].dead then table.remove(self.shots, i) end end
    if #self.bots == 0 and self.left == 0 then self.level = self.level + 1 C.beep(1200, 0.1) level() C.draw(self) return end
    v.clip(self.ox, self.oy, COLS * S, ROWS * S)
    for _, p in ipairs(self.players) do if p.lives > 0 then tank(p) end end
    for _, b in ipairs(self.bots) do tank(b) end
    for _, s in ipairs(self.shots) do local d = DIRS[s.d][1] ~= 0 v.fill((self.ox + s.x * S) // 1 - (d and 4 or 3), (self.oy + s.y * S) // 1 - (d and 3 or 4), d and 8 or 6, d and 6 or 8, s.mine and 0xFFF6D8 or 0xFF9A6B) end
    for i = #self.booms, 1, -1 do
      local b = self.booms[i]
      b[3] = b[3] - 1
      -- square puffs, like everything here
      local x, y, r = (self.ox + b[1] * S) // 2 * 2, (self.oy + b[2] * S) // 2 * 2, (34 - b[3] * 3) * b[4] // 2 * 2
      for _, q in ipairs {{1, 0xC8321A}, {0.72, 0xFF8A24}, {0.42, 0xFFF0A0}} do local z = r * q[1] // 4 * 2 v.fill(x - z * 2, y - z, z * 4, z * 2, q[2], 0.9) v.fill(x - z, y - z * 2, z * 2, z * 4, q[2], 0.9) end
    end
    v.clip()
    if changed then info() for i, t in ipairs {"Один", "Удвох"} do local on = self.two == (i == 2) C.press({hits = {}}, self.px + 14 + (i - 1) * 90, self.py + 8, 84, 32, t, function() end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end end
  end
  function w:key(k)
    -- the key pressed last wins
    if not self.held[k] then self.count = (self.count or 0) + 1 self.held[k] = self.count end
    if self.over then if k == 257 then self:new() C.draw(self) end elseif k == 80 then self.pause = not self.pause C.draw(self) end
  end
  function w:keyup(k) self.held[k] = nil end
  function w:release() self.held = {} end
  w:new()
  w.pause = true
  return w
end}
