local _, CK = ...

-- X attacks only the chosen target (asked; off by default). In its gamepad
-- mode the game turns its enemy soft targeting on (a temporary setting,
-- SoftTargetEnemy 1: Blizzard_Gamepad/Core.lua), and its X, with nothing
-- targeted, then targets the enemy in front and attacks it ("Attackable soft
-- enemy", Blizzard_GamepadActionBars/MainActionBarFrame.lua). That X is the
-- game's own button and can't be changed: the option turns the enemy soft
-- targeting off instead (the same temporary setting, 0), in the gamepad mode
-- only. X still talks, loots and gathers (the soft interact, apart); spells
-- no longer go to an enemy not chosen either.
--
-- The game sets its value again at each switch to its gamepad mode: set
-- again after it (and if the game says the setting changed). Turned off:
-- the game's own value back (1 in its gamepad mode, none outside it).
local ST = {}
CK.SoftTarget = ST

local CVAR = "SoftTargetEnemy"
-- The game's value in its gamepad mode
local GAME_VALUE = 1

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

local function setTemp(value)
    if not (C_CVar and C_CVar.SetTempCVar) then return false end
    return (pcall(C_CVar.SetTempCVar, CVAR, value))
end

function ST:Apply()
    if self:On() and self:GamepadUI() then
        if GetCVar(CVAR) ~= "0" then setTemp(0) end
        self.applied = GetCVar(CVAR) == "0"
        -- Refused (combat?): again when it ends
        self.pending = not self.applied
        -- Refused out of combat: the game keeps it, said once
        if self.pending and not InCombatLockdown() and not self.told then
            self.told = true
            CK:Print(CK.L.SOFT_ENEMY_REFUSED)
        end
    elseif self.applied or self.pending then
        if self:GamepadUI() then
            setTemp(GAME_VALUE)
        elseif C_CVar and C_CVar.RemoveTempCVar then
            pcall(C_CVar.RemoveTempCVar, CVAR)
        end
        self.applied, self.pending = false, false
    end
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
            if type(name) == "string" and name:lower() == CVAR:lower() and ST:On() then ST:Apply() end
        else
            ST:Apply()
            later(0)
            if event == "PLAYER_ENTERING_WORLD" then later(1) end
        end
    end)
    self:Apply()
end
