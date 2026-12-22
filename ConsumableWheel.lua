local _, CK = ...
local L = CK.L

-- Module "consumables wheel": a key of its own (Gamepad tab, or the game's key
-- bindings) opens a wheel of consumables from the bags, drawn by one of our
-- two looks (WheelLooks.lua): as many sections as the page holds items (2
-- items: two halves, 5: five sections), up to 8 a page, LB / RB turn the
-- pages (up to 5). Food, drink,
-- health and mana potions, healthstone, mana gem, bandages, buff food,
-- elixirs and flasks, scrolls. Its key opens it, the left stick chooses (the
-- choice stays when it goes back to the middle; the right stick is the
-- game's, for its own wheels), A uses, B cancels; the D-pad and the
-- mouse work too. While it is open it takes the sticks, like the game's own
-- wheels: the camera and the character stay still. In the middle of the
-- screen (or placed with the mouse or the D-pad).
--
-- Secure code only acts on keys: A reads the left stick from the game's
-- gamepad state. The choice stays when the stick goes back to the middle:
-- noted by our drawing code out of combat, and in combat by the left
-- stick's direction keys, which the game sends while the wheel is open
-- (its GamePadStickAxisButtons setting, on only then).
--
-- It works in combat: the wheel, its slots and the keys it takes while open
-- are secure frames and snippets run by the game (its restricted
-- environment), so a press does what a click of the player's would. The
-- items in the slots can only change out of combat (a rule of the game): the
-- wheel is filled from the bags then. The pictures (icons, counts, cooldowns,
-- the selection ring) are ours, drawn over it.
--
-- The same wheel also shows the player's own wheels (MyWheels.lua): each has
-- a key of its own, 8 slots on one page, spells, items or macros. The open
-- wheel is the "wheel" attribute: "c" (consumables) or "1" to "8".
--
-- And the tabbed wheel ("t" for its key): the wheels of its tabs
-- (WheelTabs.lua: what heals, what is eaten, the usable items, emotes,
-- phrases, the player's own), one after the other with LB / RB, each one's
-- pages with the D-pad's left and right. "ck-tabbed" says it is the one
-- open; its tabs are wheels like the others ("h", "o", "e", "qfr", "w3").
--
-- And the party spells' wheels ("p" and the spell's ID): a spell put on a
-- key from the Gamepad tab's Party list opens a small wheel like the game's
-- flyouts (hunter aspects), centred on the button that holds the spell (the
-- spell drawn in its middle): the party's members around it, each always in
-- the same place (you at the bottom, member 1 on the left, then clockwise),
-- only those who are there, their portraits and names. Aimed with the right
-- stick (like the game's flyouts), at the nearest member there; the key
-- held, aimed, let go casts the spell on that member, the target kept (the
-- slot's button has its unit); a short press leaves it open: aim, then A.
-- Drawn by its own frame (`pview`): the big wheel's drawing stays as it is.
local W = {}
CK.ConsumableWheel = W

local SEGMENTS, PAGES = 8, 5
W.MY_MAX = 8
local MAX = SEGMENTS * PAGES
local AIM = 0.5     -- the stick aims past half its course
-- The wheels' frame. What is drawn in it, and where each slot's button goes,
-- is the look's (WheelLooks.lua); a small wheel's buttons: ICON_RADIUS apart
local WHEEL_SIZE, ICON_RADIUS, SLOT = 512, 128, 46
-- A small wheel's buttons, and a big one's without a place of its own
local BUTTON = SLOT + 14
-- A party spell's wheel: its members' places (you, then party1 to party4),
-- their direction from the middle: you at the bottom, then clockwise every
-- fifth of a turn (member 1 on the left)
local PARTY_UNITS = { "player", "party1", "party2", "party3", "party4" }
local PARTY_RADIUS, PARTY_SLOT, PARTY_CENTER, PARTY_BASE = 62, 38, 44, 196
-- A D-pad wheel's glyphs: outside their slot, inside the round base
local DPAD_GLYPH_R = 90
-- Each member's health as a ring around their portrait (asked): its size,
-- its arcs (one a 40th of the health), how far it reaches past the portrait
local HP_RING, HP_ARCS = 50, 40
local HP_RING_OUT = (HP_RING - PARTY_SLOT) / 2
local PARTY_DIRS = {}
for i = 1, #PARTY_UNITS do
    local a = math.pi + (i - 1) * 2 * math.pi / #PARTY_UNITS
    PARTY_DIRS[i] = { math.sin(a), math.cos(a) }
end
W.PARTY_DIRS = PARTY_DIRS
local function isParty(wid) return type(wid) == "string" and wid:sub(1, 1) == "p" end
W.isParty = isParty
-- A mini wheel ("m" and the wheel's number): a wheel of the player's made
-- small (asked: like the game's flyouts, the hunter's aspects), handled as a
-- party spell's: on its button, aimed with the right stick, let go to use
local function isMini(wid) return type(wid) == "string" and wid:sub(1, 1) == "m" end
W.isMini = isMini
local function isSmall(wid) return isParty(wid) or isMini(wid) end
W.isSmall = isSmall
-- A D-pad wheel ("d" and the wheel's number; asked): a mini wheel of 4
-- slots in a cross, on its button too, but no stick: while it is open the
-- D-pad is its keys, a direction uses its slot at once (on its release,
-- the opening key's own release left alone). Its slots keep their place
-- (up, right, down, left), an empty one shows nothing. The sticks stay the
-- character's: walking on while choosing.
local function isDpad(wid) return type(wid) == "string" and wid:sub(1, 1) == "d" end
W.isDpad = isDpad
-- A phrase to send ("say": on the group's channel) or a command run as it is
-- ("cmd": an emote, a phrase starting with "/")
local function isText(kind) return kind == "say" or kind == "cmd" end
-- A wheel of phrases ("qfr")
local function isTalk(wid) return type(wid) == "string" and wid:sub(1, 1) == "q" end
-- The D-pad: each direction's slot (the cross's order: up, then clockwise)
local DPAD_SLOTS = { UP = 1, RIGHT = 2, DOWN = 3, LEFT = 4 }
local DPAD_KEYS = { UP = "PADDUP", RIGHT = "PADDRIGHT", DOWN = "PADDDOWN", LEFT = "PADDLEFT" }
local DPAD_GLYPHS = { "DPAD_UP", "DPAD_RIGHT", "DPAD_DOWN", "DPAD_LEFT" }
-- The right stick's direction keys (sent with the game's
-- GamePadStickAxisButtons setting): letting the stick go casts
local PARTY_STICK_KEYS = "PADRSTICKUP,PADRSTICKDOWN,PADRSTICKLEFT,PADRSTICKRIGHT,"
local TEX = "Interface\\AddOns\\EasyController\\textures\\"
-- Slot `i` of a page of `n`: clockwise from the top, its angle (radians,
-- clockwise from 12 o'clock) and its direction (x right, y up)
local function slotAngle(i, n) return (i - 1) * 2 * math.pi / n end
local function slotDir(i, n)
    local a = slotAngle(i, n)
    return math.sin(a), math.cos(a)
end
W.slotDir = slotDir

-- The wheel's kinds, in its order
W.CATEGORIES = { "food", "drink", "healthPotion", "manaPotion", "healthstone", "manaGem", "bandage",
    "buffFood", "elixir", "scroll" }
local CATEGORY_INDEX = {}
for i, c in ipairs(W.CATEGORIES) do CATEGORY_INDEX[c] = i end
-- Not usable in combat (the game's rule): greyed there
local OUT_OF_COMBAT = { food = true, drink = true, buffFood = true }

local HEALTHSTONES = {}
for _, id in ipairs({ 5512, 19004, 19005, 5511, 19006, 19007, 5509, 19008, 19009, 5510, 19010, 19011, 9421, 19012, 19013 }) do
    HEALTHSTONES[id] = true
end
local MANA_GEMS = { [5514] = true, [5513] = true, [8007] = true, [8008] = true }
-- The game's own spells, by ID: their names are in the client's language
local SPELL_FOOD, SPELL_DRINK, SPELL_WELL_FED, SPELL_FIRST_AID = 433, 430, 19705, 746

local function settings() return CK.db.settings.wheel end

---------------------------------------------------------------------------
-- What goes in the wheel
---------------------------------------------------------------------------
local spellNames
local function names()
    if not spellNames then
        local get = C_Spell and C_Spell.GetSpellName or function(id) return (GetSpellInfo(id)) end
        spellNames = { food = get(SPELL_FOOD), drink = get(SPELL_DRINK), wellFed = get(SPELL_WELL_FED),
            firstAid = get(SPELL_FIRST_AID) }
    end
    return spellNames
end

local function secret(v) return issecretvalue ~= nil and issecretvalue(v) or false end

local function tooltipText(id)
    if not (C_TooltipInfo and C_TooltipInfo.GetItemByID) then return "" end
    local ok, data = pcall(C_TooltipInfo.GetItemByID, id)
    local parts = {}
    if ok and type(data) == "table" and data.lines then
        for _, line in ipairs(data.lines) do
            local text = line.leftText
            if type(text) == "string" and not secret(text) then parts[#parts + 1] = text end
        end
    end
    return table.concat(parts, "\n"):lower()
end

-- What using an item does, from its own text ("Use: Restores 2148 health
-- over 30 sec. Must remain seated while eating. If you spend..."): what it
-- restores, then for the buff foods what they give. Nil: nothing said.
-- (asked: the wheel named the food, not whether it is for health or mana)
-- Spaces and letters written out: in some systems "%s" takes the second
-- half of an "à"
local SPACE, LETTER = "[ \t\r\n]", "a-z\128-\255"
-- The game's "Use:": its word, and its colon as the language writes it
local function useWord() return (ITEM_SPELL_TRIGGER_ONUSE or "Use:"):match("^([^ :\194]+)(.*)$") end

local function useText(id)
    if not (C_TooltipInfo and C_TooltipInfo.GetItemByID) then return nil end
    local ok, data = pcall(C_TooltipInfo.GetItemByID, id)
    local word = useWord()
    for _, line in ipairs(ok and type(data) == "table" and type(data.lines) == "table" and data.lines or {}) do
        local text = line.leftText
        if type(text) == "string" and not secret(text) then
            text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("\194\160", " "):gsub(SPACE .. "+", " ")
            if word and text:sub(1, #word) == word then
                -- (French puts a space before the colon)
                local said = text:sub(#word + 1):match("^ ?: ?(.+)$")
                if said then return said end
            end
        end
    end
end

-- The sentences of a text: a full stop, then a capital ("30 Sek. 2148
-- Gesundheit" is one)
local function sentences(text)
    local list, from = {}, 1
    for stop, after in text:gmatch("()%. ()[A-Z\195]") do
        list[#list + 1] = text:sub(from, stop - 1)
        from = after
    end
    list[#list + 1] = text:sub(from):gsub("%.$", "")
    return list
end

local HEAL_COLOR, MANA_COLOR = "|cff7ddc6b", "|cff6fb7ff"
-- Between "well fed" and its first number: "and gain" (longer: words that
-- say what is gained, kept)
local WELL_FED_LINK = 18

-- What each kind gives back
local GIVES = { food = "health", buffFood = "health", healthPotion = "health", healthstone = "health", bandage = "health",
    drink = "mana", manaPotion = "mana", manaGem = "mana" }

-- Where a text has a word (a whole one: French "devient" holds "vie", its
-- health)
local function wordAt(s, word)
    word = word:lower():gsub("%p", "%%%0")
    return (s:lower():find("%f[" .. LETTER .. "]" .. word .. "%f[^" .. LETTER .. "]"))
end
local function restoring(s) return wordAt(s, HEALTH or "health"), wordAt(s, MANA or "mana") end

-- An item's use: the part that says what it gives back, where it says
-- health and mana (nil: it doesn't), the sentences, how many that part took
local function useOf(id)
    local text = useText(id)
    if not text then return nil end
    -- (its own cooldown, in brackets at the end: the slot shows it)
    text = text:gsub(" *%b() *$", "")
    local list = sentences(text)
    local first, at = list[1], 1
    local heals, restores = restoring(first)
    -- Health or mana named further on only: up to there (cut too soon at an
    -- abbreviation's full stop)
    local later, orMana = restoring(text)
    while (later or orMana) and not (heals or restores) and list[at + 1] do
        at = at + 1
        first = first .. ". " .. list[at]
        heals, restores = restoring(first)
    end
    return first, heals, restores, list, at
end

-- `cat`: its kind (an English bandage heals "damage", a healthstone gives
-- "life": health all the same)
function W.Effect(id, cat)
    local first, heals, restores, list, at = useOf(id)
    if not first then return nil end
    if not (heals or restores) and (cat == "bandage" or cat == "healthstone") then heals = 1 end
    if (heals == nil) ~= (restores == nil) then first = (heals and HEAL_COLOR or MANA_COLOR) .. first .. "|r" end
    local fed = names().wellFed
    for i = at + 1, fed and #list or 0 do
        local from, to = list[i]:lower():find(fed:lower(), 1, true)
        if from then
            local number = list[i]:find("%d", to + 1)
            local gain = list[i]:sub(to + 1)
            if number and number - to <= WELL_FED_LINK then
                local _, colon = useWord()
                gain = (colon or ":") .. " " .. list[i]:sub(number)
            end
            return first .. "\n" .. fed .. gain
        end
    end
    return first
end

-- A text's numbers, each as it is written ("7 500", "2,148", "5%") and where
local function numbersOf(s)
    local list, at = {}, 1
    while true do
        local from, to = s:find("%d+", at)
        if not from then return list end
        while true do
            local _, more = s:find("^[ ,.]%d%d%d", to + 1)
            if not more or s:find("^%d", more + 1) then break end
            to = more
        end
        local _, percent = s:find("^ ?%%", to + 1)
        to = percent or to
        list[#list + 1] = { from = from, to = to, text = s:sub(from, to) }
        at = to + 1
    end
end

-- The number said before a word ("70 to 90 points of mana": "70-90")
local RANGE = { ["à"] = true, to = true, bis = true, a = true, ["-"] = true }
local function amountBefore(s, numbers, word)
    local found
    for i, n in ipairs(numbers) do if n.to < word then found = i end end
    if not found then return nil end
    local n, before = numbers[found], numbers[found - 1]
    if before and RANGE[s:sub(before.to + 1, n.from - 1):gsub(" ", "")] then return before.text .. "-" .. n.text end
    return n.text
end

-- "Health" inside a text: small, but in German
local function small(word)
    if GetLocale() == "deDE" then return word end
    return word:sub(1, 1):lower() .. word:sub(2)
end

-- What an item gives back, for under its icon: "2148 health" in green,
-- "4410 mana" in blue, and the buff of a buff food. Nil: nothing of those
-- (an elixir: its name says it)
function W.Short(id, cat)
    local kind = GIVES[cat]
    local first, heals, restores, list, at = nil, nil, nil, nil, nil
    if kind then first, heals, restores, list, at = useOf(id) end
    if not first then return nil end
    local numbers, parts = numbersOf(first), {}
    local function add(color, word, amount)
        parts[#parts + 1] = color .. (amount and amount .. " " or "") .. small(word) .. "|r"
    end
    if heals then add(HEAL_COLOR, HEALTH or "health", amountBefore(first, numbers, heals)) end
    if restores then add(MANA_COLOR, MANA or "mana", amountBefore(first, numbers, restores)) end
    if #parts == 0 then
        -- Neither word said: its kind's, the highest number (not its seconds)
        local best, most
        for _, n in ipairs(numbers) do
            local value = tonumber((n.text:gsub("%D", "")))
            if value and (not most or value > most) then best, most = n.text, value end
        end
        if not best then return nil end
        add(kind == "mana" and MANA_COLOR or HEAL_COLOR, kind == "mana" and MANA or HEALTH or kind, best)
    end
    local fed = names().wellFed
    for i = at + 1, fed and #list or 0 do
        if list[i]:lower():find(fed:lower(), 1, true) then
            parts[#parts + 1] = fed
            break
        end
    end
    return table.concat(parts, "\n")
end

-- Under an icon: its name, and what it gives back
function W.Caption(e)
    local short = e.kind == "item" and W.shorts and W.shorts[e.id]
    if e.kind == "item" and not short then
        local ok, text = pcall(W.Short, e.id, e.cat)
        short = ok and text or nil
        -- (nothing: perhaps its text isn't there yet)
        if short and W.shorts then W.shorts[e.id] = short end
    end
    return W.EntryName(e), short or nil
end

-- Forever's camping items (Camp Chair, Mana Well, Loom...), placed near a
-- campfire: in the game's data, all of them consumables of the "other" kind
-- between these two IDs. The Mana Well, the Fermenter and the Alchemy
-- Laboratory say "mana" in their text: taken for mana potions (reported).
-- They go to the usable items' wheel
local CAMP_FIRST, CAMP_LAST = 279938, 279990

-- Every food and drink of the game, read from its own data (build
-- 1.60.1.71542, wago.tools: ItemEffect, SpellEffect, SkillLineAbility): what
-- is eaten or drunk seated (auras 84 and 85), the "Nutritious" ones, all
-- that Cooking makes (feasts too, set down with X). Their kind, before the
-- item's data has loaded and whatever its text says. Asked: rations, juices
-- and spring water went to the mana potions (the healing tab), raw sagefish
-- and the feasts nowhere. Any other item: by its data, as before
local MEALS = {}
for kind, list in pairs({
    food = {
        117, 414, 422, 761, 961, 1113, 1114, 1119, 1321, 1326, 1487, 1707,
        2070, 2287, 2679, 3448, 3770, 3771, 3927, 4418, 4536, 4537, 4538, 4539,
        4540, 4541, 4542, 4544, 4599, 4601, 4602, 4603, 4604, 4605, 4606, 4607,
        4608, 4656, 5057, 5066, 5349, 5473, 5478, 5845, 6289, 6291, 6299, 6303,
        6308, 6317, 6361, 6362, 6458, 6657, 6807, 7097, 7228, 7676, 8075, 8076,
        8365, 8543, 8683, 8932, 8948, 8950, 8952, 8953, 8959, 9681, 11109, 11415,
        11444, 11950, 12217, 12238, 12763, 13546, 13724, 13754, 13755, 13756, 13758, 13759,
        13760, 13810, 13888, 13889, 13893, 16166, 16167, 16168, 16169, 16170, 16171, 17119,
        17344, 17406, 17407, 17408, 18255, 18632, 18633, 18635, 19060, 19061, 19062, 19063,
        19223, 19224, 19225, 19301, 19304, 19305, 19306, 19696, 19994, 19995, 19996, 20031,
        20062, 20063, 20064, 20222, 20223, 20224, 20225, 20226, 20227, 20388, 20389, 20390,
        21030, 21031, 21033, 21071, 21153, 21215, 21235, 21236, 21238, 21240, 21537, 21552,
        22324, 22895, 23160, 23172, 23175, 23176, 221444, 232436, 232438, 238504, 238505, 238506,
        240945, 248613, 249791, 249792, 249793, 249794, 249795, 249796, 249804, 251525, 251917, 252022,
        252023, 252026, 252028, 252029, 252030, 252032, 260623, 260624, 260625, 260627, 260628, 262433,
        267474, 272053, 272054, 272055, 275893, 278117, 278118, 278119, 278120, 278121, 278122, 278265,
        278569, 282018, 287963,
    },
    drink = {
        159, 1179, 1205, 1267, 1268, 1401, 1645, 1708, 2071, 2136, 2288, 3772,
        3773, 4696, 4791, 5350, 8077, 8078, 8079, 8766, 9451, 13813, 17404, 17405,
        18300, 19299, 19300, 19318, 19997, 21241, 23161, 227813, 231778, 247828, 249812, 249813,
        249814, 249815, 249816, 252027, 252031, 273137, 285359, 286541, 287964,
    },
    buffFood = {
        724, 733, 787, 1017, 1082, 2680, 2681, 2682, 2683, 2684, 2685, 2687,
        2888, 3220, 3662, 3663, 3664, 3665, 3666, 3726, 3727, 3728, 3729, 4457,
        4592, 4593, 4594, 5095, 5472, 5474, 5476, 5477, 5479, 5480, 5525, 5526,
        5527, 6038, 6290, 6316, 6887, 6888, 6890, 7806, 7807, 7808, 8364, 8957,
        10841, 11584, 12209, 12210, 12211, 12212, 12213, 12214, 12215, 12216, 12218, 12224,
        13851, 13927, 13928, 13929, 13930, 13931, 13932, 13933, 13934, 13935, 16766, 16971,
        17197, 17198, 17199, 17222, 18045, 18254, 20074, 20452, 20516, 21023, 21072, 21217,
        21254, 206177, 238637, 238638, 238639, 238641, 238642, 246916, 249865, 249866, 249867, 249868,
        249869, 249870, 249871, 249872, 249873, 249874, 249875, 249876, 250065, 250066, 250067, 250068,
        250069, 250070, 250071, 250072, 250073, 250074, 250075, 250076, 250077, 250078, 250079, 250080,
        250081, 252683, 263509, 263512, 267341, 268912, 268913, 274971, 274976, 277313, 279957, 286152,
        287973, 287974,
    },
}) do
    for _, id in ipairs(list) do MEALS[id] = kind end
end
W.MEALS = MEALS

-- The kind of an item, or nil (not for the wheel)
function W.Category(id)
    if MEALS[id] then return MEALS[id] end
    if type(id) == "number" and id >= CAMP_FIRST and id <= CAMP_LAST then return nil end
    if HEALTHSTONES[id] then return "healthstone" end
    if MANA_GEMS[id] then return "manaGem" end
    local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(id)
    local spell = C_Item.GetItemSpell and C_Item.GetItemSpell(id)
    local n = names()
    -- Bandages: by their First Aid spell, whatever class the client gives them
    if (spell and spell == n.firstAid) or (classID == 0 and subClassID == 7) then return "bandage" end
    -- Raw fish and the like: trade goods the game lets you eat or drink
    if classID ~= 0 and spell and (spell == n.food or spell == n.drink) then
        return spell == n.drink and "drink" or "food"
    end
    if classID ~= 0 then return nil end
    if not spell then return nil end
    if subClassID == 4 then return "scroll" end
    if subClassID == 2 or subClassID == 3 then return "elixir" end
    if subClassID == 5 or spell == n.food or spell == n.drink then
        if spell == n.drink then return "drink" end
        local text = tooltipText(id)
        if n.wellFed and text:find(n.wellFed:lower(), 1, true) then return "buffFood" end
        return "food"
    end
    local text = tooltipText(id)
    if text:find((MANA or "mana"):lower(), 1, true) then return "manaPotion" end
    if text:find((HEALTH or "health"):lower(), 1, true) then return "healthPotion" end
    if subClassID == 1 or subClassID == 13 then return "elixir" end
end

-- Why an item of the bags is not in the wheel (for /ec wheel), or nil
function W.Reason(id)
    local cat = W.Category(id)
    if not cat then
        local _, _, _, _, _, classID, subClassID = C_Item.GetItemInfoInstant(id)
        local spell = C_Item.GetItemSpell and C_Item.GetItemSpell(id)
        return format("- (class %s/%s, use: %s)", tostring(classID), tostring(subClassID), tostring(spell))
    end
    if not settings().categories[cat] then return cat .. ": " .. L.WHEEL_DIAG_OFF end
    local get = C_Item.GetItemInfo or GetItemInfo
    local _, _, _, _, minLevel = get(id)
    if minLevel and minLevel > (UnitLevel("player") or 0) then return cat .. ": " .. format(L.WHEEL_DIAG_LEVEL, minLevel) end
    return nil, cat
end

---------------------------------------------------------------------------
-- The usable items' wheel (asked, "u"): every item of the bags that can be
-- used, the consumables aside (their own wheel): a sleeping bag, a battle
-- standard, a quest item to use somewhere, a quest's first page... Items
-- one wears (using them from the bags would put them on) left out. Quest
-- items first, then by name; one of each. The player hides some (Wheels >
-- Usable items; the hearthstone by default)
---------------------------------------------------------------------------
local QUEST_CLASS = Enum and Enum.ItemClass and Enum.ItemClass.Questitem or 12

local function questInfo(bag, slot)
    local get = C_Container and C_Container.GetContainerItemQuestInfo
    local ok, info = pcall(function() return get and get(bag, slot) end)
    return ok and type(info) == "table" and info or nil
end

-- An item of the bags this wheel takes, and whether it is a quest's
function W.UsableItem(id, bag, slot)
    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(id)
    local equip = C_Item.IsEquippableItem or IsEquippableItem
    if equip and equip(id) then return false end
    local info = bag and questInfo(bag, slot)
    local quest = classID == QUEST_CLASS or (info and (info.isQuestItem or info.questID ~= nil)) or false
    local spell = C_Item.GetItemSpell and C_Item.GetItemSpell(id)
    -- A quest's first page: used, it opens the quest
    local starter = info and info.questID ~= nil and not info.isActive
    if not (spell or starter) then return false end
    if W.Category(id) then return false end
    return true, quest and true or false
end

local function itemName(id)
    local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
    if not name then
        local get = C_Item.GetItemInfo or GetItemInfo
        name = get and get(id)
    end
    return name
end

-- Every one in the bags, hidden ones too ({ id, quest, name, hidden })
function W:UsableCandidates()
    local hidden = settings().usableHidden or {}
    local list, seen = {}, {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id and not seen[id] then
                seen[id] = true
                local ok, usable, quest = pcall(W.UsableItem, id, bag, slot)
                if ok and usable then
                    list[#list + 1] = { id = id, quest = quest, name = itemName(id), hidden = hidden[id] == true }
                end
            end
        end
    end
    -- (names compared without case or accents: É with the E)
    local key = CK.Normalize or string.lower
    for _, c in ipairs(list) do c.key = key(c.name or "") end
    table.sort(list, function(a, b)
        if a.quest ~= b.quest then return a.quest end
        if a.key ~= b.key then return a.key < b.key end
        return a.id < b.id
    end)
    return list
end

-- What the wheel shows: those not hidden, as entries
function W:ScanUsable()
    local items = {}
    for _, c in ipairs(self:UsableCandidates()) do
        if not c.hidden and #items < MAX then
            items[#items + 1] = { kind = "item", id = c.id, cat = c.quest and "quest" or "usable" }
        end
    end
    return items
end

-- Shown or hidden in it (out of combat: the wheel is filled again)
function W:SetUsableHidden(id, hide)
    local s = settings()
    s.usableHidden = s.usableHidden or {}
    -- (false, not nil: the hearthstone's default would come back)
    s.usableHidden[id] = hide and true or false
    self:Fill()
end

---------------------------------------------------------------------------
-- What one sets down (a sleeping bag, a campfire kit, a standard, a quest's
-- item, a spell such as Flare): used from a wheel, the game shows a circle
-- on the ground, and using it again puts it there. That meant opening the
-- wheel and picking it a second time (reported); placed at once where the
-- mouse cursor stood, it went anywhere ("out of range", reported). While the
-- circle is up, X uses it again: the circle aimed with the camera, then X.
-- B cancels it. Out of a fight only (no key can change in one): there, picked
-- again in the wheel, as before
---------------------------------------------------------------------------
local PLACE_KEY, CANCEL_KEY = "PAD3", "PAD2"
local place = {}

function W:PlaceArmed() return place.armed or false end

-- A key of the pad ours for the circle's time: the mapping leaves it alone
function W:PlaceHolds(combo)
    return place.armed and (combo == PLACE_KEY or combo == CANCEL_KEY) or false
end

-- Ours over the others' (the latest set wins): when armed, and after the
-- mapping set its own again
function W:KeepPlace()
    if not place.armed or InCombatLockdown() then return end
    SetOverrideBindingClick(place.owner, true, PLACE_KEY, place.button:GetName())
    SetOverrideBindingClick(place.owner, true, CANCEL_KEY, place.cancel:GetName())
end

-- The circle gone (put down, cancelled, refused): X and B are the game's again
function W:DisarmPlace()
    if not place.armed or InCombatLockdown() then return end
    place.armed = nil
    ClearOverrideBindings(place.owner)
    place.watch:Hide()
    place.hint:Hide()
end

local function placeFrames()
    if place.owner then return end
    place.owner = CK.NewFrame("Frame")
    -- X: what the slot did, once more
    local b = CK.NewFrame("Button", "ControllerKeyboardPlaceConfirm", UIParent, "SecureActionButtonTemplate")
    b:RegisterForClicks("AnyUp")
    b:SetAttribute("useOnKeyDown", false)
    b:Hide()
    place.button = b
    -- B: the game's own command
    local c = CK.NewFrame("Button", "ControllerKeyboardPlaceCancel", UIParent, "SecureActionButtonTemplate")
    c:RegisterForClicks("AnyUp")
    c:SetAttribute("useOnKeyDown", false)
    c:SetAttribute("type", "macro")
    c:SetAttribute("macrotext", "/stopspelltarget")
    c:Hide()
    place.cancel = c
    -- What X and B do, under the middle of the screen
    local hint = CK.NewFrame("Frame", nil, UIParent)
    hint:SetSize(300, 24)
    hint:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
    hint:SetFrameStrata("HIGH")
    hint.text = hint:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    hint.text:SetPoint("CENTER")
    hint:Hide()
    place.hint = hint
    -- Watched while armed: the circle gone, or a fight about to start
    local watch = CK.NewFrame("Frame")
    watch:Hide()
    watch:SetScript("OnUpdate", function()
        if not (SpellIsTargeting and SpellIsTargeting()) then W:DisarmPlace() end
    end)
    watch:RegisterEvent("PLAYER_REGEN_DISABLED")
    watch:SetScript("OnEvent", function() W:DisarmPlace() end)
    place.watch = watch
end

-- Just used from a wheel's slot `b`: armed if the game now shows a circle on
-- the ground (not a wait for an item or someone to use it on). A circle
-- already there before it: another spell's, left alone (unless ours: the
-- latest used then)
function W:ArmPlace(b)
    if InCombatLockdown() or (self.wasTargeting and not place.armed) then return end
    if not (SpellIsTargeting and SpellIsTargeting()) then return end
    if (SpellCanTargetItem and SpellCanTargetItem()) or (SpellCanTargetItemID and SpellCanTargetItemID())
        or (SpellCanTargetUnit and SpellCanTargetUnit("player")) then return end
    local kind = b:GetAttribute("type")
    if kind ~= "item" and kind ~= "spell" and kind ~= "macro" then return end
    placeFrames()
    local c = place.button
    for _, key in ipairs({ "type", "item", "spell", "macro", "macrotext", "unit" }) do
        c:SetAttribute(key, b:GetAttribute(key))
    end
    place.armed = true
    self:KeepPlace()
    place.hint.text:SetText(CK:GlyphMarkup("X", 18) .. " " .. L.WHEEL_PLACE .. "      "
        .. CK:GlyphMarkup("B", 18) .. " " .. (CANCEL or "Cancel"))
    place.hint:Show()
    place.watch:Show()
end

---------------------------------------------------------------------------
-- The sticks while the wheel is open, and just after
---------------------------------------------------------------------------
function W:TakeSticks(frame, on)
    if frame.EnableGamePadStick then pcall(frame.EnableGamePadStick, frame, on) end
end

-- The stick that aims the wheels (Wheels > Opening, asked): the left one by
-- default, the right one if chosen; a party spell's wheel always the right
-- one ("ck-pstick", its own)
function W.AimRight()
    return CK.db ~= nil and settings().aimStick == "right"
end

-- Letting the right stick go uses what it aims at (asked; Wheels >
-- Opening, off by default: a press confirming, nothing is used by accident),
-- as a party spell's wheel does: the consumables, usable items and the
-- player's own wheels, aimed with the right stick
function W.LetGo()
    return CK.db ~= nil and settings().stickRelease == true and W.AimRight()
end

-- Its name in the texts ("left stick"...)
function W.StickWords()
    return W.AimRight() and L.WHEEL_STICK_RIGHT or L.WHEEL_STICK_LEFT
end

-- The stick that aims the open wheel: the one chosen, the right one for a
-- party spell's
local function aimStick(wheel)
    if not wheel then return 1 end
    return wheel:GetAttribute(isSmall(wheel:GetAttribute("wheel")) and "ck-pstick" or "ck-stick") or 1
end

-- How far the stick that aims the wheel is pushed now (0 to 1)
local function aimLength()
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[aimStick(W.frame)]
    return stick and stick.len or 0
end

-- After the wheel closes with its stick still pushed, the sticks are kept a
-- moment, so the character doesn't walk off (or stand up from eating): until
-- that stick is let go, at most HOLD_MAX. Players lost the character and the
-- camera for seconds when they kept pushing (to walk on) or another stick or
-- axis of their pad never read as let go: only the aiming stick counts now,
-- and only for a moment.
local HOLD_MAX = 0.4

function W:BuildHold()
    local hold = CK.NewFrame("Frame", nil, UIParent)
    hold:SetAllPoints(UIParent)
    hold:Hide()
    hold.elapsed = 0
    hold:SetScript("OnGamePadStick", function() end)
    hold:SetScript("OnShow", function(self)
        self.elapsed = 0
        W:TakeSticks(self, true)
    end)
    hold:SetScript("OnHide", function(self) W:TakeSticks(self, false) end)
    hold:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = self.elapsed + elapsed
        if self.elapsed > HOLD_MAX or aimLength() < 0.2 then self:Hide() end
    end)
    self.hold = hold
end

function W:HoldSticks()
    if aimLength() >= 0.2 then self.hold:Show() end
end

-- What happened on the last openings and presses, for /ec wheel
local log = {}
function W:Log(what)
    local view, wheel = self.view, self.frame
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[aimStick(wheel)]
    local taken = view and view.IsGamePadStickEnabled and view:IsGamePadStickEnabled()
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    local ok, keys = pcall(get, "GamePadStickAxisButtons")
    log[#log + 1] = format("%s (%.2f): %s, combat %s, sticks taken %s, stick %.2f, A = %s, aimed %s, stick keys %s",
        date("%H:%M:%S"), GetTime(), what, tostring(InCombatLockdown()), tostring(taken), stick and stick.len or 0,
        tostring(GetBindingAction("PAD1", true)), tostring(self.aimed), ok and tostring(keys) or "?")
    while #log > 16 do table.remove(log, 1) end
end

-- /ec wheel: what is in it, what is not and why
function W:Diagnose()
    local wheel = self.frame
    CK:Print(L.WHEEL_DIAG, wheel and wheel:GetAttribute("ck-c-total") or 0, wheel and wheel:GetAttribute("ck-c-pages") or 0,
        tostring(settings().enabled), tostring(InCombatLockdown()), tostring(self.pending or false))
    local hiddenCount = 0
    for _, c in ipairs(self:UsableCandidates()) do if c.hidden then hiddenCount = hiddenCount + 1 end end
    CK:Print(L.USABLE_DIAG, wheel and wheel:GetAttribute("ck-u-total") or 0, hiddenCount)
    -- The tabbed wheel's tabs that hold something, in order
    local tabs = {}
    for _, wid in ipairs(self.tabs or {}) do
        tabs[#tabs + 1] = format("%s (%d)", CK.WheelTabs:WheelName(wid), wheel and wheel:GetAttribute("ck-" .. wid .. "-total") or 0)
    end
    CK:Print(L.TABS_DIAG, #tabs > 0 and table.concat(tabs, ", ") or "-")
    local seen = {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id and not seen[id] then
                seen[id] = true
                local why, cat = W.Reason(id)
                local name = C_Item.GetItemNameByID(id) or ("item:" .. id)
                if cat then
                    DEFAULT_CHAT_FRAME:AddMessage(format("  |cff40ff40+|r %s: %s", name, L["WHEEL_CAT_" .. cat:upper()]))
                elseif not why:find("^%- %(class 7") and not why:find("^%- %(class [1-9]%d*/") then
                    DEFAULT_CHAT_FRAME:AddMessage(format("  |cff9d9a8c-|r %s %s", name, why))
                end
            end
        end
    end
    for _, line in ipairs(log) do DEFAULT_CHAT_FRAME:AddMessage("  |cff9d9a8c" .. line .. "|r") end
end

-- A bandage's worth: how much it heals, the highest number of its tooltip
-- ("Heals 400 damage over 8 sec."; the First Aid it asks for is lower).
-- Classic's data gives every bandage item level 1 and no level: by those, a
-- Wool Bandage passed for the best and the Silk one was left out
-- (reported). One the character can't use yet (its First Aid too low: the
-- game's line in red) after the others
local function bandageWorth(id)
    if not (C_TooltipInfo and C_TooltipInfo.GetItemByID) then return 0 end
    local ok, data = pcall(C_TooltipInfo.GetItemByID, id)
    local best, red = 0, false
    for _, line in ipairs(ok and type(data) == "table" and type(data.lines) == "table" and data.lines or {}) do
        local text = line.leftText
        if type(text) == "string" and not secret(text) then
            -- (thousands apart: "2,000", "2 000")
            text = text:gsub("(%d)\194\160(%d%d%d)", "%1%2"):gsub("(%d)\226\128\175(%d%d%d)", "%1%2")
                :gsub("(%d)[,%. ](%d%d%d)", "%1%2")
            for n in text:gmatch("%d+") do best = math.max(best, tonumber(n)) end
            local c = line.leftColor
            if type(c) == "table" and type(c.r) == "number" and type(c.g) == "number" and type(c.b) == "number"
                and not secret(c.r) and c.r > 0.9 and c.g < 0.3 and c.b < 0.3 then
                red = true
            end
        end
    end
    return red and best - 1000000 or best
end

-- The best first: required level, then item level; bandages by how much
-- they heal. Nil for an item above the player's level (the game won't let
-- it be used)
local function rank(id, cat)
    local get = C_Item.GetItemInfo or GetItemInfo
    local _, _, _, itemLevel, minLevel = get(id)
    if minLevel and minLevel > (UnitLevel("player") or 0) then return nil end
    if cat == "bandage" then return bandageWorth(id) end
    return (minLevel or 0) * 1000 + (itemLevel or 0)
end

-- The consumables of the bags, by kind (the ones ticked), the best first
function W:Collect()
    local s = settings()
    local byKind, seen = {}, {}
    for bag = 0, NUM_BAG_SLOTS or 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id and not seen[id] then
                seen[id] = true
                local cat = W.Category(id)
                local value = cat and s.categories[cat] and rank(id, cat)
                if value then
                    byKind[cat] = byKind[cat] or {}
                    table.insert(byKind[cat], { id = id, cat = cat, rank = value })
                end
            end
        end
    end
    for _, list in pairs(byKind) do
        table.sort(list, function(a, b) return a.rank > b.rank end)
    end
    return byKind
end

-- { id, cat }: the best of each kind, then the other variants (an option),
-- at most MAX, each next to its kind. `takes`: which kinds (a tab's; all)
function W:Scan(byKind, takes)
    byKind = byKind or self:Collect()
    local items = {}
    local function kinds(fn)
        for _, cat in ipairs(W.CATEGORIES) do
            if byKind[cat] and (not takes or takes(cat)) then fn(byKind[cat]) end
        end
    end
    kinds(function(list)
        if #items < MAX then items[#items + 1] = list[1] end
    end)
    if settings().variants then
        kinds(function(list)
            for i = 2, #list do
                if #items < MAX then items[#items + 1] = list[i] end
            end
        end)
    end
    table.sort(items, function(a, b)
        if a.cat ~= b.cat then return CATEGORY_INDEX[a.cat] < CATEGORY_INDEX[b.cat] end
        return a.rank > b.rank
    end)
    return items
end

---------------------------------------------------------------------------
-- The secure part. The wheel frame owns the keys it takes while open (A,
-- B, LB / RB, with every modifier a trigger may add); its snippets read the
-- left stick from the game's gamepad state when A is pressed. Each slot
-- direction is a unit vector ("ck-x3", "ck-y3"): the aimed slot is the
-- closest one. Nothing is remembered: the stick back in the middle aims at
-- nothing.
---------------------------------------------------------------------------
local PREFIXES = ",SHIFT-,CTRL-,ALT-,CTRL-SHIFT-,ALT-SHIFT-,ALT-CTRL-,ALT-CTRL-SHIFT-,"

-- A page of the open wheel into the 8 slots' buttons, from the wheel's
-- attributes: "ck-c-2-5" is the consumables wheel ("c"; the player's: "1"
-- to "8"), page 2, slot 5; "-t" its kind (item, spell, macro), "-u" its unit
-- "-n": how many the page holds; the slots' buttons go around the wheel in
-- as many sections ("ck-x5-2": slot 2 of 5's direction). A party spell's
-- wheel: each member's own place ("ck-pdx-2"), nearer the middle; a member
-- who isn't there gets no button. A big wheel's slot: the place and size the
-- look gave it ("-x", "-y", "-w", "-h").
-- A phrase ("say") goes to the raid, the party, or is said: chosen now, at
-- each opening and each tab; a command ("cmd") as it is
local APPLY_PAGE = [[
    local wid = owner:GetAttribute("wheel") or "c"
    local group = PlayerInGroup()
    local channel = group == "raid" and "ra" or (group and "p" or "s")
    owner:SetAttribute("ck-channel", channel)
    channel = "/" .. channel .. " "
    local party = strsub(wid, 1, 1) == "p"
    local small = party or strsub(wid, 1, 1) == "m" or strsub(wid, 1, 1) == "d"
    local key = "ck-" .. wid .. "-" .. (owner:GetAttribute("page") or 1) .. "-"
    local n = owner:GetAttribute(key .. "n") or 0
    local radius = owner:GetAttribute(small and "ck-pradius" or "ck-radius")
    for i = 1, 8 do
        local b = owner:GetFrameRef("slot" .. i)
        local kind, value = owner:GetAttribute(key .. i .. "-t"), owner:GetAttribute(key .. i)
        local unit = owner:GetAttribute(key .. i .. "-u")
        local text = (kind == "cmd" and value) or (kind == "say" and channel .. value) or nil
        b:SetAttribute("type", text and "macro" or kind)
        b:SetAttribute("item", kind == "item" and value or nil)
        b:SetAttribute("spell", kind == "spell" and value or nil)
        b:SetAttribute("macro", kind == "macro" and value or nil)
        b:SetAttribute("macrotext", text)
        b:SetAttribute("unit", unit)
        if kind and i <= n and (not party or UnitExists(unit)) then
            local x, y = owner:GetAttribute(key .. i .. "-x"), owner:GetAttribute(key .. i .. "-y")
            if small or not (x and y) then
                x = radius * owner:GetAttribute(party and ("ck-pdx-" .. i) or ("ck-x" .. n .. "-" .. i))
                y = radius * owner:GetAttribute(party and ("ck-pdy-" .. i) or ("ck-y" .. n .. "-" .. i))
            end
            b:SetWidth(not small and owner:GetAttribute(key .. i .. "-w") or owner:GetAttribute("ck-button"))
            b:SetHeight(not small and owner:GetAttribute(key .. i .. "-h") or owner:GetAttribute("ck-button"))
            b:ClearAllPoints()
            b:SetPoint("CENTER", owner, "CENTER", x, y)
            b:Show()
        else
            b:Hide()
        end
    end
]]

-- `slot`: the slot the left stick points at now (past half its course), else
-- 0. A party spell's wheel: the right stick, the nearest member there
local AIMED = [[
    local slot = 0
    local state = GetGamePadState()
    local aimWid = owner:GetAttribute("wheel") or "c"
    local aimParty = strsub(aimWid, 1, 1) == "p"
    local aimSmall = aimParty or strsub(aimWid, 1, 1) == "m"
    local stick = state and state.sticks
        and state.sticks[owner:GetAttribute(aimSmall and "ck-pstick" or "ck-stick") or 1]
    local n = owner:GetAttribute("ck-" .. aimWid .. "-" .. (owner:GetAttribute("page") or 1) .. "-n") or 0
    -- A D-pad wheel: no stick aims it
    if strsub(aimWid, 1, 1) == "d" then n = 0 end
    if n > 0 and stick and stick.len and stick.len > ]] .. AIM .. [[ then
        local bestDot = -2
        for i = 1, n do
            if not aimParty then
                local dot = stick.x * owner:GetAttribute("ck-x" .. n .. "-" .. i) + stick.y * owner:GetAttribute("ck-y" .. n .. "-" .. i)
                if dot > bestDot then slot, bestDot = i, dot end
            elseif owner:GetFrameRef("slot" .. i):IsShown() then
                local dot = stick.x * owner:GetAttribute("ck-pdx-" .. i) + stick.y * owner:GetAttribute("ck-pdy-" .. i)
                if dot > bestDot then slot, bestDot = i, dot end
            end
        end
    end
    -- An empty slot (after a page's last item, or left empty in a wheel of
    -- the player's): nothing
    if slot > 0 and not owner:GetFrameRef("slot" .. slot):IsShown() then slot = 0 end
]]

-- LB / RB ("LB", "RB"): the previous or next page; in the tabbed wheel, the
-- previous or next wheel of its tabs (each one's neighbours: "ck-next-h",
-- "ck-prev-h"), from its first page. The D-pad left and right there ("PREV",
-- "NEXT"): the pages. On the press: the release of the key that opened the
-- wheel turns nothing.
-- What the stick aims at is another slot then: noted again, for the stick
-- let go to use (else it used the slot aimed at before)
local PAGE = [[
    if not down then return false end
    local from = owner:GetAttribute("wheel") or "c"
    local back = button == "LB" or button == "PREV"
    if owner:GetAttribute("ck-tabbed") and (button == "LB" or button == "RB") then
        local to = owner:GetAttribute((back and "ck-prev-" or "ck-next-") .. from)
        if not to or to == from then return false end
        owner:SetAttribute("wheel", to)
        owner:SetAttribute("page", 1)
    else
        local pages = owner:GetAttribute("ck-" .. from .. "-pages") or 1
        if pages < 2 then return false end
        owner:SetAttribute("page", ((owner:GetAttribute("page") or 1) - 1 + (back and -1 or 1)) % pages + 1)
    end
    ]] .. APPLY_PAGE .. AIMED .. [[
    owner:SetAttribute("ck-aim", slot)
    owner:SetAttribute("ck-aimlen", 0)
    return false
]]

-- Opening: shown, the sticks taken from the camera and the character (like
-- the game's own wheels), the keys it uses taken while it is open
local SHOW = [[
    owner:SetAttribute("page", 1)
    -- (in another wheel's place: its keys given back first, the D-pad's)
    owner:ClearBindings()
    -- Which opening this is: a press noted with it is this wheel's own
    owner:SetAttribute("ck-serial", (owner:GetAttribute("ck-serial") or 0) + 1)
    ]] .. APPLY_PAGE .. [[
    owner:Show()
    for prefix in gmatch(owner:GetAttribute("ck-prefixes"), "([^,]*),") do
        owner:SetBindingClick(true, prefix .. "PAD1", "ControllerKeyboardWheelUse")
        owner:SetBindingClick(true, prefix .. "PAD2", "ControllerKeyboardWheelClose")
        owner:SetBindingClick(true, prefix .. "PADLSHOULDER", "ControllerKeyboardWheelPage", "LB")
        owner:SetBindingClick(true, prefix .. "PADRSHOULDER", "ControllerKeyboardWheelPage", "RB")
    end
    owner:SetBindingClick(true, "ESCAPE", "ControllerKeyboardWheelClose")
    -- A party spell's wheel or a mini wheel, or another one let go to use
    -- (option): the right stick's direction keys, to see it let go
    local first = strsub(owner:GetAttribute("wheel") or "c", 1, 1)
    -- A D-pad wheel: the D-pad, a direction's press then its release
    owner:SetAttribute("ck-dpress", nil)
    if first == "d" then
        for prefix in gmatch(owner:GetAttribute("ck-prefixes"), "([^,]*),") do
            for dir in gmatch("UP,RIGHT,DOWN,LEFT,", "([^,]+),") do
                owner:SetBindingClick(true, prefix .. owner:GetAttribute("ck-dkey-" .. dir), "ControllerKeyboardWheelDpad", dir)
            end
        end
    end
    -- The tabbed wheel: LB / RB go through its wheels, the D-pad's left and
    -- right through a wheel's pages (kept on a wheel of one page too: a
    -- press there would cast what the bar has on it)
    if owner:GetAttribute("ck-tabbed") then
        for prefix in gmatch(owner:GetAttribute("ck-prefixes"), "([^,]*),") do
            owner:SetBindingClick(true, prefix .. "PADDLEFT", "ControllerKeyboardWheelPage", "PREV")
            owner:SetBindingClick(true, prefix .. "PADDRIGHT", "ControllerKeyboardWheelPage", "NEXT")
        end
    end
    if first == "p" or first == "m" or (owner:GetAttribute("ck-letgo") and first ~= "d") then
        owner:SetAttribute("ck-aim", 0)
        owner:SetAttribute("ck-aimlen", 0)
        for key in gmatch(owner:GetAttribute("ck-pstickkeys"), "([^,]+),") do
            owner:SetAttribute("ck-held-" .. key, 0)
            owner:SetAttribute("ck-seen-" .. key, nil)
            for prefix in gmatch(owner:GetAttribute("ck-prefixes"), "([^,]*),") do
                owner:SetBindingClick(true, prefix .. key, "ControllerKeyboardWheelLetGo", key)
            end
        end
    end
]]

local HIDE = [[
    owner:Hide()
    owner:ClearBindings()
]]

-- A wheel's key (its "ck-wheel"): opens or closes it, on its press (a key
-- bound to it sends a press and a release; a router sends one click on the
-- press, no "down", and its release as a "ckup" click). Another wheel open:
-- this one takes its place. The release: with the hold option (Wheels >
-- Opening), what the stick aims at is used (its slot's button clicked, which
-- closes the wheel), the stick in the middle closes it; else let pass.
-- A party spell's wheel always: the stick in the middle leaves it open (a
-- short press: aim, then A).
--
-- A party spell's wheel opens on its button (its key's "ck-ax", "ck-ay": the
-- button's centre on the screen, else where the wheels go), the wheel frame
-- made small (never pushed back by the screen's edges); the next other wheel
-- puts it back where the wheels go ("ck-home-*", set by Place).
--
-- The tabbed wheel's key ("t"): always on Healing, or what stands in for it
-- ("ck-tab1"; none: opens nothing), so the same moves give the same thing;
-- open, it is that of whatever wheel its tabs show. The other big wheels'
-- keys open it too (option), each on its own tab ("ck-tabof-c": W:FillTabs);
-- "ck-tabkey" is the key that opened it.
local TOGGLE = [[
    local wid = self:GetAttribute("ck-wheel") or "c"
    local tabKey = wid
    local tab = owner:GetAttribute(wid == "t" and "ck-tab1" or ("ck-tabof-" .. wid))
    local tabs = (wid == "t" or tab) and true or false
    if tabs then wid = tab or "t" end
    local shown = owner:IsShown()
    -- Its own wheel is the one open (the same wheel may be a tab)
    local mine = (owner:GetAttribute("ck-tabbed") or false) == tabs
    if mine and tabs then
        mine = owner:GetAttribute("ck-tabkey") == tabKey
    elseif mine then
        mine = owner:GetAttribute("wheel") == wid
    end
    -- (a party spell's wheel, a mini wheel, a D-pad wheel: the same small
    -- wheel, on its button)
    local dpad = strsub(wid, 1, 1) == "d"
    local party = strsub(wid, 1, 1) == "p" or strsub(wid, 1, 1) == "m" or dpad
    local release = (button and strsub(button, 1, 4) == "ckup") or (not down and self:GetAttribute("ck-down"))
    self:SetAttribute("ck-down", down and true or false)
    if release then
        if mine then owner:SetAttribute("ck-open-held", nil) end
        -- A D-pad wheel: its key let go leaves it open (the D-pad chooses)
        if dpad then return false end
        if not ((party or owner:GetAttribute("ck-hold")) and shown and mine) then
            return false
        end
        ]] .. AIMED .. [[
        if slot < 1 then
            if not party then
                ]] .. HIDE .. [[
            end
            return false
        end
        -- Clicked on this release
        self:SetAttribute("useOnKeyDown", false)
        return "s" .. slot
    end
    -- (the tabbed wheel another key opened, on this one's tab: closed too)
    if shown and (mine or (tabs and owner:GetAttribute("ck-tabbed") and owner:GetAttribute("wheel") == wid)) then
        ]] .. HIDE .. [[
    elseif (owner:GetAttribute("ck-" .. wid .. "-total") or 0) > 0 then
        local homeP = owner:GetAttribute("ck-home-p") or "CENTER"
        if party then
            local ax, ay = self:GetAttribute("ck-ax"), self:GetAttribute("ck-ay")
            owner:SetWidth(2)
            owner:SetHeight(2)
            owner:ClearAllPoints()
            if ax and ay then
                owner:SetPoint("CENTER", "$parent", "BOTTOMLEFT", ax, ay)
            else
                owner:SetPoint(homeP, "$parent", homeP, owner:GetAttribute("ck-home-x") or 0, owner:GetAttribute("ck-home-y") or 0)
            end
            owner:SetAttribute("ck-moved", true)
            owner:SetAttribute("ck-opener", self:GetName())
        elseif owner:GetAttribute("ck-moved") then
            owner:SetWidth(owner:GetAttribute("ck-home-w"))
            owner:SetHeight(owner:GetAttribute("ck-home-h"))
            owner:ClearAllPoints()
            owner:SetPoint(homeP, "$parent", homeP, owner:GetAttribute("ck-home-x") or 0, owner:GetAttribute("ck-home-y") or 0)
            owner:SetAttribute("ck-moved", nil)
        end
        owner:SetAttribute("wheel", wid)
        owner:SetAttribute("ck-tabbed", tabs and true or nil)
        owner:SetAttribute("ck-tabkey", tabs and tabKey or nil)
        -- Its key held (a party spell's wheel, or any with the hold option):
        -- if it is A, B, LB, RB or, for the tabbed wheel, the D-pad's left or
        -- right, the wheel's own keys while open, its release goes to them
        -- (OPENER_UP); a D-pad wheel's release uses nothing
        owner:SetAttribute("ck-open-held", (party or owner:GetAttribute("ck-hold")) and not dpad and self:GetAttribute("ck-own") or nil)
        ]] .. SHOW .. [[
    end
    return false
]]

-- A: the item the left stick points at; the stick in the middle: nothing
local USE = [[
    if not down then return false end
    ]] .. AIMED .. [[
    if slot < 1 then return false end
    return "s" .. slot, true
]]

-- A party spell's wheel: the right stick's direction keys (their name comes
-- as the click's button), like the game's flyouts: a flick toward a member
-- and its release (no direction held any more) casts on them. Secure code
-- only sees the stick when the game sends one of those keys, at the edge of
-- their threshold, near the middle: read there, a flick up right gave UP
-- alone, as near to the member up left as to the one up right, and the
-- spell went to the wrong one or nowhere (reported: never on member 3 but
-- with A, which reads the stick held out). So each flick keeps its
-- strongest reading of the stick (any reading out of the middle at all
-- gives a direction), and, if the stick never read out, the directions it
-- went through, but only if they point at one member clearly.
--
-- The other wheels let go to use (option, "ck-letgo"): the same, aimed at
-- the page's slots (their sections) with the stick that aims them.
local LET_GO = [[
    local wid = owner:GetAttribute("wheel") or "c"
    local party = strsub(wid, 1, 1) == "p"
    local small = party or strsub(wid, 1, 1) == "m"
    local stickAt = owner:GetAttribute(small and "ck-pstick" or "ck-stick") or 2
    -- For /ec wheel: each key as it comes, and the stick read then
    local seen = GetGamePadState()
    local seenStick = seen and seen.sticks and seen.sticks[stickAt]
    owner:SetAttribute("ck-event", format("%s %s %.2f", tostring(button), down and "down" or "up", seenStick and seenStick.len or 0))
    if not (owner:IsShown() and (small or owner:GetAttribute("ck-letgo")) and owner:GetAttribute("ck-held-" .. button)) then
        return false
    end
    -- The slots aimed at: the members (5 places), or the page's sections
    local n = party and 5 or (owner:GetAttribute("ck-" .. wid .. "-" .. (owner:GetAttribute("page") or 1) .. "-n") or 0)
    local keys = owner:GetAttribute("ck-pstickkeys")
    local held = false
    for key in gmatch(keys, "([^,]+),") do
        if key ~= button and owner:GetAttribute("ck-held-" .. key) == 1 then held = true end
    end
    if down then
        -- A new flick: what it aims at starts afresh
        if not held and owner:GetAttribute("ck-held-" .. button) ~= 1 then
            owner:SetAttribute("ck-aim", 0)
            owner:SetAttribute("ck-aimlen", 0)
            for key in gmatch(keys, "([^,]+),") do owner:SetAttribute("ck-seen-" .. key, nil) end
        end
        owner:SetAttribute("ck-held-" .. button, 1)
        owner:SetAttribute("ck-seen-" .. button, 1)
        owner:SetAttribute("ck-last", button)
    else
        owner:SetAttribute("ck-held-" .. button, 0)
    end
    local state = GetGamePadState()
    local stick = state and state.sticks and state.sticks[stickAt]
    local len = stick and stick.len or 0
    local strongest = owner:GetAttribute("ck-aimlen") or 0
    -- Let go: no direction held any more, or the last one pressed released
    -- (the game sends only its release: seen in game (/ec wheel), up right
    -- pressed UP then RIGHT, RIGHT came back, UP's release never came, nothing
    -- was cast), or one released with the stick not out at the rim (else it
    -- rolls round it to another member)
    local letGo = not down and (not held or owner:GetAttribute("ck-last") == button or len < 0.9)
    -- Two directions to try, each giving the nearest member there: first the
    -- stick now, the flick's strongest reading winning (a later one about as
    -- strong too: rolling round the rim); then, let go with nothing aimed,
    -- the directions the flick went through, when one member is clearly the
    -- nearest. (Written out twice over: the game refuses its keyword here.)
    for pass = 1, 2 do
        local x, y, clear
        if pass == 1 then
            if len > 0.05 and len >= strongest * 0.8 then x, y = stick.x, stick.y end
        elseif letGo and (owner:GetAttribute("ck-aim") or 0) < 1 then
            x, y, clear = 0, 0, true
            for key in gmatch(keys, "([^,]+),") do
                if owner:GetAttribute("ck-seen-" .. key) then
                    x = x + owner:GetAttribute("ck-kx-" .. key)
                    y = y + owner:GetAttribute("ck-ky-" .. key)
                end
            end
            if x == 0 and y == 0 then x = nil end
        end
        if x then
            local best, bestDot, second = nil, -100, -100
            for i = 1, n do
                if owner:GetFrameRef("slot" .. i):IsShown() then
                    local dx = owner:GetAttribute(party and ("ck-pdx-" .. i) or ("ck-x" .. n .. "-" .. i))
                    local dy = owner:GetAttribute(party and ("ck-pdy-" .. i) or ("ck-y" .. n .. "-" .. i))
                    local dot = x * dx + y * dy
                    if dot > bestDot then
                        best, second, bestDot = i, bestDot, dot
                    elseif dot > second then
                        second = dot
                    end
                end
            end
            if best and not (clear and bestDot - second < 0.1) then
                owner:SetAttribute("ck-aim", best)
                if pass == 1 then owner:SetAttribute("ck-aimlen", math.max(len, strongest)) end
            end
        end
    end
    if not letGo then return false end
    -- Let go: every direction counted released
    for key in gmatch(keys, "([^,]+),") do owner:SetAttribute("ck-held-" .. key, 0) end
    local slot = owner:GetAttribute("ck-aim") or 0
    if slot < 1 or not owner:GetFrameRef("slot" .. slot):IsShown() then return false end
    return "s" .. slot, true
]]

-- A D-pad wheel: a direction (its name comes as the click's button) uses its
-- slot on its release, if its press came while the wheel was open: the
-- release of the key that opened it (LT + D-pad up...) uses nothing. On the
-- release, so the D-pad's press and release both stay ours (a release
-- alone to the game's own binding after the wheel closed: never). An empty
-- direction: nothing, the wheel stays open
local DPAD = [[
    if not (owner:IsShown() and strsub(owner:GetAttribute("wheel") or "c", 1, 1) == "d") then return false end
    if down then
        owner:SetAttribute("ck-dpress", button)
        return false
    end
    if owner:GetAttribute("ck-dpress") ~= button then return false end
    owner:SetAttribute("ck-dpress", nil)
    local slot = owner:GetAttribute("ck-dslot-" .. tostring(button)) or 0
    if slot < 1 or not owner:GetFrameRef("slot" .. slot):IsShown() then return false end
    return "s" .. slot, true
]]

-- After a use (A, or a click on a slot): the wheel closes
local DONE = HIDE

local CLOSE = HIDE .. " return false"

-- A wheel opened by a key that is one of its own while it is open (a party
-- spell on A; the tabbed wheel on LT + RT + D-pad right, held to show): the
-- release of that key comes to the wheel's button (reported: a party spell
-- on A, held, aimed, let go: nothing). The wheel's key on such a button says
-- which one it is ("ck-own", see W:OwnToggle), kept until its release
-- ("ck-open-held"): no other's counts (A let go after a jump, the wheel
-- opened by a paddle meanwhile). Not if that button was pressed again since
-- ("ck-press-RB" is the opening's number).
-- Nothing aimed at: a party spell's wheel stays (a short press: aim, then
-- A), a wheel held to show closes
local OPENER_UP = [[
    if self:GetAttribute("ck-press-" .. tostring(button)) == owner:GetAttribute("ck-serial")
        or not owner:IsShown() or owner:GetAttribute("ck-open-held") ~= (self:GetAttribute("ck-key") or button) then
        return false
    end
    owner:SetAttribute("ck-open-held", nil)
    ]] .. AIMED .. [[
    if slot < 1 then
        if not aimSmall then
            ]] .. HIDE .. [[
        end
        return false
    end
    self:SetAttribute("useOnKeyDown", false)
    return "s" .. slot, true
]]
local function keyOf(snippet)
    return "if not down then " .. OPENER_UP .. " end\n"
        .. "self:SetAttribute(\"useOnKeyDown\", true)\n"
        .. "self:SetAttribute(\"ck-press-\" .. tostring(button), owner:GetAttribute(\"ck-serial\"))\n" .. snippet
end

-- A button for the wheel's keys: a secure action button, its OnClick
-- wrapped by the wheel
local function keyButton(name, wheel, pre, post, ...)
    local b = CK.NewFrame("Button", name, UIParent, "SecureActionButtonTemplate")
    if ... then b:RegisterForClicks(...) else b:RegisterForClicks("AnyDown") end
    b:SetAttribute("useOnKeyDown", true)
    b:Hide()
    SecureHandlerWrapScript(b, "OnClick", wheel, pre, post)
    return b
end

local function atlas(texture, name, fallback)
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(name) then
        texture:SetAtlas(name, true)
        return true
    end
    if fallback then fallback(texture) end
end

function W:Build()
    if self.frame then return end
    local wheel = CK.NewFrame("Frame", "ControllerKeyboardWheel", UIParent, "SecureHandlerBaseTemplate")
    wheel:SetSize(WHEEL_SIZE, 600)
    wheel:SetFrameStrata("DIALOG")
    wheel:Hide()
    wheel:SetAttribute("wheel", "c")
    wheel:SetAttribute("page", 1)
    wheel:SetMovable(true)
    wheel:SetClampedToScreen(true)
    wheel:EnableMouse(true)
    wheel:RegisterForDrag("LeftButton")
    wheel:SetScript("OnDragStart", function(self)
        if not settings().locked and not InCombatLockdown() then self:StartMoving() end
    end)
    wheel:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        W:SavePosition()
    end)
    wheel:SetAttribute("ck-prefixes", PREFIXES)
    -- Each slot's direction from the middle, for each number of sections
    for n = 1, SEGMENTS do
        for i = 1, n do
            local x, y = slotDir(i, n)
            wheel:SetAttribute("ck-x" .. n .. "-" .. i, x)
            wheel:SetAttribute("ck-y" .. n .. "-" .. i, y)
        end
    end
    wheel:SetAttribute("ck-radius", ICON_RADIUS)
    wheel:SetAttribute("ck-button", BUTTON)
    -- A party spell's wheel: its members' places, its size
    wheel:SetAttribute("ck-pradius", PARTY_RADIUS)
    for i, d in ipairs(PARTY_DIRS) do
        wheel:SetAttribute("ck-pdx-" .. i, d[1])
        wheel:SetAttribute("ck-pdy-" .. i, d[2])
    end
    wheel:SetAttribute("ck-pstickkeys", PARTY_STICK_KEYS)
    -- Each of them: its direction
    for key, d in pairs({ PADRSTICKUP = { 0, 1 }, PADRSTICKDOWN = { 0, -1 }, PADRSTICKLEFT = { -1, 0 }, PADRSTICKRIGHT = { 1, 0 } }) do
        wheel:SetAttribute("ck-kx-" .. key, d[1])
        wheel:SetAttribute("ck-ky-" .. key, d[2])
    end
    -- A D-pad wheel: each direction's key and slot
    for dir, slot in pairs(DPAD_SLOTS) do
        wheel:SetAttribute("ck-dkey-" .. dir, DPAD_KEYS[dir])
        wheel:SetAttribute("ck-dslot-" .. dir, slot)
    end
    wheel:SetAttribute("ck-home-w", WHEEL_SIZE)
    wheel:SetAttribute("ck-home-h", 600)
    self.frame = wheel
    self:Place()

    -- The wheel's key: its press (and a shared paddle key's single click)
    local toggle = keyButton("ControllerKeyboardWheelToggle", wheel, TOGGLE, nil, "AnyDown", "AnyUp")
    toggle:SetAttribute("ck-wheel", "c")
    -- On a release (hold option): the slot aimed at ("s3")
    toggle:SetAttribute("type", "click")
    self.toggle = toggle
    -- The usable items' wheel's key
    local usable = keyButton("ControllerKeyboardUsableToggle", wheel, TOGGLE, nil, "AnyDown", "AnyUp")
    usable:SetAttribute("ck-wheel", "u")
    usable:SetAttribute("type", "click")
    self.usableToggle = usable
    -- The tabbed wheel's key
    local tabs = keyButton("ControllerKeyboardTabsToggle", wheel, TOGGLE, nil, "AnyDown", "AnyUp")
    tabs:SetAttribute("ck-wheel", "t")
    tabs:SetAttribute("type", "click")
    self.tabsToggle = tabs
    -- The key of each wheel of the player's
    self.myToggles = {}
    for n = 1, W.MY_MAX do
        local t = keyButton("ControllerKeyboardMyWheel" .. n, wheel, TOGGLE, nil, "AnyDown", "AnyUp")
        t:SetAttribute("ck-wheel", tostring(n))
        t:SetAttribute("type", "click")
        self.myToggles[n] = t
    end
    -- The party spells' keys: made when a key gets one (PartyToggle)
    self.partyToggles = {}
    local use = keyButton("ControllerKeyboardWheelUse", wheel, keyOf(USE), DONE, "AnyDown", "AnyUp")
    use:SetAttribute("type", "click")
    use:SetAttribute("ck-key", "A")
    use:HookScript("OnClick", function(_, _, down) if down ~= false then W:Log("A") end end)
    self.use = use
    local close = keyButton("ControllerKeyboardWheelClose", wheel, keyOf(CLOSE), DONE, "AnyDown", "AnyUp")
    close:SetAttribute("type", "click")
    close:SetAttribute("ck-key", "B")
    -- The stick direction keys: their presses and releases move the choice

    local page = keyButton("ControllerKeyboardWheelPage", wheel, keyOf(PAGE), DONE, "AnyDown", "AnyUp")
    page:SetAttribute("type", "click")
    -- A party spell's wheel: the right stick let go (its direction keys'
    -- presses and releases; the cast on a release)
    local letGo = keyButton("ControllerKeyboardWheelLetGo", wheel, LET_GO, DONE, "AnyDown", "AnyUp")
    letGo:SetAttribute("type", "click")
    letGo:SetAttribute("useOnKeyDown", false)
    -- For /ec wheel: the stick's keys as the game sent them, and the member
    -- aimed (the secure code's own notes, each change told by the game)
    wheel:HookScript("OnAttributeChanged", function(_, name, value)
        -- (the game gives the attributes' names in lower case)
        local lower = type(name) == "string" and name:lower() or ""
        if lower == "ck-aim" or lower == "ck-event" or lower:find("^ck%-held%-padrstick") then
            W:Log(format("%s = %s", name, tostring(value)))
        end
    end)
    self.letGo = letGo
    -- A D-pad wheel's directions: a press, then its release uses
    local dpad = keyButton("ControllerKeyboardWheelDpad", wheel, DPAD, DONE, "AnyDown", "AnyUp")
    dpad:SetAttribute("type", "click")
    dpad:SetAttribute("useOnKeyDown", false)
    dpad:HookScript("OnClick", function(_, button, down) W:Log("D-pad " .. tostring(button) .. (down and " down" or " up")) end)
    self.dpad = dpad

    -- What is drawn: the game's radial menu art, under the slots' buttons
    local view = CK.NewFrame("Frame", nil, wheel)
    view:SetAllPoints()
    self.view = view
    -- The sticks: taken by this plain frame of ours while it shows (with the
    -- wheel), like the game's own wheels, so the character and the camera
    -- don't move (and food can be eaten: not while moving). Turned on each
    -- time it shows; its stick script is needed for the game to give it them.
    view:SetScript("OnGamePadStick", function() W:Track() end)
    -- Its parts (WheelLooks.lua): the ring or the crown, the middle's texts,
    -- the tabs, the help
    CK.WheelLooks:Build(view)
    view:SetScript("OnUpdate", function() W:Track() end)
    view:SetScript("OnShow", function()
        -- (a D-pad wheel's: the character's, walking on while choosing)
        W:TakeSticks(view, not isDpad(wheel:GetAttribute("wheel")))
        W.hold:Hide()
        W:Paint()
        W:Log("open " .. tostring(wheel:GetAttribute("wheel")))
    end)
    -- Closed with a stick still pushed: held until it is let go, so the
    -- character doesn't walk off (or stand up from eating). Not after a
    -- D-pad wheel: the character was walking
    view:SetScript("OnHide", function()
        if not isDpad(wheel:GetAttribute("wheel")) then W:HoldSticks() end
    end)
    -- Closed (its keys let go in its secure code, which our binding hooks
    -- don't see): the replaced buttons it held back are bound again
    wheel:HookScript("OnHide", function()
        C_Timer.After(0, function()
            if not InCombatLockdown() and CK.Mapping then CK.Mapping:Repair() end
            -- A party spell's wheel closed: the frame back where the wheels
            -- go, the stick's direction keys given back
            if not wheel:IsShown() then
                W:Unmove()
                if not InCombatLockdown() then W:SyncStickKeys() end
            end
        end)
    end)
    self:BuildHold()

    self.segments, self.buttons = {}, {}
    for i = 1, SEGMENTS do
        local ix, iy = slotDir(i, SEGMENTS)
        ix, iy = ICON_RADIUS * ix, ICON_RADIUS * iy
        -- The item's round slot, its name, a phrase's: placed by the look
        -- when drawn
        local seg = CK.WheelLooks:NewSegment(view)
        self.segments[i] = seg
        -- The slot's own secure button: clicked by a stick, A, the key ("s3"),
        -- or the mouse
        local b = CK.NewFrame("Button", "ControllerKeyboardWheelSlot" .. i, wheel, "SecureActionButtonTemplate")
        b:SetSize(BUTTON, BUTTON)
        -- On the wheel frame (the background's center): a protected frame can't
        -- be anchored to a texture
        b:SetPoint("CENTER", wheel, "CENTER", ix, iy)
        b:RegisterForClicks("AnyUp")
        b:SetAttribute("useOnKeyDown", false)
        b:SetScript("OnEnter", function(self)
            local entry = W:PageItems()[i]
            if not entry then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            if entry.party then
                GameTooltip:SetUnit(entry.unit)
            elseif entry.kind == "item" then
                GameTooltip:SetItemByID(entry.id)
            elseif entry.kind == "spell" and GameTooltip.SetSpellByID then
                GameTooltip:SetSpellByID(entry.id)
            else
                GameTooltip:SetText(W.EntryName(entry), 1, 1, 1)
            end
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        SecureHandlerWrapScript(b, "OnClick", wheel, "return nil, true", DONE)
        -- (a circle already there before it: another spell's)
        b:SetScript("PreClick", function() W.wasTargeting = SpellIsTargeting and SpellIsTargeting() or false end)
        b:HookScript("OnClick", function()
            -- For /ec wheel: the member a party spell went to, and the
            -- game's refusal of any use (a trap in combat, a cooldown...)
            local unit = W.isParty(wheel:GetAttribute("wheel")) and b:GetAttribute("unit")
            local spell = b:GetAttribute("spell")
            -- (a spell's cooldown and the global one then: "cd 0+0, gcd 12.3+1.5")
            local cd = ""
            local entry = W:PageItems()[i]
            if entry and entry.kind == "spell" then
                pcall(function()
                    local start, duration = W.EntryCooldown(entry)
                    local gs, gd = W.GlobalCooldown()
                    cd = format(", cd %s+%s, gcd %s+%s", tostring(CK.Plain(start)), tostring(CK.Plain(duration)),
                        tostring(CK.Plain(gs)), tostring(CK.Plain(gd)))
                end)
            end
            W:Log("use " .. i .. (spell and (" " .. tostring(spell)) or "") .. (unit and (" on " .. unit) or "") .. cd)
            W.castAt = GetTime()
            W:NoteMeal(i)
            W:ArmPlace(b)
        end)
        b:Hide()
        SecureHandlerSetFrameRef(wheel, "slot" .. i, b)
        use:SetAttribute("*clickbutton-s" .. i, b)
        letGo:SetAttribute("*clickbutton-s" .. i, b)
        dpad:SetAttribute("*clickbutton-s" .. i, b)
        close:SetAttribute("*clickbutton-s" .. i, b)
        page:SetAttribute("*clickbutton-s" .. i, b)
        self.toggle:SetAttribute("*clickbutton-s" .. i, b)
        -- (the usable items' was left out: held to show, its release used
        -- nothing and left the wheel open)
        self.usableToggle:SetAttribute("*clickbutton-s" .. i, b)
        self.tabsToggle:SetAttribute("*clickbutton-s" .. i, b)
        for _, t in ipairs(self.myToggles) do t:SetAttribute("*clickbutton-s" .. i, b) end

        self.buttons[i] = b
    end
    self:BuildParty(wheel)
end

-- A party spell's wheel's drawing, over the wheel (the big wheel's drawing
-- hidden meanwhile): a round base like the game's flyouts, the spell in the
-- middle, the members there around it, the aimed one pointed at like the
-- game's flyouts do; above it, a banner: the spell, the member aimed (or
-- what to do), the help
function W:BuildParty(wheel)
    local pv = CK.NewFrame("Frame", nil, wheel)
    pv:SetPoint("CENTER")
    pv:SetSize(PARTY_BASE, PARTY_BASE)
    pv:Hide()
    self.pview = pv
    pv.base = pv:CreateTexture(nil, "BACKGROUND")
    pv.base:SetPoint("CENTER")
    pv.base:SetSize(PARTY_BASE, PARTY_BASE)
    if not atlas(pv.base, "gamepad-flyout-circular-base") then
        pv.base:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
        pv.base:SetVertexColor(0, 0, 0, 0.6)
    end
    pv.base:SetSize(PARTY_BASE, PARTY_BASE)
    -- The aimed member: the game's selection wedge and arrow, turned to it
    pv.indicator = pv:CreateTexture(nil, "BACKGROUND", nil, 2)
    pv.indicator:SetPoint("CENTER")
    atlas(pv.indicator, "gamepad-flyout-selection-indicator")
    pv.indicator:SetWidth(36)
    pv.indicator:Hide()
    pv.arrow = pv:CreateTexture(nil, "OVERLAY")
    pv.arrow:SetSize(21, 35)
    atlas(pv.arrow, "gamepad-largecursor")
    pv.arrow:SetSize(21, 35)
    pv.arrow:Hide()
    -- The spell, where its button is
    pv.center = CK.Paddles:CreateSlot(pv, PARTY_CENTER)
    pv.center:SetPoint("CENTER")
    pv.members = {}
    for i, d in ipairs(PARTY_DIRS) do
        local seg = {}
        seg.slot = CK.Paddles:CreateSlot(pv, PARTY_SLOT)
        seg.slot:SetPoint("CENTER", pv, "CENTER", PARTY_RADIUS * d[1], PARTY_RADIUS * d[2])
        seg.slot:Hide()
        -- Their health as a ring around the portrait (asked): a dark track,
        -- and HP_ARCS arcs clockwise from the top, each lit while the health
        -- is above its share, in the health's colour (paintRing)
        local ring = CK.NewFrame("Frame", nil, pv)
        ring:SetSize(HP_RING, HP_RING)
        ring:SetPoint("CENTER", seg.slot, "CENTER")
        ring.track = ring:CreateTexture(nil, "BACKGROUND")
        ring.track:SetAllPoints()
        ring.track:SetTexture(TEX .. "ck_hp_ring_bg")
        ring.track:SetVertexColor(0, 0, 0, 0.6)
        ring.arcs = {}
        for n = 1, HP_ARCS do
            local arc = ring:CreateTexture(nil, "ARTWORK")
            arc:SetAllPoints()
            arc:SetTexture(TEX .. "ck_hp_ring_seg")
            arc:SetRotation(-(n - 0.5) * 2 * math.pi / HP_ARCS)
            arc:SetVertexColor(1, 1, 1, 0)
            ring.arcs[n] = arc
        end
        ring:Hide()
        seg.ring = ring
        -- The name against the portrait, outward: beside it on the sides,
        -- above it at the top, under it at the bottom
        seg.label = pv:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        seg.label:SetWordWrap(false)
        if math.abs(d[1]) > 0.8 then
            local right = d[1] > 0
            seg.label:SetJustifyH(right and "LEFT" or "RIGHT")
            seg.label:SetPoint(right and "LEFT" or "RIGHT", seg.slot, right and "RIGHT" or "LEFT",
                (right and 1 or -1) * (3 + HP_RING_OUT), 0)
        else
            local up = d[2] > 0
            seg.label:SetJustifyH("CENTER")
            seg.label:SetPoint(up and "BOTTOM" or "TOP", seg.slot, up and "TOP" or "BOTTOM", 0,
                (up and 1 or -1) * (1 + HP_RING_OUT))
        end
        -- Their health on the portrait, at its bottom, outlined to be read
        -- over any face (above the slot's rim, following its pressed look)
        seg.hp = seg.slot.over:CreateFontString(nil, "OVERLAY", "NumberFontNormal")
        local font = NumberFontNormal and NumberFontNormal.GetFont and NumberFontNormal:GetFont()
        seg.hp:SetFont(font or STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
        seg.hp:SetPoint("BOTTOM", seg.slot.over, "BOTTOM", 0, 3)
        seg.hp:SetWordWrap(false)
        seg.hp:Hide()
        pv.members[i] = seg
    end
    -- A mini wheel's slots (as many sections as it holds: placed when drawn)
    pv.minis = {}
    for i = 1, SEGMENTS do
        local s = CK.Paddles:CreateSlot(pv, PARTY_SLOT)
        s:Hide()
        pv.minis[i] = s
    end
    -- A D-pad wheel's: each direction's glyph, outside its slot (written
    -- when drawn: the controller's own)
    pv.dglyphs = {}
    for i = 1, #DPAD_GLYPHS do
        local x, y = slotDir(i, #DPAD_GLYPHS)
        local g = pv:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        g:SetPoint("CENTER", pv, "CENTER", DPAD_GLYPH_R * x, DPAD_GLYPH_R * y)
        g:Hide()
        pv.dglyphs[i] = g
    end
    -- Above it: the banner (the spell, the member aimed), the help
    pv.banner = pv:CreateTexture(nil, "BACKGROUND")
    pv.banner:SetPoint("BOTTOM", pv, "TOP", 0, 6)
    atlas(pv.banner, "gamepad-radial-menu-bottomtext", function(t) t:SetColorTexture(0, 0, 0, 0.5) end)
    pv.banner:SetSize(280, 56)
    pv.name = pv:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pv.name:SetPoint("TOP", pv.banner, "TOP", 0, -10)
    pv.name:SetWidth(250)
    pv.name:SetWordWrap(false)
    pv.count = pv:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pv.count:SetPoint("TOP", pv.name, "BOTTOM", 0, -4)
    pv.count:SetWidth(250)
    pv.count:SetWordWrap(false)
    pv.help = pv:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    pv.help:SetPoint("BOTTOM", pv.banner, "TOP", 0, 2)
end

---------------------------------------------------------------------------
-- Filling it (out of combat only): the items by page, in the wheel's
-- attributes, and page 1 in the slots' buttons
---------------------------------------------------------------------------
-- The game names its sticks: "Movement" (left), "Camera" (right)
local function stickIndex(name, default)
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    if state and C_GamePad.StickIndexToConfigName then
        for i = 1, state.stickCount or 0 do
            if C_GamePad.StickIndexToConfigName(i - 1) == name then return i end
        end
    end
    return default
end

---------------------------------------------------------------------------
-- Staying seated while eating or drinking (Wheels > Consumables, on by
-- default), and still while bandaging (its own option): the sticks are kept
-- for the whole meal or bandage, so a stick still pushed from aiming the
-- wheel, or nudged, doesn't stand the character up and waste the food or
-- the bandage (reported). Pushed far for a quarter of a second, the
-- character gets up (half a second all the way was too long, reported).
-- The game gives a frame the sticks all together (taking them only while
-- the left stick moved was too late, the character moved at once: checked
-- in game): the addon turns the camera itself from the right stick
-- meanwhile, at the game's gamepad camera speeds (reported: no looking
-- around while eating). Never in combat.
---------------------------------------------------------------------------
local SEATED_PUSH, SEATED_TIME = 0.8, 0.25
local CAMERA_REST = 0.15
-- The auras of eating and drinking, by name: the game's own Food and
-- Drink, and the use of each food or drink a wheel used
local mealNames, mealBase = {}, false
local spellName = C_Spell and C_Spell.GetSpellName or GetSpellInfo

local function eating()
    if not mealBase then
        mealBase = true
        for _, id in ipairs({ 433, 430 }) do
            local name = spellName and spellName(id)
            if name then mealNames[name] = true end
        end
    end
    -- The game's function itself. AuraUtil.FindAuraByName asks the aura
    -- provider in use: the Edit Mode's knows no search by name, an error at
    -- every aura while it was open (reported, issue 32)
    local direct = C_UnitAuras and C_UnitAuras.GetAuraDataBySpellName
    local find = AuraUtil and AuraUtil.FindAuraByName
    for name in pairs(mealNames) do
        if direct then
            if direct("player", name, "HELPFUL") then return true end
        elseif find then
            local ok, found = pcall(find, name, "player", "HELPFUL")
            if ok and found then return true end
        end
    end
    return false
end
W.Eating = eating

-- Bandaging: the First Aid channel, by name (the game's, and the use of each
-- bandage a wheel used)
local bandageNames, bandageBase = {}, false
local function bandaging()
    if not bandageBase then
        bandageBase = true
        local name = spellName and spellName(746)
        if name then bandageNames[name] = true end
    end
    local channel = UnitChannelInfo and UnitChannelInfo("player")
    return channel ~= nil and bandageNames[channel] == true
end
W.Bandaging = bandaging

-- Held now, as the options say
local function seatedNow()
    local s = settings()
    return (s.staySeated and eating()) or (s.stillBandaging and bandaging()) or false
end
W.SeatedNow = seatedNow

-- A food, drink or bandage used from a wheel: its use's name
function W:NoteMeal(slot)
    local entry = self:PageItems()[slot]
    if not (entry and entry.kind == "item" and entry.id) then return end
    local cat = entry.cat or W.Category(entry.id)
    local names = (cat == "food" or cat == "drink" or cat == "buffFood") and mealNames
        or (cat == "bandage" and bandageNames) or nil
    if not names then return end
    local name = C_Item and C_Item.GetItemSpell and C_Item.GetItemSpell(entry.id)
    if type(name) == "string" and name ~= "" then names[name] = true end
end

local function moveLength()
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[stickIndex("Movement", 1)]
    return stick and stick.len or 0
end

-- The right stick, read while the sticks are kept
local function cameraStick()
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[stickIndex("Camera", 2)]
    if not stick then return 0, 0 end
    return stick.x or 0, stick.y or 0
end

local function cameraSpeed(cvar)
    local value = tonumber(GetCVar and GetCVar(cvar))
    return (value and value > 0) and value or 1
end

-- One axis of the camera: the game's move started, its speed changed, or
-- stopped (the game's camera functions, allowed to addons: checked in game).
-- Both axes the other way round from the move functions' names, as the
-- game's own camera stick does (checked in game: both were inverted)
local AXES = {
    yaw = { neg = "MoveViewRightStart", pos = "MoveViewLeftStart", negStop = "MoveViewRightStop",
        posStop = "MoveViewLeftStop", cvar = "GamePadCameraYawSpeed" },
    pitch = { neg = "MoveViewUpStart", pos = "MoveViewDownStart", negStop = "MoveViewUpStop",
        posStop = "MoveViewDownStop", cvar = "GamePadCameraPitchSpeed" },
}

local function turn(frame, name, value)
    local axis = AXES[name]
    local dir = (value > CAMERA_REST and 1) or (value < -CAMERA_REST and -1) or 0
    local speed = dir ~= 0 and math.abs(value) * cameraSpeed(axis.cvar) or 0
    local was = frame.camera[name]
    if was.dir == dir and math.abs(was.speed - speed) < 0.05 then return end
    if was.dir ~= dir and was.dir ~= 0 then
        local stop = _G[was.dir < 0 and axis.negStop or axis.posStop]
        if stop then stop() end
    end
    if dir ~= 0 then
        local start = _G[dir < 0 and axis.neg or axis.pos]
        if start then start(speed) end
    end
    was.dir, was.speed = dir, speed
end

local function stopCamera(frame)
    for name, axis in pairs(AXES) do
        if frame.camera and frame.camera[name].dir ~= 0 then
            for _, fn in ipairs({ axis.negStop, axis.posStop }) do
                if _G[fn] then _G[fn]() end
            end
        end
    end
    frame.camera = { yaw = { dir = 0, speed = 0 }, pitch = { dir = 0, speed = 0 } }
end
W.SeatedCamera = function(frame)
    local x, y = cameraStick()
    turn(frame, "yaw", x)
    turn(frame, "pitch", y)
end

-- A menu or window that needs the sticks: the game's radial menu (Start),
-- a game window with the gamepad's focus (the map...), the addon's own
-- keyboard, wheels or panel. The sticks are left to it meanwhile (reported:
-- the radial menu couldn't be used while eating), taken back after.
local function sticksWanted()
    if GamepadRadial and GamepadRadial:IsShown() then return true end
    local manager = GamepadMode and GamepadMode.FrameControlsManager
    if manager and manager.GetActiveFrame and manager:GetActiveFrame() then return true end
    if CK.IsOpen and CK:IsOpen() then return true end
    if ControllerKeyboardWheel and ControllerKeyboardWheel:IsShown() then return true end
    return CK.Config and CK.Config.IsOpen and CK.Config:IsOpen() or false
end
W.SticksWanted = sticksWanted

function W:BuildSeated()
    if self.seated then return end
    local f = CK.NewFrame("Frame", nil, UIParent)
    f:SetAllPoints(UIParent)
    f:Hide()
    f.pushed = 0
    f:SetScript("OnGamePadStick", function() end)
    local function take(frame, on)
        if frame.taken == on then return end
        frame.taken = on
        W:TakeSticks(frame, on)
    end
    f:SetScript("OnShow", function(frame)
        frame.pushed, frame.taken = 0, false
        stopCamera(frame)
        take(frame, true)
    end)
    f:SetScript("OnHide", function(frame)
        stopCamera(frame)
        take(frame, false)
    end)
    f:SetScript("OnUpdate", function(frame, elapsed)
        if InCombatLockdown() or not seatedNow() then
            frame:Hide()
            return
        end
        -- A menu open: the sticks are its own, nothing counted
        if sticksWanted() then
            stopCamera(frame)
            take(frame, false)
            frame.pushed = 0
            return
        end
        take(frame, true)
        local len = moveLength()
        if len >= SEATED_PUSH then frame.pushed = frame.pushed + elapsed else frame.pushed = 0 end
        if frame.pushed >= SEATED_TIME then
            -- Pushed on purpose: up, and not held again for this meal
            frame.released = true
            frame:Hide()
        else
            -- Looking around meanwhile
            W.SeatedCamera(frame)
        end
    end)
    local events = CK.NewFrame("Frame")
    for _, event in ipairs({ "UNIT_AURA", "UNIT_SPELLCAST_CHANNEL_START", "UNIT_SPELLCAST_CHANNEL_STOP" }) do
        if events.RegisterUnitEvent then
            events:RegisterUnitEvent(event, "player")
        else
            events:RegisterEvent(event)
        end
    end
    events:RegisterEvent("PLAYER_REGEN_DISABLED")
    events:SetScript("OnEvent", function(_, event, unit)
        if event == "PLAYER_REGEN_DISABLED" then
            f:Hide()
            return
        end
        if unit and unit ~= "player" then return end
        if not seatedNow() then
            f.released = nil
            return
        end
        if not f.released and not f:IsShown() and not InCombatLockdown() then f:Show() end
    end)
    self.seated, self.seatedEvents = f, events
end

-- An attribute of the wheel's, set when it changes only: the bags change
-- often, and each of these tells every listener
local written = {}
local function put(wheel, key, value)
    if written[key] == value then return end
    written[key] = value
    wheel:SetAttribute(key, value)
end

-- A wheel's pages ({ page = { [slot] = entry } }) into its attributes. A
-- page's `n`: its sections, kept even where empty (a D-pad wheel's 4: each
-- slot in its place); else as many as it holds. A big wheel's slots: where
-- the look puts each one's button
local function store(wheel, wid, pages, unitOf)
    local total = 0
    local big = not (isSmall(wid) or isDpad(wid))
    for page = 1, PAGES do
        local list = pages[page] or {}
        local n = list.n or #list
        put(wheel, "ck-" .. wid .. "-" .. page .. "-n", n)
        for i = 1, SEGMENTS do
            local e = list[i]
            local key = "ck-" .. wid .. "-" .. page .. "-" .. i
            put(wheel, key .. "-t", e and e.kind or nil)
            put(wheel, key, e and (e.kind == "item" and ("item:" .. e.id)
                or e.kind == "spell" and CK.Mapping.SpellCast(e.id) or isText(e.kind) and e.text or e.name) or nil)
            put(wheel, key .. "-u", e and unitOf and unitOf(e) or nil)
            local x, y, w, h
            if e and big then x, y, w, h = CK.WheelLooks:Rect(e, i, n) end
            put(wheel, key .. "-x", x)
            put(wheel, key .. "-y", y)
            put(wheel, key .. "-w", w)
            put(wheel, key .. "-h", h)
            if e then total = total + 1 end
        end
    end
    local count = 0
    for page in pairs(pages) do count = math.max(count, page) end
    put(wheel, "ck-" .. wid .. "-pages", math.max(1, count))
    put(wheel, "ck-" .. wid .. "-total", total)
    return total
end

-- The channel a phrase goes to now, as the secure code picks it: "ra", "p"
-- or "s" (Phrases.lua's names); the open page's is in "ck-channel" (a group
-- joined in a fight: its buttons keep the one they opened with)
function W.SayChannel()
    if IsInRaid and IsInRaid() then return "ra" end
    if IsInGroup and IsInGroup() then return "p" end
    return "s"
end

-- What the open wheel's page holds, into the slots' buttons (as the snippet)
function W:ApplyPage()
    local wheel = self.frame
    local wid = wheel:GetAttribute("wheel") or "c"
    local party = isParty(wid)
    local small = isSmall(wid) or isDpad(wid)
    local key = "ck-" .. wid .. "-" .. (wheel:GetAttribute("page") or 1) .. "-"
    local n = wheel:GetAttribute(key .. "n") or 0
    wheel:SetAttribute("ck-channel", W.SayChannel())
    local channel = "/" .. W.SayChannel() .. " "
    for i, b in ipairs(self.buttons) do
        local unit = wheel:GetAttribute(key .. i .. "-u")
        local x, y = wheel:GetAttribute(key .. i .. "-x"), wheel:GetAttribute(key .. i .. "-y")
        b:SetSize(not small and wheel:GetAttribute(key .. i .. "-w") or BUTTON,
            not small and wheel:GetAttribute(key .. i .. "-h") or BUTTON)
        if party and PARTY_DIRS[i] then
            b:ClearAllPoints()
            b:SetPoint("CENTER", wheel, "CENTER", PARTY_RADIUS * PARTY_DIRS[i][1], PARTY_RADIUS * PARTY_DIRS[i][2])
        elseif i <= n then
            if small or not (x and y) then
                local radius = small and PARTY_RADIUS or ICON_RADIUS
                x, y = slotDir(i, n)
                x, y = radius * x, radius * y
            end
            b:ClearAllPoints()
            b:SetPoint("CENTER", wheel, "CENTER", x, y)
        end
        local kind, value = wheel:GetAttribute(key .. i .. "-t"), wheel:GetAttribute(key .. i)
        local text = (kind == "cmd" and value) or (kind == "say" and channel .. value) or nil
        b:SetAttribute("type", text and "macro" or kind)
        b:SetAttribute("item", kind == "item" and value or nil)
        b:SetAttribute("spell", kind == "spell" and value or nil)
        b:SetAttribute("macro", kind == "macro" and value or nil)
        b:SetAttribute("macrotext", text)
        b:SetAttribute("unit", unit)
        b:SetShown(kind ~= nil and i <= n and (not party or UnitExists(unit) and true or false))
    end
end

-- A party spell's wheel: one page, you then the party's members
local function partyPages(id)
    local list = {}
    for i, unit in ipairs(PARTY_UNITS) do list[i] = { kind = "spell", id = id, unit = unit, party = true } end
    return { [1] = list }
end

function W:StoreParty(id)
    local pages = partyPages(id)
    store(self.frame, "p" .. id, pages, function(e) return e.unit end)
    self.lists = self.lists or {}
    self.lists["p" .. id] = pages
end

-- Where a key's button is on the screen, its centre in UIParent's units: the
-- game's bar button it takes the place of in that layer, or our extra button
-- (back paddles, L3 / R3); nil for a key with none shown
local function barButtonShown(input, layer)
    local M = CK.Mapping
    -- The one shown (in a stance, the stance bar's in its place)
    local f = M.LAYER_BAR[layer] and (M:LiveBarButton(input, layer) or M:NativeBarButton(input, layer))
    if f and f.IsVisible and f:IsVisible() then return f end
end

function W.ButtonCenter(comboId)
    local M = CK.Mapping
    local inputId, layer = (comboId or ""):match("^(%w+):(%a*)$")
    local input = inputId and M and M.BY_ID[inputId]
    if not input then return nil end
    local f
    if input.bar then
        f = barButtonShown(input, layer)
        -- The compact bar: only the bar of the trigger held is shown, every
        -- one in the same place. A trigger's bar is hidden until it is held,
        -- so its button was never seen before a fight and its wheel opened in
        -- the middle of the screen (reported: a D-pad wheel on LT + up). The
        -- same button of the bar shown now is where it will be
        if not f and CK.Paddles.CompactBar and CK.Paddles.CompactBar() then
            for _, other in ipairs(M.LAYERS) do
                f = f or barButtonShown(input, other)
            end
        end
    else
        local extra = CK.Paddles.frame and CK.Paddles.frame.buttons
        f = extra and extra[inputId]
    end
    if not (f and f.IsVisible and f:IsVisible() and f.GetCenter) then return nil end
    -- (secret, the game's build of 2 November 2026: unknown, where it was
    -- last seen is kept)
    local x, y = f:GetCenter()
    x, y = CK.Plain(x), CK.Plain(y)
    if not (x and y) then return nil end
    local scale = (CK.Plain(f:GetEffectiveScale()) or 1) / (UIParent:GetEffectiveScale() or 1)
    return x * scale, y * scale
end

-- Each party spell's key: where its wheel opens (out of combat). On its
-- button, moved in just enough to stay whole on the screen (a button near
-- an edge: you at the bottom, your name under you). Its button hidden for a
-- while (LB / RB held: the game's targeting bar in the top bar's place; a
-- vehicle...): where it was last seen, kept (else a fight begun with LB
-- held had the wheel open in the middle until its end)
local PARTY_MARGIN = PARTY_RADIUS + PARTY_SLOT / 2 + 16
function W:PlaceParty(t)
    if InCombatLockdown() then return end
    local x, y = W.ButtonCenter(t.ckCombo)
    if not (x and y) then return end
    local w, h = UIParent:GetWidth() or 0, UIParent:GetHeight() or 0
    if w > 2 * PARTY_MARGIN then x = math.min(math.max(x, PARTY_MARGIN), w - PARTY_MARGIN) end
    if h > 2 * PARTY_MARGIN then y = math.min(math.max(y, PARTY_MARGIN), h - PARTY_MARGIN) end
    t:SetAttribute("ck-ax", math.floor(x + 0.5))
    t:SetAttribute("ck-ay", math.floor(y + 0.5))
end

function W:PlacePartyKeys()
    for _, t in pairs(self.partyToggles or {}) do self:PlaceParty(t) end
    for _, t in pairs(self.miniToggles or {}) do self:PlaceParty(t) end
end

-- The wheel's own keys while it is open, as its secure code names them: the
-- buttons that can also open it
local OWN_KEYS = { A = "A", B = "B", LB = "LB", RB = "RB", LEFT = "PREV", RIGHT = "NEXT" }
local function ownKey(comboId)
    return OWN_KEYS[(comboId or ""):match("^(%w+):") or ""]
end

-- A big wheel's key (`shared`) on a button ("RIGHT:LTRT"): on one of the
-- wheel's own keys, a key of its own that says which ("ck-own": its release
-- goes to the wheel, OPENER_UP); else the shared one
function W:OwnToggle(shared, comboId)
    local own = ownKey(comboId)
    if not own then return shared end
    self.ownToggles = self.ownToggles or {}
    local name = shared:GetName() .. "_" .. own
    local t = self.ownToggles[name]
    if not t then
        t = keyButton(name, self.frame, TOGGLE, nil, "AnyDown", "AnyUp")
        t:SetAttribute("ck-wheel", shared:GetAttribute("ck-wheel"))
        t:SetAttribute("ck-own", own)
        t:SetAttribute("type", "click")
        for i, b in ipairs(self.buttons) do t:SetAttribute("*clickbutton-s" .. i, b) end
        self.ownToggles[name] = t
    end
    return t
end

-- A mini wheel's key on a button ("UP:LT", its input and layer: where it
-- opens), like a party spell's: made the first time a key gets it (the
-- Gamepad tab's bindings, out of combat). Only on a button: its key binding
-- opens nothing (asked: it isn't a key binding, it is a button). A D-pad
-- wheel's too: the same key, its wheel "d"
function W:MiniToggle(n, comboId)
    self:Build()
    comboId = comboId or ""
    self.miniToggles = self.miniToggles or {}
    local key = n .. "|" .. comboId
    local t = self.miniToggles[key]
    -- (its type may have changed since)
    local wid = (CK.MyWheels and CK.MyWheels:IsDpad(n) and "d" or "m") .. n
    if t then t:SetAttribute("ck-wheel", wid) end
    if not t then
        t = keyButton("ControllerKeyboardMiniWheel" .. n .. "_" .. comboId:gsub("[^%w]", ""), self.frame, TOGGLE, nil,
            "AnyDown", "AnyUp")
        t:SetAttribute("ck-wheel", wid)
        t:SetAttribute("ck-own", ownKey(comboId))
        t:SetAttribute("type", "click")
        for i, b in ipairs(self.buttons) do t:SetAttribute("*clickbutton-s" .. i, b) end
        t.ckCombo, t.ckMini = comboId, n
        -- For /ec wheel: its key's presses and releases (its secure code's
        -- note of them)
        t:HookScript("OnAttributeChanged", function(_, name, value)
            if name == "ck-down" then W:Log("mini key " .. n .. " " .. (value and "down" or "up")) end
        end)
        self.miniToggles[key] = t
        self.frame:SetAttribute("ck-pstick", stickIndex("Camera", 2))
    end
    self:PlaceParty(t)
    return t
end

-- The key of a party spell's wheel ("wheel:party:<spell ID>") on a button
-- ("UP:LT", its input and layer: where it opens): made the first time a key
-- gets it (the Gamepad tab's bindings, out of combat)
function W:PartyToggle(id, comboId)
    self:Build()
    comboId = comboId or ""
    local key = id .. "|" .. comboId
    local t = self.partyToggles[key]
    if not t then
        t = keyButton("ControllerKeyboardPartyWheel" .. id .. "_" .. comboId:gsub("[^%w]", ""), self.frame, TOGGLE, nil,
            "AnyDown", "AnyUp")
        t:SetAttribute("ck-wheel", "p" .. id)
        t:SetAttribute("ck-own", ownKey(comboId))
        t:SetAttribute("type", "click")
        for i, b in ipairs(self.buttons) do t:SetAttribute("*clickbutton-s" .. i, b) end
        t.ckCombo, t.ckSpell = comboId, id
        -- For /ec wheel: its key's presses and releases (its secure code's
        -- note of them)
        t:HookScript("OnAttributeChanged", function(_, name, value)
            if name == "ck-down" then W:Log("party key " .. (value and "down" or "up")) end
        end)
        self.partyToggles[key] = t
        self:StoreParty(id)
        self.frame:SetAttribute("ck-pstick", stickIndex("Camera", 2))
    end
    self:PlaceParty(t)
    return t
end

-- Entries from the bags' items ({ id, cat }), and a row of entries cut into
-- pages of 8
local function entriesOf(items)
    local list = {}
    for i, item in ipairs(items) do list[i] = { kind = "item", id = item.id, cat = item.cat } end
    return list
end

local function paged(list)
    local pages = {}
    for n, e in ipairs(list) do
        if n > MAX then break end
        local page = math.floor((n - 1) / SEGMENTS) + 1
        pages[page] = pages[page] or {}
        pages[page][(n - 1) % SEGMENTS + 1] = e
    end
    return pages
end

-- The kind of the items the player put in a wheel (a bandage goes on them)
local function kindsOf(list)
    for i = 1, SEGMENTS do
        local e = list[i]
        if e and e.kind == "item" and not e.cat then
            local ok, cat = pcall(W.Category, e.id)
            e.cat = ok and cat or nil
        end
    end
end

-- The tabbed wheel's tabs (WheelTabs.lua), each a wheel of its own; only
-- those that hold something are gone through: the one it opens on
-- ("ck-tab1": Healing wherever it is, else the food, else the first), and
-- each one's neighbours, in a loop. "food" takes what "heal" would when that
-- tab is not there: no consumable is lost.
-- And the tab each other big wheel's key opens ("ck-tabof-c"; none: its
-- wheel alone), asked: the consumables' button showed no other wheel. The
-- consumables': the same as the tabbed wheel's own. The usable items', one
-- of the player's: its own, while it is ticked and holds something (never
-- another: the same moves there would use something else)
function W:FillTabs(byKind, usable, bandage)
    local T, wheel = CK.WheelTabs, self.frame
    local healing = false
    local list = T:List()
    for _, tab in ipairs(list) do if tab.on and tab.id == "heal" then healing = true end end
    local live, holds = {}, {}
    local consumables = false
    for _, tab in ipairs(list) do
        if tab.on then
            local entries
            if tab.id == "heal" then
                entries = entriesOf(self:Scan(byKind, function(cat) return T.HEALING[cat] == true end))
            elseif tab.id == "food" then
                entries = entriesOf(self:Scan(byKind, healing and function(cat) return not T.HEALING[cat] end or nil))
            elseif tab.id == "usable" then
                entries = usable
            else
                entries = T:Entries(tab.id) or {}
                kindsOf(entries)
            end
            local pages = paged(entries)
            self.lists[tab.wid] = pages
            local full = store(wheel, tab.wid, pages, bandage) > 0
            if full then
                live[#live + 1] = tab.wid
                holds[tab.wid] = true
            end
            if tab.id == "heal" or tab.id == "food" then
                consumables = true
            end
        end
    end
    local first = holds.h and "h" or holds.o and "o" or live[1]
    put(wheel, "ck-tab1", first)
    local open = settings().tabsOnAll ~= false
    put(wheel, "ck-tabof-c", open and consumables and settings().enabled and first or nil)
    put(wheel, "ck-tabof-u", open and holds.i and settings().usableEnabled ~= false and "i" or nil)
    for n = 1, W.MY_MAX do put(wheel, "ck-tabof-" .. n, open and holds["w" .. n] and "w" .. n or nil) end
    for i, wid in ipairs(live) do
        put(wheel, "ck-next-" .. wid, live[i % #live + 1])
        put(wheel, "ck-prev-" .. wid, live[(i - 2) % #live + 1])
    end
    self.tabs = live
end

function W:Fill()
    if not CK.db then return end
    if InCombatLockdown() then
        self.pending = true
        return
    end
    self.pending = nil
    self:Build()
    local wheel = self.frame
    -- Hold its key to show it, let go to use what the stick aims at (option)
    wheel:SetAttribute("ck-hold", settings().hold and true or nil)
    -- Let the right stick go to use (option)
    wheel:SetAttribute("ck-letgo", W.LetGo() and true or nil)
    self.lists, self.shorts = {}, {}
    local byKind = self:Collect()
    local bandage = function(e) return e.cat == "bandage" and "player" or nil end
    -- The consumables: by kind, 8 a page (bandages on yourself)
    local items = settings().enabled and self:Scan(byKind) or {}
    self.lists.c = paged(entriesOf(items))
    store(wheel, "c", self.lists.c, bandage)
    -- The usable items: 8 a page, quest items first (turned off: Wheels >
    -- Usable items, or the guide)
    local usable = self:ScanUsable()
    self.lists.u = paged(settings().usableEnabled ~= false and usable or {})
    store(wheel, "u", self.lists.u)
    -- The player's own: one page, each slot where it was put
    local MW = CK.MyWheels
    for n = 1, W.MY_MAX do
        local style = MW and MW:Style(n) or "wheel"
        local entries, list = MW and MW:Entries(n) or {}, {}
        if style == "dpad" then
            -- A D-pad wheel: its cross (up, right, down, left), each in its
            -- place, the 4 sections kept
            for i, slot in ipairs(MW.CROSS) do list[i] = entries[slot] end
            list.n = #MW.CROSS
        else
            -- Its filled slots in their order, one after the other: the
            -- wheel has as many sections
            for slot = 1, SEGMENTS do
                if entries[slot] then list[#list + 1] = entries[slot] end
            end
        end
        local own = { [1] = list }
        kindsOf(list)
        -- A mini wheel, a D-pad wheel: its own name ("m3", "d3"), opened by
        -- its button only (its key binding's wheel left empty: opens nothing)
        for wid, kind in pairs({ [tostring(n)] = "wheel", ["m" .. n] = "stick", ["d" .. n] = "dpad" }) do
            local pages = style == kind and own or {}
            store(wheel, wid, pages, bandage)
            self.lists[wid] = pages
        end
    end
    self:FillTabs(byKind, usable, bandage)
    -- The party spells' (their names follow the spell book's ranks), and
    -- where each key's button is
    for _, t in pairs(self.partyToggles) do self:StoreParty(t.ckSpell) end
    self:PlacePartyKeys()
    wheel:SetAttribute("ck-stick", W.AimRight() and stickIndex("Camera", 2) or stickIndex("Movement", 1))
    wheel:SetAttribute("ck-pstick", stickIndex("Camera", 2))
    -- The open wheel emptied: closed
    local open = wheel:GetAttribute("wheel") or "c"
    if wheel:IsShown() and (wheel:GetAttribute("ck-" .. open .. "-total") or 0) == 0 then
        -- (one of the tabbed wheel's: the tab it opens on)
        local first = wheel:GetAttribute("ck-tabbed") and wheel:GetAttribute("ck-tab1")
        if first then
            open = first
            wheel:SetAttribute("wheel", first)
            wheel:SetAttribute("page", 1)
        else
            wheel:Hide()
            ClearOverrideBindings(wheel)
        end
    end
    if wheel:IsShown() then
        local pages = wheel:GetAttribute("ck-" .. open .. "-pages") or 1
        if (wheel:GetAttribute("page") or 1) > pages then wheel:SetAttribute("page", pages) end
    else
        wheel:SetAttribute("page", 1)
    end
    self:ApplyPage()
    self.items = items
    self:Paint()
end

function W:PageItems()
    local wheel = self.frame
    local pages = wheel and self.lists and self.lists[wheel:GetAttribute("wheel") or "c"]
    return pages and pages[wheel:GetAttribute("page") or 1] or {}
end

---------------------------------------------------------------------------
-- An entry: { kind = "item", id, cat } (consumables), or in the player's
-- wheels { kind = "item" | "spell", id } / { kind = "macro", name }
---------------------------------------------------------------------------
function W.EntryName(e)
    if e.kind == "item" then return C_Item.GetItemNameByID(e.id) or ("item:" .. e.id) end
    if e.kind == "spell" then return CK.Mapping.SpellName(e.id) or ("spell:" .. e.id) end
    if isText(e.kind) then return e.name or e.text end
    return e.name
end

function W.EntryIcon(e)
    if e.kind == "item" then return C_Item.GetItemIconByID(e.id) end
    if e.kind == "spell" then
        return C_Spell and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(e.id)
            or (GetSpellTexture and GetSpellTexture(e.id))
    end
    if isText(e.kind) then return e.icon end
    local _, icon = GetMacroInfo(e.name)
    return icon
end

-- What a slot shows the state of: a macro, the spell or item it runs now,
-- as the game resolves it for its own bars (the paddles' P.MacroTarget;
-- asked: a mini wheel's Volley macro showed no cooldown once used), else
-- the slot itself
local function shownEntry(e)
    if e.kind ~= "macro" then return e end
    local ok, kind, id = pcall(CK.Paddles.MacroTarget, e.name)
    id = ok and tonumber(id)
    if id and (kind == "spell" or kind == "item") then return { kind = kind, id = id } end
    return e
end

local function entryCooldown(e)
    if e.kind == "item" then return C_Container.GetItemCooldown(e.id) end
    if e.kind == "spell" then
        local get = C_Spell and C_Spell.GetSpellCooldown or GetSpellCooldown
        local start, duration = get(e.id)
        if type(start) == "table" then return start.startTime, start.duration end
        return start, duration
    end
end
W.EntryCooldown = entryCooldown

-- A value the game keeps secret from addons (spell cooldowns in combat):
-- not to be compared nor handed to a cooldown frame
local function hidden(v) return issecretvalue ~= nil and issecretvalue(v) or false end

-- The global cooldown running now (the game's own spell for it): start,
-- duration; nil when none (or secret)
local GCD_SPELL = 61304
local function globalCooldown()
    local get = C_Spell and C_Spell.GetSpellCooldown or GetSpellCooldown
    if not get then return nil end
    local start, duration = get(GCD_SPELL)
    if type(start) == "table" then start, duration = start.startTime, start.duration end
    if hidden(start) or hidden(duration) then return nil end
    if type(start) == "number" and type(duration) == "number" and duration > 0 then return start, duration end
end
W.GlobalCooldown = globalCooldown

-- A spell's cooldown as the game's own duration object, drawn by the
-- cooldown frame itself (the global cooldown counted in): what an addon can
-- still draw while the values are secret
local function paintDuration(cd, e)
    if not (e.kind == "spell" and C_Spell and C_Spell.GetSpellCooldownDuration and cd.SetCooldownFromDurationObject) then
        return false
    end
    return (pcall(function() cd:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(e.id)) end))
end

-- A slot's cooldown drawn: its own, or the global cooldown when a spell's
-- own is shorter or none (asked: the traps showed none while the game
-- refused them for it, "Le sort n'est pas encore utilisable"). Its values
-- secret (in combat): the game's duration object instead (seen in the
-- taint log: the comparison refused at every paint, no cooldown drawn)
local function paintCooldown(cd, e)
    e = shownEntry(e)
    local ok, secret = pcall(function()
        local start, duration = entryCooldown(e)
        if hidden(start) or hidden(duration) then return true end
        if not (start and duration and duration > 0) then start, duration = nil, nil end
        if e.kind == "spell" then
            local gs, gd = globalCooldown()
            if gs and (not start or start + duration < gs + gd) then start, duration = gs, gd end
        end
        if start then cd:SetCooldown(start, duration) else cd:Clear() end
    end)
    if ok and not secret then return end
    if not paintDuration(cd, e) then pcall(cd.Clear, cd) end
end

-- Whether a slot can be used now: nil (yes); "mana", a spell the game says
-- lacks mana (blue, as on the game's bars; reported: spells greyed in a
-- mini wheel "while I can use them", low on mana); "off", greyed: an item
-- not in the bags (or food in combat), a spell the game says can't be cast
-- now
local function entryState(e, combat)
    e = shownEntry(e)
    if e.kind == "item" then
        local count = C_Item.GetItemCount and C_Item.GetItemCount(e.id) or 0
        return (count == 0 or (combat and OUT_OF_COMBAT[e.cat])) and "off" or nil
    end
    if e.kind == "spell" then
        local usable = C_Spell and C_Spell.IsSpellUsable or IsUsableSpell
        if not usable then return nil end
        local ok, state = pcall(function()
            local can, noMana = usable(e.id)
            if can then return nil end
            return noMana and "mana" or "off"
        end)
        return ok and state or nil
    end
    return nil
end

-- The game's bars' blue for a spell that lacks mana (ActionButton's)
local MANA_BLUE = { 0.5, 0.5, 1 }

-- A slot's icon: greyed ("off"), blue ("mana"), red when too far (the
-- range's red, over the rest)
local function tintIcon(icon, state, far)
    icon:SetDesaturated(state == "off")
    local red = CK.Range and CK.Range.RED or { 0.9, 0.15, 0.15 }
    local c = far and red or (state == "mana" and MANA_BLUE) or nil
    if c then icon:SetVertexColor(c[1], c[2], c[3]) else icon:SetVertexColor(1, 1, 1) end
end

-- A big wheel's slot: its icon, grey and faded when it can't be used
local function paintUsable(seg, item, combat)
    local state = entryState(item, combat)
    tintIcon(seg.slot.icon, state, false)
    seg.slot.icon:SetAlpha(state == "off" and 0.45 or 1)
    seg.caption:SetAlpha(state == "off" and 0.55 or 1)
    return state
end

-- What A does in a wheel: send a phrase, do an emote, use
local function actionWord(e)
    if not (e and isText(e.kind)) then return L.WHEEL_USE end
    return e.emote and L.WHEEL_DO or L.WHEEL_SEND
end

-- The bottom line: the pages (the D-pad's in the tabbed wheel, LB / RB's
-- alone), A or the stick let go, B
local function helpLine(tabbed, page, pages, entry)
    local h = function(key) return CK:GlyphMarkup(key, 16) end
    local parts = {}
    if pages > 1 then
        local text = format(L.WHEEL_PAGE, page, pages)
        parts[1] = tabbed and h("DPAD_LR") .. " " .. text or h("LB") .. " " .. text .. " " .. h("RB")
    end
    if W.LetGo() then
        parts[#parts + 1] = h("RS") .. " " .. L.WHEEL_LETGO
    else
        parts[#parts + 1] = h("A") .. " " .. actionWord(entry)
    end
    parts[#parts + 1] = h("B") .. " " .. L.WHEEL_CLOSE
    return table.concat(parts, "     ")
end

---------------------------------------------------------------------------
-- Drawing: the page's items (icons, counts, cooldowns, grey what can't be
-- used now), where the look puts them (WheelLooks.lua), the one aimed at
-- and its name in the middle
---------------------------------------------------------------------------
function W:Paint()
    if not (self.frame and self.lists) then return end
    local combat = InCombatLockdown()
    local page = self.frame:GetAttribute("page") or 1
    local tabbed = self.frame:GetAttribute("ck-tabbed") and true or false
    self.painted, self.paintedWheel, self.paintedTabs = page, self.frame:GetAttribute("wheel") or "c", tabbed
    -- A party spell's wheel, a mini wheel: drawn by their own frame
    if isParty(self.paintedWheel) then return self:PaintParty() end
    if isMini(self.paintedWheel) then return self:PaintMini() end
    if isDpad(self.paintedWheel) then return self:PaintDpad() end
    if self.pview then self.pview:Hide() end
    self.view:SetAlpha(1)
    local list = self:PageItems()
    local n = math.min(SEGMENTS, #list)
    local wheel, wid = self.frame, self.paintedWheel
    self.paintedCount = n
    CK.WheelLooks:Paint({ wid = wid, list = list, n = n, segments = self.segments,
        title = CK.WheelTabs:WheelName(wid), tabs = tabbed and self.tabs or nil, caption = W.Caption,
        help = helpLine(tabbed, page, wheel:GetAttribute("ck-" .. wid .. "-pages") or 1, list[1]) })
    for i, seg in ipairs(self.segments) do
        local item = i <= n and list[i] or nil
        if item and not CK.WheelLooks.IsSay(item) then
            CK.Paddles.SetIcon(seg.slot.icon, W.EntryIcon(item))
            seg.slot.count:SetText(item.kind == "item" and (C_Item.GetItemCount and C_Item.GetItemCount(item.id) or 0) or "")
            paintUsable(seg, item, combat)
            paintCooldown(seg.slot.cooldown, item)
        end
    end
    -- Not "nothing aimed" (nil): the middle is written, even the first time
    self.aimed = false
    self:Track()
end

function W:Aimed()
    local wheel = self.frame
    local list = self:PageItems()
    local n = math.min(SEGMENTS, #list)
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[wheel:GetAttribute("ck-stick") or 1]
    if n > 0 and stick and stick.len and stick.len > AIM then
        local best, bestDot = nil, -2
        for i = 1, n do
            local x, y = slotDir(i, n)
            local dot = stick.x * x + stick.y * y
            if dot > bestDot then best, bestDot = i, dot end
        end
        return best and list[best] and best or nil
    end
end

function W:Track()
    if not self.frame then return end
    if not self.frame:IsShown() then self.ticked = nil end
    -- A page turned (LB / RB, secure), another wheel's key: draw it
    -- (the same wheel, by its own key or as a tab: not the same drawing)
    if (self.frame:GetAttribute("page") or 1) ~= self.painted
        or (self.frame:GetAttribute("wheel") or "c") ~= self.paintedWheel
        or (self.paintedTabs ~= nil and (self.frame:GetAttribute("ck-tabbed") and true or false) ~= self.paintedTabs) then
        self.ticked = nil
        return self:Paint()
    end
    if isParty(self.paintedWheel) then
        self:RangeParty()
        return self:TrackParty()
    end
    if isMini(self.paintedWheel) then
        self:RangeMini()
        return self:TrackMini()
    end
    -- A D-pad wheel: nothing aimed, only the range
    if isDpad(self.paintedWheel) then return self:RangeMini() end
    self:UsableBig()
    local i = self:Aimed()
    if i == self.aimed then return end
    self.aimed = i
    CK.WheelLooks:Aim(i)
    self:PaintMiddle(i)
    if not i then
        self.ticked = nil
    elseif CK.Vibration and self.frame:IsShown() and i ~= self.ticked then
        self.ticked = i
        CK.Vibration:Fire("wheelTick")
    end
end

-- The middle of a big wheel: what is aimed at and its kind (a phrase in
-- full, and the channel it goes to), or what to do
function W:PaintMiddle(i)
    local Looks = CK.WheelLooks
    local C = CK.ConfigKit.C
    local list = self:PageItems()
    local item = i and list[i]
    local first = item or list[1]
    local say = first and first.kind == "say"
    -- Where a phrase goes, in the chat's colour for it
    local line, lineColor = nil, Looks.WHITE
    if say and CK.Phrases then
        local channel = self.frame:GetAttribute("ck-channel") or W.SayChannel()
        line = format(L.WHEEL_SENT_TO, CK.Phrases:ChannelName(channel))
        lineColor = { CK.Phrases:ChannelColor(channel) }
    end
    if not item then
        local ask = L.WHEEL_NOTHING_ANY
        if first and Looks.IsSay(first) then ask = L.WHEEL_NOTHING_SAY
        elseif first and first.emote then ask = L.WHEEL_NOTHING_EMOTE end
        return Looks:Middle(ask, Looks.YELLOW, line or format(W.LetGo() and L.WHEEL_LETGO_HINT or L.MYWHEEL_NOTHING_HINT, W.StickWords()), lineColor)
    end
    if Looks.IsSay(item) then
        return Looks:Middle(item.text, Looks.YELLOW, line or L.PH_COMMAND, lineColor, true)
    end
    local off = entryState(item, InCombatLockdown()) == "off"
    if item.kind == "item" then
        local count = C_Item.GetItemCount and C_Item.GetItemCount(item.id) or 0
        -- What it does (how many are left: on its slot), else its kind
        line = W.Effect(item.id, item.cat) or format("%s  -  %d", item.cat and L["WHEEL_CAT_" .. item.cat:upper()] or L.WHEEL_KIND_ITEM, count)
        if off and count > 0 and InCombatLockdown() then line = L.WHEEL_NOT_IN_COMBAT end
    elseif item.emote then
        line = L.WHEEL_KIND_EMOTE
    else
        line = item.kind == "spell" and L.WHEEL_KIND_SPELL or L.WHEEL_KIND_MACRO
    end
    Looks:Middle(W.EntryName(item) or "", off and C.help or Looks.YELLOW, line, lineColor)
end

---------------------------------------------------------------------------
-- A party spell's wheel's drawing (its own frame, `pview`)
---------------------------------------------------------------------------
-- A member's health on their portrait (asked): its percentage, rounded up
-- as the game's own frames show it, green when full, yellow at half, red
-- near nothing; dead or offline: said in grey. In combat the game may hide
-- health from addons (secret values): the percentage and its colour are
-- then the game's own work (UnitHealthPercent through curves), handed
-- straight to the text, never read here
local HP_GREEN, HP_YELLOW, HP_RED = { 0.2, 1, 0.2 }, { 1, 0.85, 0.1 }, { 1, 0.15, 0.15 }
local hpCurves
local function healthCurves()
    if hpCurves ~= nil then return hpCurves end
    hpCurves = false
    local util = C_CurveUtil
    if not (util and util.CreateCurve and util.CreateColorCurve and UnitHealthPercent and CreateColor) then return false end
    local ok, curves = pcall(function()
        local linear = Enum and Enum.LuaCurveType and Enum.LuaCurveType.Linear
        -- 0 to 1 as 0 to 100, a half up: "%.0f" then rounds up (1 % while alive)
        local text = util.CreateCurve()
        if linear and text.SetType then text:SetType(linear) end
        text:AddPoint(0, 0.499)
        text:AddPoint(1, 100.499)
        local color = util.CreateColorCurve()
        if linear and color.SetType then color:SetType(linear) end
        color:AddPoint(0, CreateColor(HP_RED[1], HP_RED[2], HP_RED[3]))
        color:AddPoint(0.5, CreateColor(HP_YELLOW[1], HP_YELLOW[2], HP_YELLOW[3]))
        color:AddPoint(1, CreateColor(HP_GREEN[1], HP_GREEN[2], HP_GREEN[3]))
        return { text = text, color = color }
    end)
    hpCurves = ok and curves or false
    return hpCurves
end

-- The colour of a percentage worked out here (no curves: the game shows it)
local function healthColor(pct)
    local from, to, t
    if pct >= 50 then from, to, t = HP_YELLOW, HP_GREEN, (pct - 50) / 50
    else from, to, t = HP_RED, HP_YELLOW, pct / 50 end
    return from[1] + (to[1] - from[1]) * t, from[2] + (to[2] - from[2]) * t, from[3] + (to[3] - from[3]) * t
end

-- (its colour on its own: if the game turned it down, the percentage
-- stays, in white)
local function curveColor(hp, unit, curve)
    hp:SetTextColor(UnitHealthPercent(unit, true, curve):GetRGB())
end

local function paintHealth(seg, unit)
    local hp = seg.hp
    if UnitIsConnected and not UnitIsConnected(unit) then
        hp:SetText(L.PARTY_OFFLINE)
        hp:SetTextColor(0.6, 0.6, 0.6)
    elseif UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit) then
        hp:SetText(L.PARTY_DEAD)
        hp:SetTextColor(0.6, 0.6, 0.6)
    else
        local curves = healthCurves()
        if curves then
            hp:SetFormattedText("%.0f%%", UnitHealthPercent(unit, true, curves.text))
            if not pcall(curveColor, hp, unit, curves.color) then hp:SetTextColor(1, 1, 1) end
        else
            local max = UnitHealthMax(unit)
            if not (max and max > 0) then
                hp:Hide()
                return
            end
            local pct = math.min(100, math.max(0, math.ceil(100 * UnitHealth(unit) / max)))
            hp:SetText(pct .. "%")
            hp:SetTextColor(healthColor(pct))
        end
    end
    hp:Show()
end
W.PaintHealth = paintHealth

-- The ring's curves, one an arc: clear while the health is up to its share,
-- then the health's colour (as the percentage's)
local ringCurves
local function healthRingCurves()
    if ringCurves ~= nil then return ringCurves end
    ringCurves = false
    if not healthCurves() then return false end
    local util = C_CurveUtil
    local ok, list = pcall(function()
        local linear = Enum and Enum.LuaCurveType and Enum.LuaCurveType.Linear
        local function color(x, alpha)
            local r, g, b = healthColor(x * 100)
            return CreateColor(r, g, b, alpha)
        end
        local list = {}
        for n = 1, HP_ARCS do
            local from = (n - 1) / HP_ARCS
            local lit = from + 0.0001
            local c = util.CreateColorCurve()
            if linear and c.SetType then c:SetType(linear) end
            c:AddPoint(0, color(lit, 0))
            if from > 0 then c:AddPoint(from, color(lit, 0)) end
            c:AddPoint(lit, color(lit, 1))
            if lit < 0.5 then c:AddPoint(0.5, color(0.5, 1)) end
            c:AddPoint(1, color(1, 1))
            list[n] = c
        end
        return list
    end)
    ringCurves = ok and list or false
    return ringCurves
end

-- The ring: its arcs lit by the game's curves (the health never read here);
-- dead or offline: a grey track, no arc. Without the curves (an older
-- client): worked out from the health
local function paintRing(seg, unit)
    local ring = seg.ring
    local away = (UnitIsConnected and not UnitIsConnected(unit)) or (UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit))
    local grey = away and 0.35 or 0
    ring.track:SetVertexColor(grey, grey, grey, 0.6)
    if away then
        for _, arc in ipairs(ring.arcs) do arc:SetVertexColor(1, 1, 1, 0) end
    else
        local curves = healthRingCurves()
        if curves then
            for n, arc in ipairs(ring.arcs) do
                arc:SetVertexColor(UnitHealthPercent(unit, true, curves[n]):GetRGBA())
            end
        else
            local max = UnitHealthMax(unit)
            if not (max and max > 0) then
                ring:Hide()
                return
            end
            local pct = math.min(1, math.max(0, UnitHealth(unit) / max))
            local r, g, b = healthColor(pct * 100)
            for n, arc in ipairs(ring.arcs) do
                arc:SetVertexColor(r, g, b, pct > (n - 1) / HP_ARCS and 1 or 0)
            end
        end
    end
    ring:Show()
end
W.PaintRing = paintRing

-- Painted apart: a health the game won't give leaves the member there (the
-- ring and the percentage each on their own)
local function healthOf(seg, unit)
    if not pcall(paintHealth, seg, unit) then seg.hp:Hide() end
    if seg.ring and not pcall(paintRing, seg, unit) then seg.ring:Hide() end
end

-- A member's place: their portrait and name in their class's colour
-- (greyed when dead or offline: a resurrection is cast on them too), their
-- health on the portrait; a member who isn't there: nothing at all
local function paintMember(seg, item)
    local unit = item and item.unit
    local here = unit and UnitExists(unit) and true or false
    seg.slot:SetShown(here)
    seg.label:SetShown(here)
    if not here then
        seg.hp:Hide()
        if seg.ring then seg.ring:Hide() end
        return
    end
    healthOf(seg, unit)
    SetPortraitTexture(seg.slot.icon, unit)
    seg.slot.icon:SetTexCoord(0, 1, 0, 1)
    seg.slot.icon:Show()
    local away = (UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit)) or (UnitIsConnected and not UnitIsConnected(unit))
    seg.slot.icon:SetDesaturated(away and true or false)
    -- The name as the game gives it (never read by our code: it could be one
    -- the game hides from addons in combat)
    seg.label:SetText(UnitName(unit))
    local _, class = UnitClass(unit)
    local color = (class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]) or NORMAL_FONT_COLOR
    if away then color = DISABLED_FONT_COLOR or color end
    if color then seg.label:SetTextColor(color.r, color.g, color.b) end
end

function W:PaintParty()
    local pv = self.pview
    if not pv then return end
    self.view:SetAlpha(0)
    pv:Show()
    -- Drawn on events too while closed: only open does it move or take the
    -- stick's keys. Out of combat, right on its button (it may have moved
    -- since it was set)
    local open = self.frame:IsShown()
    local opener = self.frame:GetAttribute("ck-opener")
    local t = opener and _G[opener]
    if open and t and not InCombatLockdown() then
        self:PlaceParty(t)
        local x, y = t:GetAttribute("ck-ax"), t:GetAttribute("ck-ay")
        if x and y then
            self.frame:ClearAllPoints()
            self.frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
        end
    end
    -- Its stick let go casts: the stick's direction keys on
    if open then self:StickKeys(true) end
    for _, s in ipairs(pv.minis) do s:Hide() end
    for _, g in ipairs(pv.dglyphs) do g:Hide() end
    local list = self:PageItems()
    local spell = list[1]
    CK.Paddles.SetIcon(pv.center.icon, spell and W.EntryIcon(spell))
    if spell then paintCooldown(pv.center.cooldown, spell) else pv.center.cooldown:Clear() end
    for i, seg in ipairs(pv.members) do
        local ok = pcall(paintMember, seg, list[i])
        if not ok then
            seg.slot:Hide()
            seg.label:Hide()
            if seg.ring then seg.ring:Hide() end
        end
    end
    self:RangeParty(true)
    local h = function(key) return CK:GlyphMarkup(key, 14) end
    pv.help:SetText(format("%s %s   %s %s", h("RS"), L.PARTY_CAST, h("B"), L.WHEEL_CLOSE))
    -- Not "nothing aimed" (nil): the banner is written, even the first time
    self.aimed = false
    self:TrackParty()
end

-- Too far for the spell: the game's answer for that spell on that member,
-- else whether the member is in the party's range (40 yards); you never.
-- Nil when the game doesn't tell (or hides it)
function W.OutOfRange(spellID, unit)
    if unit == "player" then return false end
    local ok, far = pcall(function()
        local check = C_Spell and C_Spell.IsSpellInRange
        local inRange = check and check(spellID, unit)
        if inRange ~= nil then return inRange == false end
        if UnitInRange then
            local near, checked = UnitInRange(unit)
            if checked then return not near end
        end
        return nil
    end)
    if ok then return far end
    return nil
end

-- Each member there too far for the spell: their portrait in red (the
-- range's red), checked five times a second while the wheel is open; their
-- health with it
local RANGE_EVERY = 0.2
function W:RangeParty(now)
    local pv = self.pview
    if not pv then return end
    local t = GetTime()
    if not now and self.rangedAt and t - self.rangedAt < RANGE_EVERY then return end
    self.rangedAt = t
    local red = CK.Range and CK.Range.RED or { 0.9, 0.15, 0.15 }
    local list = self:PageItems()
    for i, seg in ipairs(pv.members) do
        local item = list[i]
        if item and seg.slot:IsShown() then
            healthOf(seg, item.unit)
            local far = W.OutOfRange(item.id, item.unit)
            seg.far = far and true or false
            if far then
                seg.slot.icon:SetVertexColor(red[1], red[2], red[3])
            else
                seg.slot.icon:SetVertexColor(1, 1, 1)
            end
        end
    end
end

-- The member the right stick points at (past half its course): the nearest
-- one there, as the secure code picks
function W:AimedParty()
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[aimStick(self.frame)]
    if not (stick and stick.len and stick.len > AIM) then return nil end
    local list = self:PageItems()
    local best, bestDot
    for i, d in ipairs(PARTY_DIRS) do
        local item = list[i]
        if item and UnitExists(item.unit) then
            local dot = stick.x * d[1] + stick.y * d[2]
            if not bestDot or dot > bestDot then best, bestDot = i, dot end
        end
    end
    return best
end

function W:TrackParty()
    local pv = self.pview
    local i = self:AimedParty()
    if i == self.aimed then return end
    self.aimed = i
    local list = self:PageItems()
    local item = i and list[i]
    for j, seg in ipairs(pv.members) do seg.slot.pressed:SetShown(j == i) end
    pv.indicator:SetShown(item ~= nil)
    pv.arrow:SetShown(item ~= nil)
    pv.name:SetText(list[1] and W.EntryName(list[1]) or "")
    if not item then
        self.ticked = nil
        pv.count:SetText(L.PARTY_HINT)
        return
    end
    -- Turned to the member, as the game's flyouts turn theirs (angles
    -- clockwise from the top)
    local a = math.pi + (i - 1) * 2 * math.pi / #PARTY_DIRS
    pv.indicator:SetRotation(math.pi - a)
    pv.arrow:SetRotation(math.pi / 2 - a)
    pv.arrow:ClearAllPoints()
    pv.arrow:SetPoint("CENTER", pv, "CENTER", 38 * PARTY_DIRS[i][1], 38 * PARTY_DIRS[i][2])
    pv.count:SetText(UnitName(item.unit))
    if CK.Vibration and self.frame:IsShown() and i ~= self.ticked then
        self.ticked = i
        CK.Vibration:Fire("wheelTick")
    end
end

---------------------------------------------------------------------------
-- A mini wheel's drawing (asked: like the game's flyouts, the hunter's
-- aspects): the party spells' frame, its round base and pointer, the
-- wheel's picture in the middle, its slots around it (as many sections as
-- it holds, from the top, clockwise, as the secure code aims them), each
-- with its cooldown, count, greyed when it can't be used, red when the
-- target is too far for its spell
---------------------------------------------------------------------------
local function miniCount(list) return math.min(SEGMENTS, #list) end

-- A mini or D-pad wheel's base: shown on its button (out of combat: the
-- secure code put it there in combat), no member drawn, the wheel's
-- picture in the middle
function W:PaintSmallBase()
    local pv = self.pview
    self.view:SetAlpha(0)
    pv:Show()
    local opener = self.frame:GetAttribute("ck-opener")
    local t = opener and _G[opener]
    if self.frame:IsShown() and t and not InCombatLockdown() then
        self:PlaceParty(t)
        local x, y = t:GetAttribute("ck-ax"), t:GetAttribute("ck-ay")
        if x and y then
            self.frame:ClearAllPoints()
            self.frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
        end
    end
    for _, seg in ipairs(pv.members) do
        seg.slot:Hide()
        seg.label:Hide()
        seg.hp:Hide()
        if seg.ring then seg.ring:Hide() end
    end
    local id = tonumber((self.paintedWheel or ""):sub(2))
    CK.Paddles.SetIcon(pv.center.icon, id and CK.MyWheels and CK.MyWheels:Icon(id))
    pv.center.cooldown:Clear()
end

-- One of its slots: the item at section `i` of `n`, or hidden
local function paintSmallSlot(s, item, i, n, combat)
    s:SetShown(item ~= nil)
    if not item then return end
    local x, y = slotDir(i, n)
    s:ClearAllPoints()
    s:SetPoint("CENTER", W.pview, "CENTER", PARTY_RADIUS * x, PARTY_RADIUS * y)
    CK.Paddles.SetIcon(s.icon, W.EntryIcon(item))
    s.count:SetText(item.kind == "item" and (C_Item.GetItemCount and C_Item.GetItemCount(item.id) or 0) or "")
    tintIcon(s.icon, entryState(item, combat), false)
    s.pressed:Hide()
    paintCooldown(s.cooldown, item)
end

function W:PaintMini()
    local pv = self.pview
    if not pv then return end
    self:PaintSmallBase()
    -- Its stick let go uses: the stick's direction keys on
    if self.frame:IsShown() then self:StickKeys(true) end
    for _, g in ipairs(pv.dglyphs) do g:Hide() end
    local combat = InCombatLockdown()
    local list = self:PageItems()
    local n = miniCount(list)
    for i, s in ipairs(pv.minis) do paintSmallSlot(s, i <= n and list[i] or nil, i, n, combat) end
    self:RangeMini(true)
    local h = function(key) return CK:GlyphMarkup(key, 14) end
    pv.help:SetText(format("%s %s   %s %s", h("RS"), L.MINI_USE, h("B"), L.WHEEL_CLOSE))
    -- Not "nothing aimed" (nil): the banner is written, even the first time
    self.aimed = false
    self:TrackMini()
end

-- A D-pad wheel's drawing: the mini wheel's, its 4 slots in a cross (each
-- in its place, an empty one not shown), each direction's glyph outside
-- it; nothing aimed (a direction uses at once)
function W:PaintDpad()
    local pv = self.pview
    if not pv then return end
    self:PaintSmallBase()
    pv.indicator:Hide()
    pv.arrow:Hide()
    local combat = InCombatLockdown()
    local list = self:PageItems()
    local n = #DPAD_GLYPHS
    for i, s in ipairs(pv.minis) do
        local item = i <= n and list[i] or nil
        paintSmallSlot(s, item, i, n, combat)
        local g = pv.dglyphs[i]
        if g then
            g:SetText(CK:GlyphMarkup(DPAD_GLYPHS[i], 20))
            g:SetShown(item ~= nil)
        end
    end
    self:RangeMini(true)
    local id = tonumber((self.paintedWheel or ""):sub(2))
    pv.name:SetText(id and CK.MyWheels and CK.MyWheels:Name(id) or "")
    pv.count:SetText(L.DPAD_HINT)
    local h = function(key) return CK:GlyphMarkup(key, 14) end
    pv.help:SetText(format("%s %s   %s %s", h("DPAD"), L.DPAD_USE, h("B"), L.WHEEL_CLOSE))
    self.aimed, self.ticked = nil, nil
end

-- Its spells too far for the target: in the range's red (five times a
-- second while it is open)
function W:RangeMini(now)
    local pv = self.pview
    if not pv then return end
    local t = GetTime()
    if not now and self.rangedAt and t - self.rangedAt < RANGE_EVERY then return end
    self.rangedAt = t
    local combat = InCombatLockdown()
    local list = self:PageItems()
    for i, s in ipairs(pv.minis) do
        local item = list[i]
        if item and s:IsShown() then
            local far = false
            local what = shownEntry(item)
            if what.kind == "spell" and UnitExists("target") then
                local ok, inRange = pcall(function()
                    return C_Spell and C_Spell.IsSpellInRange and C_Spell.IsSpellInRange(what.id, "target")
                end)
                far = ok and inRange == false
            end
            -- (whether it can be used, again: the mana back, blue no more)
            tintIcon(s.icon, entryState(item, combat), far)
        end
    end
end

-- A big wheel's sections: whether each can be used, again while it is
-- open, five times a second (the mana back: blue no more)
function W:UsableBig(now)
    local t = GetTime()
    if not now and self.usableAt and t - self.usableAt < RANGE_EVERY then return end
    self.usableAt = t
    local combat = InCombatLockdown()
    local list = self:PageItems()
    for i, seg in ipairs(self.segments or {}) do
        local item = list[i]
        if item and seg.slot:IsShown() then paintUsable(seg, item, combat) end
    end
end

-- The slot the right stick points at (past half its course), as the secure
-- code picks
function W:AimedMini()
    local state = C_GamePad and C_GamePad.GetDeviceMappedState and C_GamePad.GetDeviceMappedState()
    local stick = state and state.sticks and state.sticks[aimStick(self.frame)]
    if not (stick and stick.len and stick.len > AIM) then return nil end
    local list = self:PageItems()
    local n = miniCount(list)
    local best, bestDot
    for i = 1, n do
        if list[i] then
            local x, y = slotDir(i, n)
            local dot = stick.x * x + stick.y * y
            if not bestDot or dot > bestDot then best, bestDot = i, dot end
        end
    end
    return best
end

function W:TrackMini()
    local pv = self.pview
    local i = self:AimedMini()
    if i == self.aimed then return end
    self.aimed = i
    local list = self:PageItems()
    local item = i and list[i]
    for j, s in ipairs(pv.minis) do s.pressed:SetShown(j == i) end
    pv.indicator:SetShown(item ~= nil)
    pv.arrow:SetShown(item ~= nil)
    local id = tonumber((self.paintedWheel or ""):sub(2))
    if not item then
        self.ticked = nil
        pv.name:SetText(id and CK.MyWheels and CK.MyWheels:Name(id) or "")
        pv.count:SetText(L.MINI_HINT)
        return
    end
    pv.name:SetText(W.EntryName(item) or "")
    pv.count:SetText(id and CK.MyWheels and CK.MyWheels:Name(id) or "")
    -- Turned to the slot, as the game's flyouts turn theirs (angles
    -- clockwise from the top)
    local a = slotAngle(i, miniCount(list))
    pv.indicator:SetRotation(math.pi - a)
    pv.arrow:SetRotation(math.pi / 2 - a)
    pv.arrow:ClearAllPoints()
    pv.arrow:SetPoint("CENTER", pv, "CENTER", 38 * math.sin(a), 38 * math.cos(a))
    if CK.Vibration and self.frame:IsShown() and i ~= self.ticked then
        self.ticked = i
        CK.Vibration:Fire("wheelTick")
    end
end

---------------------------------------------------------------------------
-- Its place: the middle of the screen, or where it was put (the mouse while
-- unlocked, or the D-pad from the Wheel tab; out of combat)
---------------------------------------------------------------------------
function W:Place()
    local pos = settings().pos
    local wheel = self.frame
    wheel:ClearAllPoints()
    if type(pos) == "table" and pos.point then
        wheel:SetPoint(pos.point, UIParent, pos.point, pos.x, pos.y)
    else
        wheel:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end
    self:NoteHome()
end

-- Where the wheels go, for the secure code: a party spell's wheel opened on
-- its button, the next other wheel goes back there
function W:NoteHome()
    local wheel = self.frame
    local point, _, _, x, y = wheel:GetPoint(1)
    wheel:SetAttribute("ck-home-p", point or "CENTER")
    wheel:SetAttribute("ck-home-x", x or 0)
    wheel:SetAttribute("ck-home-y", y or 0)
end

-- Back where the wheels go, its size back (out of combat)
function W:Unmove()
    local wheel = self.frame
    if not (wheel and wheel:GetAttribute("ck-moved")) or InCombatLockdown() then return end
    wheel:SetSize(WHEEL_SIZE, 600)
    wheel:SetAttribute("ck-moved", nil)
    self:Place()
end

function W:SavePosition()
    local point, _, _, x, y = self.frame:GetPoint(1)
    settings().pos = { point = point, x = math.floor(x + 0.5), y = math.floor(y + 0.5) }
    self:NoteHome()
end

function W:ResetPosition()
    settings().pos = nil
    if self.frame and not InCombatLockdown() then self:Place() end
end

local MOVES = { UP = { 0, 1 }, DOWN = { 0, -1 }, LEFT = { -1, 0 }, RIGHT = { 1, 0 } }

function W:StartPlacement()
    if InCombatLockdown() then return end
    self:Build()
    self:Unmove()
    self.moving = true
    -- Where it was: B puts it back
    self.placeFrom = settings().pos
    if not self.banner then
        local banner = CK.NewFrame("Frame", nil, UIParent)
        banner:SetSize(560, 58)
        banner:SetPoint("TOP", 0, -90)
        banner:SetFrameStrata("FULLSCREEN_DIALOG")
        CK.Config.panel(banner)
        banner.title = CK.UIKit.text(banner, 14)
        banner.title:SetPoint("TOP", 0, -10)
        banner.title:SetTextColor(unpack(CK.UIKit.C.gold))
        banner.title:SetText(L.WHEEL_MOVE)
        banner.help = CK.UIKit.text(banner, 11)
        banner.help:SetPoint("BOTTOM", 0, 10)
        banner.help:SetTextColor(unpack(CK.UIKit.C.btn))
        self.banner = banner
    end
    local g = function(key) return CK:GlyphMarkup(key, 16) end
    self.banner.help:SetText(table.concat({
        g("DPAD_UP") .. " " .. L.MAP_P_MOVE, g("X") .. " " .. L.PLACE_P_RESET, g("A") .. " " .. L.PLACE_P_DONE,
        g("B") .. " " .. L.PLACE_P_CANCEL,
    }, "    "))
    self.banner:Show()
    self.frame:Show()
end

function W:StopPlacement()
    if not self.moving then return end
    self.moving = false
    if self.banner then self.banner:Hide() end
    if not InCombatLockdown() then
        self.frame:Hide()
        ClearOverrideBindings(self.frame)
    end
end

function W:PlacementPress(name)
    if InCombatLockdown() then return end
    if MOVES[name] then
        local point, _, _, x, y = self.frame:GetPoint(1)
        self.frame:ClearAllPoints()
        self.frame:SetPoint(point, UIParent, point, x + MOVES[name][1] * 10, y + MOVES[name][2] * 10)
        self:SavePosition()
    elseif name == "X" then
        self:ResetPosition()
    elseif name == "A" or name == "B" then
        if name == "B" then
            settings().pos = self.placeFrom
            self:Place()
        end
        self:StopPlacement()
        CK.Config:EndPlacement()
        if name == "A" then CK.Config:Toast(L.TOAST_POS_SAVED) end
    end
end

---------------------------------------------------------------------------
-- Game settings earlier versions changed, given back as they were: the
-- stick direction keys (GamePadStickAxisButtons: kept on, they broke the
-- game's own stick wheels) and the camera speeds
---------------------------------------------------------------------------
local function setCVar(name, value)
    local set = C_CVar and C_CVar.SetCVar or SetCVar
    return pcall(set, name, value)
end

-- A party spell's wheel (or a mini wheel) open now
function W:PartyOpen()
    local wheel = self.frame
    return wheel and wheel:IsShown() and isSmall(wheel:GetAttribute("wheel")) or false
end

-- The game's stick direction keys (GamePadStickAxisButtons), for a party
-- spell's wheel (letting the stick go casts): on while one is open, and for
-- a whole fight when a party spell is on a button (the game refuses the
-- setting in combat: turned on as the fight starts); the player's own
-- value given back after. The other wheels let go to use (option): on
-- while the option is. Kept on, they close the game's own flyouts as
-- soon as their stick moves: FlyoutKeys below keeps them from it.
function W:StickKeys(on)
    if InCombatLockdown() then return end
    local s = settings()
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    local ok, current = pcall(get, "GamePadStickAxisButtons")
    if not ok or current == nil then return end
    if on then
        if tostring(current) ~= "1" then
            if s.stickButtonsWas == nil then s.stickButtonsWas = tostring(current) end
            setCVar("GamePadStickAxisButtons", "1")
        end
    elseif s.stickButtonsWas ~= nil then
        setCVar("GamePadStickAxisButtons", s.stickButtonsWas)
        s.stickButtonsWas = nil
    end
    self:FlyoutKeys()
end

-- The game's flyouts (spells such as the hunter's aspects, the pet's): they
-- close on any button, the stick's direction keys too. While those keys are
-- on by us, the flyout is told not to listen to the buttons: the stick aims,
-- every button does its usual job. (A frame of ours above them kept the
-- stick's keys away before. The game gives a listening frame every button
-- and passes none on, whatever its handler returns, unless the frame has
-- SetPropagateKeyboardInput(true), refused in combat: reported, no button
-- worked while a flyout was open, not even Start.)
local FLYOUTS = { "GamepadSpellFlyout", "GamepadPetActionFlyout", "GamepadPetSpellFlyout" }

-- B, which closed them too, is bound to a key of ours meanwhile: it presses
-- the button the flyout came from again, as the game closes it (hidden any
-- other way, the game would still think it open). All in a secure snippet
-- as the flyout shows, after the game's own code: in combat too.
-- As it shows, its parent is that button; the game then swaps the two (and
-- may tell of the show again): its name kept.
-- The two class buttons (LB + LT, RB + RT) only get the press: the game
-- releases them itself, and a release of ours with both still held would
-- open the flyout again.
local FLYOUT_SHOWN = [[
    local on = owner:GetAttribute("ck-on")
    self:EnableGamePadButton(not on)
    local from = self:GetParent()
    local name = from and from:GetName()
    if name and name ~= "UIParent" then owner:SetAttribute("ck-opener", name) end
    name = owner:GetAttribute("ck-opener")
    if not (name and on) then return end
    local press = "/click " .. name .. " LeftButton true"
    if not strfind(name, "ClassAction") then
        press = press .. "\n/click " .. name .. " LeftButton false"
    end
    owner:SetAttribute("macrotext", press)
    for prefix in gmatch(owner:GetAttribute("ck-prefixes"), "([^,]*),") do
        owner:SetBindingClick(true, prefix .. "PAD2", "ControllerKeyboardFlyoutClose", "LeftButton")
    end
]]
local FLYOUT_HIDDEN = "owner:ClearBindings()"

-- Out of combat only (the stick's keys change only then)
function W:FlyoutKeys()
    if InCombatLockdown() then return end
    local on = settings().stickButtonsWas ~= nil
    local key = self.flyoutKey
    if not key then
        if not on then return end
        key = CK.NewFrame("Button", "ControllerKeyboardFlyoutClose", UIParent, "SecureActionButtonTemplate")
        key:RegisterForClicks("AnyDown")
        key:SetAttribute("useOnKeyDown", true)
        key:SetAttribute("type", "macro")
        key:SetAttribute("ck-prefixes", PREFIXES)
        key:Hide()
        key.wrapped = {}
        self.flyoutKey = key
    end
    if on then
        for _, name in ipairs(FLYOUTS) do
            local f = _G[name]
            if f and f.IsProtected and f:IsProtected() and not key.wrapped[name] then
                key.wrapped[name] = true
                SecureHandlerWrapScript(f, "OnShow", key, "return nil, true", FLYOUT_SHOWN)
                SecureHandlerWrapScript(f, "OnHide", key, FLYOUT_HIDDEN)
            end
        end
    end
    key:SetAttribute("ck-on", on and true or nil)
end

-- A party spell on a button (this character's, its profile in use)
function W:PartyBound()
    local M = CK.Mapping
    if M and M.HasPartySpells and M:HasPartySpells() then return true end
    -- A mini wheel on a button: let go to use too, in combat
    return CK.MyWheels and CK.MyWheels.MiniBound and CK.MyWheels:MiniBound() or false
end

-- The stick's direction keys on while a party spell is on a button: on
-- only as its wheel opened, the game took a second to send them (reported:
-- the stick had to stay on the portrait a second); the player's value back
-- when none is left, and at logout (on again at the next login)
function W:SyncStickKeys()
    if InCombatLockdown() then return end
    self:StickKeys(self:PartyOpen() or self:PartyBound() or W.LetGo())
end

-- The same, set again for good: at a login the game may load its own
-- settings, or find the controller, after ours was set (reported: letting
-- the stick go did nothing after each login, until a /reload). Off then on:
-- the same value set twice may be ignored. In combat: once it ends
function W:RenewStickKeys()
    if InCombatLockdown() then
        self.renewStick = true
        return
    end
    self.renewStick = nil
    local s = settings()
    if s.stickButtonsWas ~= nil and (self:PartyOpen() or self:PartyBound() or W.LetGo()) then
        setCVar("GamePadStickAxisButtons", "0")
    end
    self:SyncStickKeys()
end

function W:RestoreSettings()
    if InCombatLockdown() then return end
    local s = settings()
    -- (kept while a party spell's wheel is open, or one is on a button, or
    -- the wheels are let go to use)
    if s.stickButtonsWas ~= nil and not self:PartyOpen() and not self:PartyBound() and not W.LetGo() then
        setCVar("GamePadStickAxisButtons", s.stickButtonsWas)
        s.stickButtonsWas = nil
    end
    if s.camera then
        for cvar, value in pairs(s.camera) do setCVar(cvar, value) end
        s.camera = nil
    end
    self:FlyoutKeys()
end

-- The action the Gamepad tab puts on an input ("wheel:consumables",
-- "wheel:3", "wheel:party:2061"): its key opens that wheel. `comboId`: that
-- input and layer ("UP:LT")
function W:Toggle(which, comboId)
    -- The quick phrases window, given like a wheel (Phrases.lua)
    if which == "phrases" and CK.Phrases then return CK.Phrases:ToggleButton() end
    -- A party spell ("party:<spell ID>"): its small wheel, on that button
    local spell = type(which) == "string" and tonumber(which:match("^party:(%d+)$"))
    if spell then return self:PartyToggle(spell, comboId) end
    self:Build()
    if which == "usable" then return self:OwnToggle(self.usableToggle, comboId) end
    if which == "tabs" then return self:OwnToggle(self.tabsToggle, comboId) end
    local n = tonumber(which)
    -- A mini wheel, a D-pad wheel: its own key, on that button
    if n and CK.MyWheels and CK.MyWheels:Style(n) ~= "wheel" then return self:MiniToggle(n, comboId) end
    return self:OwnToggle(n and self.myToggles[n] or self.toggle, comboId)
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
function W:Init()
    self:RestoreSettings()
    self:BuildSeated()
    -- In combat (a /reload there) the game would block their setup: made
    -- when it ends (Fill waits for it)
    if not InCombatLockdown() then self:Build() end
    local f = CreateFrame("Frame")
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED", "PLAYER_LEVEL_UP",
        "PLAYER_REGEN_DISABLED", "BAG_UPDATE_COOLDOWN", "GET_ITEM_INFO_RECEIVED", "SPELLS_CHANGED", "UPDATE_MACROS",
        "SPELL_UPDATE_COOLDOWN", "GROUP_ROSTER_UPDATE", "PLAYER_LOGOUT", "UI_ERROR_MESSAGE",
        "VARIABLES_LOADED", "GAME_PAD_CONNECTED" }) do
        pcall(f.RegisterEvent, f, event)
    end
    local queued
    f:SetScript("OnEvent", function(_, event, ...)
        -- For /ec wheel: the game refusing what a wheel just used (too far,
        -- out of sight, a stronger buff, a trap in combat, not ready...)
        if event == "UI_ERROR_MESSAGE" then
            if W.castAt and GetTime() - W.castAt < 1.5 then
                local _, message = ...
                W:Log("the game: " .. tostring(message))
            end
            return
        end
        if event == "VARIABLES_LOADED" or event == "GAME_PAD_CONNECTED" then
            C_Timer.After(0.5, function() W:RenewStickKeys() end)
            return
        end
        if event == "PLAYER_ENTERING_WORLD" then C_Timer.After(2, function() W:RenewStickKeys() end) end
        -- The party changed while a party spell's wheel is open: its members
        -- drawn again (their buttons too, out of combat)
        -- (and a wheel of phrases: the channel they go to)
        if event == "GROUP_ROSTER_UPDATE" then
            local wheel = W.frame
            local open = wheel and wheel:GetAttribute("wheel")
            if wheel and wheel:IsShown() and (isParty(open) or isTalk(open)) then
                if not InCombatLockdown() then W:ApplyPage() end
                W:Paint()
            end
            return
        end
        -- Combat starts: each party spell's key opens on its button as it is
        -- now; with a party spell on a button, the stick's direction keys on
        -- for the fight (the game refuses the setting in combat)
        if event == "PLAYER_REGEN_DISABLED" then
            W:PlacePartyKeys()
            if W:PartyBound() or W.LetGo() then W:StickKeys(true) end
        end
        if event == "PLAYER_REGEN_DISABLED" or event == "BAG_UPDATE_COOLDOWN" or event == "SPELL_UPDATE_COOLDOWN" then
            W:Paint()
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            W:RestoreSettings()
            if W.renewStick then W:RenewStickKeys() end
        end
        if event == "PLAYER_LOGOUT" then
            W:StickKeys(false)
            return
        end
        if event == "PLAYER_REGEN_ENABLED" and not W.pending then
            W:Paint()
            return
        end
        if queued then return end
        queued = true
        C_Timer.After(0.2, function()
            queued = false
            if InCombatLockdown() then
                W.pending = true
                W:Paint()
            else
                W:Fill()
            end
        end)
    end)
    self:Fill()
end
