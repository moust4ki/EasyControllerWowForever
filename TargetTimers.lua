local _, CK = ...

-- Hawk timers (asked; hunters, Comfort › Target timers, off by default): the
-- hawks summoned (Invocation de faucon: the game's totem slots, one or two
-- at once; the game shows them as round icons under the pet's frame, left
-- as they are) shown on the target's nameplate (the bar over the mob), as
-- the player chooses:
--   - icons (by default): the game's own hawk icon copied (its round icon
--     and ring, the countdown under it in its font), at the right of the
--     plate's level box, side by side, as big on the screen as the game's,
--     after the crowd control icons the game shows there (a friend's stun);
--   - debuffs (asked: "as if the game followed them there"): among the
--     player's debuffs over the plate, in the game's own icon frame, each in
--     the order it came: see "With the debuffs" below;
--   - bars: a copy of the plate's cast bar under it (its background, the
--     crafting's blue fill, its spark, the frame its Edit Mode preview
--     shows; its sizes and style the player's plates' own, read live: the
--     icon and the hawk's name in or under the bar, the countdown), the
--     thickness and the gap under the cast bar options.
-- (Effects on the target, DoTs and slows, were tried and taken out: the
-- game never let addons read them in combat in game, seen 2026-11-28.)
--
-- In combat the game hides the totems' values from addons (secret values):
-- never read, compared or counted then. The bars get the game's own timers
-- (duration objects, StatusBar:SetTimerDuration), the icons its textures,
-- the countdowns are written by the game (a duration text binding, its
-- seconds formatter). No nameplate for the target (off the screen,
-- nameplates off): nothing shown.
local T = {}
CK.TargetTimers = T

local GAP = 4               -- between two bars (a bar's frame goes 4 out)
local TEXTURE = "Interface\\Buttons\\WHITE8X8"
local MAX_TOTEMS = 4
-- The plate's cast bar (Blizzard_NamePlateCastingBar, its options: a 16 px
-- bar, a 12 px icon, a 12 px font, a 4 x 12 spark)
local CAST = {
    back = "ui-castingbar-background",
    spark = "ui-castingbar-pip",
    fill = "ui-castingbar-filling-applyingcrafting",    -- blue: the hawks
    -- The frame the plate's cast bar shows in the game's Edit Mode (the
    -- player's model): the important cast's frame with its glowing ends,
    -- the targeted cast's red outline
    important = "ui-hud-nameplates-importantcast",
    targeted = "ui-hud-nameplates-targetedbyenemy",
    height = 16, icon = 12, font = 12, sparkW = 4, sparkH = 12,
}
local PLAIN = { 0, 0, 0, 0.5 }      -- no atlas: the classic cast bar's background
local HAWK = { 0.3, 0.62, 1 }       -- the plain bar's blue
-- The game's hawk icon (TotemButtonTemplate, Blizzard_UnitFrame): a 37 px
-- button, the 22 px icon in a circle, its 30 px ring a little off centre,
-- the countdown 5 px into its bottom
local TOTEM = {
    size = 37, icon = 22, ring = 30, ringX = 1, ringY = -1.5, textY = 5,
    ringAtlas = "UI-HUD-UnitFrame-TotemFrame",
    mask = "CircleMask",
}
local ICON_GAP = 2          -- between the level box (or a stun) and the icons
-- From one icon to the next (asked: closer than the game's 37 px buttons
-- side by side: their 30 px rings 4 px apart)
local ICON_STEP = 34
-- The icons the game shows over a plate (Blizzard_NamePlateAuras): their
-- template, 25 px (before the game's size option), so many a line
local AURA = { template = "NameplateAuraItemTemplate", size = 25, perLine = 8 }

local function settings() return CK.db.settings.targetTimers end

local function secret(v) return issecretvalue and issecretvalue(v) or false end
local function plain(v)
    if secret(v) then return nil end
    return v
end

-- A call of the game's that may refuse (hidden values, an API missing)
local function call(f, ...)
    if not f then return false end
    return pcall(f, ...)
end

-- A frame of the game's shown: true, false, or "hidden" (the game hides the
-- answer)
local function isShown(f)
    if type(f) ~= "table" then return false end
    local ok, shown = call(f.IsShown, f)
    if ok and secret(shown) then return "hidden" end
    return ok and shown == true
end

-- An atlas of the game's: its size, when it has it
local function atlasInfo(name)
    local ok, info = call(C_Texture and C_Texture.GetAtlasInfo, name)
    return ok and type(info) == "table" and info or nil
end

function T:On()
    local _, class = UnitClass("player")
    return class == "HUNTER" and CK.db ~= nil and settings().enabled == true
end

-- The game's debuff icon frame there to be used
function T.CanJoinDebuffs()
    local ok, info = call(C_XMLUtil and C_XMLUtil.GetTemplateInfo, AURA.template)
    return ok and info ~= nil
end

-- The displays to choose from
function T.Displays()
    if T.CanJoinDebuffs() then return { "icons", "debuffs", "bars" } end
    return { "icons", "bars" }
end

-- "icons" (by default), "debuffs" or "bars"
function T:Display()
    local chosen = CK.db and settings().display
    if chosen == "bars" or (chosen == "debuffs" and T.CanJoinDebuffs()) then return chosen end
    return "icons"
end

-- The player's plates' cast bar, as the game sets it now (their size
-- option): its height, icon, font, the spell name inside or under it
function T.CastStyle()
    local o = type(NamePlateSetupOptions) == "table" and NamePlateSetupOptions or {}
    local function num(v, default)
        v = plain(v)
        return type(v) == "number" and v > 0 and v or default
    end
    return {
        height = num(o.castBarHeight, CAST.height),
        icon = num(o.castIconHeight, CAST.icon),
        font = num(o.castBarFontHeight, CAST.font),
        inside = plain(o.spellNameInsideCastBar) == true,
    }
end

---------------------------------------------------------------------------
-- The hawks: the totem slots
---------------------------------------------------------------------------
-- Slots the game says hold something with no time and no icon (seen in
-- game out of combat: a full bar, no icon, no countdown, no hawk): never a
-- hawk, in combat either
T.phantom = {}

local function empty(v) return v == nil or v == "" or v == 0 end

-- A hawk in that slot: true, false, or "hidden" (the game hides it, in
-- combat). A slot that returns nothing is empty (the game: "may return
-- nothing"); readable: a hawk has a time and an icon; hidden: its timer
-- says (zero: none), else unknown (a slot seen empty that way: none).
function T.HawkIn(have, duration, length, icon, slot)
    if not secret(have) then
        if have ~= true then return false end
        local timed = secret(length) or (type(length) == "number" and length > 0)
        local pictured = secret(icon) or not empty(icon)
        if timed and pictured then
            if slot then T.phantom[slot] = nil end
            return true
        end
        if slot and not secret(length) and not secret(icon) then T.phantom[slot] = true end
        return false
    end
    if slot and T.phantom[slot] then return false end
    local ok, zero = call(duration and duration.IsZero, duration)
    if ok and not secret(zero) and type(zero) == "boolean" then return not zero end
    return "hidden"
end

-- The slots that hold a hawk, by the game's own icons (its TotemFrame, under
-- the pet's frame: a button for each one there, with its slot): they know in
-- combat too. Nil: they don't say (another addon stopped them).
function T.ActiveSlots()
    local frame = TotemFrame
    if type(frame) ~= "table" then return nil end
    local ok, listens = call(frame.IsEventRegistered, frame, "PLAYER_TOTEM_UPDATE")
    if not ok or plain(listens) ~= true then return nil end
    local buttons = { call(frame.GetChildren, frame) }
    if buttons[1] ~= true then return nil end
    local active = {}
    for i = 2, #buttons do
        local shown, slot = isShown(buttons[i]), plain(buttons[i].slot)
        if shown == "hidden" then return nil end
        if shown and type(slot) == "number" then active[slot] = true end
    end
    return active
end

-- The hawks now: { slot, shown (true or "hidden"), have, name, start,
-- length, icon, duration }. One the game hides: there if its own icons say
-- so (reported: a hawk over kept its place, empty); if they don't, only when
-- the game can show or hide it itself (SetAlphaFromBoolean).
function T.Hawks(canHide)
    local out = {}
    local active
    local ok, slots = call(GetNumTotemSlots)
    slots = ok and plain(slots) or 0
    for slot = 1, math.min(type(slots) == "number" and slots or 0, MAX_TOTEMS) do
        local got, have, name, start, length, icon = call(GetTotemInfo, slot)
        local okd, duration = call(GetTotemDuration, slot)
        duration = okd and duration or nil
        local hawk = got and T.HawkIn(have, duration, length, icon, slot)
        if hawk == "hidden" then
            active = active or T.ActiveSlots()
            if active then hawk = active[slot] == true end
        end
        if hawk == true or (hawk == "hidden" and canHide) then
            out[#out + 1] = { slot = slot, shown = hawk, have = have, name = name, start = start,
                length = length, icon = icon, duration = duration }
        end
    end
    return out
end

---------------------------------------------------------------------------
-- Timers: the game's (duration objects, its countdown), else counted here
---------------------------------------------------------------------------
local DIRECTION = Enum and Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.RemainingTime or 1
local INTERPOLATION = Enum and Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate or 0

-- "12", "2m": a countdown counted here
function T.Countdown(left)
    if left <= 0 then return "" end
    if left >= 60 then return format("%dm", math.ceil(left / 60)) end
    return format("%d", math.ceil(left))
end

-- The game's seconds formatter (its aura buttons' settings: "12 s", "2 m")
local formatter
local function secondsFormatter()
    if formatter ~= nil then return formatter or nil end
    formatter = false
    local ok, f = call(C_StringUtil and C_StringUtil.CreateSecondsFormatter)
    if ok and f then
        local E = Enum or {}
        if E.SecondsFormatterAbbreviation then pcall(f.SetDefaultAbbreviation, f, E.SecondsFormatterAbbreviation.OneLetter) end
        if E.SecondsFormatterRounding then pcall(f.SetRounding, f, E.SecondsFormatterRounding.Truncate) end
        pcall(f.SetCanRoundUpLastUnit, f, true)
        formatter = f
    end
    return formatter or nil
end

-- A countdown the game writes on that font string (hidden values welcome)
local function newBinding(fontString)
    local ok, binding = call(C_DurationUtil and C_DurationUtil.CreateDurationTextBinding)
    if not (ok and binding) then return nil end
    pcall(binding.SetToDefaults, binding)
    local f = secondsFormatter()
    if f then pcall(binding.SetFormatter, binding, f) end
    pcall(binding.SetZeroDurationText, binding, "")
    pcall(binding.SetExpiredText, binding, "")
    if pcall(binding.SetFontString, binding, fontString) then return binding end
    return nil
end

-- The game's countdown for that timer (none: off)
local function bindText(item, duration)
    local b = item.binding
    if not b then return false end
    if duration and pcall(b.SetDuration, b, duration) then
        pcall(b.SetEnabled, b, true)
        return true
    end
    pcall(b.SetEnabled, b, false)
    return false
end

-- A countdown: the game's; else counted here from readable values
local function setCountdown(item, duration, start, length)
    item.manual = nil
    start, length = plain(start), plain(length)
    if bindText(item, duration) then return end
    if start and length and length > 0 then
        item.manual = { start = start, length = length, textOnly = true }
        item.text:SetText(T.Countdown(length - (GetTime() - start)))
    else
        item.text:SetText("")
    end
end

-- A bar fed the game's timer, its countdown the game's; the game's timer
-- missing or refused: counted here from readable values
local function setTimer(item, duration, start, length)
    local bar = item.bar
    item.manual = nil
    start, length = plain(start), plain(length)
    if duration and bar.SetTimerDuration and pcall(bar.SetTimerDuration, bar, duration, INTERPOLATION, DIRECTION) then
        if not bindText(item, duration) then
            item.text:SetText("")
            if start and length and length > 0 then item.manual = { start = start, length = length, textOnly = true } end
        end
        return
    end
    bindText(item, nil)
    if start and length and length > 0 then
        item.manual = { start = start, length = length }
        local left = length - (GetTime() - start)
        bar:SetMinMaxValues(0, length)
        bar:SetValue(math.max(0, left))
        item.text:SetText(T.Countdown(left))
    else
        item.text:SetText("")
        bar:SetMinMaxValues(0, 1)
        bar:SetValue(1)
    end
end

-- A hidden hawk: the game shows or hides it (its hidden answer); else fully
local function showHawk(item, hawk)
    if hawk.shown == "hidden" then
        if not pcall(item.SetAlphaFromBoolean, item, hawk.have) then item:SetAlpha(0) end
    else
        item:SetAlpha(1)
    end
    item:Show()
end

---------------------------------------------------------------------------
-- The target's nameplate (the bar over the mob): its parts, anchored to,
-- never read (their geometry may be hidden)
---------------------------------------------------------------------------
function T.Plate()
    local ok, plate = call(C_NamePlate and C_NamePlate.GetNamePlateForUnit, "target")
    plate = ok and type(plate) == "table" and plate or nil
    -- (a plate the game keeps from addons: none)
    if plate and plate.IsForbidden then
        local okF, forbidden = call(plate.IsForbidden, plate)
        if okF and forbidden == true then plate = nil end
    end
    local uf = plate and (plate.UnitFrame or plate.unitFrame)
    return type(uf) == "table" and uf or nil
end

function T.HealthBar(uf)
    local bars = uf.HealthBarsContainer
    local health = type(bars) == "table" and bars.healthBar or uf.healthBar or bars
    return type(health) == "table" and health or nil
end

-- The cast bar itself (not its place: that one holds the spell name's line
-- too), placed whether a cast shows or not; else its place
function T.CastBar(uf)
    local casts = uf.CastBarsContainer
    local castBar = type(casts) == "table" and casts.castBar or nil
    if type(castBar) == "table" then return castBar end
    return type(casts) == "table" and casts or nil
end

-- The plate's level box, when shown at the right of the health bar (its
-- anchor read, not its geometry): the one of every style, else Classic's
-- own. Only a plain answer rules one out (hidden, or at the left): when the
-- game doesn't say, it is where Forever puts it (reported: on a new target,
-- the first hawk behind the box).
local LEVEL_BOXES = { "PlayerLevelDiffFrame", "LevelFrame" }
function T.LevelBox(uf)
    local unsure
    for _, key in ipairs(LEVEL_BOXES) do
        local box = uf[key]
        local shown = isShown(box)
        if shown then
            local ok, _, _, relPoint = call(box.GetPoint, box, 1)
            relPoint = ok and plain(relPoint) or nil
            if type(relPoint) ~= "string" or relPoint:find("RIGHT") then
                if shown == true then return box end
                unsure = unsure or box
            end
        end
    end
    return unsure
end

-- The crowd control icons the game shows at the right of the level box
-- (asked: a friend's stun was under the hawks): an NPC's are a list, as wide
-- as its icons; a player's, one frame. Its frame when there is one to see,
-- or when the game hides the answer (the list, empty, starts where the
-- hawks do).
function T.Control(uf)
    local auras = uf.AurasFrame
    if not isShown(auras) then return nil end
    local loss = auras.LossOfControlFrame
    if isShown(loss) and isShown(loss.AuraItemFrame) then return loss end
    local list = auras.CrowdControlListFrame
    if not isShown(list) then return nil end
    local icons = { call(list.GetChildren, list) }
    if icons[1] ~= true then return nil end
    for i = 2, #icons do
        if isShown(icons[i]) then return list end
    end
    return nil
end

-- The interface's pixels (the options', the game's icon size) in the
-- plate's own units: the target's plate is scaled up (seen in game: a 20 px
-- gap looked like centimetres). 1 when the game doesn't say.
function T.PlateRatio(parent)
    local okU, ui = call(UIParent and UIParent.GetEffectiveScale, UIParent)
    local okP, scale = call(parent and parent.GetEffectiveScale, parent)
    ui, scale = okU and plain(ui), okP and plain(scale)
    if type(ui) == "number" and type(scale) == "number" and ui > 0 and scale > 0 then return ui / scale end
    return 1
end

-- Our frame (one for each display) in the target's plate; parented anew
-- when the plate changes
local function holder(self, key, uf)
    local f = self[key]
    if not f then
        f = CK.NewFrame("Frame", "ControllerKeyboardTargetTimers" .. key, UIParent)
        f:SetSize(1, 1)
        f:Hide()
        self[key] = f
    end
    if f.plate ~= uf then
        f:SetParent(uf)
        local okS, strata = call(uf.GetFrameStrata, uf)
        if okS and plain(strata) then f:SetFrameStrata(strata) end
        local okL, level = call(uf.GetFrameLevel, uf)
        level = okL and plain(level)
        if type(level) == "number" then f:SetFrameLevel(level + 5) end
        f.plate = uf
        f.anchor = nil
    end
    return f
end

-- Off the plate (gone, or another mob's now): hidden, back on UIParent
function T:Detach()
    self:LeaveDebuffs()
    for _, key in ipairs({ "Icons", "Debuffs", "Bars" }) do
        local f = self[key]
        if f then
            f:Hide()
            if f.plate then
                f:ClearAllPoints()
                f:SetParent(UIParent)
                f.plate, f.anchor = nil, nil
            end
        end
    end
end

---------------------------------------------------------------------------
-- Icons: the game's hawk icon, at the right of the level box
---------------------------------------------------------------------------
function T:Icon(i)
    self.icons = self.icons or {}
    local b = self.icons[i]
    if b then return b end
    b = CK.NewFrame("Frame", nil, self.Icons)
    -- The icon in its circle
    b.icon = b:CreateTexture(nil, "BACKGROUND", nil, 2)
    b.icon:SetPoint("CENTER", b, "CENTER", 0, 0)
    if atlasInfo(TOTEM.mask) then
        local mask = b:CreateMaskTexture()
        mask:SetAtlas(TOTEM.mask)
        mask:SetAllPoints(b.icon)
        b.icon:AddMaskTexture(mask)
    else
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end
    -- Its ring
    if atlasInfo(TOTEM.ringAtlas) then
        b.ring = b:CreateTexture(nil, "OVERLAY")
        b.ring:SetAtlas(TOTEM.ringAtlas)
    end
    -- The countdown under it, the game's font for it
    b.text = b:CreateFontString(nil, "BACKGROUND", "GameFontNormalSmall")
    b.text:SetTextColor(1, 1, 1)
    local okF, _, height = call(b.text.GetFont, b.text)
    b.fontHeight = okF and type(height) == "number" and height > 0 and height or 10
    b.binding = newBinding(b.text)
    self.icons[i] = b
    return b
end

-- An icon at the game's sizes, brought to the plate's units
local function sizeIcon(b, r)
    b:SetSize(TOTEM.size * r, TOTEM.size * r)
    b.icon:SetSize(TOTEM.icon * r, TOTEM.icon * r)
    if b.ring then
        b.ring:ClearAllPoints()
        b.ring:SetSize(TOTEM.ring * r, TOTEM.ring * r)
        b.ring:SetPoint("CENTER", b, "CENTER", TOTEM.ringX * r, TOTEM.ringY * r)
    end
    b.text:ClearAllPoints()
    b.text:SetPoint("TOP", b, "BOTTOM", 0, TOTEM.textY * r)
    -- (its font as big on the screen as the game's: the plate scaled up)
    if b.text.SetTextHeight then pcall(b.text.SetTextHeight, b.text, b.fontHeight * r) end
end

-- The icons' place: at the right of the game's crowd control icons, else of
-- the level box, else of the health bar, centred on it. False: none.
function T:PlaceIcons(uf, r)
    local f = self.Icons
    local anchor = T.Control(uf) or T.LevelBox(uf) or T.HealthBar(uf)
    if not anchor then return false end
    if f.anchor ~= anchor or f.ratio ~= r then
        f:ClearAllPoints()
        f:SetPoint("LEFT", anchor, "RIGHT", ICON_GAP * r, 0)
        f.anchor, f.ratio = anchor, r
    end
    return true
end

function T:ShowIcons(uf, hawks)
    local f = holder(self, "Icons", uf)
    local r = T.PlateRatio(uf)
    if not self:PlaceIcons(uf, r) then
        f:Hide()
        return
    end
    local size, step = TOTEM.size * r, ICON_STEP * r
    f:SetSize(size + math.max(0, #hawks - 1) * step, size)
    for i, hawk in ipairs(hawks) do
        local b = self:Icon(i)
        sizeIcon(b, r)
        b:ClearAllPoints()
        b:SetPoint("LEFT", f, "LEFT", (i - 1) * step, 0)
        b.slot = hawk.slot
        b.icon:SetTexture(hawk.icon)
        setCountdown(b, hawk.duration, hawk.start, hawk.length)
        showHawk(b, hawk)
    end
    for i = #hawks + 1, #(self.icons or {}) do self.icons[i]:Hide() end
    self.items = self.icons
    self.count = #hawks
    f:SetShown(#hawks > 0)
end

---------------------------------------------------------------------------
-- With the debuffs: the hawks among the player's debuffs over the plate, as
-- if the game followed them there (asked): its own icon frame, size, turning
-- shade and countdown; each new one at the end of the row, a debuff cast
-- after a hawk behind it, the row closed up when one ends.
--
-- The game's list itself can't be given a hawk: the values it goes through
-- in combat are hidden from any code an addon touched, its debuffs would
-- stop with an error. So the hawks are frames of ours on its grid, and the
-- game's icons after a hawk are moved along it (their anchors only, each
-- time the game has put them back in order).
--
-- Which debuff is which is hidden in combat: the row's order is kept from
-- one look to the next by their number alone. The game adds a new one at
-- the end; for one that went, its icon's countdown says it was over, else
-- the last one is taken (the hawks don't move then).
---------------------------------------------------------------------------
local ENDED_FOR = 2         -- seconds a countdown over counts for the one gone

-- The plate's debuffs: the game's grid
function T.DebuffList(uf)
    local auras = uf.AurasFrame
    local list = type(auras) == "table" and auras.DebuffListFrame or nil
    return type(list) == "table" and list or nil
end

-- The game's icons in it, in order; nil when it doesn't say
function T.GameDebuffs(list)
    if not isShown(list) then return {} end
    local children = { call(list.GetChildren, list) }
    if children[1] ~= true then return nil end
    local icons, rank = {}, {}
    for i = 2, #children do
        local icon = children[i]
        if isShown(icon) then
            icons[#icons + 1] = icon
            local index = plain(icon.layoutIndex)
            rank[icon] = type(index) == "number" and index or i
        end
    end
    table.sort(icons, function(a, b) return rank[a] < rank[b] end)
    return icons
end

-- The row's order: the game's icons ({ ended = when its countdown was over })
-- and the hawks ({ slot }). From the last one: the hawks gone and the
-- debuffs gone out, the new ones at the end.
function T.Order(last, count, hawks, now)
    local there, placed = {}, {}
    for _, hawk in ipairs(hawks) do there[hawk.slot] = true end
    local order, game = {}, 0
    for _, e in ipairs(last) do
        if not e.slot then
            game = game + 1
            order[#order + 1] = e
        elseif there[e.slot] then
            placed[e.slot] = true
            order[#order + 1] = e
        end
    end
    while game > count do
        local over
        for i, e in ipairs(order) do
            if not e.slot then
                if e.ended and now - e.ended < ENDED_FOR then
                    over = i
                    break
                end
                over = i
            end
        end
        table.remove(order, over)
        game = game - 1
    end
    for _ = game + 1, count do order[#order + 1] = {} end
    for _, hawk in ipairs(hawks) do
        if not placed[hawk.slot] then order[#order + 1] = { slot = hawk.slot } end
    end
    return order
end

-- The game's icons first, then the hawks in their order: a new target, icons
-- that can't be moved, or a place maybe empty (never between two debuffs)
function T.HawksLast(order, count)
    local out = {}
    for i = 1, count do out[i] = {} end
    for _, e in ipairs(order) do
        if e.slot then out[#out + 1] = e end
    end
    return out
end

-- The nth place of the grid, for an icon at the game's scale (its anchors
-- are in its own units, the game's grid does the same)
local function putAt(icon, list, n, perLine)
    icon:ClearAllPoints()
    icon:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", ((n - 1) % perLine) * AURA.size, math.floor((n - 1) / perLine) * AURA.size)
end

local function perLine(list)
    local n = plain(list.stride)
    return type(n) == "number" and n >= 1 and n or AURA.perLine
end

-- One of the game's icons may be moved (never a frame it locks in combat)
local function movable(icon)
    local ok, protected = call(icon.IsProtected, icon)
    return ok and (plain(protected) == false or not InCombatLockdown())
end

-- An icon of the game's whose countdown is over: the debuff that goes next.
-- (The game takes any of its frames for any icon, stuns too: whose it is,
-- noted anew each time.)
local WEAK = { __mode = "k" }
local entryOf = setmetatable({}, WEAK)
local shifted = setmetatable({}, WEAK)      -- its icons moved by us
local heard = setmetatable({}, WEAK)
local function hearEnd(icon)
    local cooldown = icon.Cooldown
    if type(cooldown) ~= "table" or heard[cooldown] then return end
    heard[cooldown] = true
    call(cooldown.HookScript, cooldown, "OnCooldownDone", function()
        local e = entryOf[icon]
        if e then e.ended = GetTime() end
    end)
end

-- Each time the game has put its row in order: ours again, before it shows
local function hearLayout(list)
    if heard[list] then return end
    heard[list] = true
    call(hooksecurefunc, list, "Layout", function()
        local f = T.Debuffs
        if f and f.list == list and f:IsShown() then pcall(T.PlaceDebuffs, T, true) end
    end)
end

-- Everyone at their place. Without force, only when a debuff came or went.
function T:PlaceDebuffs(force)
    local f = self.Debuffs
    local list, hawks = f.list, f.hawks
    local icons = T.GameDebuffs(list)
    if not icons then return false end
    if not force and f.gameCount == #icons then return true end
    if f.newPlate then self.order = T.HawksLast(self.order or {}, #icons) end
    f.newPlate = nil
    f.gameCount = #icons
    self.order = T.Order(self.order or {}, #icons, hawks, GetTime())
    local order, free = self.order, true
    for _, icon in ipairs(icons) do free = free and movable(icon) end
    for _, hawk in ipairs(hawks) do free = free and hawk.shown == true end
    if not free then order = T.HawksLast(order, #icons) end
    local ours, stride, game = {}, perLine(list), 0
    for i = 1, self.count do ours[self.items[i].slot] = self.items[i] end
    entryOf = setmetatable({}, WEAK)
    for n, e in ipairs(order) do
        if e.slot then
            putAt(ours[e.slot], list, n, stride)
        else
            game = game + 1
            local icon = icons[game]
            entryOf[icon] = e
            hearEnd(icon)
            if (n ~= game or shifted[icon]) and movable(icon) then
                pcall(putAt, icon, list, n, stride)
                shifted[icon] = n ~= game or nil
            end
        end
    end
    return true
end

-- The game's row given back as the game puts it
function T:LeaveDebuffs()
    local f = self.Debuffs
    if not (f and f.list) then return end
    local stride = perLine(f.list)
    for n, icon in ipairs(T.GameDebuffs(f.list) or {}) do
        if shifted[icon] and movable(icon) then
            pcall(putAt, icon, f.list, n, stride)
            shifted[icon] = nil
        end
    end
    f.list, f.gameCount = nil, nil
end

-- The hawk's icon: the game's frame for a debuff
function T:DebuffIcon(i)
    self.debuffIcons = self.debuffIcons or {}
    local b = self.debuffIcons[i]
    if b then return b end
    b = CK.NewFrame("Frame", nil, self.Debuffs, AURA.template)
    -- (as the game sets it for a debuff; the flash at its end off: the hawk
    -- goes a moment after)
    pcall(b.Cooldown.SetDrawEdge, b.Cooldown, true)
    pcall(b.Cooldown.SetDrawBling, b.Cooldown, false)
    self.debuffIcons[i] = b
    return b
end

-- Its turning shade and countdown: the game's timer, else plain times
local function setShade(cooldown, hawk)
    if hawk.duration and pcall(cooldown.SetCooldownFromDurationObject, cooldown, hawk.duration) then return end
    local start, length = plain(hawk.start), plain(hawk.length)
    if type(start) == "number" and type(length) == "number" then
        pcall(cooldown.SetCooldown, cooldown, start, length)
    else
        pcall(cooldown.Clear, cooldown)
    end
end

-- False: the game's row can't be read (the round icons then)
function T:ShowDebuffs(uf, hawks)
    local list = T.DebuffList(uf)
    if not (list and T.GameDebuffs(list)) then return false end
    local f = holder(self, "Debuffs", uf)
    if #hawks == 0 then
        self:LeaveDebuffs()
        self.order, self.count = nil, 0
        f:Hide()
        return true
    end
    if f.list ~= list then
        self:LeaveDebuffs()
        f.list, f.newPlate = list, true
        f:ClearAllPoints()
        f:SetPoint("BOTTOMLEFT", list, "BOTTOMLEFT", 0, 0)
        -- (their icons on the level of the game's)
        local ok, level = call(list.GetFrameLevel, list)
        level = ok and plain(level)
        if type(level) == "number" then f:SetFrameLevel(level) end
        hearLayout(list)
    end
    local scale = plain(uf.AurasFrame.auraItemScale)
    scale = type(scale) == "number" and scale > 0 and scale or 1
    for i, hawk in ipairs(hawks) do
        local b = self:DebuffIcon(i)
        b:SetScale(scale)
        b.slot = hawk.slot
        b.Icon:SetTexture(hawk.icon)
        setShade(b.Cooldown, hawk)
        showHawk(b, hawk)
    end
    for i = #hawks + 1, #self.debuffIcons do self.debuffIcons[i]:Hide() end
    self.items = self.debuffIcons
    self.count = #hawks
    f.hawks = hawks
    self:PlaceDebuffs(true)
    f:Show()
    return true
end

---------------------------------------------------------------------------
-- Bars: a copy of the plate's cast bar, under it
---------------------------------------------------------------------------
-- The cast bar's font (its spell name's), else a number one
local function castFont()
    if _G.SystemFont_NamePlateCastBar then return "SystemFont_NamePlateCastBar" end
    return "NumberFontNormalSmall"
end

function T:Row(i)
    self.rows = self.rows or {}
    local row = self.rows[i]
    if row then return row end
    row = CK.NewFrame("Frame", nil, self.Bars)
    local bar = CK.NewFrame("StatusBar", nil, row)
    row.bar = bar
    local gameLook = atlasInfo(CAST.back) and true or false
    row.gameLook = gameLook
    row.back = bar:CreateTexture(nil, "BACKGROUND")
    if gameLook then
        row.back:SetAtlas(CAST.back)
        row.back:SetPoint("TOPLEFT", bar, "TOPLEFT", 1, 0)
        row.back:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", -1, 0)
    else
        row.back:SetTexture(TEXTURE)
        row.back:SetVertexColor(PLAIN[1], PLAIN[2], PLAIN[3], PLAIN[4])
        row.back:SetAllPoints(bar)
    end
    if atlasInfo(CAST.fill) then
        bar:SetStatusBarTexture(CAST.fill)
        bar:SetStatusBarColor(1, 1, 1, 1)
    else
        bar:SetStatusBarTexture(TEXTURE)
        bar:SetStatusBarColor(HAWK[1], HAWK[2], HAWK[3], 1)
    end
    row.icon = row:CreateTexture(nil, "OVERLAY")
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.name = row:CreateFontString(nil, "OVERLAY", castFont())
    row.name:SetJustifyH("LEFT")
    if row.name.SetWordWrap then row.name:SetWordWrap(false) end
    row.text = row:CreateFontString(nil, "OVERLAY", castFont())
    row.text:SetJustifyH("RIGHT")
    -- The spark, at the fill's end
    if atlasInfo(CAST.spark) then
        row.spark = bar:CreateTexture(nil, "OVERLAY", nil, 2)
        row.spark:SetAtlas(CAST.spark)
        row.spark:SetBlendMode("ADD")
        local ok, fill = call(bar.GetStatusBarTexture, bar)
        row.spark:SetPoint("CENTER", ok and fill or bar, ok and fill and "RIGHT" or "LEFT", 0, 0)
    end
    -- The frame (OVERLAY, as the cast bar's): the important cast's frame
    -- and glowing ends, the targeted cast's outline 4 out
    if atlasInfo(CAST.important) then
        row.important = bar:CreateTexture(nil, "OVERLAY")
        row.important:SetAtlas(CAST.important)
    end
    if atlasInfo(CAST.targeted) then
        row.targeted = bar:CreateTexture(nil, "OVERLAY")
        row.targeted:SetAtlas(CAST.targeted)
        row.targeted:SetPoint("TOPLEFT", bar, "TOPLEFT", -4, 4)
        row.targeted:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", 4, -4)
    end
    row.binding = newBinding(row.text)
    self.rows[i] = row
    return row
end

-- The important cast's frame reaches past the bar's ends (the game's:
-- 20 each side for the smallest plates, else 26 left and 25 right)
function T.ImportantReach()
    local get = C_CVar and C_CVar.GetCVar or GetCVar
    local ok, v = call(get, "nameplateSize")
    v = ok and tonumber(plain(v)) or nil
    if v and v < 2 then return 20, 20 end
    return 26, 25
end

-- The cast bar's sizes brought to this thickness
local function scaled(v, thickness, height) return math.max(1, math.floor(v * thickness / height + 0.5)) end

-- Where the icon, name and countdown go: in the bar (the icon at its left)
-- or under it (the icon at the bottom left, as the plate's cast bar shows
-- its spell name); the row as high as the bar, or the bar and that line
local function layout(row, style, thickness, iconSize)
    local bar = row.bar
    bar:ClearAllPoints()
    row.icon:ClearAllPoints()
    row.name:ClearAllPoints()
    row.text:ClearAllPoints()
    row.icon:SetSize(iconSize, iconSize)
    bar:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
    bar:SetPoint("TOPRIGHT", row, "TOPRIGHT", 0, 0)
    bar:SetHeight(thickness)
    if style.inside then
        row.icon:SetPoint("LEFT", bar, "LEFT", 0, 0)
        row.text:SetPoint("RIGHT", bar, "RIGHT", -4, 0)
        row.size = thickness
    else
        row.icon:SetPoint("TOPLEFT", bar, "BOTTOMLEFT", 0, 0)
        row.text:SetPoint("RIGHT", row, "BOTTOMRIGHT", -4, iconSize / 2)
        row.size = thickness + iconSize
    end
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 2, 0)
    row.name:SetPoint("RIGHT", row.text, "LEFT", -2, 0)
    row:SetHeight(row.size)
end

-- A row's look: the plate's cast bar style at this thickness (the icon,
-- font and spark as the cast bar's at that size), the icon and name
-- (hidden values welcome)
local function paint(row, icon, name, thickness, style)
    local h = style.height
    local iconSize = scaled(style.icon, thickness, h)
    layout(row, style, thickness, iconSize)
    row.icon:SetTexture(icon)
    row.name:SetText(name or "")
    local font = math.max(7, scaled(style.font, thickness, h))
    for _, fs in ipairs({ row.text, row.name }) do
        if fs.SetTextHeight then pcall(fs.SetTextHeight, fs, font) end
    end
    if row.spark then row.spark:SetSize(scaled(CAST.sparkW, thickness, CAST.height), scaled(CAST.sparkH, thickness, CAST.height)) end
    if row.important then
        local left, right = T.ImportantReach()
        row.important:ClearAllPoints()
        row.important:SetPoint("TOPLEFT", row.bar, "TOPLEFT", -left, 3)
        row.important:SetPoint("BOTTOMRIGHT", row.bar, "BOTTOMRIGHT", right, -3)
    end
end

function T:ShowBars(uf, hawks)
    local f = holder(self, "Bars", uf)
    local r = T.PlateRatio(uf)
    -- Under the cast bar (else the health bar), as wide; the gap chosen in
    -- the interface's pixels (negative: up over the cast bar's place)
    local anchor = T.CastBar(uf) or T.HealthBar(uf)
    if not anchor then
        f:Hide()
        return
    end
    local gap = math.floor(tonumber(settings().spacing) or 2) * r
    if f.anchor ~= anchor or f.gap ~= gap then
        f:ClearAllPoints()
        f:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -gap)
        f:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -gap)
        f.anchor, f.gap = anchor, gap
    end
    -- The plate's cast bar now; the thickness chosen (the interface's
    -- pixels), else (0) its own
    local style = T.CastStyle()
    local chosen = math.floor(tonumber(settings().thickness) or 0)
    local thickness = chosen > 0 and math.max(1, chosen * r) or math.max(1, math.floor(style.height + 0.5))
    local y = 0
    for i, hawk in ipairs(hawks) do
        local row = self:Row(i)
        paint(row, hawk.icon, hawk.name, thickness, style)
        row.slot = hawk.slot
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", f, "TOPLEFT", 0, -y)
        row:SetPoint("TOPRIGHT", f, "TOPRIGHT", 0, -y)
        y = y + row.size + GAP
        setTimer(row, hawk.duration, hawk.start, hawk.length)
        showHawk(row, hawk)
    end
    for i = #hawks + 1, #(self.rows or {}) do self.rows[i]:Hide() end
    self.items = self.rows
    self.count = #hawks
    f:SetHeight(math.max(1, y))
    f:SetShown(#hawks > 0)
end

---------------------------------------------------------------------------
-- Refresh
---------------------------------------------------------------------------
function T:Refresh()
    if not CK.db then return end
    local uf = self:On() and UnitExists("target") and T.Plate() or nil
    if not uf then
        self:Detach()
        self.count = 0
        return
    end
    local canHide = UIParent and UIParent.SetAlphaFromBoolean ~= nil
    local hawks = T.Hawks(canHide)
    local display = self:Display()
    if display == "debuffs" and not self:ShowDebuffs(uf, hawks) then display = "icons" end
    if display == "bars" then
        self:ShowBars(uf, hawks)
    elseif display == "icons" then
        self:ShowIcons(uf, hawks)
    end
    -- The other displays
    if display ~= "icons" and self.Icons then self.Icons:Hide() end
    if display ~= "bars" and self.Bars then self.Bars:Hide() end
    if display ~= "debuffs" and self.Debuffs then
        self:LeaveDebuffs()
        self.Debuffs:Hide()
    end
end

-- The countdowns counted here (the game's missing): their value. A stun
-- come or gone: the icons moved. And a look twice a second while there is a
-- target.
local LOOK_EVERY = 0.5
function T:Tick(elapsed)
    self.sinceLook = (self.sinceLook or 0) + elapsed
    if self.sinceLook >= LOOK_EVERY then
        self.sinceLook = 0
        if CK.db and self:On() and UnitExists("target") then self:Refresh() end
    end
    self.elapsed = (self.elapsed or 0) + elapsed
    if self.elapsed < 0.05 then return end
    self.elapsed = 0
    local f = self.Icons
    if f and f.plate and f:IsShown() then self:PlaceIcons(f.plate, f.ratio) end
    local d = self.Debuffs
    if d and d.list and d:IsShown() then self:PlaceDebuffs() end
    local now = GetTime()
    for i = 1, self.count or 0 do
        local item = self.items and self.items[i]
        local m = item and item.manual
        if m then
            local left = m.length - (now - m.start)
            if not m.textOnly then item.bar:SetValue(math.max(0, left)) end
            item.text:SetText(T.Countdown(left))
        end
    end
end

-- /ec timers: what the game gives, for a report (hidden values named so)
local function show(v)
    if secret(v) then return "<hidden>" end
    return tostring(v)
end

function T:Diagnose()
    local _, class = UnitClass("player")
    local uf = T.Plate()
    CK:Print("timers: on %s, class %s, display %s, target %s, plate %s", tostring(self:On()), tostring(class),
        self:Display(), tostring(UnitExists("target")), tostring(uf ~= nil))
    local style = T.CastStyle()
    DEFAULT_CHAT_FRAME:AddMessage(format("  plate cast bar: height %s, icon %s, font %s, name %s; thickness %s, gap %s, plate ratio %.2f, level box %s, crowd control %s",
        tostring(style.height), tostring(style.icon), tostring(style.font), style.inside and "inside" or "under",
        tostring(settings().thickness), tostring(settings().spacing), uf and T.PlateRatio(uf) or 1,
        tostring(uf and T.LevelBox(uf) ~= nil or false), tostring(uf and T.Control(uf) ~= nil or false)))
    -- Each level box (shown, its anchor), and what the icons hang from
    for _, key in ipairs(uf and LEVEL_BOXES or {}) do
        local box = uf[key]
        local okP, _, _, relPoint = call(type(box) == "table" and box.GetPoint, box, 1)
        DEFAULT_CHAT_FRAME:AddMessage(format("  %s: shown %s, at %s%s", key, tostring(isShown(box)),
            okP and show(relPoint) or "(error)", self.Icons and self.Icons.anchor == box and " <- the icons" or ""))
    end
    -- The debuffs' row: the game's icons, the order kept
    local row = uf and T.DebuffList(uf)
    local icons = row and T.GameDebuffs(row)
    local order = {}
    for i, e in ipairs(self.order or {}) do order[i] = e.slot and "hawk" .. e.slot or "game" end
    DEFAULT_CHAT_FRAME:AddMessage(format("  debuff row: %s of the game's, %s a line, scale %s, its icon frame %s; order {%s}",
        icons and #icons or "?", row and show(row.stride) or "?", row and show(uf.AurasFrame.auraItemScale) or "?",
        T.CanJoinDebuffs() and "there" or "missing", table.concat(order, " ")))
    local ok, slots = call(GetNumTotemSlots)
    local there = T.ActiveSlots()
    local list = {}
    for slot = 1, MAX_TOTEMS do if there and there[slot] then list[#list + 1] = slot end end
    DEFAULT_CHAT_FRAME:AddMessage("  totem slots: " .. show(ok and slots or "?") .. ", by the game's icons: "
        .. (there and "{" .. table.concat(list, " ") .. "}" or "?"))
    for slot = 1, math.min(type(plain(slots)) == "number" and slots or 0, MAX_TOTEMS) do
        local got, have, name, start, length, icon = call(GetTotemInfo, slot)
        local okd, duration = call(GetTotemDuration, slot)
        local okz, zero = call(okd and duration and duration.IsZero, duration)
        DEFAULT_CHAT_FRAME:AddMessage(format("  slot %d: %s have %s, name %s, start %s, length %s, icon %s, zero %s, phantom %s -> %s",
            slot, got and "" or "(error)", show(have), show(name), show(start), show(length), show(icon),
            okz and show(zero) or "?", tostring(T.phantom[slot] or false),
            tostring(got and T.HawkIn(have, okd and duration or nil, length, icon) or false)))
    end
end

function T:Init()
    if self.events then return end
    local f = CK.NewFrame("Frame")
    self.events = f
    f:RegisterEvent("PLAYER_TARGET_CHANGED")
    f:RegisterEvent("PLAYER_ENTERING_WORLD")
    pcall(f.RegisterEvent, f, "PLAYER_TOTEM_UPDATE")
    -- The target's plate shown or gone (the mob on or off the screen)
    pcall(f.RegisterEvent, f, "NAME_PLATE_UNIT_ADDED")
    pcall(f.RegisterEvent, f, "NAME_PLATE_UNIT_REMOVED")
    f:SetScript("OnEvent", function(_, event, ...)
        if event == "NAME_PLATE_UNIT_REMOVED" then
            -- The target's plate going (given to another mob next): let go
            local unit = plain((...))
            local okU, same = call(UnitIsUnit, unit, "target")
            if unit and okU and plain(same) == true then
                T:Detach()
                return
            end
        end
        T:Refresh()
        -- (and at the next image: the game's own icons up to date by then)
        if event == "PLAYER_TOTEM_UPDATE" then T.sinceLook = LOOK_EVERY end
    end)
    f:SetScript("OnUpdate", function(_, elapsed) T:Tick(elapsed) end)
    local s = CK.db and settings()
    if s then
        -- (asked "exactly the same" for the bars: the plate's cast bar's
        -- own thickness, 0, once)
        if not s.thick4 then
            s.thickness = 0
            s.thick4 = true
        end
        -- (the icons by default, asked 2026-11-28: set once for a player
        -- who had the bars before)
        if not s.display2 then
            s.display = "icons"
            s.display2 = true
        end
    end
    -- Its section in the options (hunters only): the class known now
    if CK.Config and CK.Config.AddTargetSection then CK.Config.AddTargetSection() end
    self:Refresh()
end
