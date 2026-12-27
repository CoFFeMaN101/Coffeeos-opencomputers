local C = ...
local v, theme = C.v, C.theme
-- 320 by 168 big points for the picture and 32 rows of them for the panel, each K by K
local K = 2.5
local FW, VH, PH = 800, 420, 80
local N, R = 25, 4 -- rooms R by R, a wall every six cells

-- what stands and walks around, 16 by 16
local function art(colors, rows)
  local back = {}
  for i, r in ipairs(rows) do back[i] = r:reverse() end
  return {colors .. "|" .. table.concat(rows, "/"), colors .. "|" .. table.concat(back, "/")}
end
local ROACH = {"..h........h....", "...h......h.....", "....rrrrrr......", "...rrrrrrrr.....", "..rryyrryyrr....", "..rrykrrykrr....", "..rrrrrrrrrr....", ".errkkkkkkrre...", "ee.rkwkwkwr.ee..", "e..rrkkkkrr..e..", "..errddddrre....", ".e.rrddddrr.e...", "e..rrddddrr..e..", "....rrddrr......", "...ee.rr.ee.....", "..ee......ee...."}
local SPOOK = {"......pppp......", "....pppppppp....", "...pppppppppp...", "..pppppppppppp..", "..ppggppppggpp..", "..ppgkppppgkpp..", "..pppppppppppp..", ".pppppkkkkppppp.", ".ppppkkkkkkpppp.", ".pppppkkkkppppp.", ".pppppppppppppp.", ".qppppppppppppq.", ".qqpppqqqqpppqq.", ".qq.qqq..qqq.qq.", "..q..q....q..q..", "................"}
local ART = {
  roach = art("h=5a2418,r=a83e28,y=ffe27a,k=180a08,w=f4ead8,e=6e2a1a,d=7a2c1c", ROACH),
  hurt = art("h=ffd8c8,r=ffb09c,y=ffffff,k=802018,w=ffffff,e=ffd8c8,d=ffc8b8", ROACH),
  spook = art("p=a99ac8,q=6f5f96,g=c8ff6a,k=1a1026", SPOOK),
  spookhurt = art("p=ffd8f0,q=e0a8d0,g=ffffff,k=803060", SPOOK),
  boss = art("g=5e8a34,o=3c5e22,y=ffd23c,r=ff4a2c,k=10180a,w=f4ead8,c=e8b13c", {"...c..c..c..c...", "...cccccccccc...", "..gggggggggggg..", ".gggggggggggggg.", ".ggyyyggggyyygg.", ".ggyrkggggyrkgg.", ".gggggggggggggg.", "ggkkkkkkkkkkkkgg", "ggkwkwkwkwkwkkgg", "ogkkkkkkkkkkkkgo", "ogkkwkwkwkwkwkgo", "oggkkkkkkkkkkggo", ".ogggoooooogggo.", ".o.gggoooogggo..", "...ggg....ggg...", "..oooo....oooo.."}),
  bosshurt = art("g=c8f0a0,o=a0d080,y=ffffff,r=ffffff,k=405020,w=ffffff,c=fff0b0", {"...c..c..c..c...", "...cccccccccc...", "..gggggggggggg..", ".gggggggggggggg.", ".ggyyyggggyyygg.", ".ggyrkggggyrkgg.", ".gggggggggggggg.", "ggkkkkkkkkkkkkgg", "ggkwkwkwkwkwkkgg", "ogkkkkkkkkkkkkgo", "ogkkwkwkwkwkwkgo", "oggkkkkkkkkkkggo", ".ogggoooooogggo.", ".o.gggoooogggo..", "...ggg....ggg...", "..oooo....oooo.."}),
  splat = art("r=7a2c1c,d=4a1a10,e=a83e28", {"................", "......e..r......", "...r...dd..e....", ".rrddrrddddrrr..", "rrdddddddddddrrr", "..rrrddddrrrr..."}),
  cup = art("s=cfc4bb,w=fff6ea,b=7a4526", {"...s..s.....", "..s..s......", "...s..s.....", ".wwwwwwww...", ".wbbbbbbww..", ".wwwwwwww.w.", ".wwwwwwww.w.", ".wwwwwwww.w.", ".wwwwwwwww..", ".wwwwwwww...", "..wwwwww....", "............"}),
  beans = art("t=c79a5e,y=8a6234,k=3a2214,u=7c5730", {"....tttttt......", "...tyttttyt.....", "...tttttttt.....", "..ttkkttkktt....", "..ttkttkkttt....", "..tttkkttkkt....", "..tttttttttt....", "..uuuuuuuuuu...."}),
  shield = art("a=5f86a8,b=a8c8e0,c=33506a", {"..aabbbbaa..", ".aabbbbbbaa.", ".aabbbbbbaa.", ".aaabbbbaaa.", ".caaabbaaac.", "..caaaaaac..", "..ccaaaacc..", "...ccaacc...", "....cccc...."}),
  grinder = art("g=8a8894,h=c8c6d0,b=6b3c20,o=c98b3c", {"................", ".ooooooooooo....", "gggggggggggggggg", "hhhhhhhhhhhhhhhh", ".gg.bb..........", "bbbbbb..........", "bbb............."}),
  turka = art("c=c9772c,l=f0a860,d=7a4418,b=3a2214", {"..............dd", "..bbbbbb....ddd.", ".llcccccc.ddd...", "..lccccccdd.....", "..lcccccc.......", ".llccccccc......", ".lccccccccc.....", ".cccccccccc.....", "..dddddddd......"}),
  keya = art("k=e8b13c,l=ffe08a", {".lkk.......", "lk.kk......", "k...kkkkkkk", "kk.kk..k.kk", ".kkk...k..."}),
  keyb = art("k=4f9ae0,l=a8d4ff", {".lkk.......", "lk.kk......", "k...kkkkkkk", "kk.kk..k.kk", ".kkk...k..."}),
  keyc = art("k=d8483a,l=ff9a8a", {".lkk.......", "lk.kk......", "k...kkkkkkk", "kk.kk..k.kk", ".kkk...k..."}),
  barrel = art("r=a8321e,s=d85a38,k=2a1a14,y=ffd23c,m=6e6a72", {"..mmmmmmmm..", ".rssrrrrrrr.", ".rssrrrrrrr.", ".mmmmmmmmmm.", ".rssryyrrrr.", ".rsryyyyrrr.", ".rsryykyrrr.", ".rssryyrrrr.", ".mmmmmmmmmm.", ".rssrrrrrrr.", ".rssrrrrrrr.", "..mmmmmmmm.."}),
  fire = art("r=e0461e,o=ff9a2c,y=fff0a0", {"..rrrr..", ".roooor.", "rooyyoor", "royyyyor", "royyyyor", "rooyyoor", ".roooor.", "..rrrr.."}),
  spit = art("r=6e8a1e,o=a8d83c,y=f0ffb0", {"..rrrr..", ".roooor.", "rooyyoor", "royyyyor", "royyyyor", "rooyyoor", ".roooor.", "..rrrr.."}),
  puff = art("a=e8d8c0,b=a89880", {"..b..a..", ".a.bb.b.", "b.aaaa..", ".baaaab.", ".b.aa.a.", "a.b..b.."}),
  boom = art("r=c8321a,o=ff8a24,y=ffe27a,w=fffbe8", {"...r....r...", ".r.roorr..r.", "..roooooor..", ".rooyyyyoor.", "rooyywwyyor.", ".oyywwwwyoor", "rooywwwwyyo.", ".royywwyyoor", ".rooyyyyoor.", "..rooooooor.", ".r..rroor...", "...r....r..."}),
  lamp = art("m=5a5660,y=ffe9a0,o=ffb84a", {"...mm...", "..mmmm..", ".myyyym.", ".oyyyyo.", "..oooo..", "...oo..."}),
}
-- hp, steps, the bite, the size, how far up, what it throws
local KINDS = {
  roach = {hp = 3, speed = 0.062, bite = 8, size = 0.8, worth = 50},
  spook = {hp = 5, speed = 0.045, bite = 10, size = 0.95, lift = 0.1, throws = "fire", worth = 100},
  boss = {hp = 34, speed = 0.05, bite = 22, size = 1.2, throws = "spit", worth = 500},
}
local SIZES = {cup = {0.42, 0}, beans = {0.3, 0}, shield = {0.34, 0}, grinder = {0.24, 0.05}, turka = {0.36, 0}, keya = {0.2, 0.25}, keyb = {0.2, 0.25}, keyc = {0.2, 0.25}, barrel = {0.62, 0}, fire = {0.26, 0.35}, spit = {0.3, 0.4}, puff = {0.24, 0.38}, boom = {1.1, 0}, splat = {0.18, 0}, lamp = {0.22, 0.78}}
local GLOW = {fire = true, spit = true, boom = true, keya = true, keyb = true, keyc = true, lamp = true}
local COLORS = {a = "жовтий", b = "синій", c = "червоний"}

-- the weapons in the hands: rectangles x, y, width, height, colour from the middle of the bottom
local GUNS = {
  {name = "Ложка", cost = 0, wait = 8, reach = 1.3, pellets = 1, power = 3, spread = 0, beep = 240, flash = false,
    {-4, -58, 8, 60, 0x9AA0AC}, {-3, -58, 3, 60, 0xD4D8E0}, {-13, -92, 26, 36, 0x9AA0AC}, {-10, -89, 20, 30, 0xC8CCD6}, {-8, -87, 7, 20, 0xF2F4F8}, {-10, -20, 20, 26, 0xD99A78}, {-10, -13, 20, 2, 0xA86A4C}, {-10, -5, 20, 2, 0xA86A4C}},
  {name = "Дробокавомолка", cost = 2, wait = 13, reach = 30, pellets = 7, power = 1, spread = 0.12, beep = 110, flash = 52},
  {name = "Автомолка", cost = 1, wait = 3, reach = 30, pellets = 1, power = 1.4, spread = 0.035, beep = 180, flash = 52},
  {name = "Турка-гармата", cost = 5, wait = 18, throws = true, beep = 80, flash = 50},
}
-- a thing that points away from the eye: wide and near at the bottom, narrow and far at the top, in steps like all the rest
local function away(g, l0, r0, y0, l1, r1, y1, steps, color)
  for i = 0, steps - 1 do
    local k = (i + 0.5) / steps
    -- what is far looks shorter
    k = k * 1.35 / (1 + 0.35 * k)
    local a, b = math.floor(y0 + (y1 - y0) * i / steps + 0.5), math.floor(y0 + (y1 - y0) * (i + 1) / steps + 0.5)
    local l, r = math.floor(l0 + (l1 - l0) * k + 0.5), math.floor(r0 + (r1 - r0) * k + 0.5)
    g[#g + 1] = {l, b, math.max(1, r - l), a - b, color}
  end
end
local function some(g, ...) for _, r in ipairs {...} do g[#g + 1] = r end end
local function hands(g, x)
  some(g, {-x - 13, -13, 15, 19, 0xD99A78}, {-x - 11, -15, 11, 2, 0xE8B090}, {-x - 13, -7, 15, 2, 0xA86A4C}, {x - 2, -13, 15, 19, 0xD99A78}, {x, -15, 11, 2, 0xE8B090}, {x - 2, -7, 15, 2, 0xA86A4C})
end
do
  -- two barrels that meet in the distance, seen from above and behind
  local g = GUNS[2]
  for q = -1, 1, 2 do
    local function strip(a, b, c, d, color) if q < 0 then away(g, -b, -a, -16, -d, -c, -49, 7, color) else away(g, a, b, -16, c, d, -49, 7, color) end end
    strip(1, 17, 0, 6, 0x5C5A62)
    if q < 0 then strip(12, 15, 4, 5, 0x35333A) strip(4, 8, 1, 3, 0xA3A0AA) else strip(14, 17, 5, 6, 0x35333A) strip(5, 9, 2, 3, 0xA3A0AA) end
  end
  away(g, -1, 1, -16, 0, 1, -49, 4, 0x24222A)
  some(g, {-7, -50, 14, 2, 0x7D7A86}, {-1, -53, 2, 4, 0xFFD58A}, {-12, -34, 24, 4, 0xC98B3C}, {-12, -34, 24, 1, 0xFFD58A})
  away(g, -28, 28, 4, -19, 19, -19, 4, 0x4A2C1A) some(g, {-19, -21, 38, 3, 0x7A4A2C}, {-3, -19, 6, 9, 0x7D7A86}, {-23, -6, 46, 2, 0x331C10})
  hands(g, 25)
  -- one barrel on a box with lamps, the beans in a tin at the side
  g = GUNS[3]
  away(g, -9, 9, -30, -4, 4, -49, 5, 0x6A6872) away(g, -6, -2, -30, -2, 0, -49, 5, 0xB4B2BC) away(g, 5, 9, -30, 2, 4, -49, 5, 0x3C3A44)
  some(g, {-5, -51, 10, 3, 0x8C8A96}, {-1, -54, 2, 3, 0xFFD58A})
  away(g, -30, -18, -16, -21, -13, -38, 4, 0xC98B3C) away(g, -30, -26, -16, -21, -18, -38, 4, 0xFFD58A)
  away(g, -26, 26, 4, -15, 15, -34, 6, 0x6E1F1A) some(g, {-15, -36, 30, 3, 0xB8433A}, {-13, -28, 26, 11, 0x2A1412}, {-10, -25, 6, 3, 0xFFD23C}, {-2, -25, 6, 3, 0x7BE07B}, {6, -25, 4, 3, 0xD8483A})
  hands(g, 24)
  -- the coffee pot lies on its side, its mouth away from us
  g = GUNS[4]
  away(g, -19, 19, -26, -10, 10, -46, 5, 0xC9772C) away(g, -15, -9, -26, -8, -4, -46, 5, 0xF0A860) away(g, 13, 19, -26, 6, 10, -46, 5, 0x7A4418)
  some(g, {-14, -50, 28, 5, 0xD98A3C}, {-14, -50, 28, 1, 0xFFD0A0})
  away(g, -29, 29, 4, -21, 21, -27, 5, 0xA85A1E) away(g, -23, -14, 4, -17, -10, -27, 5, 0xE89A4C) away(g, 20, 29, 4, 14, 21, -27, 5, 0x7A4418)
  some(g, {-21, -29, 42, 3, 0xF0A860}, {-26, -11, 52, 2, 0x7A4418})
  hands(g, 28)
end

-- numbers of the panel
local DIGITS = {["0"] = "757", ["-"] = ""}
do local F = {["0"] = {7, 5, 5, 5, 7}, ["1"] = {2, 6, 2, 2, 7}, ["2"] = {7, 1, 7, 4, 7}, ["3"] = {7, 1, 7, 1, 7}, ["4"] = {5, 5, 7, 1, 1}, ["5"] = {7, 4, 7, 1, 7}, ["6"] = {7, 4, 7, 5, 7}, ["7"] = {7, 1, 2, 2, 2}, ["8"] = {7, 5, 7, 5, 7}, ["9"] = {7, 5, 7, 1, 7}, ["%"] = {5, 1, 2, 4, 5}} DIGITS = F end
local function number(s)
  local rows = {}
  for j = 1, 5 do
    local r = {}
    for c in s:gmatch(".") do local b = DIGITS[c][j] local k = j < 3 and "r" or "d" r[#r + 1] = (b & 4 > 0 and k or ".") .. (b & 2 > 0 and k or ".") .. (b & 1 > 0 and k or ".") .. "." end
    rows[j] = table.concat(r)
  end
  return "r=ff5a3c,d=d8321e|" .. table.concat(rows, "/")
end
-- the cup looks worse and worse
local function face(hp, hurt, dead)
  local eye = dead and {"..k.k..k.k", "...k....k."} or hurt and {".kk....kk.", "..kk..kk.."} or hp > 75 and {".kk....kk.", ".kk....kk."} or hp > 45 and {".kk....kk.", "..k....k.."} or hp > 20 and {"kk......kk", ".kk....kk."} or {"k.k....k.k", ".k......k."}
  local mouth = dead and {"..kkkkkk..", ".k......k."} or hurt and {"...kkkk...", "...krrk..."} or hp > 75 and {".k......k.", "..kkkkkk.."} or hp > 45 and {"..........", "..kkkkkk.."} or hp > 20 and {"...kkkk...", "..k....k.."} or {"..kkkkk...", ".k.rr..k.."}
  local rows = {".wwwwwwwwww....", "wbbbbbbbbbbw...", "wwwwwwwwwwwwww."}
  for _, l in ipairs {eye[1], eye[2], "..........", mouth[1], mouth[2]} do rows[#rows + 1] = "w" .. l:gsub("%.", "w") .. "w.w" .. "." end
  rows[7] = rows[7]:sub(1, 12) .. "ww."
  rows[#rows + 1] = "wwwwwwwwwwww..." rows[#rows + 1] = ".wwwwwwwwww...."
  local function set(r, c, k) rows[r] = rows[r]:sub(1, c - 1) .. k .. rows[r]:sub(c + 1) end
  -- cracks and drops of coffee
  if hp <= 75 then set(3, 9, "g") set(4, 10, "g") end
  if hp <= 45 then set(6, 2, "b") set(7, 2, "b") set(9, 5, "g") set(9, 6, "g") end
  if hp <= 20 then set(3, 4, "g") set(4, 4, "b") set(5, 4, "b") set(6, 11, "b") set(7, 11, "b") set(8, 11, "b") end
  return "w=f2e6d6,b=6b3c20,k=22140e,r=d8321e,g=8a7a6c|" .. table.concat(rows, "/")
end

return {name = "Підвал", color = 0x7A2E2E, new = function()
  local w = {w = FW + 28, h = VH + PH + 64, fixed = true, every = 0.05, held = {}}
  local mouse, turn = nil, 0
  local function wall(x, y)
    x, y = x // 1, y // 1
    if x < 0 or y < 0 or x >= N or y >= N then return true end
    local k = y * N + x
    if w.doors[k] then return w.doors[k].open < 0.75 end
    return w.map[k] ~= "."
  end

  -- ------------------------------------------------------------------ a new cellar

  local function build()
    local m = {}
    local function zone(rx, ry) return ({"1", "2", "3", "5"})[((rx // 2) + (ry // 2) * 2 + w.level) % 4 + 1] end
    for y = 0, N - 1 do for x = 0, N - 1 do m[y * N + x] = (x % 6 == 0 or y % 6 == 0) and zone(math.min(R - 1, x // 6), math.min(R - 1, y // 6)) or "." end end
    -- a tree of rooms, from the first one
    local first = math.random(R) - 1
    local up, deep, order, link = {[first] = -1}, {[first] = 0}, {first}, {}
    local stack = {first}
    while #stack > 0 do
      local k = stack[#stack]
      local l = {}
      for _, d in ipairs {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do local x, y = k % R + d[1], k // R + d[2] if x >= 0 and y >= 0 and x < R and y < R and not up[y * R + x] then l[#l + 1] = y * R + x end end
      if #l == 0 then table.remove(stack) else local n = l[math.random(#l)] up[n], deep[n], order[#order + 1], stack[#stack + 1] = k, deep[k] + 1, n, n end
    end
    local last = first
    for k, d in pairs(deep) do if d > deep[last] then last = k end end
    local function under(k, top) while k ~= -1 do if k == top then return true end k = up[k] end return false end
    local path = {}
    do local k = last while k ~= first do table.insert(path, 1, k) k = up[k] end end
    -- locks stand on the way to the exit, the key to each lies before it
    local locks, keys, busy = {}, {}, {[first] = true, [last] = true}
    local colors = {"a", "b", "c"}
    local count = math.min(3, 1 + w.level // 2, #path - 1)
    for i = 1, count do
      local at = path[math.max(i + 1, math.floor(#path * i / count + 0.5))]
      if at and not locks[at] then locks[at] = colors[i] end
    end
    local open = {}
    for i = 1, #path do
      local c = locks[path[i]]
      if c then
        local l = {}
        for _, k in ipairs(order) do
          if not under(k, path[i]) and k ~= first and not busy[k] then
            -- not behind a later lock and, when it can be, behind the lock before
            local fine = true
            for q, o in pairs(locks) do if o > c and under(k, q) then fine = false end end
            if fine then l[#l + 1] = k if open[1] and under(k, open[#open]) then l[#l + 1] = k l[#l + 1] = k end end
          end
        end
        local k = l[1] and l[math.random(#l)] or up[path[i]]
        keys[#keys + 1], busy[k] = {c, k}, true
        open[#open + 1] = path[i]
      end
    end
    -- a dead end becomes a hidden room
    local leaf = {}
    for _, k in ipairs(order) do leaf[k] = true end
    for _, k in ipairs(order) do if up[k] ~= -1 then leaf[up[k]] = nil end end
    local hidden, found = {}, 0
    for _, k in ipairs(order) do if leaf[k] and not busy[k] and found < 2 and not locks[k] then hidden[k], found = true, found + 1 end end
    w.doors = {}
    local function between(a, b)
      local x, y = math.min(a % R, b % R), math.min(a // R, b // R)
      if a // R == b // R then return x * 6 + 6, y * 6 + 3, 0, 1 else return x * 6 + 3, y * 6 + 6, 1, 0 end
    end
    for _, k in ipairs(order) do
      if up[k] ~= -1 then
        local x, y = between(k, up[k])
        local c = locks[k] or hidden[k] and "s" or math.random() < 0.6 and "d"
        m[y * N + x] = c or "."
        if c then w.doors[y * N + x] = {kind = c, open = 0} end
      end
    end
    -- ways round, but never round a lock or into a hidden room
    for k = 0, R * R - 1 do
      for _, n in ipairs {k % R < R - 1 and k + 1 or false, k // R < R - 1 and k + R or false} do
        if n and up[k] ~= n and up[n] ~= k and not hidden[k] and not hidden[n] and math.random() < 0.4 then
          local same = true
          for q in pairs(locks) do if under(k, q) ~= under(n, q) then same = false end end
          if same then
            local x, y, a, b = between(k, n)
            for i = -1, 1 do if i == 0 or math.random() < 0.7 then m[(y + b * i) * N + x + a * i] = "." end end
          end
        end
      end
    end
    -- the rooms differ
    local free = {}
    for k = 0, R * R - 1 do
      local x, y, z = k % R * 6 + 1, k // R * 6 + 1, zone(k % R, k // R)
      local s = (k == first or hidden[k]) and 1 or math.random(4)
      if s == 2 then for _, p in ipairs {{1, 1}, {3, 1}, {1, 3}, {3, 3}} do m[(y + p[2]) * N + x + p[1]] = z end
      elseif s == 3 then for _, a in ipairs {0, 1, 3, 4} do for _, b in ipairs {0, 4} do m[(y + b) * N + x + a] = z end end
      elseif s == 4 then for _, a in ipairs {0, 4} do for _, b in ipairs {0, 4} do m[(y + b) * N + x + a] = z end end end
      free[k] = {}
      for a = 0, 4 do for b = 0, 4 do if m[(y + b) * N + x + a] == "." then table.insert(free[k], math.random(#free[k] + 1), {x + a + 0.5, y + b + 0.5}) end end end
    end
    w.things, w.kills, w.killed, w.items, w.taken, w.secrets, w.secret, w.time = {}, 0, 0, 0, 0, found, 0, 0
    local function put(kind, k)
      local p = table.remove(free[k])
      if not p then return end
      local t = {kind = kind, x = p[1], y = p[2]}
      local q = KINDS[kind]
      if q then t.hp, t.foe = q.hp + (kind == "boss" and w.level * 3 or 0), true w.kills = w.kills + 1
      elseif kind == "barrel" then t.hp = 2
      elseif kind ~= "lamp" then t.item = true if not kind:find("^key") then w.items = w.items + 1 end end
      w.things[#w.things + 1] = t
    end
    -- the way out glows on an outer wall of the last room, or in its middle
    local ex, ey = last % R * 6 + 3, last // R * 6 + 3
    w.exit = ey * N + ex
    m[w.exit] = "4"
    for i = #free[last], 1, -1 do if free[last][i][1] // 1 == ex and free[last][i][2] // 1 == ey then table.remove(free[last], i) end end
    for _, q in ipairs(keys) do put("key" .. q[1], q[2]) end
    local rooms = {}
    for _, k in ipairs(order) do if k ~= first then rooms[#rooms + 1] = k if not hidden[k] then put("lamp", k) end end end
    for k in pairs(hidden) do put(({"shield", "turka", "grinder"})[math.random(w.level < 3 and 1 or 3)], k) put("cup", k) put("beans", k) put("beans", k) end
    local function some() local k repeat k = rooms[math.random(#rooms)] until not hidden[k] return k end
    for _, k in ipairs(rooms) do if not hidden[k] then
      for _ = 1, math.random(0, math.min(3, 1 + w.level // 3)) + (deep[k] > 3 and 1 or 0) do put("roach", k) end
      if math.random() < 0.18 + w.level * 0.08 then put("spook", k) end
      if math.random() < 0.4 then for _ = 1, math.random(2) do put("barrel", k) end end
    end end
    if w.level % 3 == 0 then put("boss", last) end
    for _ = 1, 4 do put("cup", some()) end
    for _ = 1, 6 + w.level // 2 do put("beans", some()) end
    put("shield", some())
    put("beans", first)
    if w.level == 2 and not w.guns[3] then put("grinder", some()) end
    if w.level == 3 and not w.guns[4] then put("turka", some()) end
    w.map, w.keys, w.seen = m, {}, {}
    w.X, w.Y = first % R * 6 + 3.5, first // R * 6 + 3.5
    -- facing the first door
    local x, y = between(order[2], first)
    w.a = math.atan(y + 0.5 - w.Y, x + 0.5 - w.X)
    w.cells = nil
    w.pain, w.flash, w.kick, w.cool, w.glad = 0, 0, 0, 0, 0
  end
  function w:new()
    self.level, self.hp, self.armor, self.ammo, self.score, self.gun, self.guns = 1, 100, 0, 40, 0, 2, {true, true}
    self.over, self.go, self.done, self.stop = false, false, nil, false
    build()
  end
  local function say(t, long) w.news, w.newsTill = t, w.time + (long or 50) end

  -- ------------------------------------------------------------------ the picture

  function w:view()
    local ox, oy = self.ox, self.oy
    if not self.cells then local l = {} for i = 0, N * N - 1 do l[i + 1] = self.map[i] end self.cells = "M " .. N .. " " .. table.concat(l) end
    local t = {self.cells, string.format("C %.3f %.3f %.4f %s", self.X, self.Y, self.a, self.flash > 0 and "1.35" or "1")}
    for k, d in pairs(self.doors) do if d.open > 0 then t[#t + 1] = string.format("D %d %.2f", k, d.open) end end
    local used = {}
    local dx, dy = math.cos(self.a), math.sin(self.a)
    for _, e in ipairs(self.things) do
      local rx, ry = e.x - self.X, e.y - self.Y
      local far = rx * dx + ry * dy
      if far > 0.1 and far < 16 then
        local kind, s = e.kind, KINDS[e.kind]
        local size, lift = s and s.size or SIZES[kind][1], s and s.lift or SIZES[kind] and SIZES[kind][2] or 0
        local look = e.hit and s and (kind == "roach" and "hurt" or kind .. "hurt") or kind
        -- walking: the picture looks left, then right
        local side = s and e.awake and self.time // 5 % 2 == 1 and 2 or 1
        if kind == "spook" then lift = lift + math.sin(self.time * 0.15 + e.x) * 0.04 end
        if e.grow then size = size * e.grow end
        local id = look .. side
        if not used[id] then used[id] = true t[#t + 1] = "A " .. id .. " " .. ART[look][side] end
        t[#t + 1] = string.format("S %s %.2f %.2f %.2f %.2f %d", id, e.x, e.y, size, lift, GLOW[kind] and 1 or 0)
      end
    end
    v.clip()
    v.view(ox, oy, FW, VH, 320, 168, table.concat(t, "\n"))
    v.clip(ox, oy, FW, VH)
    -- what is in the hands
    local g = GUNS[self.gun]
    local walk = (self.walk or 0) * 0.42
    local swing = self.gun == 1 and self.kick or 0
    local gx, gy = ox + FW / 2 + ((C.near and math.sin(walk) * 2.5 or math.sin(walk) * 5 // 1) - swing * 6) * K, oy + VH + ((math.abs(math.cos(walk)) * (C.near and 2 or 4) + (self.gun == 1 and 0 or self.kick) + (self.raise or 0) * 8) // (C.near and 0.4 or 1) * (C.near and 0.4 or 1)) * K
    if self.flash > 0 and g.flash then v.circle(gx, gy - g.flash * K, 46, 0xFFB84A) v.circle(gx, gy - (g.flash - 2) * K, 27, 0xFFF6D8) end
    for _, r in ipairs(g) do v.fill(gx + r[1] * K, gy + r[2] * K, r[3] * K, r[4] * K, r[5]) end
    if self.gun ~= 1 then v.fill(ox + FW / 2 - 2, oy + VH / 2 - 2, 4, 4, 0xFFFFFF, 0.65) end
    if self.pain > 0 then v.fill(ox, oy, FW, VH, 0xC81E14, self.pain * 0.07) elseif self.glad > 0 then v.fill(ox, oy, FW, VH, 0xFFD23C, self.glad * 0.05) end
    if self.newsTill and self.newsTill > self.time then v.text(ox + 14, oy + 11, self.news, 0x000000, 18, "bold") v.text(ox + 12, oy + 9, self.news, 0xFFD58A, 18, "bold") end
    if self.plan then
      -- the plan of the cellar: only what has been seen
      local rows = {}
      local px, py = self.X // 1, self.Y // 1
      for y = 0, N - 1 do
        local r = {}
        for x = 0, N - 1 do
          local k = y * N + x
          local c = self.map[k]
          r[x + 1] = x == px and y == py and "@" or not self.seen[k] and "." or c == "." and "f" or (c == "a" or c == "b" or c == "c" or c == "d" or c == "4") and c or "#"
        end
        rows[y + 1] = table.concat(r)
      end
      v.fill(ox + FW - 222, oy + 12, 210, 210, 0x0E0A0C, 0.8, 6)
      C.pix(ox + FW - 217, oy + 17, 8, "#=b0a090,f=3a302a,d=8a7a6c,a=e8b13c,b=4f9ae0,c=d8483a,4=3ce696,@=ffffff|" .. table.concat(rows, "/"))
    end
    if self.over or not self.go or self.stop then
      v.fill(ox + FW / 2 - 300, oy + 78, 600, 250, 0x0E0A0C, 0.88, 14)
      local function line(y, a, c, z, f) C.middle(ox, oy + y, FW, 28, a, c or 0xC9BDB2, z or 16, f) end
      if self.stop then line(96, "Пауза", 0xFFD58A, 34, "bold") line(290, "P або клік — далі", 0xFFFFFF, 16, "bold")
      else line(96, self.over and "Кава розлита" or "Підвал", self.over and 0xFF5A3C or 0xFFD58A, 34, "bold") line(290, self.over and "Enter — почати" or "Enter або клік — почати", 0xFFFFFF, 16, "bold") end
      if self.over then line(144, "Рівень " .. self.level .. ", рахунок " .. self.score) else line(144, "Знайди зелений вихід. Замкнені двері відчиняє ключ того ж кольору") end
      line(176, "W A S D — йти, Shift — бігти, ← → або мишка — поворот")
      line(202, "Пробіл або клік — вогонь, 1–4 — зброя")
      line(228, "E — оглянути стіну: деякі відчиняються")
      line(254, "M — план підвалу, P — пауза, вона ж звільняє мишку")
    end
    if self.done then
      local d = self.done
      v.fill(ox, oy, FW, VH, 0x14100E, 0.93)
      C.middle(ox, oy + 40, FW, 50, "Рівень " .. self.level .. " пройдено", 0xFFD58A, 38, "bold")
      for i, l in ipairs(d) do
        local y = oy + 118 + (i - 1) * 46
        v.text(ox + 210, y, l[1], 0xC9BDB2, 24, "bold")
        C.pix(ox + 590 - #l[2] * 4 * 6, y, 6, number(l[2]))
      end
      C.middle(ox, oy + 350, FW, 30, "Enter — глибше", 0xFFFFFF, 18, "bold")
    end
    v.clip()
  end

  local wasPanel
  local function panel(all)
    local ox, oy = w.ox, w.oy + VH
    local keys = (w.keys.a and "a" or "") .. (w.keys.b and "b" or "") .. (w.keys.c and "c" or "")
    local hurt = w.pain > 2 and not w.over
    local now = table.concat({w.hp // 1, w.ammo, w.armor // 1, w.level, keys, w.gun, #w.guns, tostring(hurt), tostring(w.over), w.score}, " ")
    if not all and now == wasPanel then return end
    wasPanel = now
    v.fill(ox, oy, FW, PH, 0x5A4A40)
    for i = 0, 70 do v.fill(ox + i * 137 % 797, oy + 5 + i * 53 % 72, 5, 2, i % 2 == 0 and 0x64534A or 0x4E4038) end
    v.fill(ox, oy, FW, 3, 0x8A7466)
    for _, x in ipairs {155, 340, 460, 645} do v.fill(ox + x, oy + 3, 3, PH - 3, 0x2A201C) end
    local function box(x, width, s, label)
      local wide = (#s * 4 - 1) * 8
      C.pix(ox + x + (width - wide) / 2, oy + 9, 8, number(s))
      C.middle(ox + x, oy + 54, width, 22, label, 0xE8D6C4, 13, "bold")
    end
    box(0, 155, string.format("%d", w.ammo), "ЗЕРНА")
    box(158, 182, string.format("%d%%", math.max(0, w.hp // 1)), "ЖИТТЯ")
    v.fill(ox + 354, oy + 5, 93, 72, 0x2A201C)
    C.pix(ox + 358, oy + 11, 6, face(w.hp, hurt, w.over))
    box(463, 182, string.format("%d%%", w.armor // 1), "БРОНЯ")
    v.text(ox + 660, oy + 7, "РІВЕНЬ " .. w.level, 0xE8D6C4, 13, "bold")
    for i, c in ipairs {"a", "b", "c"} do C.pix(ox + 660 + (i - 1) * 42, oy + 29, 3, w.keys[c] and ART["key" .. c][1] or "k=3a2e28|.kkk......./kk.kk....../k...kkkkkkk/kk.kk..k.kk/.kkk...k...") end
    for i = 1, 4 do C.middle(ox + 654 + (i - 1) * 32, oy + 52, 28, 22, tostring(i), i == w.gun and 0xFFD58A or w.guns[i] and 0xB8A698 or 0x3A2E28, 16, "bold") end
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    self.px, self.py, self.pw, self.ox, self.oy = x, y, width, x + 14, y + 10
    self:view()
    panel(true)
  end

  -- ------------------------------------------------------------------ what happens

  local function sees(x, y, t)
    local d = math.sqrt((t.x - x) ^ 2 + (t.y - y) ^ 2)
    local n = d * 4 // 1
    for i = 1, n do local k = i / (n + 1) if wall(x + (t.x - x) * k, y + (t.y - y) * k) then return false, d end end
    return true, d
  end
  local blast
  local function drop(t) for i, q in ipairs(w.things) do if q == t then table.remove(w.things, i) return end end end
  local function effect(kind, x, y, life, grow) w.things[#w.things + 1] = {kind = kind, x = x, y = y, life = life, grow = grow} end
  local function harm(t, n)
    if not t.hp or t.hp <= 0 then return end
    t.hp, t.hit, t.awake = t.hp - n, 3, true
    if t.hp > 0 then return end
    drop(t)
    if t.kind == "barrel" then blast(t.x, t.y, 1) return end
    w.killed, w.score = w.killed + 1, w.score + KINDS[t.kind].worth
    effect("splat", t.x, t.y)
    if t.kind == "boss" then say("Старий тарган переможений!", 80) w.things[#w.things + 1] = {kind = "cup", x = t.x, y = t.y, item = true} w.items = w.items + 1
    elseif math.random() < 0.3 then w.things[#w.things + 1] = {kind = "beans", x = t.x, y = t.y, item = true} w.items = w.items + 1 end
  end
  local function pain(n)
    local keep = math.min(w.armor, n * 0.5)
    w.armor, w.hp = w.armor - keep, w.hp - (n - keep)
    w.pain = math.min(8, 3 + n // 4)
  end
  function blast(x, y, size)
    effect("boom", x, y, 7, size)
    C.beep(70, 0.06)
    local l = {}
    for _, t in ipairs(w.things) do if t.hp and (t.x - x) ^ 2 + (t.y - y) ^ 2 < 4.4 then l[#l + 1] = t end end
    for _, t in ipairs(l) do local see, d = sees(x, y, t) if see then harm(t, 9 - d * 3) end end
    local see, d = sees(x, y, {x = w.X, y = w.Y})
    if see and d < 2 then pain(38 - d * 15) end
  end

  function w:shoot()
    local g = GUNS[self.gun]
    if not self.go or self.over or self.done or self.stop or self.cool > 0 then return end
    if self.ammo < g.cost then
      self.cool = 6
      C.beep(150, 0.02)
      say("Зерна скінчились", 20)
      self.last = self.last or self.gun
      self.gun = self.ammo > 0 and self.guns[3] and self.gun ~= 3 and 3 or 1
      return
    end
    self.ammo, self.cool, self.flash, self.kick = self.ammo - g.cost, g.wait, g.flash and 2 or 0, self.gun == 3 and 2 or 6
    C.beep(g.beep, 0.02)
    if g.throws then
      self.things[#self.things + 1] = {kind = "boom", grow = 0.2, lob = true, x = self.X + math.cos(self.a) * 0.4, y = self.Y + math.sin(self.a) * 0.4, vx = math.cos(self.a) * 0.42, vy = math.sin(self.a) * 0.42}
      return
    end
    -- who can be hit at all
    local l = {}
    for _, t in ipairs(self.things) do
      if t.hp then
        local off = math.atan(t.y - self.Y, t.x - self.X) - self.a
        off = (off + math.pi) % (2 * math.pi) - math.pi
        if math.abs(off) < 0.75 then local see, d = sees(self.X, self.Y, t) if see and d < g.reach then l[#l + 1] = {t, off, d, math.atan((KINDS[t.kind] and KINDS[t.kind].size or 0.6) * 0.42 / d) + 0.015} end end
      end
      -- a shot is heard
      if t.foe and not t.awake and (t.x - self.X) ^ 2 + (t.y - self.Y) ^ 2 < 40 then t.awake = true end
    end
    table.sort(l, function(a, b) return a[3] < b[3] end)
    for i = 1, g.pellets do
      local turned = (math.random() - 0.5) * 2 * g.spread
      if i == 1 then turned = turned * 0.3 end
      local hit
      for _, e in ipairs(l) do if e[1].hp > 0 and math.abs(e[2] - turned) < e[4] + (self.gun == 1 and 0.3 or 0) then hit = e[1] break end end
      if hit then harm(hit, g.power)
      elseif i < 3 and g.reach > 5 then
        -- plaster flies where the wall is
        local a = self.a + turned
        for s = 1, 40 do local x, y = self.X + math.cos(a) * s * 0.25, self.Y + math.sin(a) * s * 0.25 if wall(x, y) then effect("puff", x - math.cos(a) * 0.3, y - math.sin(a) * 0.3, 3) break end end
      end
    end
  end

  local function take(t)
    local k = t.kind
    if k == "cup" then if w.hp >= 100 then return end w.hp = math.min(100, w.hp + 25) say("Гаряча кава: +25 життя", 30)
    elseif k == "beans" then if w.ammo >= 200 then return end w.ammo = math.min(200, w.ammo + 14) say("Мішечок зерен", 30) if w.last then w.gun, w.last = w.last, nil end
    elseif k == "shield" then if w.armor >= 100 then return end w.armor = math.min(100, w.armor + 50) say("Кришка від каструлі: +50 броні", 40)
    elseif k == "grinder" then w.ammo = math.min(200, w.ammo + 30) if not w.guns[3] then w.guns[3], w.gun = true, 3 end say("Автомолка!", 50)
    elseif k == "turka" then w.ammo = math.min(200, w.ammo + 25) if not w.guns[4] then w.guns[4], w.gun = true, 4 end say("Турка-гармата! Не стріляй упритул", 60)
    else local c = k:sub(4) w.keys[c] = true say("Є " .. COLORS[c] .. " ключ", 60) end
    if k:sub(1, 3) ~= "key" then w.taken = w.taken + 1 end
    w.score, w.glad = w.score + 10, 3
    drop(t)
    C.beep(k:sub(1, 3) == "key" and 1200 or 950, 0.03)
  end
  local function touch(k, hand)
    local d = w.doors[k]
    if not d or d.open > 0 then return end
    if d.kind == "s" then if not hand then return end w.secret, w.score = w.secret + 1, w.score + 150 say("Знайдено схованку!", 60) C.beep(700, 0.05) C.beep(1000, 0.05)
    elseif d.kind ~= "d" and not w.keys[d.kind] then if (w.newsTill or 0) < w.time + 20 then say("Потрібен " .. COLORS[d.kind] .. " ключ", 40) C.beep(160, 0.03) end return end
    d.going = true
    d.open = 0.05
    C.beep(130, 0.03)
  end
  local function finish()
    local function part(a, b) return string.format("%d%%", b == 0 and 100 or a * 100 // b) end
    local s = w.time // 20
    w.score = w.score + 200 + math.max(0, 180 - s)
    w.done = {{"Жуки", part(w.killed, w.kills)}, {"Речі", part(math.min(w.taken, w.items), w.items)}, {"Схованки", part(w.secret, w.secrets)}, {"Секунди", string.format("%d", s)}, {"Рахунок", string.format("%d", w.score)}}
    C.beep(700, 0.06) C.beep(900, 0.06) C.beep(1300, 0.1)
    C.draw(w)
  end

  function w:tick()
    if not self.go or self.over or self.done or self.stop or not self.ox then return end
    v.setLayer(self.layer)
    self.time = self.time + 1
    local h = self.held
    local function on(...) for _, k in ipairs {...} do if h[k] then return 1 end end return 0 end
    self.a = self.a + (on(262) - on(263)) * 0.095 + turn
    turn = 0
    local f, s = on(87, 265) - on(83, 264), on(68) - on(65)
    local fast = on(340, 344) == 1
    if f ~= 0 or s ~= 0 then
      local n = (fast and 0.15 or 0.09) / math.sqrt(f * f + s * s)
      local B = 0.24
      for _ = 1, 2 do
        local mx, my = (math.cos(self.a) * f - math.sin(self.a) * s) * n, (math.sin(self.a) * f + math.cos(self.a) * s) * n
        local ax, ay = self.X + mx + (mx > 0 and B or -B), self.Y + my + (my > 0 and B or -B)
        if not wall(ax, self.Y + B) and not wall(ax, self.Y - B) then self.X = self.X + mx else touch(self.Y // 1 * N + ax // 1) end
        if not wall(self.X + B, ay) and not wall(self.X - B, ay) then self.Y = self.Y + my else touch(ay // 1 * N + self.X // 1) end
      end
      self.walk = (self.walk or 0) + (fast and 1.6 or 1)
    end
    -- what is seen goes to the plan
    if self.time % 3 == 0 then
      for i = -3, 3 do
        local a = self.a + i * 0.2
        local x, y = math.cos(a) * 0.5, math.sin(a) * 0.5
        for q = 0, 18 do
          local cx, cy = (self.X + x * q) // 1, (self.Y + y * q) // 1
          if cx < 0 or cy < 0 or cx >= N or cy >= N then break end
          self.seen[cy * N + cx] = true
          if wall(cx, cy) then break end
        end
      end
    end
    if h[32] or self.mouseFire then self:shoot() if self.gun ~= 3 then self.mouseFire = nil end end
    self.cool, self.flash, self.kick, self.pain, self.glad = math.max(0, self.cool - 1), math.max(0, self.flash - 1), math.max(0, self.kick - 1), math.max(0, self.pain - 1), math.max(0, self.glad - 1)
    self.raise = math.max(0, (self.raise or 0) - 1.5)
    -- doors go up, and down again when nobody stands under them
    for k, d in pairs(self.doors) do
      if d.going then
        d.open = math.min(1, d.open + 0.12)
        if d.open == 1 then d.going, d.shut = nil, d.kind == "d" and 90 or nil end
      elseif d.shut then
        d.shut = d.shut - 1
        if d.shut <= 0 then
          local x, y = k % N + 0.5, k // N + 0.5
          local free = math.abs(self.X - x) > 0.9 or math.abs(self.Y - y) > 0.9
          if free then for _, t in ipairs(self.things) do if t.foe and math.abs(t.x - x) < 0.9 and math.abs(t.y - y) < 0.9 then free = false break end end end
          if free then d.open = d.open - 0.12 if d.open <= 0 then d.open, d.shut = 0, nil end else d.shut = 20 if d.open < 1 then d.going, d.shut = true, nil end end
        end
      end
    end
    local l = {}
    for i, t in ipairs(self.things) do l[i] = t end
    for i, t in ipairs(l) do
      local d = math.sqrt((t.x - self.X) ^ 2 + (t.y - self.Y) ^ 2)
      if t.hit then t.hit = t.hit > 1 and t.hit - 1 or nil end
      if t.life then
        t.life = t.life - 1
        if t.kind == "boom" then t.grow = (t.grow or 1) * 1.06 end
        if t.life <= 0 then drop(t) end
      elseif t.vx then
        -- something flies
        for _ = 1, 2 do
          if not t.gone then
            t.x, t.y = t.x + t.vx / 2, t.y + t.vy / 2
            local hit = wall(t.x, t.y)
            if t.lob then for _, q in ipairs(l) do if q.hp and q.hp > 0 and (q.x - t.x) ^ 2 + (q.y - t.y) ^ 2 < 0.2 then hit = true end end
            elseif (self.X - t.x) ^ 2 + (self.Y - t.y) ^ 2 < 0.16 then hit = true pain(t.power) C.beep(200, 0.02)
            else for _, q in ipairs(l) do if q.kind == "barrel" and q.hp > 0 and (q.x - t.x) ^ 2 + (q.y - t.y) ^ 2 < 0.12 then hit = true harm(q, 2) end end end
            if hit then
              t.gone = true
              drop(t)
              if t.lob then blast(t.x - t.vx * 0.6, t.y - t.vy * 0.6, 1.1) else effect("puff", t.x - t.vx, t.y - t.vy, 3) end
            end
          end
        end
      elseif t.foe and t.hp > 0 then
        local k = KINDS[t.kind]
        if not t.awake then if d < 9 and (self.time + i) % 4 == 0 and sees(t.x, t.y, {x = self.X, y = self.Y}) then t.awake = true end
        else
          t.rest = math.max(0, (t.rest or 0) - 1)
          if d > 0.75 and t.rest == 0 and not t.hit and d < 14 then
            -- it comes a little from the side, not in a line with the others
            local a = math.atan(self.Y - t.y, self.X - t.x) + math.sin(self.time * 0.05 + i) * (d > 2 and 0.6 or 0.1)
            local mx, my = math.cos(a) * k.speed, math.sin(a) * k.speed
            local ax, ay = t.x + mx + (mx > 0 and 0.3 or -0.3), t.y + my + (my > 0 and 0.3 or -0.3)
            local function knock(x, y) local q = self.doors[y // 1 * N + x // 1] if q and q.kind == "d" and q.open == 0 then q.going, q.open = true, 0.05 end end
            if not wall(ax, t.y) then t.x = t.x + mx else knock(ax, t.y) end
            if not wall(t.x, ay) then t.y = t.y + my else knock(t.x, ay) end
          end
          t.bite = math.max(0, (t.bite or 10) - 1)
          if t.bite == 0 then
            if d < 0.95 then pain(k.bite) t.bite = 16 C.beep(220, 0.02)
            elseif k.throws and d < 10 and (self.time + i) % 3 == 0 and sees(t.x, t.y, {x = self.X, y = self.Y}) then
              local a = math.atan(self.Y - t.y, self.X - t.x)
              for q = t.kind == "boss" and -1 or 0, t.kind == "boss" and 1 or 0 do
                self.things[#self.things + 1] = {kind = k.throws, x = t.x + math.cos(a) * 0.4, y = t.y + math.sin(a) * 0.4, vx = math.cos(a + q * 0.2) * 0.2, vy = math.sin(a + q * 0.2) * 0.2, power = 9 + self.level // 2}
              end
              t.bite, t.rest = math.random(34, 60), 8
              C.beep(420, 0.02)
            end
          end
        end
      elseif t.item and d < 0.6 then take(t) end
    end
    if self.hp <= 0 then self.hp, self.over = 0, true C.best("cellar", self.score, true) C.beep(120, 0.4) C.draw(self) return end
    if math.abs(self.X - self.exit % N - 0.5) < 0.92 and math.abs(self.Y - self.exit // N - 0.5) < 0.92 then finish() return end
    self:view()
    panel()
  end
  function w:key(k)
    self.held[k] = true
    if k == 257 then
      if self.done then self.done = nil self.level, self.ammo = self.level + 1, math.min(200, self.ammo + 10) build() C.best("cellar", self.score, true) C.draw(self)
      elseif self.over or not self.go then if self.over then self:new() end self.go = true C.draw(self) end
    elseif k == 80 and self.go and not self.over and not self.done then self.stop = not self.stop C.draw(self)
    elseif k == 77 then self.plan = not self.plan
    elseif k >= 49 and k <= 52 and self.guns[k - 48] and self.gun ~= k - 48 then self.gun, self.last, self.raise, self.cool = k - 48, nil, 6, 5 say(GUNS[self.gun].name, 25)
    elseif k == 69 and self.go then
      for i = 1, 5 do local x, y = (self.X + math.cos(self.a) * i * 0.3) // 1, (self.Y + math.sin(self.a) * i * 0.3) // 1 local q = y * N + x if self.doors[q] and self.doors[q].open == 0 then touch(q, true) break end end
    end
  end
  function w:keyup(k) self.held[k] = nil end
  function w:release() if self.layer and not self.min and self:catches() then self.stop = true C.draw(self) end self.held = {} mouse, turn, self.mouseFire = nil, 0, nil end
  function w:catches() return self.go and not self.over and not self.done and not self.stop end
  -- where it runs with its player, the head turns at once and not with the next step
  local function look(x) if C.near then w.a = w.a + x C.near(x) else turn = turn + x end end
  function w:turned(x) mouse = nil look(x) end
  function w:down(x, y, b)
    if b == 0 and not self.over and not self.done and (self.stop or not self.go) then self.go, self.stop = true, false C.draw(self) return end
    if b == 0 then mouse = x self.mouseFire = true self:shoot() end end
  function w:up() self.mouseFire = nil end
  function w:move(x) if mouse then look((x - mouse) * 0.006) end mouse = x end
  w:new()
  return w
end}
