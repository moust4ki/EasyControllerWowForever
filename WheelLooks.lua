local _, CK = ...
local L = CK.L

-- How the big wheels are drawn (asked: two looks, one setting for all of
-- them): "crown", sections around a ring, the tabs in an arc above; "ring",
-- round slots on a circle, the tabs in a row. The crown is our wheel made to
-- go with the game's own (asked: the stone ring, the double lines), its
-- middle wider; every text is in the game's font and yellow, as its wheel's
-- labels (asked). The textures are ours (tools/look_textures.py). ConsumableWheel.lua
-- says what to show; here is where each thing goes, its buttons' places and
-- sizes too ("Rect": the secure code puts them there).
--
-- The small wheels (mini, D-pad, party spells) have a drawing of their own:
-- they open on their button, like the game's round menus.
local X = {}
CK.WheelLooks = X
X.LOOKS = { "crown", "ring" }

local TEX = "Interface\\AddOns\\EasyController\\textures\\"
-- A round slot's size, drawn bigger or smaller by its scale
local SLOT = 68
local PILL_H, PILL_PAD, PILL_MAX = 39, 17, 230
-- Each tab of the crown's arc: its angle; a share of its band and its end:
-- their size (tools/look_textures.py)
local STEP, BAND = 0.235, 78
-- LB and RB at the ends: inside the band (asked; the game draws them half as
-- wide again as they are high)
local KEYS = 20
-- The game's yellow (NORMAL_FONT_COLOR), its white
local YELLOW, WHITE = { 1, 0.82, 0 }, { 1, 1, 1 }
X.YELLOW, X.WHITE = YELLOW, WHITE

-- r: the slots' circle; say: the phrases' (the ring's dots); slot / aimed:
-- a slot's size; hit: its button's; tip / tipSay: the pointer's middle;
-- name: the width of the middle's texts, room: the height they have there;
-- title: its height, with tabs and without; tabs: their height (the ring) or
-- radius (the crown); help: the bottom line's height; size: how wide the
-- crown's textures are drawn
local GEO = {
    ring = { r = 174, say = 128, slot = 68, aimed = 88, hit = 84, tip = 116, tipSay = 108, name = 190, room = 150, nameSay = 180,
        title = 243, titleAlone = 243, tabs = 281, tab = 34, tabOn = 44, help = -246, helpUnder = -290 },
    crown = { r = 167, say = 167, slot = 56, aimed = 60, hit = 96, tip = 101, tipSay = 101, name = 142, room = 116, nameSay = 142,
        title = 335, titleAlone = 260, tabs = 283, tab = 37, tabOn = 45, help = -264, size = 548 },
}

-- The crown's aimed section, cut to its first one (tools/look_textures.py
-- prints these): { width, height, x, y } from the wheel's centre, y up, in
-- its texels
local CUT = {
    [1] = { 512, 512, 0, 0 },
    [2] = { 512, 256, 0, 111 },
    [3] = { 512, 256, 0, 136 },
    [4] = { 512, 256, 0, 145 },
    [5] = { 256, 256, 0, 150 },
    [6] = { 256, 128, 0, 152 },
    [7] = { 256, 128, 0, 153 },
    [8] = { 256, 128, 0, 154 },
}

function X:Key()
    return CK.db.settings.wheel.look == "ring" and "ring" or "crown"
end

local function geo() return GEO[X:Key()] end

-- Section i of n, from the top, clockwise
local function angle(i, n) return (i - 1) * 2 * math.pi / n end

-- A phrase or a typed command: words; an emote has its picture
local function isSay(e)
    return e ~= nil and (e.kind == "say" or e.kind == "cmd") and e.icon == nil
end
X.IsSay = isSay

-- How wide the crown's words can be, by its sections
local function sayWidth(n)
    return n >= 8 and 96 or n >= 6 and 108 or n >= 4 and 124 or 150
end

-- What is written under an icon (asked: with "let go to use", what is aimed
-- at is used, so it has to be known before): made at this size, drawn
-- bigger the fewer they are; how wide it can be, by look and sections
-- (12: the size of the labels of the game's wheel)
local CAPTION, CAPTION_GAP = 12, 3
local function captionScale(n) return (n <= 4 and 14 or n <= 6 and 13 or 12) / CAPTION end
local function captionWidth(n)
    if geo() == GEO.ring then return n >= 7 and 96 or 120 end
    return n >= 7 and 98 or n >= 5 and 108 or n >= 3 and 116 or 160
end

---------------------------------------------------------------------------
-- Where each slot is
---------------------------------------------------------------------------
local ruler
local function pillWidth(text)
    if not ruler then
        ruler = CK.ConfigKit.Text(UIParent, 15)
        ruler:Hide()
    end
    ruler:SetText(text)
    return math.min(PILL_MAX, math.ceil(ruler:GetStringWidth() or 0) + 2 * PILL_PAD)
end

-- A phrase's pill on the ring: beside its dot, on the outer side
local function pillPlace(e, i, n)
    local g = GEO.ring
    local a = angle(i, n)
    local dx, dy = math.sin(a), math.cos(a)
    local x, y, w = (g.say + 19) * dx, (g.say + 19) * dy, pillWidth(e.text)
    if math.abs(dx) < 0.3 then
        y = y + (dy > 0 and 1 or -1) * PILL_H / 2
    else
        x = x + (dx > 0 and 1 or -1) * w / 2
    end
    return x, y, w, PILL_H
end

-- A slot's button: its middle from the wheel's, its size
function X:Rect(e, i, n)
    local g = geo()
    if isSay(e) and g == GEO.ring then return pillPlace(e, i, n) end
    local a = angle(i, n)
    local r = g.r
    local w, h = g.hit, g.hit
    if isSay(e) then w, h = sayWidth(n) + 14, 76 end
    return r * math.sin(a), r * math.cos(a), w, h
end

---------------------------------------------------------------------------
-- The parts
---------------------------------------------------------------------------
local function tex(parent, file, layer, sub)
    local t = parent:CreateTexture(nil, layer, nil, sub or 0)
    if file then t:SetTexture(TEX .. file) end
    return t
end

local function tint(t, c, a) t:SetVertexColor(c[1], c[2], c[3], a or 1) end

-- At `r` from the middle, turned to the angle `a`
local function polar(t, view, r, a, turned)
    t:ClearAllPoints()
    t:SetPoint("CENTER", view, "CENTER", r * math.sin(a), r * math.cos(a))
    if turned then t:SetRotation(-a) end
end

function X:Build(view)
    local K = CK.ConfigKit
    local C = K.C
    self.view = view
    view.halo = tex(view, "ck_look_halo", "BACKGROUND", -3)
    view.halo:SetSize(512, 512)
    view.halo:SetPoint("CENTER")
    view.bg = tex(view, nil, "BACKGROUND", -2)
    view.bg:SetSize(512, 512)
    view.bg:SetPoint("CENTER")
    -- The aimed section (the crown's)
    view.highlight = tex(view, nil, "BORDER")
    view.highlight:Hide()
    view.pointer = tex(view, "ck_look_pointer", "ARTWORK", 2)
    view.pointer:SetSize(32, 32)
    tint(view.pointer, C.focus)
    view.pointer:Hide()

    local function centred(fs, width, lines)
        fs:SetJustifyH("CENTER")
        fs:SetWordWrap(true)
        fs:SetWidth(width)
        if lines and fs.SetMaxLines then fs:SetMaxLines(lines) end
        return fs
    end
    view.title = K.Text(view, 22, YELLOW)
    view.title:SetJustifyH("CENTER")
    view.name = centred(K.Text(view, 16, YELLOW), 190)
    -- (a phrase: smaller, a long one smaller still, to its whole length)
    view.words = centred(K.Text(view, 14, YELLOW), 190, 7)
    view.small = centred(K.Text(view, 11, YELLOW), 190, 11)
    -- (an item's effect, a buff food's two)
    view.count = centred(K.Text(view, 13, WHITE), 190, 6)
    -- (both smaller, when they would be taller than the middle)
    view.name2 = centred(K.Text(view, 13, YELLOW), 190, 3)
    view.count2 = centred(K.Text(view, 11, WHITE), 190, 7)
    view.help = K.Text(view, 13, WHITE)
    view.help:SetJustifyH("CENTER")

    -- The tabs: their keys at both ends, the crown's band under them
    view.lb = K.Text(view, 20, C.white)
    view.rb = K.Text(view, 20, C.white)
    view.band, view.caps, view.tabs = {}, {}, {}
    for i = 1, 2 do
        view.caps[i] = tex(view, "ck_look_cap", "BACKGROUND", 1)
        view.caps[i]:SetSize(BAND, BAND)
    end
end

local function newTab(view)
    local K = CK.ConfigKit
    local size = GEO.ring.tab
    local t = CK.NewFrame("Frame", nil, view)
    t:SetSize(size, size)
    t.ground = tex(t, "ck_look_tab", "BACKGROUND")
    t.ground:SetAllPoints()
    -- (its glow around it)
    t.on = tex(t, "ck_look_tab_on", "BACKGROUND", 1)
    t.on:SetPoint("CENTER")
    t.on:SetSize(size * 1.6, size * 1.6)
    t.cell = tex(t, "ck_look_glyphs", "ARTWORK")
    t.cell:SetPoint("CENTER")
    t.cell:SetSize(size * 0.64, size * 0.64)
    -- A wheel of the player's: its icon, round
    t.icon = t:CreateTexture(nil, "ARTWORK")
    t.icon:SetPoint("CENTER")
    t.icon:SetSize(size - 8, size - 8)
    t.mask = t:CreateMaskTexture()
    t.mask:SetAllPoints(t.icon)
    t.mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    t.icon:AddMaskTexture(t.mask)
    t.code = K.Text(t, 15, K.C.help)
    t.code:SetPoint("CENTER", 0, 0)
    return t
end

-- A section: its round slot, and its words (a pill on the ring, with its
-- dot; plain on the crown)
function X:NewSegment(view)
    local K = CK.ConfigKit
    local seg = {}
    local slot = CK.Paddles:CreateSlot(view, SLOT)
    slot.border:SetTexture(TEX .. "ck_look_rim")
    slot.border:SetTexCoord(0, 1, 0, 1)
    slot.pressed:Hide()
    -- Aimed at: the gold rim and its glow, wider than the slot
    slot.lit = tex(slot.over, "ck_look_rim_on", "ARTWORK", 2)
    slot.lit:SetPoint("CENTER")
    slot.lit:SetSize(SLOT * 1.5, SLOT * 1.5)
    slot.lit:Hide()
    slot.count:SetFontObject(NumberFontNormalLarge or NumberFontNormal)
    slot:Hide()
    seg.slot = slot

    local say = CK.NewFrame("Frame", nil, view)
    say:SetSize(PILL_MAX, PILL_H)
    say.pill = {}
    for p = 1, 3 do
        local t = tex(say, "ck_look_pill", "BACKGROUND")
        t:SetTexCoord((p == 1 and 0) or (p == 2 and 0.25) or 0.75, (p == 1 and 0.25) or (p == 2 and 0.75) or 1, 0, 1)
        say.pill[p] = t
    end
    local left, middle, right = say.pill[1], say.pill[2], say.pill[3]
    left:SetPoint("TOPLEFT")
    left:SetPoint("BOTTOMLEFT")
    left:SetWidth(PILL_H / 2)
    right:SetPoint("TOPRIGHT")
    right:SetPoint("BOTTOMRIGHT")
    right:SetWidth(PILL_H / 2)
    middle:SetPoint("TOPLEFT", left, "TOPRIGHT")
    middle:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT")
    say.dot = tex(say, "ck_look_dot", "ARTWORK")
    say.dot:SetSize(12, 12)
    seg.label = K.Text(say, 15, YELLOW)
    seg.label:SetJustifyH("CENTER")
    seg.label:SetPoint("CENTER", 0, 0)
    say:Hide()
    seg.say = say

    -- Under the slot: its name, what it gives back
    local caption = CK.NewFrame("Frame", nil, view)
    caption:SetSize(10, 10)
    seg.name = K.Text(caption, CAPTION, YELLOW)
    seg.gives = K.Text(caption, CAPTION, WHITE)
    for _, fs in ipairs({ seg.name, seg.gives }) do
        fs:SetJustifyH("CENTER")
        fs:SetWordWrap(true)
    end
    seg.name:SetPoint("TOP", caption, "TOP", 0, 0)
    caption:Hide()
    seg.caption = caption
    return seg
end

---------------------------------------------------------------------------
-- A slot on its circle, aimed at or not (by its scale: what is in it too)
---------------------------------------------------------------------------
-- With its caption: in the crown both in the middle of the section, all of
-- a page's at the height its tallest one asks; on the ring the slot stays on
-- the line, its caption under it (gone while aimed at: the pointer is there,
-- and the middle says it)
local function placeSlot(seg, view, i, n, aimed)
    local g = geo()
    local ring, tall = g == GEO.ring, X.tall or 0
    -- (smaller, for both to stay inside the section)
    local size = g.slot
    if ring then
        if n >= 7 and tall > 60 then
            size = 54
        elseif tall > 55 or (n >= 7 and tall > 0) then
            size = 60
        end
    elseif tall > 60 then
        size = 42
    elseif tall > (n >= 5 and 20 or 36) then
        size = 46
    end
    local scale = (aimed and size + g.aimed - g.slot or size) / SLOT
    local a = angle(i, n)
    local slot = seg.slot
    local x, y = g.r * math.sin(a), g.r * math.cos(a)
    if tall > 0 and not ring then y = y + (CAPTION_GAP + tall) / 2 end
    slot:SetScale(scale)
    slot:ClearAllPoints()
    slot:SetPoint("CENTER", view, "CENTER", x / scale, y / scale)
    local k = captionScale(n)
    seg.caption:SetScale(k)
    seg.caption:ClearAllPoints()
    seg.caption:SetPoint("TOP", view, "CENTER", x / k, (y - size / 2 - CAPTION_GAP) / k)
    seg.caption:SetShown(tall > 0 and not (aimed and ring))
    slot.lit:SetShown(aimed and g == GEO.ring)
    slot.border:SetShown(not (aimed and g == GEO.ring))
end

-- A caption written; its height
local function write(seg, n, name, gives)
    local k = captionScale(n)
    for _, fs in ipairs({ seg.name, seg.gives }) do fs:SetWidth(captionWidth(n) / k) end
    if seg.name.SetMaxLines then seg.name:SetMaxLines(gives and 2 or 3) end
    seg.name:SetText(name or "")
    seg.gives:SetText(gives or "")
    seg.gives:SetShown(gives ~= nil)
    -- (never less than a line)
    local a = math.max(CAPTION, seg.name:GetStringHeight() or 0)
    seg.gives:ClearAllPoints()
    seg.gives:SetPoint("TOP", seg.caption, "TOP", 0, -a - 1)
    return (a + (gives and 1 + (seg.gives:GetStringHeight() or 0) or 0)) * k
end

local function lightSay(seg, aimed)
    if X:Key() == "ring" then
        for _, t in ipairs(seg.say.pill) do t:SetTexture(TEX .. (aimed and "ck_look_pill_on" or "ck_look_pill")) end
        seg.say.dot:SetTexture(TEX .. (aimed and "ck_look_dot_on" or "ck_look_dot"))
    end
    -- (dark on the gold pill, without its shadow)
    local dark = aimed and X:Key() == "ring"
    local c = dark and { 0.165, 0.11, 0.03 } or aimed and WHITE or YELLOW
    seg.label:SetTextColor(c[1], c[2], c[3])
    seg.label:SetShadowColor(0, 0, 0, dark and 0 or 0.9)
end

local function placeSay(seg, view, e, i, n)
    local ring = X:Key() == "ring"
    local x, y, w, h = X:Rect(e, i, n)
    local say = seg.say
    say:SetSize(w, h)
    say:ClearAllPoints()
    say:SetPoint("CENTER", view, "CENTER", x, y)
    for _, t in ipairs(say.pill) do t:SetShown(ring) end
    say.dot:SetShown(ring)
    if ring then
        local a = angle(i, n)
        say.dot:ClearAllPoints()
        say.dot:SetPoint("CENTER", view, "CENTER", GEO.ring.say * math.sin(a), GEO.ring.say * math.cos(a))
    end
    -- One line cut short in a pill, three in a section: the whole phrase is
    -- in the middle once aimed at
    seg.label:SetWordWrap(not ring)
    if seg.label.SetMaxLines then seg.label:SetMaxLines(ring and 1 or 3) end
    seg.label:SetWidth(ring and w - 2 * PILL_PAD + 2 or sayWidth(n))
    seg.label:SetText(e.text)
end

---------------------------------------------------------------------------
-- The tabs: the one shown in gold, LB and RB at both ends
---------------------------------------------------------------------------
local function paintTab(t, wid, on, size)
    local C = CK.ConfigKit.C
    local T = CK.WheelTabs
    local how, what = T:Mark(T.IdOf(wid))
    t.on:SetShown(on)
    t.ground:SetShown(not on)
    t.cell:SetShown(how == "cell")
    t.icon:SetShown(how == "icon")
    t.code:SetShown(how == "code")
    local c = on and C.focus or C.help
    if how == "cell" then
        t.cell:SetTexCoord(what / 4, (what + 1) / 4, 0, 1)
        tint(t.cell, c)
    elseif how == "code" then
        t.code:SetText(what)
        t.code:SetTextColor(c[1], c[2], c[3])
    else
        CK.Paddles.SetIcon(t.icon, what)
        t.icon:SetAlpha(on and 1 or 0.65)
    end
    t:SetScale(size / GEO.ring.tab)
end

function X:PaintTabs(tabs, wid)
    local view, g = self.view, geo()
    local ring = g == GEO.ring
    local n = tabs and #tabs or 0
    for i = 1, math.max(n, #view.tabs) do
        local t = view.tabs[i]
        if not t and i <= n then
            t = newTab(view)
            view.tabs[i] = t
        end
        t:SetShown(i <= n)
    end
    local keys = n > 1
    view.lb:SetShown(keys)
    view.rb:SetShown(keys)
    for _, cap in ipairs(view.caps) do cap:SetShown(not ring and n > 0) end
    local cells = (not ring and n > 0) and n + 2 or 0
    for i = 1, math.max(cells, #view.band) do
        if not view.band[i] then
            view.band[i] = tex(view, "ck_look_band", "BACKGROUND", 1)
            view.band[i]:SetSize(BAND, BAND)
        end
        view.band[i]:SetShown(i <= cells)
    end
    if n == 0 then return end
    view.lb:SetText(CK:GlyphMarkup("LB", KEYS))
    view.rb:SetText(CK:GlyphMarkup("RB", KEYS))
    view.lb:ClearAllPoints()
    view.rb:ClearAllPoints()
    if ring then
        local width = (n - 1) * (g.tab + 10) + g.tabOn
        local x = -width / 2
        for i, t in ipairs(view.tabs) do
            if i > n then break end
            local on = tabs[i] == wid
            local size = on and g.tabOn or g.tab
            paintTab(t, tabs[i], on, size)
            local scale = size / g.tab
            t:ClearAllPoints()
            t:SetPoint("CENTER", view, "CENTER", (x + size / 2) / scale, g.tabs / scale)
            x = x + size + 10
        end
        view.lb:SetPoint("CENTER", view, "CENTER", -width / 2 - 26, g.tabs)
        view.rb:SetPoint("CENTER", view, "CENTER", width / 2 + 26, g.tabs)
        return
    end
    local half = (n - 1) / 2 * STEP
    for i, t in ipairs(view.tabs) do
        if i > n then break end
        local on = tabs[i] == wid
        local size = on and g.tabOn or g.tab
        paintTab(t, tabs[i], on, size)
        local a, scale = -half + (i - 1) * STEP, size / GEO.ring.tab
        t:ClearAllPoints()
        t:SetPoint("CENTER", view, "CENTER", g.tabs * math.sin(a) / scale, g.tabs * math.cos(a) / scale)
        polar(view.band[i], view, g.tabs, a, true)
    end
    -- The band goes on to LB and RB, then round
    for side = 1, 2 do
        local way = side == 1 and -1 or 1
        polar(view.band[n + side], view, g.tabs, way * (half + 0.62 * STEP), true)
        -- (the cap: its right half round, so turned over at the left end)
        local a = way * (half + 1.12 * STEP)
        polar(view.caps[side], view, g.tabs, a)
        view.caps[side]:SetRotation(-a + (way < 0 and math.pi or 0))
        polar(side == 1 and view.lb or view.rb, view, g.tabs, a)
    end
end

---------------------------------------------------------------------------
-- A page drawn: pic = { wid, list, n (its sections), title, tabs (nil: the
-- wheel alone), segments, help, caption (an entry's name and what it gives
-- back) }. What each slot holds (icon, count, cooldown) is
-- ConsumableWheel.lua's
---------------------------------------------------------------------------
function X:Paint(pic)
    local view, g = self.view, geo()
    local ring = g == GEO.ring
    self.pic = pic
    local words = isSay(pic.list[1])
    view.halo:SetShown(ring)
    if ring then
        view.bg:SetTexture(TEX .. "ck_look_ring")
        -- (its line at 174 in the 512 texture)
        local size = 512 * (words and g.say or g.r) / 174
        view.bg:SetSize(size, size)
    else
        view.bg:SetTexture(TEX .. format("ck_crown_%d", math.max(1, pic.n)))
        view.bg:SetSize(g.size, g.size)
    end
    self.tall = 0
    for i, seg in ipairs(pic.segments) do
        local e = i <= pic.n and pic.list[i] or nil
        if e and not isSay(e) and pic.caption then self.tall = math.max(self.tall, write(seg, pic.n, pic.caption(e))) end
    end
    for i, seg in ipairs(pic.segments) do
        local e = i <= pic.n and pic.list[i] or nil
        local say = isSay(e)
        seg.caption:Hide()
        seg.slot:SetShown(e ~= nil and not say)
        seg.say:SetShown(say)
        if say then
            placeSay(seg, view, e, i, pic.n)
            lightSay(seg, false)
        elseif e then
            placeSlot(seg, view, i, pic.n, false)
        end
    end
    view.title:SetText(pic.title or "")
    view.title:ClearAllPoints()
    view.title:SetPoint("CENTER", view, "CENTER", 0, pic.tabs and g.title or g.titleAlone)
    self:PaintTabs(pic.tabs, pic.wid)
    view.help:SetText(pic.help or "")
    view.help:ClearAllPoints()
    -- (on the ring, under the last captions)
    view.help:SetPoint("CENTER", view, "CENTER", 0, ring and self.tall > 0 and g.helpUnder or g.help)
    self.lit = nil
    self:Aim(nil)
end

-- What the stick points at: its slot bigger and gold, its section, the
-- pointer towards it (nil: nothing)
function X:Aim(i)
    local pic, view = self.pic, self.view
    if not pic then return end
    local g = geo()
    local function light(at, on)
        local seg, e = pic.segments[at], pic.list[at]
        if not (seg and e) then return end
        if isSay(e) then lightSay(seg, on) else placeSlot(seg, view, at, pic.n, on) end
    end
    if self.lit and self.lit ~= i then light(self.lit, false) end
    self.lit = i
    if i then light(i, true) end
    view.pointer:SetShown(i ~= nil)
    view.highlight:SetShown(i ~= nil and g == GEO.crown)
    if not i then return end
    local a = angle(i, pic.n)
    polar(view.pointer, view, isSay(pic.list[i]) and g.tipSay or g.tip, a, true)
    if g == GEO.crown then
        -- Cut to section 1, so turned about its own centre, then put where
        -- that centre goes
        local o, k = CUT[pic.n], g.size / 512
        view.highlight:SetTexture(TEX .. format("ck_crown_on_%d", pic.n))
        view.highlight:SetSize(o[1] * k, o[2] * k)
        view.highlight:ClearAllPoints()
        view.highlight:SetPoint("CENTER", view, "CENTER", k * (o[3] * math.cos(a) + o[4] * math.sin(a)),
            k * (o[4] * math.cos(a) - o[3] * math.sin(a)))
        view.highlight:SetRotation(-a)
    end
end

-- The middle: a name over a line, both in the middle of the wheel whatever
-- their number of lines. `words`: the name is a phrase, in full. An item's
-- long name and effect: smaller, to stay in the middle
function X:Middle(name, nameColor, line, lineColor, words)
    local view, g = self.view, geo()
    local width = self.pic and isSay(self.pic.list[1]) and g.nameSay or g.name
    -- (the ring's captions come nearer)
    if not words and g == GEO.ring and (self.tall or 0) > 0 and self.pic.n >= 5 then width = 160 end
    local long = words and #(name or "") > 100
    local top = long and view.small or words and view.words or view.name
    local under = view.count
    local function fill()
        top:SetWidth(long and width + 10 or width)
        under:SetWidth(width)
        top:SetText(name or "")
        under:SetText(line or "")
        return top:GetStringHeight() or 0, under:GetStringHeight() or 0
    end
    local a, b = fill()
    if not words and a + 5 + b > g.room then
        top, under = view.name2, view.count2
        a, b = fill()
    end
    for _, fs in ipairs({ view.name, view.words, view.small, view.name2 }) do fs:SetShown(fs == top) end
    view.count:SetShown(under == view.count)
    view.count2:SetShown(under == view.count2)
    top:SetTextColor(nameColor[1], nameColor[2], nameColor[3])
    under:SetTextColor(lineColor[1], lineColor[2], lineColor[3])
    local y = (a + 5 + b) / 2
    top:ClearAllPoints()
    top:SetPoint("TOP", view, "CENTER", 0, y)
    under:ClearAllPoints()
    under:SetPoint("TOP", view, "CENTER", 0, y - a - 5)
end

-- The look picked (the Wheels tab): every big wheel, at once
function X:Set(key)
    CK.db.settings.wheel.look = key == "ring" and "ring" or "crown"
    if CK.ConsumableWheel then CK.ConsumableWheel:Fill() end
end
