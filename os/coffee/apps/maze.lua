local C = ...
local v, theme = C.v, C.theme
-- a cup of coffee gathers beans, four bugs are after it; the left half of the field, the right one is its mirror
local HALF = {"################", "#......#........", "#o####.#.####.##", "#...............", "#.##.#.###.#....", "#....#.....#.##-", "####.###.###.#  ", ".............#  ", "####.###.###.###", "#....#.....#....", "#.##.#.###.#.##.", "#.o#...#.......#", "##.#.#.#.####.##", "#....#...#......", "################"}
local COLS, ROWS = 31, 15
local map = {}
for y = 0, ROWS - 1 do for x = 0, COLS - 1 do local c = x < 16 and x or 30 - x map[y * COLS + x] = HALF[y + 1]:sub(c + 1, c + 1) end end
local DIRS = {{1, 0}, {0, 1}, {-1, 0}, {0, -1}}
local CUP = "s=cfc4bb,w=fff6ea,b=7a4526,k=2a1a14,r=e07a3c|"
local BODY = {".wwwwwwww...", ".wbbbbbbww..", ".wwwwwwww.w.", ".wkwwwkww.w.", ".wwwwwwww.w.", ".wwkkkwwww..", ".wwwwwwww...", "..wwwwww...."}
local function cup(steam, feet) return CUP .. table.concat(steam, "/") .. "/" .. table.concat(BODY, "/") .. "/" .. feet end
local CUPS = {cup({"...s..s.....", "..s..s......", "...s..s....."}, "..rr..rr...."), cup({"..s..s......", "...s..s.....", "..s..s......"}, "...rr.rr....")}
local BUG = {"..a......a..", "...a....a...", "...cccccc...", "..cwwccwwc..", "..cwkccwkc..", "aacccccccaa.", "..cccdccc...", "aacccdcccaa.", "..cccdccc...", "aacccdcccaa.", "...ccdcc....", "....ccc....."}
local BUG2 = {"...a....a...", "...a....a...", "...cccccc...", "..cwwccwwc..", "..cwkccwkc..", "..cccccccaa.", "aacccdccc...", "..cccdcccaa.", "aacccdccc...", "..cccdcccaa.", "aa.ccdcc....", "....ccc....."}
local function bug(c, d) local p = "a=" .. c .. ",c=" .. c .. ",d=" .. d .. ",w=ffffff,k=111111|" return {p .. table.concat(BUG, "/"), p .. table.concat(BUG2, "/")} end
local AFRAID = "a=4c6fe0,c=2f4fc0,d=6f8ff0,w=ffe0c0,k=ffe0c0|..a......a../...a....a.../...cccccc.../..cwwccwwc../..cwwccwwc../aacccccccaa./..ccccccc.../aacwcwcwcaa./..wcwcwcw.../aacccccccaa./...ccccc..../....ccc....."
local BLINK = AFRAID:gsub("c=2f4fc0", "c=f4ecff"):gsub("w=ffe0c0", "w=d83a2c")
local EYES = "w=ffffff,k=111111|............/............/............/...ww..ww.../...wk..wk.../............/............/............/............/............/............/............"
local CROISSANT = "o=d9913f,l=f2b868,d=9c5a1c|............/....oooo..../..ooldoldoo./.oldolloldo./.oloodooloo./oldo....oldo/oloo....oooo/oldo....odlo/ooo......ooo/.o........o./............/............"
local LOOKS = {bug("ff5a4f", "a02a24"), bug("4fd8e8", "1f8a98"), bug("ffb84a", "b06f14"), bug("ff8fd0", "a8457c")}
local NAMES = {"Рудько — женеться слідом", "Синька — перехоплює", "Рижик — боїться підійти", "Рожа — ходить як хоче"}
local HOMES = {{29, 1}, {1, 1}, {29, 13}, {1, 13}}
local INK, NEON, INNER, BEAN = 0x050308, 0xFF8A4C, 0x7A3418, 0xFFD9B0

return {name = "Лабіринт", color = 0x4A3A6B, new = function()
  local sw, sh = C.size()
  local S = math.max(24, math.min(38, (sw - 90) // COLS, (sh - 200) // ROWS)) // 2 * 2
  local FW, FH = COLS * S, ROWS * S
  local P = S // 12                                   -- a point of a picture
  local w = {w = FW + 28, h = FH + 136, fixed = true, every = 0.05}
  local function at(x, y) return map[y % ROWS * COLS + x % COLS] end
  local function free(x, y, bug) local c = at(x, y) return c ~= "#" and c ~= nil and (bug or c ~= "-" and not (c == " ")) end
  local function pen(x, y) return x >= 13 and x <= 17 and y >= 5 and y <= 7 and map[y * COLS + x] ~= "#" end
  local function place()
    w.me = {x = 15, y = 9, t = 0}
    w.bugs = {}
    for i = 1, 4 do w.bugs[i] = {x = i == 1 and 15 or 12 + i, y = i == 1 and 4 or 7, t = 0, n = i, wait = i == 1 and 0 or i * 2.2 - 2} end
    w.scared, w.clock, w.want, w.ready, w.hold, w.gone = 0, 0, nil, 1.6, 0, nil
  end
  local function level()
    w.beans, w.left, w.bonus = {}, 0, nil
    for k, c in pairs(map) do if (c == "." or c == "o") and k ~= 9 * COLS + 15 then w.beans[k] = c w.left = w.left + 1 end end
    w.total = w.left
    place()
  end
  function w:new() self.score, self.level, self.lives, self.over, self.pause, self.next_, self.go = 0, 1, 3, false, false, 10000, true level() end

  local function bean(x, y)
    if x < 0 or y < 0 or x >= COLS or y >= ROWS then return end
    local k = y * COLS + x
    local px, py, c = w.ox + x * S + S // 2, w.oy + y * S + S // 2, w.beans[k]
    if c == "." then v.fill(px - 3, py - 3, 6, 6, BEAN)
    elseif c == "o" then if w.clock * 3 % 2 < 1.5 then v.circle(px, py, S * 0.29, BEAN) v.circle(px - 3, py - 3, S * 0.08, 0xFFFFFF) end
    elseif map[k] == "-" then v.fill(px - S // 2, py - 3, S, 6, 0xFFE27A) end
    if w.bonus and w.bonus.x == x and w.bonus.y == y then C.pix(px - 6 * P, py - 6 * P, P, CROISSANT) end
  end
  -- black over a place and the one next to it, up to the walls, then the beans again
  local EDGE = S // 2 - (25 * S // 38 | 1) // 2 - 2
  local function wipe(x, y, d)
    local ax, ay, aw, ah = x, y, 1, 1
    if d then if d[1] ~= 0 then aw = 2 if d[1] < 0 then ax = x - 1 end end if d[2] ~= 0 then ah = 2 if d[2] < 0 then ay = y - 1 end end end
    v.fill(w.ox + ax * S - EDGE, w.oy + ay * S - EDGE, aw * S + EDGE * 2, ah * S + EDGE * 2, INK)
    for i = 0, aw - 1 do for j = 0, ah - 1 do bean(ax + i, ay + j) end end
  end
  local function where(a) local d = a.dir or {0, 0} return w.ox + ((a.x + d[1] * a.t) * S + S / 2) // 1, w.oy + ((a.y + d[2] * a.t) * S + S / 2) // 1 end
  local function clean(a) wipe(a.x, a.y, a.dir) end
  local function actors()
    v.clip(w.ox, w.oy, FW, FH)
    local step = w.clock * 7 // 1 % 2 + 1
    for _, b in ipairs(w.bugs) do
      if b ~= w.gone then
        local x, y = where(b)
        local afraid = w.scared > 0 and not b.brave
        C.pix(x - 6 * P, y - 6 * P, P, b.eyes and EYES or afraid and (w.scared < 2 and w.scared * 5 % 2 < 1 and BLINK or AFRAID) or LOOKS[b.n][step], b.dir and b.dir[1] < 0 or false)
      end
    end
    local x, y = where(w.me)
    if w.gone then C.middle(x - 50, y - 12, 100, 24, tostring(w.prize), 0x7BF0FF, 20, "bold")
    else C.pix(x - 6 * P, y - 6 * P, P, CUPS[w.me.dir and step or 1], w.me.left) end
    if w.shown and w.shown > 0 and w.bonusAt then local bx, by = w.ox + w.bonusAt[1] * S + S // 2, w.oy + w.bonusAt[2] * S + S // 2 C.middle(bx - 50, by - 12, 100, 24, tostring(w.bonusWorth), 0xFFB8E0, 20, "bold") end
    v.clip()
  end
  local function top()
    local x, y = w.ox, w.oy - 44
    v.fill(x, y, FW, 44, INK)
    v.text(x + 14, y + 7, string.format("%d", w.score), 0xFFF6EA, 26, "bold")
    v.text(x + 150, y + 13, "Рекорд " .. C.best("maze", w.score), 0xECC9B4, 17)
    local t = "Рівень " .. w.level
    v.text(x + FW - 14 - v.textWidth(t, 17), y + 13, t, 0xECC9B4, 17)
  end
  local function low()
    local x, y = w.ox, w.oy + FH
    v.fill(x, y, FW, 44, INK)
    for i = 1, w.lives - 1 do C.pix(x + 10 + (i - 1) * 44, y + 2, 3, CUPS[1]) end
    for i = 1, math.min(6, w.level) do C.pix(x + FW - 14 - i * 42, y + 4, 3, CROISSANT) end
  end
  local function walls()
    v.fill(w.ox, w.oy, FW, FH, INK)
    local function is(x, y) return x >= 0 and y >= 0 and x < COLS and y < ROWS and map[y * COLS + x] == "#" end
    v.clip(w.ox, w.oy, FW, FH)
    for _, p in ipairs {{25, NEON}, {19, INK}, {11, INNER}, {7, INK}} do
      local t, c = p[1] * S // 38 | 1, p[2]
      local h = t // 2
      local function cx(x) return w.ox + x * S + S // 2 end
      local function cy(y) return w.oy + y * S + S // 2 end
      for y = 0, ROWS - 1 do for x = 0, COLS - 1 do if is(x, y) then
        local r, l, u, d = is(x + 1, y), is(x - 1, y), is(x, y - 1), is(x, y + 1)
        if not (r and l and not u and not d or u and d and not r and not l) then v.fill(cx(x) - h, cy(y) - h, t, t, c, 1, h + 1) end
        if r and not l then local n = x while is(n + 1, y) do n = n + 1 end v.fill(cx(x), cy(y) - h, (n - x) * S + 1, t, c) end
        if d and not u then local n = y while is(x, n + 1) do n = n + 1 end v.fill(cx(x) - h, cy(y), t, (n - y) * S + 1, c) end
      end end end
    end
    v.clip()
  end
  local function board()
    walls()
    for y = 0, ROWS - 1 do for x = 0, COLS - 1 do bean(x, y) end end
    actors()
    if w.over or w.pause or not w.go then
      local mx, my = w.ox + FW / 2 - 200, w.oy + FH / 2 - 110
      v.fill(mx, my, 400, 220, 0x14090A, 0.94, 14)
      v.outline(mx, my, 400, 220, NEON, 3, 14)
      C.middle(mx, my + 14, 400, 40, w.over and "Кава розлилась!" or w.pause and "Пауза" or "Лабіринт", 0xFFF6EA, 28, "bold")
      for i, n in ipairs(NAMES) do C.pix(mx + 50, my + 56 + (i - 1) * 29, 2, LOOKS[i][1]) v.text(mx + 88, my + 58 + (i - 1) * 29, n, 0xECC9B4, 16) end
      C.middle(mx, my + 180, 400, 28, w.over and "Enter — ще раз" or w.pause and "P — далі" or "Enter — почати, стрілки або WASD", 0xFFFFFF, 16, "bold")
    elseif w.ready > 0 then C.middle(w.ox + 13 * S, w.oy + 9 * S + S // 2 - 14 + S, 5 * S, 28, "Готовий?", 0xFFE27A, 22, "bold") end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, INK)
    v.fill(x, y + height - 24, width, 24, INK, 1, 12)
    self.px, self.py, self.pw, self.ox, self.oy = x, y, width, x + 14, y + 44
    top()
    board()
    low()
  end

  local function points(n)
    w.score = w.score + n
    if w.score >= w.next_ then w.next_, w.lives = w.next_ + 20000, w.lives + 1 C.beep(1500, 0.08) low() end
  end
  local function eat(a)
    local k = a.y * COLS + a.x
    if w.bonus and w.bonus.x == a.x and w.bonus.y == a.y then
      w.bonusWorth, w.bonusAt, w.shown = 100 * math.min(20, w.level * w.level + 1), {a.x, a.y}, 20
      points(w.bonusWorth)
      w.bonus = nil
      C.beep(1300, 0.04) C.beep(1700, 0.04)
    end
    local c = w.beans[k]
    if not c then return end
    w.beans[k], w.left = nil, w.left - 1
    points(c == "o" and 50 or 10)
    w.bite = not w.bite
    if c == "o" then
      w.scared, w.chain = math.max(2, 7 - w.level * 0.6), 1
      for _, b in ipairs(w.bugs) do if not b.eyes then b.brave = nil b.turn = true end end
      C.beep(500, 0.03) C.beep(700, 0.03)
    elseif w.bite and w.left % 4 == 0 then C.beep(w.left % 8 == 0 and 420 or 340, 0.01) end
    if w.left == w.total // 3 * 2 or w.left == w.total // 3 then w.bonus = {x = 15, y = 9, left = 9} end
  end
  -- everyone hunts in a way of their own
  local function goal(b)
    local me = w.me
    local d = me.dir or {0, 0}
    if b.eyes then return 15, 6 end
    if pen(b.x, b.y) then return 15, 4 end
    if w.clock % 26 < 5 and w.left > 20 then return HOMES[b.n][1], HOMES[b.n][2] end
    if b.n == 1 then return me.x, me.y
    elseif b.n == 2 then return me.x + d[1] * 5, me.y + d[2] * 5
    elseif b.n == 3 then if math.abs(b.x - me.x) + math.abs(b.y - me.y) < 7 then return HOMES[3][1], HOMES[3][2] end return me.x, me.y
    else
      -- from the other side than the red one
      local r = w.bugs[1]
      if w.clock * 0.13 % 1 < 0.35 then return b.rx or 1, b.ry or 1 end
      return 2 * me.x - r.x, 2 * me.y - r.y
    end
  end
  local function think(b)
    if b.eyes and b.x == 15 and b.y == 6 then b.eyes, b.brave = nil, true end
    if b.n == 4 and math.random() < 0.06 then b.rx, b.ry = math.random(COLS) - 1, math.random(ROWS) - 1 end
    local tx, ty = goal(b)
    local best, dir = 1e9
    local through = b.eyes or pen(b.x, b.y)
    for _, d in ipairs(DIRS) do
      local nx, ny = (b.x + d[1]) % COLS, b.y + d[2]
      if free(nx, ny, through) and not (b.dir and d[1] == -b.dir[1] and d[2] == -b.dir[2]) then
        local n = w.scared > 0 and not b.brave and not b.eyes and not pen(b.x, b.y) and math.random() * 100 or (nx - tx) ^ 2 + (ny - ty) ^ 2
        if n < best then best, dir = n, d end
      end
    end
    b.dir = dir or b.dir and {-b.dir[1], -b.dir[2]}
  end
  local function walk(a, step, arrive)
    if not a.dir then arrive(a) end
    if not a.dir then return end
    a.t = a.t + step
    while a.t >= 1 do
      local over = a.t - 1
      a.x, a.y, a.t = (a.x + a.dir[1]) % COLS, (a.y + a.dir[2]) % ROWS, 0
      arrive(a)
      if not a.dir then break end
      a.t = over
      if over < 1 then break end
    end
  end
  local function mine(a)
    eat(a)
    if w.want and free(a.x + w.want[1], a.y + w.want[2]) then a.dir = w.want end
    if a.dir and not free(a.x + a.dir[1], a.y + a.dir[2]) then a.dir = nil end
    if a.dir and a.dir[1] ~= 0 then a.left = a.dir[1] < 0 end
  end
  local function back(a) a.x, a.y, a.t = (a.x + a.dir[1]) % COLS, (a.y + a.dir[2]) % ROWS, 1 - a.t a.dir = {-a.dir[1], -a.dir[2]} end
  function w:tick()
    if self.over or self.pause or not self.go or not self.ox then return end
    v.setLayer(self.layer)
    if self.ready > 0 then
      self.ready = self.ready - 0.05
      if self.ready <= 0 then board() end
      return
    end
    -- everything stands still for a moment after a bug is eaten
    if self.hold > 0 then
      self.hold = self.hold - 1
      if self.hold == 0 then clean(self.gone) clean(self.me) self.gone = nil end
      return
    end
    local score = self.score
    self.clock = self.clock + 0.05
    self.scared = math.max(0, self.scared - 0.05)
    if self.clock % 0.5 < 0.05 then for k, c in pairs(self.beans) do if c == "o" then wipe(k % COLS, k // COLS) end end end
    clean(self.me)
    for _, b in ipairs(self.bugs) do clean(b) end
    if self.shown and self.shown > 0 then self.shown = self.shown - 1 wipe(self.bonusAt[1] - 1, self.bonusAt[2], DIRS[1]) wipe(self.bonusAt[1] + 1, self.bonusAt[2]) end
    if self.bonus then self.bonus.left = self.bonus.left - 0.05 if self.bonus.left <= 0 then self.bonus = nil wipe(15, 9) elseif self.bonus.left > 8.94 then wipe(15, 9) end end
    -- turning back is possible at any moment, and a turn pressed a little late still counts
    local me, want = self.me, self.want
    if want and me.dir and me.t > 0 then
      if want[1] == -me.dir[1] and want[2] == -me.dir[2] then back(me) if me.dir[1] ~= 0 then me.left = me.dir[1] < 0 end
      elseif me.t < 0.4 and (want[1] ~= me.dir[1] or want[2] ~= me.dir[2]) and free(me.x + want[1], me.y + want[2]) then me.dir = want if want[1] ~= 0 then me.left = want[1] < 0 end end
    end
    local quick = math.min(0.42, 0.33 + self.level * 0.012)
    walk(me, quick, mine)
    for _, b in ipairs(self.bugs) do
      if b.wait > 0 then b.wait = b.wait - 0.05
      else
        if b.turn then b.turn = nil if b.dir and b.t > 0 then back(b) end end
        local tunnel = b.y == 7 and (b.x < 5 or b.x > 25)
        walk(b, b.eyes and 0.8 or self.scared > 0 and not b.brave and 0.18 or tunnel and 0.2 or math.min(0.42, 0.27 + self.level * 0.016 + (b.n == 1 and self.left < 40 and 0.04 or 0)), think)
      end
    end
    local mx, my = where(me)
    for _, b in ipairs(self.bugs) do
      local x, y = where(b)
      if not b.eyes and math.abs(x - mx) + math.abs(y - my) < S * 0.7 then
        if self.scared > 0 and not b.brave then
          self.prize = (100 * 2 ^ self.chain) // 1
          points(self.prize)
          self.chain = math.min(4, self.chain + 1)
          b.eyes, self.gone, self.hold = true, b, 9
          C.beep(900, 0.03) C.beep(1300, 0.03) C.beep(1800, 0.04)
          break
        else
          self.lives = self.lives - 1
          C.beep(500, 0.08) C.beep(350, 0.08) C.beep(200, 0.2)
          if self.lives == 0 then self.over = true C.best("maze", self.score, true) else place() end
          C.draw(self)
          return
        end
      end
    end
    if self.left == 0 then self.level = self.level + 1 C.beep(900, 0.06) C.beep(1200, 0.06) C.beep(1600, 0.1) C.best("maze", self.score, true) level() C.draw(self) return end
    actors()
    if score ~= self.score then top() end
  end
  local keys = {[262] = 1, [68] = 1, [264] = 2, [83] = 2, [263] = 3, [65] = 3, [265] = 4, [87] = 4}
  function w:key(k)
    if self.over or not self.go then if k == 257 then self:new() C.draw(self) end return end
    if k == 80 or k == 32 then self.pause = not self.pause C.draw(self) return end
    if keys[k] then self.want = DIRS[keys[k]] end
  end
  w:new()
  w.go = false
  return w
end}
