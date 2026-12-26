local C = ...
local v, theme, component = C.v, C.theme, component

-- for the HD hologram of Coffee PC; the plain one of OpenComputers has a program of its own (holo)
local function projector() return component.list("hdhologram", true)() end
local function call(h, ...) local ok, a, b, c, d = pcall(component.invoke, h, ...) if ok then return a, b, c, d end end

local LOOKS = {
  {"Класична", "tiers=4;wide=10;color=green;lamps=all;mode=shine;snow=1;top=star;balls=10;ballcolors=e5352c,ffd23c;gifts=3;fall=1"},
  {"Зимова", "tiers=5;wide=10;color=blue;lamps=cold;mode=up;snow=3;top=flake;balls=12;ballcolors=e8f4ff,5fa8e6;gifts=2;fall=1"},
  {"Золота", "tiers=4;wide=12;color=dark;lamps=warm;mode=steady;snow=0;top=star;balls=20;ballcolors=ffd23c,e5352c;gifts=5;fall=0"},
  {"Солодка", "tiers=3;wide=11;color=pink;lamps=all;mode=turn;snow=2;top=ball;balls=16;ballcolors=ffffff,9b6bdc,66dede;gifts=4;fall=1"},
}
local TOYS = {0xE5352C, 0xFFD23C, 0x5FA8E6, 0x74C98A, 0x9B6BDC, 0xFFFFFF, 0xFF8A3C, 0xFF7AD0}
local function read(s) local t = {} for k, x in (s or ""):gmatch("([^;=]+)=([^;]*)") do t[k] = x end return t end
local function write(t) local l = {} for k, x in pairs(t) do l[#l + 1] = k .. "=" .. x end table.sort(l) return table.concat(l, ";") end
local function tree() return read(C.settings.holotree or LOOKS[1][2]) end
local function num(t, k, usual) return tonumber(t[k]) or usual end

local ORDER = {"tree", "base", "battery", "reactor", "planet", "clock", "land", "model"}
local SCENES = {
  tree = {"Ялинка", "Прикраси її як хочеш"}, base = {"Моя база", "Блоки, пристрої, гравці"}, battery = {"Батарея", "Заряд сховищ наживо"}, reactor = {"Реактор", "Нагрів наживо"},
  planet = {"Планета", "Крутиться сама"}, clock = {"Годинник", "Час у світі"}, land = {"Дрон на карті", "Земля, яку він облетів"}, model = {"Своя модель", "З програми «3D-принтер»"},
}

-- everything that changes by itself; works with the window closed, too
local function base() local t = read(C.settings.holobase) return t, num(t, "size", 48), num(t, "ox", 0), num(t, "oy", 0), num(t, "oz", 0) end
local function live(h, kind, look)
  if kind == "battery" then
    local have, max = 0, 0
    for _, d in ipairs(C.devices()) do if d.kind == "store" and (d.max or 0) > 0 then have, max = have + (d.stored or 0), max + d.max end end
    if max == 0 then call(h, "show", "battery", "level=0;label=Додай сховище зчитувачем") return end
    local k = have / max
    call(h, "show", "battery", string.format("level=%.2f;label=%d%%", k, (k * 100 + 0.5) // 1))
  elseif kind == "reactor" then
    local hot
    for _, d in ipairs(C.devices()) do if d.kind == "reactor" and d.state == "ok" then hot = math.max(hot or 0, (d.heat or 0) / math.max(1, d.maxHeat or 1)) end end
    call(h, "show", "reactor", hot and string.format("heat=%.2f;label=Нагрів %d%%", hot, (hot * 100 + 0.5) // 1) or "heat=0;label=Додай реактор зчитувачем")
  elseif kind == "clock" then call(h, "show", "clock", "time=" .. os.date("%H:%M"))
  elseif kind == "base" and look then
    local _, size, ox, oy, oz = base()
    local x0, y0, z0, l = look.x - size // 2 + ox, look.y - 6 + oy, look.z - size // 2 + oz, {}
    local function mark(x, y, z, s, c, t) x, y, z = x - x0, y - y0, z - z0 if x >= 0 and z >= 0 and x <= size and z <= size and y >= 0 and y < 60 and #l < 40 then l[#l + 1] = string.format("%.1f %.1f %.1f %d %s %s", x, y, z, s, c, t) end end
    if C.settings.holonames ~= "0" then for _, d in ipairs(C.devices()) do if d.x and d.state ~= "far" and d.kind ~= "speaker" then mark(d.x + 0.5, d.y + 0.5, d.z + 0.5, 2, "ffc94d", C.fit(d.name, 150, 14)) end end end
    for _, p in ipairs(C.monitor("getPeople") or {}) do mark(p.x, p.y + 1, p.z, 2, "74e08a", p.name) end
    call(h, "marks", table.concat(l, "\n"))
  elseif kind == "land" then
    local data, across, x0, z0 = C.monitor("getLand")
    if not data then call(h, "show", "", "") return end
    call(h, "show", "land", "across=" .. across // 1, data)
    local l = {}
    for _, d in ipairs(C.monitor("getFlights") or {}) do
      local x, z = (d.x - x0) / across * 48, (d.z - z0) / across * 48
      if x > -6 and z > -6 and x < 54 and z < 54 then l[#l + 1] = string.format("%.1f 30 %.1f 3 %s %s", x, z, d.home and "ffc94d" or "4db8ff", d.name) end
    end
    call(h, "marks", table.concat(l, "\n"))
  end
end
local function show(h, kind)
  call(h, "marks", "")
  if kind == "" then call(h, "show", "", "")
  elseif kind == "tree" then call(h, "show", "tree", write(tree()))
  elseif kind == "base" then call(h, "show", "base", C.settings.holobase or "size=48")
  elseif kind == "planet" then call(h, "show", "planet", "")
  elseif kind == "model" then
    local s = C.fs.read(C.fs.home(), C.settings.holomodel or "")
    s = s and s:match("^model=([^\n]+)")
    if not s then return "Відкрий модель у програмі «3D-принтер» і натисни там «На голограму»" end
    call(h, "show", "model", "", s)
  end
  live(h, kind, call(h, "look"))
end
local ticks, now = 0
C.jobs.holo = function()
  local kind, h = C.settings.hdholo or "", projector()
  if kind == "" or not h then now = nil return end
  ticks = ticks + 1
  if now ~= h .. kind then now = h .. kind show(h, kind) return end
  if ticks % (kind == "base" and 2 or kind == "land" and 2 or 5) == 0 then live(h, kind, call(h, "look")) end
end

return {name = "Голограма", color = 0x4CC3E8, new = function()
  local w = {w = 1120, h = 690, least = {900, 520}, every = 1, yaw = 0.6, pitch = 0.35, zoom = 1, toy = TOYS[1]}
  local function put(kind)
    local h = projector()
    C.settings.hdholo = kind
    C.saveSettings()
    now = h and h .. kind
    local why = h and show(h, kind)
    if why then C.settings.hdholo = "" C.saveSettings() C.message("Голограма", why) end
  end
  local function change(k, x) local t = tree() t[k] = x C.settings.holotree = write(t) w.unsaved = true local h = projector() if h then call(h, "show", "tree", C.settings.holotree) end end
  local function shift(k, d) local t = base() t[k] = (num(t, k, k == "size" and 48 or 0) + d) // 1 C.settings.holobase = write(t) C.saveSettings() put("base") end

  local function options(self, h, look, x, y, width, height, kind)
    local p = C.panel(self, x, y, width, height, "set")
    if kind == "tree" then
      local t = tree()
      p.head("Готові")
      local l = {}
      for i, q in ipairs(LOOKS) do l[i] = {q[1], function() C.settings.holotree = q[2] C.saveSettings() put("tree") end} end
      p.line(l, 2)
      p.button(self.hang and "Готово, далі крутити" or "Вішати іграшки самому", function() self.hang = not self.hang end, self.hang)
      if self.hang then
        local s = {}
        for i, c in ipairs(TOYS) do s[i] = {c, c} end
        p.squares(s, self.toy, function(c) self.toy = c end, 8)
        p.words("Клацни по ялинці. Клац по своїй іграшці знімає її.")
        p.button("Зняти всі іграшки", function() change("toys", "") change("balls", 0) end)
      end
      p.head("Ялинка")
      p.step("Ярусів", num(t, "tiers", 4) // 1, function(n) change("tiers", n) end, 2, 6)
      p.step("Ширина", num(t, "wide", 10) // 1, function(n) change("wide", n) end, 6, 13)
      p.step("Снігу на гілках", num(t, "snow", 1) // 1, function(n) change("snow", n) end, 0, 3)
      p.pick("Колір", {{"green", "Зелена"}, {"dark", "Темна"}, {"blue", "Сріблясто-синя"}, {"white", "Біла"}, {"pink", "Рожева"}}, t.color or "green", function(n) change("color", n) end)
      p.head("Прикраси")
      p.step("Куль", num(t, "balls", 10) // 1, function(n) change("balls", n) end, 0, 30)
      p.step("Подарунків", num(t, "gifts", 3) // 1, function(n) change("gifts", n) end, 0, 6)
      p.pick("Верхівка", {{"star", "Зірка"}, {"ball", "Куля"}, {"flake", "Сніжинка"}, {"none", "Нічого"}}, t.top or "star", function(n) change("top", n) end)
      p.pick("Гірлянда", {{"all", "Різні кольори"}, {"warm", "Теплі"}, {"cold", "Холодні"}, {"red", "Червоно-золоті"}}, t.lamps or "all", function(n) change("lamps", n) end)
      p.pick("Вогники", {{"shine", "Переливаються"}, {"turn", "По черзі"}, {"up", "Біжать угору"}, {"steady", "Просто горять"}, {"off", "Вимкнені"}}, t.mode or "shine", function(n) change("mode", n) end)
      p.switch("Падає сніг", t.fall == "1", function(on) change("fall", on and 1 or 0) end)
    elseif kind == "base" then
      local t, size, ox, oy, oz = base()
      p.head("Що видно")
      p.step("Блоків завширшки", size // 1, function(n) shift("size", n - size) end, 16, 64, 8)
      p.step("Поверхів, блоків", num(t, "cut", math.min(48, size)) // 1, function(n) shift("cut", n - num(t, "cut", 0)) end, 2, math.min(48, size) // 1, 2)
      p.words("Менше поверхів, і дах зникає: видно, що всередині.")
      p.head("Посунути")
      p.line({{"Захід", function() shift("ox", -8) end}, {"Схід", function() shift("ox", 8) end}, {"Північ", function() shift("oz", -8) end}, {"Південь", function() shift("oz", 8) end}, {"Нижче", function() shift("oy", -4) end}, {"Вище", function() shift("oy", 4) end}}, 2)
      p.switch("Підписи пристроїв", C.settings.holonames ~= "0", function(on) C.settings.holonames = on and "1" or "0" C.saveSettings() put("base") end)
      p.button("Оновити зараз", function() put("base") end)
    elseif kind == "" then p.head("Обери зліва, що показати")
    else p.words(kind == "battery" and "Рахує всі сховища, додані зчитувачем. Оновлюється саме." or kind == "reactor" and "Стрижні змінюють колір, коли реактор гріється." or kind == "land" and call(h, "getShown") == "" and "Землі ще нема: спершу політай дроном." or kind == "land" and "Дрон малює землю під собою, поки летить. Синій кубик показує, де він зараз." or "Ця голограма працює сама.") end
    if look then
      p.head("Вигляд")
      p.slider("Розмір", look.scale, 0.3, 6, function(n) call(h, "look", "scale", n) look.scale = n end)
      p.slider("Обертання", look.spin, 0, 4, function(n) call(h, "look", "spin", n) look.spin = n end)
      p.slider("Яскравість", look.bright, 0.3, 1.4, function(n) call(h, "look", "bright", n) look.bright = n end)
      p.slider("Висота над проєктором", look.up, 0, 5, function(n) call(h, "look", "up", n) look.up = n end)
    end
    p.words("Працює й тоді, коли вікно закрите.")
    p.done()
  end

  function w:paint(x, y, width, height)
    height = height - 12
    local h = projector()
    local look = h and call(h, "look")
    v.fill(x, y, width, height, theme.window)
    v.fill(x, y + height - 12, width, 24, theme.window, 1, 12)
    if not h then
      C.icon("holo", x + width / 2 - 40, y + height / 2 - 120, 80)
      C.middle(x, y + height / 2 - 20, width, 30, "HD-проєктора голограм не видно", theme.text, 19, "bold")
      C.middle(x, y + height / 2 + 12, width, 24, "Постав його поруч з комп'ютером, під'єднай кабелем або бездротовим мостом", theme.dim, 15)
      return
    end
    local kind = C.settings.hdholo or ""
    -- what there is
    for i, id in ipairs(ORDER) do
      local s, on = SCENES[id], kind == id
      local cy = y + 14 + (i - 1) * 58
      if cy + 50 < y + height - 40 then
        v.fill(x + 14, cy, 190, 51, on and theme.accent or theme.title, 1, 10)
        v.text(x + 26, cy + 7, s[1], on and 0xFFFFFF or theme.text, 16, "bold")
        v.text(x + 26, cy + 28, C.fit(s[2], 168, 13), on and 0xFFFFFF or theme.dim, 13)
        C.hit(self, x + 14, cy, 190, 51, function() if not on then put(id) C.draw(self) end end)
      end
    end
    C.press(self, x + 14, y + height - 40, 190, 32, look and look.on and "Вимкнути" or "Увімкнути", function() call(h, "look", "on", not (look and look.on)) C.draw(self) end, look and look.on and theme.title or theme.accent, theme.text)
    -- the thing itself
    local vx, vw = x + 218, width - 218 - 262
    self.view = {vx, y, vw, height}
    v.fill(vx, y, vw, height, 0x120F16)
    for i = 1, 6 do local k = i * 26 v.polygon(0x5ABEFF, 0.035, (vx + vw / 2 - 48) // 1, (y + height - 38) // 1, (vx + vw / 2 + 48) // 1, (y + height - 38) // 1, (vx + vw / 2 + 60 + k) // 1, (y + height - 60 - k) // 1, (vx + vw / 2 - 60 - k) // 1, (y + height - 60 - k) // 1) end
    if look and kind ~= "" and look.on then v.hologram(vx, y, vw, height - 40, self.yaw, self.pitch, self.zoom, look.x, look.y, look.z) end
    v.fill(vx + vw / 2 - 74, y + height - 44, 148, 16, 0x2F2A36, 1, 8)
    v.fill(vx + vw / 2 - 50, y + height - 42, 100, 8, look and look.on and 0x8FD8FF or 0x4A4552, 1, 4)
    v.text(vx + 14, y + height - 24, self.hang and kind == "tree" and "Клацни по ялинці, щоб повісити іграшку" or "Тягни, щоб крутити. Коліщатко наближає", 0x8A8494, 13)
    options(self, h, look, x + width - 246, y + 8, 228, height - 16, kind)
  end
  function w:down(mx, my) if C.inside(mx, my, self.view) then self.from = {mx, my, self.yaw, self.pitch} end end
  function w:move(mx, my)
    if C.slide(self, mx) or not self.from then return end
    self.yaw, self.pitch = self.from[3] + (mx - self.from[1]) * 0.008, math.max(-0.3, math.min(1.45, self.from[4] + (my - self.from[2]) * 0.008))
    if computer.uptime() - (self.drawnAt or 0) > 0.05 then self.drawnAt = computer.uptime() C.draw(self) end
  end
  function w:up(mx, my)
    local f = self.from
    self.held_, self.from = nil, nil
    local h = projector()
    if f and h and self.hang and C.settings.hdholo == "tree" and math.abs(mx - f[1]) + math.abs(my - f[2]) < 8 then
      local a = self.view
      local cx, cy, cz, tall = call(h, "pick", mx - a[1], my - a[2], a[3], a[4] - 40, self.yaw, self.pitch, self.zoom)
      if cx then
        local t = tree()
        local H = 4 + num(t, "tiers", 4) * 5 + 3
        local at, angle, l, gone = (cy - 4) / (H - 6), math.atan(cz, cx), {}, false
        if cy >= 4 and cy <= H then
          for q in (t.toys or ""):gmatch("[^,]+") do
            local a1, f1 = q:match("([^:]+):([^:]+)")
            local d = (tonumber(a1) - angle + math.pi) % (2 * math.pi) - math.pi
            if not gone and math.abs(tonumber(f1) - at) * (H - 6) < 2.2 and math.abs(d) * math.max(2, math.sqrt(cx * cx + cz * cz)) < 2.4 then gone = true else l[#l + 1] = q end
          end
          if not gone and #l < 60 then l[#l + 1] = string.format("%.2f:%.3f:%06x", angle, math.min(1, at), self.toy) end
          change("toys", table.concat(l, ","))
        end
      end
    end
    if self.unsaved then self.unsaved = nil C.saveSettings() end
    C.draw(self)
  end
  function w:scroll(d, mx, my)
    if C.turn(self, d, mx) then return end
    self.zoom = math.max(0.4, math.min(4, self.zoom * (d > 0 and 1.12 or 0.89)))
    C.draw(self)
  end
  function w:closed() if self.unsaved then C.saveSettings() end end
  return w
end}
