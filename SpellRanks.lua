local _, CK = ...

-- Highest ranks (asked: "a button in the spellbook: replace my spells with
-- the highest rank"). One press, the addon's button at the bottom of the
-- game's spellbook, or /ec ranks: each spell of a lower rank the character
-- has placed becomes the highest rank it knows. Where: the game's action slots (every gamepad bar page, the
-- stance bars), the addon's buttons, paddles, replaced buttons, wheels and
-- party spells, in every profile of the character. Never by itself: a lower
-- rank kept on purpose (its mana) stays until the button is pressed.
--
-- The game's spellbook lists every rank ("Rang 2", checked in game), each
-- its own spell ID, not in the ranks' order (Distracting Shot: rank 1 is
-- 20736, rank 2 14274): the rank's number decides, or the game's own word
-- on a lower rank (IsSpellBookItemLowRank).
--
-- The rank's text is loaded apart by the game, empty until then ("may be
-- empty if spell's data isn't loaded yet", its doc). Read too early, a spell
-- had no rank and was skipped (reported: the button always said "already at
-- their highest rank", lower ranks still on the paddles and wheels): the
-- press has the spells loaded first, and says what it couldn't read or move.
local R = {}
CK.SpellRanks = R

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

-- "Rang 3" -> 3; nil without a number
local function rankNumber(text)
    text = plain(text)
    return type(text) == "string" and tonumber(text:match("(%d+)")) or nil
end

local function subtext(id)
    local get = C_Spell and C_Spell.GetSpellSubtext or GetSpellSubtext
    if not get then return nil end
    local ok, text = pcall(get, id)
    return ok and plain(text) or nil
end

local function spellName(id)
    local get = C_Spell and C_Spell.GetSpellName
    if not get then return nil end
    local ok, name = pcall(get, id)
    name = ok and plain(name)
    return type(name) == "string" and name ~= "" and name or nil
end

-- A spell's text loaded by the game (a client that can't tell: yes; a spell
-- no longer in the game never would be: nothing to wait for)
local function loaded(id)
    local cached = C_Spell and C_Spell.IsSpellDataCached
    if not cached then return true end
    local ok, yes = pcall(cached, id)
    if not ok or plain(yes) ~= false then return true end
    local exists = C_Spell.DoesSpellExist
    local told, is = pcall(exists or error, id)
    return told and plain(is) == false
end

-- The character's spells: by ID, the name, rank number and rank text (nil
-- when there is none, or not loaded) and whether the game says it is a
-- lower rank of one known; by name, the highest rank learned
function R:Book()
    local SB = C_SpellBook
    local book = { best = {}, byId = {}, list = {} }
    if not (SB and SB.GetNumSpellBookSkillLines and SB.GetSpellBookSkillLineInfo and SB.GetSpellBookItemInfo) then
        return book
    end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local SPELL = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Spell or 1
    -- The names with a lower rank, the game says
    local ranked = {}
    for line = 1, SB.GetNumSpellBookSkillLines() or 0 do
        local info = SB.GetSpellBookSkillLineInfo(line)
        if type(info) == "table" and info.itemIndexOffset and info.numSpellBookItems then
            for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local ok, item = pcall(SB.GetSpellBookItemInfo, i, bank)
                -- (learned ranks only: a future one is listed too)
                if ok and type(item) == "table" and plain(item.itemType) == SPELL then
                    local id, name = plain(item.spellID), plain(item.name)
                    if type(id) == "number" and type(name) == "string" then
                        local low
                        if SB.IsSpellBookItemLowRank then
                            local told, is = pcall(SB.IsSpellBookItemLowRank, i, bank)
                            if told then low = plain(is) end
                        end
                        local rank = rankNumber(item.subName)
                        local e = { id = id, name = name, rank = rank, text = rank and plain(item.subName), low = low }
                        book.byId[id] = e
                        book.list[#book.list + 1] = e
                        if low then ranked[name] = true end
                    end
                end
            end
        end
    end
    for _, e in ipairs(book.list) do
        -- One the game calls a lower rank is never the highest. A spell with
        -- no rank at all isn't in it, but for the game's word on its others
        local candidate = not e.low and (e.rank or ranked[e.name])
        local best = book.best[e.name]
        if candidate and (not best or (e.rank or 0) > (best.rank or 0)) then book.best[e.name] = e end
    end
    return book
end

-- A spell's highest rank learned, when higher than its own: its ID, then
-- its rank's text and the old one's ("Rang 4", "Rang 1"); nil otherwise
function R.Higher(book, id)
    if type(id) ~= "number" then return nil end
    local own = book.byId[id]
    local name = own and own.name or spellName(id)
    local best = name and book.best[name]
    if not best or best.id == id then return nil end
    local text = own and own.text or subtext(id)
    if not (own and own.low) then
        local rank = own and own.rank or rankNumber(text)
        if not rank or not best.rank or best.rank <= rank then return nil end
    end
    return best.id, best.text, text, name
end

-- Nothing to tell a spell's rank by: its text (or its highest rank's) not
-- loaded, the game's word on it not given
function R.Unsure(book, id)
    if type(id) ~= "number" then return false end
    local own = book.byId[id]
    if own and own.low ~= nil then return false end
    if not loaded(id) then return true end
    local best = book.best[own and own.name or spellName(id) or ""]
    return best ~= nil and not best.rank and not loaded(best.id)
end

---------------------------------------------------------------------------
-- The press
---------------------------------------------------------------------------
local MAX_SLOT = 180
-- The spells' texts waited for: every WAIT seconds, TRIES times at most
local WAIT, TRIES = 0.2, 15

-- A slot the game keeps for itself (Mapping.lua): left alone
local function kept(slot)
    return CK.Mapping and CK.Mapping.SlotKept and CK.Mapping:SlotKept(slot) ~= nil
end

-- The game's action slots: every one the bars may show, the gamepad bar's
-- pages and the stance bars included
local function actionSlots()
    local list, seen = {}, {}
    local function add(slot)
        if type(slot) == "number" and slot > 0 and not seen[slot] then
            seen[slot] = true
            list[#list + 1] = slot
        end
    end
    for slot = 1, MAX_SLOT do add(slot) end
    local Slots = CK.Profiles and CK.Profiles.Slots
    if Slots and Slots.List then
        local ok, more = pcall(Slots.List, Slots)
        for _, slot in ipairs(ok and type(more) == "table" and more or {}) do add(slot) end
    end
    return list
end

-- A spell put in a slot (out of combat); true when it is there
local function place(slot, id)
    ClearCursor()
    local pickup = C_Spell and C_Spell.PickupSpell or PickupSpell
    if not (pickup and pcall(pickup, id)) or not GetCursorInfo() then
        ClearCursor()
        return false
    end
    PlaceAction(slot)
    ClearCursor()
    local kind, now = GetActionInfo(slot)
    return kind == "spell" and now == id
end

-- Every spell the character has placed, one by one: find(id) gives the ID
-- to put there instead (nil: left as it is), moved(id) is told once it is
-- there, failed(id) when the game refused it. True when something of the
-- addon's changed
local function walk(find, moved, failed)
    -- The game's slots
    for _, slot in ipairs(actionSlots()) do
        local kind, id = GetActionInfo(slot)
        if kind == "spell" and not kept(slot) then
            local new = find(id)
            if new then
                if place(slot, new) then moved(id) else failed(id) end
            end
        end
    end
    local changed = false
    -- An action of the addon's: "spell:ID" or "wheel:party:ID"
    local function assigned(t)
        if type(t) ~= "table" then return end
        for k, v in pairs(t) do
            if type(v) == "string" then
                local prefix, id = v:match("^(spell:)(%d+)$")
                if not prefix then prefix, id = v:match("^(wheel:party:)(%d+)$") end
                id = tonumber(id)
                local new = id and find(id)
                if new then
                    t[k] = prefix .. new
                    changed = true
                    moved(id)
                end
            end
        end
    end
    local function wheels(w)
        local list = type(w) == "table" and w.list
        for _, wheel in ipairs(type(list) == "table" and list or {}) do
            if type(wheel) == "table" then assigned(wheel.slots) end
        end
    end
    -- A profile's record of the game's slots ({ t = "spell", id }); the one
    -- in use mirrors the slots above: told only for the others
    local function record(r, tell)
        if type(r) ~= "table" then return end
        for _, v in pairs(r) do
            if type(v) == "table" and v.t == "spell" then
                local id = v.id
                local new = find(id)
                if new then
                    v.id = new
                    if tell then moved(id) end
                end
            end
        end
    end
    -- The addon's: the settings in use (the profile in use's tables), then
    -- the character's other profiles
    local s = CK.db.settings
    assigned(s.mapping)
    assigned(s.replaced)
    wheels(s.myWheels)
    local Pr = CK.Profiles
    local p = Pr and Pr.Profile and Pr:Profile()
    if p then
        record(p.data and p.data.slots)
        for _, set in ipairs(type(p.sets) == "table" and p.sets or {}) do
            local data = type(set) == "table" and set.data
            if type(data) == "table" then
                assigned(data.mapping)
                assigned(data.replaced)
                wheels(data.myWheels)
                record(data.slots, true)
            end
        end
    end
    return changed
end

-- The spells placed and the spellbook's whose text the game hasn't loaded
-- yet: asked for; how many are left
function R:Load()
    local request = C_Spell and C_Spell.RequestLoadSpellData
    local left, seen = 0, {}
    local function ask(id)
        if type(id) ~= "number" or seen[id] or loaded(id) then return end
        seen[id] = true
        left = left + 1
        if request then pcall(request, id) end
    end
    for _, e in ipairs(self:Book().list) do ask(e.id) end
    walk(function(id) ask(id) end)
    return left
end

-- The press: the texts loaded first, then the ranks (how many spells moved
-- up; nil while it waits)
function R:Upgrade()
    if self.waiting then return nil end
    if InCombatLockdown() then
        CK:Print(CK.L.RANKS_COMBAT)
        return 0
    end
    if self:Load() == 0 then return self:Run() end
    local tries = 0
    local function step()
        self.waiting = nil
        tries = tries + 1
        if not InCombatLockdown() and tries < TRIES and self:Load() > 0 then
            self.waiting = true
            C_Timer.After(WAIT, step)
            return
        end
        self:Run()
    end
    self.waiting = true
    C_Timer.After(WAIT, step)
    return nil
end

function R:Run()
    local L = CK.L
    if InCombatLockdown() then
        CK:Print(L.RANKS_COMBAT)
        return 0
    end
    local book = self:Book()
    -- What changed, by spell (its name): { the old ranks' texts, the new
    -- one's, places }
    local done, order = {}, {}
    local refused, refusedSeen = {}, {}
    local read, readSeen, unsure = 0, {}, false
    local function find(id)
        if type(id) ~= "number" then return nil end
        if not readSeen[id] then
            readSeen[id] = true
            read = read + 1
            if R.Unsure(book, id) then unsure = true end
        end
        return (R.Higher(book, id))
    end
    local function moved(id)
        local _, newText, oldText, name = R.Higher(book, id)
        name = name or "?"
        local d = done[name]
        if not d then
            d = { name = name, olds = {}, seen = {}, new = newText or "?", count = 0 }
            done[name] = d
            order[#order + 1] = name
        end
        oldText = oldText and oldText ~= "" and oldText or "?"
        if not d.seen[oldText] then
            d.seen[oldText] = true
            d.olds[#d.olds + 1] = oldText
        end
        d.count = d.count + 1
    end
    local function failed(id)
        local name = spellName(id) or "?"
        if refusedSeen[name] then return end
        refusedSeen[name] = true
        refused[#refused + 1] = name
    end
    local changed = walk(find, moved, failed)
    local Pr = CK.Profiles
    if changed and Pr and Pr.Reread then Pr.Reread() end
    if #order > 0 then
        CK:Print(format(L.RANKS_DONE, #order))
        for _, name in ipairs(order) do
            local d = done[name]
            DEFAULT_CHAT_FRAME:AddMessage("  " .. format(L.RANKS_LINE, d.name, table.concat(d.olds, ", "), d.new, d.count))
        end
    end
    if #refused > 0 then CK:Print(format(L.RANKS_FAILED, table.concat(refused, ", "))) end
    if unsure then CK:Print(L.RANKS_LATE) end
    if #order == 0 and #refused == 0 and not unsure then CK:Print(format(L.RANKS_NONE, read)) end
    return #order
end

---------------------------------------------------------------------------
-- In the game's spellbook: a button of the addon's, at the bottom left of
-- its pages (where the paging is, on the right). Not an entry in the
-- game's settings menu (its cog): that menu runs under the gamepad's focus
-- and an addon's entry in it made the game's own code fail when it closed
-- (seen in game: ADDON_ACTION_FORBIDDEN SetPreferredGamepadInteractTarget,
-- and the game's "blocked" window). The game's smart navigation reaches a
-- button of the spellbook and clicks it behind its own barrier; no hover
-- script of ours (CK.GameWindowButton: the navigation runs those with no
-- barrier).
---------------------------------------------------------------------------
local BOOK_ADDON = "Blizzard_PlayerSpells"

function R:Button()
    local book = PlayerSpellsFrame and PlayerSpellsFrame.SpellBookFrame
    if self.button or not book then return self.button end
    local L = CK.L
    local b = CK.GameWindowButton("ControllerKeyboardSpellRanks", book, function() R:Upgrade() end, function(tip)
        tip:SetText(L.RANKS_MENU, 1, 1, 1)
        tip:AddLine(L.RANKS_TIP, 1, 0.82, 0, true)
    end, "ANCHOR_TOP")
    b:SetText(L.RANKS_BUTTON)
    local label = b.GetFontString and b:GetFontString()
    local width = label and label:GetStringWidth()
    b:SetSize(math.max(180, (type(width) == "number" and width or 0) + 40), 26)
    b:SetPoint("BOTTOMLEFT", book.PagedSpellsFrame or book, "BOTTOMLEFT", 75, 34)
    self.button = b
    return b
end

-- The spellbook is loaded the first time it is opened: the button made then
function R:Init()
    if self.events then return end
    local f = CreateFrame("Frame")
    self.events = f
    f:RegisterEvent("ADDON_LOADED")
    f:SetScript("OnEvent", function(_, _, name)
        if name == BOOK_ADDON then R:Button() end
    end)
    -- Already loaded (a /reload after opening it)
    self:Button()
end
