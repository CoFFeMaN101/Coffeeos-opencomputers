local C = ...
local v, theme = C.v, C.theme
-- five letters, six tries
local WORDS = {}
for x in ([[
абзац автор агент адрес азарт аркуш атака балет банка баран барва бджоли берег білка бісер
битва бочка брама буква булка бурун вагон ванна вежа верба весло весна вечір виток вишня вітер
віник вірус волос ворон вулик вушко газон гайка галка гараж герой гілка голка голос голуб гонка горіх город горло грива
група груша гусак двері джміль дихання добро довід дошка думка дятел екран ефект ешафот жабка жираф жовток завод загін замок
запах запис засіб засув зебра зерно зірка злива зошит зграя іграш ікона ігри казан казка каска карта катер
качка квота кефір килим кишка кілок клоун ключі книга кобза ковид козак коло колос комар комин конус копія
корал кораб кордон корок крига криза крило крісло кріль кубок кузов кулак кухня лавка лазер лампа лапка левада
лижва лимон липка лицар лінза лісок літак літер лопух магія майка майже малюк манго маска масло мафія мачта медик мережа метал метод метро
миска місце місто місяць молот морва мороз моток мотор музей музика мураха набір навик назва намет народ насос ножик носок
обмін обрій овоча одяг океан олень олівець опера опора орден осінь отвір охорона падло палац палка панда папір парад парта парус паста
пенал перон песик печер пиріг пісня пісок підлога плита повар повід повня пояси покер полин полум помпа посуд потік потяг пошта праця
принц проза птаха пульт пусто пюпітр радар радіо район ранок рибак ринок ритм ріпка робот рояль рубін рукав русло ручка салат
салон сарай сахар сенат сервер серце сироп сірка скала сніг совок сокіл сокира сосна спина спорт спека спрут ставок старт
степ стіна стілець стовп сукня сумка сусід схема сцена табір таксі талон танго танок тариф театр текст темп теорія тигр тиждень тиква
титан товар толока торба точка трава тризуб труба туман тунель турка тюлень убори уклін уламок
умова успіх утома учень фарба фауна фільм фішка форма фраза фугас халат халва хатка хвиля хвіст хліба хмара хокей цапик цегла центр цирка
цифра чайка чапля чашка череп число чобіт човен чохол шабля шапка шафка шахта шибка шийка шкала школа штани штора шуруп щелеп щітка щогла ягода
якість ялина ярлик ящірка]]):gmatch("%S+") do if unicode.len(x) == 5 then WORDS[#WORDS + 1] = x end end
local BAD = {["іграш"] = 1, ["ковид"] = 1, ["кораб"] = 1, ["майже"] = 1, ["падло"] = 1, ["печер"] = 1, ["полум"] = 1, ["пусто"] = 1, ["сахар"] = 1, ["тиква"] = 1, ["хліба"] = 1, ["цирка"] = 1, ["щелеп"] = 1, ["овоча"] = 1, ["повар"] = 1, ["літер"] = 1, ["бурун"] = 1, ["адрес"] = 1, ["убори"] = 1, ["пояси"] = 1, ["ключі"] = 1, ["мачта"] = 1, ["карта"] = nil}
for i = #WORDS, 1, -1 do if BAD[WORDS[i]] then table.remove(WORDS, i) end end
local ROWS = {"йцукенгшщзхї", "фівапролджє", "ґячсмитьбю"}
local OK, NEAR, NO = 0x3E9E57, 0xC9992E, 0x55515C

return {name = "Словко", color = 0x3E9E57, words = WORDS, new = function()
  local w = {w = 670, h = 690, fixed = true}
  function w:new() self.word, self.tries, self.text, self.done, self.known, self.note = WORDS[math.random(#WORDS)], {}, "", nil, {}, "Вгадай слово з п'яти літер" end
  local function chars(s) local t = {} for i = 1, unicode.len(s) do t[i] = unicode.sub(s, i, i) end return t end
  local function check(s)
    local a, b, r, left = chars(s), chars(w.word), {}, {}
    for i = 1, 5 do if a[i] == b[i] then r[i] = OK else left[b[i]] = (left[b[i]] or 0) + 1 end end
    for i = 1, 5 do if not r[i] then if (left[a[i]] or 0) > 0 then r[i] = NEAR left[a[i]] = left[a[i]] - 1 else r[i] = NO end end end
    return r
  end
  function w:enter()
    if self.done then self:new() C.draw(self) return end
    if unicode.len(self.text) < 5 then self.note = "Треба п'ять літер" C.draw(self) return end
    local r = check(self.text)
    self.tries[#self.tries + 1] = {chars(self.text), r}
    for i, c in ipairs(chars(self.text)) do local was = self.known[c] if r[i] == OK or r[i] == NEAR and was ~= OK or not was then self.known[c] = r[i] end end
    self.note = ""
    if self.text == self.word then
      self.done = true
      local n = C.best("words", 0) + 1
      C.best("words", n, true)
      self.note = ({"Неймовірно!", "Геніально!", "Чудово!", "Добре!", "Встиг!", "Ледь-ледь!"})[#self.tries] .. " Enter — нове слово"
      C.beep(1200, 0.1)
    elseif #self.tries == 6 then self.done, self.note = true, "Це було «" .. self.word .. "». Enter — нове слово" C.beep(250, 0.3) end
    self.text = ""
    C.draw(self)
  end
  function w:letter(c)
    if self.done then return end
    c = unicode.lower(c)
    if #c < 2 or not table.concat(ROWS):find(c, 1, true) or unicode.len(self.text) >= 5 then return end
    self.text, self.note = self.text .. c, ""
    C.draw(self)
  end
  function w:rub() if self.text ~= "" then self.text = unicode.len(self.text) > 1 and unicode.sub(self.text, 1, -2) or "" C.draw(self) end end
  function w:paint(x, y, width, height)
    v.fill(x, y, width, height - 12, theme.window)
    v.fill(x, y + height - 24, width, 24, theme.window, 1, 12)
    v.text(x + 18, y + 14, "Вгадано слів: " .. C.best("words", 0), theme.dim, 15)
    C.press(self, x + width - 130, y + 8, 114, 32, "Нове слово", function() self:new() C.draw(self) end, theme.title, theme.text)
    local S = 58
    local ox = x + (width - 5 * (S + 8) + 8) / 2
    local typed = chars(self.text)
    for r = 1, 6 do
      for i = 1, 5 do
        local t = self.tries[r]
        local cx, cy = ox + (i - 1) * (S + 8), y + 50 + (r - 1) * (S + 8)
        local c = t and t[1][i] or r == #self.tries + 1 and not self.done and typed[i]
        if t then v.fill(cx, cy, S, S, t[2][i], 1, 9) else v.outline(cx, cy, S, S, c and theme.dim or theme.line, 2, 9) end
        if c then C.middle(cx, cy, S, S, unicode.upper(c), t and 0xFFFFFF or theme.text, 32, "bold") end
      end
    end
    C.middle(x, y + 450, width, 26, self.note, self.done and theme.accent2 or theme.dim, 16, "bold")
    for r, s in ipairs(ROWS) do
      local l = chars(s)
      local kw = 46
      local kx, ky = x + (width - #l * (kw + 4) + 4 - (r == 3 and 134 or 0)) / 2, y + 484 + (r - 1) * 52
      if r == 3 then C.press(self, kx, ky, 70, 46, "Enter", function() self:enter() end, theme.accent, 0xFFFFFF) kx = kx + 74 end
      for _, c in ipairs(l) do
        C.press(self, kx, ky, kw, 46, unicode.upper(c), function() self:letter(c) end, self.known[c] or theme.title, self.known[c] and 0xFFFFFF or theme.text)
        kx = kx + kw + 4
      end
      if r == 3 then C.press(self, kx, ky, 56, 46, "←", function() self:rub() end, theme.title, theme.text) end
    end
  end
  function w:char(c) self:letter(c) end
  function w:key(k) if k == 257 or k == 335 then self:enter() elseif k == 259 then self:rub() end end
  w:new()
  return w
end}
