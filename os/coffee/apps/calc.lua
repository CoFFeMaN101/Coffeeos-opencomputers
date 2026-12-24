local C = ...
local v, theme = C.v, C.theme
local keys = {{"C", "(", ")", "÷"}, {"7", "8", "9", "×"}, {"4", "5", "6", "−"}, {"1", "2", "3", "+"}, {"0", ".", "⌫", "="}}

return {name = "Калькулятор", color = 0x4FB477, new = function()
  local w = {w = 320, h = 470, fixed = true, text = "", note = ""}
  function w:type(k)
    self.note = ""
    if k == "C" then self.text = ""
    elseif k == "⌫" then self.text = self.text ~= "" and unicode.sub(self.text, 1, -2) or ""
    elseif k == "=" then
      local e = self.text:gsub("÷", "/"):gsub("×", "*"):gsub("−", "-")
      -- only numbers and signs get through, so this can't run anything else
      if e ~= "" and not e:find("[^%d%.%+%-%*/%(%)]") and not e:find("%-%-") and not e:find("//") then
        local f = load("return " .. e:gsub("(%d+%.?%d*)", function(n) return n:find("%.") and n or n .. ".0" end), "=calc", "t", {})
        local ok, r = pcall(f or error)
        if ok and type(r) == "number" and r == r and math.abs(r) < math.huge then
          self.note = self.text .. " ="
          self.text = (string.format("%.10g", r):gsub("-", "−"))
        else self.note = "Помилка" end
      elseif e ~= "" then self.note = "Помилка" end
    elseif unicode.len(self.text) < 40 then self.text = self.text .. k end
    C.draw(self)
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x + 14, y + 10, width - 28, 84, theme.field, 1, 10)
    v.clip(x + 20, y + 10, width - 40, 84)
    v.text(x + width - 26 - v.textWidth(self.note, 15), y + 18, self.note, theme.dim, 15)
    local s = self.text == "" and "0" or self.text
    local size = v.textWidth(s, 34) > width - 52 and 20 or 34
    v.text(x + width - 26 - v.textWidth(s, size), y + 44, s, theme.text, size)
    v.clip(x, y, width, height)
    local bw, bh = (width - 28 - 24) / 4, (height - 116 - 32) / 5
    for r, row in ipairs(keys) do
      for c, k in ipairs(row) do
        local color = k == "=" and theme.accent or k == "C" and theme.red or c == 4 and theme.line or theme.title
        local bx, by = math.floor(x + 14 + (c - 1) * (bw + 8)), math.floor(y + 104 + (r - 1) * (bh + 8))
        v.fill(bx, by, bw, bh, color, 1, 10)
        if k == "⌫" then
          v.line(bx + bw / 2 - 10, by + bh / 2, bx + bw / 2 + 10, by + bh / 2, theme.text, 2)
          v.line(bx + bw / 2 - 10, by + bh / 2, bx + bw / 2 - 3, by + bh / 2 - 7, theme.text, 2)
          v.line(bx + bw / 2 - 10, by + bh / 2, bx + bw / 2 - 3, by + bh / 2 + 7, theme.text, 2)
        else C.middle(bx, by, bw, bh, k, theme.text, 22, "bold") end
        C.hit(self, bx, by, bw, bh, function() self:type(k) end)
      end
    end
  end
  local map = {["/"] = "÷", ["*"] = "×", ["-"] = "−", [","] = ".", ["="] = "="}
  function w:char(c) c = map[c] or c if c:find("^[%d%.%+%(%)=]$") or c == "÷" or c == "×" or c == "−" then self:type(c) end end
  function w:key(k) if k == 257 or k == 335 then self:type("=") elseif k == 259 then self:type("⌫") elseif k == 261 then self:type("C") end end
  return w
end}
