local C = ...
local v, theme, component = C.v, C.theme, component

-- a geolyzer feels how hard the blocks around it are: 48 by 48, from 24 under it to 7 over it
local N, LOW, H = 48, -24, 32
local COLORS = {[0] = 0x11151C, 0x8A6B4A, 0x59606E, 0xFFC94D, 0xC65BF0, 0x3E8BFF}
local NAMES = {[0] = "Печери й повітря", "Земля, пісок", "Камінь", "Руди та інше тверде", "Дуже тверде", "Вода, лава, обсидіан"}
local ORDER = {3, 4, 5, 2, 1, 0}

local function kind(n)
  if n > 60 then return 5 elseif n > 7 then return 4 elseif n > 2.45 then return 3 elseif n > 1.05 then return 2 elseif n > 0.25 then return 1 end
  return 0
end

return {name = "Геоаналізатор", color = 0x8069C9, new = function()
  local w = {w = 860, h = 620, least = {760, 600}, level = 8, layers = {}, count = {}, todo = {}, pass = tonumber(C.settings.geo) or 3}
  w.every = 0.05
  local function geo() return component.list("geolyzer", true)() end

  -- a layer is scanned in 36 pieces, and a few times over: far away it guesses
  local function start(l)
    w.todo, w.done, w.total = l, 0, #l
    for _, y in ipairs(l) do w.layers[y], w.count[y] = nil, nil end
    w.sum, w.step = nil, 0
    C.draw(w)
  end
  function w:tick()
    local y, g = self.todo[1], geo()
    if not y then return end
    if not g then self.todo = {} C.draw(self) return end
    if not self.sum then self.sum = {} for i = 1, N * N do self.sum[i] = 0 end self.step = 0 end
    for _ = 1, 8 do
      local p = self.step % 36
      local px, pz = p % 6 * 8, p // 6 * 8
      local ok, t = pcall(component.invoke, g, "scan", px - 24, pz - 24, LOW + y, 8, 8, 1)
      if not ok or type(t) ~= "table" then self.todo = {} C.message("Геоаналізатор", type(t) == "string" and t or "Мало енергії") return end
      for i = 0, 63 do local q = (pz + i // 8) * N + px + i % 8 + 1 self.sum[q] = self.sum[q] + (t[i + 1] or 0) end
      self.step = self.step + 1
      if self.step >= 36 * self.pass then
        local l, c = {}, {}
        for i = 1, N * N do local k = kind(self.sum[i] / self.pass) l[i] = string.char(k) c[k] = (c[k] or 0) + 1 end
        self.layers[y], self.count[y], self.sum = table.concat(l), c, nil
        table.remove(self.todo, 1)
        self.done = self.done + 1
        C.draw(self)
        return
      end
    end
  end

  local function hologram()
    local h = component.list("hologram", true)()
    if not h then C.message("Голограма", "Постав проєктор голограм поруч з комп'ютером") return end
    local t = {}
    for x = 0, N - 1 do
      for z = 0, N - 1 do
        local c = {}
        for y = 0, H - 1 do
          local k = w.layers[y] and w.layers[y]:byte(z * N + x + 1) or 0
          c[y + 1] = k == 3 and 1 or k == 4 and 2 or k == 5 and 3 or 0
        end
        t[#t + 1] = string.char(table.unpack(c))
      end
      if x % 12 == 11 then computer.pullSignal(0) end
    end
    C.settings.holo, C.holoNow = "", nil
    C.saveSettings()
    local s = table.concat(t)
    local function call(...) pcall(component.invoke, h, ...) end
    local ok, d = pcall(component.invoke, h, "maxDepth")
    if ok and d < 2 then s = s:gsub("[\2\3]", "\1") end
    call("clear")
    for i, k in ipairs {3, 4, 5} do call("setPaletteColor", i, COLORS[k]) end
    call("setRaw", s)
    call("setRotationSpeed", 6, 0, 1, 0)
    C.notify("Голограма готова", "Руди жовті, вода й лава сині", "geo")
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    if not geo() then
      C.icon("geo", x + width / 2 - 40, y + height / 2 - 130, 80)
      C.middle(x, y + height / 2 - 30, width, 30, "Геоаналізатора не видно", theme.text, 19, "bold")
      C.middle(x, y + height / 2 + 6, width, 24, "Постав Geolyzer з OpenComputers поруч з комп'ютером або під'єднай кабелем", theme.dim, 15)
      return
    end
    -- the layer from above, north is up
    local k = math.min(height - 40, width - 330) // N
    local mx, my = x + 18, y + 18
    v.fill(mx, my, N * k, N * k, COLORS[0])
    local l = self.layers[self.level]
    if l then
      for z = 0, N - 1 do
        local from, was = 0, l:byte(z * N + 1)
        for q = 1, N do
          local n = q < N and l:byte(z * N + q + 1) or nil
          if n ~= was then
            if was ~= 0 then v.fill(mx + from * k, my + z * k, (q - from) * k, k, COLORS[was]) end
            from, was = q, n
          end
        end
      end
    else C.middle(mx, my, N * k, N * k // 2, #self.todo > 0 and "Слухаю землю…" or "Цей шар ще не скановано", theme.dim, 17) end
    v.fill(mx + 24 * k - 2, my + 24 * k - 2, k + 4, k + 4, 0xFFFFFF, 1, 3)
    v.fill(mx + 24 * k, my + 24 * k, k, k, 0xE23B3B, 1, 2)
    if self.spot and l then v.outline(mx + self.spot[1] * k - 2, my + self.spot[2] * k - 2, k + 4, k + 4, 0xFFFFFF, 2, 2) end
    C.hit(self, mx, my, N * k, N * k, function(_, px, py) self.spot = {math.min(N - 1, (px - mx) // k), math.min(N - 1, (py - my) // k)} C.draw(self) end)
    -- all layers with what is hard in them
    local lx = mx + N * k + 14
    local rh = N * k / H
    local most = 1
    for _, c in pairs(self.count) do most = math.max(most, (c[3] or 0) + (c[4] or 0)) end
    for i = 0, H - 1 do
      local ry = my + (H - 1 - i) * rh
      local c = self.count[i]
      v.fill(lx, ry + 1, 40, rh - 2, i == self.level and theme.accent or theme.title, 1, 2)
      if c then local n = (c[3] or 0) + (c[4] or 0) if n > 0 then v.fill(lx, ry + 1, math.max(2, 40 * n / most), rh - 2, COLORS[3], i == self.level and 1 or 0.75, 2) end end
      C.hit(self, lx, ry, 40, rh, function() self.level = i C.draw(self) end)
    end
    local rx = lx + 58
    local rw = x + width - 16 - rx
    local deep = LOW + self.level
    v.text(rx, my, deep == 0 and "На його рівні" or deep < 0 and -deep .. " нижче" or deep .. " вище", theme.text, 20, "bold")
    v.text(rx, my + 28, "від геоаналізатора", theme.dim, 14)
    local c = self.count[self.level]
    for i, n in ipairs(ORDER) do
      local ry = my + 32 + i * 24
      v.fill(rx, ry + 3, 13, 13, COLORS[n], 1, 3)
      if n == 0 then v.outline(rx, ry + 3, 13, 13, theme.dim, 1, 3) end
      v.text(rx + 21, ry, C.fit(NAMES[n] .. (c and ": " .. (c[n] or 0) or ""), rw - 21, 14), theme.text, 14)
    end
    local ty = my + 214
    if self.spot and l then
      local a, b = self.spot[1] // 1 - 24, self.spot[2] // 1 - 24
      v.text(rx, ty, "Обране місце", theme.dim, 14)
      v.text(rx, ty + 20, (a == 0 and "" or math.abs(a) .. (a < 0 and " захід" or " схід")) .. (a ~= 0 and b ~= 0 and ", " or "") .. (b == 0 and "" or math.abs(b) .. (b < 0 and " північ" or " південь")) .. (a == 0 and b == 0 and "просто під ним" or ""), theme.accent2, 15, "bold")
      v.text(rx, ty + 42, NAMES[l:byte(self.spot[2] // 1 * N + self.spot[1] // 1 + 1)], theme.text, 14)
    else v.text(rx, ty, "Клацни карту, щоб узнати місце", theme.dim, 14) end
    ty = ty + 74
    v.text(rx, ty, "Точність", theme.text, 15, "bold")
    for i, t in ipairs {{1, "Швидко"}, {3, "Добре"}, {8, "Точно"}} do
      local on = self.pass == t[1]
      C.press(self, rx + (i - 1) * 78, ty + 22, 74, 30, t[2], function() if #self.todo == 0 then self.pass = t[1] C.settings.geo = t[1] C.saveSettings() C.draw(self) end end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    ty = ty + 66
    if #self.todo > 0 then
      v.text(rx, ty, string.format("Шар %d з %d, не згортай вікно", self.done + 1, self.total), theme.accent2, 14)
      v.fill(rx, ty + 24, rw, 8, theme.line, 1, 4)
      local p = self.done / self.total
      if p > 0.04 then v.fill(rx, ty + 24, rw * p, 8, theme.accent2, 1, 4) end
      C.press(self, rx, ty + 42, rw, 34, "Досить", function() self.todo, self.sum = {}, nil C.draw(self) end, theme.title, theme.text)
    else
      C.press(self, rx, ty, rw, 34, "Сканувати цей шар", function() start {self.level} end)
      C.press(self, rx, ty + 40, rw, 34, string.format("Усі 32 шари, ≈%d хв", math.max(1, (self.pass * 36 * 32 / 20 / 60 + 0.5) // 1)), function() local t = {} for i = 0, H - 1 do t[#t + 1] = (self.level - i) % H end start(t) end, theme.title, theme.text)
      if next(self.layers) then C.press(self, rx, ty + 80, rw, 34, "На голограму", hologram, theme.title, theme.text) end
    end
    v.text(rx, my + N * k - 34, "Далі від блока він", theme.dim, 13)
    v.text(rx, my + N * k - 17, "вгадує гірше.", theme.dim, 13)
  end
  function w:scroll(d) self.level = math.max(0, math.min(H - 1, self.level + (d > 0 and 1 or -1))) C.draw(self) end
  return w
end}
