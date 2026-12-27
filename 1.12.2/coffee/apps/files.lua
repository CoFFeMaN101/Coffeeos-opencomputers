local C = ...
local v, theme, fs, invoke = C.v, C.theme, C.fs, component.invoke
local kinds = {txt = "text", md = "text", cfg = "text", log = "text", lua = "lua", paint = "picture", jpg = "picture", jpeg = "picture"}
local clip -- what was copied: {disk, path, name}

local function size(n)
  if n < 1024 then return n .. " Б" elseif n < 1048576 then return string.format("%.1f КБ", n / 1024) end
  return string.format("%.1f МБ", n / 1048576)
end

return {name = "Файли", color = 0xD9A441, new = function(where)
  local w = {w = 860, h = 560, least = {740, 380}, path = "", top = 0, items = {}}
  local SIDE, ROW = 220, 34

  function w:load(keep)
    self.disks = fs.disks()
    local found
    for _, d in ipairs(self.disks) do if d.address == self.disk then found = d end end
    if not found then
      found = self.disks[1]
      self.disk, self.path = found and found.address, ""
    end
    self.readOnly = not found or found.readOnly
    self.items = {}
    if self.bin then self.readOnly, self.items = true, fs.bin.list() for _, q in ipairs(self.items) do q.size = not q.dir and invoke(fs.home(), "size", "coffee/bin/" .. q.id) or 0 end
    elseif found then
      for _, n in ipairs(invoke(self.disk, "list", self.path == "" and "/" or self.path) or {}) do
        local dir = n:sub(-1) == "/"
        n = n:gsub("/$", "")
        self.items[#self.items + 1] = {name = n, dir = dir, size = dir and 0 or invoke(self.disk, "size", self:full(n)) or 0}
      end
      table.sort(self.items, function(a, b) if a.dir ~= b.dir then return a.dir end return a.name < b.name end)
    end
    if not keep then self.top, self.pick = 0, nil end
    if self.pick and self.pick > #self.items then self.pick = nil end
  end
  function w:full(n) return self.path == "" and n or self.path .. "/" .. n end
  function w:show(keep) self:load(keep) C.draw(self) end
  function w:item() return self.pick and self.items[self.pick] end

  function w:enter(i)
    local f = self.items[i]
    if self.bin then return end
    if f.dir then self.path = self:full(f.name) self:show()
    else C.openFile(self:full(f.name), self.disk) end
  end

  local function check(ok, why) if not ok then C.message("Не вийшло", why or "Диск не дозволив") end w:show(true) end
  local function name(title, old, done)
    C.ask {title = title, text = "Назва:", input = old, done = function(t)
      t = t:gsub("[/\\:*?\"<>|]", ""):gsub("^%s+", ""):gsub("%s+$", "")
      if t == "" or t == old then return end
      if invoke(w.disk, "exists", w:full(t)) then C.message("Не вийшло", "«" .. t .. "» вже існує") return end
      done(t)
    end}
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y, SIDE, height - 12, theme.panel)
    v.text(x + 18, y + 12, "Диски", theme.dim, 14, "bold")
    for i, d in ipairs(self.disks) do
      local ry = y + 38 + (i - 1) * 62
      if d.address == self.disk and not self.bin then v.fill(x + 8, ry, SIDE - 16, 56, theme.accent, 0.35, 9) end
      C.icon(d.readOnly and "floppy" or "disk", x + 14, ry + 5, 22)
      v.clip(x + 16, ry, SIDE - 30, 56)
      v.text(x + 42, ry + 6, d.name, theme.text, 16)
      v.clip(x, y, width, height)
      if d.readOnly then v.text(x + 18, ry + 30, "лише читання", theme.dim, 13)
      else
        local total, used = invoke(d.address, "spaceTotal"), invoke(d.address, "spaceUsed")
        local part = total > 0 and total < math.huge and used / total or 0
        v.fill(x + 18, ry + 36, SIDE - 40, 8, theme.field, 1, 4)
        if part > 0.03 then v.fill(x + 18, ry + 36, (SIDE - 40) * math.min(1, part), 8, part > 0.9 and theme.red or theme.accent2, 1, 4) end
      end
      C.hit(self, x + 8, ry, SIDE - 16, 56, function() self.disk, self.path, self.bin = d.address, "", nil self:show() end)
    end
    if fs.home() then
      local ry, n = y + 46 + #self.disks * 62, #fs.bin.list()
      if self.bin then v.fill(x + 8, ry, SIDE - 16, 40, theme.accent, 0.35, 9) end
      v.polygon(n > 0 and theme.accent2 or theme.dim, 1, x + 17, ry + 15, x + 33, ry + 15, x + 31, ry + 31, x + 19, ry + 31)
      v.fill(x + 15, ry + 10, 20, 3, n > 0 and theme.accent2 or theme.dim, 1, 1)
      v.text(x + 44, ry + 11, "Кошик" .. (n > 0 and " (" .. n .. ")" or ""), theme.text, 16)
      C.hit(self, x + 8, ry, SIDE - 16, 40, function() self.bin = true self:show() end)
    end
    if not self.disk then v.text(x + SIDE + 24, y + 24, "Немає жодного диска", theme.dim, 17) return end

    local X, R = x + SIDE + 14, x + width - 14
    C.press(self, X, y + 10, 38, 32, "↑", function()
      if self.bin then self.bin = nil self:show() return end
      if self.path ~= "" then self.path = self.path:match("^(.*)/[^/]*$") or "" self:show() end
    end, theme.title, self.path == "" and theme.dim or theme.text)
    v.clip(X + 48, y, R - X - 48, 50)
    v.text(X + 50, y + 16, self.bin and "Кошик: 40 останніх видалених" or "/" .. self.path, theme.text, 16)
    v.clip(x, y, width, height)

    -- buttons at the bottom
    local by, f = y + height - 54, self:item()
    local bx = X
    local function tool(text, on, act, color)
      local tw = math.ceil(v.textWidth(text, 15, "bold")) + 22
      v.fill(bx, by, tw, 34, color or theme.title, on and 1 or 0.4, 9)
      C.middle(bx, by, tw, 34, text, on and theme.text or theme.dim, 15, "bold")
      if on then C.hit(self, bx, by, tw, 34, act) end
      bx = bx + tw + 8
    end
    local can = not self.readOnly
    local function newFile() name("Новий файл", "", function(t)
      if not t:find("%.") then t = t .. ".txt" end
      check(fs.write(self.disk, self:full(t), ""))
    end) end
    local function newDir() name("Нова папка", "", function(t) check(invoke(self.disk, "makeDirectory", self:full(t))) end) end
    local function copy() clip = {self.disk, self:full(f.name), f.name} C.draw(self) end
    local function paste()
      if clip[1] == self.disk and (self:full("") .. "/"):find(clip[2] .. "/", 1, true) == 1 then C.message("Не вийшло", "Папку не можна вставити саму в себе") return end
      local n, k = clip[3], 1
      while invoke(self.disk, "exists", self:full(n)) do
        k = k + 1
        local a, b = clip[3]:match("^(.+)(%.[^.]*)$")
        n = (a or clip[3]) .. " " .. k .. (b or "")
      end
      check(fs.copy(clip[1], clip[2], self.disk, self:full(n)))
    end
    local function rename() name("Перейменувати", f.name, function(t) check(invoke(self.disk, "rename", self:full(f.name), self:full(t))) end) end
    local function remove()
      C.ask {title = "Видалити", text = "Видалити «" .. f.name .. "»" .. (f.dir and " з усім вмістом" or "") .. "? " .. (self.disk == fs.home() and "Лежатиме в кошику, звідти можна повернути." or "На цьому диску кошика немає, повернути не вийде."), ok = "Видалити", danger = true,
        done = function() if self.disk == fs.home() then check(fs.bin.put(self:full(f.name))) else check(invoke(self.disk, "remove", self:full(f.name))) end end}
    end
    local function back() local ok, to = fs.bin.back(f) check(ok, to) if ok then C.notify("Повернуто", "/" .. to, "files") end end
    local function gone() C.ask {title = "Видалити назавжди", text = "«" .. f.name .. "» зникне остаточно.", ok = "Видалити", danger = true, done = function() fs.bin.clear(f) self:show() end} end
    if self.bin then
      tool("Повернути", f, back, f and theme.accent)
      tool("Видалити назавжди", f, gone, f and theme.red)
      tool("Очистити кошик", #self.items > 0, function() C.ask {title = "Очистити кошик", text = "Усе в кошику зникне назавжди.", ok = "Очистити", danger = true, done = function() fs.bin.clear() self:show() end} end)
    else
    tool("+ Файл", can, newFile)
    tool("+ Папка", can, newDir)
    tool("Копіювати", f, copy)
    tool("Вставити", can and clip, paste)
    tool("Назва", can and f, rename)
    tool("Видалити", can and f, remove, f and can and theme.red)
    end
    -- what the right button offers; made anew with every picture, so it knows the chosen file
    function self:offer(mx, my)
      local sx, sy = C.at(self, mx, my)
      local i = self.pick
      if self.bin then if f then C.popup(sx, sy, {{"Повернути", back}, {"Видалити назавжди", gone, red = true}}) end return end
      local home = f and self.disk == fs.home() and (f.name:find("%.paint$") or f.name:find("%.jpe?g$"))
      C.popup(sx, sy, home and {
        {"Відкрити", function() self:enter(i) end}, {"Друкувати", C.canPrint(f.name) and function() C.printFile(self:full(f.name)) end or nil}, {"На аркуш у «Редакторі»", C.canPrint(f.name) and function() C.layOut(self:full(f.name)) end or nil}, {"Зробити шпалерами", function() C.settings.wallpaper = self:full(f.name) C.saveSettings() C.refresh() end}, {"Перейменувати", rename}, {"На робочий стіл", function() C.toDesk("file", self:full(f.name)) end}, false, {"Видалити", remove, red = true},
      } or f and {
        {"Відкрити", function() self:enter(i) end}, {"Друкувати", not f.dir and self.disk == fs.home() and C.canPrint(f.name) and function() C.printFile(self:full(f.name)) end or nil}, {"Копіювати", copy}, {"Перейменувати", can and rename or nil}, {"На робочий стіл", not f.dir and self.disk == fs.home() and function() C.toDesk("file", self:full(f.name)) end or nil}, false, {"Видалити", can and remove or nil, red = can},
      } or {{"Новий файл", can and newFile or nil}, {"Нова папка", can and newDir or nil}, {"Вставити", can and clip and paste or nil}, false, {"Оновити", function() self:show() end}})
    end

    -- the list
    local ly, lh = y + 52, height - 116
    v.fill(X, ly, R - X, lh, theme.field, 1, 10)
    C.hit(self, X, ly, R - X, lh, function(b, mx, my) self.pick = nil C.draw(self) if b == 1 then self:offer(mx, my) end end)
    self.rows = math.max(1, (lh - 12) // ROW)
    self.top = math.max(0, math.min(self.top, #self.items - self.rows))
    if #self.items == 0 then C.middle(X, ly, R - X, lh, "Порожньо", theme.dim, 16) end
    for r = 1, math.min(self.rows, #self.items - self.top) do
      local i = r + self.top
      local e, ry = self.items[i], ly + 6 + (r - 1) * ROW
      if i == self.pick then v.fill(X + 6, ry, R - X - 12, ROW, theme.accent, 0.4, 7) end
      C.icon(e.dir and "dir" or kinds[e.name:match("%.([^.]+)$") or ""] or "file", X + 14, ry + 4, 26)
      v.clip(X + 46, ry, R - X - 150, ROW)
      v.text(X + 48, ry + 7, e.name, theme.text, 16)
      v.clip(x, y, width, height)
      if not e.dir then local t = size(e.size) v.text(R - 18 - v.textWidth(t, 14), ry + 9, t, theme.dim, 14) end
      C.hit(self, X + 6, ry, R - X - 12, ROW, function(b, mx, my)
        if b == 1 then self.pick = i C.draw(self) self:offer(mx, my) return end
        local now = computer.uptime()
        if self.pick == i and now - (self.last or 0) < 0.7 then self.last = 0 self:enter(i) return end
        self.pick, self.last = i, now
        C.draw(self)
      end)
    end
    if #self.items > self.rows then
      local k = lh - 12
      v.fill(R - 6, ly + 6 + k * self.top / #self.items, 4, k * self.rows / #self.items, theme.line, 1, 2)
    end
  end
  function w:scroll(d) self.top = self.top - d * 3 C.draw(self) end
  function w:key(k)
    if k == 264 or k == 265 then
      if #self.items == 0 then return end
      self.pick = math.max(1, math.min(#self.items, (self.pick or 0) + (k == 264 and 1 or -1)))
      if self.pick <= self.top then self.top = self.pick - 1 elseif self.pick > self.top + self.rows then self.top = self.pick - self.rows end
      C.draw(self)
    elseif k == 257 and self.pick then self:enter(self.pick)
    elseif k == 259 and not self.bin and self.path ~= "" then self.path = self.path:match("^(.*)/[^/]*$") or "" self:show() end
  end
  function w:receive(p) if type(p) == "string" then self.bin = nil self.disk, self.path = fs.home(), p self:show() end end
  if type(where) == "string" then w.disk, w.path = fs.home(), where end
  w:load()
  return w
end}
