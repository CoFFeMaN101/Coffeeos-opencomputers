local C = ...
local v, theme = C.v, C.theme

-- the eyes of a drone; flying itself is done by the mod
return {name = "Дрон", color = 0x5B6B86, new = function()
  local w = {w = 640, h = 470, least = {520, 400}, every = 2}
  local FAR = {250, 500, 1000, 2000, 5000}
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    local far = tonumber(C.settings.dronefar) or 1000
    v.text(x + 18, y + 16, "Дальність зв'язку", theme.text, 16, "bold")
    for i, n in ipairs(FAR) do
      local on = n == far
      C.press(self, x + 18 + (i - 1) * 84, y + 44, 78, 32, n .. " м", function() C.settings.dronefar = tostring(n) C.saveSettings() C.draw(w) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text)
    end
    local list, why = C.monitor("getDrones")
    local ry = y + 92
    if not list then C.middle(x, y + 150, width, 30, "Потрібен новіший мод Coffee PC", theme.dim, 17) return end
    if #list == 0 then
      C.icon("drone", x + width / 2 - 36, ry + 16, 72)
      C.middle(x, ry + 100, width, 28, "Дронів поруч не видно", theme.text, 18, "bold")
      C.middle(x, ry + 128, width, 24, "Збери дрон OpenComputers і постав не далі 64 блоків від монітора", theme.dim, 15)
    end
    for i, d in ipairs(list) do
      if ry + 66 > y + height - 96 then break end
      local part = d.max > 0 and d.energy / d.max or 0
      v.fill(x + 18, ry, width - 36, 58, theme.title, 1, 12)
      C.icon("drone", x + 28, ry + 11, 36)
      v.text(x + 76, ry + 9, C.fit(d.name, width - 330, 16, "bold"), theme.text, 16, "bold")
      v.text(x + 76, ry + 32, string.format("Заряд %d%%, до нього %d м", part * 100 // 1, d.far // 1), part < 0.2 and theme.red or theme.dim, 14)
      if d.busy then v.text(x + width - 130, ry + 20, "У повітрі", theme.accent2, 15, "bold")
      else C.press(self, x + width - 158, ry + 11, 126, 36, "Полетіли", function()
        local ok, no = C.monitor("fly", C.user() or "", d.id, far)
        if not ok then C.notify("Не злетів", no or "Не вийшло", "drone") end
      end) end
      ry = ry + 66
    end
    local hy = y + height - 88
    v.line(x + 18, hy - 6, x + width - 18, hy - 6, theme.line, 1)
    for i, t in ipairs {"W A S D — летіти, мишка — дивитись, пробіл і Shift — вище й нижче, Ctrl — швидше", "M — акро: мишка нахиляє, W і S — газ, A і D — поворот", "H — додому, Esc — закінчити"} do v.text(x + 18, hy + (i - 1) * 25 + 4, C.fit(t, width - 36, 14), theme.dim, 14) end
  end
  return w
end}
