local C = ...
local v, theme = C.v, C.theme

return {name = "Магазин", color = 0x3E9E6B, new = function()
  local w = {w = 960, h = 640, least = {520, 360}, top = 0}
  local ROW = 78
  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, theme.window)
    v.text(x + 20, y + 12, "Видалена програма зникає зі столу й меню, а її дані лишаються", theme.dim, 14)
    local cols = width >= 860 and 2 or 1
    local cw, rows = (width - 28 - (cols - 1) * 10) / cols, (height - 44) // ROW
    self.most = math.max(0, math.ceil(#C.shelf / cols) - rows)
    self.top = math.max(0, math.min(self.top, self.most))
    for i = 1, math.min(rows * cols, #C.shelf - self.top * cols) do
      local id = C.shelf[i + self.top * cols]
      local a = C.catalog[id]
      local rx, ry = x + 14 + (i - 1) % cols * (cw + 10), y + 40 + (i - 1) // cols * ROW
      v.fill(rx, ry, cw, 70, theme.title, 1, 12)
      C.icon(id, rx + 12, ry + 11, 48)
      v.text(rx + 74, ry + 12, a[1], theme.text, 18, "bold")
      v.text(rx + 74, ry + 38, C.fit(a[2], cw - (C.has(id) and 200 or 210), 14), theme.dim, 14)
      if C.has(id) then
        C.press(self, rx + cw - 112, ry + 6, 100, 27, "Відкрити", function() C.open(id) end)
        C.press(self, rx + cw - 112, ry + 37, 100, 27, "Видалити", function() C.remove(id) C.draw(self) end, theme.field, theme.red)
      else C.press(self, rx + cw - 126, ry + 18, 114, 34, "Встановити", function()
        local ok, why = C.install(id)
        C.draw(self)
        if ok then C.notify(a[1], "Встановлено", id) else C.message("Не встановилось", why) end
      end) end
    end
    if self.most > 0 then local k = rows * ROW v.fill(x + width - 7, y + 40 + k * self.top / (self.most + rows), 4, k * rows / (self.most + rows), theme.line, 1, 2) end
  end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  return w
end}
