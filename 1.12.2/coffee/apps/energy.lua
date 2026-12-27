local C = ...
local v, theme = C.v, C.theme

local HEAT = 0xF08A3C
local colors = {mana = 0x38C6E0, pad = 0xA98BF0, draconic = 0xC65BF0, store = 0x4FB477, reactor = HEAT, source = 0xF2C14E, machine = 0x4C8DDE, tank = 0x45B8D6, chest = 0xB98A5E, quarry = 0x9B8CF0, speaker = 0xC94F8D}

local call, short, long = C.monitor, C.short, C.long

-- how full, 0 to 1, and in words
local function level(d)
  if d.kind == "source" then return d.top and d.top > 0 and (d.made or 0) / d.top or 0, "" end
  if d.kind == "quarry" then return d.mined or 0, not d.size and "Ділянку не визначено" or d.done and "Усе викопано" or (d.depth and string.format("Глибина Y %d", d.depth) or "Готується") .. (d.size and ", " .. d.size or "") end
  if d.matter then return d.matter, "Наступний mB: " .. math.floor(d.matter * 100) .. "%, усього " .. short(d.matterMade or 0) .. " mB" end
  if d.replicator then return d.fluid / math.max(1, d.fluidMax), short(d.fluid) .. " / " .. short(d.fluidMax) .. " mB, енергія " .. math.floor(d.stored / math.max(1, d.max) * 100) .. "%" end
  if d.temperature then return math.min(1, d.temperature / 10000), string.format("%s °C, поле %d%%, насичення %d%%", short(d.temperature // 1), d.shieldMax > 0 and d.shield / d.shieldMax * 100 // 1 or 0, d.saturationMax > 0 and d.saturation / d.saturationMax * 100 // 1 or 0) end
  if d.kind == "pad" then return d.fluid / math.max(1, d.fluidMax), d.rocket and "Паливо: " .. short(d.fluid) .. " / " .. short(d.fluidMax) .. " mB" or "Ракети на майданчику немає" end
  if d.heat then return d.heat / math.max(1, d.maxHeat), short(d.heat) .. " / " .. short(d.maxHeat) .. " нагріву" end
  if d.max and d.max > 0 then return d.stored / d.max, short(d.stored) .. " / " .. short(d.max) .. " " .. d.unit end
  if d.fluidMax and d.fluidMax > 0 then return d.fluid / d.fluidMax, short(d.fluid) .. " / " .. short(d.fluidMax) .. " mB" end
  if d.slots then return d.used / d.slots, short(d.items) .. string.format(" шт., зайнято %d з %d", d.used, d.slots) end
end

-- EU for each tick that it gains or loses
local function net(d)
  if d.state ~= "ok" then return 0 end
  if d.change then return d.change end
  return (d["in"] or 0) - (d.out or 0)
end

local function rate(n) return short(n) .. "/т" end

-- the line under the bar
local function status(d)
  if d.state == "gone" then return "Блока вже немає на місці", theme.red end
  if d.state == "far" then return "Далеко: чанк не завантажений", theme.dim end
  if d.kind == "speaker" then return "Грає звук цього монітора", theme.dim end
  if d.kind == "draconic" then
    local WORDS = {invalid = "Не зібраний", cold = "Холодний", warming_up = "Розігрівається", running = "Працює", stopping = "Зупиняється", cooling = "Остигає", beyond_hope = "Зараз вибухне, тікай!"}
    local hot = d.temperature > 8000 or d.phase == "beyond_hope"
    return (WORDS[d.phase] or d.phase) .. (d.makes > 0 and ", дає " .. short(d.makes // 1) .. " RF/т" or "") .. (d.temperature > 8000 and d.phase ~= "beyond_hope" and ", занадто гарячий!" or ""), hot and theme.red or d.phase == "running" and theme.green or theme.dim
  end
  if d.kind == "pad" then
    if not d.rocket then return "Порожній майданчик", theme.dim end
    return d.rocket .. (d.ready and ": паливо є, можна летіти" or ": треба паливо"), d.ready and theme.green or theme.accent2
  end
  if d.kind == "mana" then
    local n = d.change or 0
    if n > 0.05 then return "▲ " .. short(n) .. "/т, повний через " .. long((d.max - d.stored) / n / 20), theme.green end
    if n < -0.05 then return "▼ " .. short(-n) .. "/т, вистачить на " .. long(d.stored / -n / 20), theme.accent2 end
    return d.stored >= d.max * 0.999 and "Повний" or "Без змін", theme.dim
  end
  if d.oxygen then
    local p = math.floor(d.oxygen / d.oxygenMax * 100)
    if d.sealed ~= nil then return (d.sealed and "Кімната герметична" or "Не герметично!") .. ", кисень " .. p .. "%", d.sealed and theme.green or theme.red end
    return "Кисень " .. p .. "%", p < 15 and theme.red or theme.green
  end
  if d.kind == "me" then
    if not d.active then return "Немає живлення", theme.red end
    return short(d.items) .. " шт., видів: " .. math.floor(d.types), theme.green
  end
  if d.kind == "quarry" then
    if not d.size then return "Не налаштований", theme.dim end
    if d.done then return "Готово", theme.green end
    if d.fluidStop then return "Заважає рідина", theme.red end
    if d.stored < 1 then return "Немає енергії", theme.red end
    return d.active and "Копає" or "Чекає", d.active and theme.green or theme.accent2
  end
  if d.replicator then
    if not d.pattern then return "Не вибрано, що створювати", theme.dim end
    local what = d.pattern .. (d.progress and ", " .. math.floor(d.progress * 100) .. "%" or "")
    if d.mode == "stopped" then return "Зупинений: " .. d.pattern, theme.dim end
    if d.active then return "Створює: " .. what, theme.green end
    return (d.fluid < 1 and "Чекає матерію: " or d.stored < 512 and "Чекає енергію: " or "Чекає: ") .. what, theme.accent2
  end
  if d.matter then
    if (d.matterRate or 0) > 0.0005 then return "Робить " .. (string.format(d.matterRate < 10 and "%.2f" or "%.0f", d.matterRate):gsub("%.", ",")) .. " mB/хв", theme.green end
    local p = math.floor(d.matter * 100)
    if d["in"] and d["in"] > 0.01 then return "Наступний mB: " .. p .. "%, бере " .. short(d["in"]) .. " EU/т", theme.green end
    return "Стоїть, наступний mB: " .. p .. "%", theme.dim
  end
  if d.kind == "reactor" then
    if d.tripped then return d.tripped, theme.red end
    if d.rods == 0 then return "Немає стрижнів", theme.red end
    if not d.active then return "Вимкнений", theme.dim end
    return (d.steam and d.steam > 0 and short(d.output) .. " EU/т з пари" or d.fluidCooled and "На рідині, турбін поруч немає" or short(d.output) .. " EU/т") .. (d.rodsLeft and ", стрижнів на " .. long(d.rodsLeft) or ""), d.rodsLeft and d.rodsLeft < 600 and theme.red or theme.green
  end
  if d.kind == "store" then
    local n = net(d)
    if n > 0.05 then return "▲ " .. rate(n) .. ", повний через " .. long((d.max - d.stored) / n / 20), theme.green end
    if n < -0.05 then return "▼ " .. rate(-n) .. ", вистачить на " .. long(d.stored / -n / 20), theme.accent2 end
    return d.stored >= d.max * 0.999 and "Повний" or "Без змін", theme.dim
  end
  if d.kind == "source" then
    local made, out = d.made or 0, d.out
    if made <= 0.01 and (out or 0) <= 0.01 then return "Зараз не працює", theme.dim end
    if not out then return "Працює", theme.green end
    if out < made * 0.95 - 0.05 then return "Мережа бере не все", theme.accent2 end
    return "Мережа бере все", theme.green
  end
  if d.progress and d.progress > 0 then return "Працює: " .. math.floor(d.progress * 100) .. "%", theme.green end
  if d["in"] and d["in"] > 0.01 then return "Бере " .. rate(d["in"]), theme.green end
  if d.active ~= nil then return d.active and "Працює" or "Стоїть", d.active and theme.green or theme.dim end
  if d.fluidName then return d.fluidName, theme.dim end
  return d.fluidMax and d.kind == "tank" and "Порожньо" or "На місці", theme.dim
end

local function paintOf(d, part)
  if d.state ~= "ok" then return theme.line end
  if d.kind == "draconic" then return d.temperature > 8000 and theme.red or d.temperature > 7500 and HEAT or colors.draconic end
  if d.kind == "reactor" then return part > 0.5 and theme.red or part > 0.25 and HEAT or theme.green end
  if d.kind == "store" and part < 0.1 then return theme.red end
  return colors[d.kind] or theme.accent
end

local CARD, GAP = 118, 12

return {name = "Пристрої", color = 0xD9A441, new = function(first)
  local w = {w = 900, h = 600, every = 1, tab = false, top = 0, least = {720, 400}, range = 1}

  function w:load(now)
    self.list = {}
    for _, d in ipairs(C.devices(now)) do if d.kind ~= "place" and d.kind ~= "switch" then self.list[#self.list + 1] = d end end
    self.tabs = {false}
    local have = {}
    for _, d in ipairs(self.list) do if not have[d.group] then have[d.group] = true self.tabs[#self.tabs + 1] = d.group end end
    if self.tab and not have[self.tab] then self.tab = false end
    if self.pick then
      local f
      for _, d in ipairs(self.list) do if d.id == self.pick then f = d end end
      if not f then self.pick = nil end
      return f
    end
  end

  local function change(d, name, group) call("setDevice", d.id, name, group) C.devices(true) C.draw(w) end
  local function rename(d) C.ask {title = "Перейменувати", text = "Нова назва:", input = d.name, done = function(t) if t:find("%S") then change(d, t, d.group) end end} end
  local function newTab(d) C.ask {title = "Нова вкладка", text = "Як її назвати?", input = "", done = function(t) if t:find("%S") then change(d, d.name, t) end end} end
  local function remove(d)
    C.ask {title = "Прибрати", text = "Прибрати «" .. d.name .. "» зі списку? Сам блок лишиться на місці.", ok = "Прибрати", danger = true, done = function() call("removeDevice", d.id) C.devices(true) w.pick = nil C.draw(w) end}
  end
  local function move(d, x, y)
    local l = {}
    for _, t in ipairs(w.tabs) do if t then l[#l + 1] = {t, t ~= d.group and function() change(d, d.name, t) end or nil} end end
    l[#l + 1] = false
    l[#l + 1] = {"Нова вкладка…", function() newTab(d) end}
    C.popup(x, y, l)
  end
  local function show(d)
    local ok = call("highlight", C.user() or "", {d.id}, 10)
    C.notify(ok and "Підсвічую на 10 с" or "Не видно звідси", d.name .. string.format(": %d %d %d", d.x or 0, d.y or 0, d.z or 0), "energy")
  end
  local function watch(d)
    C.ask {title = "Охорона", text = "Сповіщати, коли інший гравець ближче, ніж стільки блоків (0 — вимкнути):", input = d.radius and d.radius > 0 and string.format("%d", d.radius) or "16", done = function(t)
      local n = tonumber(t)
      if n then call("setRadius", d.id, math.max(0, math.min(256, n // 1))) C.devices(true) C.draw(w) end
    end}
  end
  local function offer(d, mx, my)
    local x, y = C.at(w, mx, my)
    C.popup(x, y, {{"Відкрити", function() w.pick = d.id C.draw(w) end}, {"Перейменувати", function() rename(d) end}, {"В іншу вкладку…", function() move(d, x, y) end}, {"Показати в світі", function() show(d) end}, {"Охорона…", function() watch(d) end}, false, {"Прибрати", function() remove(d) end, red = true}})
  end

  local function bar(x, y, width, h, part, color)
    v.fill(x, y, width, h, theme.field, 1, h // 2)
    part = math.max(0, math.min(1, part))
    if part * width >= h then v.fill(x, y, width * part, h, color, 1, h // 2) elseif part > 0 then v.fill(x, y, h, h, color, 1, h // 2) end
  end

  local function percent(p) return (p > 0.995 and p < 1 and 99 or p < 0.01 and p > 0 and "<1" or math.floor(p * 100 + 0.5)) .. "%" end

  -- what a rename of a tab changes is every device in it
  local function renameTab(t)
    C.ask {title = "Перейменувати вкладку", text = "Нова назва:", input = t, done = function(n)
      if not n:find("%S") then return end
      for _, d in ipairs(w.list) do if d.group == t then call("setDevice", d.id, d.name, n) end end
      w:load(true)
      w.tab = n
      C.draw(w)
    end}
  end

  -- every part of a reactor: how worn, how hot, and what it comes to
  local GOOD = {rod = "Стрижень", vent = "Охолоджувач", exchanger = "Теплообмінник", cell = "Охолоджувальний елемент", condensator = "Конденсатор", reflector = "Відбивач нейтронів", plate = "Обшивка реактора", other = "Компонент"}
  local HOT = {vent = true, exchanger = true, cell = true, condensator = true}
  -- how fast a number grows in a second, seen over the last minute or two
  local past = {}
  local function speed(key, value, id)
    local now, p = computer.uptime(), past[key]
    if not p or p.id ~= id or now - p.last > 10 then p = {id = id, a = {now, value}, b = {now, value}} past[key] = p end
    p.last = now
    if now - p.b[1] > 60 then p.a, p.b = p.b, {now, value} end
    if now - p.a[1] < 5 then return end
    return (value - p.a[2]) / (now - p.a[1])
  end
  local function share(c) return c.max and c.used / c.max or 0 end
  local function tint(c)
    if not c.max then return theme.dim end
    local p = share(c)
    if c.kind == "rod" then return p > 0.95 and theme.red or p > 0.8 and theme.accent2 or theme.green end
    return p > 0.8 and theme.red or p > 0.5 and HEAT or p > 0.2 and theme.accent2 or theme.green
  end

  local function parts(d, x, y, width, height)
    local cells = call("getReactor", d.id)
    if not cells then C.middle(x, y + height / 2 - 20, width, 30, d.state == "far" and "Далеко: чанк не завантажений" or "Ще немає даних", theme.dim, 18) return end
    local size = math.max(36, math.min(62, height // 6, (width - 330) // 9))
    local cols = math.max(3, d.cols or 9)
    local by = {}
    for _, c in ipairs(cells) do
      by[c.y * 16 + c.x] = c
      c.speed = c.max and speed(d.id .. ":" .. c.y * 16 + c.x, c.used, c.id)
    end
    if w.cell and not by[w.cell] then w.cell = nil end
    for cy = 0, 5 do for cx = 0, cols - 1 do
      local px, py, c = x + cx * size, y + cy * size, by[cy * 16 + cx]
      local on = w.cell == cy * 16 + cx
      v.fill(px + 2, py + 2, size - 4, size - 4, on and theme.accent or c and theme.title or theme.field, on and 0.6 or 1, 7)
      if c then
        local is = size - 22
        v.item(px + (size - is) // 2, py + 5, is, c.id)
        if c.max then
          local p = c.kind == "rod" and 1 - share(c) or share(c)
          v.fill(px + 7, py + size - 12, size - 14, 5, theme.field, 1, 2)
          if p > 0.02 then v.fill(px + 7, py + size - 12, math.max(4, (size - 14) * p), 5, tint(c), 1, 2) end
          if HOT[c.kind] and p > 0.8 then v.outline(px + 2, py + 2, size - 4, size - 4, theme.red, 2, 7) end
        end
        C.hit(w, px, py, size, size, function() w.cell = not on and cy * 16 + cx or nil C.draw(w) end)
      end
    end end

    local tx = x + cols * size + 20
    local tw = x + width - tx
    v.clip(tx, y, tw, height)
    local ty = y + 2
    local function head(t) v.text(tx, ty, t, theme.dim, 14) ty = ty + 20 end
    local function line(t, color, bold) v.text(tx, ty, C.fit(t, tw, 16, bold and "bold" or nil), color or theme.text, 16, bold and "bold" or nil) ty = ty + 22 end

    local c = w.cell and by[w.cell]
    if c then
      line(c.name, theme.text, true)
      line(GOOD[c.kind] or GOOD.other, theme.dim)
      line(string.format("Ряд %d, місце %d", c.y + 1, c.x + 1), theme.dim)
      ty = ty + 6
      if not c.max then line(c.kind == "plate" and "Не зношується" or "Без зносу й нагріву", theme.dim)
      elseif c.kind == "rod" then
        line("Лишилось " .. percent(1 - share(c)), tint(c), true)
        line(d.active and "Вистачить на " .. long(c.max - c.used) or "Роботи ще на " .. long(c.max - c.used))
      elseif HOT[c.kind] then
        line("Нагрів " .. percent(share(c)), tint(c), true)
        line(short(c.used) .. " / " .. short(c.max))
        local s = c.speed
        if not s then line("Рахую, чи росте…", theme.dim)
        elseif s > 0.01 then
          line("Росте на " .. string.format("%.1f", s):gsub("%.", ",") .. " за секунду", HEAT)
          line((c.kind == "condensator" and "Заповниться" or "Згорить") .. " через " .. long((c.max - c.used) / s), (c.max - c.used) / s < 600 and theme.red or HEAT)
        elseif s < -0.01 then line("Остигає", theme.green) else line("Не змінюється", theme.green) end
      else
        line("Зношений на " .. percent(share(c)), tint(c), true)
        if c.speed and c.speed > 0 then line("Вистачить на " .. long((c.max - c.used) / c.speed)) end
      end
      ty = ty + 14
      line("Клацни ще раз, щоб повернутись", theme.dim)
      v.clip(x, y, width, height)
      return
    end

    head("Корпус")
    local h = d.heat / math.max(1, d.maxHeat)
    line(short(d.heat) .. " / " .. short(d.maxHeat) .. " (" .. percent(h) .. ")", h > 0.5 and theme.red or h > 0.25 and HEAT or theme.text, true)
    local s = speed(d.id .. ":hull", d.heat, "hull")
    local next = h < 0.4 and 0.4 or h < 0.5 and 0.5 or h < 0.7 and 0.7 or h < 0.85 and 0.85 or 1
    local WHAT = {[0.4] = "Пожежі навколо", [0.5] = "Вода випарується", [0.7] = "Обпече всіх поруч", [0.85] = "Розплавить блоки", [1] = "Вибух"}
    if not s then line("Рахую, чи росте…", theme.dim)
    elseif s > 0.05 then line(WHAT[next] .. " через " .. long((d.maxHeat * next - d.heat) / s), theme.red)
    elseif s < -0.05 then line("Остигає", theme.green) else line(d.heat > 0 and "Не росте" or "Холодний", theme.green) end
    if d.fluidCooled then
      ty = ty + 8
      head("Теплоносій")
      line("Холодний: " .. short(d.cold) .. " / " .. short(d.coldMax) .. " mB", d.cold < d.coldMax * 0.2 and theme.red or theme.text)
      line("Гарячий: " .. short(d.warm) .. " / " .. short(d.warmMax) .. " mB", d.warm > d.warmMax * 0.8 and theme.red or theme.text)
    end
    -- the same rods together, the shortest life of them
    local kinds, order, hot, worn = {}, {}, {}, nil
    for _, e in ipairs(cells) do
      if e.kind == "rod" then
        if not kinds[e.name] then kinds[e.name] = {n = 0, left = math.huge} order[#order + 1] = e.name end
        local k = kinds[e.name]
        k.n, k.left = k.n + 1, math.min(k.left, (e.max or 0) - (e.used or 0))
      elseif HOT[e.kind] and e.max then hot[#hot + 1] = e
      elseif e.kind == "reflector" and e.max and (not worn or share(e) > share(worn)) then worn = e end
    end
    ty = ty + 8
    head("Стрижні")
    if #order == 0 then line("Немає", theme.red) end
    for _, n in ipairs(order) do local k = kinds[n] line(k.n .. " × " .. n, theme.text) line("ще на " .. long(k.left), k.left < 600 and theme.red or theme.dim) end
    table.sort(hot, function(a, b) return share(a) > share(b) end)
    ty = ty + 8
    head("Найгарячіші")
    if #hot == 0 then line("Охолоджувачів немає", theme.dim) elseif hot[1].used == 0 then line("Усі холодні", theme.green) else
      for i = 1, math.min(4, #hot) do if hot[i].used > 0 and ty + 20 < y + height then line(percent(share(hot[i])) .. "  " .. hot[i].name, tint(hot[i])) end end
    end
    if worn and ty + 50 < y + height then ty = ty + 8 head("Відбивачі") line("Найгірший зношений на " .. percent(share(worn)), tint(worn)) end
    v.clip(x, y, width, height)
  end

  -- what a replicator makes, one thing after another
  local function amount(n) return (string.format(n < 1 and "%.3f" or n < 100 and "%.1f" or "%.0f", n):gsub("(%..-)0+$", "%1"):gsub("%.$", ""):gsub("%.", ",")) end
  local function order(d, x, y, width, height)
    if not w.know or w.know.id ~= d.id or computer.uptime() > w.know.till then w.know = {id = d.id, till = computer.uptime() + 5, list = call("replicator", d.id, "patterns")} end
    local list = w.know.list
    if not list then C.middle(x, y + height / 2 - 20, width, 30, d.state == "far" and "Далеко: чанк не завантажений" or "Реплікатор не відповідає", theme.dim, 18) return end
    local side = 290
    local lw = width - side - 16
    v.text(x, y, "Що зробити", theme.text, 16, "bold")
    if #list == 0 then v.text(x, y + 30, "Немає зразків. Постав поруч сховище зразків.", theme.dim, 15) end
    local cw = math.max(150, lw // math.max(1, lw // 190))
    local cols = math.max(1, lw // cw)
    local rows = math.max(1, (height - 28) // 58)
    w.most = math.max(0, math.ceil(#list / cols) - rows)
    w.top = math.max(0, math.min(w.top or 0, w.most))
    for i = 1, math.min(#list - w.top * cols, rows * cols) do
      local p = list[i + w.top * cols]
      local px, py = x + (i - 1) % cols * cw, y + 28 + (i - 1) // cols * 58
      v.fill(px, py, cw - 8, 50, theme.title, 1, 9)
      v.item(px + 8, py + 9, 32, p.id)
      v.text(px + 48, py + 7, C.fit(p.name, cw - 64, 14, "bold"), theme.text, 14, "bold")
      v.text(px + 48, py + 27, amount(p.need) .. " mB", theme.dim, 13)
      C.hit(w, px, py, cw - 8, 50, function(_, mx, my)
        local function add(n) local ok, why = call("replicator", d.id, "add", i + w.top * cols, n) if not ok then C.message("Не вийшло", why or "Спробуй ще раз") end C.devices(true) C.draw(w) end
        local l = {}
        for _, n in ipairs {1, 5, 10, 32, 64} do l[#l + 1] = {n .. " шт.  (" .. amount(p.need * n) .. " mB)", function() add(n) end} end
        l[#l + 1] = {"Інша кількість…", function() C.ask {title = p.name, text = "Скільки зробити?", input = "", done = function(t) local n = tonumber(t) if n and n >= 1 then add(n // 1) end end} end}
        local ax, ay = C.at(w, mx, my)
        C.popup(ax, ay, l)
      end)
    end
    -- the queue
    local qx = x + width - side
    v.fill(qx - 8, y - 4, side + 8, height, theme.panel, 1, 10)
    local q = d.queue or {}
    local need = 0
    if d.mode ~= "stopped" and d.need then need = d.need * (1 - (d.progress or 0)) end
    v.text(qx + 6, y + 6, "Черга", theme.text, 16, "bold")
    if #q > 0 or d.mode ~= "stopped" then C.press(w, qx + side - 98, y + 1, 90, 28, "Зупинити", function() call("replicator", d.id, "stop") C.devices(true) C.draw(w) end, theme.title, theme.red) end
    local ry = y + 40
    if d.pattern and d.mode ~= "stopped" then
      v.text(qx + 6, ry, C.fit("Зараз: " .. d.pattern, side - 20, 14, "bold"), theme.green, 14, "bold")
      v.fill(qx + 6, ry + 21, side - 20, 6, theme.field, 1, 3)
      local k = (side - 20) * (d.progress or 0)
      if k >= 6 then v.fill(qx + 6, ry + 21, k, 6, theme.green, 1, 3) end
      ry = ry + 38
    elseif #q == 0 then v.text(qx + 6, ry, "Порожньо", theme.dim, 15) ry = ry + 28 end
    local bottom = y + height - 74
    for i, j in ipairs(q) do
      need = need + j.need * j.left
      if ry + 38 <= bottom then
        v.item(qx + 6, ry + 2, 28, j.id)
        v.text(qx + 42, ry + 7, C.fit(string.format("%d × %s", j.left, j.name), side - 86, 14), theme.text, 14)
        C.press(w, qx + side - 38, ry + 3, 28, 26, "×", function() call("replicator", d.id, "remove", i) C.devices(true) C.draw(w) end, theme.field, theme.red)
        ry = ry + 38
      end
    end
    if need > 0 then
      v.text(qx + 6, bottom + 8, "Треба матерії: " .. amount(need) .. " mB", theme.text, 14)
      local has = d.fluid or 0
      v.text(qx + 6, bottom + 28, "Є в баку: " .. short(has) .. " mB", has < need and theme.accent2 or theme.dim, 14)
      if d.uuSpeed and d.uuSpeed > 0 then v.text(qx + 6, bottom + 48, "Готово через " .. long(need / d.uuSpeed) .. (has < need and ", якщо вистачить" or ""), theme.dim, 14) end
    end
  end

  local function details(d, x, y, width, height)
    C.press(w, x + 14, y + 12, 38, 34, "←", function() w.pick = nil C.draw(w) end, theme.title, theme.text)
    v.clip(x + 60, y, width - 580, 60)
    v.text(x + 66, y + 17, C.fit(d.name, width - 590, 21, "bold"), theme.text, 21, "bold")
    v.clip(x, y, width, height)
    local bx = x + width - 14
    local function tool(text, f, color)
      local tw = math.ceil(v.textWidth(text, 15, "bold")) + 24
      bx = bx - tw
      C.press(w, bx, y + 12, tw, 34, text, f, color or theme.title, theme.text)
      bx = bx - 8
    end
    tool("Прибрати", function() remove(d) end, theme.red)
    tool("Вкладка", function(b, mx, my) move(d, C.at(w, mx, my)) end)
    tool("Назва", function() rename(d) end)
    tool("Охорона", function() watch(d) end)
    tool("Показати", function() show(d) end)

    local part, words = level(d)
    part = part or 0
    local color = paintOf(d, part)
    local src = d.kind == "source"
    if src then
      words = "Виробляє " .. short((d.made or 0) // 0.1 / 10) .. " EU/т" .. (d.out and ", віддає в мережу " .. short(d.out // 0.1 / 10) .. " EU/т" or "")
      if d.unit == "FE" then words = words:gsub("EU", "FE") end
    end
    local left = src and x + 22 or x + 132
    if not src then v.text(x + 22, y + 66, percent(part), color == theme.line and theme.dim or color, 40, "bold") end
    v.text(left, y + 70, words or "", theme.text, 17, src and "bold" or "regular")
    local s, sc = status(d)
    v.text(left, y + 94, C.fit(s, width - (left - x) - (d.kind == "reactor" and d.fuse ~= nil and not w.graph and 280 or 22), 16), sc, 16)
    bar(x + 22, y + 126, width - 44, 14, part, color)
    if d.kind == "reactor" or d.replicator and d.uuSpeed then
      for i, t in ipairs {d.replicator and "Черга" or "Компоненти", "Графік"} do
        local on = (w.graph and 2 or 1) == i
        C.press(w, x + width - 22 - (3 - i) * 124, y + 64, 118, 32, t, function() w.graph = i == 2 C.draw(w) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
      end
      -- stops by itself before something burns through
      if d.fuse ~= nil and d.state == "ok" then
        local fx = x + width - 22 - 242
        if d.tripped then C.press(w, fx, y + 98, 242, 26, "Запустити знову", function() call("setFuse", d.id, "start") C.draw(w) end)
        else
          v.fill(fx, y + 101, 40, 20, d.fuse and theme.accent or theme.line, 1, 10)
          v.circle(fx + (d.fuse and 30 or 10), y + 111, 8, 0xFFFFFF)
          v.text(fx + 50, y + 102, "Аварійна зупинка", theme.text, 14)
          C.hit(w, fx - 4, y + 97, 246, 28, function() call("setFuse", d.id, d.fuse and "off" or "on") C.draw(w) end)
        end
      end
      if not w.graph then (d.replicator and order or parts)(d, x + 22, y + 156, width - 44, height - 168) v.clip(x, y, width, height) return end
    end

    -- the graph: the last half an hour
    local gy, gh = y + 176, math.max(80, height - 346)
    v.fill(x + 22, gy, width - 44, gh, theme.field, 1, 10)
    local gx, gw = x + 70, width - 106
    for i = 0, 4 do
      local ly = gy + gh - 26 - (gh - 42) * i / 4
      v.line(gx, ly, gx + gw, ly, theme.line, 1, 0.7)
      if not src then v.text(gx - 40, ly - 8, i * 25 .. "%", theme.dim, 12) end
    end
    v.text(gx, gy + gh - 20, ({"30 хв тому", "3 год тому", "добу тому"})[w.range], theme.dim, 12)
    v.text(gx + gw - v.textWidth("зараз", 12), gy + gh - 20, "зараз", theme.dim, 12)
    for i, t in ipairs {"30 хв", "3 год", "Доба"} do
      local rx = x + width - 22 - (4 - i) * 66
      v.fill(rx, gy - 26, 60, 22, w.range == i and theme.accent or theme.title, 1, 7)
      C.middle(rx, gy - 26, 60, 22, t, w.range == i and 0xFFFFFF or theme.dim, 13, "bold")
      C.hit(w, rx, gy - 26, 60, 22, function() w.range = i C.draw(w) end)
    end
    local h = call("getHistory", d.id, w.range) or {}
    h[#h] = d.state == "ok" and (src and d.made or part) or h[#h]
    if src then
      -- the highest point of the graph is its full height
      local top = 1
      for i = 1, #h do top = math.max(top, h[i]) end
      for i = 1, #h do if h[i] > 0 then h[i] = h[i] / top end end
      for i = 0, 4 do v.text(gx - 44, gy + gh - 26 - (gh - 42) * i / 4 - 8, short(top * i / 4 // 0.1 / 10), theme.dim, 12) end
    end
    local function at(i) return gx + gw * (i - 1) / 179, gy + gh - 26 - (gh - 42) * h[i] end
    local i = 1
    while i <= #h do
      if h[i] < 0 then i = i + 1 else
        local a = i
        while h[i + 1] and h[i + 1] >= 0 do i = i + 1 end
        if i > a then
          local p = {}
          for k = a, i do p[#p + 1], p[#p + 2] = at(k) end
          local fx, lx = p[1], p[#p - 1]
          p[#p + 1] = lx p[#p + 1] = gy + gh - 26 p[#p + 1] = fx p[#p + 1] = gy + gh - 26
          for k = 1, #p do p[k] = math.floor(p[k] + 0.5) end
          v.polygon(color, 0.22, table.unpack(p))
          for k = a + 1, i do
            local q, b = at(k - 1)
            local c, e = at(k)
            v.line(q, b, c, e, color, 2)
          end
        else local q, b = at(a) v.circle(q, b, 2, color) end
        i = i + 1
      end
    end
    if h[#h] and h[#h] >= 0 then local ex, ey = at(#h) v.circle(ex, ey, 4, color) end

    -- facts
    local facts = {}
    local function fact(n, t) facts[#facts + 1] = {n, t} end
    if d["in"] and d.kind ~= "source" and d.kind ~= "reactor" then fact("Заходить", short(d["in"]) .. " EU/т") end
    if d.out and d.kind ~= "machine" and d.kind ~= "reactor" and not src then fact("Виходить", short(d.out) .. " EU/т") end
    if src and d.top and d.top > 0 then fact("Рекорд", short(d.top // 0.1 / 10) .. " EU/т") end
    if d.output then fact("Виробляє", short(d.output) .. " EU/т") end
    if d.steam and d.steam > 0 then fact("Турбін", tostring(d.steam)) end
    if d.coolant and d.fluidCooled then fact("Охолодження", string.format("%d%%", d.coolant * 100 // 1)) end
    if d.change then fact("Зміна", rate(d.change) .. " " .. d.unit) end
    if d.kind == "machine" and d.tier then fact("Напруга", string.format("рівень %d", d.tier)) end
    if d.fluidMax and (d.max or d.heat) and d.kind ~= "pad" then fact(d.fluidName or "Рідина", short(d.fluid) .. " / " .. short(d.fluidMax) .. " mB") end
    if d.rods then fact("Стрижнів", string.format("%d", d.rods) .. (d.rodsLeft and ", ще " .. long(d.rodsLeft) or "")) end
    if d.matterMade then fact("Зроблено матерії", short(d.matterMade) .. " mB") end
    if d.matterRate and d.matterRate > 0.0005 then fact("За годину", short(d.matterRate * 60) .. " mB") end
    if d.replicator then fact("Енергія", short(d.stored) .. " / " .. short(d.max) .. " EU") end
    if d.need then fact("Треба на 1 шт.", (string.format("%.3f", d.need):gsub("%.?0+$", ""):gsub("%.", ",")) .. " mB") end
    if d.scrap then fact("Прискорювач", short(d.scrap)) end
    if d.size then fact("Розмір", d.size) end
    if d.depth then fact("Глибина", string.format("Y %d", d.depth)) end
    if d.temperature then
      fact("Температура", string.format("%d °C", d.temperature // 1))
      fact("Поле", short(d.shield) .. " / " .. short(d.shieldMax))
      fact("Насичення", short(d.saturation) .. " / " .. short(d.saturationMax))
      if d.fuel + d.spent > 0 then fact("Паливо згоріло", string.format("%.1f%%", d.spent / (d.fuel + d.spent) * 100)) end
      if d.fuelRate and d.fuelRate > 0 then fact("Вистачить на", long(d.fuel / d.fuelRate / 20)) end
    end
    if d.oxygen then fact("Кисень", short(d.oxygen) .. " / " .. short(d.oxygenMax)) end
    if d.spark ~= nil then fact("Іскра", d.spark and "є" or "немає") end
    if d.riders then fact("Пасажирів", tostring(d.riders)) end
    if d.kind == "quarry" then fact("Батарея", short(d.stored) .. " / " .. short(d.max) .. " MJ") end
    if d.radius and d.radius > 0 then fact("Охорона", string.format("%d блоків", d.radius)) end
    if d.progress then fact("Готовність", math.floor(d.progress * 100) .. "%") end
    if d.x then fact("Де", string.format("%d %d %d", d.x, d.y, d.z)) end
    if d.dim and d.dim ~= "overworld" then fact("Вимір", d.dim) end
    fact("Вкладка", d.group)
    local cols = math.max(2, (width - 44) // 200)
    for i, f in ipairs(facts) do
      local fx, fy = x + 24 + (i - 1) % cols * ((width - 44) / cols), gy + gh + 16 + (i - 1) // cols * 54
      v.text(fx, fy, f[1], theme.dim, 14)
      v.text(fx, fy + 19, f[2], theme.text, 17, "bold")
    end
  end

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    height = height - 12
    local d = self:load()
    if d then details(d, x, y, width, height) return end

    if #self.list == 0 then
      C.icon("energy", x + width / 2 - 40, y + height / 2 - 130, 80)
      C.middle(x, y + height / 2 - 30, width, 30, "Тут ще нічого немає", theme.text, 20, "bold")
      for i, t in ipairs {"1. Візьми в руки Зчитувач", "2. Клацни ним по МФСУ, реактору чи іншому блоку", "3. Клацни по цьому монітору"} do C.middle(x, y + height / 2 + 4 + i * 28, width, 24, t, theme.dim, 16) end
      return
    end

    -- tabs
    v.fill(x, y, width, 48, theme.panel)
    local widths, all = {}, 0
    for i, t in ipairs(self.tabs) do widths[i] = math.ceil(v.textWidth(t or "Усі", 16, "bold")) + 30 all = all + widths[i] + 6 end
    local k = math.min(1, (width - 24) / all)
    local tx = x + 12
    for i, t in ipairs(self.tabs) do
      local tw = widths[i] * k
      local on = t == self.tab
      v.fill(tx, y + 8, tw, 32, on and theme.accent or theme.title, 1, 9)
      v.clip(tx, y + 8, tw, 32)
      C.middle(tx, y + 8, tw, 32, t or "Усі", on and 0xFFFFFF or theme.dim, 16, "bold")
      v.clip(x, y, width, height)
      C.hit(self, tx, y + 8, tw, 32, function(b, mx, my)
        if b == 1 and t then local sx, sy = C.at(self, mx, my) C.popup(sx, sy, {{"Перейменувати вкладку", function() renameTab(t) end}}) return end
        self.tab, self.top = t, 0
        C.draw(self)
      end)
      tx = tx + (widths[i] + 6) * k
    end

    local list, stored, max, flow = {}, 0, 0, 0
    local made, given, sources = 0, 0, 0
    for _, e in ipairs(self.list) do
      if not self.tab or e.group == self.tab then
        list[#list + 1] = e
        if e.kind == "source" and e.unit ~= "FE" and e.state == "ok" then made, given, sources = made + (e.made or 0), given + (e.out or 0), sources + 1 end
        if e.kind == "store" and e.unit == "EU" then stored, max, flow = stored + e.stored, max + e.max, flow + net(e) end
      end
    end

    -- all storages together
    local ly = y + 58
    if max > 0 then
      v.text(x + 16, ly + 4, "Разом: " .. short(stored) .. " / " .. short(max) .. " EU", theme.text, 17, "bold")
      local t = flow > 0.05 and "▲ " .. rate(flow) or flow < -0.05 and "▼ " .. rate(-flow) or "без змін"
      v.text(x + width - 16 - v.textWidth(t, 16, "bold"), ly + 4, t, flow > 0.05 and theme.green or flow < -0.05 and theme.accent2 or theme.dim, 16, "bold")
      bar(x + 16, ly + 32, width - 32, 8, stored / max, stored / max < 0.1 and theme.red or theme.green)
      ly = ly + 54
    end

    -- all generators together
    if sources > 0 and (sources > 1 or self.tab) then
      local a, b = "Генератори виробляють: " .. short(made // 0.1 / 10) .. " EU/т", "віддають у мережу: " .. short(given // 0.1 / 10) .. " EU/т"
      v.text(x + 16, ly + 4, a, theme.text, 17, "bold")
      v.text(x + 40 + v.textWidth(a, 17, "bold"), ly + 5, b, given < made * 0.95 - 0.05 and theme.accent2 or theme.green, 16, "bold")
      ly = ly + 36
    end

    local cols = math.max(1, (width - 32 + GAP) // 280)
    local cw = (width - 32 - (cols - 1) * GAP) / cols
    local room = y + height - ly - 6
    local rows = math.ceil(#list / cols)
    local shown = math.max(1, (room + GAP) // (CARD + GAP))
    self.most = math.max(0, rows - shown)
    self.top = math.max(0, math.min(self.top, self.most))
    v.clip(x, ly, width, room + 6)
    for i = self.top * cols + 1, math.min(#list, (self.top + shown + 1) * cols) do
      local e = list[i]
      local cx, cy = x + 16 + (i - 1) % cols * (cw + GAP), ly + ((i - 1) // cols - self.top) * (CARD + GAP)
      local part, words = level(e)
      part = part or 0
      local color = paintOf(e, part)
      v.fill(cx, cy, cw, CARD, theme.title, 1, 11)
      if e.state ~= "ok" or e.kind == "reactor" and part > 0.5 then v.outline(cx, cy, cw, CARD, e.state == "far" and theme.line or theme.red, 2, 11) end
      v.circle(cx + 20, cy + 22, 6, e.state == "ok" and colors[e.kind] or theme.line)
      local p = e.kind == "speaker" and "" or percent(part)
      if e.kind == "source" then p = "" end
      local pw = v.textWidth(p, 18, "bold")
      v.clip(cx + 34, math.max(cy, ly), cw - 60 - pw, CARD)
      v.text(cx + 36, cy + 12, C.fit(e.name, cw - 62 - pw, 16, "bold"), theme.text, 16, "bold")
      v.clip(cx, ly, cw, room + 6)
      v.text(cx + cw - 14 - pw, cy + 11, p, color == theme.line and theme.dim or color, 18, "bold")
      if e.kind == "source" then
        -- what it makes and what the net takes from it
        local u = e.unit == "FE" and " FE/т" or " EU/т"
        v.text(cx + 14, cy + 36, "Виробляє", theme.dim, 13)
        v.text(cx + 14, cy + 52, short((e.made or 0) // 0.1 / 10) .. u, theme.text, 17, "bold")
        v.text(cx + cw / 2 + 6, cy + 36, "Віддає в мережу", theme.dim, 13)
        v.text(cx + cw / 2 + 6, cy + 52, e.out and short(e.out // 0.1 / 10) .. u or "—", theme.text, 17, "bold")
        bar(cx + 14, cy + 79, cw - 28, 6, part, color)
      else v.text(cx + 14, cy + 38, words or "", theme.dim, 14) end
      if e.kind ~= "source" and e.kind ~= "speaker" then bar(cx + 14, cy + 62, cw - 28, 12, part, color) end
      local s, sc = status(e)
      v.text(cx + 14, cy + (e.kind == "source" and 92 or 86), s, sc, e.kind == "source" and 13 or 14)
      v.clip(x, ly, width, room + 6)
      if cy < y + height then
        C.hit(self, cx, cy, cw, math.min(CARD, y + height - cy), function(b, mx, my)
          if b == 1 then offer(e, mx, my) else self.pick = e.id C.draw(self) end
        end)
      end
    end
    if self.most > 0 then v.fill(x + width - 8, ly + room * self.top / rows, 4, room * shown / rows, theme.line, 1, 2) end
    v.clip(x, y, width, height)
  end
  function w:scroll(d) if not self.pick then self.top = self.top - d C.draw(self) end end
  function w:key(k) if k == 259 and self.pick then self.pick = nil C.draw(self) end end
  function w:receive(id) if id then self.pick = id end C.draw(self) end
  w.pick = first
  if v.getMonitor() then w:load() end
  return w
end}
