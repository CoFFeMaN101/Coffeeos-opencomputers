local C = ...
local v, theme = C.v, C.theme

return {name = "Система", color = 0x3E9E6B, new = function()
  local w = {w = 520, h = 370, every = 1, fixed = true}
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    local total, free = computer.totalMemory(), computer.freeMemory()
    local energy, max = computer.energy(), computer.maxEnergy()
    local up = math.floor(computer.uptime())
    local W, H = C.size()
    local function bar(row, name, part, text, color)
      local ry = y + 20 + row * 62
      v.text(x + 24, ry, name, theme.text, 16, "bold")
      v.text(x + width - 24 - v.textWidth(text, 15), ry, text, theme.dim, 15)
      v.fill(x + 24, ry + 26, width - 48, 12, theme.field, 1, 6)
      part = math.max(0, math.min(1, part))
      if part > 0.02 then v.fill(x + 24, ry + 26, (width - 48) * part, 12, color, 1, 6) end
    end
    bar(0, "Пам'ять", 1 - free / total, string.format("%d з %d КБ", (total - free) // 1024, total // 1024), theme.blue)
    bar(1, "Енергія", max > 0 and energy / max or 0, string.format("%d з %d", energy // 1, max // 1), theme.green)
    local n = 0
    for _ in component.list() do n = n + 1 end
    v.text(x + 24, y + 156, "Працює: " .. string.format("%d:%02d:%02d", up // 3600, up // 60 % 60, up % 60), theme.text, 16)
    v.text(x + 24, y + 184, "Компонентів: " .. n, theme.text, 16)
    v.text(x + 24, y + 212, "Екран: " .. W .. "×" .. H, theme.text, 16)
    v.text(x + 24, y + 256, "CoffeeOS " .. C.version, theme.accent2, 20, "bold")
    v.text(x + 24, y + 284, "Зроблено для OpenComputers", theme.dim, 15)
    C.press(self, x + width - 154, y + 262, 130, 36, "Оновлення", function() C.open("settings") end)
  end
  return w
end}
