local C = ...
local v, theme, fs = C.v, C.theme, C.fs

return {name = "Перегляд", color = 0x7C6BF0, hidden = true, new = function(f)
  local w = {w = 900, h = 600, least = {400, 300}}
  function w:receive(n)
    f = n
    self.data = fs.read(f.disk, f.path)
    C.title(self, f.path:match("[^/]*$"))
    if self.layer then C.draw(self) end
  end
  function w:paint(x, y, width, height)
    height = height - 12
    v.fill(x, y, width, height, 0x101014)
    if not self.data or not C.photo(self.data, x, y, width, height - 52, true) then C.middle(x, y, width, height - 52, "Картинку не вдалося відкрити", 0xBBBBBB, 17) end
    v.fill(x, y + height - 52, width, 52, theme.window)
    if f and f.disk == fs.home() then 
      local print = C.canPrint(f.path)
      if print then C.press(self, x + width / 2 + 10, y + height - 44, 150, 36, "Друкувати", function() C.printFile(f.path) end) end
      C.press(self, x + width / 2 - (print and 200 or 100), y + height - 44, 200, 36, "Зробити шпалерами", function() C.settings.wallpaper = f.path C.saveSettings() C.refresh() end) end
  end
  if f then w:receive(f) end
  return w
end}
