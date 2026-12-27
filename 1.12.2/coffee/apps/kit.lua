-- What the games stand on: drawing in one go, a little of arrays, buttons, records. Made for games that were tried out in a browser first
-- (tool/js2lua.js in the sources of the mod turns them into Lua): arrays begin with 0 and know their length n.
local C, id = ...
local v, theme = C.v, C.theme
local E = {math = math, string = string, table = table, tostring = tostring, W = 940, H = 620}
local W, H, pack, floor, type = 940, 620, string.pack, math.floor, type
local HELP = 34

-- ---------------------------------------------------------------- arrays, sets and the like
local function A(...) local n = select("#", ...) local t = {select(2, ...)} t[0] = (...) t.n = n return t end
E._list = A
function E.sfx() end
function E._t(x) return x and x ~= 0 and x ~= "" and x == x end
function E._or(a, b) if a and a ~= 0 and a ~= "" and a == a then return a end return b end
function E._nn(a, b) if a == nil then return b end return a end
function E._if(c, a, b) if c then return a end return b end
local function S(x)
  if type(x) == "number" then
    if x == floor(x) and x > -1e15 and x < 1e15 then return string.format("%d", x) end
    return (string.format("%.6f", x):gsub("0+$", ""):gsub("%.$", ""))
  end
  return x == nil and "" or tostring(x)
end
E._s = S
function E._i(x) if x ~= x then return 0 end return x >= 0 and floor(x) or -floor(-x) end
function E._n(x) return tonumber(x) or 0 end
E.Number = function(x) return tonumber(x) end
function E._fin(x) return type(x) == "number" and x == x and x < 1e308 and x > -1e308 end
E._floor, E._ceil, E._abs, E._sin, E._cos, E._sqrt, E._atan, E._exp, E._rnd = floor, math.ceil, math.abs, math.sin, math.cos, math.sqrt, math.atan, math.exp, math.random
E._min, E._max = math.min, math.max
function E._round(x) return floor(x + 0.5) end
function E._sign(x) return x > 0 and 1 or x < 0 and -1 or 0 end
function E._hyp(a, b) return math.sqrt(a * a + b * b) end
function E._pow(a, b) return a ^ b end
local chars = {}
local function letters(s)
  local t = chars[s]
  if not t then t = {n = 0} for c in s:gmatch("[%z\1-\127\194-\244][\128-\191]*") do t[t.n] = c t.n = t.n + 1 end chars[s] = t end
  return t
end
E._chars = letters
function E.ch(s, i) return letters(s)[i] end
function E.cap(s) local a = letters(s)[0] or "" return (unicode and unicode.upper(a) or a:upper()) .. s:sub(#a + 1) end
function E._len(x) if type(x) == "string" then return letters(x).n end return x.n end
function E._size(s) return s.l.n end
local function set(a) local s = {has = {}, l = {n = 0}} if a then for i = 0, a.n - 1 do E._add(s, a[i]) end end return s end
local function list(x) if type(x) == "string" then return letters(x) end return x.has and x.l and x.l or x end
function E._add(s, x) if not s.has[x] then s.has[x] = true s.l[s.l.n] = x s.l.n = s.l.n + 1 end return s end
function E._in(s, x) return s.has[x] == true end
function E._del(s, x) if not s.has[x] then return false end s.has[x] = nil local l, k = s.l, 0 for i = 0, l.n - 1 do if l[i] ~= x then l[k] = l[i] k = k + 1 end end l[l.n - 1] = nil l.n = k return true end
function E._wipe(s) s.has, s.l = {}, {n = 0} end
E._set = set
local function step(a, i) i = i + 1 if i < a.n then return i, a[i] end end
function E._of(x) return step, list(x), -1 end
function E._zero(n) local t = {n = n} for i = 0, n - 1 do t[i] = 0 end return t end
function E._from(n, f) local t if type(n) == "table" then n = list(n) t = E._slice(n) else t = {n = n} end if f then for i = 0, t.n - 1 do t[i] = f(t[i], i) end end return t end
function E._push(a, ...) for i = 1, select("#", ...) do a[a.n] = (select(i, ...)) a.n = a.n + 1 end return a.n end
function E._pop(a) if a.n == 0 then return end a.n = a.n - 1 local x = a[a.n] a[a.n] = nil return x end
function E._shift(a) if a.n == 0 then return end local x = a[0] for i = 1, a.n do a[i - 1] = a[i] end a.n = a.n - 1 return x end
function E._unshift(a, x) for i = a.n, 1, -1 do a[i] = a[i - 1] end a[0] = x a.n = a.n + 1 end
function E._cut(a, n) for i = n, a.n - 1 do a[i] = nil end a.n = n end
function E._slice(a, from, to)
  local s = type(a) == "string"
  a = list(a)
  from, to = from or 0, to or a.n
  if from < 0 then from = math.max(0, a.n + from) end
  if to < 0 then to = a.n + to end
  to = math.min(to, a.n)
  local t = {n = math.max(0, to - from)}
  for i = from, to - 1 do t[i - from] = a[i] end
  return s and table.concat(t, "", 0, t.n - 1) or t
end
function E._splice(a, at, n, ...)
  local more, out = select("#", ...), {n = 0}
  n = n and math.min(n, a.n - at) or a.n - at
  local tail = E._slice(a, at + n)
  for i = at, at + n - 1 do out[i - at] = a[i] end
  out.n = n
  E._cut(a, at)
  for i = 1, more do E._push(a, (select(i, ...))) end
  for i = 0, tail.n - 1 do a[a.n + i] = tail[i] end
  a.n = a.n + tail.n
  return out
end
function E._map(a, f) a = list(a) local t = {n = a.n} for i = 0, a.n - 1 do t[i] = f(a[i], i) end return t end
local T_ = E._t
function E._filter(a, f) a = list(a) local t, k = {}, 0 for i = 0, a.n - 1 do local ok if f == true then ok = T_(a[i]) else ok = T_(f(a[i], i)) end if ok then t[k] = a[i] k = k + 1 end end t.n = k return t end
E.Boolean = true
function E._each(a, f) a = list(a) for i = 0, a.n - 1 do f(a[i], i) end end
function E._some(a, f) a = list(a) for i = 0, a.n - 1 do if T_(f(a[i], i)) then return true end end return false end
function E._every(a, f) a = list(a) for i = 0, a.n - 1 do if not T_(f(a[i], i)) then return false end end return true end
function E._find(a, f) a = list(a) for i = 0, a.n - 1 do if T_(f(a[i], i)) then return a[i] end end end
function E._index(a, x) for i = 0, a.n - 1 do if a[i] == x then return i end end return -1 end
function E._has(a, x) if type(a) == "string" then return a:find(x, 1, true) ~= nil end for i = 0, a.n - 1 do if a[i] == x then return true end end return false end
function E._join(a, s) local t = {} a = list(a) for i = 0, a.n - 1 do t[i + 1] = S(a[i]) end return table.concat(t, s or ",") end
function E._reduce(a, f, x) a = list(a) local from = 0 if x == nil then x, from = a[0], 1 end for i = from, a.n - 1 do x = f(x, a[i], i) end return x end
function E._fill(a, x) for i = 0, a.n - 1 do a[i] = x end return a end
function E._keys(a) local t = {n = a.n} for i = 0, a.n - 1 do t[i] = i end return t end
function E._cat(...) local t, k = {}, 0 for i = 1, select("#", ...) do local a = list((select(i, ...))) for j = 0, a.n - 1 do t[k] = a[j] k = k + 1 end end t.n = k return t end
function E._u(a) return table.unpack(a, 0, a.n - 1) end
-- in order, and what is equal stays as it was, whatever the comparison says
function E._sort(a, f)
  local n, t, w = a.n, {}, 1
  while w < n do
    for lo = 0, n - 1, 2 * w do
      local m, hi = math.min(lo + w, n), math.min(lo + 2 * w, n)
      local i, j = lo, m
      for k = lo, hi - 1 do
        if i < m and (j >= hi or f(a[i], a[j]) <= 0) then t[k] = a[i] i = i + 1 else t[k] = a[j] j = j + 1 end
      end
    end
    for k = 0, n - 1 do a[k] = t[k] end
    w = w * 2
  end
  return a
end
function E._mix(a, b) local t = {} for k, x in pairs(a) do t[k] = x end for k, x in pairs(b) do t[k] = x end return t end
function E._split(s, by) local t = {n = 0} for p in (s .. by):gmatch("(.-)" .. by:gsub("%p", "%%%0")) do t[t.n] = p t.n = t.n + 1 end return t end
function E._pad(s, n, c) return c:rep(n - #s) .. s end
function E._fixed(x, n) return string.format("%." .. n .. "f", x) end
function E._replace(s, a, b) local i, j = s:find(a, 1, true) return i and s:sub(1, i - 1) .. b .. s:sub(j + 1) or s end
function E._starts(s, a) return s:sub(1, #a) == a end
function E._now() return (C.time and C.time() or os.time()) * 1000 end
E.R = math.random
function E.ri(a, b) return a + floor(math.random() * (b - a + 1)) end
function E.cl(x, a, b) return x < a and a or x > b and b or x end
function E.pick(a) return a[floor(math.random() * a.n)] end
E.hyp = E._hyp
function E.time(s) return string.format("%d:%02d", s // 60, floor(s % 60)) end

-- ---------------------------------------------------------------- drawing: everything goes to the card as one string
E.T = {text = "#F1ECE6", dim = "#A59D96", field = "#1A191D", title = "#322F37", line = "#45404A", win = "#26242A", acc = "#CC8340", red = "#E5534B", green = "#4FB477", blue = "#5B9BE0", gold = "#F0C04C", vio = "#9B6FD8"}
local T = E.T
local out, no = {}, 0
local function put(s) no = no + 1 out[no] = s end
local tints = {}
local function tint(s)
  local t = tints[s]
  if t then return t[1], t[2] end
  local h = s:sub(2)
  if #h < 5 then h = h:gsub(".", "%0%0") end
  t = {tonumber(h:sub(1, 6), 16) or 0, #h == 8 and tonumber(h:sub(7, 8), 16) / 255 or 1}
  tints[s] = t
  return t[1], t[2]
end
local function P(x) x = floor(x * 8 + 0.5) return x > 32767 and 32767 or x < -32768 and -32768 or x end
local function I(s, a) local c, b = tint(s) a = a * b return (a >= 1 and 255 or a <= 0 and 0 or floor(a * 255 + 0.5)) << 24 | c end
local c = {globalAlpha = 1, fillStyle = "#000", strokeStyle = "#000", lineWidth = 1}
E.c = c
function E.box(x, y, w, h, col, r, a) if w > 0 and h > 0 then put(pack(">BhhhhhI4", 1, P(x), P(y), P(w), P(h), P(r or 0), I(col, a or 1))) end end
function E.ring(x, y, w, h, col, t, r, a) t = t or 2 put(pack(">BhhhhhhI4", 2, P(x), P(y), P(w), P(h), P(t), P(r or 0), I(col, a or 1))) end
function E.circ(x, y, r, col, a) if r > 0 then put(pack(">BhhhI4", 3, P(x), P(y), P(r), I(col, a or 1))) end end
function E.hoop(x, y, r, col, t, a) if r > 0 then put(pack(">BhhhhI4", 4, P(x), P(y), P(r), P(t or 2), I(col, a or 1))) end end
function E.line(a, b, x, y, col, t, al) put(pack(">BhhhhhI4", 5, P(a), P(b), P(x), P(y), P(t or 2), I(col, al or 1))) end
function E.poly(p, col, a)
  local t = {}
  for i = 0, p.n - 1 do t[i + 1] = pack(">hh", P(p[i][0]), P(p[i][1])) end
  put(pack(">BBI4", 6, p.n, I(col, a or 1)) .. table.concat(t))
end
local AL = {left = 0, center = 1, right = 2}
function E.txt(s, x, y, z, col, al, b) s = S(s) if s ~= "" then put(pack(">BhhhBI4s2", 7, P(x), P(y), P(z or 16), AL[al or "left"] + (b and 4 or 0), I(col or T.text, 1), s)) end end
local wides = {}
function E.wide(s, z, b) local k = z .. (b and "b" or "r") .. s local w = wides[k] if not w then w = v.textWidth(s, z, b and "bold" or "regular") wides[k] = w end return w end
function E.wrap(s, x, y, w, z, col, lh)
  local l = ""
  for q in s:gmatch("%S+") do
    if l ~= "" and E.wide(l .. " " .. q, z) > w then E.txt(l, x, y, z, col) y = y + z * (lh or 1.35) l = q else l = l == "" and q or l .. " " .. q end
  end
  E.txt(l, x, y, z, col)
  return y + z * (lh or 1.35)
end
-- small pictures of letters: the rows, and which letter is which color
local arts = setmetatable({}, {__mode = "k"})
function E.pix(rows, pal, x, y, s, flip)
  local of = arts[rows]
  if not of then of = {} arts[rows] = of end
  local a = of[pal]
  if not a then
    local k, t = {}, {}
    for l, q in pairs(pal) do k[#k + 1] = l .. string.format("=%06X", (tint(q))) end
    for i = 0, rows.n - 1 do t[i + 1] = rows[i] end
    a = table.concat(k, ",") .. "|" .. table.concat(t, "/")
    of[pal] = a
  end
  put(pack(">BhhhhBs2", 8, P(x), P(y), P(#rows[0] * s), P(rows.n * s), flip and 1 or 0, a))
end
-- the same names as in the browser; a gradient is remembered as a table
local kept = {}
function c.save() kept[#kept + 1] = {c.globalAlpha, c.fillStyle, c.strokeStyle, c.lineWidth} put("\9") end
function c.restore() local k = table.remove(kept) if k then c.globalAlpha, c.fillStyle, c.strokeStyle, c.lineWidth = table.unpack(k, 1, 4) put("\10") end end
function c.translate(x, y) put(pack(">Bhh", 11, P(x), P(y))) end
function c.rotate(a) put(pack(">Bf", 12, a)) end
function c.scale(x, y) put(pack(">Bff", 13, x, y)) end
function c.transform(...) put(pack(">Bffffff", 14, ...)) end
function c.clip() put("\15") end
function c.beginPath() put("\16") end
function c.moveTo(x, y) put(pack(">Bhh", 17, P(x), P(y))) end
function c.lineTo(x, y) put(pack(">Bhh", 18, P(x), P(y))) end
function c.bezierCurveTo(a, b, d, e, x, y) put(pack(">Bhhhhhh", 19, P(a), P(b), P(d), P(e), P(x), P(y))) end
function c.quadraticCurveTo(a, b, x, y) put(pack(">Bhhhh", 20, P(a), P(b), P(x), P(y))) end
function c.arc(x, y, r) put(pack(">Bhhhhf", 22, P(x), P(y), P(r), P(r), 0)) end
function c.ellipse(x, y, rx, ry, turn) put(pack(">Bhhhhf", 22, P(x), P(y), P(rx), P(ry), turn or 0)) end
function c.roundRect(x, y, w, h, r) put(pack(">Bhhhhh", 23, P(x), P(y), P(w), P(h), P(r or 0))) end
function c.rect(x, y, w, h) c.roundRect(x, y, w, h, 0) end
function c.closePath() put("\24") end
function c.createLinearGradient(x, y, x2, y2) local g = {x, y, x2, y2, s = {}} function g.addColorStop(_, col) g.s[#g.s + 1] = col end return g end
local function paint() -- what the next shape is filled with
  local f = c.fillStyle
  if type(f) == "table" then put(pack(">BhhhhI4I4", 27, P(f[1]), P(f[2]), P(f[3]), P(f[4]), I(f.s[1], c.globalAlpha), I(f.s[2], c.globalAlpha))) return 0 end
  return I(f, c.globalAlpha)
end
function c.fill() local p = paint() put(pack(">BI4", 25, p)) end
function c.stroke() put(pack(">BhI4", 26, P(c.lineWidth), I(c.strokeStyle, c.globalAlpha))) end
function c.fillRect(x, y, w, h) local p = paint() if type(c.fillStyle) == "table" then put(pack(">Bhhhh", 28, P(x), P(y), P(w), P(h))) elseif w > 0 and h > 0 then put(pack(">BhhhhhI4", 1, P(x), P(y), P(w), P(h), 0, p)) end end

-- ---------------------------------------------------------------- the mouse, buttons and the end of a game
local hits, SP = {}, {n = 0}
E.mx, E.my, E.held, E.K, E.now = -1, -1, false, {}, 0
function E.over(x, y, w, h) return E.mx >= x and E.my >= y and E.mx < x + w and E.my < y + h end
function E.hit(x, y, w, h, f) hits[#hits + 1] = {x, y, w, h, f} end
function E.btn(x, y, w, h, s, f, o)
  o = o or {}
  local off, on = T_(o.off), T_(o.on)
  E.box(x, y, w, h, on and T.acc or o.col or T.title, 8, off and 0.45 or 1)
  if not off and E.over(x, y, w, h) then E.box(x, y, w, h, "#ffffff", 8, 0.08) end
  E.txt(s, x + w / 2, y + h / 2 + 1, o.z or 15, off and T.dim or (on or o.col) and "#ffffff" or T.text, "center", true)
  if not off then E.hit(x, y, w, h, f) end
end
function E.tabs(x, y, l, cur, f, h)
  for i = 0, l.n - 1 do
    local k, s = l[i][0], l[i][1]
    local w = E.wide(s, 15, true) + 24
    E.btn(x, y, w, h or 30, s, function() f(k) end, {on = k == cur})
    x = x + w + 6
  end
  return x
end
function E.boom(x, y, n, cols, sp, g, life)
  sp, g, life = sp or 160, g or 0, life or 0.7
  for _ = 1, n do
    if SP.n >= 260 then break end
    local a, s = math.random() * 7, sp * (0.2 + math.random())
    SP[SP.n] = {x, y, math.cos(a) * s, math.sin(a) * s, g, life * (0.5 + math.random() * 0.5), life, E.pick(cols), 1.5 + math.random() * 3}
    SP.n = SP.n + 1
  end
end
function E.sparks(dt)
  local k = 0
  for i = 0, SP.n - 1 do
    local p = SP[i]
    p[1], p[2], p[4], p[6] = p[1] + p[3] * dt, p[2] + p[4] * dt, p[4] + p[5] * dt, p[6] - dt
    if p[6] > 0 then E.circ(p[1], p[2], p[9], p[8], math.min(1, p[6] / p[7] * 1.6)) SP[k] = p k = k + 1 end
  end
  for i = k, SP.n - 1 do SP[i] = nil end
  SP.n = k
end

-- records: the five best, with the names of the players
local fs, cur, run, shown, dirty = C.fs, nil, 0, nil, {}
local function file(k) return "coffee/play/" .. id .. "-" .. k .. ".txt" end
local cache = {}
local function save(x)
  if type(x) == "table" then
    local t = {}
    for k, y in pairs(x) do t[#t + 1] = "[" .. (type(k) == "number" and string.format("%d", k) or string.format("%q", k)) .. "]=" .. save(y) end
    return "{" .. table.concat(t, ",") .. "}"
  end
  return type(x) == "string" and string.format("%q", x) or type(x) == "number" and string.format("%.14g", x) or tostring(x)
end
local function read(k)
  if cache[k] == nil then
    local t = fs.read(fs.home(), file(k))
    local f = t and load("return " .. t, "=record", "t", {})
    local ok, x = pcall(f or function() end)
    cache[k] = ok and x or false
  end
  return cache[k] or nil
end
function E.store(k, x) if x == nil then return read(k) end cache[k] = x dirty[k] = true end
function E.best(k, x, low)
  k = "b" .. k
  local l = read(k)
  if type(l) ~= "table" then l = {} end
  if x ~= nil then
    local mine
    for i = #l, 1, -1 do if l[i].r == run then mine = l[i] end end
    if not mine or (low and x < mine.v) or (not low and x > mine.v) then
      if mine then mine.v = x else l[#l + 1] = {v = x, who = C.user() or "?", r = run} end
      table.sort(l, function(a, b) if low then return a.v < b.v end return a.v > b.v end)
      for i = #l, 6, -1 do l[i] = nil end
      cache[k], dirty[k] = l, true
    end
    shown = {l, low}
  end
  return l[1] and l[1].v
end
local function flush()
  for k in pairs(dirty) do
    fs.write(fs.home(), file(k), save(cache[k]))
    dirty[k] = nil
  end
end
E.MEM = {}
function E.end_(t, s, f, b, good)
  E.box(0, 48, W, H - 48, "#0d0c0f", 0, 0.72)
  local l = shown and shown[1] or {}
  local w, h = 430, 206 + (#l > 0 and 26 + #l * 22 or 0)
  local x, y = (W - w) / 2, floor(334 - h / 2)
  E.box(x, y, w, h, T.win, 14)
  E.ring(x, y, w, h, good == false and T.red or good and T.green or T.acc, 2, 14)
  E.txt(t, W / 2, y + 48, 28, T.text, "center", true)
  E.txt(s, W / 2, y + 90, 16, T.dim, "center")
  for i, q in ipairs(l) do
    local yy = y + 100 + i * 22
    E.txt(i .. ".  " .. q.who, x + 90, yy, 15, q.r == run and T.gold or T.text)
    E.txt(shown[2] and E.time(q.v) .. (q.v % 1 > 0.05 and "." .. floor(q.v * 10 % 10) or "") or S(q.v), x + w - 90, yy, 15, q.r == run and T.gold or T.text, "right")
  end
  local k = 0
  for i = 1, #hits do if hits[i][2] < 48 then k = k + 1 hits[k] = hits[i] end end
  for i = #hits, k + 1, -1 do hits[i] = nil end
  E.btn(W / 2 - 85, y + h - 66, 170, 42, b or "Ще раз", f, {on = true, z = 16})
end

-- ---------------------------------------------------------------- long thoughts go on between the pictures
local job, since = nil, 0
function E.breath() if job and coroutine.running() == job.co and os.clock() - since > 0.035 then coroutine.yield() end end
-- nobody waits for an opponent longer than this
function E.late() return job ~= nil and job.spent + os.clock() - since > 3 end
function E.job(g, f, done) if not job then job = {spent = 0, co = coroutine.create(function() return f() end), done = done} end end
local function think()
  if not job then return end
  since = os.clock()
  local j = job
  local ok, x = coroutine.resume(j.co)
  if not ok then job = nil error(x, 0) end
  j.spent = j.spent + os.clock() - since
  since = os.clock()
  if coroutine.status(j.co) == "dead" then if job == j then job = nil end j.done(x) end
end

E.tick_ = think

-- a friend at another computer: whoever looks for the same game at the same time is found
local net = {on = false}
if v.post then E.net = net end
local looks, ping, word
local function post(...) v.post(table.concat({"game", id, ...}, "\t")) end
function net.seek(tag) net.stop() looks, ping = "s" .. tag, 0 end
function net.stop() if net.on then post(net.peer, "bye") end net.on, net.peer, looks = false, nil, nil end
function net.send(t) if net.on then post(net.peer, "m", t) end end
local function meet(from, who)
  net.on, net.peer, net.who, word = true, from, who, computer.uptime()
  net.first = v.address < from
  looks = nil
  C.beep(900, 0.05)
  cur:got("on")
end
function net.tick()
  if not v.post then return end
  local t = computer.uptime()
  if t < (ping or 0) then return end
  if looks then ping = t + 1 post("*", looks, C.user() or "друг")
  elseif net.on then
    ping = t + 3
    post(net.peer, "here")
    if t - word > 15 then net.on = false cur:got("bye") end
  end
end
function net.hear(from, to, what, t)
  if to == "*" then
    if looks and what == looks then local tag = looks post(from, "yes", tag .. "\t" .. (C.user() or "друг")) meet(from, t) end
  elseif to ~= v.address then return
  elseif what == "yes" then
    if looks then local tag, who = t:match("^(.-)\t(.*)$") if tag == looks then meet(from, who) end end
  elseif from == net.peer then
    word = computer.uptime()
    if what == "m" then cur:got(t) elseif what == "bye" then net.on, net.peer = false, nil cur:got("bye") end
  end
end

local KEYS = {[262] = "ArrowRight", [263] = "ArrowLeft", [264] = "ArrowDown", [265] = "ArrowUp", [32] = "Space", [259] = "Backspace", [261] = "Delete"}
local function key(k)
  if k >= 65 and k <= 90 then return "Key" .. string.char(k) end
  if k >= 48 and k <= 57 then return "Digit" .. string.char(k) end
  if k >= 320 and k <= 329 then return "Digit" .. (k - 320) end
  return KEYS[k]
end

function E.game(g)
  cur = g
  local start = g.start
  function g:start() job, shown = nil, nil run = floor(os.time() % 1e6) * 1000 + math.random(999) return start(self) end
end
-- one picture; also for tests
function E.frame(dt)
  E.now = E.now + dt
  hits, no = {}, 0
  kept = {}
  c.globalAlpha = 1
  E.box(0, 0, W, H, T.win)
  cur:draw(dt)
  for _ = 1, #kept do put("\10") end
  return table.concat(out, "", 1, no)
end
function E.press(x, y, b)
  E.mx, E.my = x, y
  if b == 0 then E.held = true end
  for i = #hits, 1, -1 do local h = hits[i] if E.over(h[1], h[2], h[3], h[4]) then h[5](b) return end end
  if cur.down then cur:down(x, y, b) end
end
function E.app(name, color)
  return {name = name, color = color, new = function()
    if not v.scene then C.message(name, "Для цієї гри потрібен мод Coffee PC 1.9.0 або новіший") error("Онови мод Coffee PC", 0) end
    local sw, sh = C.size()
    local k = math.min(1, (sw - 20) / W, (sh - 52 - 10 - 38 - 12 - HELP) / H)
    local w = {w = floor(W * k), h = floor(H * k) + 38 + 12 + HELP, fixed = true, every = 0.05}
    local last, at, saved = nil, computer and computer.uptime() or 0, 0
    if not cur.made then cur.made = true cur:start() end
    local function show(force)
      if not w.ox then return end
      local t = computer.uptime()
      local dt = math.min(0.1, t - at)
      at = t
      think()
      net.tick()
      local s = E.frame(dt)
      if s ~= last or force then last = s v.setLayer(w.layer) v.scene(w.ox, w.oy, floor(W * k), floor(H * k), k, s) end
      if t - saved > 5 then saved = t flush() end
    end
    function w:paint(x, y, width, height)
      self.ox, self.oy = x, y
      v.fill(x, y, width, height - 12, theme.window)
      v.text(x + 14, y + floor(H * k) + 9, C.fit(cur.help, width - 28, 14), theme.dim, 14)
      if last then v.scene(x, y, floor(W * k), floor(H * k), k, last) end
    end
    function w:tick() show() end
    local function to(x, y) return (x - w.ox) / k, (y - w.oy) / k end
    function w:down(x, y, b) if self.ox then x, y = to(x, y) if y < H then E.press(x, y, b) end end end
    function w:move(x, y) if not self.ox then return end E.mx, E.my = to(x, y) if cur.move then cur:move(E.mx, E.my) end end
    function w:up(x, y, b) if not self.ox then return end E.mx, E.my = to(x, y) E.held = false if cur.up then cur:up(E.mx, E.my, b) end end
    function w:key(q) local n = key(q) if n then local again = E.K[n] E.K[n] = true if cur.key then cur:key(n, again) end end end
    function w:keyup(q) local n = key(q) if n then E.K[n] = nil end end
    function w:release() E.K, E.held = {}, false end
    function w:closed() net.stop() flush() end
    -- game, which one, for whom, what
    function w:post(from, t)
      local game, to, what, rest = t:match("^game\t(%w+)\t([^\t]*)\t(%w*)\t?(.*)$")
      if game == id then net.hear(from, to, what, rest) end
    end
    return w
  end}
end
E.cur = function() return cur end
E.flush = flush
-- the same without a window, for a game that runs with its player: 0 down, 1 up, 2 moved, 3 wheel, 4 key, 5 key let go
function E.input(kind, x, y, mods, code)
  if kind == 0 then E.press(x, y, code)
  elseif kind == 1 then E.mx, E.my, E.held = x, y, false if cur.up then cur:up(x, y, code) end
  elseif kind == 2 then E.mx, E.my = x, y if cur.move then cur:move(x, y) end
  elseif kind == 4 then local n = key(code) if n then local again = E.K[n] E.K[n] = true if cur.key then cur:key(n, again) end end
  elseif kind == 5 then local n = key(code) if n then E.K[n] = nil end end
end
function E.release() E.K, E.held = {}, false end
return E
