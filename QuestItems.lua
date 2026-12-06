local _, CK = ...
local L = CK.L

-- Module "quest items": an orange "Quest item: do not sell" line in item
-- tooltips, and a warning (with the buyback reminder) when one is sold to a
-- merchant. Nothing here touches the game's bag or merchant frames: the
-- tooltip is extended through the tooltip API, sales are detected from the
-- buyback list.
--
-- The game itself only marks quest-class items and quest starters. The items
-- a quest asks to collect (cloth, ore, meat...) are ordinary trade goods: they
-- are found by matching the item objectives of the quest log by name.
--
-- Its quest items no quest of the log needs any more get a mark in the bags
-- (option): see "No longer needed" below.
local QI = {}
CK.QuestItems = QI

local ORANGE = { 1, 0.5, 0.1 }
local QUEST_CLASS = Enum and Enum.ItemClass and Enum.ItemClass.Questitem or 12
local QUEST_BIND = Enum and Enum.ItemBind and Enum.ItemBind.Quest or 4

local questItemIDs = {}     -- itemID -> true, from the bags' quest info
local objectiveNames = {}   -- item name -> quest title, from the quest objectives
local buyback = {}          -- links in the merchant's buyback list

local function enabled()
    return CK.db and CK.db.settings.modules.questItems
end

local function itemIDFromLink(link)
    if type(link) == "number" then return link end
    return link and tonumber(link:match("item:(%d+)"))
end

local function itemInfo(item)
    local get = C_Item and C_Item.GetItemInfo or GetItemInfo
    if get then return get(item) end
end

local function classOf(item)
    if C_Item and C_Item.GetItemInfoInstant then
        return select(6, C_Item.GetItemInfoInstant(item))
    elseif GetItemInfoInstant then
        return select(6, GetItemInfoInstant(item))
    end
end

function QI:IsQuestItem(item)
    if not item then return false end
    local id = itemIDFromLink(item)
    if id and questItemIDs[id] then return true end
    if classOf(item) == QUEST_CLASS then return true end
    local name, _, _, _, _, _, _, _, _, _, _, _, _, bindType = itemInfo(item)
    if bindType == QUEST_BIND then return true end
    return name ~= nil and objectiveNames[name] ~= nil
end

-- The quest that asks for an item (an objective "Linen Cloth: 2/6")
function QI:ObjectiveQuest(item)
    local name = item and itemInfo(item)
    local quest = name and objectiveNames[name]
    return type(quest) == "string" and quest or nil
end

---------------------------------------------------------------------------
-- Bags: items the game knows are for a quest
---------------------------------------------------------------------------
-- The bags worn, the reagent bag included
local NUM_BAGS = NUM_TOTAL_EQUIPPED_BAG_SLOTS or NUM_BAG_SLOTS or 4

function QI:ScanBags()
    -- At a merchant the list only grows: a sold item must still be known
    if not self.atMerchant then wipe(questItemIDs) end
    if not (C_Container and C_Container.GetContainerNumSlots) then return end
    for bag = 0, NUM_BAGS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                local info = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
                if info and (info.isQuestItem or info.questID) then
                    questItemIDs[id] = true
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- Quest log: items to collect ("Linen Cloth: 2/6", "2/6 Linen Cloth")
---------------------------------------------------------------------------
local function objectiveItemName(text)
    -- No-break spaces (French "Étoffe de lin : 2/6") become plain spaces.
    -- Explicit space classes: %s also matches the 2nd byte of "à" here.
    local name = text:gsub("\194\160", " "):gsub("\226\128\175", " ")
    name = name:gsub("%d+[ \t]*/[ \t]*%d+", "")
    -- Separators and spaces around the count
    name = name:gsub("^[ \t:]+", ""):gsub("[ \t:]+$", "")
    if name ~= "" then return name end
end

function QI:ScanQuests()
    if self.ScanNeeds then self:ScanNeeds() end
    if not self.atMerchant then wipe(objectiveNames) end
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetQuestObjectives) then return end
    for i = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(i)
        if info and not info.isHeader and info.questID then
            -- Finished objectives too: the items are needed until the quest is turned in
            for _, objective in ipairs(C_QuestLog.GetQuestObjectives(info.questID) or {}) do
                if objective.type == "item" and objective.text then
                    local name = objectiveItemName(objective.text)
                    if name then objectiveNames[name] = info.title or true end
                end
            end
        end
    end
end

---------------------------------------------------------------------------
-- No longer needed (asked: the quest items of quests turned in or
-- abandoned, to bank or destroy). Only the game's quest items (quest class,
-- quest binding, its bag info): the cloth or meat a quest asked for are
-- ordinary goods once it is done. Still needed while a quest of the log
-- asks for it: one of its item objectives by name, the quest's own usable
-- item, its name in the quest's text (a letter to deliver), a quest it was
-- noted with. Otherwise:
--   "done": a quest it was noted with is turned in, or it starts a quest
--     already done: a red cross, it can be destroyed;
--   "dropped": its quests left the log without being turned in (abandoned),
--     or no quest asks for it and none was ever noted with it: the bank's
--     icon, kept there in case the quest is taken again.
-- Noted with (each character's, by GUID, in CK.db.questDone): the quests
-- that asked for each item, the items that came into the bags as a quest
-- was taken (the ones it gives), the quests turned in.
---------------------------------------------------------------------------
local GIVEN_BEFORE = 2      -- seconds: an item come in just before a quest is taken
local GIVEN_AFTER = 5       -- or just after: given by that quest

local active = {}           -- questID -> its title (or true), the quests of the log
local askedByName = {}      -- item name -> questID (an item objective)
local askedByID = {}        -- itemID -> questID (the quest's usable item)
local questText = {}        -- questID -> its text and objectives, lower case
local verdicts = {}         -- itemID -> { kind = "done"|"dropped", title }, the bags' items
QI.verdicts = verdicts

local function plain(v)
    if CK.PlainText then return CK.PlainText(v) end
    if type(v) == "string" and v ~= "" then return v end
end

-- This character's notes (nil before the saved variables, without a GUID)
function QI:Memory()
    local db = CK.db
    if not (db and UnitGUID) then return nil end
    local ok, guid = pcall(UnitGUID, "player")
    guid = ok and plain(guid)
    if not guid then return nil end
    if type(db.questDone) ~= "table" then db.questDone = {} end
    local m = db.questDone[guid]
    if type(m) ~= "table" then
        m = {}
        db.questDone[guid] = m
    end
    if type(m.items) ~= "table" then m.items = {} end
    if type(m.turnedIn) ~= "table" then m.turnedIn = {} end
    return m
end

-- One of the game's quest items (not the goods a quest asks for)
local function questOnly(id, info)
    if info and (info.isQuestItem or info.questID) then return true end
    if classOf(id) == QUEST_CLASS then return true end
    return select(14, itemInfo(id)) == QUEST_BIND
end
QI.QuestOnly = questOnly

-- What each quest of the log asks for
function QI:ScanNeeds()
    wipe(active)
    wipe(askedByName)
    wipe(askedByID)
    wipe(questText)
    if not (C_QuestLog and C_QuestLog.GetNumQuestLogEntries and C_QuestLog.GetInfo) then return end
    for i = 1, C_QuestLog.GetNumQuestLogEntries() do
        local info = C_QuestLog.GetInfo(i)
        local quest = info and not info.isHeader and info.questID
        if quest then
            active[quest] = plain(info.title) or true
            for _, objective in ipairs(C_QuestLog.GetQuestObjectives and C_QuestLog.GetQuestObjectives(quest) or {}) do
                if objective.type == "item" and plain(objective.text) then
                    local name = objectiveItemName(objective.text)
                    if name then askedByName[name] = quest end
                end
            end
            -- The item the quest gives to use (the tracker's button)
            if GetQuestLogSpecialItemInfo then
                local ok, link = pcall(GetQuestLogSpecialItemInfo, i)
                local id = ok and itemIDFromLink(plain(link))
                if id then askedByID[id] = quest end
            end
            -- Its text: the letter to deliver, the package to bring. (CK.Lower:
            -- lower() leaves the Russian letters as they are, a capital in the
            -- item's name would then be looked for in the quest's text)
            if GetQuestLogQuestText then
                local ok, text, objectives = pcall(GetQuestLogQuestText, i)
                if ok then questText[quest] = CK.Lower((plain(text) or "") .. "\n" .. (plain(objectives) or "")) end
            end
        end
    end
end

-- The quest of the log asking for an item now (nil: none)
local function askedNow(id, name)
    if askedByID[id] then return askedByID[id] end
    if askedByName[name] then return askedByName[name] end
    local key = CK.Lower(name)
    for quest, text in pairs(questText) do
        if text:find(key, 1, true) then return quest end
    end
end

local function note(m, id, quest)
    local quests = m.items[id]
    if type(quests) ~= "table" then
        quests = {}
        m.items[id] = quests
    end
    local title = active[quest]
    quests[quest] = type(title) == "string" and title or quests[quest] or true
end

local function turnedIn(m, quest)
    if m and m.turnedIn[quest] then return true end
    if C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local ok, done = pcall(C_QuestLog.IsQuestFlaggedCompleted, quest)
        return ok and done == true
    end
    return false
end

local function questTitle(quest, known)
    if type(known) == "string" then return known end
    if type(active[quest]) == "string" then return active[quest] end
    if C_QuestLog and C_QuestLog.GetTitleForQuestID then
        local ok, title = pcall(C_QuestLog.GetTitleForQuestID, quest)
        return ok and plain(title) or nil
    end
end

-- An item of the bags: "done", "dropped" or nil (still needed, not a quest
-- item, its data or the quest log not read yet), the quest's title (or
-- nil), and why (/ec questitems)
function QI:Explain(id, info)
    if not questOnly(id, info) then return nil, nil, "not a quest item" end
    if not self.logSeen then return nil, nil, "quest log not read yet" end
    local name = plain((itemInfo(id)))
    if not name then
        self.waiting = true
        return nil, nil, "item data not loaded yet"
    end
    local m = self:Memory()
    local starts = info and info.questID
    if starts and (active[starts] or info.isActive) then return nil, nil, "starts a quest of the log" end
    -- (another quest may still ask for a quest's starter)
    local quest = askedNow(id, name)
    if quest then return nil, nil, "asked by " .. tostring(questTitle(quest) or quest) end
    if starts then
        if turnedIn(m, starts) then return "done", questTitle(starts), "starts a quest already done" end
        return nil, nil, "starts a quest not done yet"
    end
    local quests = m and m.items[id]
    if type(quests) ~= "table" or not next(quests) then
        return "dropped", nil, "no quest of the log asks for it, none noted with it"
    end
    local done, dropped
    for q, title in pairs(quests) do
        if active[q] then return nil, nil, "noted with " .. tostring(questTitle(q, title) or q) .. ", in the log" end
        if turnedIn(m, q) then
            done = done or questTitle(q, title) or false
        else
            dropped = dropped or questTitle(q, title) or false
        end
    end
    if done ~= nil then return "done", done or nil, "noted with a quest turned in" end
    return "dropped", dropped or nil, "noted with quests that left the log, not turned in"
end

-- The game's quest items in the bags: { id, info, count } each
local function bagQuestItems()
    local list = {}
    if not (C_Container and C_Container.GetContainerNumSlots) then return list end
    for bag = 0, NUM_BAGS do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                local info = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
                if questOnly(id, info) then
                    local item = C_Container.GetContainerItemInfo and C_Container.GetContainerItemInfo(bag, slot)
                    local count = item and CK.Plain and CK.Plain(item.stackCount) or 1
                    list[#list + 1] = { id = id, info = info, count = count, bag = bag, slot = slot }
                end
            end
        end
    end
    return list
end

-- The bags read: notes taken (the quests asking for each item now, the
-- items a quest just gave), each item's verdict kept (marks, tooltip)
function QI:ScanVerdicts()
    if not self.atMerchant then wipe(verdicts) end
    self.waiting = false
    local m = self:Memory()
    local now = GetTime()
    local items = bagQuestItems()
    local counts = {}
    for _, item in ipairs(items) do counts[item.id] = (counts[item.id] or 0) + item.count end
    -- Come in since the last look (not at the first one, the login's)
    self.arrived = self.arrived or {}
    if self.counts then
        for id, n in pairs(counts) do
            if n > (self.counts[id] or 0) then self.arrived[id] = now end
        end
    end
    self.counts = counts
    if self.given and now - self.given.at > GIVEN_AFTER then self.given = nil end
    if m then
        for _, item in ipairs(items) do
            local name = plain((itemInfo(item.id)))
            local quest = name and askedNow(item.id, name)
            if quest then note(m, item.id, quest) end
            if self.given and self.arrived[item.id] and self.arrived[item.id] >= self.given.at then
                note(m, item.id, self.given.quest)
            end
        end
    end
    for _, item in ipairs(items) do
        if not verdicts[item.id] then
            local kind, title = self:Explain(item.id, item.info)
            if kind then verdicts[item.id] = { kind = kind, title = title } end
        end
    end
end

-- A quest taken: the items come in with it are its own
function QI:Accepted(quest)
    if type(quest) ~= "number" then return end
    local now = GetTime()
    self.given = { quest = quest, at = now }
    self:ScanNeeds()
    local m = self:Memory()
    if not m then return end
    for id, at in pairs(self.arrived or {}) do
        if now - at <= GIVEN_BEFORE and (self.counts or {})[id] then note(m, id, quest) end
    end
end

function QI:TurnedIn(quest)
    local m = self:Memory()
    if m and type(quest) == "number" then m.turnedIn[quest] = true end
end

-- Everything read again, the bags redrawn
function QI:Refresh()
    self:ScanBags()
    self:ScanQuests()
    self:ScanVerdicts()
    self:RefreshBorders()
end

-- /ec questitems: each quest item of the bags, its verdict and why
function QI:Diagnose()
    local s = CK.db and CK.db.settings
    CK:Print("quest items: module %s, marks %s, quest log read %s, %d quests in it",
        tostring(enabled() and true or false), tostring(s and s.features.questDone and true or false),
        tostring(self.logSeen and true or false), (function() local n = 0 for _ in pairs(active) do n = n + 1 end return n end)())
    local m = self:Memory()
    local items = bagQuestItems()
    if #items == 0 then CK:Print("no quest item in the bags") end
    local seen = {}
    for _, item in ipairs(items) do
        if not seen[item.id] then
            seen[item.id] = true
            local kind, title, why = self:Explain(item.id, item.info)
            local notes = {}
            for q, t in pairs(m and type(m.items[item.id]) == "table" and m.items[item.id] or {}) do
                notes[#notes + 1] = format("%s%s", type(t) == "string" and t or tostring(q), turnedIn(m, q) and " (turned in)" or (active[q] and " (in the log)" or ""))
            end
            local link = C_Container.GetContainerItemLink(item.bag, item.slot) or tostring(item.id)
            CK:Print("%s: %s%s, %s%s", link, kind or "needed", title and (" [" .. title .. "]") or "", why,
                #notes > 0 and ("; noted with " .. table.concat(notes, ", ")) or "")
        end
    end
end

---------------------------------------------------------------------------
-- Tooltip line
---------------------------------------------------------------------------
local function feature(name)
    return enabled() and CK.db.settings.features[name]
end

local DONE_COLOR = { 1, 0.45, 0.45 }
local BANK_COLOR = { 1, 0.82, 0 }

-- A quest item no longer needed (the mark option on): its verdict
function QI:NoLongerNeeded(item)
    local id = itemIDFromLink(item)
    return feature("questDone") and id and verdicts[id] or nil
end

local function verdictText(v)
    if v.kind == "done" then
        return v.title and format(L.QUEST_ITEM_DONE_FOR, v.title) or L.QUEST_ITEM_DONE
    end
    return v.title and format(L.QUEST_ITEM_DROPPED_FOR, v.title) or L.QUEST_ITEM_UNASKED
end

local function addLine(tooltip, link)
    local v = QI:NoLongerNeeded(link)
    if v then
        local c = v.kind == "done" and DONE_COLOR or BANK_COLOR
        tooltip:AddLine(verdictText(v), c[1], c[2], c[3], true)
        return true
    end
    if not feature("questTooltip") or not QI:IsQuestItem(link) then return false end
    local quest = QI:ObjectiveQuest(link)
    tooltip:AddLine(quest and format(L.QUEST_ITEM_FOR, quest) or L.QUEST_ITEM_TIP, ORANGE[1], ORANGE[2], ORANGE[3], true)
    return true
end

function QI:HookTooltips()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum.TooltipDataType then
        -- The game shows (and resizes) the tooltip after the post-calls
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
            if tooltip ~= GameTooltip and tooltip ~= ItemRefTooltip then return end
            addLine(tooltip, CK.TooltipItemLink(tooltip, data))
        end)
    elseif GameTooltip and GameTooltip.HookScript then
        GameTooltip:HookScript("OnTooltipSetItem", function(tooltip)
            if addLine(tooltip, select(2, tooltip:GetItem())) then tooltip:Show() end
        end)
    end
end

-- In WoW Forever's gamepad bags the tooltips can be turned off (right stick):
-- at a merchant, warn when the selection lands on a quest item
function QI:HookBagButtons()
    if not (EventRegistry and EventRegistry.RegisterCallback) then return end
    EventRegistry:RegisterCallback("ContainerFrameItemButton.EnterButton", function(_, button)
        if not (feature("questHoverAlert") and self.atMerchant and GetCVarBool("GamepadDisableTooltips")) then return end
        if not (button and button.GetBagID and C_Container and C_Container.GetContainerItemLink) then return end
        local link = C_Container.GetContainerItemLink(button:GetBagID(), button:GetID())
        if link and self:IsQuestItem(link) and not self:NoLongerNeeded(link) and UIErrorsFrame then
            UIErrorsFrame:AddMessage(L.QUEST_ITEM_TIP, ORANGE[1], ORANGE[2], ORANGE[3], 1)
        end
    end, self)
end

---------------------------------------------------------------------------
-- Bags: the items a quest asks to collect (meat, cloth...) get the border
-- the game puts on its own quest items, in orange. Only those: the game
-- already marks the quest items it knows. A texture of ours on each item
-- button, over the game's own (kept in our own table, nothing written in
-- the game's frames).
---------------------------------------------------------------------------
local QUEST_BORDER = TEXTURE_ITEM_QUEST_BORDER or "Interface\\ContainerFrame\\UI-Icon-QuestBorder"
local borders = setmetatable({}, { __mode = "k" })
local bagFrames = {}

local function borderFor(button)
    local border = borders[button]
    if not border then
        border = button:CreateTexture(nil, "OVERLAY", nil, 2)
        if button.IconQuestTexture then
            border:SetAllPoints(button.IconQuestTexture)
        else
            border:SetSize(37, 38)
            border:SetPoint("TOP")
        end
        border:SetTexture(QUEST_BORDER)
        -- The game's gold border, in our orange
        border:SetDesaturated(true)
        border:SetVertexColor(ORANGE[1], ORANGE[2], ORANGE[3])
        borders[button] = border
    end
    return border
end

-- No longer needed: a red cross (destroy it) or the bank's icon (keep it
-- there), top right of the button (the auction house's word is top left,
-- the upgrade arrow and the count bottom right)
local DONE_ICON = "Interface\\Buttons\\UI-GroupLoot-Pass-Up"
local BANK_ATLAS = "Banker"
local BANK_FILE = "Interface\\Minimap\\Tracking\\Banker"
local icons = setmetatable({}, { __mode = "k" })
QI.icons = icons

local function showIcon(button, kind)
    local icon = icons[button]
    if not icon then
        icon = button:CreateTexture(nil, "OVERLAY", nil, 5)
        icon:SetSize(16, 16)
        icon:SetPoint("TOPRIGHT", -1, -1)
        icons[button] = icon
    end
    if kind == "done" then
        icon:SetTexture(DONE_ICON)
    elseif C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(BANK_ATLAS) then
        icon:SetAtlas(BANK_ATLAS)
    else
        icon:SetTexture(BANK_FILE)
    end
    icon.kind = kind
    icon:Show()
end

-- The game draws its own border (or "!") on this bag slot
local function markedByGame(bag, slot)
    local info = C_Container.GetContainerItemQuestInfo and C_Container.GetContainerItemQuestInfo(bag, slot)
    return info and (info.isQuestItem or info.questID) and true or false
end

function QI:UpdateBorders(frame)
    if not (frame and frame.EnumerateValidItems and frame:IsShown()) then return end
    local on = feature("questGlow")
    for _, button in frame:EnumerateValidItems() do
        local bag, slot = button.GetBagID and button:GetBagID(), button:GetID()
        local id = bag and C_Container.GetContainerItemID(bag, slot)
        local mark = on and id ~= nil and not markedByGame(bag, slot) and self:IsQuestItem(id)
        if mark then
            borderFor(button):Show()
        elseif borders[button] then
            borders[button]:Hide()
        end
        local v = id and self:NoLongerNeeded(id)
        if v then
            showIcon(button, v.kind)
        elseif icons[button] then
            icons[button]:Hide()
        end
    end
end

function QI:RefreshBorders()
    for _, frame in ipairs(bagFrames) do self:UpdateBorders(frame) end
end

function QI:HookBags()
    -- Every bag's frame: the backpack's, the bags', the reagent bag's
    local frames = { ContainerFrameCombinedBags }
    local count = NUM_CONTAINER_FRAMES or ((NUM_TOTAL_BAG_FRAMES or 12) + 1)
    for i = 1, count do frames[#frames + 1] = _G["ContainerFrame" .. i] end
    for _, frame in ipairs(frames) do
        if frame and frame.UpdateItems then
            bagFrames[#bagFrames + 1] = frame
            hooksecurefunc(frame, "UpdateItems", function(self) QI:UpdateBorders(self) end)
        end
    end
end

---------------------------------------------------------------------------
-- Merchant: a sold quest item shows up in the buyback list
---------------------------------------------------------------------------
local function snapshotBuyback()
    wipe(buyback)
    for i = 1, GetNumBuybackItems and GetNumBuybackItems() or 0 do
        local link = GetBuybackItemLink(i)
        if link then buyback[link] = (buyback[link] or 0) + 1 end
    end
end

function QI:CheckSales()
    if not (feature("questSellAlert") and self.atMerchant) then return end
    local now = {}
    for i = 1, GetNumBuybackItems and GetNumBuybackItems() or 0 do
        local link = GetBuybackItemLink(i)
        if link then
            now[link] = (now[link] or 0) + 1
            if now[link] > (buyback[link] or 0) and self:IsQuestItem(link) and not self:NoLongerNeeded(link) then
                if UIErrorsFrame then UIErrorsFrame:AddMessage(L.QUEST_ITEM_SOLD_SHORT, ORANGE[1], ORANGE[2], ORANGE[3], 1) end
                CK:Print(L.QUEST_ITEM_SOLD, link)
            end
        end
    end
    buyback = now
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
function QI:Init()
    self:HookTooltips()
    self:HookBagButtons()
    self:HookBags()
    local f = CreateFrame("Frame")
    f:RegisterEvent("BAG_UPDATE_DELAYED")
    f:RegisterEvent("QUEST_LOG_UPDATE")
    f:RegisterEvent("MERCHANT_SHOW")
    f:RegisterEvent("MERCHANT_CLOSED")
    f:RegisterEvent("MERCHANT_UPDATE")
    f:RegisterEvent("QUEST_ACCEPTED")
    f:RegisterEvent("QUEST_TURNED_IN")
    f:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    f:SetScript("OnEvent", function(_, event, arg1)
        -- Left the merchant: so, whatever the module's state
        if event == "MERCHANT_CLOSED" then QI.atMerchant = false end
        if event == "QUEST_LOG_UPDATE" then QI.logSeen = true end
        if not enabled() then return end
        if event == "MERCHANT_SHOW" then
            QI:ScanBags()
            QI:ScanQuests()
            QI:ScanVerdicts()
            QI.atMerchant = true
            snapshotBuyback()
        elseif event == "MERCHANT_CLOSED" then
            QI.atMerchant = false
            QI:Refresh()
        elseif event == "MERCHANT_UPDATE" then
            QI:CheckSales()
        elseif event == "QUEST_LOG_UPDATE" then
            -- A quest taken or turned in: other items need the border, the mark
            QI:ScanQuests()
            QI:ScanVerdicts()
            QI:RefreshBorders()
        elseif event == "QUEST_ACCEPTED" then
            QI:Accepted(arg1)
        elseif event == "QUEST_TURNED_IN" then
            QI:TurnedIn(arg1)
        elseif event == "GET_ITEM_INFO_RECEIVED" then
            -- An item's name arrived: only when one was missing
            if QI.waiting then
                QI:ScanVerdicts()
                QI:RefreshBorders()
            end
        else
            -- Sales show up in the buyback list after the bag update
            QI:CheckSales()
            QI:ScanBags()
            QI:ScanVerdicts()
            QI:RefreshBorders()
        end
    end)
    -- A /reload: the quest log is there already
    if C_QuestLog and C_QuestLog.GetNumQuestLogEntries and (C_QuestLog.GetNumQuestLogEntries() or 0) > 0 then
        self.logSeen = true
    end
    self:ScanBags()
    self:ScanQuests()
    self:ScanVerdicts()
end
