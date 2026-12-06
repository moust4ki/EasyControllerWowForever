local _, CK = ...

-- X attacks only the chosen target (asked; off by default). In its gamepad
-- mode the game picks enemies for you, through temporary settings
-- (Blizzard_Gamepad/Core.lua):
--   SoftTargetEnemy 1: the enemy in front; its X, with nothing targeted,
--     targets it and attacks it ("Attackable soft enemy",
--     Blizzard_GamepadActionBars/MainActionBarFrame.lua);
--   TargetEnemyAttacker 1 (build 71139): an enemy attacking you becomes your
--     target, and X attacks it ("Attackable target"; reported: "it seems to
--     soft target after a fight");
--   TargetAutoEnemy 1 (build 71139): a harmful spell cast with nothing
--     targeted picks an enemy.
-- That X is the game's own button and can't be changed: the option sets
-- these to 0 instead, in the gamepad mode only. X still talks, loots and
-- gathers (the soft interact, apart). The friendly auto target and
-- TargetAutoLock stay the game's. Left as the game made it (71139): X with
-- nothing targeted attacks the enemy right under the reticle ("Attackable
-- mouseover (reticle) enemy"), aimed, no setting for it.
--
-- The game sets its values again at each switch to its gamepad mode: set
-- again after it (and if the game says a setting changed). Turned off: the
-- game's own values back (1 in its gamepad mode, none outside it).
local ST = {}
CK.SoftTarget = ST

-- The settings, and the game's value of each in its gamepad mode
local CVARS = { "SoftTargetEnemy", "TargetEnemyAttacker", "TargetAutoEnemy" }
local GAME_VALUE = { SoftTargetEnemy = 1, TargetEnemyAttacker = 1, TargetAutoEnemy = 1 }
local MANAGED = {}
for _, name in ipairs(CVARS) do MANAGED[name:lower()] = true end
ST.CVARS = CVARS

local function features()
    local db = CK.db and CK.db.settings
    return db and db.features
end

function ST:On()
    local f = features()
    return f ~= nil and f.noSoftEnemy == true
end

-- The game's gamepad mode (its gamepad UI)
function ST:GamepadUI()
    local current = C_InputInterfaceStyle and C_InputInterfaceStyle.GetCurrentStyle
    local types = Enum and Enum.InputDeviceInterfaceType
    if not (current and types and types.Gamepad ~= nil) then return false end
    local ok, style = pcall(current)
    return ok and style == types.Gamepad
end

local function setTemp(name, value)
    if not (C_CVar and C_CVar.SetTempCVar) then return false end
    return (pcall(C_CVar.SetTempCVar, name, value))
end

-- A setting the client doesn't have (an older build) reads nil: skipped
local function known(name) return GetCVar(name) ~= nil end

function ST:Apply()
    -- Setting one fires CVAR_UPDATE, which comes back here
    if self.busy then return end
    self.busy = true
    if self:On() and self:GamepadUI() then
        local refused = false
        for _, name in ipairs(CVARS) do
            if known(name) and GetCVar(name) ~= "0" then
                setTemp(name, 0)
                if GetCVar(name) ~= "0" then refused = true end
            end
        end
        self.applied = not refused
        -- Refused (combat?): again when it ends
        self.pending = refused
        -- Refused out of combat: the game keeps it, said once
        if refused and not InCombatLockdown() and not self.told then
            self.told = true
            CK:Print(CK.L.SOFT_ENEMY_REFUSED)
        end
    elseif self.applied or self.pending then
        local gamepad = self:GamepadUI()
        for _, name in ipairs(CVARS) do
            if not known(name) then
                -- skipped
            elseif gamepad then
                setTemp(name, GAME_VALUE[name])
            elseif C_CVar and C_CVar.RemoveTempCVar then
                pcall(C_CVar.RemoveTempCVar, name)
            end
        end
        self.applied, self.pending = false, false
    end
    self.busy = false
end

-- After the game's own handling of the same event
local function later(delay)
    C_Timer.After(delay, function() ST:Apply() end)
end

function ST:Init()
    local frame = CreateFrame("Frame")
    self.events = frame
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "VARIABLES_LOADED", "INPUT_DEVICE_INTERFACE_TRANSITION",
        "PLAYER_REGEN_ENABLED", "CVAR_UPDATE" }) do
        pcall(frame.RegisterEvent, frame, event)
    end
    frame:SetScript("OnEvent", function(_, event, name)
        if event == "PLAYER_REGEN_ENABLED" then
            if ST.pending then ST:Apply() end
        elseif event == "CVAR_UPDATE" then
            if type(name) == "string" and MANAGED[name:lower()] and ST:On() then ST:Apply() end
        else
            ST:Apply()
            later(0)
            if event == "PLAYER_ENTERING_WORLD" then later(1) end
        end
    end)
    self:Apply()
end
