local C = ...
local component, unicode = component, unicode
local v, theme, fs = C.v, C.theme, C.fs
local invoke = component.invoke
local floor, max, min = math.floor, math.max, math.min

-- a sheet in points, the same on the screen and on paper
local W, H, EDGE = 720, 1000, 64
local PIC = "\1" -- stands in the text where a picture is
local FONTS = {{"regular", "Звичайний"}, {"serif", "Книжковий"}, {"hand", "Від руки"}, {"mono", "Друкарський"}}
local BOLD = {regular = "bold", serif = "serifbold"}
local SIZES = {14, 18, 22, 28, 36, 48, 64, 84}
local INKS = {0x2A211B, 0x8A8478, 0xB5382E, 0xD9822B, 0xC9A227, 0x3E8E4A, 0x2F6DB5, 0x7A4CB0, 0xC4568F, 0xFFFFFF}
local PAPERS = {{0xFBF6EA, "Кремовий"}, {0xFFFFFF, "Білий"}, {0xE9D9B8, "Старий"}, {0xDDEBF7, "Блакитний"}, {0xF9E1E7, "Рожевий"}, {0x24303A, "Темний"}}
local FRAMES = {{"", "Без рамки"}, {"line", "Лінія"}, {"double", "Подвійна"}, {"corner", "Кутики"}}
local SIGNS = {
  {"Серце", "r=D8453A,p=F28B82|.rr.rr./rpprrrr/rprrrrr/rrrrrrr/.rrrrr./..rrr../...r..."},
  {"Зірка", "y=F2B72E,w=FFE08A|....y..../....y..../...ywy.../yyyywyyyy/.yywwwyy./..ywwwy../..yyyyy../.yyy.yyy./.y.....y."},
  {"Чашка", "b=6B4226,w=F3EAD9,s=C9BFAE|..s.s..../...s.s.../wwwwwww../wbbbbbwww/wwwwwww.w/wwwwwwwww/wwwwwww../.wwwww.../sssssssss"},
  {"Стрілка", "g=2F6DB5|.....g.../.....gg../ggggggggg/ggggggggg/.....gg../.....g..."},
  {"Увага", "y=F2B72E,k=2A211B|....y..../...yyy.../...yky.../..yykyy../..yykyy../.yyyyyyy./.yyykyyy./yyyyyyyyy"},
  {"Галочка", "g=3E8E4A|........g/.......gg/......gg./g....gg../gg..gg.../.gggg..../..gg....."},
  {"Ялинка", "g=2F8F4A,l=4FB96A,b=7A4A28,y=F2C53C|....y..../....g..../...glg.../..gglgg../...glg.../..glggg../.gglgggg./....b..../....b...."},
}
local TEMPLATES = {
  {"Порожній аркуш", {{"", "l", {}}}},
  {"Оголошення", {{"Оголошення", "c", {size = 64, bold = true, ink = 0xB5382E}}, {"", "c", {}}, {"Зникла вівця. Рожева.", "c", {size = 28}}, {"Хто бачив, пишіть у чат. Винагорода: два алмази.", "c", {size = 28}}, {"", "c", {}}, {"Міша", "r", {size = 36, font = "hand"}}}, "double"},
  {"Вивіска", {{"", "c", {size = 84}}, {"Склад", "c", {size = 84, bold = true}}, {"не заходити без каски", "c", {size = 28}}}, "line"},
  {"Лист", {{"Привіт!", "l", {size = 36, font = "hand"}}, {"", "l", {size = 28, font = "hand"}}, {"Пишу тобі з бази. Реактор ще цілий.", "l", {size = 28, font = "hand"}}, {"", "l", {size = 28, font = "hand"}}, {"До зустрічі", "r", {size = 28, font = "hand"}}}},
  {"Список", {{"Що зробити", "l", {size = 48, bold = true}}, {"•  накопати заліза", "l", {size = 22}}, {"•  добудувати дах", "l", {size = 22}}, {"•  нагодувати кота", "l", {size = 22}}}},
  {"Правила", {{"Правила дому", "c", {size = 48, bold = true, font = "serif"}}, {"", "l", {font = "serif"}}, {"1.  Двері зачиняй: заходять кріпери.", "l", {size = 22, font = "serif"}}, {"2.  Узяв зі скрині, поклади назад.", "l", {size = 22, font = "serif"}}, {"3.  Реактор без господаря не чіпай.", "l", {size = 22, font = "serif"}}}, "corner"},
}

-- a look of letters is kept as a word such as "serif,1,22,2A211B,0", so that letters only hold its name
local looks = {}
local function look(t)
  local k = string.format("%s,%d,%d,%06X,%d", t.font or "regular", t.bold and 1 or 0, t.size or 18, t.ink or INKS[1], t.under and 1 or 0)
  if not looks[k] then looks[k] = {font = t.font or "regular", bold = t.bold or false, size = t.size or 18, ink = t.ink or INKS[1], under = t.under or false, key = k} looks[k].face = looks[k].bold and BOLD[looks[k].font] or looks[k].font end
  return looks[k]
end
local function known(k)
  local f, b, z, c, u = k:match("^(%a+),(%d),(%d+),(%x+),(%d)$")
  return look {font = f and (f == "regular" or BOLD[f] or f == "hand" or f == "mono") and f or "regular", bold = b == "1", size = max(8, min(120, tonumber(z) or 18)), ink = tonumber(c or "", 16), under = u == "1"}
end
local wide = {}
local function width(ch, l) local k = l.face .. ch local n = wide[k] if not n then n = v.textWidth(ch, 100, l.face) / 100 wide[k] = n end return n * l.size end

return {name = "Редактор", color = 0x5F8FC9, new = function(arg)
  local w = {w = 1120, h = 690, least = {940, 480}, every = 2, top = 0, now = look {}, copies = 1}
  local D -- the document: paragraphs, each with letters t, their looks s, pictures by place, and its side
  local at, mark, chosen = {1, 0}, nil, nil
  local lines, dirty, past, changed = {}, true, {}, false
  local function para(side) return {t = {}, s = {}, side = side or "l", e = w.now} end
  local function letters(s) local l = {} for _, c in utf8.codes(s, true) do l[#l + 1] = utf8.char(c) end return l end
  local function template(q)
    D = {paper = PAPERS[1][1], frame = q[3] or "", name = "", p = {}}
    for _, a in ipairs(q[2]) do
      local p, l = para(a[2]), look(a[3])
      p.t, p.e = letters(a[1]), l
      for i = 1, #p.t do p.s[i] = l end
      D.p[#D.p + 1] = p
    end
    at, mark, chosen, dirty, past, w.top = {#D.p, #D.p[#D.p].t}, nil, nil, true, {}, 0
    w.now = D.p[#D.p].e
  end
  template(TEMPLATES[1])
  local function snap()
    local d = {paper = D.paper, frame = D.frame, name = D.name, p = {}}
    for i, p in ipairs(D.p) do local q = {t = {table.unpack(p.t)}, s = {table.unpack(p.s)}, side = p.side, e = p.e} for k, x in pairs(p.pics or {}) do q.pics = q.pics or {} q.pics[k] = x end d.p[i] = q end
    return {d, {at[1], at[2]}}
  end
  -- typing one letter after another is one step back
  local function save(kind)
    if kind and kind == w.kind and computer.uptime() - (w.savedAt or 0) < 2 then w.savedAt = computer.uptime() return end
    w.kind, w.savedAt = kind, computer.uptime()
    past[#past + 1] = snap()
    if #past > 40 then table.remove(past, 1) end
  end
  local function touch() dirty, changed = true, true end

  -- ---------------------------------------------------------------- where every letter stands

  local function size(p, i) if p.t[i] == PIC then return p.s[i].w, p.s[i].h end return width(p.t[i], p.s[i]), p.s[i].size * 1.3 end
  local function settle()
    if not dirty then return end
    dirty = false
    lines = {}
    local y, page, room = EDGE, 1, W - 2 * EDGE
    for n, p in ipairs(D.p) do
      local i = 0
      repeat
        -- as many letters as fit, broken after a space
        local from, x, h, cut, cx, ch = i, 0, 0, nil, 0, 0
        while i < #p.t do
          local lw, lh = size(p, i + 1)
          if x + lw > room and i > from then
            if cut and p.t[i + 1] ~= " " then i, x, h = cut, cx, ch end
            break
          end
          i, x, h = i + 1, x + lw, max(h, lh)
          if p.t[i] == " " or p.t[i] == PIC then cut, cx, ch = i, x, h end
        end
        if i == from then h = p.e.size * 1.3 end
        if y + h > H - EDGE and y > EDGE then y, page = EDGE, page + 1 end
        local solid = x
        local e = i
        while e > from and p.t[e] == " " do solid = solid - width(" ", p.s[e]) e = e - 1 end
        lines[#lines + 1] = {n = n, a = from, b = i, x = EDGE + (p.side == "c" and (room - solid) / 2 or p.side == "r" and room - solid or 0), y = y, h = h, page = page, last = i >= #p.t}
        y = y + h
      until i >= #p.t
    end
    w.pages = page
  end
  local function lineOf(c)
    settle()
    for i, l in ipairs(lines) do if l.n == c[1] and c[2] >= l.a and (c[2] < l.b or l.last) then return i, l end end
    return #lines, lines[#lines]
  end
  local function xOf(l, i) local p, x = D.p[l.n], l.x for k = l.a + 1, i do x = x + (size(p, k)) end return x end
  local function near(l, x)
    local p, q = D.p[l.n], l.x
    for i = l.a + 1, l.b do
      local lw = size(p, i)
      if x < q + lw / 2 then return {l.n, i - 1} end
      q = q + lw
    end
    return {l.n, l.last and l.b or max(l.a, l.b - 1)}
  end
  local function before(a, b) return a[1] < b[1] or a[1] == b[1] and a[2] < b[2] end
  local function range() if mark and (mark[1] ~= at[1] or mark[2] ~= at[2]) then if before(mark, at) then return mark, at end return at, mark end end

  -- ---------------------------------------------------------------- changing it

  local function cut(a, b)
    local p, q = D.p[a[1]], D.p[b[1]]
    local t, s = {table.unpack(p.t, 1, a[2])}, {table.unpack(p.s, 1, a[2])}
    for i = b[2] + 1, #q.t do t[#t + 1], s[#s + 1] = q.t[i], q.s[i] end
    p.t, p.s = t, s
    for _ = a[1] + 1, b[1] do table.remove(D.p, a[1] + 1) end
    at, mark, chosen = {a[1], a[2]}, nil, nil
    touch()
  end
  local function wipe() local a, b = range() if a then cut({a[1], a[2]}, {b[1], b[2]}) return true end mark = nil end
  local function put(ch, s)
    local p = D.p[at[1]]
    table.insert(p.t, at[2] + 1, ch)
    table.insert(p.s, at[2] + 1, s)
    at[2] = at[2] + 1
    if ch ~= PIC then p.e = s end
    touch()
  end
  local function split()
    local p = D.p[at[1]]
    local q = {t = {table.unpack(p.t, at[2] + 1)}, s = {table.unpack(p.s, at[2] + 1)}, side = p.side, e = w.now}
    p.t, p.s = {table.unpack(p.t, 1, at[2])}, {table.unpack(p.s, 1, at[2])}
    table.insert(D.p, at[1] + 1, q)
    at = {at[1] + 1, 0}
    touch()
  end
  local function follow() local p = D.p[at[1]] local s = at[2] > 0 and p.s[at[2]] or p.s[1] if s and s.key then w.now = s elseif #p.t == 0 then w.now = p.e end end
  -- how the chosen letters look, or the next ones
  local function dress(k, x)
    local function with(l) local t = {font = l.font, bold = l.bold, size = l.size, ink = l.ink, under = l.under} t[k] = x return look(t) end
    local a, b = range()
    if a then
      save()
      for n = a[1], b[1] do local p = D.p[n] for i = n == a[1] and a[2] + 1 or 1, n == b[1] and b[2] or #p.t do if p.s[i].key then p.s[i] = with(p.s[i]) end end if n > a[1] or #p.t == 0 then p.e = with(p.e) end end
      touch()
    end
    w.now = with(w.now)
    local p = D.p[at[1]]
    if #p.t == 0 then p.e = w.now touch() end
  end
  local function side(s) save() local a, b = range() for n = a and a[1] or at[1], b and b[1] or at[1] do D.p[n].side = s end touch() end
  local function picture(o) save() wipe() put(PIC, o) chosen = {at[1], at[2]} C.draw(w) end
  local function insert(name, most)
    most = most or 420
    local d = fs.read(fs.home(), name)
    if not d then return end
    local a, b = 832, 450
    if name:find("%.jpe?g$") then
      local i = 3
      while i < #d - 9 and d:byte(i) == 0xFF do
        local m = d:byte(i + 1)
        if m >= 0xC0 and m <= 0xCF and m ~= 0xC4 and m ~= 0xC8 and m ~= 0xCC then a, b = d:byte(i + 7) * 256 + d:byte(i + 8), d:byte(i + 5) * 256 + d:byte(i + 6) break end
        i = i + 2 + d:byte(i + 2) * 256 + d:byte(i + 3)
      end
    end
    local k = min(most / a, (most == 420 and 420 or 860) / b)
    picture {pic = name, w = a * k // 1, h = b * k // 1}
  end

  local function text(a, b)
    local t = {}
    for n = a[1], b[1] do local p, l = D.p[n], {} for i = n == a[1] and a[2] + 1 or 1, n == b[1] and b[2] or #p.t do if p.t[i] ~= PIC then l[#l + 1] = p.t[i] end end t[#t + 1] = table.concat(l) end
    return table.concat(t, "\n")
  end

  -- ---------------------------------------------------------------- files: a line for the sheet, then a line for each paragraph

  local function encode()
    local function safe(s) return (s:gsub("[\\\t\n{}]", function(c) return string.format("\\%02x", c:byte()) end)) end
    local t = {string.format("CoffeePage 1\t%06X\t%s", D.paper, D.frame)}
    for _, p in ipairs(D.p) do
      local l, was = {p.side, "\t", p.e.key, "\t"}, nil
      for i, ch in ipairs(p.t) do
        local s = p.s[i]
        if ch == PIC then l[#l + 1] = string.format("{=%s|%d|%d}", safe((s.pic or s.item or "") .. "|" .. (s.pic and "p" or s.item and "i" or "s") .. "|" .. (s.sign or 0)), s.w // 1, s.h // 1) was = nil
        else if s ~= was then l[#l + 1] = "{" .. s.key .. "}" was = s end l[#l + 1] = safe(ch) end
      end
      t[#t + 1] = table.concat(l)
    end
    return table.concat(t, "\n")
  end
  local function decode(s)
    local first, rest = s:match("^([^\n]*)\n(.*)$")
    local paper, frame = (first or ""):match("^CoffeePage 1\t(%x+)\t(%a*)")
    if not paper then return false end
    local function plain(q) return (q:gsub("\\(%x%x)", function(x) return string.char(tonumber(x, 16)) end)) end
    D = {paper = tonumber(paper, 16), frame = frame, name = D and D.name or "", p = {}}
    for l in (rest .. "\n"):gmatch("([^\n]*)\n") do
      local sd, e, body = l:match("^(%a)\t([^\t]*)\t(.*)$")
      if sd then
        local p, now = para(sd), known(e)
        p.e = now
        local i = 1
        while i <= #body do
          local tag, stop = body:match("^{([^}]*)}()", i)
          if tag then
            i = stop
            local q = tag:match("^=(.*)$")
            if q then
              local n, kind, sign, pw, ph = plain(q):match("^(.*)|(%a)|(%d+)|(%d+)|(%d+)$")
              if n then p.t[#p.t + 1], p.s[#p.s + 1] = PIC, {pic = kind == "p" and n or nil, item = kind == "i" and n or nil, sign = kind == "s" and max(1, min(#SIGNS, tonumber(sign))) or nil, w = max(8, min(592, tonumber(pw))), h = max(8, min(860, tonumber(ph)))} end
            else now = known(tag) end
          else
            local stop2 = body:find("{", i, true) or #body + 1
            for _, ch in ipairs(letters(plain(body:sub(i, stop2 - 1)))) do p.t[#p.t + 1], p.s[#p.s + 1] = ch, now end
            i = stop2
          end
        end
        D.p[#D.p + 1] = p
      end
    end
    if #D.p == 0 then D.p[1] = para() end
    at, mark, chosen, dirty, past, changed, w.top = {1, 0}, nil, nil, true, {}, false, 0
    follow()
    return true
  end
  local function open(path) local s = fs.read(fs.home(), path) if s and decode(s) then D.name = path:match("([^/]*)%.page$") or "" C.title(w, D.name .. " — Редактор") else C.message("Не відкрилось", "Це не документ цієї програми") end C.draw(w) end
  -- a file on a sheet of its own
  local function lay(path)
    template(TEMPLATES[1])
    D.name = path:match("([^/]*)%.[^.]*$") or path
    if path:find("%.paint$") or path:find("%.jpe?g$") then
      D.p[1].side = "c"
      insert(path, W - 2 * EDGE)
    else
      local s = fs.read(fs.home(), path) or ""
      for i, ch in ipairs(letters((s:gsub("\r", ""):gsub("\t", "    ")))) do
        if i > 20000 then C.notify("Редактор", "Файл довгий, узято лише початок", "printer") break end
        if ch == "\n" then split() elseif ch:byte() >= 32 then put(ch, w.now) end
      end
      at, w.top = {1, 0}, 0
    end
    chosen, mark, past, changed, dirty = nil, nil, {}, false, true
    C.title(w, D.name .. " — Редактор")
    C.draw(w)
  end
  function w:receive(a)
    if type(a) ~= "table" or not a.path then return end
    local f = a.print and not a.path:find("%.page$") and lay or open
    if a.print and changed then C.ask {title = "Друкувати", text = "Незбережений текст у «Редакторі» зникне. Продовжити?", ok = "Так", done = function() f(a.path) end} else f(a.path) end
  end

  -- ---------------------------------------------------------------- drawing: on the screen with a scale, on paper as it is

  local function mix(a, b, k) local r = 0 for i = 0, 16, 8 do r = r | floor((a >> i & 255) * (1 - k) + (b >> i & 255) * k) << i end return r end
  local function sheet(n, ox, oy, k, onPaper)
    v.fill(ox, oy, W * k, H * k, D.paper)
    local ink = (D.paper >> 8 & 255) < 90 and 0xE8E0D0 or 0x6B5A46
    if D.frame == "line" or D.frame == "double" then v.outline(ox + 26 * k, oy + 26 * k, (W - 52) * k, (H - 52) * k, ink, max(1, 3 * k // 1)) end
    if D.frame == "double" then v.outline(ox + 35 * k, oy + 35 * k, (W - 70) * k, (H - 70) * k, ink, 1) end
    if D.frame == "corner" then for _, c in ipairs {{26, 26, 1, 1}, {W - 26, 26, -1, 1}, {26, H - 26, 1, -1}, {W - 26, H - 26, -1, -1}} do
      for i = 0, 1 do local x, y, l = c[1] + c[3] * i * 9, c[2] + c[4] * i * 9, 70 - i * 18 v.line((ox + x * k) // 1, (oy + y * k) // 1, (ox + (x + c[3] * l) * k) // 1, (oy + y * k) // 1, ink, 2) v.line((ox + x * k) // 1, (oy + y * k) // 1, (ox + x * k) // 1, (oy + (y + c[4] * l) * k) // 1, ink, 2) end
    end end
    local a, b = range()
    if onPaper then a = nil end
    for _, l in ipairs(lines) do
      if l.page == n then
        local p, x, i = D.p[l.n], l.x, l.a + 1
        if a then
          local from, to = {l.n, l.a}, {l.n, l.b}
          if before(from, a) then from = a end
          if before(b, to) then to = b end
          if from[1] == l.n and to[1] == l.n and not before(b, {l.n, l.a}) and (before(from, to) or l.n < b[1] and l.n >= a[1]) then
            local x0, x1 = xOf(l, max(l.a, from[2])), xOf(l, max(l.a, min(l.b, to[2])))
            v.fill(ox + x0 * k, oy + l.y * k, max(5, (x1 - x0) * k), l.h * k, 0x6FA8DC, 0.45)
          end
        end
        while i <= l.b do
          local s = p.s[i]
          if p.t[i] == PIC then
            local px, py = ox + x * k, oy + (l.y + l.h - s.h) * k
            if w.size and not onPaper and chosen and chosen[1] == l.n and chosen[2] == i then v.fill(px, py, s.w * k, s.h * k, theme.accent, 0.35)
            elseif s.pic then
              if s.pic:find("%.paint$") then v.clip(px, py, s.w * k, s.h * k) end
              C.anyPicture(px, py, s.w * k, s.h * k, s.pic)
              v.clip()
              if not onPaper and w.view then v.clip(table.unpack(w.view)) end
            elseif s.item then v.item((px + (s.w * k - min(s.w, s.h) * k) / 2) // 1, py // 1, (min(s.w, s.h) * k) // 1, s.item)
            else v.pixels(px // 1, py // 1, (s.w * k) // 1, (s.h * k) // 1, SIGNS[s.sign][2]) end
            if not onPaper and chosen and chosen[1] == l.n and chosen[2] == i then v.outline(px - 2, py - 2, s.w * k + 4, s.h * k + 4, theme.accent, 2) v.circle((px + s.w * k) // 1, (py + s.h * k) // 1, 7, theme.accent) end
            x, i = x + s.w, i + 1
          else
            local j = i
            while j < l.b and p.s[j + 1] == s and p.t[j + 1] ~= PIC do j = j + 1 end
            local t = table.concat(p.t, "", i, j)
            local tw = 0
            for q = i, j do tw = tw + width(p.t[q], s) end
            -- letters of one line stand on one base
            local base = l.y + l.h * 0.5 + (l.h / 1.3) * 0.5 * 0.72 - s.size * 0.96 + (l.h / 1.3 - s.size) * 0.1
            if t:find("%S") then v.text(ox + x * k, oy + base * k, t, s.ink, s.size * k, s.face) end
            if s.under then v.line((ox + x * k) // 1, (oy + (base + s.size * 1.1) * k) // 1, (ox + (x + tw) * k) // 1, (oy + (base + s.size * 1.1) * k) // 1, s.ink, max(1, (s.size * k / 16) // 1)) end
            x, i = x + tw, j + 1
          end
        end
      end
    end
  end

  local function printer() return component.list("hdprinter", true)() end
  local function print()
    local a = printer()
    if not a then C.message("Принтера не видно", "Постав блок «Принтер» поруч з комп'ютером, під'єднай кабелем або бездротовим мостом") return end
    settle()
    local name = D.name ~= "" and D.name or (text({1, 0}, {1, min(30, #D.p[1].t)}):gsub("^%s+", ""))
    if name == "" then name = "Аркуш" end
    for n = 1, w.pages do
      local l = v.newLayer(0, 0, W, H)
      v.showLayer(l, false)
      v.setLayer(l)
      sheet(n, 0, 0, 1, true)
      local ok, why = v.print(l, a, name, w.copies, n, w.pages)
      v.freeLayer(l)
      if not ok then C.draw(w) C.message("Не друкується", why or "?") return end
    end
    C.notify("Принтер", w.pages * w.copies == 1 and "Друкую аркуш" or "Друкую аркушів: " .. w.pages * w.copies // 1, "printer")
    C.draw(w)
  end

  function w:paint(x, y, width_, height)
    height = height - 12
    settle()
    v.fill(x, y, width_, height, theme.window)
    v.fill(x, y + height - 12, width_, 24, theme.window, 1, 12)
    -- the ribbon
    local bx, by = x + 12, y + 8
    local function drop(tw, t, l, set)
      v.fill(bx, by, tw, 32, theme.title, 1, 8)
      v.text(bx + 10, by + 7, C.fit(t, tw - 32, 15), theme.text, 15)
      v.line(bx + tw - 19, by + 14, bx + tw - 14, by + 19, theme.dim, 2)
      v.line(bx + tw - 14, by + 19, bx + tw - 9, by + 14, theme.dim, 2)
      local at_ = bx
      C.hit(self, bx, by, tw, 32, function() local ax, ay = C.at(self, at_, by + 34) local m = {} for _, o in ipairs(l) do m[#m + 1] = {o[2], function() set(o[1]) C.draw(self) end} end C.popup(ax, ay, m) end)
      bx = bx + tw + 6
    end
    local function key(tw, t, on, f, font, under)
      v.fill(bx, by, tw, 32, on and theme.accent or theme.title, 1, 8)
      if t then C.middle(bx, by, tw, 32, t, on and 0xFFFFFF or theme.text, 16, font) end
      if under then v.line(bx + tw // 2 - 6, by + 25, bx + tw // 2 + 6, by + 25, on and 0xFFFFFF or theme.text, 2) end
      C.hit(self, bx, by, tw, 32, function() f() C.draw(self) end)
      bx = bx + tw + 5
    end
    drop(134, (function() for _, f in ipairs(FONTS) do if f[1] == self.now.font then return f[2] end end end)() or "?", FONTS, function(f) dress("font", f) end)
    local z = {}
    for i, n in ipairs(SIZES) do z[i] = {n, tostring(n)} end
    drop(70, tostring(self.now.size // 1), z, function(n) dress("size", n) end)
    key(34, "Ж", self.now.bold, function() dress("bold", not self.now.bold) end, "bold")
    key(34, "П", self.now.under, function() dress("under", not self.now.under) end, nil, true)
    bx = bx + 6
    for _, c in ipairs(INKS) do
      if self.now.ink == c then v.circle(bx + 11, by + 16, 13, theme.accent) end
      v.circle(bx + 11, by + 16, 10, c)
      if c == 0x2A211B then v.outline(bx + 1, by + 6, 20, 20, theme.dim, 1, 10) end
      C.hit(self, bx - 1, by, 25, 32, function() dress("ink", c) C.draw(self) end)
      bx = bx + 25
    end
    bx = bx + 8
    for _, s in ipairs {"l", "c", "r"} do
      local on = D.p[at[1]].side == s
      local kx = bx
      key(34, nil, on, function() side(s) end)
      for i, l in ipairs {18, 12, 16} do local lx = s == "l" and kx + 8 or s == "c" and kx + 17 - l // 2 or kx + 26 - l v.line(lx, by + 5 + i * 5, lx + l, by + 5 + i * 5, on and 0xFFFFFF or theme.text, 2) end
    end
    C.press(self, x + width_ - 128, by, 114, 32, "Друкувати", print, theme.accent, 0xFFFFFF)

    -- on the left what can be put in
    local px, pw = x + 14, 176
    local p = C.panel(self, px, y + 50, pw, height - 62, "left")
    p.line({{"Відкрити", function(mx, my)
      local ax, ay = C.at(self, mx, my)
      local home, l = fs.home(), {}
      if home and invoke(home, "isDirectory", "documents") then for _, n in ipairs(invoke(home, "list", "documents") or {}) do if n:find("%.page$") and #l < 16 then l[#l + 1] = {(n:gsub("%.page$", "")), function() open("documents/" .. n) end} end end end
      if #l == 0 then C.message("Документів немає", "Збережені документи лежать у папці documents") else C.popup(ax, ay, l) end
    end}, {"Зберегти", function()
      C.ask {title = "Зберегти документ", text = "Назва:", input = D.name, done = function(t)
        t = t:gsub("[/\\:*?\"<>|\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
        if t == "" then return end
        D.name = t
        local ok, why = fs.write(fs.home(), "documents/" .. t .. ".page", encode())
        if ok then changed = false C.title(w, t .. " — Редактор") C.notify("Документ збережено", "documents/" .. t .. ".page", "files") else C.message("Не збереглося", why) end
      end}
    end}}, 1)
    p.button("Скасувати", function() local h = table.remove(past) if h then D, at, mark, chosen, dirty, w.kind = h[1], h[2], nil, nil, true, nil end end, false, 30)
    p.button("Картинка з адреси…", function(mx, my) C.ask {title = "Надрукувати картинку", text = "Адреса картинки (https://…). Займе весь аркуш, без полів. Свої друкуються з «Файлів».", input = "", ok = "Далі", done = function(t)
      if t == "" then return end
      local ok, why = C.fetch(t, function(n) C.printPhoto(n) end)
      if not ok then C.message("Не вийшло", why) end
    end} end, false, 30)
    if chosen and D.p[chosen[1]] and D.p[chosen[1]].t[chosen[2]] == PIC then
      local s = D.p[chosen[1]].s[chosen[2]]
      p.head("Картинка")
      p.slider("Розмір", s.w, 24, 592, function(n) local k = min(n / s.w, 860 / s.h) D.p[chosen[1]].s[chosen[2]] = {pic = s.pic, item = s.item, sign = s.sign, w = s.w * k, h = s.h * k} s = D.p[chosen[1]].s[chosen[2]] touch() end)
      if s.pic then p.button("Надрукувати лише її", function() C.printPhoto(s.pic) end, true, 30) end
      p.button("Прибрати картинку", function() save() cut({chosen[1], chosen[2] - 1}, {chosen[1], chosen[2]}) end, false, 30)
    end
    p.head("Почати з")
    for _, q in ipairs(TEMPLATES) do p.button(q[1], function()
      if changed then C.ask {title = q[1], text = "Теперішній текст зникне. Продовжити?", ok = "Так", done = function() template(q) changed = false C.draw(w) end} else template(q) end
    end, false, 30) end
    p.head("Папір")
    local l = {}
    for i, q in ipairs(PAPERS) do l[i] = {q[1], q[1]} end
    p.squares(l, D.paper, function(c) save() D.paper = c touch() end, 6)
    p.pick("Рамка", FRAMES, D.frame, function(f) save() D.frame = f touch() end)
    p.head("Картинки з «Малювання» й фото")
    local home, any = fs.home(), false
    if home and invoke(home, "isDirectory", "pictures") then
      local all = {}
      for _, n in ipairs(invoke(home, "list", "pictures") or {}) do if n:find("%.jpe?g$") or n:find("%.paint$") then all[#all + 1] = n end end
      any = #all > 0
      for i = 1, min(12, #all), 2 do
        p.custom(66, function(cy, click)
          for j = 0, 1 do
            local n = all[i + j]
            if n and cy > y + 46 and cy + 60 < y + height then
              local cx = px + j * 90
              v.clip(cx, cy, 84, 58)
              C.anyPicture(cx, cy, 84, 58, "pictures/" .. n)
              v.clip(px - 4, y + 50, pw + 8, height - 62)
              click(cx, cy, 84, 58, function() insert("pictures/" .. n) end)
            end
          end
        end)
      end
    end
    if not any then p.words("Тут з'являться твої малюнки й фото.") end
    p.button("З інтернету…", function() C.ask {title = "Картинка з інтернету", text = "Адреса картинки (https://…):", input = "", ok = "Завантажити", done = function(t)
      if t == "" then return end
      local ok, why = C.fetch(t, function(n) insert(n) end)
      if not ok then C.message("Не вийшло", why) end
    end} end, false, 30)
    p.head("Значки")
    p.custom(92, function(cy, click)
      for i, q in ipairs(SIGNS) do
        local cx, sy = px + (i - 1) % 4 * 45, cy + (i - 1) // 4 * 45
        v.fill(cx, sy, 40, 40, theme.title, 1, 8)
        local rows = select(2, q[2]:gsub("/", "")) + 1
        local cols = #q[2]:match("|([^/]*)")
        local k = 28 / max(rows, cols)
        v.pixels((cx + 20 - cols * k / 2) // 1, (sy + 20 - rows * k / 2) // 1, (cols * k) // 1, (rows * k) // 1, q[2])
        click(cx, sy, 40, 40, function() picture {sign = i, w = cols * 10, h = rows * 10} end)
      end
    end)
    p.button("Предмет гри…", function() C.ask {title = "Предмет", text = "Назва блока, наприклад «алмаз» або «лампа»:", input = "", ok = "Шукати", done = function(t)
      if t == "" then return end
      C.blocks = function(_, found)
        local m = {}
        for n, item in found:gmatch("([^\t\n]*)\t[^\t\n]*\t([^\n]*)") do if #m < 14 then m[#m + 1] = {n, function() picture {item = item, w = 96, h = 96} end} end end
        if #m == 0 then C.notify("Редактор", "Такого блока не знайшлося", "printer") else local ax, ay = C.at(w, px + 100, y + 120) C.popup(ax, ay, m) end
      end
      C.monitor("findBlocks", C.user() or "", t)
    end} end, false, 30)
    p.done()

    -- the sheets
    local dx, dw = x + 204, width_ - 204
    local dy, dh = y + 48, height - 48 - 34
    self.view = {dx, dy, dw, dh}
    v.fill(dx, dy, dw, dh, 0x3A343E)
    local k = min(1, (dw - 40) / W)
    self.scale, self.ox = k, dx + (dw - W * k) / 2
    local all = w.pages * (H * k + 18) + 18
    self.most = max(0, all - dh)
    self.top = max(0, min(self.top, self.most))
    v.clip(dx, dy, dw, dh)
    for n = 1, w.pages do
      local sy = dy + 18 + (n - 1) * (H * k + 18) - self.top
      if sy < dy + dh and sy + H * k > dy then
        v.fill(self.ox + 5, sy + 6, W * k, H * k, 0x000000, 0.3)
        sheet(n, self.ox, sy, k)
      end
    end
    v.clip(dx, dy, dw, dh)
    if not range() and not chosen then
      local _, l = lineOf(at)
      local cx, sy = self.ox + xOf(l, at[2]) * k, dy + 18 + (l.page - 1) * (H * k + 18) - self.top
      local tall = min(l.h, self.now.size * 1.3)
      v.fill(cx, sy + (l.y + l.h - tall) * k, 2, tall * k, theme.accent)
    end
    if self.most > 0 then v.fill(dx + dw - 6, dy + dh * self.top / all, 4, dh * dh / all, 0xFFFFFF, 0.3, 2) end
    v.clip()
    -- what will be printed and with what
    local fy = y + height - 28
    local a = printer()
    local st = a and select(2, pcall(invoke, a, "getState"))
    local t = not a and "Принтера не видно" or type(st) ~= "table" and "" or st.queue > 0 and string.format("Друкую, лишилось %d", st.queue) or st.paper < 1 and "Принтер без паперу: клацни по ньому папером" or st.ink < 1 and "Принтер без чорнила: клацни по ньому чорнильним мішком" or string.format("Папір: %d. Чорнило: %d%s", st.paper, st.ink, st.tray > 0 and string.format(". У лотку: %d", st.tray) or "")
    v.text(dx + 14, fy, C.fit(t, dw - 330, 14), a and (type(st) == "table" and (st.paper < 1 or st.ink < 1) and theme.red or theme.dim) or theme.red, 14)
    v.text(x + width_ - 290, fy, w.pages == 1 and "1 аркуш" or "Аркушів: " .. w.pages // 1, theme.dim, 14)
    v.text(x + width_ - 178, fy, "Копій", theme.text, 14)
    C.press(self, x + width_ - 128, fy - 4, 30, 26, "−", function() self.copies = max(1, self.copies - 1) C.draw(self) end, theme.title, theme.text)
    C.middle(x + width_ - 96, fy - 4, 48, 26, tostring(self.copies), theme.text, 15)
    C.press(self, x + width_ - 46, fy - 4, 30, 26, "+", function() self.copies = min(32, self.copies + 1) C.draw(self) end, theme.title, theme.text)
  end

  function w:tick()
    local a = printer()
    local st = a and select(2, pcall(invoke, a, "getState"))
    local q = a and type(st) == "table" and st.queue .. ":" .. st.paper .. ":" .. st.ink or tostring(a)
    if self.saw and q ~= self.saw then C.draw(self) end
    self.saw = q
  end
  -- keeps the cursor in sight
  local function show()
    if not w.scale then return end
    local _, l = lineOf(at)
    local y = 18 + (l.page - 1) * (H * w.scale + 18) + l.y * w.scale
    if y < w.top + 10 then w.top = max(0, y - 40) elseif y + l.h * w.scale > w.top + w.view[4] - 10 then w.top = y + l.h * w.scale - w.view[4] + 40 end
    C.draw(w)
  end
  local function place(x, y)
    settle()
    local k = w.scale
    local py = y - w.view[2] + w.top - 18
    local n = max(1, min(w.pages, py // (H * k + 18) + 1))
    local sx, sy = (x - w.ox) / k, (py - (n - 1) * (H * k + 18)) / k
    local best
    for _, l in ipairs(lines) do if l.page == n and (not best or sy >= l.y) then best = l end end
    return best and near(best, sx) or {#D.p, #D.p[#D.p].t}, best, sx, sy
  end
  local function k_() return w.scale end
  function w:down(x, y, b)
    if not self.view or not C.inside(x, y, self.view) then return end
    local c, l, sx, sy = place(x, y)
    if chosen and l then -- the corner of a picture
      local p = D.p[chosen[1]]
      local s = p and p.s[chosen[2]]
      local _, q = lineOf({chosen[1], chosen[2] - 1})
      if s and s.w and q then local ex, ey = xOf(q, chosen[2]), q.y + q.h if math.abs(sx - ex) < 16 and math.abs(sy - ey) < 16 and q.page == l.page then save() self.size = {x = sx, w = s.w, h = s.h} return end end
    end
    chosen = nil
    -- a picture is taken whole
    if l then
      local p, q = D.p[l.n], l.x
      for i = l.a + 1, l.b do local lw, lh = size(p, i) if p.t[i] == PIC and sx >= q and sx < q + lw and sy >= l.y + l.h - lh and sy < l.y + l.h then chosen, at, mark = {l.n, i}, {l.n, i}, nil self.lift = {x = x, y = y, w = lw * k_(), h = lh * k_(), dx = (sx - q) * k_(), dy = (sy - (l.y + l.h - lh)) * k_()} C.draw(self) return end q = q + lw end
    end
    local now = computer.uptime()
    if self.last and now - self.last[1] < 0.4 and self.last[2][1] == c[1] and math.abs(self.last[2][2] - c[2]) < 2 then
      -- twice: the whole word
      local t, i, j = D.p[c[1]].t, c[2], c[2]
      while i > 0 and t[i] ~= " " and t[i] ~= PIC do i = i - 1 end
      while j < #t and t[j + 1] ~= " " and t[j + 1] ~= PIC do j = j + 1 end
      mark, at, self.last = {c[1], i}, {c[1], j}, nil
      follow()
      C.draw(self)
      return
    end
    self.last = {now, c}
    at, mark, self.pull, self.kind = c, {c[1], c[2]}, true, nil
    follow()
    C.draw(self)
  end
  local function soon() if computer.uptime() - (w.drawnAt or 0) > 0.05 then w.drawnAt = computer.uptime() C.draw(w) end end
  function w:move(x, y)
    if C.slide(self, x) then return end
    if self.size and chosen then
      local _, _, sx = place(x, y)
      local q, s = self.size, D.p[chosen[1]].s[chosen[2]]
      local n = max(24, min(592, q.w + sx - q.x, 860 * q.w / q.h))
      D.p[chosen[1]].s[chosen[2]] = {pic = s.pic, item = s.item, sign = s.sign, w = n, h = q.h * n / q.w}
      touch()
      soon()
    elseif self.lift then
      -- a frame goes with the mouse, the sheet is drawn again only when it is let go
      local q = self.lift
      if not q.layer then
        if math.abs(x - q.x) + math.abs(y - q.y) < 8 then return end
        local gx, gy = C.at(self, x - q.dx, y - q.dy)
        local ok, layer = pcall(v.newLayer, gx // 1, gy // 1, max(8, q.w // 1), max(8, q.h // 1))
        if not ok then self.lift = nil return end
        q.layer = layer
        v.setLayer(layer)
        v.fill(0, 0, q.w // 1, q.h // 1, theme.accent, 0.35)
        v.outline(0, 0, q.w // 1, q.h // 1, theme.accent, 3)
        if v.carryLayer then v.carryLayer(layer, C.user() or "", q.dx // 1, q.dy // 1) end
      end
      local gx, gy = C.at(self, x - q.dx, y - q.dy)
      v.moveLayer(q.layer, gx // 1, gy // 1)
    elseif self.pull then at = place(x, y) soon() end
  end
  function w:closed() if self.lift and self.lift.layer then pcall(v.freeLayer, self.lift.layer) end end
  function w:lost() self.lift = nil end
  function w:up(x, y)
    self.held_, self.size = nil, nil
    local q = self.lift
    self.lift = nil
    if q and q.layer then
      pcall(v.freeLayer, q.layer)
      local c = x and chosen and C.inside(x, y, self.view) and place(x, y)
      if c then
        save()
        local p, i = D.p[chosen[1]], chosen[2]
        local o = p.s[i]
        if c[1] == chosen[1] and c[2] >= i then c[2] = c[2] - 1 end
        table.remove(p.t, i)
        table.remove(p.s, i)
        c[2] = max(0, min(#D.p[c[1]].t, c[2]))
        at, mark = c, nil
        put(PIC, o)
        chosen = {at[1], at[2]}
      end
    end
    if self.pull then self.pull = nil if mark and mark[1] == at[1] and mark[2] == at[2] then mark = nil end end
    C.draw(self)
  end
  function w:scroll(d, mx) if C.turn(self, d, mx) then return end self.top = max(0, min(self.most or 0, self.top - d * 70)) C.draw(self) end
  function w:char(c) save("type") wipe() chosen = nil for _, ch in ipairs(letters(c)) do if ch:byte() >= 32 then put(ch, self.now) end end show() end
  function w:paste(t)
    save()
    wipe()
    chosen = nil
    for i, ch in ipairs(letters(t:gsub("\t", "    "))) do if i > 20000 then break end if ch == "\n" then split() elseif ch:byte() >= 32 then put(ch, self.now) end end
    show()
  end
  function w:key(k, mods)
    mods = mods or 0
    local shift, ctrl = mods % 2 == 1, mods // 2 % 2 == 1
    local p = D.p[at[1]]
    local function go(c)
      if shift then mark = mark or {at[1], at[2]} else mark = nil end
      at, chosen, self.kind = c, nil, nil
      follow()
    end
    local a, b = range()
    if k == 263 then if a and not shift then go({a[1], a[2]}) elseif at[2] > 0 then go({at[1], at[2] - 1}) elseif at[1] > 1 then go({at[1] - 1, #D.p[at[1] - 1].t}) end
    elseif k == 262 then if a and not shift then go({b[1], b[2]}) elseif at[2] < #p.t then go({at[1], at[2] + 1}) elseif at[1] < #D.p then go({at[1] + 1, 0}) end
    elseif k == 265 or k == 264 then
      local i, l = lineOf(at)
      local q = lines[i + (k == 265 and -1 or 1)]
      if q then go(near(q, xOf(l, at[2]))) end
    elseif k == 268 or k == 269 then local _, l = lineOf(at) go({l.n, k == 268 and l.a or l.last and l.b or max(l.a, l.b - 1)})
    elseif k == 257 or k == 335 then save("enter") wipe() split()
    elseif k == 259 or k == 261 then
      save("rub")
      if chosen then cut({chosen[1], chosen[2] - 1}, {chosen[1], chosen[2]})
      elseif not wipe() then
        if k == 259 then if at[2] > 0 then cut({at[1], at[2] - 1}, {at[1], at[2]}) elseif at[1] > 1 then cut({at[1] - 1, #D.p[at[1] - 1].t}, {at[1], 0}) end
        elseif at[2] < #p.t then cut({at[1], at[2]}, {at[1], at[2] + 1}) elseif at[1] < #D.p then cut({at[1], #p.t}, {at[1] + 1, 0}) end
      end
    elseif ctrl and k == 65 then mark, at = {1, 0}, {#D.p, #D.p[#D.p].t}
    elseif ctrl and (k == 67 or k == 88) then if a then C.monitor("copy", C.user() or "", text(a, b)) if k == 88 then save() wipe() end end
    elseif ctrl and k == 90 then local h = table.remove(past) if h then D, at, mark, chosen, dirty, w.kind = h[1], h[2], nil, nil, true, nil end
    elseif ctrl and k == 66 then dress("bold", not self.now.bold)
    elseif ctrl and k == 85 then dress("under", not self.now.under)
    elseif ctrl and k == 80 then print() return
    else return end
    show()
  end
  if type(arg) == "table" and arg.path then w:receive(arg) end
  return w
end}
