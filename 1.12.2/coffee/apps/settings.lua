local C = ...
local v, theme, fs, invoke = C.v, C.theme, C.fs, component.invoke

return {name = "Налаштування", color = 0x5B6472, new = function(first)
  local w = {w = 760, h = 540, fixed = true, tab = tonumber(first) or 1, top = 0}

  -- the newest CoffeeOS among all disks, and the disk it can be put on
  local function plan()
    local from, best, to
    for _, d in ipairs(fs.disks()) do
      local n = tonumber(fs.read(d.address, "coffee/version") or "")
      if n and (not best or n > best) and d.readOnly then from, best = d.address, n end
      if not d.readOnly and not to then to = d end
    end
    local boot = computer.getBootAddress()
    if not invoke(boot, "isReadOnly") then to = {address = boot, name = invoke(boot, "getLabel") or boot:sub(1, 4)} end
    local have = to and tonumber(fs.read(to.address, "coffee/version") or "")
    return from, best, to, have
  end

  local function install(from, to)
    w.busy = "Встановлюю, зачекай…"
    C.draw(w)
    for _, n in ipairs {"init.lua", "coffee/version", "coffee/apps"} do
      local ok, why = fs.copy(from, n, to, n)
      if not ok then w.busy = nil C.draw(w) C.message("Не встановилось", why) return end
    end
    w.busy = nil
    pcall(invoke, to, "setLabel", "CoffeeOS")
    pcall(computer.setBootAddress, to)
    C.ask {title = "Готово", text = "CoffeeOS тепер на жорсткому диску, дискету можна вийняти. Перезапустити комп'ютер зараз?", ok = "Так", done = function() C.restart() end}
  end

  local function save(quiet)
    local ok, why = C.saveSettings()
    if not ok then C.message("Не збереглося", why) elseif not quiet then C.refresh() end
  end
  local function switch(x, y, name, note, on, f)
    v.text(x, y, name, theme.text, 16)
    if note then v.text(x, y + 22, note, theme.dim, 13) end
    local sx = x + 470
    v.fill(sx, y, 52, 28, on and theme.accent or theme.line, 1, 14)
    v.circle(sx + (on and 38 or 14), y + 14, 10, 0xFFFFFF)
    C.hit(w, sx - 10, y - 6, 72, 40, f)
  end
  local function flip(k) return function() C.settings[k] = C.settings[k] == "1" and "0" or "1" save() end end

  local pages = {}
  pages[1] = {"Вигляд", function(x, y, width, height)
    v.text(x, y, "Тема", theme.text, 17, "bold")
    for i, t in ipairs {{"dark", "Темна", 0x26242A, 0xF1ECE6}, {"light", "Світла", 0xF7F4F0, 0x2A2624}} do
      local bx, on = x + 90 + (i - 1) * 130, C.settings.theme == t[1]
      v.fill(bx, y - 7, 120, 36, t[3], 1, 10)
      v.outline(bx, y - 7, 120, 36, on and theme.accent or theme.line, on and 3 or 1, 10)
      C.middle(bx, y - 7, 120, 36, t[2], t[4], 16, "bold")
      C.hit(w, bx, y - 7, 120, 36, function() C.settings.theme = t[1] save() end)
    end
    y = y + 50
    v.text(x, y, "Колір", theme.text, 17, "bold")
    for i, a in ipairs(C.accents) do
      local cx = x + 106 + (i - 1) * 44
      if tostring(i) == C.settings.accent then v.circle(cx, y + 11, 19, theme.text, 0.35) end
      v.circle(cx, y + 11, 14, a[1])
      C.hit(w, cx - 20, y - 9, 40, 40, function() C.settings.accent = tostring(i) save() end)
    end
    y = y + 48
    v.text(x, y, "Шпалери", theme.text, 17, "bold")
    local all = {}
    local home = fs.home()
    if home and invoke(home, "isDirectory", "pictures") then
      for _, n in ipairs(invoke(home, "list", "pictures") or {}) do if n:find("%.jpe?g$") or n:find("%.paint$") then all[#all + 1] = {"pictures/" .. n, n:gsub("%.%w+$", "")} end end
    end
    for i, p in ipairs(C.wallpapers) do all[#all + 1] = {tostring(i), p.name} end
    C.press(w, x + 330, y - 8, 212, 34, "Картинка з інтернету", function()
      C.ask {title = "Картинка з інтернету", text = "Встав адресу самої картинки (JPG або PNG):", input = "https://", ok = "Завантажити", done = function(u)
        local ok, why = C.fetch(u, function(p) C.settings.wallpaper = p save() end)
        if ok then C.notify("Завантажую картинку", "Це займе кілька секунд", "settings") else C.message("Не вийшло", why) end
      end}
    end)
    y = y + 34
    local rows = 2
    w.most = math.max(0, math.ceil(#all / 3) - rows)
    w.top = math.max(0, math.min(w.top, w.most))
    for i = w.top * 3 + 1, math.min(#all, (w.top + rows) * 3) do
      local p, k = all[i], i - w.top * 3 - 1
      local px, py = x + k % 3 * 184, y + k // 3 * 122
      if p[1] == C.settings.wallpaper then v.fill(px - 4, py - 4, 180, 104, theme.accent, 1, 6) end
      v.clip(px, py, 172, 96)
      if tonumber(p[1]) then C.picture(px, py, 172, 96, C.wallpapers[tonumber(p[1])])
      elseif p[1] == C.settings.wallpaper then C.anyPicture(px, py, 172, 96, p[1])
      else v.fill(px, py, 172, 96, theme.title) C.icon("picture", px + 62, py + 24, 48) end
      v.clip(px, py, 172, 122)
      v.text(px, py + 100, p[2], theme.dim, 13)
      v.clip()
      C.hit(w, px, py, 172, 116, function(b, mx, my)
        if b == 1 and not tonumber(p[1]) then
          local sx, sy = C.at(w, mx, my)
          C.popup(sx, sy, {{"Відкрити", function() C.openFile(p[1]) end}, {"Видалити", function() if C.settings.wallpaper == p[1] then C.settings.wallpaper = "1" end invoke(home, "remove", p[1]) save() end, red = true}})
          return
        end
        C.settings.wallpaper = p[1] save()
      end)
    end
    if select(2, C.monitor("mod")) ~= "1.12.2" then v.text(x, y + 250, "Або перетягни картинку мишкою у вікно гри, поки відкритий монітор", theme.dim, 13) end
  end}
  pages[2] = {"Віджети", function(x, y)
    v.text(x, y, "Картки праворуч на робочому столі", theme.dim, 15)
    for i, t in ipairs {{"wclock", "Годинник і дата"}, {"wweather", "Погода й час у світі"}, {"wtodo", "Список справ", "Коли програму встановлено"}, {"wenergy", "Вироблення енергії", "Вітряки, реактор, стрижні й заряд; потрібні прив'язані пристрої"}, {"wnote", "Нотатка-стікер", "Клацни по ній, щоб змінити текст"}} do
      switch(x, y + 40 + (i - 1) * 62, t[2], t[3], C.settings[t[1]] == "1", flip(t[1]))
    end
  end}
  pages[3] = {"Безпека", function(x, y)
    local has = C.settings.pass ~= nil
    v.text(x, y, "Пароль при ввімкненні", theme.text, 17, "bold")
    v.text(x, y + 28, has and "Пароль встановлено" or "Зараз комп'ютер відкритий для всіх", theme.dim, 15)
    local function new()
      C.ask {title = "Новий пароль", text = "Придумай пароль для гри. Не вводь тут справжній пароль від пошти чи інших сайтів: інші гравці бачать екран.", input = "", done = function(a)
        if a == "" then return end
        C.ask {title = "Ще раз", text = "Повтори пароль:", input = "", done = function(b)
          if a ~= b then C.message("Не збігається", "Паролі різні, спробуй ще раз") return end
          local ok, why = C.setPassword(a)
          C.draw(w)
          if ok then C.notify("Пароль встановлено", "Заблокувати можна з меню", "settings") else C.message("Не збереглося", why) end
        end}
      end}
    end
    local function ask(f) C.ask {title = "Поточний пароль", text = "Введи поточний пароль:", input = "", done = function(t) if C.passRight(t) then f() else C.message("Неправильно", "Пароль не той") end end} end
    if has then
      C.press(w, x, y + 62, 150, 36, "Змінити", function() ask(new) end)
      C.press(w, x + 160, y + 62, 150, 36, "Прибрати", function() ask(function() C.setPassword(nil) C.draw(w) end) end, theme.title)
      C.press(w, x + 320, y + 62, 170, 36, "Заблокувати зараз", function() C.lock() end, theme.title)
    else
      C.press(w, x, y + 62, 190, 36, "Встановити пароль", new)
      C.press(w, x + 200, y + 62, 180, 36, "Заблокувати зараз", function() C.lock() end, theme.title)
    end
    v.text(x, y + 116, "Це захист від друзів, а не від зломщика: якщо вийняти диск, файли прочитають.", theme.dim, 13)
    v.text(x, y + 134, "Забув пароль — видали на диску файл coffee/settings.txt з іншого комп'ютера.", theme.dim, 13)
    switch(x, y + 180, "Сповіщення в чат гри", "Їх бачить лише той, хто прив'язав пристрій", C.monitor("chat"), function() C.monitor("chat", not C.monitor("chat")) C.draw(w) end)
    v.text(x, y + 246, "Блокувати екран, коли ніхто не користується", theme.text, 16)
    v.text(x, y + 268, "Не блокується, поки грає радіо або відео", theme.dim, 13)
    for i, t in ipairs {{"0", "Ніколи"}, {"5", "5 хв"}, {"15", "15 хв"}, {"30", "30 хв"}} do
      local on = C.settings.idle == t[1]
      C.press(w, x + (i - 1) * 108, y + 294, 100, 34, t[2], function() C.settings.idle = t[1] save() end, not on and theme.title or nil)
    end
  end}
  pages[4] = {"Система", function(x, y)
    switch(x, y, "Звуки системи", nil, C.settings.sound == "1", flip("sound"))
    y = y + 46
    -- how far the radio and the pages are heard; the monitor itself remembers it
    local far = C.monitor("reach") or 40
    local function reach(n) C.monitor("reach", math.floor(math.max(5, math.min(500, n)))) C.draw(w) end
    -- near distances get more room on the slider than far ones
    local function step(n) return n < 50 and 5 or n < 100 and 10 or 25 end
    v.text(x, y, "Звук чути на " .. math.floor(far) .. " блоків", theme.text, 16)
    v.text(x, y + 22, "Радіо, відео й сайти: від монітора і від кожної колонки", theme.dim, 13)
    C.press(w, x, y + 46, 36, 30, "−", function() reach(far - step(far - 1)) end, theme.title)
    local bx, bw = x + 54, 390
    v.fill(bx, y + 58, bw, 6, theme.line, 1, 3)
    local part = math.log(far / 5) / math.log(100)
    if part * bw > 6 then v.fill(bx, y + 58, bw * part, 6, theme.accent2, 1, 3) end
    v.circle(bx + bw * part, y + 61, 9, theme.accent2)
    C.hit(w, bx - 8, y + 44, bw + 16, 34, function(_, mx) local n = 5 * 100 ^ math.max(0, math.min(1, (mx - bx) / bw)) local s = step(n) reach(math.floor(n / s + 0.5) * s) end)
    C.press(w, bx + bw + 18, y + 46, 36, 30, "+", function() reach(far + step(far)) end, theme.title)
    y = y + 100
    -- every player has a browser of his own, so this is about the one who looks now
    local who, b = C.user() or "", C.browser
    if (not b or b.who ~= who) and w.asked ~= who then w.asked = who C.monitor("browser", who) end
    if b and b.who ~= who then b = nil end
    v.text(x, y, "Браузер на твоєму комп'ютері", theme.text, 16)
    v.text(x, y + 22, b and b.now == "" and "Не знайдено ні Edge, ні Chrome" or "Через нього працюють сайти й радіо. Входи на сайти в кожного свої", theme.dim, 13)
    local kinds = {{"edge", "Edge"}, {"chrome", "Chrome"}}
    if b and ("," .. b.all .. ","):find(",own,", 1, true) then kinds[3] = {"own", "Вбудований"} end
    for i, t in ipairs(kinds) do
      local bx, have, on = x + (i - 1) * 130, b and ("," .. b.all .. ","):find("," .. t[1] .. ",", 1, true), b and b.now == t[1]
      v.fill(bx, y + 46, 120, 36, on and theme.accent or theme.title, have and 1 or 0.4, 10)
      C.middle(bx, y + 46, 120, 36, t[2], on and 0xFFFFFF or have and theme.text or theme.dim, 16, "bold")
      C.hit(w, bx, y + 46, 120, 36, function()
        if on or not b then return elseif not have then C.message(t[2], "Цього браузера немає на твоєму комп'ютері") return end
        C.monitor("browser", who, t[1])
        C.notify("Перемикаю на " .. t[2], "Відкриті сторінки завантажаться заново", "settings")
      end)
    end
    y = y + 112
    v.text(x, y, "CoffeeOS", theme.text, 17, "bold")
    local from, best, to, have = plan()
    local text, act = nil, nil
    if not to then text = "Встав жорсткий диск, щоб встановити CoffeeOS на нього"
    elseif not have and from then text, act = "CoffeeOS працює з дискети. Можна встановити її на «" .. to.name .. "»", "Встановити"
    elseif from and best > (have or 0) then text, act = "На дискеті є новіша версія: " .. best, "Оновити"
    else text = "CoffeeOS " .. (have or C.version) .. " встановлена на «" .. to.name .. "»" end
    v.text(x, y + 30, text, theme.dim, 15)
    if w.busy then v.text(x, y + 66, w.busy, theme.accent2, 17, "bold")
    elseif act then
      C.press(w, x, y + 58, 150, 36, act, function()
        if not have and invoke(to.address, "exists", "init.lua") then
          C.ask {title = "Диск не порожній", text = "На «" .. to.name .. "» вже є інша система. CoffeeOS замінить її завантажувач, решта файлів лишиться. Продовжити?", ok = "Так", danger = true, done = function() install(from, to.address) end}
        else install(from, to.address) end
      end)
    end
  end}

  pages[5] = {"Оновлення", function(x, y, width)
    local up = C.update
    local disk, card = up.disk(), up.card()
    v.text(x, y, "CoffeeOS " .. string.format("%.2f", up.have()), theme.text, 22, "bold")
    C.press(w, x + width - 150, y - 2, 140, 34, "Що нового", function() C.open("news") end, theme.title, theme.text)
    local l = up.latest
    local text, color = "Нові версії приходять з GitHub, без заміни мода", theme.dim
    if up.done then text, color = "Готово, стоїть версія " .. up.done .. ". Перезапусти комп'ютер", theme.green
    elseif up.note then text, color = up.note, up.state == "busy" and theme.accent2 or theme.red
    elseif not disk then text = "Спершу встанови CoffeeOS на жорсткий диск у вкладці «Система»"
    elseif not card then text = "Постав у комп'ютер інтернет-карту OpenComputers"
    elseif up.needs then text, color = "Версії " .. l.version .. " потрібен мод Coffee PC " .. up.needs .. " або новіший", theme.accent2
    elseif up.ready then text, color = "Є версія " .. l.version, theme.accent2
    elseif l then text, color = "Це найновіша версія", theme.green end
    v.text(x, y + 34, text, color, 15)
    y = y + 72
    if up.state == "busy" then
      v.fill(x, y + 14, 500, 8, theme.line, 1, 4)
      local n = 500 * math.min(1, up.part or 0)
      if n >= 8 then v.fill(x, y + 14, n, 8, theme.accent2, 1, 4) end
    elseif up.done then C.press(w, x, y, 170, 36, "Перезапустити", function() C.restart() end)
    elseif disk and card then
      if up.ready then C.press(w, x, y, 170, 36, "Оновити", up.start) else C.press(w, x, y, 220, 36, "Перевірити оновлення", function() up.check() end) end
    end
    local was = up.state ~= "busy" and not up.done and up.before()
    if was and was ~= up.have() then
      C.press(w, x + 236, y, 200, 36, "Повернути " .. string.format("%.2f", was), function()
        C.ask {title = "Повернути версію " .. was .. "?", text = "Нотатки, налаштування й програми лишаться на місці.", ok = "Так", done = up.back}
      end, theme.title, theme.text)
    end
    y = y + 62
    if l and #l.news > 0 then
      v.text(x, y, "Що нового у " .. l.version, theme.text, 17, "bold")
      for i, n in ipairs(l.news) do
        if i > 8 then break end
        v.circle(x + 5, y + 16 + i * 26, 3, theme.accent2)
        v.text(x + 18, y + 6 + i * 26, n, theme.dim, 15)
      end
    end
  end}

  -- everything on the disk but the system itself
  local SYSTEM = {["init.lua"] = true, ["coffee/apps"] = true, ["coffee/version"] = true, ["coffee/new"] = true, ["coffee/old"] = true, ["coffee/bin"] = true, ["coffee/bin.txt"] = true, ["coffee-backup"] = true}
  local COPY = "coffee-backup/"
  local function mine(d, dir, l, pictures)
    for _, n in ipairs(invoke(d, "list", dir == "" and "/" or dir) or {}) do
      local p = (dir == "" and "" or dir .. "/") .. n:gsub("/$", "")
      if SYSTEM[p] or p == "pictures" and not pictures then
      elseif n:sub(-1) == "/" then mine(d, p, l, pictures)
      else l[#l + 1] = {p, invoke(d, "size", p) or 0} end
    end
    return l
  end
  local function room(n) return n < 1048576 and n // 1024 + 1 .. " КБ" or string.format("%.1f МБ", n / 1048576) end
  local function backup(to, l)
    local d = fs.home()
    if invoke(to.address, "exists", "coffee-backup") then invoke(to.address, "remove", "coffee-backup") end
    for _, q in ipairs(l) do
      local ok, why
      -- the password stays at home
      if q[1] == "coffee/settings.txt" then ok, why = fs.write(to.address, COPY .. q[1], ((fs.read(d, q[1]) or ""):gsub("pass=[^\n]*\n?", "")))
      else ok, why = fs.copy(d, q[1], to.address, COPY .. q[1]) end
      if not ok then invoke(to.address, "remove", "coffee-backup") C.message("Копія не вийшла", why or "Диск не дозволив") return end
    end
    fs.write(to.address, COPY .. "info", string.format("%d\n%s\n%d", #l, C.version, os.time() // 1))
    if to.name:find("^Диск ") or to.name:find("^Дискета ") then pcall(invoke, to.address, "setLabel", "Копія CoffeeOS") end
    C.notify("Копія готова", "Файлів: " .. #l .. ", на «" .. to.name .. "»", "settings")
    C.draw(w)
  end
  local function restore(from)
    local ok, l, why = true, mine(from.address, "coffee-backup", {}, true)
    local pass = C.settings.pass
    for _, q in ipairs(l) do
      local p = q[1]:sub(#COPY + 1)
      if p ~= "info" and ok then ok, why = fs.copy(from.address, q[1], fs.home(), p) end
    end
    if pass then local t = fs.read(fs.home(), "coffee/settings.txt") or "" fs.write(fs.home(), "coffee/settings.txt", t .. "pass=" .. pass .. "\n") end
    if not ok then C.message("Відновилося не все", why or "Диск не дозволив") return end
    C.ask {title = "Готово", text = "Файли повернулись на місце. Щоб побачити їх, комп'ютер треба перезапустити. Зробити це зараз?", ok = "Так", done = function() C.restart() end}
  end
  pages[6] = {"Копія", function(x, y, width)
    v.text(x, y, "Резервна копія", theme.text, 22, "bold")
    v.text(x, y + 32, "Налаштування, стіл, нотатки, станції, правила сортувальника,", theme.dim, 14)
    v.text(x, y + 50, "документи й моделі. Зламався комп'ютер: відновиш з диска за хвилину.", theme.dim, 14)
    local home = fs.home()
    if not home then v.text(x, y + 90, "Спершу встанови CoffeeOS на жорсткий диск", theme.red, 15) return end
    switch(x, y + 88, "Картинки теж", "Вони займають найбільше місця", w.pictures, function() w.pictures = not w.pictures C.draw(w) end)
    local l, all = mine(home, "", {}, w.pictures), 0
    for _, q in ipairs(l) do all = all + q[2] + 512 end
    v.text(x, y + 142, "Файлів: " .. #l .. ", " .. room(all), theme.text, 15)
    y = y + 176
    local any
    for _, d in ipairs(fs.disks()) do
      if d.address ~= home and not d.readOnly and y < 520 then
        any = true
        local info = fs.read(d.address, COPY .. "info")
        local have = info and tonumber(info:match("^%d+"))
        v.fill(x, y, width - 14, 64, theme.title, 1, 12)
        C.icon("floppy", x + 14, y + 18, 28)
        v.text(x + 54, y + 12, C.fit(d.name, 200, 16, "bold"), theme.text, 16, "bold")
        local free = invoke(d.address, "spaceTotal") - invoke(d.address, "spaceUsed") + (have and all or 0)
        v.text(x + 54, y + 34, have and "Є копія, файлів: " .. have or free < all and "Замало місця: " .. room(free) or "Вільно " .. room(free), not have and free < all and theme.red or theme.dim, 13)
        local bx = x + width - 24
        if have then
          C.press(w, bx - 118, y + 15, 118, 34, "Відновити", function() C.ask {title = "Відновити з копії?", text = "Файли з такими самими назвами на комп'ютері заміняться тими, що в копії.", ok = "Відновити", done = function() restore(d) end} end, theme.window, theme.text)
          bx = bx - 126
        end
        if free >= all then C.press(w, bx - 118, y + 15, 118, 34, have and "Оновити" or "Зберегти", function() backup(d, l) end) end
        y = y + 74
      end
    end
    if not any then
      v.text(x, y, "Встав у комп'ютер порожню дискету OpenComputers", theme.accent2, 16)
      v.text(x, y + 24, "або другий жорсткий диск, і він з'явиться тут", theme.dim, 14)
    end
  end}

  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y, 166, height - 12, theme.panel)
    for i, p in ipairs(pages) do
      local ry = y + 14 + (i - 1) * 46
      if i == self.tab then v.fill(x + 10, ry, 146, 40, theme.accent, 1, 10) end
      v.text(x + 26, ry + 10, p[1], i == self.tab and 0xFFFFFF or theme.text, 16, i == self.tab and "bold" or "regular")
      C.hit(self, x + 10, ry, 146, 40, function() self.tab, self.top = i, 0 C.draw(self) end)
    end
    v.clip(x + 166, y, width - 166, height - 12)
    pages[self.tab][2](x + 190, y + 24, width - 210, height)
  end
  function w:scroll(d) if self.tab == 1 then self.top = self.top - d C.draw(self) end end
  function w:receive(n) if tonumber(n) then self.tab = tonumber(n) C.draw(self) end end
  return w
end}
