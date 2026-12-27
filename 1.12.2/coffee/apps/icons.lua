-- The pictures of programs and files, drawn in a square of 64 by 64 and made as big as needed.
local v, coffee = ...
local W = 0xFFFFFF

local function shade(c, k)
  local r = 0
  for i = 0, 2 do local q = c >> i * 8 & 255 r = r | math.floor(k > 0 and q + (255 - q) * k or q * (1 + k)) << i * 8 end
  return r
end
local games
return function(id, x, y, size, tint)
  -- the newer games bring a picture of their own
  if coffee.plays and coffee.plays[id] and v.scene then
    if not games then games = (load(coffee.fs.read(computer.getBootAddress(), "coffee/apps/gameicons.lua") or "", "=gameicons") or function() end)() or {} end
    if games[id] then v.scene(x // 1, y // 1, math.ceil(size), math.ceil(size), size / 100, games[id]) return true end
  end
  local k = size / 64
  local function F(a, b, w, h, c, al, r) v.fill(x + a * k, y + b * k, math.max(1, w * k), math.max(1, h * k), c, al or 1, math.floor((r or 0) * k + 0.5)) end
  local function G(a, b, w, h, c, d, r) v.gradient(x + a * k, y + b * k, w * k, h * k, c, d, true, math.floor((r or 0) * k + 0.5)) end
  local function C(a, b, r, c, al) local q = math.max(1, r * k) v.fill(x + a * k - q, y + b * k - q, q * 2, q * 2, c, al or 1, math.ceil(q)) end
  local function T(t) return math.max(1, math.floor(t * k + 0.5)) end
  local function L(a, b, c, d, col, t, al) v.line(x + a * k, y + b * k, x + c * k, y + d * k, col, T(t or 3), al or 1) end
  local function O(a, b, w, h, c, t, r, al) v.outline(x + a * k, y + b * k, w * k, h * k, c, T(t or 3), math.floor((r or 0) * k + 0.5), al or 1) end
  local function P(c, al, ...) local p = {...} for i = 1, #p do p[i] = math.floor((i % 2 == 1 and x or y) + p[i] * k + 0.5) end v.polygon(c, al, table.unpack(p)) end
  local function tile(a, b) if tint then a, b = shade(tint, 0.22), shade(tint, -0.22) end G(2, 2, 60, 60, a, b, 15) end

  if id == "site" then
    tile(0x8A93A3, 0x4B5563)
    O(8, 8, 48, 48, W, 2, 24, 0.35)
  elseif id == "todo" then
    tile(0x57B8F0, 0x2B6FC2)
    F(14, 11, 36, 42, W, 1, 5)
    for i = 0, 2 do
      O(19, 18 + i * 11, 7, 7, 0x2B6FC2, 2, 2) F(30, 20 + i * 11, 15, 3, 0xA9BBD0, 1, 1)
      if i < 2 then L(20, 21 + i * 11, 22, 24 + i * 11, 0x3E9E6B, 2.5) L(22, 24 + i * 11, 27, 17 + i * 11, 0x3E9E6B, 2.5) end
    end
  elseif id == "printer" then
    tile(0x8FA3BD, 0x4A5C78)
    F(19, 10, 26, 16, W, 1, 2) F(11, 23, 42, 20, 0x2A3444, 1, 5) C(46, 29, 2, 0x67D38A)
    F(18, 36, 28, 17, W, 1, 2) for i = 0, 2 do F(22, 40 + i * 4, i == 2 and 12 or 20, 2, 0x8B96A8) end
  elseif id == "print3d" then
    tile(0xF08A5B, 0xA8432F)
    P(0xFFE9DC, 1, 32, 13, 50, 22, 32, 31, 14, 22) P(0xF7C3A8, 1, 14, 22, 32, 31, 32, 52, 14, 43) P(0xD98F72, 1, 50, 22, 32, 31, 32, 52, 50, 43)
    L(14, 29, 32, 38, 0xA8432F, 1.5, 0.6) L(14, 36, 32, 45, 0xA8432F, 1.5, 0.6) L(50, 29, 32, 38, 0x7A2C1E, 1.5, 0.6) L(50, 36, 32, 45, 0x7A2C1E, 1.5, 0.6)
  elseif id == "web" then
    tile(0x45C4D6, 0x2467C9)
    C(32, 32, 20, W, 0.18)
    O(12, 12, 40, 40, W, 3, 20)
    local p = {}
    for i = 0, 20 do
      local a = math.pi * 2 * i / 20
      p[#p + 1] = {32 + 9 * math.cos(a), 32 + 19 * math.sin(a)}
      if i > 0 then L(p[i][1], p[i][2], p[i + 1][1], p[i + 1][2], W, 2.5) end
    end
    L(13, 32, 51, 32, W, 2.5) L(17, 22, 47, 22, W, 2) L(17, 42, 47, 42, W, 2)
  elseif id == "files" then
    tile(0xF6C65B, 0xD98A2B)
    F(13, 17, 18, 10, 0xFFF1CF, 1, 4)
    F(13, 21, 38, 26, 0xFFE3A3, 1, 4)
    G(11, 27, 42, 22, 0xFFFFFF, 0xFFEFC9, 5)
  elseif id == "notes" then
    tile(0xF0A35A, 0xC2622C)
    F(16, 12, 30, 40, W, 1, 4)
    for i = 0, 4 do F(21, 20 + i * 6, i == 4 and 11 or 20, 2.4, 0xB9A89A) end
    P(0x3A2A20, 1, 52, 26, 57, 31, 40, 48, 33, 50, 35, 43)
    P(0xF7D26A, 1, 50, 28, 55, 33, 41, 46, 37, 41)
  elseif id == "paint" then
    tile(0x7C6BF0, 0x4A3BC2)
    C(30, 33, 20, 0xFFF6E8)
    C(37, 42, 5.5, 0x6353D9)
    C(20, 28, 4.5, 0xE5534B) C(30, 21, 4.5, 0xF2B632) C(41, 26, 4.5, 0x3FAE6B) C(20, 40, 4.5, 0x3F8AE0)
    L(56, 10, 42, 30, 0x2C2350, 6) L(56, 10, 44, 27, 0xF0C27B, 4)
  elseif id == "calc" then
    tile(0x5AD08C, 0x23875A)
    F(16, 10, 32, 44, 0x17382A, 1, 6)
    F(20, 14, 24, 9, 0xBFF3D6, 1, 2)
    for r = 0, 2 do for c = 0, 2 do F(20 + c * 8.6, 27 + r * 8, 6.8, 6, c == 2 and 0xF2B632 or W, 1, 2) end end
  elseif id == "mines" then
    tile(0xA58BF2, 0x6B46C1)
    for i = 0, 3 do local a = math.pi * i / 4 L(30 - 19 * math.cos(a), 35 - 19 * math.sin(a), 30 + 19 * math.cos(a), 35 + 19 * math.sin(a), 0x1E1633, 4) end
    C(30, 35, 14, 0x1E1633) C(25, 30, 4, W, 0.75)
    L(41, 24, 48, 16, 0xE8DAB0, 3) C(49, 14, 4, 0xF7A531) C(49, 14, 2, 0xFFF1A8)
  elseif id == "snake" then
    tile(0x3B4252, 0x20242E)
    for _, s in ipairs {{12, 42, 28, 9}, {31, 28, 9, 23}, {31, 28, 21, 9}, {43, 16, 9, 21}} do F(s[1], s[2], s[3], s[4], 0x67D38A, 1, 4) end
    C(47.5, 18, 6, 0x9BF0B4) C(45.5, 16.5, 1.5, 0x15181F) C(49.8, 16.5, 1.5, 0x15181F)
    C(19, 22, 6, 0xE5534B) L(19, 17, 22, 12, 0x67D38A, 2.5)
  elseif id == "term" then
    tile(0x3A3F4A, 0x15171C)
    F(9, 11, 46, 42, 0x0C0E12, 1, 6)
    L(16, 22, 25, 30, 0x7CF29A, 4) L(25, 30, 16, 38, 0x7CF29A, 4) L(29, 40, 42, 40, W, 4)
  elseif id == "settings" then
    tile(0x98A2B3, 0x4B5563)
    local p = {}
    for i = 0, 7 do
      for _, q in ipairs {{-0.21, 15}, {-0.14, 21}, {0.14, 21}, {0.21, 15}} do
        local a = math.pi * i / 4 + q[1]
        p[#p + 1] = 32 + q[2] * math.cos(a) p[#p + 1] = 32 + q[2] * math.sin(a)
      end
    end
    P(W, 1, table.unpack(p))
    C(32, 32, 7, 0x67717F)
  elseif id == "system" then
    tile(0x4FB9A0, 0x1F6F78)
    F(10, 14, 44, 30, 0x0E2C30, 1, 5)
    local p = {15, 30, 22, 30, 26, 21, 32, 38, 37, 26, 40, 30, 49, 30}
    for i = 1, #p - 3, 2 do L(p[i], p[i + 1], p[i + 2], p[i + 3], 0x8CF5C8, 3) end
    F(28, 44, 8, 5, W) F(20, 48, 24, 4, W, 1, 2)
  elseif id == "energy" then
    tile(0xF3B63F, 0xC9632A)
    F(13, 18, 34, 28, W, 1, 6) F(47, 27, 5, 10, W, 1, 2)
    P(0xC9632A, 1, 33, 21, 22, 34, 30, 34, 27, 43, 38, 30, 30, 30)
  elseif id == "stock" then
    tile(0xC79A6B, 0x7E5533)
    F(13, 18, 38, 30, 0xF3DFC4, 1, 4) F(13, 18, 38, 11, 0xFFFFFF, 0.55, 4) L(13, 29, 51, 29, 0x7E5533, 2.5)
    F(28, 25, 8, 10, 0xE0A63A, 1, 2) C(32, 31, 1.6, 0x5A3B1F)
  elseif id == "home" then
    tile(0xF7CB6B, 0xD98A24)
    P(W, 1, 32, 12, 53, 31, 47, 31, 47, 51, 17, 51, 17, 31, 11, 31)
    C(32, 34, 7, 0xE9A23B) F(29, 40, 6, 6, 0xE9A23B, 1, 1)
  elseif id == "drone" then
    tile(0x7D8FAF, 0x3D4A63)
    L(18, 20, 46, 46, W, 4) L(46, 20, 18, 46, W, 4)
    for _, a in ipairs {{17, 19}, {47, 19}, {17, 47}, {47, 47}} do C(a[1], a[2], 8, W, 0.35) O(a[1] - 8, a[2] - 8, 16, 16, W, 2, 8) end
    F(25, 26, 14, 14, W, 1, 4) C(32, 33, 4, 0x3D4A63)
  elseif id == "holo" then
    tile(0x5FD3F2, 0x2478B5)
    P(W, 0.3, 22, 47, 42, 47, 54, 12, 10, 12)
    F(18, 47, 28, 6, W, 1, 2)
    P(W, 1, 32, 14, 41, 27, 37, 27, 45, 38, 19, 38, 27, 27, 23, 27)
    F(30, 38, 4, 5, W)
  elseif id == "robot" then
    tile(0x67C9A6, 0x2C7A61)
    F(15, 18, 34, 13, W, 1, 4) F(15, 34, 34, 14, W, 1, 4) F(19, 31, 26, 3, 0xBFF5DF)
    F(21, 22, 22, 5, 0x2C7A61, 1, 2) C(26, 24.5, 1.8, 0x8CF5C8) C(38, 24.5, 1.8, 0x8CF5C8)
    L(32, 18, 32, 12, W, 2.5) C(32, 11, 3, W)
  elseif id == "turret" then
    tile(0xE8695F, 0x97262C)
    F(19, 44, 26, 7, W, 1, 2) F(27, 36, 10, 9, 0xF3C9C4) F(15, 18, 25, 19, W, 1, 5) F(39, 23, 15, 7, W, 1, 2) C(24, 27, 4, 0xD24B4B)
  elseif id == "cellar" then
    tile(0x8A3A34, 0x3A1416)
    F(14, 14, 36, 36, 0x1A0E10, 1, 3) P(0x6E4A3A, 1, 14, 14, 25, 24, 25, 40, 14, 50) P(0x583828, 1, 50, 14, 39, 24, 39, 40, 50, 50) F(25, 24, 14, 16, 0x3BE07A, 1, 1) O(24, 24, 16, 16, W, 2, 8)
  elseif id == "tanks" then
    tile(0x8A9A4C, 0x47521F)
    F(14, 20, 9, 32, 0x2B2F1D, 1, 2) F(41, 20, 9, 32, 0x2B2F1D, 1, 2) F(20, 25, 24, 23, 0xE7B84B, 1, 4) F(29, 10, 6, 22, W, 1, 2) C(32, 36, 7, W)
  elseif id == "maze" then
    tile(0x6A56A0, 0x2E2350)
    F(12, 12, 40, 5, 0xB9A6F2, 1, 2) F(12, 12, 5, 22, 0xB9A6F2, 1, 2) F(24, 24, 28, 5, 0xB9A6F2, 1, 2) F(47, 24, 5, 28, 0xB9A6F2, 1, 2) F(12, 47, 24, 5, 0xB9A6F2, 1, 2) C(21, 40, 2.6, 0xFFC94D) C(30, 40, 2.6, 0xFFC94D) C(39, 40, 5, W)
  elseif id == "runner" then
    tile(0xF2B67A, 0xC2713A)
    F(20, 15, 22, 22, W, 1, 5) O(39, 20, 10, 11, W, 3, 5) F(23, 17, 16, 5, 0x6B4226, 1, 2) L(27, 37, 21, 47, W, 4) L(35, 37, 42, 46, W, 4) F(10, 50, 44, 3, W, 0.7, 1)
  elseif id == "cards" then
    tile(0x3E9A63, 0x1B5836)
    F(14, 14, 24, 34, 0xE8E4DC, 1, 4) F(26, 18, 24, 34, W, 1, 4) P(0xD63B3B, 1, 38, 25, 46, 35, 38, 45, 30, 35)
  elseif id == "spider" then
    tile(0x3C8CA3, 0x174354)
    F(12, 12, 26, 36, 0xE8E4DC, 1, 4) F(24, 16, 28, 36, W, 1, 4)
    for i = 0, 3 do local y = 27 + i * 5 L(38, 35, 29, y - 2, 0x23262E, 1.8) L(38, 35, 47, y - 2, 0x23262E, 1.8) end
    C(38, 37, 5.5, 0x23262E) C(38, 30, 3.5, 0x23262E)
  elseif id == "words" then
    tile(0x57606E, 0x2B3038)
    F(10, 25, 13, 14, 0x3E9E57, 1, 3) F(25.5, 25, 13, 14, 0xC9992E, 1, 3) F(41, 25, 13, 14, 0x3E9E57, 1, 3) for i = 0, 2 do F(10 + i * 15.5, 42, 13, 5, W, 0.35, 2) F(10 + i * 15.5, 17, 13, 5, W, 0.35, 2) end
  elseif id == "pong" then
    tile(0x3D7CC9, 0x17386B)
    F(12, 16, 5, 20, W, 1, 2) F(47, 28, 5, 20, W, 1, 2) C(34, 27, 4.5, 0xFFC94D) for i = 0, 4 do F(31, 12 + i * 9, 2, 5, W, 0.4) end
  elseif id == "clock" then
    tile(0x6C93D6, 0x34528F)
    C(32, 33, 19, W) C(32, 33, 15.5, 0x34528F) L(32, 33, 32, 22, W, 3) L(32, 33, 40, 37, W, 3) L(17, 17, 22, 13, W, 4) L(47, 17, 42, 13, W, 4)
  elseif id == "tasks" then
    tile(0x57A5B2, 0x24606B)
    F(12, 14, 40, 36, W, 0.18, 5) for i, h in ipairs {14, 24, 18, 30} do F(9 + i * 9, 47 - h, 6, h, W, 1, 1) end
  elseif id == "piano" then
    tile(0x55515F, 0x1D1B22)
    for i = 0, 3 do F(12 + i * 10.3, 16, 9.3, 32, W, 1, 2) end for _, a in ipairs {18, 28.5, 39} do F(a, 16, 6.5, 19, 0x1D1B22, 1, 1) end
  elseif id == "convert" then
    tile(0x7D8CEB, 0x3C489E)
    L(14, 25, 46, 25, W, 4) P(W, 1, 42, 16, 54, 25, 42, 34) L(18, 42, 50, 42, W, 4) P(W, 1, 22, 33, 10, 42, 22, 51)
  elseif id == "sorter" then
    tile(0xF08A6B, 0xA9443B)
    F(25, 10, 14, 13, W, 1, 3) L(32, 25, 32, 31, W, 3) L(32, 31, 18, 37, W, 3) L(32, 31, 46, 37, W, 3) L(32, 31, 32, 39, W, 3)
    F(11, 40, 12, 12, 0xFFD34D, 1, 3) F(26, 40, 12, 12, 0x8CF5C8, 1, 3) F(41, 40, 12, 12, 0x9FD8F5, 1, 3)
  elseif id == "geo" then
    tile(0x9A83D9, 0x4A3A86)
    F(12, 14, 40, 8, 0x8CD98C, 1, 2) F(12, 23, 40, 9, 0xC9A06B, 1, 1) F(12, 33, 40, 9, 0x9AA3B2, 1, 1) F(12, 43, 40, 9, 0x5F6878, 1, 2)
    C(22, 38, 3, 0xFFD34D) C(39, 47, 3.4, 0x6FE3F5) C(33, 36, 2, 0xFF7A6B)
  elseif id == "tablet" then
    tile(0x5D8BE8, 0x2F4FA6)
    F(11, 16, 42, 32, W, 1, 5) G(15, 20, 34, 24, 0xE7A867, 0x5A2E4E, 2) C(41, 28, 4, 0xFFE2A8) P(0x33203F, 1, 15, 44, 15, 38, 26, 33, 36, 39, 49, 35, 49, 44)
  elseif id == "season" then
    tile(0xF6C45C, 0xE07F35)
    P(0xD6452F, 1, 32, 9, 50, 24, 47, 40, 32, 49, 17, 40, 14, 24) L(32, 20, 32, 56, W, 3) L(32, 34, 41, 26, W, 2.5) L(32, 40, 23, 31, W, 2.5)
  elseif id == "news" then
    tile(0xF2A65A, 0xD0573B)
    P(W, 1, 32, 11, 37, 25, 52, 26, 40, 35, 45, 50, 32, 41, 19, 50, 24, 35, 12, 26, 27, 25)
  elseif id == "radar" then
    tile(0x4ED08D, 0x1D6E4A)
    O(12, 12, 40, 40, W, 3, 20) O(22, 22, 20, 20, W, 2, 10, 0.7)
    L(32, 32, 46, 19, W, 3.5) C(24, 40, 3.5, W) C(41, 36, 2.5, W)
  elseif id == "guard" then
    tile(0x6C93D6, 0x334E87)
    P(W, 1, 32, 11, 49, 17, 49, 32, 43, 44, 32, 53, 21, 44, 15, 32, 15, 17)
    P(0x4C6FA8, 1, 32, 16, 45, 20, 45, 32, 40, 41, 32, 48, 24, 41, 19, 32, 19, 20)
    L(25, 32, 30, 38, W, 3.5) L(30, 38, 40, 25, W, 3.5)
  elseif id == "store" then
    tile(0x5DC98B, 0x2B7D55)
    P(W, 1, 15, 24, 49, 24, 46, 51, 18, 51)
    L(24, 27, 25, 18, W, 3) L(25, 18, 32, 14, W, 3) L(32, 14, 39, 18, W, 3) L(39, 18, 40, 27, W, 3)
    P(0x2B7D55, 1, 32, 44, 24, 35, 29, 35, 29, 28, 35, 28, 35, 35, 40, 35)
  elseif id == "center" then
    tile(0xA3ACBC, 0x5F6878)
    C(32, 25, 11, W) F(21, 25, 22, 15, W) F(16, 39, 32, 5, W, 1, 2) C(32, 47, 4, W)
  elseif id == "view" then
    tile(0x8C7BF2, 0x4A3BC2)
    F(13, 17, 38, 30, W, 1, 4) P(0x5BB98B, 1, 16, 44, 27, 29, 34, 38, 39, 32, 48, 44) C(40, 25, 3.5, 0xF2B632)
  elseif id == "radio" then
    tile(0xE06BA6, 0x8A3F9C)
    L(20, 21, 44, 12, W, 2.5) F(12, 21, 40, 28, W, 1, 6) C(24, 35, 8, 0x8A3F9C) C(24, 35, 3, W) F(37, 28, 10, 3, 0x8A3F9C) F(37, 34, 10, 3, 0x8A3F9C) C(39, 43, 2.4, 0x8A3F9C) C(46, 43, 2.4, 0x8A3F9C)
  elseif id == "tetris" then
    tile(0x3A3F4D, 0x1D2029)
    F(12, 38, 12, 12, 0x4C8DDE, 1, 2) F(25, 38, 12, 12, 0x4C8DDE, 1, 2) F(38, 38, 12, 12, 0xE7A867, 1, 2) F(38, 25, 12, 12, 0xE7A867, 1, 2) F(12, 25, 12, 12, 0x4C8DDE, 1, 2) F(25, 12, 12, 12, 0x9B6FD8, 1, 2)
  elseif id == "g2048" then
    tile(0xF0CB45, 0xD9A02A)
    F(13, 13, 18, 18, 0xEEE4DA, 1, 4) F(33, 13, 18, 18, 0xF2B179, 1, 4) F(13, 33, 18, 18, 0xF65E3B, 1, 4) F(33, 33, 18, 18, W, 1, 4)
  elseif id == "ask" then
    tile(0xE7A867, 0xB86B2C)
    F(28, 14, 8, 24, W, 1, 4) C(32, 47, 4.5, W)
  -- files
  elseif id == "dir" then
    F(5, 13, 26, 14, 0xD9A441, 1, 5) F(5, 18, 54, 34, 0xD9A441, 1, 6) G(5, 24, 54, 29, 0xF6CD6F, 0xE9B04A, 6)
  elseif id == "disk" then
    G(6, 16, 52, 34, 0xB8C0CC, 0x7C8593, 7) F(12, 40, 26, 3, 0x3D4450, 0.7, 1) C(48, 41, 3.5, 0x67D38A)
  elseif id == "floppy" then
    G(9, 8, 46, 48, 0x7C5BD0, 0x4F3795, 6) F(20, 8, 24, 16, 0xD5DAE3, 1, 2) F(35, 11, 5, 10, 0x4F3795) F(16, 32, 32, 24, 0xF4F1FA, 1, 3)
  elseif id == "text" or id == "lua" or id == "picture" or id == "file" then
    P(0xE8ECF2, 1, 13, 5, 40, 5, 53, 18, 53, 59, 13, 59)
    P(0xB4BDCB, 1, 40, 5, 53, 18, 40, 18)
    if id == "lua" then G(8, 32, 38, 20, 0x3F7BE0, 0x2450A8, 5) C(33, 42, 6, W) C(43, 34, 4, 0x8DB2F5)
    elseif id == "picture" then P(0x5BB98B, 1, 17, 52, 28, 34, 36, 45, 41, 39, 49, 52) C(41, 28, 4.5, 0xF2B632)
    else for i = 0, 3 do F(20, 26 + i * 7, i == 3 and 14 or 26, 3, 0x8B96A8) end end
  else return false end
  return true
end
