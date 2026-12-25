local C = ...
local v, theme = C.v, C.theme

-- what has come with this version; opens by itself once after an update
local LIST = {
  {"turret", "Захист: турелі й тривога", {
    "Новий блок «Турель». Ставиться на підлогу або під стелю",
    "Стріляє лазером від енергії IC2 або стрілами зі скрині впритул",
    "Режими: моби, моби й чужі гравці, лише чужі, тільки попереджати",
    "Чужих спершу попереджає і чекає, скільки ти скажеш. Своїх додаєш за ніком",
    "Нею можна керувати самому, дивлячись її очима",
    "Тривога: сирена з монітора й колонок, сповіщення, хто прийшов",
    "Під час тривоги світло блимає, а двері зачиняються: налаштуй у програмі «Дім»"}, "getTurrets"},
  {"robot", "Робот-працівник", {
    "Нова програма «Робот» дає роботу звичайному роботу OpenComputers",
    "Викопає кімнату будь-якого розміру, тунель з факелами або яму до самого дна",
    "Збудує стіну з блоків, які лежать у ньому чи у скрині",
    "Доглядає ліс: рубає дерева, збирає саджанці й садить нові",
    "Повний або розряджений сам їде додому, розвантажується у скриню і вертається",
    "Показує план роботи зверху і збоку, відсоток готовності, заряд і стан інструмента",
    "Не чіпає скринь і механізмів, а якщо застряг, то каже чому",
    "Працює навіть з вимкненим комп'ютером, пам'ятає роботу після перезаходу"}, "robotJob"},
  {"tablet", "HD-планшет", {
    "Новий предмет: клацни ним по монітору, і екран завжди з тобою",
    "Відкривається з будь-якого місця й навіть з іншого виміру",
    "Усе працює, як біля монітора: мишка, клавіатура, браузер зі звуком",
    "Землю біля монітора має тримати завантажувач чанків"}, "robotJob"},
  {"sorter", "Сортувальник", {
    "Розкладає речі по скринях навколо Transposer з OpenComputers",
    "Правила за назвою, за модом або готові: руди, злитки, пил, дерево, їжа",
    "Окрема скриня для всього іншого",
    "Каже, коли скриня повна, і рахує, скільки вже розкладено"}},
  {"geo", "Геоаналізатор", {
    "Карта того, що під землею, шар за шаром, 48 на 48 блоків",
    "Руди, печери, вода й лава різними кольорами",
    "Клацни на карту, і побачиш, скільки блоків іти й куди",
    "Усю землю можна вивести на голограму"}},
  {"energy", "Пристрої: чотири нові моди", {
    "Botania: скільки мани в басейні й коли він буде повний",
    "Draconic Evolution: енергетичне ядро, скільки в ньому RF і рівень",
    "Драконічний реактор: температура, поле, насичення, паливо і сирена, коли стає небезпечно",
    "Galacticraft: енергія машин і сховищ, кисень, чи герметична кімната",
    "Стартовий майданчик: яка ракета стоїть і чи вистачить палива"}, "robotJob"},
  {"season", "Пори року", {
    "Погода на робочому столі показує пору року з Serene Seasons",
    "І скільки днів лишилось до наступної"}, "robotJob"},
  {"store", "Дрібниці", {
    "Це вікно. Відкрити його знову: Налаштування, Оновлення, «Що нового»",
    "У магазині лише те, що підтримує твій мод",
    "Чотири нові іконки"}},
  {"home", "Якщо пропустив минулі версії", {
    "«Дім»: світло по кімнатах, важелі, правила за часом, наближенням і зарядом",
    "«Дім» керує й редстоуном: ворота, поршні, лампи",
    "«Голограма»: ялинка з гірляндою, модель бази, заряд, годинник",
    "«Радар»: хто рухається біля датчика",
    "Черга в реплікаторі: сам зробить усе за списком",
    "Стан кожного компонента реактора і попередження про перегрів",
    "Склад: сортування й фільтр за модами",
    "Міні-плеєр радіо з кнопкою назад",
    "Оновлення з GitHub однією кнопкою і повернення минулої версії"}},
}

return {name = "Що нового", color = 0xE07A45, hidden = true, icon = function(x, y, size) C.icon("news", x, y, size) end, new = function()
  local w = {w = 780, h = 620, least = {560, 400}, center = true, top = 0}
  local HEAD, ROW = 60, 27
  -- lines cut by width
  local function wrap(t, width)
    local l, now = {}, ""
    for word in t:gmatch("%S+") do
      local n = now == "" and word or now .. " " .. word
      if v.textWidth(n, 16) > width and now ~= "" then l[#l + 1], now = now, word else now = n end
    end
    l[#l + 1] = now
    return l
  end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    height = height - 12
    v.clip(x, y, width, height - 58)
    local cy = y + 18 - self.top
    C.icon("news", x + 24, cy, 64)
    v.text(x + 106, cy + 4, "CoffeeOS " .. C.version:gsub("(%d)0$", "%1"), theme.text, 30, "bold")
    v.text(x + 106, cy + 42, "Гортай, тут багато", theme.dim, 16)
    cy = cy + 88
    for _, s in ipairs(LIST) do
      if not s[4] or C.can(s[4]) then
        local rows, n = {}, 0
        for i, t in ipairs(s[3]) do rows[i] = wrap(t, width - 92) n = n + #rows[i] end
        local h = HEAD + n * 22 + #rows * (ROW - 22) + 8
        if cy + h > y and cy < y + height then
          v.fill(x + 16, cy, width - 32, h, theme.title, 1, 14)
          C.icon(s[1], x + 28, cy + 10, 38)
          v.text(x + 80, cy + 18, s[2], theme.text, 20, "bold")
          local ry = cy + HEAD
          for _, r in ipairs(rows) do
            v.circle(x + 40, ry + 9, 3, theme.accent2)
            for _, t in ipairs(r) do v.text(x + 54, ry, t, theme.text, 16) ry = ry + 22 end
            ry = ry + ROW - 22
          end
        end
        cy = cy + h + 12
      end
    end
    self.most = math.max(0, cy + self.top - (y + height - 58))
    v.clip()
    v.line(x, y + height - 58, x + width, y + height - 58, theme.line, 1)
    if self.most > 0 then
      local th = height - 58
      local bar = math.max(30, th * th / (th + self.most))
      v.fill(x + width - 9, y + (th - bar) * self.top / self.most, 5, bar, theme.dim, 0.6, 2)
    end
    C.press(self, x + width - 176, y + height - 48, 160, 38, "Чудово", function() C.close(self) end)
    v.text(x + 20, y + height - 38, "Нові програми чекають у магазині", theme.dim, 15)
    C.press(self, x + width - 346, y + height - 48, 160, 38, "До магазину", function() C.close(self) C.open("store") end, theme.title, theme.text)
  end
  function w:scroll(d) self.top = math.max(0, math.min(self.most or 0, self.top - d * 60)) C.draw(self) end
  return w
end}
