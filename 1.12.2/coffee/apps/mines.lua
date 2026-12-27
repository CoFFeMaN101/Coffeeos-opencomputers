local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local LEVELS = {{"Легко", 10, 8, 10, 40}, {"Звичайно", 14, 10, 22, 36}, {"Важко", 22, 13, 56, 34}}
local colors = {0x6FA8F5, 0x6CC58E, 0xF07F78, 0xB692EE, 0xE7A867, 0x67C6D0, 0xF1ECE6, 0xA59D96}
local FILE = "coffee/mines.txt"
local TOP, LOW = 96, 106

return {name = "Сапер", color = 0x9B6FD8, new = function()
  local best, last = {}, 2
  for k, n in (fs.read(fs.home(), FILE) or ""):gmatch("(%w+)=(%d+)") do if k == "level" then last = math.min(3, tonumber(n)) else best[tonumber(k)] = tonumber(n) end end
  local function keep() local t = {"level=" .. last} for i = 1, 3 do if best[i] then t[#t + 1] = i .. "=" .. best[i] end end fs.write(fs.home(), FILE, table.concat(t, "\n")) end
  local COLS, ROWS, MINES, S
  local w = {fixed = true, every = 1}
  local function around(i, f)
    local c, r = (i - 1) % COLS, (i - 1) // COLS
    for y = math.max(0, r - 1), math.min(ROWS - 1, r + 1) do
      for x = math.max(0, c - 1), math.min(COLS - 1, c + 1) do if x ~= c or y ~= r then f(y * COLS + x + 1) end end
    end
  end
  function w:new()
    local l = LEVELS[last]
    COLS, ROWS, MINES, S = l[2], l[3], l[4], l[5]
    self.mine, self.seen, self.flag, self.count, self.over, self.left = nil, {}, {}, {}, nil, COLS * ROWS - MINES
    self.began, self.time, self.asked, self.tip, self.record = nil, 0, 0, nil, nil
    C.resize(self, math.max(500, COLS * S + 28), ROWS * S + TOP + LOW + 12)
  end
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
    self.began = computer.uptime()
  end
  function w:stop() if self.began then self.time = computer.uptime() - self.began self.began = nil end end
  function w:dig(i)
    if self.over or self.flag[i] or self.seen[i] then return end
    if not self.mine then self:lay(i) end
    if self.mine[i] then self.over = "lost" self.seen[i] = true self.bang = i self:stop() C.beep(200, 0.4) return end
    local q = {i}
    self.seen[i] = true
    while #q > 0 do
      local k = table.remove(q)
      self.left = self.left - 1
      if self.count[k] == 0 then around(k, function(n) if not self.seen[n] and not self.flag[n] then self.seen[n] = true q[#q + 1] = n end end) end
    end
    if self.left == 0 then
      self.over = "won"
      self:stop()
      C.beep(1500, 0.2)
      if self.asked == 0 and (not best[last] or self.time < best[last]) then best[last] = math.max(1, math.floor(self.time)) self.record = true keep() end
    end
  end
  -- a number with all its flags: the rest around it is opened at once
  function w:chord(i)
    local n = 0
    around(i, function(k) if self.flag[k] then n = n + 1 end end)
    if self.count[i] == 0 or n ~= self.count[i] then return end
    around(i, function(k) self:dig(k) end)
  end

  -- what can be known from the open numbers alone; the flags of the player may be wrong and don't count
  function w:think()
    local safe, mine, sets = {}, {}, {}
    for i = 1, COLS * ROWS do
      if self.seen[i] and self.count[i] > 0 then
        local s = {n = self.count[i], from = {i}, size = 0, has = {}}
        around(i, function(k) if not self.seen[k] then s.has[k] = true s.size = s.size + 1 end end)
        if s.size > 0 then sets[#sets + 1] = s end
      end
    end
    local function tip(kind, k, s, text) return {kind = kind, at = k, from = s.from, text = text, mines = {}} end
    local wrong, good, bad
    local function cell(i) return "ряд " .. (i - 1) // COLS + 1 .. ", стовпець " .. (i - 1) % COLS + 1 end
    local function found(kind, k, s, text)
      if kind == "safe" then
        if safe[k] then return end
        safe[k] = true
        if self.flag[k] then wrong = wrong or tip("wrong", k, s, "Тут прапорець помилковий: " .. text) else good = good or tip("safe", k, s, text) end
      elseif not mine[k] then mine[k] = true if not self.flag[k] then bad = bad or tip("mine", k, s, text) end end
    end
    for _ = 1, 12 do
      local more
      for _, s in ipairs(sets) do
        -- away with what is known already
        for k in pairs(s.has) do if safe[k] then s.has[k] = nil s.size = s.size - 1 more = true elseif mine[k] then s.has[k] = nil s.size = s.size - 1 s.n = s.n - 1 s.known = (s.known or 0) + 1 more = true end end
        if s.size > 0 and (s.n == 0 or s.n == s.size) and not s.done then
          s.done = true
          more = true
          local all = #s.from == 1 and self.count[s.from[1]]
          for k in pairs(s.has) do
            if s.n == 0 then found("safe", k, s, all and "біля цифри " .. all .. " усі її міни вже відомі, решта клітинок безпечна." or s.why)
            else found("mine", k, s, all and (s.known and "біля цифри " .. all .. " бракує мін: " .. s.n .. ", і закритих клітинок лишилось стільки ж." or "біля цифри " .. all .. " закритих клітинок рівно стільки ж. Усі вони міни.") or s.why) end
          end
        end
      end
      if good or wrong then break end
      -- one number that sees everything that another one sees, and more
      for a = 1, #sets do
        local p = sets[a]
        if p.size > 0 and #p.from == 1 then
          local pc, pr = (p.from[1] - 1) % COLS, (p.from[1] - 1) // COLS
          for b = 1, #sets do
            local q = sets[b]
            if a ~= b and #q.from == 1 and q.size > p.size and math.abs((q.from[1] - 1) % COLS - pc) <= 2 and math.abs((q.from[1] - 1) // COLS - pr) <= 2 then
              local inside = true
              for k in pairs(p.has) do if not q.has[k] then inside = false break end end
              local n, size = q.n - p.n, q.size - p.size
              if inside and (n == 0 or n == size) then
                for k in pairs(q.has) do
                  if not p.has[k] then
                    local two = {from = {p.from[1], q.from[1]}}
                    local x, y_ = self.count[p.from[1]], self.count[q.from[1]]
                    found(n == 0 and "safe" or "mine", k, two, n == 0 and "цифри " .. x .. " і " .. y_ .. " ділять ту саму міну, тож зайва клітинка безпечна." or "цифрі " .. y_ .. " бракує більше мін, ніж є спільних із цифрою " .. x .. ". Вони в зайвих клітинках.")
                    more = true
                  end
                end
              end
            end
          end
        end
      end
      if good or wrong or not more then break end
    end
    local t = wrong or good or bad
    if t then for _, i in ipairs(t.from) do around(i, function(k) if mine[k] and k ~= t.at then t.mines[k] = true end end) end return t end
    -- nothing is certain: where the risk is least
    local least, where, hidden, flags = 2, nil, 0, 0
    for k in pairs(mine) do flags = flags + 1 end
    for i = 1, COLS * ROWS do if not self.seen[i] then hidden = hidden + 1 end end
    local risk = {}
    for _, s in ipairs(sets) do if s.size > 0 then for k in pairs(s.has) do risk[k] = math.max(risk[k] or 0, s.n / s.size) end end end
    local rest = (MINES - flags) / math.max(1, hidden - flags)
    for i = 1, COLS * ROWS do if not self.seen[i] and not mine[i] then local r = risk[i] or rest if r < least then least, where = r, i end end end
    if where then return {kind = "guess", at = where, from = {}, text = string.format("Напевно тут не скажеш, треба вгадувати. Найменший ризик ось тут: приблизно %d%%.", math.floor(least * 100 + 0.5))} end
  end
  function w:hint()
    if self.over then return end
    if not self.mine then self.tip = {kind = "guess", at = ROWS // 2 * COLS + COLS // 2, from = {}, text = "Починай будь-де: перший клік завжди безпечний."} return end
    self.asked = self.asked + 1
    self.tip = self:think()
    if self.tip then local t = self.tip.text self.tip.text = ({safe = "Відкривай: ", mine = "Тут міна: ", wrong = "", guess = ""})[self.tip.kind] .. t end
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    local flags = 0
    for _ in pairs(self.flag) do flags = flags + 1 end
    v.text(x + 18, y + 17, self.over == "lost" and "Бабах!" or self.over == "won" and (self.record and "Рекорд!" or "Перемога!") or "Мін: " .. MINES - flags, self.over == "lost" and theme.red or self.over and theme.green or theme.text, 18, "bold")
    local t = self.began and computer.uptime() - self.began or self.time
    v.text(x + 132, y + 18, string.format("%d:%02d", t // 60, t // 1 % 60) .. (best[last] and string.format("   рекорд %d:%02d", best[last] // 60, best[last] % 60) or ""), theme.dim, 16)
    C.press(self, x + width - 108, y + 10, 94, 34, "Заново", function() self:new() C.draw(self) end)
    C.press(self, x + width - 216, y + 10, 100, 34, "Підказка", function() self:hint() C.draw(self) end, theme.title, theme.text)
    for i, l in ipairs(LEVELS) do
      local on = i == last
      C.press(self, x + 14 + (i - 1) * 104, y + 54, 98, 30, l[1], function() if i ~= last or self.mine then last = i keep() self:new() C.draw(self) end end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    self.ox, self.oy = x + (width - COLS * S) // 2, y + TOP
    local tip = self.tip
    local from = {}
    if tip then for _, k in ipairs(tip.from) do from[k] = true end end
    for i = 1, COLS * ROWS do
      local cx, cy = self.ox + (i - 1) % COLS * S, self.oy + (i - 1) // COLS * S
      local mine = self.over and self.mine and self.mine[i]
      v.fill(cx + 1, cy + 1, S - 2, S - 2, self.seen[i] and (mine and theme.red or theme.field) or theme.line, 1, 5)
      if self.flag[i] then
        local k = S / 36
        v.line(cx + 13 * k, cy + 8 * k, cx + 13 * k, cy + 28 * k, theme.text, 2)
        v.polygon(self.over and not mine and theme.dim or theme.red, 1, cx + 14 * k, cy + 8 * k, cx + 27 * k, cy + 13 * k, cx + 14 * k, cy + 19 * k)
      elseif mine then v.circle(cx + S / 2, cy + S / 2, 8, 0x101014)
      elseif self.seen[i] and self.count[i] > 0 then C.middle(cx, cy, S, S, tostring(self.count[i]), colors[self.count[i]], 18, "bold") end
      if tip and tip.mines and tip.mines[i] and not self.flag[i] then v.outline(cx + 3, cy + 3, S - 6, S - 6, theme.red, 1, 5) end
      if from[i] then v.outline(cx + 1, cy + 1, S - 2, S - 2, theme.accent2, 2, 5) end
      if tip and tip.at == i then v.outline(cx + 1, cy + 1, S - 2, S - 2, tip.kind == "mine" and theme.red or tip.kind == "guess" and theme.accent2 or theme.green, 3, 5) end
    end
    local by = self.oy + ROWS * S + 8
    if tip then
      local words, line, n = {}, "", 0
      for q in tip.text:gmatch("%S+") do
        if v.textWidth(line .. " " .. q, 14) > width - 36 then v.text(x + 18, by + n * 19, line, theme.text, 14) line, n = q, n + 1 else line = line == "" and q or line .. " " .. q end
      end
      v.text(x + 18, by + n * 19, line, theme.text, 14)
    else
      v.text(x + 18, by, "Права кнопка: прапорець. Клік по цифрі, біля якої всі прапорці", theme.dim, 14)
      v.text(x + 18, by + 19, "вже стоять, відкриває решту. З підказкою рекорд не рахується", theme.dim, 14)
    end
  end
  function w:down(x, y, b)
    local c, r = (x - self.ox) // S, (y - self.oy) // S
    if c < 0 or r < 0 or c >= COLS or r >= ROWS then return end
    local i = r * COLS + c + 1
    self.tip = nil
    if b == 1 then if not self.seen[i] and not self.over then self.flag[i] = not self.flag[i] or nil end
    elseif self.seen[i] and not self.over then self:chord(i) else self:dig(i) end
    C.draw(self)
  end
  w:new()
  return w
end}
