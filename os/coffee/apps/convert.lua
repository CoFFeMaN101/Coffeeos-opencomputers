local C = ...
local v, theme = C.v, C.theme
-- pairs of units that are of use in a world: name, unit, how much of the first one is in it
local PAGES = {
  {"Координати", {{"Звичайний світ", 1}, {"Незер", 8}}, "Портал у Незері веде у 8 разів далі. Висота (Y) не міняється."},
  {"Енергія", {{"EU (IndustrialCraft)", 4}, {"RF / FE", 1}, {"MJ (BuildCraft)", 10}}, "Звичайні курси: 1 EU = 4 RF, 1 MJ = 10 RF. Окремі моди можуть рахувати інакше."},
  {"Речі", {{"Штук", 1}, {"Стаків по 64", 64}, {"Скринь (27 стаків)", 1728}, {"Великих скринь", 3456}}, "Скільки місця займе купа речей."},
  {"Час", {{"Секунд", 1}, {"Тіків", 0.05}, {"Хвилин", 60}, {"Діб у грі", 1200}}, "20 тіків = 1 секунда, доба в грі = 20 хвилин."},
  {"Рідина", {{"mB", 1}, {"Відер", 1000}, {"Пляшок", 1000 / 3}}, "Відро = 1000 mB. Пляшка — третина відра."},
}
return {name = "Конвертер", color = 0x5A6ACF, new = function()
  local w = {w = 600, h = 460, fixed = true, page = 1, values = {{1, "100"}, {1, "1000"}, {1, "1000"}, {1, "60"}, {1, "1000"}}}
  local function write(n) if n == n // 1 and math.abs(n) < 1e15 then return string.format("%d", n // 1) end return (string.format("%.3f", n):gsub("0+$", ""):gsub("%.$", "")) end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    local bw = (width - 32 - 32) / 5
    for i, p in ipairs(PAGES) do local on = self.page == i C.press(self, x + 16 + (i - 1) * (bw + 8), y + 14, bw, 36, p[1], function() self.page = i C.draw(self) end, on and theme.accent or theme.title, on and 0xFFFFFF or theme.text) end
    local p, a = PAGES[self.page], self.values[self.page]
    local base = (tonumber((a[2]:gsub(",", "."))) or 0) * p[2][a[1]][2]
    for i, u in ipairs(p[2]) do
      local ry, on = y + 70 + (i - 1) * 66, i == a[1]
      v.fill(x + 16, ry, width - 32, 58, on and theme.field or theme.title, 1, 12)
      if on then v.outline(x + 16, ry, width - 32, 58, theme.accent, 2, 12) end
      v.text(x + 34, ry + 19, u[1], on and theme.text or theme.dim, 16)
      local t = on and a[2] .. (computer.uptime() % 1 < 2 and "|" or "") or write(base / u[2])
      v.text(x + width - 36 - v.textWidth(t, 24, "bold"), ry + 14, t, on and theme.accent2 or theme.text, 24, "bold")
      C.hit(self, x + 16, ry, width - 32, 58, function() if not on then a[2] = write(base / u[2]) a[1] = i C.draw(self) end end)
    end
    v.text(x + 18, y + height - 72, C.fit(p[3], width - 36, 14), theme.dim, 14)
    v.text(x + 18, y + height - 50, "Клацни рядок і пиши число", theme.dim, 14)
  end
  function w:char(c)
    local a = self.values[self.page]
    if #a[2] < 14 and (c:find("^%d$") or c:find("^[%.,]$") and not a[2]:find("[%.,]") or c == "-") then
      if c == "-" then a[2] = a[2]:sub(1, 1) == "-" and a[2]:sub(2) or "-" .. a[2] else a[2] = (a[2] == "0" and c:find("%d") and "" or a[2]) .. c end
      C.draw(self)
    end
  end
  function w:key(k) local a = self.values[self.page] if k == 259 then a[2] = a[2]:sub(1, -2) C.draw(self) elseif k == 261 then a[2] = "" C.draw(self) end end
  return w
end}
