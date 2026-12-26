local C = ...
local v, theme = C.v, C.theme

-- what a robot can be told to do; it is thought out in the mod, so that it goes on with the computer off
local JOBS = {
  room = {"Кімната", "Викопає порожнину перед собою", {"Довжина", 9, 1, 64}, {"Ширина", 7, 1, 32}, {"Висота", 3, 1, 32}, 0x4CC3E8},
  tunnel = {"Тунель", "Прямий хід уперед, з факелами", {"Довжина", 40, 4, 128}, {"Ширина", 1, 1, 5}, {"Висота", 2, 1, 5}, 0xA98BF0},
  pit = {"Яма", "Кар'єр униз: усе, що під майданчиком", {"Довжина", 9, 1, 64}, {"Ширина", 9, 1, 32}, {"Глибина", 12, 1, 200}, 0xE8853A},
  wall = {"Стіна", "З блоків, які в ньому або у скрині", {"Довжина", 10, 1, 64}, nil, {"Висота", 3, 1, 7}, 0x8A93A3},
  fill = {"Заповнення", "", nil, nil, nil, 0x8A93A3},
  walls = {"Стіни", "", nil, nil, nil, 0x8A93A3},
  forest = {"Ліс", "Рубає й садить дерева по обидва боки", {"Рядів", 3, 1, 8}, nil, nil, 0x4BC27D},
}
local ORDER = {"room", "tunnel", "pit", "wall", "forest"}

return {name = "Робот", color = 0x4BA88A, new = function()
  local w = {w = 820, h = 600, least = {760, 580}, every = 1, job = "room", sizes = {}}
  for k, j in pairs(JOBS) do if j[3] then w.sizes[k] = {j[3][2], j[4] and j[4][2] or 1, j[5] and j[5][2] or 1} end end
  local lights = true

  -- the job as seen from above and from the side
  local function plan(x, y, width, height)
    local j, s = JOBS[w.job], w.sizes[w.job]
    v.fill(x, y, width, height, theme.panel, 1, 12)
    local down = w.job == "pit"
    local l, b, h = s[1], w.job == "forest" and 3 or s[2], w.job == "forest" and 6 or s[3]
    if w.job == "forest" then l = 1 + (s[1] - 1) * 4 + 1 end
    local k = math.min(22, (width - 70) / (l + 2), (height - 78) / (b + h + (down and 1 or 0)))
    local ox, top = x + 22 + k * 2, y + 32
    v.text(x + 14, y + 8, "Зверху", theme.dim, 13)
    local function robot(cx, cy) v.fill(cx + k * 0.12, cy + k * 0.12, math.max(3, k * 0.76), math.max(3, k * 0.76), theme.accent2, 1, k > 8 and 3 or 0) end
    local function box(cx, cy) v.fill(cx + k * 0.12, cy + k * 0.12, math.max(3, k * 0.76), math.max(3, k * 0.76), 0x9A6B3F, 1, k > 8 and 2 or 0) end
    local mid = w.job == "forest" and top + k or top
    if w.job == "forest" then
      for i = 0, s[1] - 1 do for _, r in ipairs {0, 2} do v.circle(ox + (i * 4 + 0.5) * k, top + (r + 0.5) * k, math.max(2, k * 0.42), j[6]) end end
    else v.fill(ox, top, l * k, b * k, j[6], 0.55, 0) v.outline(ox, top, l * k, b * k, j[6], 2, 0) end
    robot(ox - k, mid) box(ox - 2 * k, mid)
    local side = top + b * k + 28
    v.text(x + 14, side - 22, "Збоку", theme.dim, 13)
    if w.job == "forest" then
      for i = 0, s[1] - 1 do
        v.fill(ox + (i * 4 + 0.35) * k, side + k * 2, math.max(1, k * 0.3), k * 4, 0x9A6B3F)
        v.fill(ox + (i * 4 - 0.7) * k, side + k * 0.2, k * 2.4, k * 2.6, j[6], 1, k > 6 and 4 or 0)
      end
      robot(ox - k, side + 5 * k) box(ox - 2 * k, side + 5 * k)
      v.line(x + 14, side + 6 * k, x + width - 14, side + 6 * k, theme.line, 2)
    else
      v.fill(ox, side, l * k, h * k, j[6], 0.55, 0) v.outline(ox, side, l * k, h * k, j[6], 2, 0)
      local fy = down and side or side + (h - 1) * k
      robot(ox - k, fy) box(ox - 2 * k, fy)
    end
  end

  local function stepper(x, y, width, spec, i)
    local s = w.sizes[w.job]
    v.text(x, y + 9, spec[1], theme.text, 16)
    local function add(n) s[i] = math.max(spec[3], math.min(spec[4], s[i] + n)) C.draw(w) end
    local bx = x + width - 236
    for k, t in ipairs {{"−10", -10}, {"−1", -1}} do C.press(w, bx + (k - 1) * 48, y, 44, 34, t[1], function() add(t[2]) end, theme.title, theme.text) end
    C.middle(bx + 96, y + 7, 44, 22, tostring(s[i]), theme.text, 18, "bold")
    for k, t in ipairs {{"+1", 1}, {"+10", 10}} do C.press(w, bx + 140 + (k - 1) * 48, y, 44, 34, t[1], function() add(t[2]) end, theme.title, theme.text) end
  end

  local function tell(r, what) C.monitor("robotTell", r.id, what) C.draw(w) end

  function w:paint(x, y, width, height)
    local l = C.monitor("getRobots")
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    if not l or #l == 0 then
      C.icon("robot", x + width / 2 - 40, y + height / 2 - 140, 80)
      C.middle(x, y + height / 2 - 40, width, 30, l and "Роботів поруч не видно" or "Потрібен новіший мод Coffee PC", theme.text, 19, "bold")
      if l then
        for i, t in ipairs {"Збери робота OpenComputers в автоматі-збирачі, обов'язково з Inventory Upgrade", "Програма чи диск йому не потрібні, думає за нього комп'ютер", "Постав не далі 48 блоків звідси й дай у слот інструмента кирку або сокиру"} do C.middle(x, y + height / 2 - 12 + i * 24, width, 24, t, theme.dim, 15) end
      end
      return
    end
    table.sort(l, function(a, b) return a.id < b.id end)
    -- who
    local lw = 244
    v.fill(x, y, lw, height, theme.panel)
    local r
    for _, a in ipairs(l) do if a.id == self.who then r = a end end
    r = r or l[1]
    self.who = r.id
    for i, a in ipairs(l) do
      local ry = y + 12 + (i - 1) * 74
      if ry + 66 > y + height then break end
      local on = a == r
      v.fill(x + 10, ry, lw - 20, 66, on and theme.accent or theme.title, 1, 12)
      C.icon("robot", x + 18, ry + 13, 40)
      v.text(x + 68, ry + 9, C.fit(a.name, lw - 88, 16, "bold"), on and 0xFFFFFF or theme.text, 16, "bold")
      local t = a.gone and "Далеко" or a.held and "Чекає на тебе" or a.paused and "Пауза" or a.job and JOBS[a.job] and JOBS[a.job][1] .. (a.job ~= "forest" and string.format(", %d%%", a.done * 100 // 1) or "") or "Вільний"
      v.text(x + 68, ry + 34, t, on and 0xFFFFFF or a.held and theme.red or a.job and theme.green or theme.dim, 14)
      C.hit(self, x + 10, ry, lw - 20, 66, function() self.who = a.id C.draw(self) end)
    end
    local cx, cw = x + lw + 18, width - lw - 36
    -- how it is
    local cy = y + 14
    if not r.gone then
      local p = r.energy
      v.text(cx, cy, string.format("Заряд %d%%", p * 100 // 1), p < 0.2 and theme.red or theme.text, 15)
      v.fill(cx, cy + 23, 120, 6, theme.line, 1, 3)
      if p > 0.05 then v.fill(cx, cy + 23, 120 * p, 6, p < 0.2 and theme.red or theme.green, 1, 3) end
      v.text(cx + 146, cy, string.format("Речі %d/%d", r.used, r.slots), r.slots == 0 and theme.red or theme.text, 15)
      v.text(cx + 256, cy, C.fit(r.tool and r.tool .. (r.wear and string.format(", %d%%", r.wear * 100 // 1) or "") or "Без інструмента", cw - 256, 15), r.tool and theme.text or theme.accent2, 15)
      v.text(cx + 146, cy + 20, string.format("%d %d %d, %d м звідси, дивиться на %s", r.x, r.y, r.z, r.far // 1, ({[0] = "північ", "південь", "захід", "схід"})[r.facing] or "?"), theme.dim, 13)
    else v.text(cx, cy, string.format("Був на %d %d %d", r.x, r.y, r.z), theme.dim, 15) end
    cy = cy + 52
    if v.scaleLayer and C.can("steer") then
      C.press(self, x + 10, y + height - 54, lw - 20, 42, r.job and "Дивитись його очима" or "Сісти за кермо", function()
        local ok, why = C.monitor("steer", C.user() or "", r.id)
        if not ok then C.message("Не вийшло", why) end
      end, theme.accent, 0xFFFFFF)
    end
    if r.job then
      local j = JOBS[r.job] or {r.job, "", nil, nil, nil, theme.accent}
      v.fill(cx, cy, cw, 190, theme.title, 1, 14)
      v.text(cx + 20, cy + 18, j[1], theme.text, 24, "bold")
      v.text(cx + 20, cy + 52, r.job == "forest" and "Рядів: " .. r.l .. (r.rounds > 0 and ", обходів: " .. r.rounds or "") or r.job == "wall" and string.format("%d на %d блоків", r.l, r.h) or string.format("%d на %d, %s %d", r.l, r.w, r.job == "pit" and "глибина" or "висота", r.h), theme.dim, 15)
      v.text(cx + 20, cy + 84, C.fit(r.paused and "Пауза" or r.note, cw - 40, 17, "bold"), r.held and theme.red or r.paused and theme.accent2 or theme.green, 17, "bold")
      if r.job ~= "forest" then
        v.fill(cx + 20, cy + 116, cw - 40, 8, theme.line, 1, 4)
        if r.done > 0.02 then v.fill(cx + 20, cy + 116, (cw - 40) * math.min(1, r.done), 8, j[6], 1, 4) end
      end
      C.press(self, cx + 20, cy + 138, 130, 36, r.paused and "Далі" or "Пауза", function() tell(r, r.paused and "go" or "pause") end)
      C.press(self, cx + 160, cy + 138, 130, 36, "Додому", function() tell(r, "home") end, theme.field, theme.text)
      if r.gone or r.held then C.press(self, cx + 300, cy + 138, 130, 36, "Забути", function() tell(r, "forget") end, theme.field, theme.text) end
      v.text(cx, cy + 208, "Комп'ютер можна вимкнути, робот працює сам. Головне, щоб", theme.dim, 14)
      v.text(cx, cy + 228, "ти був недалеко або стояв завантажувач чанків.", theme.dim, 14)
      return
    end
    if r.gone then return end
    local bw = (cw - 32) / 5
    for i, id in ipairs(ORDER) do C.press(self, cx + (i - 1) * (bw + 8), cy, bw, 36, JOBS[id][1], function() self.job = id C.draw(self) end, self.job == id and theme.accent or theme.title, self.job == id and 0xFFFFFF or theme.text) end
    local j = JOBS[self.job]
    v.text(cx, cy + 48, j[2], theme.dim, 15)
    local py = cy + 76
    plan(cx, py, cw, 190)
    py = py + 204
    for i = 1, 3 do if j[i + 2] then stepper(cx, py, cw, j[i + 2], i) py = py + 40 end end
    if self.job == "room" or self.job == "tunnel" then
      v.fill(cx, py + 5, 46, 24, lights and theme.accent or theme.line, 1, 12)
      v.circle(cx + (lights and 34 or 12), py + 17, 9, 0xFFFFFF)
      v.text(cx + 58, py + 8, "Ставити факели, якщо вони в ньому є", theme.text, 15)
      C.hit(self, cx - 4, py, cw, 34, function() lights = not lights C.draw(self) end)
    end
    local by = y + height - 52
    C.press(self, cx, by, 150, 38, "До роботи", function()
      local s = self.sizes[self.job]
      local ok, why = C.monitor("robotJob", r.id, self.job, s[1], s[2], s[3], lights)
      if not ok then C.message("Робот не поїхав", why or "Не вийшло") end
      C.draw(self)
    end)
    v.text(cx + 168, by + 2, C.fit("Позаду нього постав скриню, поруч зарядник.", cw - 170, 14), theme.dim, 14)
    v.text(cx + 168, by + 20, C.fit("Скрині й механізми на шляху він не чіпає.", cw - 170, 14), theme.dim, 14)
  end
  return w
end}
