local C = ...
local v, theme, fs, invoke = C.v, C.theme, C.fs, component.invoke
local SIZE, LINE = 16, 21

return {name = "Термінал", color = 0x3A3F4A, many = true, new = function()
  local w = {w = 780, h = 480, out = {}, line = C.field {}, past = {}, top = 0}
  local disk, path = fs.home() or computer.getBootAddress(), ""
  local cmd = {}

  local function say(t, color)
    for l in (tostring(t):gsub("\t", "  ") .. "\n"):gmatch("(.-)\n") do
      repeat
        w.out[#w.out + 1] = {unicode.sub(l, 1, w.cols or 76), color}
        l = unicode.len(l) > (w.cols or 76) and unicode.sub(l, (w.cols or 76) + 1) or ""
      until l == ""
    end
    while #w.out > 400 do table.remove(w.out, 1) end
    w.top = 0
  end
  local function full(p)
    if not p or p == "" then return path end
    local t = {}
    for q in ((p:sub(1, 1) == "/" and "" or path .. "/") .. p):gmatch("[^/]+") do
      if q == ".." then t[#t] = nil elseif q ~= "." then t[#t + 1] = q end
    end
    return table.concat(t, "/")
  end
  local function good(ok, why) if not ok then say(why or "Не вийшло", theme.red) end end
  local function run(f, why, ...)
    if not f then say(why, theme.red) return end
    local r = table.pack(pcall(f, ...))
    if not r[1] then say(r[2], theme.red) return end
    local t = {}
    for i = 2, r.n do t[#t + 1] = tostring(r[i]) end
    if #t > 0 then say(table.concat(t, "  "), theme.accent2) end
  end
  local env = setmetatable({print = function(...)
    local t = table.pack(...)
    for i = 1, t.n do t[i] = tostring(t[i]) end
    say(table.concat(t, "  "))
  end, coffee = C}, {__index = _G})

  cmd.help = {"цей список", function()
    local l = {}
    for n, c in pairs(cmd) do l[#l + 1] = n end
    table.sort(l)
    for _, n in ipairs(l) do say(n .. (" "):rep(9 - #n) .. cmd[n][1]) end
    say("Усе інше виконується як Lua: 2+2, component.list()", theme.dim)
  end}
  cmd.ls = {"що в папці", function(p)
    p = full(p)
    if not invoke(disk, "isDirectory", p == "" and "/" or p) then say("Нема такої папки", theme.red) return end
    local l = invoke(disk, "list", p == "" and "/" or p) or {}
    table.sort(l)
    for _, n in ipairs(l) do say(n, n:sub(-1) == "/" and theme.accent2) end
    if #l == 0 then say("порожньо", theme.dim) end
  end}
  cmd.cd = {"перейти в папку", function(p)
    p = full(p or "/")
    if invoke(disk, "isDirectory", p == "" and "/" or p) then path = p else say("Нема такої папки", theme.red) end
  end}
  cmd.disk = {"диски; disk 2 — перейти на другий", function(n)
    local l = fs.disks()
    local d = l[tonumber(n)]
    if d then disk, path = d.address, "" return end
    for i, k in ipairs(l) do say(i .. "  " .. k.name .. (k.readOnly and "  (лише читання)" or ""), k.address == disk and theme.accent2) end
  end}
  cmd.cat = {"показати файл", function(p) local t, why = fs.read(disk, full(p)) if t then say(t) else say(why, theme.red) end end}
  cmd.edit = {"відкрити в Нотатках", function(p) if p then C.open("notes", {disk = disk, path = full(p)}) end end}
  cmd.mkdir = {"нова папка", function(p) if p then good(invoke(disk, "makeDirectory", full(p))) end end}
  cmd.rm = {"видалити назавжди", function(p) if p and full(p) ~= "" then good(invoke(disk, "remove", full(p))) end end}
  cmd.mv = {"перейменувати: mv a b", function(a, b) if a and b then good(invoke(disk, "rename", full(a), full(b))) end end}
  cmd.cp = {"копія: cp a b", function(a, b) if a and b then good(fs.copy(disk, full(a), disk, full(b))) end end}
  cmd.run = {"запустити файл Lua", function(p, ...)
    local t, why = fs.read(disk, full(p or ""))
    if not t then say(why, theme.red) return end
    local f, e = load(t, "=" .. p, "t", env)
    run(f, e, ...)
  end}
  cmd.free = {"пам'ять", function() say(string.format("%d КБ вільно з %d", computer.freeMemory() // 1024, computer.totalMemory() // 1024)) end}
  cmd.parts = {"що під'єднано", function() for a, t in component.list() do say(a:sub(1, 8) .. "  " .. t) end end}
  cmd.clear = {"очистити", function() w.out = {} end}
  cmd.reboot = {"перезапуск", function() C.restart() end}
  cmd.exit = {"закрити вікно", function() C.close(w) end}

  local function prompt() return "/" .. path .. " > " end
  local function enter()
    local l = w.line.text
    say(prompt() .. l, theme.dim)
    w.line:set("")
    if l:find("%S") then
      w.past[#w.past + 1] = l
      w.at = #w.past + 1
      local a = {}
      for p in l:gmatch("%S+") do a[#a + 1] = p end
      local c = cmd[a[1]]
      if c then run(function() c[2](table.unpack(a, 2)) end)
      else
        local f, e = load("return " .. l, "=lua", "t", env)
        if not f then f, e = load(l, "=lua", "t", env) end
        run(f, e)
      end
    end
    C.draw(w)
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, 0x0E1014)
    self.cw = self.cw or v.textWidth("mmmmmmmmmm", SIZE, "mono") / 10
    self.cols = math.max(20, math.floor((width - 32) / self.cw))
    local rows = (height - 34) // LINE
    self.top = math.max(0, math.min(self.top, #self.out - rows + 1))
    local last = #self.out - self.top
    local first = math.max(1, last - rows + 2)
    for i = first, last do
      local o = self.out[i]
      if o[1] ~= "" then v.text(x + 16, y + 10 + (i - first) * LINE, o[1], o[2] or theme.text, SIZE, "mono") end
    end
    if self.top == 0 then
      local ry, p = y + 10 + (last - first + 1) * LINE, prompt()
      v.text(x + 16, ry, p, 0x7CF29A, SIZE, "mono")
      local px = x + 16 + unicode.len(p) * self.cw
      self.line:paint(self, px, ry, x + width - 16 - px, SIZE, nil, "mono")
    end
  end
  function w:char(c) self.line:char(c) self.top = 0 C.draw(self) end
  function w:paste(t) self:char((t:gsub("%s*\n%s*", " "))) end
  function w:key(k, mods)
    if k == 257 or k == 335 then enter() return
    elseif self.line:key(k, mods) then self.top = 0
    elseif (k == 265 or k == 264) and #self.past > 0 then
      self.at = math.max(1, math.min(#self.past + 1, (self.at or #self.past + 1) + (k == 264 and 1 or -1)))
      self.line:set(self.past[self.at] or "")
    else return end
    C.draw(self)
  end
  function w:scroll(d) self.top = self.top + d * 3 C.draw(self) end
  say("CoffeeOS " .. C.version .. ". Напиши help, щоб побачити команди", theme.accent2)
  return w
end}
