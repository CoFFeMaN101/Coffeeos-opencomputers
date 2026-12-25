local C = ...
local v, theme, component = C.v, C.theme, component

-- what the motion sensors of OpenComputers have felt; gathered while the window is closed, too
local seen = {}
C.motion = function(address, x, y, z, name)
  seen[tostring(name) .. address] = {x = x, y = y, z = z, name = tostring(name or "?"), at = computer.uptime(), address = address}
end
return {name = "Радар", color = 0x35B26F, new = function()
  local w = {w = 700, h = 500, least = {560, 380}, every = 0.5}
  local GREEN = 0x4BE38A
  local ask = 0
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    local n, now = 0, computer.uptime()
    for a in component.list("motion_sensor", true) do n = n + 1 if now > ask then pcall(component.invoke, a, "setSensitivity", 0.2) end end
    if now > ask then ask = now + 30 end
    if n == 0 then
      C.icon("radar", x + width / 2 - 40, y + height / 2 - 120, 80)
      C.middle(x, y + height / 2 - 20, width, 30, "Датчика руху не видно", theme.text, 19, "bold")
      C.middle(x, y + height / 2 + 12, width, 24, "Постав його поруч з комп'ютером або під'єднай кабелем", theme.dim, 15)
      return
    end
    local r = math.min(height - 40, width - 280) // 2
    local cx, cy = x + 20 + r, y + height // 2
    v.fill(cx - r, cy - r, r * 2, r * 2, 0x0B1F16, 1, r)
    for i = 1, 4 do local q = r * i // 4 v.outline(cx - q, cy - q, q * 2, q * 2, GREEN, 1, q, 0.35) end
    v.line(cx - r, cy, cx + r, cy, GREEN, 1, 0.25)
    v.line(cx, cy - r, cx, cy + r, GREEN, 1, 0.25)
    for i, t in ipairs {{"Пн", 0, -1}, {"Пд", 0, 1}, {"Зх", -1, 0}, {"Сх", 1, 0}} do C.middle(cx + t[2] * (r - 14) - 14, cy + t[3] * (r - 14) - 9, 28, 18, t[1], GREEN, 12) end
    local a = now * 1.6 % (2 * math.pi)
    for i = 0, 5 do v.line(cx, cy, cx + math.cos(a - i * 0.07) * r, cy + math.sin(a - i * 0.07) * r, GREEN, 2, 0.5 - i * 0.08) end
    local l = {}
    for k, m in pairs(seen) do if now - m.at > 20 then seen[k] = nil else l[#l + 1] = m end end
    table.sort(l, function(p, q) return p.at > q.at end)
    -- a sensor feels up to 8 blocks around itself
    for _, m in ipairs(l) do
      local fade = 1 - (now - m.at) / 20
      local bx, by = cx + math.max(-1, math.min(1, m.x / 9)) * r, cy + math.max(-1, math.min(1, m.z / 9)) * r
      v.circle(bx, by, 9, GREEN, 0.25 * fade)
      v.circle(bx, by, 4, GREEN, 0.3 + 0.7 * fade)
    end
    local lx = x + r * 2 + 44
    local lw = x + width - 16 - lx
    v.text(lx, y + 20, #l == 0 and "Тихо" or "Рух поруч", theme.text, 18, "bold")
    v.text(lx, y + 46, n == 1 and "Датчик бачить на 8 блоків" or "Датчиків: " .. n, theme.dim, 14)
    for i, m in ipairs(l) do
      local ry = y + 76 + (i - 1) * 46
      if ry + 44 > y + height then break end
      v.circle(lx + 5, ry + 11, 4, GREEN, 1 - (now - m.at) / 25)
      v.text(lx + 18, ry, C.fit(m.name, lw - 18, 16, "bold"), theme.text, 16, "bold")
      v.text(lx + 18, ry + 21, string.format("%.0f м, %s", math.sqrt(m.x ^ 2 + m.y ^ 2 + m.z ^ 2), now - m.at < 2 and "зараз" or math.floor(now - m.at) .. " с тому"), theme.dim, 14)
    end
  end
  return w
end}
