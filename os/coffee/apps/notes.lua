local C = ...
local v, theme, fs = C.v, C.theme, C.fs
local SIZE, LINE = 17, 23

return {name = "Нотатки", color = 0xC8803C, many = false, new = function(file)
  local w = {w = 720, h = 520, least = {520, 260}, lines = {""}, row = 1, col = 0, top = 0, status = ""}

  function w:receive(f)
    if self.changed then
      C.ask {title = "Незбережений текст", text = "У «" .. self:name() .. "» є незбережені зміни. Відкрити інший файл без збереження?", ok = "Відкрити", danger = true, done = function() self:load(f) C.draw(self) end}
      return true
    end
    self:load(f)
    C.draw(self)
    return true
  end
  function w:name() return self.path:match("[^/]*$") end
  function w:load(f)
    self.disk, self.path = f.disk, f.path
    local text = (fs.read(f.disk, f.path) or ""):gsub("\r", ""):gsub("\t", "  ")
    self.lines = {}
    for l in (text .. "\n"):gmatch("(.-)\n") do self.lines[#self.lines + 1] = l end
    self.row, self.col, self.top, self.changed, self.status, self.cache = 1, 0, 0, false, "", {}
    C.title(self, self:name() .. " — Нотатки")
  end
  function w:save()
    if not self.disk then self.disk = fs.home() end
    local ok, why = fs.write(self.disk, self.path, table.concat(self.lines, "\n"))
    self.status = ok and "Збережено" or why
    if ok then self.changed = false end
    C.draw(self)
  end

  -- where a line is broken to fit: positions of the first letter of every piece
  function w:breaks(l)
    local b = self.cache[l]
    if b then return b end
    b = {0}
    local n, from = unicode.len(l), 0
    while n - from > self.cols do
      local piece = unicode.sub(l, from + 1, from + self.cols)
      local head = piece:match("^(.*%s)%S*$")
      from = from + (head and unicode.len(head) > self.cols // 3 and unicode.len(head) or self.cols)
      b[#b + 1] = from
    end
    self.cache[l] = b
    return b
  end
  -- the row on the screen where the cursor is, counted from the top of the text
  function w:spot()
    local r = 0
    for i = 1, self.row - 1 do r = r + #self:breaks(self.lines[i]) end
    local b, k = self:breaks(self.lines[self.row]), 1
    while b[k + 1] and self.col >= b[k + 1] do k = k + 1 end
    return r + k - 1, self.col - b[k]
  end
  function w:total() local r = 0 for i = 1, #self.lines do r = r + #self:breaks(self.lines[i]) end return r end
  function w:go(r, c)
    for i, l in ipairs(self.lines) do
      local b = self:breaks(l)
      if r < #b then
        self.row = i
        self.col = math.min(b[r + 1] + c, b[r + 2] and b[r + 2] - 1 or unicode.len(l))
        return
      end
      r = r - #b
    end
    self.row = #self.lines
    self.col = unicode.len(self.lines[self.row])
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    C.press(self, x + width - 134, y + 9, 120, 34, "Зберегти", function() self:save() end)
    C.press(self, x + 14, y + 9, 100, 34, "Новий", function()
      local d = fs.home()
      C.ask {title = "Новий файл", text = "Назва:", input = "", done = function(t)
        t = t:gsub("[/\\:*?\"<>|]", "")
        if t == "" then return end
        if not t:find("%.") then t = t .. ".txt" end
        self:receive {disk = d, path = "notes/" .. t}
      end}
    end, theme.title)
    C.press(self, x + 122, y + 9, 100, 34, "Файли", function() C.open("files") end, theme.title)
    C.press(self, x + 230, y + 9, 90, 34, "Друк", function() C.open("printer", {title = self:name():gsub("%.%w+$", ""), text = table.concat(self.lines, "\n")}) end, theme.title)
    v.text(x + 334, y + 17, self.changed and "● Змінено" or self.status, self.changed and theme.accent2 or theme.dim, 15)

    local fx, fy, fw, fh = x + 14, y + 52, width - 28, height - 66
    self.cw = self.cw or v.textWidth("mmmmmmmmmm", SIZE, "mono") / 10
    local cols = math.floor((fw - 36) / self.cw)
    if cols ~= self.cols then self.cols, self.cache = cols, {} end
    self.rows = math.floor((fh - 16) / LINE)
    v.fill(fx, fy, fw, fh, theme.field, 1, 10)
    self.fx, self.fy = fx + 14, fy + 8
    local cr, cc = self:spot()
    if self.follow then
      if cr < self.top then self.top = cr elseif cr >= self.top + self.rows then self.top = cr - self.rows + 1 end
      self.follow = false
    end
    local all = self:total()
    self.top = math.max(0, math.min(self.top, all - self.rows))
    local r = 0
    for _, l in ipairs(self.lines) do
      local b = self:breaks(l)
      if r + #b > self.top then
        for k = 1, #b do
          local s = r + k - 1 - self.top
          if s >= 0 and s < self.rows then
            local t = unicode.sub(l, b[k] + 1, b[k + 1] or -1)
            if t ~= "" and b[k] < unicode.len(l) then v.text(self.fx, self.fy + s * LINE, t, theme.text, SIZE, "mono") end
          end
        end
      end
      r = r + #b
      if r >= self.top + self.rows then break end
    end
    local s = cr - self.top
    if s >= 0 and s < self.rows then v.fill(self.fx + cc * self.cw, self.fy + s * LINE, 2, 21, theme.accent2) end
    if all > self.rows then
      local k = fh - 16
      v.fill(fx + fw - 9, fy + 8 + k * self.top / all, 4, math.max(12, k * self.rows / all), theme.line, 1, 2)
    end
    C.hit(self, fx, fy, fw, fh, function(_, mx, my)
      self:go(self.top + math.max(0, math.floor((my - self.fy) / LINE)), math.max(0, math.floor((mx - self.fx) / self.cw + 0.5)))
      C.draw(self)
    end)
  end

  local function edited() w.changed, w.follow = true, true C.draw(w) end
  function w:insert(t)
    local l = self.lines[self.row]
    local a, b = unicode.sub(l, 1, self.col), unicode.sub(l, self.col + 1)
    if self.col == 0 then a = "" end
    local new = {}
    for p in (t .. "\n"):gmatch("(.-)\n") do new[#new + 1] = p end
    self.col = unicode.len(new[#new]) + (#new == 1 and self.col or 0)
    new[1] = a .. new[1]
    new[#new] = new[#new] .. b
    self.lines[self.row] = new[1]
    for i = 2, #new do table.insert(self.lines, self.row + i - 1, new[i]) end
    self.row = self.row + #new - 1
    edited()
  end
  function w:char(c) self:insert(c) end
  function w:paste(t) self:insert((t:gsub("\t", "  "))) end
  function w:key(k, mods)
    local l = self.lines[self.row]
    local n = unicode.len(l)
    if mods and mods // 2 % 2 == 1 then if k == 83 then self:save() end return end
    if k == 257 or k == 335 then self:insert("\n") return
    elseif k == 258 then self:insert("  ") return
    elseif k == 259 then
      if self.col > 0 then
        self.lines[self.row] = (self.col > 1 and unicode.sub(l, 1, self.col - 1) or "") .. unicode.sub(l, self.col + 1)
        self.col = self.col - 1
      elseif self.row > 1 then
        self.col = unicode.len(self.lines[self.row - 1])
        self.lines[self.row - 1] = self.lines[self.row - 1] .. l
        table.remove(self.lines, self.row)
        self.row = self.row - 1
      else return end
      edited() return
    elseif k == 261 then
      if self.col < n then self.lines[self.row] = (self.col > 0 and unicode.sub(l, 1, self.col) or "") .. unicode.sub(l, self.col + 2)
      elseif self.row < #self.lines then self.lines[self.row] = l .. table.remove(self.lines, self.row + 1)
      else return end
      edited() return
    elseif k == 263 then if self.col > 0 then self.col = self.col - 1 elseif self.row > 1 then self.row = self.row - 1 self.col = unicode.len(self.lines[self.row]) end
    elseif k == 262 then if self.col < n then self.col = self.col + 1 elseif self.row < #self.lines then self.row, self.col = self.row + 1, 0 end
    elseif k == 268 then self.col = 0
    elseif k == 269 then self.col = n
    elseif k >= 264 and k <= 267 then
      local r, c = self:spot()
      self:go(math.max(0, r + ({[264] = 1, [265] = -1, [266] = -self.rows, [267] = self.rows})[k]), c)
    else return end
    self.follow = true
    C.draw(self)
  end
  function w:scroll(d) self.top = self.top - d * 3 C.draw(self) end

  w:load(file or {disk = fs.home(), path = "coffee/notes.txt"})
  return w
end}
