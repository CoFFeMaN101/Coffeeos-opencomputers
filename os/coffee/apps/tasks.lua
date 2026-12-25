local C = ...
local v, theme, component = C.v, C.theme, component
-- what is open, what works behind the windows, and what it costs
local JOBS = {holo = "Голограма", sorter = "Сортувальник", home = "Тривога для редстоуну", clock = "Таймер і будильник"}
return {name = "Диспетчер", color = 0x3E7F8A, new = function()
  local w = {w = 640, h = 560, least = {520, 420}, every = 1, past = {}}
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    local total, free = computer.totalMemory(), computer.freeMemory()
    local used = total > 0 and 1 - free / total or 0
    if self.at ~= computer.uptime() // 1 then self.at = computer.uptime() // 1 table.insert(self.past, used) if #self.past > 60 then table.remove(self.past, 1) end end
    v.fill(x + 16, y + 14, width - 32, 116, theme.title, 1, 14)
    v.text(x + 34, y + 24, "Пам'ять", theme.dim, 14)
    v.text(x + 34, y + 44, string.format("%d%%", used * 100 // 1), used > 0.85 and theme.red or theme.text, 34, "bold")
    v.text(x + 34, y + 90, string.format("%.1f з %.1f МБ", (total - free) / 1048576, total / 1048576), theme.dim, 14)
    local gx, gw = x + 180, width - 214
    v.fill(gx, y + 26, gw, 92, theme.field, 1, 8)
    for i = 2, #self.past do v.line(gx + (i - 2) * gw / 59, y + 116 - self.past[i - 1] * 86, gx + (i - 1) * gw / 59, y + 116 - self.past[i] * 86, theme.accent2, 2) end
    local max = computer.maxEnergy()
    local n = 0
    for _ in component.list() do n = n + 1 end
    v.text(x + 18, y + 142, string.format("Енергія %d%%    Працює %s    Компонентів: %d", max > 0 and computer.energy() / max * 100 // 1 or 100, C.long(computer.uptime()), n), theme.dim, 14)
    local ry = y + 172
    v.text(x + 18, ry, "Відкриті програми", theme.text, 16, "bold")
    ry = ry + 28
    for _, q in ipairs({table.unpack(C.windows())}) do
      if q.app ~= w.app and q.app.name and q.app.id then
        if ry + 40 > y + height - 90 then v.text(x + 18, ry, "…", theme.dim, 16) ry = ry + 20 break end
        v.fill(x + 16, ry, width - 32, 38, theme.title, 1, 9)
        if q.app.id ~= "folder" then C.icon(q.app.id, x + 24, ry + 5, 28) end
        v.text(x + 64, ry + 10, C.fit(q.title or q.app.name, width - 260, 15), theme.text, 15)
        v.text(x + width - 230, ry + 11, q.min and "згорнута" or q.every and "оновлюється" or "", theme.dim, 13)
        C.press(self, x + width - 112, ry + 5, 86, 28, "Закрити", function() C.close(q) C.draw(self) end, theme.field, theme.red)
        ry = ry + 44
      end
    end
    v.text(x + 18, ry + 8, "Працює у фоні", theme.text, 16, "bold")
    local l = {}
    for k in pairs(C.jobs) do l[#l + 1] = JOBS[k] or C.catalog[k] and C.catalog[k][1] or k end
    table.sort(l)
    v.text(x + 18, ry + 34, C.fit(#l > 0 and table.concat(l, ", ") or "Нічого", width - 36, 14), theme.dim, 14)
  end
  return w
end}
