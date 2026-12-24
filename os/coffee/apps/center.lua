local C = ...
local v, theme = C.v, C.theme

return {name = "Сповіщення", color = 0x8A93A3, hidden = true, new = function()
  local w = {w = 400, h = 520, fixed = true, right = true, top = 0}
  function w:paint(x, y, width, height)
    C.seen()
    v.fill(x, y, width, height - 12, theme.window)
    local chat = C.monitor("chat")
    v.text(x + 16, y + 15, "Дублювати в чат гри", theme.text, 15)
    v.fill(x + 176, y + 11, 48, 26, chat and theme.accent or theme.line, 1, 13)
    v.circle(x + (chat and 211 or 189), y + 24, 9, 0xFFFFFF)
    C.hit(self, x + 10, y + 6, 220, 36, function() C.monitor("chat", not chat) C.draw(self) end)
    if #C.passed > 0 then C.press(self, x + width - 106, y + 9, 92, 30, "Очистити", function() for i = #C.passed, 1, -1 do C.passed[i] = nil end C.draw(self) end, theme.title) end
    local rows = (height - 64) // 70
    self.top = math.max(0, math.min(self.top, #C.passed - rows))
    if #C.passed == 0 then C.middle(x, y + 60, width, height - 100, "Нових сповіщень немає", theme.dim, 16) end
    for i = 1, math.min(rows, #C.passed) do
      local n = C.passed[i + self.top]
      local ry = y + 50 + (i - 1) * 70
      v.fill(x + 10, ry, width - 20, 62, theme.title, 1, 10)
      C.icon(n.app or "ask", x + 18, ry + 11, 40)
      v.text(x + width - 20 - v.textWidth(n.time, 13), ry + 8, n.time, theme.dim, 13)
      v.clip(x + 66, ry, width - 130, 62)
      v.text(x + 68, ry + 9, n.title, theme.text, 15, "bold")
      v.clip(x + 66, ry, width - 84, 62)
      v.text(x + 68, ry + 34, n.text, theme.dim, 14)
      v.clip(x, y, width, height - 12)
      if n.app then C.hit(self, x + 10, ry, width - 20, 62, function() C.close(self) C.open(n.app, n.arg) end) end
    end
  end
  function w:scroll(d) self.top = self.top - d C.draw(self) end
  return w
end}
