local _, CK = ...
local L = CK.L

-- The tabbed wheel (asked: every wheel on one button, gone through like the
-- game's main menu): which wheels it goes through and in what order, and
-- those that hold no item of the bags, the emotes and the ready-made phrases
-- of each language. ConsumableWheel.lua opens it and fills it ("t", its
-- key's wheel); the Wheels tab sets it.
--
-- A tab: "heal" (potions, healthstone, mana gem, bandages), "food" (the
-- other consumables), "usable", "emotes", "chat:fr" (a language's phrases)
-- or "own:3" (a wheel of the player's). Each is a wheel of its own for the
-- secure code, named by letters never "p", "m" or "d" (the small wheels).
local T = {}
CK.WheelTabs = T

-- Every tab at once has to fit above the wheel
T.MAX = 10
-- 3 pages of 8
T.MAX_PHRASES = 24

local function settings() return CK.db.settings end

-- By use (asked), Healing in the middle: the wheel opens there, the usable
-- items and the food on its left, the emotes and the phrases on its right
local BASE = { "usable", "food", "heal", "emotes" }
-- (not the usable items' own wheel, "u": turned off, its key opens nothing)
local BASE_WID = { heal = "h", food = "o", usable = "i", emotes = "e" }
local BASE_ID = { h = "heal", o = "food", i = "usable", e = "emotes", u = "usable" }
-- What "heal" holds; the rest goes to "food" (all of it without "heal")
T.HEALING = { healthPotion = true, manaPotion = true, healthstone = true, manaGem = true, bandage = true }

-- The languages: the client's first, then English, then the others
local CLIENT = ({ frFR = "fr", deDE = "de", esES = "es", esMX = "es", itIT = "it" })[GetLocale()] or "en"
T.CLIENT = CLIENT
T.LANGS = { CLIENT }
for _, lang in ipairs({ "en", "fr", "de", "es", "it" }) do
    if lang ~= CLIENT then T.LANGS[#T.LANGS + 1] = lang end
end

---------------------------------------------------------------------------
-- The tabs
---------------------------------------------------------------------------
function T.WidOf(id)
    if BASE_WID[id] then return BASE_WID[id] end
    local kind, value = id:match("^(%a+):(%w+)$")
    if kind == "chat" then return "q" .. value end
    if kind == "own" then return "w" .. value end
end

function T.IdOf(wid)
    if type(wid) ~= "string" then return nil end
    if BASE_ID[wid] then return BASE_ID[wid] end
    local first, value = wid:match("^(%a)(%w+)$")
    if first == "q" then return "chat:" .. value end
    if first == "w" then return "own:" .. value end
end

-- Every tab there could be, in the order they come by default
local function all()
    local ids = {}
    for _, id in ipairs(BASE) do ids[#ids + 1] = id end
    for _, lang in ipairs(T.LANGS) do ids[#ids + 1] = "chat:" .. lang end
    for _, w in ipairs(CK.MyWheels and CK.MyWheels:List() or {}) do ids[#ids + 1] = "own:" .. w.id end
    return ids
end

-- Ticked by default: the four, the client's language and English
local function byDefault(id)
    return BASE_WID[id] ~= nil or id == "chat:" .. CLIENT or id == "chat:en"
end

-- { { id, wid, on } } in the player's order (settings.wheel.tabs: the ids, a
-- "-" before one not ticked; empty until changed). A wheel deleted is left
-- out, one made since comes last, not ticked
function T:List()
    local list, known, seen = {}, {}, {}
    local ids = all()
    for _, id in ipairs(ids) do known[id] = true end
    local function add(id, on)
        if not known[id] or seen[id] then return end
        seen[id] = true
        list[#list + 1] = { id = id, wid = T.WidOf(id), on = on }
    end
    for _, v in ipairs(settings().wheel.tabs or {}) do
        if type(v) == "string" then
            local off, id = v:match("^(%-?)(.+)$")
            if id then add(id, off == "") end
        end
    end
    for _, id in ipairs(ids) do add(id, byDefault(id)) end
    return list
end

local function changed()
    if CK.ConsumableWheel then CK.ConsumableWheel:Fill() end
end

-- (the table kept: the character's profile holds it)
local function save(list)
    local s = settings().wheel
    if type(s.tabs) ~= "table" then s.tabs = {} end
    for k in pairs(s.tabs) do s.tabs[k] = nil end
    for i, tab in ipairs(list) do s.tabs[i] = (tab.on and "" or "-") .. tab.id end
    changed()
end

function T:Count()
    local n = 0
    for _, tab in ipairs(self:List()) do if tab.on then n = n + 1 end end
    return n
end

-- Ticked or not; false when there is no room for one more
function T:SetOn(id, on)
    if on and self:Count() >= T.MAX then return false end
    local list = self:List()
    for _, tab in ipairs(list) do if tab.id == id then tab.on = on and true or false end end
    save(list)
    return true
end

-- A wheel deleted: its tab too (the next one made takes its number)
function T:Forget(id)
    local tabs = settings().wheel.tabs or {}
    for i = #tabs, 1, -1 do
        if tabs[i] == id or tabs[i] == "-" .. id then table.remove(tabs, i) end
    end
end

-- One place up (-1) or down (1)
function T:Move(id, delta)
    local list = self:List()
    for i, tab in ipairs(list) do
        if tab.id == id then
            local j = i + delta
            if not list[j] then return false end
            list[i], list[j] = list[j], list[i]
            save(list)
            return true
        end
    end
    return false
end

function T:Reset()
    save({})
end

function T:Name(id)
    local kind, value = id:match("^(%a+):(%w+)$")
    if kind == "chat" then return L["TAB_CHAT_" .. value:upper()] end
    if kind == "own" then return CK.MyWheels and CK.MyWheels:Name(tonumber(value)) or L.MYWHEEL_GONE end
    return L["TAB_" .. id:upper()]
end

-- The name of any big wheel: a tab, the consumables ("c") or one of the
-- player's ("3")
function T:WheelName(wid)
    local n = tonumber(wid)
    if n then return CK.MyWheels and CK.MyWheels:Name(n) or "" end
    local id = T.IdOf(wid)
    return id and self:Name(id) or L.SEC_CONSUMABLES
end

-- What a tab is drawn with: a language's letters ("FR"), a cell of the tabs'
-- sheet, or the icon of the player's wheel
local CELLS = { heal = 0, food = 1, usable = 2, emotes = 3 }
function T:Mark(id)
    local kind, value = id:match("^(%a+):(%w+)$")
    if kind == "chat" then return "code", value:upper() end
    if kind == "own" then return "icon", CK.MyWheels and CK.MyWheels:Icon(tonumber(value)) end
    return "cell", CELLS[id]
end

---------------------------------------------------------------------------
-- The emotes: the game's own, by their command in the client's language;
-- the pictures ours (textures/ck_emotes, 4 x 4)
---------------------------------------------------------------------------
T.EMOTES = {
    { token = "WAVE", cmd = "/wave", on = true }, { token = "THANK", cmd = "/thank", on = true },
    { token = "CHEER", cmd = "/cheer", on = true }, { token = "DANCE", cmd = "/dance", on = true },
    { token = "LAUGH", cmd = "/laugh", on = true }, { token = "CRY", cmd = "/cry", on = true },
    { token = "BOW", cmd = "/bow", on = true }, { token = "ROLL", cmd = "/roll", on = true },
    { token = "APPLAUD", cmd = "/applaud" }, { token = "SALUTE", cmd = "/salute" },
    { token = "KISS", cmd = "/kiss" }, { token = "ANGRY", cmd = "/angry" },
    { token = "SIT", cmd = "/sit" }, { token = "SLEEP", cmd = "/sleep" },
    { token = "POINT", cmd = "/point" }, { token = "CHICKEN", cmd = "/chicken" },
}
local SHEET = "Interface\\AddOns\\EasyController\\textures\\ck_emotes"
for i, e in ipairs(T.EMOTES) do
    local col, row = (i - 1) % 4, math.floor((i - 1) / 4)
    e.icon = { sheet = SHEET, coords = { col / 4, (col + 1) / 4, row / 4, (row + 1) / 4 } }
end

function T:EmoteOn(token)
    local saved = settings().wheelEmotes
    local v = saved and saved[token]
    if type(v) == "boolean" then return v end
    for _, e in ipairs(T.EMOTES) do if e.token == token then return e.on == true end end
    return false
end

function T:SetEmote(token, on)
    local s = settings()
    if type(s.wheelEmotes) ~= "table" then s.wheelEmotes = {} end
    s.wheelEmotes[token] = on and true or false
    changed()
end

-- Its picture before its name, for the settings
function T.EmoteLabel(e)
    local c = e.icon.coords
    return format("|T%s:18:18:0:0:512:512:%d:%d:%d:%d|t  %s", SHEET, c[1] * 512, c[2] * 512, c[3] * 512, c[4] * 512,
        L["EMOTE_" .. e.token])
end

local function emotes()
    local list = {}
    for _, e in ipairs(T.EMOTES) do
        if T:EmoteOn(e.token) then
            local cmd = CK.Phrases and CK.Phrases.EmoteCommand(e.token, e.cmd) or e.cmd
            list[#list + 1] = { kind = "cmd", text = cmd, emote = e.token, name = L["EMOTE_" .. e.token], icon = e.icon }
        end
    end
    return list
end

---------------------------------------------------------------------------
-- The phrases, by language: ours until one is changed (the account's then,
-- settings.wheelPhrases). One that starts with "/" is a command, run as it is
---------------------------------------------------------------------------
local PHRASES = {
    en = { "Hello!", "Thank you!", "I need healing", "Out of mana", "Follow me", "Wait here", "I'm ready",
        "Sorry, my bad", "Goodbye!", "Well done!", "On my way", "Let's go", "Look out!", "One moment", "No problem",
        "Good luck!" },
    fr = { "Bonjour !", "Merci !", "Besoin de soins", "Plus de mana", "Suivez-moi", "Attendez ici", "Je suis prêt",
        "Désolé, ma faute", "Au revoir !", "Bien joué !", "J'arrive", "On y va", "Attention !", "Un instant",
        "Pas de problème", "Bonne chance !" },
    de = { "Hallo!", "Danke!", "Brauche Heilung", "Kein Mana mehr", "Folgt mir", "Wartet hier", "Ich bin bereit",
        "Tut mir leid", "Tschüss!", "Gut gemacht!", "Bin unterwegs", "Los geht's", "Vorsicht!", "Moment bitte",
        "Kein Problem", "Viel Glück!" },
    es = { "¡Hola!", "¡Gracias!", "Necesito curación", "Sin maná", "Seguidme", "Esperad aquí", "Todo listo",
        "Perdón, culpa mía", "¡Adiós!", "¡Bien hecho!", "Voy para allá", "¡Vamos!", "¡Cuidado!", "Un momento",
        "No hay problema", "¡Buena suerte!" },
    it = { "Ciao!", "Grazie!", "Mi servono cure", "Mana finito", "Seguitemi", "Aspettate qui", "Tutto pronto",
        "Scusate, colpa mia", "Arrivederci!", "Ben fatto!", "Arrivo", "Andiamo!", "Attenzione!", "Un momento",
        "Nessun problema", "Buona fortuna!" },
}
T.PHRASES = PHRASES

local function clean(text)
    return CK.Phrases and CK.Phrases.Clean(text) or tostring(text or "")
end

function T:Phrases(lang)
    local saved = settings().wheelPhrases
    saved = saved and saved[lang]
    return type(saved) == "table" and saved or PHRASES[lang] or {}
end

-- The list to change: ours saved first
local function editable(lang)
    local s = settings()
    if type(s.wheelPhrases) ~= "table" then s.wheelPhrases = {} end
    if type(s.wheelPhrases[lang]) ~= "table" then
        local copy = {}
        for i, text in ipairs(PHRASES[lang] or {}) do copy[i] = text end
        s.wheelPhrases[lang] = copy
    end
    return s.wheelPhrases[lang]
end

function T:PhrasesChanged(lang)
    local saved = settings().wheelPhrases
    return type(saved) == "table" and type(saved[lang]) == "table"
end

-- Rewritten; left empty, it goes
function T:SetPhrase(lang, i, text)
    text = clean(text)
    local list = editable(lang)
    if not list[i] then return end
    if text == "" then table.remove(list, i) else list[i] = text end
    changed()
end

function T:AddPhrase(lang, text)
    text = clean(text)
    if text == "" or #self:Phrases(lang) >= T.MAX_PHRASES then return false end
    local list = editable(lang)
    list[#list + 1] = text
    changed()
    return true
end

function T:MovePhrase(lang, i, delta)
    local list = self:Phrases(lang)
    if not (list[i] and list[i + delta]) then return false end
    list = editable(lang)
    list[i], list[i + delta] = list[i + delta], list[i]
    changed()
    return true
end

function T:ResetPhrases(lang)
    local saved = settings().wheelPhrases
    if type(saved) == "table" then saved[lang] = nil end
    changed()
end

local function phrases(lang)
    local list = {}
    for _, text in ipairs(T:Phrases(lang)) do
        if type(text) == "string" and text ~= "" and #list < T.MAX_PHRASES then
            list[#list + 1] = { kind = text:sub(1, 1) == "/" and "cmd" or "say", text = text }
        end
    end
    return list
end

-- A wheel of the player's as a tab: its filled slots, one after the other,
-- whatever its type (a D-pad wheel's 4)
local function own(n)
    local MW = CK.MyWheels
    local list = {}
    if not (MW and MW:Get(n)) then return list end
    local entries = MW:Entries(n)
    for _, slot in ipairs(MW:Slots(n)) do
        if entries[slot] then list[#list + 1] = entries[slot] end
    end
    return list
end

-- What a tab holds, in a row (ConsumableWheel.lua cuts it into pages); nil
-- for those it fills from the bags
function T:Entries(id)
    if id == "emotes" then return emotes() end
    local kind, value = id:match("^(%a+):(%w+)$")
    if kind == "chat" then return phrases(value) end
    if kind == "own" then return own(tonumber(value)) end
end
