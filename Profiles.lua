local _, CK = ...

-- Profiles: each character its own buttons and paddles, its own wheels,
-- supplies and consumables wheel categories, on its own, with no option
-- (players asked: a character's settings must never touch another one's).
-- The rest (the paddles' keys, the look, the keyboard...) stays the
-- account's.
--
-- The account's values stay in settings, as before; each character's are
-- kept in ControllerKeyboardDB.profiles["Name-Realm"] (in the account's
-- file). At login, the character's tables are put in settings in place of
-- the account's, which come back before the game saves (logout, reload):
-- every module keeps reading settings as it always did. On its first load
-- a character starts from a copy of the account's configuration, the one
-- from before profiles (nothing is lost on an update); nothing changes it
-- any more, so a character started later never gets another's. The spells
-- of such a copy this character doesn't have are left out (a new druid got
-- the rogue's: see DropForeignSpells).
--
-- A character's profiles (asked: a druid's healing and its feral buttons):
-- up to 5 sets of its buttons, its replaced buttons, its wheels and what
-- the game's gamepad bar slots hold (see Slots), one in use; its supplies
-- and consumables wheel categories are the same for all of them. Kept in its
-- own entry only, never offered to another character. The one in use lives
-- in p.data (as before profiles had sets); the others in p.sets[i].data. A
-- new one starts empty. Switched by hand (the Profiles tab, /ec profile
-- <name>) or with the talents (primary / secondary, an option), out of
-- combat only (in combat: once it ends).
--
-- With the talents, by itself (asked: dual spec): the first time they
-- change, the profile in use is copied into a new one for the new talents,
-- and linked to the old ones; after that each talents' profile comes back
-- with them (see SettleTalents).
local Pr = {}
CK.Profiles = Pr
Pr.MAX_SETS = 5

-- What follows the character: { name, path in settings }
local FIELDS = {
    { "mapping", { "mapping" } },
    { "replaced", { "replaced" } },
    { "myWheels", { "myWheels" } },
    { "supplies.list", { "supplies", "list" } },
    { "supplies.custom", { "supplies", "custom" } },
    { "wheel.categories", { "wheel", "categories" } },
    { "wheel.tabs", { "wheel", "tabs" } },
}

local function slot(path)
    local t = CK.db.settings
    for i = 1, #path - 1 do t = t[path[i]] end
    return t, path[#path]
end

local function copy(v)
    if type(v) ~= "table" then return v end
    local c = {}
    for k, x in pairs(v) do c[k] = copy(x) end
    return c
end

-- The realm as the game writes it in a character's full name ("Classic Beta
-- PvP" -> "ClassicBetaPvP"), the same at every login: a key that changed
-- would give the character a new profile
-- (the name the game gives, else the one last seen with the realm's number:
-- see CK.Realm)
local function realmKey()
    return CK.Realm()
end

-- The character's full name: WoW Forever gives a first name and a surname
-- (UnitName's second value there; "Fraicheur Rog", "Fraicheur Hunt"). With
-- the first name alone every "Fraicheur ..." had one profile, shared
-- (reported: a bind removed on the warlock was gone on the shaman too).
local function fullName()
    if not UnitName then return nil end
    -- (both values: "UnitName and UnitName(...)" would keep the first only)
    local name, surname = UnitName("player")
    name, surname = CK.PlainText(name), CK.PlainText(surname)
    if not name then return nil end
    if surname then return name .. " " .. surname, name end
    return name, name
end

-- The character's GUID ("Player-6942-000689C3"), nil when hidden
local function playerGUID()
    if not UnitGUID then return nil end
    local ok, guid = pcall(UnitGUID, "player")
    return ok and CK.PlainText(guid) or nil
end

-- No realm name from the game (its build of 2026-11-20; reported: the
-- hunter's wheels and buttons gone, "character not known" in Profiles):
-- this character's profile found by its GUID (kept in it since 1.23.1), else
-- by its full name when a single profile has it, else by its full name and
-- class (the same name on two realms, both of its class: neither)
local function findKey(full)
    local profiles = CK.db and CK.db.profiles
    if type(profiles) ~= "table" then return nil end
    local guid = playerGUID()
    local named = {}
    for k, p in pairs(profiles) do
        if type(k) == "string" and type(p) == "table" and type(p.data) == "table" then
            if guid and p.guid == guid then return k end
            if p.name == full and k:sub(1, #full + 1) == full .. "-" and (p.guid == nil or guid == nil) then
                named[#named + 1] = k
            end
        end
    end
    if #named == 1 then return named[1] end
    local class = UnitClass and select(2, UnitClass("player"))
    local same
    for _, k in ipairs(named) do
        if class and profiles[k].class == class then
            if same then return nil end
            same = k
        end
    end
    return same
end

-- The first name alone given at a login (no surname): nothing tells this
-- character from another of the same first name but its GUID. Its own
-- profile by it, under the name it has; none yet, and the key another
-- character's: a key of its own ("Fraicheur-Realm#00971875", moved to its
-- full name once the game gives it). Reported: four characters played in
-- turn, the wheels gone, another class's buttons on the bars (the key was
-- the same for all of them).
local function firstNameKey(key, first)
    local guid = playerGUID()
    local profiles = CK.db and CK.db.profiles
    if not guid or type(profiles) ~= "table" then return key, first end
    for k, p in pairs(profiles) do
        if type(p) == "table" and type(p.data) == "table" and p.guid == guid then
            return k, type(p.name) == "string" and p.name or first
        end
    end
    local there = profiles[key]
    if type(there) == "table" and there.guid and there.guid ~= guid then
        key = key .. "#" .. (guid:match("([^%-]+)$") or guid)
    end
    return key, first
end

-- The key, the full name, the first name
function Pr:Key()
    local full, first = fullName()
    if not full then return nil end
    local realm = realmKey()
    if not realm then
        local key = findKey(full)
        if key then
            -- (found by its GUID, under a fuller name than the one given)
            local name = CK.db.profiles[key].name
            if type(name) ~= "string" or key:sub(1, #name + 1) ~= name .. "-" then name = full end
            realm = key:sub(#name + 2):gsub("#.*$", "")
            -- (the realm's name for this number from now on: the auction
            -- prices' book, a character never seen on it)
            if not realm:match("^%d+$") then CK.RememberRealm(CK.RealmID(), realm) end
        end
    end
    if not realm then
        -- A character never seen, the realm's name never seen: its number
        -- (its profile moved to its name once the game gives it, by its GUID)
        local id = CK.RealmID()
        realm = id and tostring(id)
    end
    if not realm then return nil end
    local key = full .. "-" .. realm
    if full == first then key, full = firstNameKey(key, first) end
    return key, full, first, realm
end

function Pr:Profile()
    return self.key and CK.db.profiles[self.key]
end

-- The tables in use back in the character's profile (a module may have put
-- a new table in settings)
function Pr:Collect()
    local p = self:Profile()
    if not (p and self.shared) then return end
    for _, f in ipairs(FIELDS) do
        local t, k = slot(f[2])
        p.data[f[1]] = t[k]
    end
end

-- The character's tables into settings
function Pr:Activate()
    local p = self:Profile()
    if not (p and self.shared) then return end
    for i, f in ipairs(FIELDS) do
        local t, k = slot(f[2])
        if p.data[f[1]] == nil then p.data[f[1]] = copy(self.shared[i]) end
        t[k] = p.data[f[1]]
    end
    -- A broken entry in its file never stops the addon
    CK.CleanEntries(CK.db.settings)
end

---------------------------------------------------------------------------
-- The sets of a character
---------------------------------------------------------------------------
-- slots: the game's gamepad bar slots, kept by the profile (see Slots)
-- wheel.tabs: with the player's own wheels, which can be tabs
local SET_FIELDS = { "mapping", "replaced", "myWheels", "wheel.tabs", "slots" }

local function setField(f, v)
    if f == "slots" then return type(v) == "table" and v or nil end
    if type(v) ~= "table" then v = {} end
    if f == "myWheels" and type(v.list) ~= "table" then v.list = {} end
    return v
end

local function findSet(p, id)
    for i, set in ipairs(p.sets or {}) do
        if set.id == id then return set, i end
    end
end

-- The fields in use put away in the set in use, the other set's taken
local function swap(p, id)
    local current, target = findSet(p, p.active), findSet(p, id)
    if not target then return false end
    if current then
        local data = {}
        for _, f in ipairs(SET_FIELDS) do data[f] = p.data[f] end
        current.data = data
    end
    local data = target.data or {}
    for _, f in ipairs(SET_FIELDS) do p.data[f] = setField(f, data[f]) end
    target.data = nil
    p.active = id
    return true
end

local function newName(p)
    local used = {}
    for _, set in ipairs(p.sets) do used[set.name] = true end
    local n = #p.sets + 1
    while used[format(CK.L.PROFILE_NAME_N, n)] do n = n + 1 end
    return format(CK.L.PROFILE_NAME_N, n)
end

-- A character's sets as they should be (the first load: what it has is
-- its first one; a broken file: nothing it uses is lost)
function Pr:InitSets(p)
    local list, seen, maxId = {}, {}, 0
    for _, set in ipairs(type(p.sets) == "table" and p.sets or {}) do
        if type(set) == "table" and type(set.id) == "number" and not seen[set.id] and #list < Pr.MAX_SETS then
            seen[set.id] = true
            if type(set.name) ~= "string" or set.name == "" then set.name = format(CK.L.PROFILE_NAME_N, #list + 1) end
            if set.data ~= nil and type(set.data) ~= "table" then set.data = nil end
            list[#list + 1] = set
            if set.id > maxId then maxId = set.id end
        end
    end
    p.sets = list
    if not seen[p.active] then
        -- What it uses: a profile of its own (never one dropped for it)
        maxId = maxId + 1
        table.insert(list, 1, { id = maxId, name = newName(p) })
        seen[maxId] = true
        p.active = maxId
    end
    -- The one in use lives in p.data
    findSet(p, p.active).data = nil
    p.nextSet = math.max(tonumber(p.nextSet) or 0, maxId + 1)
    if type(p.specSets) ~= "table" then p.specSets = {} end
    for group, id in pairs(p.specSets) do
        if not seen[id] then p.specSets[group] = nil end
    end
    -- The talents the player gave no profile on purpose ("None")
    if type(p.specNone) ~= "table" then p.specNone = {} end
    -- The option, on by itself (asked, 2026-12-22): off in a file from
    -- before, it stays off only where the player had linked a profile
    if p.autoKnown ~= true then
        p.auto = p.auto == true or next(p.specSets) == nil
        p.autoKnown = true
    end
    p.auto = p.auto == true
    if type(p.specGroup) ~= "number" then p.specGroup = nil end
end

-- The talents in use: 1 (primary), 2 (secondary), nil when not known
function Pr:SpecGroup()
    local info = C_SpecializationInfo
    local get = info and info.GetActiveSpecGroup
    local ok, group = false, nil
    if get then ok, group = pcall(get) end
    if not (ok and type(group) == "number") and GetActiveTalentGroup then ok, group = pcall(GetActiveTalentGroup) end
    return ok and type(group) == "number" and group or nil
end

-- At login, before the modules start
function Pr:Init()
    local db = CK.db
    if type(db.profiles) ~= "table" then db.profiles = {} end
    local key, full, first, realm = self:Key()
    if not key then return end
    self.key = key
    self.shared = {}
    for i, f in ipairs(FIELDS) do
        local t, k = slot(f[2])
        self.shared[i] = t[k]
    end
    -- Profiles broken in the file: left out
    for k, p in pairs(db.profiles) do
        if type(k) ~= "string" or type(p) ~= "table" or type(p.data) ~= "table" then db.profiles[k] = nil end
    end
    local name = full
    local p = db.profiles[key]
    local guid = playerGUID()
    if not p and guid then
        -- Kept under another key (the realm's number, the game giving no
        -- realm name then): the same character
        for k, other in pairs(db.profiles) do
            if other.guid == guid then
                p, db.profiles[k] = other, nil
                db.profiles[key] = p
                break
            end
        end
    end
    if not p and full == first then
        -- Saved under the realm with its spaces (a login where the game gave
        -- no other name): the same character (not one known by its GUID:
        -- another character's)
        for k, other in pairs(db.profiles) do
            if not (guid and other.guid) and other.name == name and type(other.realm) == "string" and k == name .. "-" .. other.realm then
                p, db.profiles[k] = other, nil
                db.profiles[key] = p
                break
            end
        end
    end
    local legacy = full ~= first and db.profiles[first .. "-" .. realm] or nil
    -- (with a GUID: a character's own, given without its surname)
    if legacy and legacy.guid then legacy = nil end
    if full ~= first and not legacy and realm:match("^%d+$") then
        -- (the realm's name not known: the one profile of the first name)
        for k, other in pairs(db.profiles) do
            if other.name == first and not other.guid and k:sub(1, #first + 1) == first .. "-" then
                if legacy then legacy = nil break end
                legacy = other
            end
        end
    end
    if not p and legacy then
        -- Saved by the first name alone (up to 1.11.6), shared by every
        -- character with that first name: each one starts from a copy of
        -- it, what it had kept, its own from now on
        local data = {}
        for _, f in ipairs(FIELDS) do data[f[1]] = copy(legacy.data[f[1]]) end
        p = { data = data, copied = true }
        db.profiles[key] = p
        legacy.firstNameOnly = true
    end
    if not p then
        -- First load with profiles: a copy of the account's configuration
        local data = {}
        for i, f in ipairs(FIELDS) do data[f[1]] = copy(self.shared[i]) end
        p = { data = data, copied = true }
        db.profiles[key] = p
    elseif p.mode == "shared" then
        -- On the shared settings (1.9 to 1.11.1): its own from now on, a copy
        -- of what it used
        for i, f in ipairs(FIELDS) do p.data[f[1]] = copy(self.shared[i]) end
        p.copied = true
    end
    p.mode = "character"
    p.firstNameOnly = nil
    p.name = name
    -- (the realm's name as shown, kept when the game gives none)
    local shown
    if GetRealmName then
        local ok, v = pcall(GetRealmName)
        shown = ok and CK.PlainText(v) or nil
    end
    p.realm = shown or (type(p.realm) == "string" and p.realm) or ""
    p.guid = guid or p.guid
    p.class = select(2, UnitClass("player"))
    -- (the talents changed since: their profile once the world is loaded,
    -- the talents sure then: Slots:Login)
    self:InitSets(p)
    self:Activate()
    -- The modules start after: they read the settings as they are then
    self:DropForeignSpells(false)
end

-- Everything that reads the character's settings, read again
local function reread()
    CK.Mapping:Apply()
    CK.Paddles:Apply()
    if CK.MyWheels and CK.MyWheels.UpdateBindingNames then CK.MyWheels:UpdateBindingNames() end
    if CK.ConsumableWheel then CK.ConsumableWheel:Fill() end
    if CK.Supplies then CK.Supplies:Refresh() end
end
Pr.Reread = reread

-- The names of the spells in the character's spell book (by name: a lower
-- rank still counts); nil while the book is not read yet
local function knownSpells()
    local SB = C_SpellBook
    if not (SB and SB.GetNumSpellBookSkillLines and SB.GetSpellBookSkillLineInfo and SB.GetSpellBookItemInfo) then
        return nil
    end
    local bank = Enum and Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    local names, any = {}, false
    for line = 1, SB.GetNumSpellBookSkillLines() or 0 do
        local info = SB.GetSpellBookSkillLineInfo(line)
        if info and info.itemIndexOffset and info.numSpellBookItems then
            for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local item = SB.GetSpellBookItemInfo(i, bank)
                if item and item.name then
                    names[item.name] = true
                    any = true
                end
            end
        end
    end
    return any and names or nil
end

-- A spell this character doesn't have (one whose name the game doesn't
-- give is kept: nothing to tell)
local function foreign(action, names)
    local id = type(action) == "string" and tonumber(action:match("^spell:(%d+)$"))
    local name = id and C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
    return type(name) == "string" and not names[name]
end

-- A profile started from a copy (the old profile of the first name, the
-- account's configuration): the spells in it this character doesn't have
-- left out, once its spell book is read (reported: a new druid, Fraicheur
-- Drood, got Stealth and Stoneform on its paddles, from the old profile of
-- every "Fraicheur ...", the rogue's). Only once: a spell the character
-- loses later (talents...) keeps its button.
function Pr:DropForeignSpells(reload)
    local p = self:Profile()
    if not (p and p.copied) then return end
    local names = knownSpells()
    if not names then return end
    p.copied = nil
    local s, dropped = CK.db.settings, 0
    for _, assigned in ipairs({ s.mapping, s.replaced }) do
        if type(assigned) == "table" then
            for k, action in pairs(assigned) do
                if foreign(action, names) then
                    assigned[k] = nil
                    dropped = dropped + 1
                end
            end
        end
    end
    local wheels = type(s.myWheels) == "table" and s.myWheels.list
    for _, w in ipairs(type(wheels) == "table" and wheels or {}) do
        if type(w) == "table" and type(w.slots) == "table" then
            for i, action in pairs(w.slots) do
                if foreign(action, names) then
                    w.slots[i] = nil
                    dropped = dropped + 1
                end
            end
        end
    end
    if dropped > 0 and reload then reread() end
end

---------------------------------------------------------------------------
-- The game's slots in a profile (reported: the spells put on the face
-- buttons and the D-pad alone are in the game's own bar slots, the same for
-- every profile; cleared in one, they were gone from all). A profile keeps
-- what its slots hold: the gamepad bars' 3 pages (the top bar's A / B / X / Y
-- stay the game's) and the stance bars (forms, stealth, stances), each
-- learned the first time the character is in it. The profile in use follows
-- the slots as they change; another put in use: its actions placed again, out
-- of combat. An action that can't be placed now (a spell of other talents, a
-- macro deleted) empties its slot and is kept for later, never lost.
-- A slot: false (empty) or { t = "spell" | "item" | "macro" | "flyout" |
-- "other", ... }
---------------------------------------------------------------------------
local Slots = {}
Pr.Slots = Slots
Slots.PAGES, Slots.PAGE_SLOTS, Slots.STANCE_SLOTS, Slots.SIDE_SLOTS = 3, 32, 8, 12

-- The slots a profile keeps (known once the game's gamepad bars are); the
-- game's action bars 4 and 5 too where the addon shows them (SideBars.lua)
function Slots:List()
    local SB = CK.SideBars
    local sides = SB and SB.Chosen and SB.Slot and SB.Chosen() or 0
    if self.cache and self.cacheSides == sides then return self.cache end
    local list, seen = {}, {}
    local function add(slot)
        if type(slot) == "number" and slot > 0 and not seen[slot] then
            seen[slot] = true
            list[#list + 1] = slot
        end
    end
    local util = GamepadActionBarBindingUtil
    local get = util and util.GetGamepadStorageSlotIndexFromPageAndPageUnitSlotID
    if get then
        for page = 1, Slots.PAGES do
            for id = 1, Slots.PAGE_SLOTS do
                local ok, slot = pcall(get, page, id)
                if ok then add(slot) end
            end
        end
    else
        -- The bars as the Gamepad tab shows them
        local P = CK.Paddles
        for _, bar in ipairs(P.BARS or {}) do
            for _, b in ipairs(P.BUTTONS or {}) do add(P:NativeSlot("bar:" .. bar.key .. ":" .. b.key)) end
        end
    end
    for base in pairs(type(CK.db.stanceSlots) == "table" and CK.db.stanceSlots or {}) do
        if type(base) == "number" then
            for i = 0, Slots.STANCE_SLOTS - 1 do add(base + i) end
        end
    end
    for index = 1, sides do
        for i = 1, Slots.SIDE_SLOTS do add(SB.Slot(index, i)) end
    end
    table.sort(list)
    if get then self.cache, self.cacheSides = list, sides end
    return list
end

-- The action bars 4 and 5 shown or not: every profile starts from what they
-- hold now; the one in use has them as they are (not followed while hidden)
function Slots:Relist()
    self.cache = nil
    local p = Pr:Profile()
    if not (self.started and p and p.data and p.sets) then return end
    self:Seed(p)
    if not Pr.following then self:Snapshot(p.data.slots) end
end

-- What a slot holds. A macro by its name, the slot's own text: the number
-- the game gives with it is the spell it shows (or 0), not the macro's, so
-- no macro was ever kept (reported, issue 23: the macros gone from the bars
-- after switching profiles and back)
function Slots.Content(slot)
    local kind, id = GetActionInfo(slot)
    if not kind then return false end
    -- (a flyout: a group of spells, the hunter's aspects)
    if kind == "spell" or kind == "item" or kind == "flyout" then return { t = kind, id = id } end
    if kind == "macro" then
        local name
        if GetActionText then name = GetActionText(slot) else name = GetMacroInfo(id) end
        if name and name ~= "" then return { t = "macro", name = name } end
    end
    return { t = "other" }
end

local function same(a, b)
    if not a or not b then return not a and not b end
    return a.t == b.t and a.id == b.id and a.name == b.name
end
Slots.Same = same

-- The game won't let some actions go (its own): left alone
local function kept(slot)
    return CK.Mapping and CK.Mapping.SlotKept and CK.Mapping:SlotKept(slot) ~= nil
end

-- A group of spells (flyout) on the cursor, from the spell book
local function pickupFlyout(id)
    local SB = C_SpellBook
    local kind = Enum and Enum.SpellBookItemType and Enum.SpellBookItemType.Flyout
    if not (kind and SB and SB.PickupSpellBookItem and SB.GetNumSpellBookSkillLines and SB.GetSpellBookSkillLineInfo
        and SB.GetSpellBookItemInfo) then return end
    local bank = Enum.SpellBookSpellBank and Enum.SpellBookSpellBank.Player or 0
    for line = 1, SB.GetNumSpellBookSkillLines() or 0 do
        local info = SB.GetSpellBookSkillLineInfo(line)
        if info and info.itemIndexOffset and info.numSpellBookItems then
            for i = info.itemIndexOffset + 1, info.itemIndexOffset + info.numSpellBookItems do
                local item = SB.GetSpellBookItemInfo(i, bank)
                if item and item.itemType == kind and item.actionID == id then
                    pcall(SB.PickupSpellBookItem, i, bank)
                    return
                end
            end
        end
    end
end

-- An action put in a slot; false: not placeable now (the slot emptied)
local function place(slot, want)
    ClearCursor()
    if want == false then
        PickupAction(slot)
        ClearCursor()
        return true
    end
    if want.t == "other" then return true end
    if want.t == "spell" then
        CK.PickupSpell(want.id)
    elseif want.t == "item" then
        local pickup = C_Item and C_Item.PickupItem or PickupItem
        pcall(pickup, want.id)
    elseif want.t == "flyout" then
        pickupFlyout(want.id)
    elseif want.t == "macro" and GetMacroIndexByName and (GetMacroIndexByName(want.name) or 0) > 0 then
        PickupMacro(want.name)
    end
    if not GetCursorInfo() then
        PickupAction(slot)
        ClearCursor()
        return false
    end
    PlaceAction(slot)
    ClearCursor()
    return true
end

-- What a slot holds now, into a profile's record (an action kept for later
-- stays while its slot is empty). What it had is noted for a moment: the
-- game may change its bars for other talents before it tells they changed
-- (Forget takes those changes back)
Slots.NOTED = 2
local noted = {}
local function write(record, slot, now)
    local had = record[slot]
    if not now and type(had) == "table" and had.pending then return end
    if had == nil or not same(had, now) then
        local t = GetTime()
        while noted[1] and t - noted[1].at > Slots.NOTED do table.remove(noted, 1) end
        noted[#noted + 1] = { record = record, slot = slot, had = had, at = t }
    end
    record[slot] = now
end

-- The last changes taken back, the latest first
function Slots:Forget()
    local t = GetTime()
    for i = #noted, 1, -1 do
        local n = noted[i]
        if t - n.at <= Slots.NOTED and n.had ~= nil then n.record[n.slot] = n.had end
        noted[i] = nil
    end
end

-- What the slots hold now, into a profile's record
function Slots:Snapshot(record)
    for _, slot in ipairs(self:List()) do write(record, slot, Slots.Content(slot)) end
end

-- Its actions kept for later (not placeable then) placed again, each where
-- its slot is still empty (out of combat)
function Slots:PlacePending(record)
    if InCombatLockdown() or type(record) ~= "table" then return end
    self.expect = {}
    self.expectUntil = GetTime() + 3
    for _, slot in ipairs(self:List()) do
        local want = record[slot]
        if type(want) == "table" and want.pending and not Slots.Content(slot) and not kept(slot) then
            self.expect[slot] = want
            want.pending = (not place(slot, want)) or nil
        end
    end
end

-- A profile's actions placed again (out of combat); what its record doesn't
-- know is left as it is
function Slots:Restore(record)
    if InCombatLockdown() or type(record) ~= "table" then return end
    self.expect = {}
    self.expectUntil = GetTime() + 3
    for _, slot in ipairs(self:List()) do
        local want = record[slot]
        if want ~= nil and not same(Slots.Content(slot), want) and not kept(slot) then
            self.expect[slot] = want
            local ok = place(slot, want)
            if type(want) == "table" then want.pending = (not ok) or nil end
        end
    end
end

-- A slot changed: the profile in use follows it (not our own placing, nor
-- the game changing its bars with the talents, nor the bars loading before
-- the world: Login takes them as they are then)
function Slots:Changed(slot)
    if not self.started then return end
    local p = Pr:Profile()
    local record = p and p.data and p.data.slots
    if not record then return end
    -- Other talents already, their event to come: not the profile's change
    Pr:CheckTalents()
    local quiet = Pr.following or GetTime() < (self.quietUntil or 0)
    if slot == 0 or slot == nil then
        if not quiet then self:Snapshot(record) end
        return
    end
    local list = self:List()
    if self.listedFrom ~= list then
        self.listed, self.listedFrom = {}, list
        for _, s in ipairs(list) do self.listed[s] = true end
    end
    if not self.listed[slot] then return end
    local now = Slots.Content(slot)
    local expected = self.expect and self.expect[slot]
    if expected ~= nil and GetTime() < (self.expectUntil or 0) then
        if same(now, expected) or not now then
            self.expect[slot] = nil
            return
        end
    end
    if quiet then return end
    write(record, slot, now)
end

-- Every profile of the character: a slot its record doesn't know yet holds,
-- for it, what the bars hold now (the same for all of them until then: a
-- stance bar just learned, one learned by another character, profiles from
-- before the slots). Not left unknown: a profile switched to would take what
-- the one left had put there
function Slots:Seed(p)
    if type(p.data.slots) ~= "table" then p.data.slots = {} end
    local records = { p.data.slots }
    for _, set in ipairs(p.sets or {}) do
        if set.id ~= p.active then
            if type(set.data) ~= "table" then set.data = {} end
            if type(set.data.slots) ~= "table" then set.data.slots = {} end
            records[#records + 1] = set.data.slots
        end
    end
    for _, slot in ipairs(self:List()) do
        for _, record in ipairs(records) do
            if record[slot] == nil then record[slot] = Slots.Content(slot) end
        end
    end
end

-- A stance bar the character is in: its slots learned (the account's: the
-- same for every character), and kept by every profile from now on
function Slots:LearnStance()
    -- Not while the bars load (empty for a moment): Login learns it then
    if not self.started then return end
    local G = C_GamepadUI
    local get = G and G.GetFirstGamepadActionBarStorageSlotIndexForActiveStance
    local offset = GetBonusBarOffset and GetBonusBarOffset() or 0
    if not get or offset <= 0 then return end
    local ok, base = pcall(get)
    if not (ok and type(base) == "number") then return end
    if type(CK.db.stanceSlots) ~= "table" then CK.db.stanceSlots = {} end
    if CK.db.stanceSlots[base] then return end
    CK.db.stanceSlots[base] = true
    self.cache = nil
    local p = Pr:Profile()
    if p and p.data and p.sets then self:Seed(p) end
end

-- The world loaded: the bars as the game keeps them are the profile in
-- use's (every record started from what the bars hold the first time). The
-- game keeps them on its servers, the same on every computer; the addon's
-- record is in its saved variables, one per computer. Placed again at login
-- (until 1.25.1), each computer's record took back the bars changed on the
-- other (reported 2026-11-24: a PC and a handheld, the last changes lost at
-- every login). A profile's record placed only when it is put in use; its
-- actions kept for later placed again where their slot is still empty.
-- Bars that look not loaded yet (every slot empty, the record not): the
-- record kept, the slots followed as they come.
function Slots:Login()
    local p = Pr:Profile()
    if not (p and p.data) then return end
    self:LearnStance()
    self:Seed(p)
    -- Other talents than the last time here: their profile
    if Pr:TalentsAtLogin() then return end
    self:PlacePending(p.data.slots)
    self:TakeBars(p.data.slots)
end

-- How many slots hold what a record says
function Slots:Like(record)
    local n = 0
    for _, slot in ipairs(self:List()) do
        if type(record) == "table" and record[slot] ~= nil and same(Slots.Content(slot), record[slot]) then n = n + 1 end
    end
    return n
end

-- The bars as the game has them, into a record (not while they look not
-- loaded yet: every slot empty, the record not)
function Slots:TakeBars(record)
    local any, known = false, false
    for _, slot in ipairs(self:List()) do
        if Slots.Content(slot) then any = true end
        if record[slot] then known = true end
    end
    if any or not known then self:Snapshot(record) end
end

-- The character's sets: { id, name, active, primary, secondary }
function Pr:Sets()
    local p = self:Profile()
    local out = {}
    if not (p and p.sets) then return out end
    for _, set in ipairs(p.sets) do
        out[#out + 1] = { id = set.id, name = set.name, active = set.id == p.active,
            primary = p.specSets[1] == set.id, secondary = p.specSets[2] == set.id }
    end
    return out
end

function Pr:ActiveSet()
    local p = self:Profile()
    local set = p and p.sets and findSet(p, p.active)
    return set and set.id, set and set.name
end

function Pr:SetName(id)
    local p = self:Profile()
    local set = p and p.sets and findSet(p, id)
    return set and set.name
end

-- Everything open on the old one: shown again from the new one
local function afterSwitch()
    reread()
    if CK.MyWheels and CK.MyWheels.open and CK.MyWheels.CloseEditor then CK.MyWheels:CloseEditor() end
    if CK.Config and CK.Config.IsOpen and CK.Config:IsOpen() then CK.Config:Render() end
end

-- Another set in use. In combat (its buttons are secure): once it ends.
-- After a talent change (self.following) the bars aren't the ones of the set
-- left any more: never kept in it; the set's own placed, even for the one
-- already in use. asBars: the bars as the game has them are the new one's.
function Pr:SetActive(id, quiet, asBars)
    local p = self:Profile()
    if not (p and self.shared and p.sets and findSet(p, id)) then return false end
    if id == p.active and not self.following then
        self.pending = nil
        return true
    end
    if InCombatLockdown() then
        self.pending = id
        CK:Print(CK.L.PROFILE_AFTER_COMBAT, findSet(p, id).name)
        return false
    end
    self.pending = nil
    self:Collect()
    -- What the slots hold, into the profile left (not while the game changes
    -- its bars with the talents, nor after)
    if type(p.data.slots) == "table" and not self.following and GetTime() >= (Slots.quietUntil or 0) then
        Slots:Snapshot(p.data.slots)
    end
    swap(p, id)
    self:Activate()
    if self.following then
        self:TalentsDone(p)
        -- (the spells of these talents learned a moment later: placed then)
        self.placeUntil = GetTime() + 20
    end
    if type(p.data.slots) == "table" then
        if asBars then Slots:TakeBars(p.data.slots) else Slots:Restore(p.data.slots) end
    else
        -- A profile from before the slots: what they hold now
        p.data.slots = {}
        Slots:Snapshot(p.data.slots)
    end
    afterSwitch()
    if not quiet then
        local name = findSet(p, id).name
        if CK.Config and CK.Config.IsOpen and CK.Config:IsOpen() then
            CK.Config:Toast(format(CK.L.PROFILE_ON, name))
        else
            CK:Print(CK.L.PROFILE_ON, name)
        end
    end
    return true
end

-- A new set, empty (asked: from nothing), put in use
function Pr:CreateSet()
    local p = self:Profile()
    if not (p and p.sets) or #p.sets >= Pr.MAX_SETS or InCombatLockdown() then return nil end
    local id = p.nextSet
    p.nextSet = id + 1
    local data = {}
    for _, f in ipairs(SET_FIELDS) do data[f] = setField(f, nil) end
    -- From nothing: the game's slots too
    data.slots = {}
    for _, slot in ipairs(Slots:List()) do data.slots[slot] = false end
    p.sets[#p.sets + 1] = { id = id, name = newName(p), data = data }
    self:SetActive(id)
    return id
end

function Pr:RenameSet(id, name)
    local p = self:Profile()
    local set = p and p.sets and findSet(p, id)
    name = type(name) == "string" and name:gsub("^%s+", ""):gsub("%s+$", "") or ""
    if not set or name == "" then return false end
    set.name = name:sub(1, 40)
    return true
end

-- A set deleted (never the last one); the one in use: another in its place
function Pr:DeleteSet(id)
    local p = self:Profile()
    if not (p and p.sets) or #p.sets <= 1 or InCombatLockdown() then return false end
    local set, index = findSet(p, id)
    if not set then return false end
    if id == p.active then
        local other = p.sets[index == 1 and 2 or 1]
        if not self:SetActive(other.id, true) then return false end
        set, index = findSet(p, id)
    end
    table.remove(p.sets, index)
    for group, setId in pairs(p.specSets) do
        if setId == id then p.specSets[group] = nil end
    end
    return true
end

-- With the talents: on, and the set of each talent group
function Pr:Auto()
    local p = self:Profile()
    return p and p.auto or false
end

function Pr:SetAuto(on)
    local p = self:Profile()
    if not p then return end
    p.auto = on and true or false
    if p.auto then self:FollowTalents() end
end

function Pr:SpecSet(group)
    local p = self:Profile()
    return p and p.specSets and p.specSets[group]
end

-- id: a profile; nil: none, these talents change nothing; "copy": a copy of
-- the buttons made at the next change to them
function Pr:SetSpecSet(group, id)
    local p = self:Profile()
    if not (p and p.specSets) then return end
    p.specSets[group] = id and findSet(p, id) and id or nil
    p.specNone[group] = p.specSets[group] == nil and id ~= "copy" or nil
    if p.auto and group == self:SpecGroup() then self:FollowTalents() end
end

-- What a talents' row says: its profile; "copy", none yet: a copy of the
-- buttons made the first time; "none", chosen. For the talents in use with
-- none yet: the profile in use, linked to them when they change
function Pr:SpecPlan(group)
    local p = self:Profile()
    if not (p and p.specSets) then return "none" end
    local id = p.specSets[group]
    if id then return "set", id end
    if p.specNone[group] then return "none" end
    if group == (self:SpecGroup() or p.specGroup) then return "set", p.active end
    return "copy"
end

-- The set of the talents in use (option on)
function Pr:FollowTalents()
    local p = self:Profile()
    local want = p and p.auto and p.specSets[self:SpecGroup() or 0]
    if want then self:SetActive(want) end
end

-- The talents changed: the game may change its own bars meanwhile, just
-- before its event or just after. What the profile in use noted in the last
-- moment is taken back (the game's change, not the player's: changing
-- talents is a cast), and the slots aren't followed until the talents'
-- profile is in use.
function Pr:TalentsChanged(prev)
    local p = self:Profile()
    -- (before the world is loaded: Slots:Login)
    if not p or not Slots.started then return end
    -- (the talents not given at login: the ones before, by the event)
    if not p.specGroup and type(prev) == "number" and prev > 0 then p.specGroup = prev end
    Slots.quietUntil = GetTime() + 2
    local group = self:SpecGroup()
    if group and p.specGroup and group ~= p.specGroup and not self.following then
        Slots:Forget()
        self.following = true
        -- (seen here: logged out before it is done, done at the next login)
        p.specSwitch = group
    end
    C_Timer.After(2.1, function() Pr:SettleTalents() end)
end

-- Other talents than the profile in use's, their event not come (yet)
function Pr:CheckTalents()
    local p = self:Profile()
    if not p or not p.specGroup or self.following then return end
    if (self:SpecGroup() or p.specGroup) ~= p.specGroup then self:TalentsChanged() end
end

-- The profile of the talents in use now: linked, or, the first time, a copy
-- of the one in use; nil: these talents change nothing
local function talentsSet(p, from, group)
    if not p.auto then return nil end
    if p.specSets[group] then return p.specSets[group] end
    if not from then return nil end
    if p.specNone[group] then
        -- (the ones left had none either: no copy made on the way back)
        if not p.specSets[from] then p.specNone[from] = true end
        return nil
    end
    return Pr:CopyForTalents(from, group)
end

-- A moment after: their profile put in use, its slots placed over the
-- game's; with none, the profile in use keeps what the bars hold now
function Pr:SettleTalents()
    local p = self:Profile()
    if not p or self.pending then return end
    local group = self:SpecGroup()
    if group and p.specGroup and group ~= p.specGroup then
        self.following = true
        local want = talentsSet(p, p.specGroup, group)
        if want then
            self:SetActive(want, want == p.active)
            return
        end
    end
    self:TalentsDone(p)
    -- (not over a profile's slots just placed: the event came twice)
    if type(p.data.slots) == "table" and GetTime() >= (Slots.expectUntil or 0) then Slots:Snapshot(p.data.slots) end
end

-- The talents the profile in use goes with
function Pr:TalentsDone(p)
    self.following = nil
    p.specGroup = self:SpecGroup() or p.specGroup
    p.specSwitch = nil
end

-- At login, the world loaded (out of combat): the talents changed since the
-- last time here. On another computer: the bars as the game has them are
-- these talents' (it keeps them on its servers, see Slots:Login), unless
-- they still are the other talents' (changed without the addon, bars that
-- didn't follow): their profile's placed. Here, the change not done before
-- the logout: placed too. True: done. The same talents: nothing (a profile
-- picked by hand stays).
function Pr:TalentsAtLogin()
    local p = self:Profile()
    local group = self:SpecGroup()
    if not p or not group then return false end
    local from, seen = p.specGroup, p.specSwitch == group
    if from == group then
        p.specSwitch = nil
        return false
    end
    -- (from nil: a file from before, its talents not noted)
    local want = talentsSet(p, from, group)
    if not want or (from == nil and want == p.active) then
        self:TalentsDone(p)
        return false
    end
    local left, record = Slots:Like(p.data.slots), findSet(p, want).data
    local theirs = Slots:Like(record and record.slots or p.data.slots)
    self.following = true
    self:SetActive(want, want == p.active, from ~= nil and not seen and theirs >= left)
    return true
end

-- The first time with these talents (asked): the profile in use copied, its
-- buttons, wheels and bars as they were before the change, for them; it is
-- the other talents' own from now on. No room left: told, nothing changes.
function Pr:CopyForTalents(from, group)
    local L = CK.L
    local p = self:Profile()
    if #p.sets >= Pr.MAX_SETS then
        CK:Print(L.PROFILE_TALENTS_FULL, Pr.MAX_SETS)
        return nil
    end
    self:Collect()
    local data = {}
    for _, f in ipairs(SET_FIELDS) do data[f] = copy(p.data[f]) end
    local name = group == 1 and L.LBL_PROFILE_PRIMARY or L.LBL_PROFILE_SECONDARY
    for _, set in ipairs(p.sets) do
        if set.name == name then name = newName(p) break end
    end
    local id = p.nextSet
    p.nextSet = id + 1
    p.sets[#p.sets + 1] = { id = id, name = name, data = data }
    if not p.specSets[from] then p.specSets[from], p.specNone[from] = p.active, nil end
    p.specSets[group] = id
    CK:Print(L.PROFILE_TALENTS_COPIED, name, findSet(p, p.specSets[from]).name)
    return id
end

-- The character not known at login (its name or realm not given yet): its
-- profile once the world is loaded, and everything that reads it again
function Pr:Retry()
    if self.key or not CK.db then return end
    self:Init()
    if not self.key then return end
    reread()
end

do
    local f = CreateFrame("Frame")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    f:RegisterEvent("SPELLS_CHANGED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    pcall(f.RegisterEvent, f, "ACTIVE_TALENT_GROUP_CHANGED")
    f:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
    f:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
    f:SetScript("OnEvent", function(_, event, slot, prev)
        if event == "ACTIVE_TALENT_GROUP_CHANGED" then
            Pr:TalentsChanged(prev)
            return
        end
        if event == "PLAYER_REGEN_ENABLED" then
            -- Logged in during a fight: the slots once it ends
            if not Slots.started and Pr:Profile() then
                Slots.started = true
                Slots:Login()
            end
            if Pr.pending then Pr:SetActive(Pr.pending) end
            return
        end
        if event == "ACTIONBAR_SLOT_CHANGED" then
            Slots:Changed(slot)
            return
        end
        if event == "UPDATE_BONUS_ACTIONBAR" then
            Slots:LearnStance()
            return
        end
        Pr:Retry()
        Pr:DropForeignSpells(true)
        if event == "SPELLS_CHANGED" then Pr:CheckTalents() end
        if event == "SPELLS_CHANGED" and GetTime() < (Pr.placeUntil or 0) and not Pr.following
            and not InCombatLockdown() and not GetCursorInfo() then
            local p = Pr:Profile()
            Slots:PlacePending(p and p.data.slots)
        end
        if event == "PLAYER_ENTERING_WORLD" and not Slots.started and Pr:Profile() and not InCombatLockdown() then
            Slots.started = true
            Slots:Login()
        end
    end)
end

-- /ec profile: the character recognised, whether its settings are its own,
-- and what each character holds (players can tell in one line)
local function count(t)
    local n = 0
    if type(t) == "table" then for _ in pairs(t) do n = n + 1 end end
    return n
end

local function summary(data)
    local wheels = type(data.myWheels) == "table" and data.myWheels.list
    return format(CK.L.PROFILE_DIAG_LINE, count(data.mapping), count(data.replaced), count(wheels))
end

function Pr:Diagnose()
    local L = CK.L
    local p = self:Profile()
    if not p then
        CK:Print(L.PROFILE_DIAG_OFF)
    else
        local s = CK.db.settings
        CK:Print(L.PROFILE_DIAG_ON, self.key, summary({ mapping = s.mapping, replaced = s.replaced, myWheels = s.myWheels }))
        local record, kept, waiting = p.data.slots or {}, 0, 0
        for _, slot in ipairs(Slots:List()) do
            local v = record[slot]
            if v then kept = kept + 1 end
            if type(v) == "table" and v.pending then waiting = waiting + 1 end
        end
        local stances = 0
        for _ in pairs(type(CK.db.stanceSlots) == "table" and CK.db.stanceSlots or {}) do stances = stances + 1 end
        DEFAULT_CHAT_FRAME:AddMessage("  " .. format(L.PROFILE_DIAG_SLOTS, #Slots:List(), kept, waiting, stances))
        for _, set in ipairs(p.sets or {}) do
            local data = set.id == p.active and { mapping = s.mapping, replaced = s.replaced, myWheels = s.myWheels } or set.data or {}
            local talents = {}
            if p.specSets[1] == set.id then talents[#talents + 1] = L.LBL_PROFILE_PRIMARY end
            if p.specSets[2] == set.id then talents[#talents + 1] = L.LBL_PROFILE_SECONDARY end
            DEFAULT_CHAT_FRAME:AddMessage(format("  %s %s: %s%s", set.id == p.active and ">" or "-", set.name, summary(data),
                #talents > 0 and " (" .. table.concat(talents, ", ") .. ")" or ""))
        end
    end
    local others = {}
    for key, other in pairs(CK.db.profiles or {}) do
        if key ~= self.key and type(other) == "table" and type(other.data) == "table" and not other.firstNameOnly then
            others[#others + 1] = "  " .. key .. ": " .. summary(other.data)
        end
    end
    table.sort(others)
    for _, line in ipairs(others) do DEFAULT_CHAT_FRAME:AddMessage(line) end
    CK:Print(L.PROFILE_DIAG_BAR)
end

-- Before the game saves: the account's values back in settings, the
-- character's kept in its profile. Done first at logout (Chat.lua): the
-- account's configuration must never be saved with a character's in it.
function Pr:Store()
    if not (self:Profile() and self.shared) then return end
    self:Collect()
    for i, f in ipairs(FIELDS) do
        local t, k = slot(f[2])
        t[k] = self.shared[i]
    end
end
