local _, CK = ...
local L = CK.L

---------------------------------------------------------------------------
-- Fonts (Blizzard fonts shipped with the game)
---------------------------------------------------------------------------
CK.FONTS = {
    { key = "friz", name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
    { key = "morpheus", name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
    { key = "skurri", name = "Skurri", path = "Fonts\\SKURRI.TTF" },
    { key = "arialn", name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
    { key = "chat", name = L.FONT_CHAT },
}

-- The game in a language written with other letters (Korean, Chinese,
-- Russian): the fonts above are its Latin-only files, its own font
-- (STANDARD_TEXT_FONT) instead (reported: the Korean spell names broken)
local NON_LATIN = { koKR = true, zhCN = true, zhTW = true, ruRU = true }

function CK:GetFontPath()
    local key = self.db and self.db.settings.font
    local standard = STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF"
    for _, font in ipairs(CK.FONTS) do
        if font.key == key then
            if font.key == "chat" then
                return (ChatFontNormal and ChatFontNormal:GetFont()) or STANDARD_TEXT_FONT
            end
            if NON_LATIN[GetLocale and GetLocale() or ""] then return standard end
            return font.path
        end
    end
    return standard
end

local Config = CK.Config

local GLYPH_STYLES = {
    { key = "auto", name = L.GLYPH_AUTO },
    { key = "xbox", name = "Xbox" },
    { key = "playstation", name = "PlayStation" },
    { key = "switch", name = "Nintendo Switch" },
}

local function indexOf(list, key)
    for i, item in ipairs(list) do
        if item.key == key then return i end
    end
    return 1
end

-- A choice among { key, name } items kept in settings[field]
local function pick(items, s, field, after)
    return function() return items[indexOf(items, s[field])].name end, function(d)
        local i = (indexOf(items, s[field]) - 1 + d) % #items + 1
        s[field] = items[i].key
        if after then after() end
    end
end

local function percent(v) return format("%d %%", v * 100 + 0.5) end

local function settings() return CK.db.settings end

---------------------------------------------------------------------------
-- Home: every module and its state (Y: its settings), the panel's
-- shortcut, the look
---------------------------------------------------------------------------
local function moduleRows(b)
    local s = settings()
    local mods, f = s.modules, s.features
    local method = ({ stick = L.METHOD_STICK, consoleport = L.METHOD_CONSOLEPORT })[s.inputMethod] or L.METHOD_WHEEL
    b.header(L.SEC_MODULES)
    b.check({ id = "m_kb", label = L.LBL_CHAT_KEYBOARD, status = method, tip = L.OPT_SUBTITLE,
        get = function() return mods.keyboard end,
        set = function(v)
            mods.keyboard = v
            if not v then CK:Close("keyboard module off") end
        end,
        onY = function() Config:SetTab("keyboard", 1) end, yVerb = L.V_SETTINGS })
    b.check({ id = "m_ql", label = L.LBL_QUEST_LINKS, indent = true, disabled = not mods.keyboard, tip = L.MOD_QUEST_LINKS,
        get = function() return mods.questLinks end,
        set = function(v)
            mods.questLinks = v
            CK:Layout()
        end,
        onY = function() Config:SetTab("keyboard", 1) end, yVerb = L.V_SETTINGS })
    b.check({ id = "m_qi", label = L.SEC_QUESTITEMS, tip = L.MOD_QUEST_ITEMS,
        get = function() return mods.questItems end,
        set = function(v)
            mods.questItems = v
            if v then
                CK.QuestItems:Refresh()
            else
                CK.QuestItems:RefreshBorders()
            end
        end,
        onY = function() Config:SetTab("alerts", 3) end, yVerb = L.V_SETTINGS })
    b.check({ id = "m_up", label = L.LBL_UPGRADES, status = function() return CK.Upgrades:ByStats() and L.STATUS_CLASS_STATS or L.STATUS_ITEM_LEVEL end, tip = L.TIP_UPGRADES,
        extra = function() return CK.Upgrades:ScaleText() end,
        get = function() return mods.upgrades end,
        set = function(v)
            mods.upgrades = v
            CK.Upgrades:Refresh()
        end,
        onY = function() Config:SetTab("alerts", 4) end, yVerb = L.V_SETTINGS })
    local tracked = 0
    for _, r in ipairs(CK.Supplies:Resources()) do
        if r.cfg.on then tracked = tracked + 1 end
    end
    b.check({ id = "m_sup", label = L.LBL_SUPPLY_BUTTONS, status = format(L.STATUS_TRACKED, tracked), tip = L.SUP_INFO,
        get = function() return s.supplies.enabled end,
        set = function(v)
            s.supplies.enabled = v
            CK.Supplies:Refresh()
        end,
        onY = function() Config:SetTab("alerts", 2) end, yVerb = L.V_SETTINGS })
    b.check({ id = "m_cw", label = L.WHEEL_NAME, tip = L.WHEEL_INFO,
        get = function() return s.wheel.enabled end,
        set = function(v)
            s.wheel.enabled = v
            CK.ConsumableWheel:Fill()
        end,
        onY = function() Config:SetTab("wheels", "consumables") end, yVerb = L.V_SETTINGS })
    local V = CK.Vibration
    local vib = V:Settings()
    local events = 0
    for _, e in ipairs(V.EVENTS) do
        if vib.events[e.key] and vib.events[e.key].on then events = events + 1 end
    end
    b.check({ id = "m_vib", label = L.SEC_VIBRATIONS, status = format(L.STATUS_EVENTS, events), tip = L.TIP_MOD_VIBRATIONS,
        get = function() return vib.enabled end,
        set = function(v)
            vib.enabled = v
            if v then V:Play("pulse") else V:Stop() end
        end,
        onY = function() Config:SetTab("alerts", 1) end, yVerb = L.V_SETTINGS })
end

local function shortcutRows(b)
    local s = settings()
    local f, M = s.features, CK.Mapping
    b.header(L.SEC_SHORTCUT)
    b.check({ id = "sc_on", label = L.LBL_PANEL_SHORTCUT, tip = L.FEAT_SHORTCUT,
        get = function() return f.configShortcut end,
        set = function(v) f.configShortcut = v end })
    if not f.configShortcut then return end
    -- A, then hold a button and press a second one
    b.value({ id = "sc_combo", label = L.LBL_COMBINATION, indent = true, verb = L.V_CHANGE, tip = L.TIP_COMBINATION,
        text = function()
            return Config:IsCapturingChord() and L.LBL_HOLD_PRESS or M:ChordLabel(s.shortcut)
        end,
        onA = function()
            Config:CaptureChord(function(chord)
                if chord then
                    s.shortcut = chord
                    Config:Toast(format(L.TOAST_SHORTCUT, M:ChordLabel(chord)))
                end
                Config:Render()
            end)
        end })
    local default = CK.DEFAULT_SHORTCUT
    if s.shortcut.hold ~= default.hold or s.shortcut.press ~= default.press then
        b.button({ id = "sc_reset", label = format(L.LBL_BACK_TO, M:ChordLabel(default)), indent = true,
            tip = L.TIP_SHORTCUT_RESET,
            func = function() s.shortcut = { hold = default.hold, press = default.press } end })
    end
end

local function lookRows(b)
    local s = settings()
    b.header(L.SEC_LOOK)
    -- Picked: the game's own icons too (Glyphs.lua)
    local text = function() return GLYPH_STYLES[indexOf(GLYPH_STYLES, s.glyphStyle)].name end
    local function step(d)
        local i = (indexOf(GLYPH_STYLES, s.glyphStyle) - 1 + d) % #GLYPH_STYLES + 1
        CK:PickGlyphStyle(GLYPH_STYLES[i].key)
    end
    b.choice({ id = "glyph", label = L.LBL_GLYPHS, text = text, step = step, tip = L.TIP_GLYPHS })
    -- The game's interface shows them after a reload (no /reload to type)
    if not CK:GameGlyphsShown() then
        b.button({ id = "glyph_reload", label = L.LBL_GLYPHS_RELOAD, indent = true, tip = L.TIP_GLYPHS_RELOAD,
            verb = L.V_RELOAD, func = function()
                local reload = C_UI and C_UI.Reload or ReloadUI
                reload()
            end })
    end
    b.check({ id = "gicons", label = L.LBL_GAME_ICONS, tip = L.OPT_GAME_GLYPHS,
        get = function() return s.gameGlyphs end,
        set = function(v)
            s.gameGlyphs = v
            CK:UpdateGlyphs()
        end })
    text, step = pick(CK.FONTS, s, "font", function()
        CK:ApplyFont()
        CK:UpdateMethod()
    end)
    b.choice({ id = "font", label = L.OPT_FONT, text = text, step = step, tip = L.TIP_FONT })
    -- The gamepad UI's centre dot (OLED screens)
    local r = s.reticle
    local modes = {
        { key = "game", name = L.RET_GAME }, { key = "color", name = L.RET_COLOR },
        { key = "cycle", name = L.RET_CYCLE }, { key = "hidden", name = L.RET_HIDDEN },
    }
    b.choice({ id = "ret_mode", label = L.LBL_RETICLE, tip = L.TIP_RETICLE,
        text = function() return modes[indexOf(modes, r.mode)].name end,
        step = function(d)
            local i = (indexOf(modes, r.mode) - 1 + d) % #modes + 1
            CK.Reticle:SetMode(modes[i].key)
        end })
    b.choice({ id = "ret_color", label = L.LBL_RETICLE_COLOR, indent = true, disabled = r.mode ~= "color",
        tip = L.TIP_RETICLE_COLOR,
        text = function()
            local c = CK.Reticle.COLORS[r.color] or CK.Reticle.COLORS[1]
            return format("|cff%02x%02x%02x%s|r", c.rgb[1] * 255, c.rgb[2] * 255, c.rgb[3] * 255,
                L["RET_C_" .. c.key:upper()])
        end,
        step = function(d)
            r.color = ((r.color or 1) - 1 + d) % #CK.Reticle.COLORS + 1
            CK.Reticle:Apply()
        end })
end

-- At merchants (Automation.lua)
local function automationRows(b)
    local s = settings()
    local mods = s.modules
    b.header(L.SEC_AUTOMATION)
    b.check({ id = "a_junk", label = L.LBL_SELL_JUNK, tip = L.TIP_SELL_JUNK,
        get = function() return mods.sellJunk end, set = function(v) mods.sellJunk = v end })
    b.check({ id = "a_repair", label = L.LBL_AUTO_REPAIR, tip = L.TIP_AUTO_REPAIR,
        get = function() return mods.autoRepair end, set = function(v) mods.autoRepair = v end })
    if not mods.autoRepair then return end
    b.check({ id = "a_guild", label = L.LBL_GUILD_REPAIR, indent = true, tip = L.TIP_GUILD_REPAIR,
        get = function() return s.automation.guildRepair end, set = function(v) s.automation.guildRepair = v end })
end

---------------------------------------------------------------------------
-- Profiles (Profiles.lua), the last tab (asked): the character's sets
-- of buttons, replaced buttons and wheels; the one in use picked in a
-- list, by hand or with the talents (primary, secondary)
---------------------------------------------------------------------------
-- The list of the character's profiles; withNone: "none" first (and, for
-- talents not in use, withCopy: a copy made at the next change to them)
local function pickProfile(page, title, current, onChoose, withNone, withCopy)
    local Pr = CK.Profiles
    page:OpenPicker({
        kicker = L.SEC_PROFILES, title = title, rows = 8, current = current,
        lists = { { label = L.SEC_PROFILES, entries = function()
            local entries = {}
            if withCopy then entries[#entries + 1] = { action = "copy", name = L.PROFILE_SPEC_COPY } end
            if withNone then entries[#entries + 1] = { action = 0, name = L.PROFILE_NO_SET } end
            for _, set in ipairs(Pr:Sets()) do
                local tags = {}
                if set.active then tags[#tags + 1] = L.PROFILE_TAG_ACTIVE end
                if set.primary then tags[#tags + 1] = L.LBL_PROFILE_PRIMARY end
                if set.secondary then tags[#tags + 1] = L.LBL_PROFILE_SECONDARY end
                entries[#entries + 1] = { action = set.id, name = set.name,
                    sub = #tags > 0 and table.concat(tags, ", ") or nil }
            end
            return entries
        end } },
        onChoose = function(e)
            page.picker:Close()
            onChoose(e.action)
            Config:Render()
        end,
    })
end

local function profileRows(b, page)
    local Pr = CK.Profiles
    b.header(L.SEC_PROFILES)
    local sets = Pr:Sets()
    if #sets == 0 then
        b.info(L.PROFILE_DIAG_OFF)
        return
    end
    local activeId, activeName = Pr:ActiveSet()
    local function pick(...) return pickProfile(page, ...) end
    local function rename()
        Config:AskText({ kicker = L.SEC_PROFILES, title = L.PROFILE_NAME_PROMPT, text = activeName,
            onDone = function(text)
                if Pr:RenameSet(activeId, text) then Config:Toast(format(L.TOAST_PROFILE_RENAMED, text)) end
            end })
    end
    b.value({ id = "pr_active", label = L.LBL_PROFILE_ACTIVE, verb = L.V_CHANGE, tip = L.TIP_PROFILE_ACTIVE,
        text = function() return select(2, Pr:ActiveSet()) or "" end,
        onA = function()
            pick(L.LBL_PROFILE_ACTIVE, Pr:ActiveSet(), function(id) Pr:SetActive(id) end)
        end,
        onX = rename, xVerb = L.V_RENAME })
    b.button({ id = "pr_new", label = L.LBL_PROFILE_NEW, tip = L.TIP_PROFILE_NEW, verb = L.V_CREATE,
        disabled = #sets >= Pr.MAX_SETS, func = function() Pr:CreateSet() end })
    b.button({ id = "pr_rename", label = L.LBL_PROFILE_RENAME, tip = L.TIP_PROFILE_RENAME, verb = L.V_RENAME,
        func = rename })
    -- Two presses (no confirmation popup); never the last one
    b.button({ id = "pr_delete", label = format(L.LBL_PROFILE_DELETE, activeName or ""), danger = true,
        armedLabel = L.LBL_PROFILE_DELETE_ARMED, disabled = #sets <= 1, tip = L.TIP_PROFILE_DELETE,
        func = function()
            if Pr:DeleteSet(activeId) then Config:Toast(format(L.TOAST_PROFILE_DELETED, activeName or "")) end
        end })
end

local function talentRows(b, page)
    local Pr = CK.Profiles
    b.header(L.HDR_PROFILE_TALENTS)
    if #Pr:Sets() == 0 then
        b.info(L.PROFILE_DIAG_OFF)
        return
    end
    local function pick(...) return pickProfile(page, ...) end
    b.check({ id = "pr_auto", label = L.LBL_PROFILE_AUTO, tip = L.TIP_PROFILE_AUTO,
        get = function() return Pr:Auto() end, set = function(v) Pr:SetAuto(v) end })
    for group, key in ipairs({ "PRIMARY", "SECONDARY" }) do
        local label = L["LBL_PROFILE_" .. key]
        b.value({ id = "pr_spec" .. group, label = label, indent = true, disabled = not Pr:Auto(),
            verb = L.V_CHANGE, tip = L.TIP_PROFILE_SPEC,
            text = function()
                local plan, id = Pr:SpecPlan(group)
                return plan == "set" and Pr:SetName(id) or plan == "copy" and L.PROFILE_SPEC_COPY or L.PROFILE_NO_SET
            end,
            onA = function()
                local plan, id = Pr:SpecPlan(group)
                pick(label, id or (plan == "copy" and "copy") or 0, function(choice)
                    Pr:SetSpecSet(group, choice ~= 0 and choice or nil)
                end, true, group ~= Pr:SpecGroup())
            end })
    end
end

-- The first launch guide (Guide.lua), again from its first step
local function guideRows(b)
    b.header(L.SEC_GUIDE)
    b.button({ id = "g_open", label = L.LBL_GUIDE_OPEN, tip = L.TIP_SEC_GUIDE, verb = L.V_OPEN,
        func = function() CK.Guide:Open(1) end })
end

Config.pages.home = Config.NewRailPage({
    key = "home",
    sections = {
        { key = "modules", label = L.SEC_MODULES, tip = L.TIP_SEC_MODULES, rows = moduleRows },
        { key = "shortcut", label = L.SEC_SHORTCUT, tip = L.TIP_SEC_SHORTCUT, rows = shortcutRows },
        { key = "look", label = L.SEC_LOOK, tip = L.TIP_SEC_LOOK, rows = lookRows },
        { key = "gamepad", label = L.TAB_GAMEPAD, tip = L.TIP_SEC_DISPLAY, rows = function(b) CK.MapPage.DisplayRows(b) end },
        { key = "automation", label = L.SEC_AUTOMATION, tip = L.TIP_SEC_AUTOMATION, rows = automationRows },
        { key = "guide", label = L.SEC_GUIDE, tip = L.TIP_SEC_GUIDE, rows = guideRows },
    },
})

Config.pages.profiles = Config.NewRailPage({
    key = "profiles",
    sections = {
        { key = "profiles", label = L.SEC_PROFILES, tip = L.TIP_SEC_PROFILES, rows = profileRows },
        { key = "talents", label = L.HDR_PROFILE_TALENTS, tip = L.TIP_PROFILE_AUTO, rows = talentRows },
    },
})

---------------------------------------------------------------------------
-- Keyboard: opening, input, sticks, prediction, position. Module off:
-- each section only offers to turn it on.
---------------------------------------------------------------------------
local SIZES = {
    { scale = 0.8, name = L.SIZE_SMALL }, { scale = 1, name = L.SIZE_NORMAL },
    { scale = 1.25, name = L.SIZE_LARGE }, { scale = 1.5, name = L.SIZE_XL },
}
local LAYOUTS = {
    { key = "azerty", name = "AZERTY" }, { key = "qwerty", name = "QWERTY" },
    { key = "qwertz", name = "QWERTZ" }, { key = "qwerty_es", name = "QWERTY (español)" },
    { key = "qwerty_it", name = "QWERTY (italiano)" },
}
local CURVES = {
    { key = "linear", name = L.CURVE_LINEAR }, { key = "gentle", name = L.CURVE_GENTLE },
    { key = "fast", name = L.CURVE_FAST },
}
local MAGNETS = {
    { key = "none", name = L.MAGNET_NONE }, { key = "weak", name = L.MAGNET_WEAK },
    { key = "medium", name = L.MAGNET_MEDIUM }, { key = "strong", name = L.MAGNET_STRONG },
}
-- (ConsolePort's keyboard, ConsolePort.lua, no longer offered: kept in the
-- files, a choice of the past put back on the daisywheel by CK.CleanEntries)
local METHODS = { { key = "wheel", name = L.METHOD_WHEEL }, { key = "stick", name = L.METHOD_STICK } }

-- The module off: only its box
local function keyboardOff(b)
    local mods = settings().modules
    if mods.keyboard then return false end
    b.header(L.LBL_CHAT_KEYBOARD)
    b.check({ id = "k_module", label = L.LBL_CHAT_KEYBOARD, tip = L.TIP_KEYBOARD_OFF,
        get = function() return mods.keyboard end,
        set = function(v) mods.keyboard = v end })
    return true
end

local function openingRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    local f, mods = s.features, s.modules
    b.header(L.SEC_OPENING)
    b.check({ id = "k_auto", label = L.LBL_OPEN_WITH_CHAT, tip = L.OPT_AUTO,
        get = function() return s.autoOpen end, set = function(v) s.autoOpen = v end })
    b.check({ id = "k_pad", label = L.LBL_ONLY_GAMEPAD, indent = true, disabled = not s.autoOpen, tip = L.OPT_PAD_ONLY,
        get = function() return s.onlyWithGamepad end, set = function(v) s.onlyWithGamepad = v end })
    b.check({ id = "k_fields", label = L.LBL_OPEN_FIELDS, tip = L.OPT_FIELDS,
        get = function() return s.openFields end, set = function(v) s.openFields = v end })
    b.header(L.HDR_MESSAGES)
    b.check({ id = "k_sticky", label = L.LBL_CHANNEL_STICKS, tip = L.OPT_STICKY,
        get = function() return s.stickyChannel end, set = function(v) s.stickyChannel = v end })
    b.check({ id = "k_drafts", label = L.LBL_KEEP_DRAFTS, tip = L.FEAT_DRAFTS,
        get = function() return f.drafts end, set = function(v) f.drafts = v end })
    b.check({ id = "k_links", label = L.LBL_SHIFT_LINKS, tip = L.FEAT_LINKS,
        get = function() return f.linkCapture end, set = function(v) f.linkCapture = v end })
    b.check({ id = "k_ql", label = L.LBL_QUEST_LINKS, tip = L.MOD_QUEST_LINKS,
        get = function() return mods.questLinks end,
        set = function(v)
            mods.questLinks = v
            CK:Layout()
        end })
end

local function inputRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    b.header(L.SEC_INPUT)
    b.choice({ id = "k_method", label = L.OPT_METHOD, tip = L.TIP_METHOD,
        text = function() return METHODS[indexOf(METHODS, s.inputMethod)].name end,
        step = function(d)
            local i = (indexOf(METHODS, s.inputMethod) - 1 + d) % #METHODS + 1
            CK:SetInputMethod(METHODS[i].key)
        end })
    local text, step = pick(LAYOUTS, s, "kbLayout", function() CK:UpdateMethod() end)
    b.choice({ id = "k_layout", label = L.LBL_LAYOUT, indent = true, disabled = s.inputMethod ~= "stick",
        tip = L.TIP_LAYOUT, text = text, step = step })
    -- The daisywheel's look: each group of 4 in a ring, or the characters alone
    b.choice({ id = "k_dwlook", label = L.LBL_DW_LOOK, indent = true, disabled = s.inputMethod ~= "wheel",
        tip = L.TIP_DW_LOOK,
        text = function() return s.petalRings and L.DW_LOOK_RINGS or L.DW_LOOK_PLAIN end,
        step = function()
            s.petalRings = not s.petalRings
            CK:UpdateMethod()
        end })
    -- 4 preset sizes (/ec scale still sets any value)
    local function sizeIndex()
        local best, bestD = 2, math.huge
        for i, size in ipairs(SIZES) do
            local d = math.abs(size.scale - s.scale)
            if d < bestD then best, bestD = i, d end
        end
        return best, bestD < 0.01
    end
    b.choice({ id = "k_size", label = L.OPT_SCALE, tip = L.TIP_SIZE,
        text = function()
            local i, exact = sizeIndex()
            if exact then return format("%s (%d %%)", SIZES[i].name, SIZES[i].scale * 100 + 0.5) end
            return percent(s.scale)
        end,
        step = function(d)
            local i, exact = sizeIndex()
            if exact then
                i = math.min(#SIZES, math.max(1, i + d))
            else
                -- From a custom value: the next preset that way (none: as it is)
                i = nil
                for n = 1, #SIZES do
                    local preset = SIZES[d > 0 and n or (#SIZES + 1 - n)].scale
                    if (d > 0 and preset > s.scale) or (d < 0 and preset < s.scale) then
                        i = d > 0 and n or (#SIZES + 1 - n)
                        break
                    end
                end
            end
            if not i then return end
            s.scale = SIZES[i].scale
            if CK.frame then
                CK.frame:SetScale(s.scale)
                CK:PositionSendButton()
            end
        end })
end

local function sticksRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    b.header(L.SEC_STICKS)
    b.slider({ id = "k_dead", label = L.LBL_DEADZONE, tip = L.OPT_DEADZONE, min = 0.05, max = 0.40, stepSize = 0.05,
        fmt = percent, get = function() return s.deadzone end,
        set = function(v) s.deadzone = math.floor(v * 100 + 0.5) / 100 end })
    local text, step = pick(CURVES, s, "stickCurve")
    b.choice({ id = "k_curve", label = L.LBL_RESPONSE, tip = L.TIP_CURVE, text = text, step = step })
    text, step = pick(MAGNETS, s, "magnet")
    b.choice({ id = "k_magnet", label = L.LBL_MAGNET, tip = L.TIP_MAGNET, text = text, step = step })
    b.check({ id = "k_inv", label = L.LBL_INVERT, tip = L.OPT_INVERT,
        get = function() return s.invertY end, set = function(v) s.invertY = v end })
    b.check({ id = "k_line", label = L.LBL_CURSOR_LINE, tip = L.OPT_LINE,
        get = function() return s.showLine end,
        set = function(v)
            s.showLine = v
            CK:UpdateMethod()
        end })
end

local function predictionRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    b.header(L.SEC_PREDICTION)
    b.choice({ id = "k_lang", label = L.LBL_SUGGESTIONS, tip = L.OPT_LANG,
        text = function() return CK:GetLanguage().name end,
        step = function(d)
            local i = (indexOf(CK.LANGUAGES, CK:GetLanguage().key) - 1 + d) % #CK.LANGUAGES + 1
            CK:SetLanguage(CK.LANGUAGES[i].key)
        end })
    b.check({ id = "k_learn", label = L.OPT_LEARN, tip = L.TIP_LEARN,
        get = function() return s.learn end, set = function(v) s.learn = v end })
    local learned = CK.Predict:NumLearned()
    b.stat({ label = L.LBL_LEARNED_WORDS, text = BreakUpLargeNumbers and BreakUpLargeNumbers(learned) or tostring(learned) })
    -- Two presses to forget (no confirmation popup)
    b.button({ id = "k_forget", label = L.OPT_FORGET, danger = true, armedLabel = L.LBL_FORGET_ARMED,
        disabled = learned == 0, tip = format(L.TIP_FORGET, learned),
        func = function()
            CK.Predict:Forget()
            Config:Toast(L.FORGOT)
        end })
end

-- The quick phrases (Phrases.lua): written in their window itself (X)
local function phrasesRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    b.header(L.SEC_PHRASES)
    b.check({ id = "k_phchip", label = L.LBL_PHRASES_CHIP, tip = L.TIP_PHRASES_CHIP,
        get = function() return s.phrasesChip ~= false end,
        set = function(v)
            s.phrasesChip = v
            if CK.frame then
                CK:Layout()
                CK:UpdateSuggestions()
            end
        end })
    -- Two presses (no confirmation popup)
    b.button({ id = "k_phreset", label = L.LBL_PHRASES_RESET, danger = true, armedLabel = L.LBL_PHRASES_RESET_ARMED,
        disabled = s.phrases == nil, tip = L.TIP_PHRASES_RESET,
        func = function()
            CK.Phrases:Reset()
            Config:Toast(L.TOAST_PHRASES_RESET)
        end })
end

local function keyboardPositionRows(b)
    if keyboardOff(b) then return end
    local s = settings()
    b.header(L.SEC_POSITION)
    b.check({ id = "k_lock", label = L.OPT_LOCK, tip = L.TIP_KB_LOCK,
        get = function() return s.locked end,
        set = function(v)
            s.locked = v
            CK:UpdateLock()
        end })
    -- The split keyboard's only (the daisywheel has none)
    b.check({ id = "k_mouse", label = L.LBL_MOUSE_BUTTONS, tip = L.OPT_ACTIONS, disabled = s.inputMethod ~= "stick",
        get = function() return s.showActions end,
        set = function(v)
            s.showActions = v
            CK:ApplyLayout()
        end })
    b.button({ id = "k_reset", label = L.OPT_RESET_POS, tip = L.OPT_RESET_POS,
        func = function()
            CK.db.pos = nil
            if CK.frame then CK:RestorePosition() end
            Config:Toast(L.TOAST_KB_RESET)
        end })
end

Config.pages.keyboard = Config.NewRailPage({
    key = "keyboard",
    sections = {
        { key = "opening", label = L.SEC_OPENING, tip = L.TIP_SEC_OPENING, rows = openingRows },
        { key = "input", label = L.SEC_INPUT, tip = L.TIP_SEC_INPUT, rows = inputRows },
        { key = "sticks", label = L.SEC_STICKS, tip = L.TIP_SEC_STICKS, rows = sticksRows },
        { key = "prediction", label = L.SEC_PREDICTION, tip = L.TIP_SEC_PREDICTION, rows = predictionRows },
        { key = "position", label = L.SEC_POSITION, tip = L.TIP_SEC_KBPOS, rows = keyboardPositionRows },
        { key = "phrases", label = L.SEC_PHRASES, tip = L.TIP_SEC_PHRASES, rows = phrasesRows },
    },
})

---------------------------------------------------------------------------
-- Alerts: vibrations, supplies, quest items
---------------------------------------------------------------------------
-- The game's red messages and their voice (QuietErrors.lua)
local function errorRows(b)
    local f = settings().features
    b.header(L.SEC_ERRORS)
    b.check({ id = "e_text", label = L.LBL_ERROR_TEXT, tip = L.TIP_ERROR_TEXT,
        get = function() return f.hideErrorText == true end,
        set = function(v)
            f.hideErrorText = v
            CK.QuietErrors:Apply()
        end })
    b.check({ id = "e_voice", label = L.LBL_ERROR_VOICE, tip = L.TIP_ERROR_VOICE,
        get = function() return f.muteErrorVoice == true end,
        set = function(v)
            f.muteErrorVoice = v
            CK.QuietErrors:Apply()
        end })
end

local function vibrationRows(b)
    local V = CK.Vibration
    local s = V:Settings()
    b.header(L.SEC_VIBRATIONS)
    b.check({ id = "v_on", label = L.VIB_ENABLE, tip = s.enabled and L.TIP_MOD_VIBRATIONS or L.VIB_OFF_INFO,
        get = function() return s.enabled end,
        set = function(v)
            s.enabled = v
            if v then V:Play("pulse") else V:Stop() end
        end })
    if not s.enabled then return end
    b.slider({ id = "v_int", label = L.LBL_INTENSITY, indent = true, tip = L.VIB_INTENSITY, min = 0.2, max = 1,
        stepSize = 0.1, fmt = percent, get = function() return s.intensity end,
        set = function(v)
            s.intensity = math.floor(v * 10 + 0.5) / 10
            V:Play("pulse")
        end })
    for _, group in ipairs(V.GROUPS) do
        local events = V:GroupEvents(group)
        if #events > 0 then
            b.header(L["VIB_H_" .. group:upper()])
            for _, e in ipairs(events) do
                local cfg = s.events[e.key]
                b.event({ id = "v_" .. e.key, label = L["VIBS_" .. e.key:upper()], tip = L["VIB_E_" .. e.key:upper()],
                    on = function() return cfg.on end,
                    toggle = function()
                        cfg.on = not cfg.on
                        if cfg.on then V:Play(cfg.pattern) end
                    end,
                    pattern = function() return cfg.on and L["VIB_P_" .. cfg.pattern:upper()] or L.VIB_OFF end,
                    -- A pattern picked turns the event on
                    step = function(d)
                        cfg.pattern = V:NextPattern(cfg.pattern, d)
                        cfg.on = true
                        V:Play(cfg.pattern)
                    end,
                    onY = function()
                        V:Play(cfg.pattern)
                        Config:Toast(format(L.TOAST_VIB_TEST, L["VIB_P_" .. cfg.pattern:upper()]))
                    end, yVerb = L.V_TEST })
            end
        end
    end
end

local DIR_NAMES = { right = "SUP_DIR_RIGHT", left = "SUP_DIR_LEFT", down = "SUP_DIR_DOWN", up = "SUP_DIR_UP" }

local function suppliesRows(b, page)
    local S = CK.Supplies
    local s = settings().supplies
    b.header(L.SEC_SUPPLIES)
    b.check({ id = "s_on", label = L.LBL_SUPPLY_BUTTONS, tip = L.SUP_ENABLE,
        get = function() return s.enabled end,
        set = function(v)
            s.enabled = v
            S:Refresh()
        end })
    if not s.enabled then return end
    -- A rogue's poisons as one button, their menu (Poisons.lua)
    local _, class = UnitClass("player")
    if class == "ROGUE" then
        b.check({ id = "s_poisons", label = L.LBL_POISON_MENU, indent = true, tip = L.TIP_POISON_MENU,
            get = function() return s.poisonMenu == true end,
            set = function(v)
                s.poisonMenu = v
                S:Refresh()
            end })
    end
    b.header(L.SUP_H_TRACKED)
    for _, r in ipairs(S:Resources()) do
        local cfg = r.cfg
        b.check({ id = "s_" .. r.key, label = r.name, status = tostring(r.count),
            tip = format(L.TIP_RESOURCE, r.count, cfg.low, cfg.critical),
            get = function() return cfg.on end,
            set = function(v)
                cfg.on = v
                S:Refresh()
            end })
        if cfg.on then
            local step = S.Step(r.kind)
            b.choice({ id = "s_low_" .. r.key, label = L.SUP_LOW, indent = true, tip = L.TIP_LOW,
                text = function() return tostring(cfg.low) end,
                step = function(d) S:SetThreshold(cfg, "low", cfg.low + d * step) end })
            b.choice({ id = "s_crit_" .. r.key, label = L.SUP_CRITICAL, indent = true, tip = L.TIP_CRITICAL,
                text = function() return tostring(cfg.critical) end,
                step = function(d) S:SetThreshold(cfg, "critical", cfg.critical + d * step) end })
        end
        if r.custom then
            b.button({ id = "s_rm_" .. r.key, label = L.SUP_REMOVE, indent = true, tip = L.TIP_REMOVE,
                func = function()
                    S:RemoveItem(r.id)
                    Config:Toast(format(L.TOAST_REMOVED, r.name))
                end })
        end
    end
    -- The picker, one list: the bags
    b.button({ id = "s_add", label = L.LBL_ADD_BAGS, tip = L.SUP_ADD_SHOW, verb = L.V_OPEN,
        func = function()
            page:OpenPicker({
                kicker = L.SEC_SUPPLIES, title = L.LBL_ADD_BAGS, rows = 9,
                lists = { { label = L.LIST_BAGS, entries = function()
                    local entries = { { header = L.HDR_YOUR_BAGS } }
                    for _, item in ipairs(S:BagItems()) do
                        entries[#entries + 1] = { action = item.id, name = item.name, icon = item.icon, sub = tostring(item.count) }
                    end
                    if #entries == 1 then entries = {} end
                    return entries
                end } },
                onChoose = function(e)
                    S:AddItem(e.action)
                    page.picker:Close()
                    Config:Toast(format(L.TOAST_TRACKED, e.name))
                end,
            })
        end })
    b.header(L.HDR_BUTTONS)
    b.choice({ id = "s_dir", label = L.LBL_DIRECTION, tip = L.TIP_DIRECTION,
        text = function() return L[DIR_NAMES[s.layout] or "SUP_DIR_RIGHT"] end,
        step = function(d)
            local i = (indexOf(S.DIRECTIONS, s.layout) - 1 + d) % #S.DIRECTIONS + 1
            s.layout = S.DIRECTIONS[i].key
            S:Refresh()
        end })
    local sizes = { L.SIZE_SMALL, L.SIZE_NORMAL, L.SIZE_LARGE }
    b.choice({ id = "s_size", label = L.SUP_SIZE, tip = L.TIP_SUP_SIZE,
        text = function() return sizes[s.size] or sizes[2] end,
        step = function(d)
            s.size = ((s.size or 2) - 1 + d) % #sizes + 1
            S:Refresh()
        end })
    b.check({ id = "s_lock", label = L.OPT_LOCK, tip = L.SUP_LOCK,
        get = function() return s.locked end, set = function(v) s.locked = v end })
    b.button({ id = "s_move", label = L.SUP_MOVE, tip = L.TIP_SUP_MOVE,
        func = function()
            Config:BeginPlacement(S)
            S:StartPlacement()
        end })
    b.button({ id = "s_reset", label = L.SUP_RESET, tip = L.SUP_RESET,
        func = function()
            S:ResetPosition()
            Config:Toast(L.TOAST_SUP_RESET)
        end })
end

local function questRows(b)
    local s = settings()
    local mods, f = s.modules, s.features
    b.header(L.SEC_QUESTITEMS)
    b.check({ id = "q_on", label = L.SEC_QUESTITEMS, tip = L.MOD_QUEST_ITEMS,
        get = function() return mods.questItems end,
        set = function(v)
            mods.questItems = v
            if v then
                CK.QuestItems:Refresh()
            else
                CK.QuestItems:RefreshBorders()
            end
            CK.QuestPlates:Apply()
        end })
    if not mods.questItems then return end
    b.check({ id = "q_tip", label = L.LBL_QI_TOOLTIP, indent = true, tip = L.FEAT_QUEST_TOOLTIP,
        get = function() return f.questTooltip end, set = function(v) f.questTooltip = v end })
    b.check({ id = "q_glow", label = L.LBL_QI_GLOW, indent = true, tip = L.FEAT_QUEST_GLOW,
        get = function() return f.questGlow end,
        set = function(v)
            f.questGlow = v
            CK.QuestItems:RefreshBorders()
        end })
    -- (asked) the ones no quest needs any more
    b.check({ id = "q_done", label = L.LBL_QI_DONE, indent = true, tip = L.FEAT_QUEST_DONE,
        get = function() return f.questDone end,
        set = function(v)
            f.questDone = v
            CK.QuestItems:Refresh()
        end })
    b.check({ id = "q_sell", label = L.LBL_QI_SELL, indent = true, tip = L.FEAT_QUEST_SELL,
        get = function() return f.questSellAlert end, set = function(v) f.questSellAlert = v end })
    b.check({ id = "q_hover", label = L.LBL_QI_HOVER, indent = true, tip = L.FEAT_QUEST_HOVER,
        get = function() return f.questHoverAlert end, set = function(v) f.questHoverAlert = v end })
    b.check({ id = "q_plates", label = L.LBL_QI_PLATES, indent = true, tip = L.FEAT_QUEST_PLATES,
        get = function() return f.questPlates ~= false end,
        set = function(v)
            f.questPlates = v
            CK.QuestPlates:Apply()
        end })
end

-- Marks in the bags (Upgrades.lua)
local function inventoryRows(b)
    local mods = settings().modules
    b.header(L.SEC_INVENTORY)
    b.check({ id = "i_up", label = L.LBL_UPGRADES, status = function() return CK.Upgrades:ByStats() and L.STATUS_CLASS_STATS or L.STATUS_ITEM_LEVEL end, tip = L.TIP_UPGRADES,
        extra = function() return CK.Upgrades:ScaleText() end,
        get = function() return mods.upgrades end,
        set = function(v)
            mods.upgrades = v
            CK.Upgrades:Refresh()
        end })
end

-- Auction house prices (AuctionPrices.lua)
local function auctionRows(b, page)
    local AP = CK.AuctionPrices
    local s = settings().auction
    b.header(L.SEC_AUCTION)
    b.check({ id = "ah_on", label = L.LBL_AH_ON, tip = L.TIP_AH_ON,
        get = function() return s.enabled end,
        set = function(v)
            s.enabled = v
            AP:Apply()
        end })
    if not s.enabled then return end
    b.check({ id = "ah_marks", label = L.LBL_AH_MARKS, indent = true, tip = L.TIP_AH_MARKS,
        get = function() return s.marks end,
        set = function(v)
            s.marks = v
            AP:RefreshMarks()
        end })
    b.check({ id = "ah_de", label = L.LBL_AH_DE, indent = true, tip = L.TIP_AH_DE,
        get = function() return s.disenchant ~= false end,
        set = function(v)
            s.disenchant = v
            AP:RefreshMarks()
        end })
    -- Each recipe's profit in the professions window (CraftProfit.lua)
    b.check({ id = "ah_crafts", label = L.LBL_AH_CRAFTS, indent = true, tip = L.TIP_AH_CRAFTS,
        get = function() return s.crafts == true end,
        set = function(v)
            s.crafts = v
            CK.CraftProfit:Apply()
        end })
    b.info(AP:StatusText())
    -- Items left out (asked: arrows, a fish bowl...): untick to take one back
    b.header(L.AH_H_IGNORED)
    for _, e in ipairs(AP:IgnoredList()) do
        b.check({ id = "ah_ign_" .. e.id, label = e.name, tip = L.TIP_AH_IGNORED_ITEM,
            get = function() return AP:Ignored(e.id) end,
            set = function(v)
                AP:SetIgnored(e.id, v)
                if not v then Config:Toast(format(L.TOAST_AH_UNIGNORED, e.name)) end
            end })
    end
    b.button({ id = "ah_ign_add", label = L.LBL_AH_IGNORE_ADD, tip = L.TIP_AH_IGNORE_ADD, verb = L.V_OPEN,
        func = function()
            page:OpenPicker({
                kicker = L.SEC_AUCTION, title = L.LBL_AH_IGNORE_ADD, rows = 9,
                lists = { { label = L.LIST_BAGS, entries = function()
                    local entries = { { header = L.HDR_YOUR_BAGS } }
                    for _, item in ipairs(AP:BagItemsToIgnore()) do
                        entries[#entries + 1] = { action = item.id, name = item.name, icon = item.icon, sub = tostring(item.count) }
                    end
                    if #entries == 1 then entries = {} end
                    return entries
                end } },
                onChoose = function(e)
                    AP:SetIgnored(e.action, true)
                    page.picker:Close()
                    Config:Toast(format(L.TOAST_AH_IGNORED, e.name))
                end,
            })
        end })
end

-- What was forgotten, said (Reminders.lua)
local function reminderRows(b)
    local s = settings().reminders
    b.header(L.SEC_REMINDERS)
    b.check({ id = "r_track", label = L.LBL_REMIND_TRACKING, tip = L.TIP_REMIND_TRACKING,
        get = function() return s.tracking == true end,
        set = function(v)
            s.tracking = v
            CK.Reminders:Check()
        end })
    local _, class = UnitClass("player")
    if class == "ROGUE" then
        b.check({ id = "r_poisons", label = L.LBL_REMIND_POISONS, tip = L.TIP_REMIND_POISONS,
            get = function() return s.poisons == true end,
            set = function(v)
                s.poisons = v
                CK.Reminders:Check()
            end })
    end
end

Config.pages.alerts = Config.NewRailPage({
    key = "alerts",
    sections = {
        { key = "vibrations", label = L.SEC_VIBRATIONS, tip = L.TIP_SEC_VIBRATIONS, rows = vibrationRows },
        { key = "supplies", label = L.SEC_SUPPLIES, tip = L.SUP_INFO, rows = suppliesRows },
        { key = "quest", label = L.SEC_QUESTITEMS, tip = L.TIP_SEC_QUESTITEMS, rows = questRows },
        { key = "inventory", label = L.SEC_INVENTORY, tip = L.TIP_SEC_INVENTORY, rows = inventoryRows },
        { key = "auction", label = L.SEC_AUCTION, tip = L.TIP_SEC_AUCTION, rows = auctionRows },
        { key = "errors", label = L.SEC_ERRORS, tip = L.TIP_SEC_ERRORS, rows = errorRows },
        { key = "reminders", label = L.SEC_REMINDERS, tip = L.TIP_SEC_REMINDERS, rows = reminderRows },
    },
})

-- Hunters: their effects on the target, timed (TargetTimers.lua)
local function targetRows(b)
    local s = settings().targetTimers
    local T = CK.TargetTimers
    b.header(L.SEC_TARGET_TIMERS)
    b.check({ id = "tt_on", label = L.LBL_TARGET_TIMERS, tip = L.TIP_TARGET_TIMERS,
        get = function() return s.enabled == true end,
        set = function(v)
            s.enabled = v
            T:Refresh()
        end })
    if not s.enabled then return end
    -- The hawks as the game's icons (by default), with the debuffs or as bars
    local names = { icons = L.TT_ICONS, debuffs = L.TT_DEBUFFS, bars = L.TT_BARS }
    b.choice({ id = "tt_display", label = L.LBL_TT_DISPLAY, indent = true, tip = L.TIP_TT_DISPLAY,
        text = function() return names[T:Display()] end,
        step = function(d)
            local displays, at = T.Displays(), 1
            for i, key in ipairs(displays) do if key == T:Display() then at = i end end
            s.display = displays[(at - 1 + d) % #displays + 1]
            T:Refresh()
        end })
    if T:Display() ~= "bars" then return end
    b.slider({ id = "tt_thick", label = L.LBL_TT_THICKNESS, indent = true, tip = L.TIP_TT_THICKNESS,
        min = 0, max = 24, stepSize = 1,
        -- 0: the plate's cast bar's own
        fmt = function(v) return v < 1 and L.TT_AUTO or format("%d px", v) end,
        get = function() return s.thickness or 0 end,
        set = function(v)
            s.thickness = math.floor(v + 0.5)
            T:Refresh()
        end })
    -- The gap under the cast bar (room for its spell name)
    b.slider({ id = "tt_gap", label = L.LBL_TT_SPACING, indent = true, tip = L.TIP_TT_SPACING,
        min = -30, max = 30, stepSize = 1, fmt = function(v) return format("%d px", v) end,
        get = function() return s.spacing or 2 end,
        set = function(v)
            s.spacing = math.floor(v + 0.5)
            T:Refresh()
        end })
end

-- Hunters only: their section, last (the class known at login)
function Config.AddTargetSection()
    local page = Config.pages.alerts
    local _, class = UnitClass("player")
    if class ~= "HUNTER" or page.hasTargetTimers then return end
    page.hasTargetTimers = true
    table.insert(page.def.sections, { key = "targettimers", label = L.SEC_TARGET_TIMERS,
        tip = L.TIP_SEC_TARGET_TIMERS, rows = targetRows })
end

---------------------------------------------------------------------------
-- Wheels: the player's own (a grid of cards, MyWheels.lua, each opening its
-- editor), the consumables wheel, where every wheel opens
---------------------------------------------------------------------------
local function consumableRows(b)
    local W = CK.ConsumableWheel
    local s = settings().wheel
    b.header(L.WHEEL_NAME)
    b.check({ id = "cw_on", label = L.LBL_USE_WHEEL, tip = L.WHEEL_INFO,
        get = function() return s.enabled end,
        set = function(v)
            s.enabled = v
            W:Fill()
        end })
    b.check({ id = "cw_var", label = L.LBL_ALL_VARIANTS, indent = true, disabled = not s.enabled, tip = L.WHEEL_VARIANTS,
        get = function() return s.variants end,
        set = function(v)
            s.variants = v
            W:Fill()
        end })
    b.check({ id = "cw_seated", label = L.LBL_STAY_SEATED, tip = L.TIP_STAY_SEATED,
        get = function() return s.staySeated end,
        set = function(v)
            s.staySeated = v
            if not v and W.seated then W.seated:Hide() end
        end })
    b.check({ id = "cw_bandage", label = L.LBL_STILL_BANDAGING, tip = L.TIP_STILL_BANDAGING,
        get = function() return s.stillBandaging end,
        set = function(v)
            s.stillBandaging = v
            if not v and W.seated then W.seated:Hide() end
        end })
    b.header(L.WHEEL_H_CATEGORIES)
    for _, cat in ipairs(W.CATEGORIES) do
        b.check({ id = "cat_" .. cat, label = L["WHEEL_CAT_" .. cat:upper()], disabled = not s.enabled,
            tip = L.TIP_WHEEL_CAT,
            get = function() return s.categories[cat] end,
            set = function(v)
                s.categories[cat] = v
                W:Fill()
            end })
    end
end

-- The usable items' wheel (asked): what it holds now, each shown or hidden
local function usableRows(b)
    local W = CK.ConsumableWheel
    local s = settings().wheel
    b.header(L.USABLE_WHEEL_NAME)
    b.check({ id = "usable_on", label = L.LBL_USE_WHEEL, tip = L.USABLE_INFO,
        get = function() return s.usableEnabled ~= false end,
        set = function(v)
            s.usableEnabled = v
            W:Fill()
        end })
    local list = W:UsableCandidates()
    if #list == 0 then
        b.info(L.USABLE_EMPTY)
        return
    end
    for _, c in ipairs(list) do
        local icon = C_Item.GetItemIconByID and C_Item.GetItemIconByID(c.id)
        local name = c.name or ("item:" .. c.id)
        local label = icon and format("|T%s:16:16:0:0|t %s", icon, name) or name
        b.check({ id = "uw_" .. c.id, label = label,
            tip = c.quest and (L.WHEEL_CAT_QUEST .. ". " .. L.TIP_USABLE_ITEM) or L.TIP_USABLE_ITEM,
            get = function() return not (CK.db.settings.wheel.usableHidden or {})[c.id] end,
            set = function(v) W:SetUsableHidden(c.id, not v) end })
    end
end

-- How every wheel opens: pressed (open, A uses, press again closes) or held
local function wheelOpenRows(b)
    local s = settings().wheel
    b.header(L.SEC_WHEEL_OPEN)
    b.check({ id = "w_hold", label = L.LBL_WHEEL_HOLD,
        tip = function() return format(L.TIP_WHEEL_HOLD, CK.ConsumableWheel.StickWords()) end,
        get = function() return s.hold end,
        set = function(v)
            s.hold = v
            CK.ConsumableWheel:Fill()
        end })
    -- The stick that aims (asked): left or right
    b.choice({ id = "w_stick", label = L.LBL_WHEEL_STICK, tip = L.TIP_WHEEL_STICK,
        text = function() return s.aimStick == "right" and L.STICK_RIGHT or L.STICK_LEFT end,
        step = function()
            s.aimStick = s.aimStick == "right" and "left" or "right"
            CK.ConsumableWheel:Fill()
            CK.ConsumableWheel:SyncStickKeys()
        end })
    -- The right stick let go uses (asked; off by default: a press confirms)
    b.check({ id = "w_letgo", label = L.LBL_WHEEL_LETGO, indent = true, disabled = s.aimStick ~= "right",
        tip = L.TIP_WHEEL_LETGO,
        get = function() return s.stickRelease == true end,
        set = function(v)
            s.stickRelease = v
            CK.ConsumableWheel:Fill()
            CK.ConsumableWheel:SyncStickKeys()
        end })
end

local function wheelPositionRows(b)
    local W = CK.ConsumableWheel
    local s = settings().wheel
    b.header(L.SEC_POSITION)
    b.check({ id = "w_lock", label = L.OPT_LOCK, tip = L.TIP_WHEEL_LOCK,
        get = function() return s.locked end, set = function(v) s.locked = v end })
    b.button({ id = "w_move", label = L.SUP_MOVE, tip = L.WHEEL_MOVE,
        func = function()
            Config:BeginPlacement(W)
            W:StartPlacement()
        end })
    b.button({ id = "w_reset", label = L.LBL_BACK_TO_CENTER, tip = L.WHEEL_RESET,
        func = function()
            W:ResetPosition()
            Config:Toast(L.TOAST_WHEEL_RESET)
        end })
end

---------------------------------------------------------------------------
-- The tabbed wheel (WheelTabs.lua): its button, its tabs (ticked, moved)
---------------------------------------------------------------------------
local function refresh() if Config:IsOpen() then Config:Render() end end

local TAB_TIPS = { heal = "TIP_TAB_HEAL", food = "TIP_TAB_FOOD", usable = "TIP_TAB_USABLE", emotes = "TIP_TAB_EMOTES" }
local function tabRows(b)
    local T = CK.WheelTabs
    local G = CK.Guide
    b.header(L.TABS_NAME)
    b.value({ id = "tabs_key", label = L.TABS_BUTTON, tip = L.TIP_TABS_BUTTON, verb = L.V_CHOOSE,
        text = function()
            if G.mode == "bind" and G.binding == "wheel:tabs" then return L.TABS_BIND_NOW end
            local keys = G.KeysOf("wheel:tabs")
            return #keys > 0 and table.concat(keys, ", ", 1, math.min(2, #keys)) or L.LBL_NO_BUTTON
        end,
        onA = function()
            G:StartBind("wheel:tabs", { render = refresh, refused = function(why) Config:Toast(why, true) end })
        end })
    b.check({ id = "tabs_all", label = L.TABS_ALL, tip = L.TIP_TABS_ALL,
        get = function() return settings().wheel.tabsOnAll ~= false end,
        set = function(v)
            settings().wheel.tabsOnAll = v and true or false
            CK.ConsumableWheel:Fill()
        end })
    b.header(L.TABS_H)
    for _, tab in ipairs(T:List()) do
        local id = tab.id
        b.check({ id = "tab_" .. id, label = T:Name(id), get = function() return tab.on end,
            tip = L[TAB_TIPS[id] or (id:find("^chat:") and "TIP_TAB_CHAT" or "TIP_TAB_OWN")] .. "\n\n" .. L.TIP_TAB,
            set = function(v)
                if not T:SetOn(id, v) then Config:Toast(format(L.TABS_FULL, T.MAX), true) end
            end,
            onMove = function(delta) return T:Move(id, delta) and "tab_" .. id or nil end })
    end
    b.button({ id = "tabs_reset", label = L.TABS_RESET, tip = L.TIP_TABS_RESET,
        disabled = function() return #(settings().wheel.tabs or {}) == 0 end,
        func = function()
            T:Reset()
            Config:Toast(L.TOAST_TABS_RESET)
        end })
end

-- Its emotes: which are in the wheel
local function emoteRows(b)
    local T = CK.WheelTabs
    b.header(L.SEC_EMOTES)
    b.info(L.EMOTES_INFO)
    for _, e in ipairs(T.EMOTES) do
        b.check({ id = "emote_" .. e.token, label = T.EmoteLabel(e), title = L["EMOTE_" .. e.token], tip = L.TIP_EMOTE,
            get = function() return T:EmoteOn(e.token) end,
            set = function(v) T:SetEmote(e.token, v) end })
    end
end

-- Its phrases, a language at a time: rewritten, moved, deleted, added
local phraseLang
local function languageName(lang)
    for _, l in ipairs(CK.LANGUAGES) do if l.key == lang then return l.name end end
    return lang
end
local function phraseRows(b)
    local T = CK.WheelTabs
    phraseLang = phraseLang or T.CLIENT
    local lang = phraseLang
    b.header(L.SEC_WHEEL_PHRASES)
    b.choice({ id = "ph_lang", label = L.LBL_PHRASE_LANG, tip = L.TIP_PHRASE_LANG,
        text = function() return languageName(phraseLang) end,
        step = function(d)
            for i, l in ipairs(T.LANGS) do
                if l == phraseLang then
                    phraseLang = T.LANGS[(i - 1 + d) % #T.LANGS + 1]
                    return
                end
            end
        end })
    local list = T:Phrases(lang)
    for i, text in ipairs(list) do
        local id = "ph_" .. i
        b.value({ id = id, label = text, text = tostring(i), tip = L.TIP_PHRASE, verb = L.V_EDIT,
            onA = function()
                Config:AskText({ kicker = L.SEC_WHEEL_PHRASES, text = text, help = L.PHRASE_HELP, maxLetters = 240,
                    onDone = function(new) T:SetPhrase(lang, i, new) end })
            end,
            onMove = function(delta) return T:MovePhrase(lang, i, delta) and "ph_" .. (i + delta) or nil end,
            -- Deleted at the second press
            onY = function()
                if Config:IsArmed(id) then
                    Config:Disarm()
                    T:SetPhrase(lang, i, "")
                else
                    Config:Arm(id, "Y")
                end
            end,
            yVerb = L.V_DELETE })
    end
    b.button({ id = "ph_add", label = L.PHRASE_ADD, tip = L.TIP_PHRASE_ADD,
        func = function()
            if #T:Phrases(lang) >= T.MAX_PHRASES then
                return Config:Toast(format(L.PHRASE_FULL, T.MAX_PHRASES), true)
            end
            Config:AskText({ kicker = L.SEC_WHEEL_PHRASES, text = "", help = L.PHRASE_HELP, maxLetters = 240,
                onDone = function(new) T:AddPhrase(lang, new) end })
        end })
    b.button({ id = "ph_reset", label = L.PHRASE_RESET, tip = L.TIP_PHRASE_RESET, danger = true, armedLabel = L.LBL_PRESS_AGAIN,
        disabled = not T:PhrasesChanged(lang),
        func = function()
            T:ResetPhrases(lang)
            Config:Toast(L.TOAST_PHRASE_RESET)
        end })
end

---------------------------------------------------------------------------
-- The wheels' look (WheelLooks.lua): its two pictures side by side, the one
-- picked for every big wheel
---------------------------------------------------------------------------
local LookCards = { cell = 1 }
do
    local K = CK.ConfigKit
    local KC = K.C
    local CARD = 184
    local NAMES = { crown = { "LOOK_CROWN", "TIP_LOOK_CROWN", "ck_look_card_crown" },
        ring = { "LOOK_RING", "TIP_LOOK_RING", "ck_look_card_ring" } }
    function LookCards:Build(list)
        local f = CK.NewFrame("Frame", nil, list)
        f:SetAllPoints()
        f:Hide()
        self.frame = f
        local head = K.Text(f, 15, KC.title)
        head:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 2, -25)
        head:SetText(L.SEC_WHEEL_LOOK)
        local line = K.Solid(f, KC.line2, 1, "BORDER")
        line:SetHeight(1)
        line:SetPoint("TOPLEFT", 0, -30)
        line:SetPoint("TOPRIGHT", 0, -30)
        f.cards = {}
        for i, key in ipairs(CK.WheelLooks.LOOKS) do
            local c = CK.NewFrame("Button", nil, f)
            c:SetSize(CARD, CARD + 34)
            c:SetPoint("TOPLEFT", (i - 1) * (CARD + 12), -40)
            c.box = K.Box(c, 4, 2, "BACKGROUND")
            c.box:SetPoints(c)
            c.art = c:CreateTexture(nil, "ARTWORK")
            c.art:SetTexture(K.TEX .. NAMES[key][3])
            c.art:SetPoint("TOP", 0, -8)
            c.art:SetSize(CARD - 16, CARD - 16)
            c.name = K.Text(c, 16, KC.cream)
            c.name:SetPoint("BOTTOM", 0, 10)
            c.name:SetJustifyH("CENTER")
            c:SetScript("OnClick", function()
                local page = Config:Page()
                if page.SetZone then page:SetZone("list") end
                LookCards.cell = i
                LookCards:Pick()
            end)
            f.cards[i] = c
        end
    end
    function LookCards:Render(_, focused)
        for i, c in ipairs(self.frame.cards) do
            local key = CK.WheelLooks.LOOKS[i]
            local on = CK.WheelLooks:Key() == key
            local here = focused and i == self.cell
            c.box:SetColors(KC.boxBg, 0.9, here and KC.focus or (on and KC.slot or KC.line1), 1)
            c.name:SetText(on and format("%s (%s)", L[NAMES[key][1]], L.WHEEL_TYPE_CURRENT) or L[NAMES[key][1]])
            c.name:SetTextColor(unpack(on and KC.focus or KC.cream))
            c.art:SetAlpha((on or here) and 1 or 0.6)
        end
    end
    function LookCards:Pick()
        local key = CK.WheelLooks.LOOKS[self.cell]
        if CK.WheelLooks:Key() ~= key then
            CK.WheelLooks:Set(key)
            Config:Toast(format(L.TOAST_LOOK, L[NAMES[key][1]]))
        end
        Config:Render()
    end
    function LookCards:Press(_, name)
        if name == "LEFT" then
            if self.cell == 1 then return false end
            self.cell = 1
        elseif name == "RIGHT" then
            self.cell = 2
        elseif name == "A" then
            self:Pick()
            return true
        else
            return name == "UP" or name == "DOWN"
        end
        Config:Render()
        return true
    end
    function LookCards:Detail()
        local key = CK.WheelLooks.LOOKS[self.cell]
        return { title = L[NAMES[key][1]], body = L[NAMES[key][2]] .. "\n\n" .. L.LOOK_INFO }
    end
    function LookCards:Help()
        local H = K.H
        return { H({ "DPAD_LR" }, L.V_MOVE), H({ "A" }, L.V_CHOOSE, "A"), H({ "LB", "RB" }, L.V_TAB, "RB"),
            H({ "B" }, L.V_BACK, "B") }
    end
end

Config.pages.wheels = CK.MyWheels:TabPage(Config.NewRailPage({
    key = "wheels",
    sections = {
        { key = "tabs", label = L.SEC_TABS, tip = L.TABS_INFO, rows = tabRows },
        { key = "mine", label = L.MYWHEEL_H, tip = L.MYWHEEL_INFO, view = CK.MyWheels.Grid },
        { key = "consumables", label = L.SEC_CONSUMABLES, rows = consumableRows,
            tip = function() return format(L.WHEEL_INFO2, CK.ConsumableWheel.StickWords()) end },
        { key = "usable", label = L.SEC_USABLE, tip = L.USABLE_INFO, rows = usableRows },
        { key = "emotes", label = L.SEC_EMOTES, tip = L.EMOTES_INFO, rows = emoteRows },
        { key = "phrases", label = L.SEC_WHEEL_PHRASES, tip = L.WHEEL_PHRASES_INFO, rows = phraseRows },
        { key = "look", label = L.SEC_WHEEL_LOOK, tip = L.LOOK_INFO, view = LookCards },
        { key = "open", label = L.SEC_WHEEL_OPEN, tip = L.TIP_SEC_WHEEL_OPEN, rows = wheelOpenRows },
        { key = "position", label = L.SEC_POSITION, tip = L.TIP_SEC_WHEELPOS, rows = wheelPositionRows },
    },
}))

---------------------------------------------------------------------------
-- The game's settings panel (Escape > Options > AddOns > Controller
-- Keyboard) only points to the addon's own panel. Plain buttons: no
-- dropdowns or StaticPopups, which go through WoW Forever's gamepad UI.
---------------------------------------------------------------------------
function CK:RegisterOptions()
    if self.optionsPanel then return end
    local panel = CK.NewFrame("Frame")
    panel.name = "Easy Controller - Forever"
    panel:Hide()
    self.optionsPanel = panel

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("Easy Controller - Forever")
    local sub = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", 16, -40)
    sub:SetText(L.OPT_SUBTITLE)
    local hint = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    hint:SetPoint("TOPLEFT", 16, -70)
    hint:SetWidth(560)
    hint:SetJustifyH("LEFT")
    hint:SetText(L.CFG_SETTINGS_HINT)
    -- (CK.GameWindowButton: in the game's options, reached by its gamepad
    -- navigation)
    local open = CK.GameWindowButton(nil, panel, function() CK.Config:OpenWhenFree() end)
    open:SetSize(240, 26)
    open:SetPoint("TOPLEFT", 16, -120)
    open:SetText(L.CFG_OPEN)

    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(panel)
    end
end
