local ADDON_NAME, NS = ...

local DEFAULTS = {
    -- Appearance
    theme = "LUCKY",
    font = "DEFAULT",

    -- Toast popup settings
    point = "TOP",
    relativePoint = "TOP",
    x = 0,
    y = -140,
    toastAlpha = 0.78,
    toastScale = 1.0,
    hideInCombat = true,
    sound = true,
    saleSound = "LOOT_WINDOW_COIN_SOUND",
    readySound = true,
    readySoundKey = "TELL_MESSAGE",
    soundChannel = "Master",
    showNetCut = true,
    duration = 5.5,

    -- Payout timer bar list settings
    timerPoint = "TOPRIGHT",
    timerRelPoint = "TOPRIGHT",
    timerX = -260,
    timerY = -220,
    timerScale = 1.0,
    showTimers = true,
    hideWhenEmpty = true,
    timersCollapsed = false,
    timersShrunk = false,
    timerGrow = "DOWN", -- "DOWN" or "UP"
    maxTimerRows = 5,   -- Default visible rows before scrolling
    payoutDelay = 3600, -- 60 minutes default
    stackWindow = 120,  -- Merge same-commodity sales within 120s (0 = off)

    -- Minimap button settings
    minimapShow = true,
    minimapAngle = 220,

    -- Ledger UI settings
    ledgerPoint = "CENTER",
    ledgerRelPoint = "CENTER",
    ledgerX = 0,
    ledgerY = 0,
    ledgerRange = "ALL",   -- "TODAY", "WEEK", "ALL"
    ledgerAllChars = true, -- Show all characters or current character only

    -- Saved data
    auctions = {},
    payouts = {},
    ledger = {},
    projects = {},
}

local THEME_OPTIONS = {
    {
        key = "LUCKY",
        label = "Lucky Violet",
        bg = { 0.07, 0.08, 0.13 },
        bgAlt = { 0.09, 0.10, 0.16 },
        border = { 0.49, 0.23, 0.93 },
        toastBorder = { 0.95, 0.78, 0.24 },
        accent = { 0.54, 0.81, 0.94 },
        accentHex = "89cff0",
        header = { 1.00, 0.82, 0.15 },
        btnBg = { 0.16, 0.12, 0.28 },
        bar = { 0.32, 0.64, 0.86 },
        barSoon = { 0.90, 0.62, 0.16 },
        barReady = { 0.18, 0.72, 0.38 },
        swatch = { 0.49, 0.23, 0.93 },
    },
    {
        key = "AUCTION_GOLD",
        label = "Auction Gold",
        bg = { 0.11, 0.08, 0.06 },
        bgAlt = { 0.14, 0.10, 0.07 },
        border = { 0.88, 0.68, 0.20 },
        toastBorder = { 1.00, 0.82, 0.24 },
        accent = { 1.00, 0.84, 0.32 },
        accentHex = "ffd652",
        header = { 1.00, 0.85, 0.30 },
        btnBg = { 0.24, 0.17, 0.09 },
        bar = { 0.78, 0.58, 0.18 },
        barSoon = { 0.94, 0.50, 0.16 },
        barReady = { 0.24, 0.74, 0.36 },
        swatch = { 0.95, 0.76, 0.22 },
    },
    {
        key = "EMERALD",
        label = "Emerald Trade",
        bg = { 0.05, 0.10, 0.08 },
        bgAlt = { 0.07, 0.13, 0.10 },
        border = { 0.16, 0.74, 0.48 },
        toastBorder = { 0.30, 0.86, 0.60 },
        accent = { 0.46, 0.94, 0.72 },
        accentHex = "75f0b8",
        header = { 0.98, 0.85, 0.28 },
        btnBg = { 0.09, 0.22, 0.17 },
        bar = { 0.18, 0.68, 0.46 },
        barSoon = { 0.90, 0.66, 0.18 },
        barReady = { 0.26, 0.85, 0.45 },
        swatch = { 0.18, 0.78, 0.52 },
    },
    {
        key = "CRIMSON",
        label = "Crimson Forge",
        bg = { 0.12, 0.06, 0.07 },
        bgAlt = { 0.15, 0.08, 0.09 },
        border = { 0.84, 0.22, 0.26 },
        toastBorder = { 0.96, 0.46, 0.24 },
        accent = { 1.00, 0.62, 0.44 },
        accentHex = "ff9e70",
        header = { 1.00, 0.78, 0.28 },
        btnBg = { 0.26, 0.10, 0.12 },
        bar = { 0.76, 0.24, 0.28 },
        barSoon = { 0.95, 0.56, 0.18 },
        barReady = { 0.22, 0.74, 0.40 },
        swatch = { 0.86, 0.24, 0.28 },
    },
    {
        key = "FROST",
        label = "Frostweave",
        bg = { 0.05, 0.09, 0.15 },
        bgAlt = { 0.07, 0.12, 0.19 },
        border = { 0.34, 0.72, 0.96 },
        toastBorder = { 0.60, 0.86, 1.00 },
        accent = { 0.74, 0.92, 1.00 },
        accentHex = "bdebff",
        header = { 0.96, 0.86, 0.36 },
        btnBg = { 0.10, 0.19, 0.30 },
        bar = { 0.26, 0.62, 0.88 },
        barSoon = { 0.90, 0.65, 0.20 },
        barReady = { 0.20, 0.78, 0.52 },
        swatch = { 0.38, 0.75, 0.98 },
    },
    {
        key = "SLATE",
        label = "Stealth Slate",
        bg = { 0.08, 0.08, 0.09 },
        bgAlt = { 0.11, 0.11, 0.13 },
        border = { 0.42, 0.45, 0.50 },
        toastBorder = { 0.68, 0.72, 0.78 },
        accent = { 0.86, 0.90, 0.95 },
        accentHex = "dbe6f2",
        header = { 0.96, 0.84, 0.32 },
        btnBg = { 0.16, 0.17, 0.20 },
        bar = { 0.44, 0.49, 0.56 },
        barSoon = { 0.88, 0.62, 0.18 },
        barReady = { 0.20, 0.72, 0.40 },
        swatch = { 0.52, 0.55, 0.60 },
    },
}

local FONT_OPTIONS = {
    { key = "DEFAULT",  label = "WoW Default",   path = nil },
    { key = "FRIZQT",   label = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
    { key = "ARIALN",   label = "Arial Narrow",  path = "Fonts\\ARIALN.TTF" },
    { key = "MORPHEUS", label = "Morpheus",      path = "Fonts\\MORPHEUS.TTF" },
    { key = "SKURRI",   label = "Skurri",        path = "Fonts\\SKURRI.TTF" },
}

local SOUND_OPTIONS = {
    { key = "NONE",                   label = "Silent (None)",     kit = nil,                      id = nil },
    { key = "LOOT_WINDOW_COIN_SOUND", label = "Coin Jingling",     kit = "LOOT_WINDOW_COIN_SOUND", id = 120 },
    { key = "AUCTION_WINDOW_OPEN",    label = "Auction Bell",      kit = "AUCTION_WINDOW_OPEN",    id = 5274 },
    { key = "AUCTION_WINDOW_CLOSE",   label = "Auction Close",     kit = "AUCTION_WINDOW_CLOSE",   id = 5275 },
    { key = "MONEY_FRAME_OPEN",       label = "Coin Pouch Open",   kit = "MONEY_FRAME_OPEN",       id = 891 },
    { key = "MONEY_FRAME_CLOSE",      label = "Coin Pouch Close",  kit = "MONEY_FRAME_CLOSE",      id = 892 },
    { key = "TELL_MESSAGE",           label = "Whisper Chime",     kit = "TELL_MESSAGE",           id = 3081 },
    { key = "UI_BNET_TOAST",          label = "Toast Ding",        kit = "UI_BNET_TOAST",          id = 18019 },
    { key = "READY_CHECK",            label = "Ready Check",       kit = "READY_CHECK",            id = 8960 },
    { key = "MAP_PING",               label = "Minimap Ping",      kit = "MAP_PING",               id = 3175 },
    { key = "IG_QUEST_LIST_COMPLETE", label = "Quest Complete",    kit = "IG_QUEST_LIST_COMPLETE", id = 878 },
    { key = "IG_PLAYER_INVITE",       label = "Group Invite",      kit = "IG_PLAYER_INVITE",       id = 880 },
    { key = "ALARM_CLOCK_WARNING_2",  label = "Alarm Bell",        kit = "ALARM_CLOCK_WARNING_2",  id = 12867 },
    { key = "ALARM_CLOCK_WARNING_3",  label = "Alarm Chime",       kit = "ALARM_CLOCK_WARNING_3",  id = 12889 },
    { key = "RAID_WARNING",           label = "Raid Warning",      kit = "RAID_WARNING",           id = 8959 },
    { key = "LEVELUP",                label = "Level Up Fanfare",  kit = "LEVELUP",                id = 888 },
}

local SOUND_CHANNELS = { "Master", "SFX", "Dialog", "Ambience" }

local FACTION_AH_CUT = 0.05
local CACHE_TTL = 72 * 3600
local MIN_TIMER_ROWS = 1
local MAX_TIMER_ROWS = 25
local MIN_SCALE = 0.5
local MAX_SCALE = 1.8
local BAR_WIDTH = 286
local SHRUNK_WIDTH = 184
local BAR_HEIGHT = 24
local BAR_SPACING = 3

NS.FACTION_AH_CUT = FACTION_AH_CUT
NS.DEFAULTS = DEFAULTS
NS.THEME_OPTIONS = THEME_OPTIONS
NS.FONT_OPTIONS = FONT_OPTIONS
NS.SOUND_OPTIONS = SOUND_OPTIONS
NS.SOUND_CHANNELS = SOUND_CHANNELS
NS.MIN_TIMER_ROWS = MIN_TIMER_ROWS
NS.MAX_TIMER_ROWS = MAX_TIMER_ROWS
NS.MIN_SCALE = MIN_SCALE
NS.MAX_SCALE = MAX_SCALE

local db
local saleQueue = {}
local isShowing = false
local isUnlocked = false
local hideTimer = nil
local isHovering = false
local currentToastEntry = nil
local currentToastShownAt = 0
local nextPayoutUID = 1
local timerScrollOffset = 0

local lastEventName = nil
local lastEventTime = 0

local mailboxOpen = false
local prevSellerMails = {}

local pendingCommodity = nil
local pendingItemBids = {}
local lastCommodityLogAt = 0

------------------------------------------------------------------------
-- Shared Theme, Font & Audio Helpers
------------------------------------------------------------------------
function NS.GetDB()
    return db
end

function NS.GetTheme()
    local key = (db and db.theme) or DEFAULTS.theme
    for _, t in ipairs(THEME_OPTIONS) do
        if t.key == key then
            return t
        end
    end
    return THEME_OPTIONS[1]
end

function NS.GetThemeLabel(themeKey)
    for _, t in ipairs(THEME_OPTIONS) do
        if t.key == themeKey then
            return t.label
        end
    end
    return THEME_OPTIONS[1].label
end

function NS.GetFontPath(fontKey)
    local key = fontKey or (db and db.font) or DEFAULTS.font
    for _, f in ipairs(FONT_OPTIONS) do
        if f.key == key and f.path then
            return f.path
        end
    end
    if STANDARD_TEXT_FONT then return STANDARD_TEXT_FONT end
    local fallback = GameFontNormal and GameFontNormal:GetFont()
    return fallback or "Fonts\\FRIZQT__.TTF"
end

function NS.GetFontLabel(fontKey)
    for _, f in ipairs(FONT_OPTIONS) do
        if f.key == fontKey then
            return f.label
        end
    end
    return FONT_OPTIONS[1].label
end

function NS.ApplyFont(fontString, size, flags, overrideKey)
    if not fontString then return end
    local path = NS.GetFontPath(overrideKey)
    local ok = fontString:SetFont(path, size or 11, flags or "")
    if not ok then
        local fallback = STANDARD_TEXT_FONT or (GameFontNormal and GameFontNormal:GetFont()) or "Fonts\\FRIZQT__.TTF"
        fontString:SetFont(fallback, size or 11, flags or "")
    end
end

function NS.GetSoundLabel(soundKey)
    if not soundKey or soundKey == "NONE" then
        return "Silent (None)"
    end
    for _, opt in ipairs(SOUND_OPTIONS) do
        if opt.key == soundKey then
            return opt.label
        end
    end
    if tonumber(soundKey) then
        return "Custom ID (" .. tostring(soundKey) .. ")"
    end
    local shortFile = tostring(soundKey):match("([^\\/]+)$") or tostring(soundKey)
    return "File: " .. shortFile
end

function NS.PlayConfiguredSound(soundKey, isPreview)
    if not db then return end
    if not isPreview and not db.sound then return end
    if not soundKey or soundKey == "" or soundKey == "NONE" then return end

    local channel = db.soundChannel or "Master"

    for _, opt in ipairs(SOUND_OPTIONS) do
        if opt.key == soundKey then
            local kitID = (opt.kit and SOUNDKIT and SOUNDKIT[opt.kit]) or opt.id
            if kitID then
                pcall(PlaySound, kitID, channel)
            end
            return
        end
    end

    local numericID = tonumber(soundKey)
    if numericID then
        pcall(PlaySound, numericID, channel)
        return
    end

    if PlaySoundFile then
        pcall(PlaySoundFile, soundKey, channel)
    end
end

local function ResolveSoundInput(rawInput)
    local trimmed = (rawInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if trimmed == "" then return nil end

    local lower = trimmed:lower()
    for _, opt in ipairs(SOUND_OPTIONS) do
        if opt.key:lower() == lower or opt.label:lower() == lower then
            return opt.key
        end
    end
    for _, opt in ipairs(SOUND_OPTIONS) do
        if opt.label:lower():find(lower, 1, true) or opt.key:lower():find(lower, 1, true) then
            return opt.key
        end
    end

    if tonumber(trimmed) or trimmed:find("[\\/]") or trimmed:lower():match("%.ogg$") or trimmed:lower():match("%.mp3$") or trimmed:lower():match("%.wav$") then
        return trimmed
    end
    return nil
end

local function ResolveOptionKey(list, rawInput)
    local lower = (rawInput or ""):gsub("^%s+", ""):gsub("%s+$", ""):lower()
    if lower == "" then return nil end
    for _, opt in ipairs(list) do
        if opt.key:lower() == lower or opt.label:lower() == lower then
            return opt.key
        end
    end
    for _, opt in ipairs(list) do
        if opt.label:lower():find(lower, 1, true) or opt.key:lower():find(lower, 1, true) then
            return opt.key
        end
    end
    return nil
end

function NS.GetCharKey()
    local name = UnitName("player") or "Unknown"
    local realm = GetRealmName() or "Forever"
    return name .. "-" .. realm
end

function NS.StripFormatting(text)
    if not text then return "" end
    local clean = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
    clean = clean:gsub("|H.-|h%[(.-)%]|h", "%1")
    clean = clean:gsub("^%[(.-)%]$", "%1")
    clean = clean:gsub("^%s+", ""):gsub("%s+$", "")
    return clean
end

function NS.ParseNameAndQuantity(text)
    local clean = NS.StripFormatting(text)
    if clean == "" then return "", nil end

    local base, qty = clean:match("^(.-)%s*%((%d+)%)$")
    if not qty then
        base, qty = clean:match("^(.-)%s*[xX](%d+)$")
    end
    if not qty then
        base, qty = clean:match("^(.-)%s*×(%d+)$")
    end

    if qty then
        base = base:gsub("^%s+", ""):gsub("%s+$", "")
        return base, tonumber(qty)
    end
    return clean, nil
end

function NS.NormalizeName(text)
    local base = NS.ParseNameAndQuantity(text)
    return base:lower()
end

function NS.FormatMoney(copper, allowZero)
    if not copper then return nil end
    local neg = copper < 0
    local absCopper = math.floor(math.abs(copper) + 0.5)
    if absCopper == 0 and not allowZero then return nil end

    local formatted
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then
        formatted = C_CurrencyInfo.GetCoinTextureString(absCopper)
    elseif GetCoinTextureString then
        formatted = GetCoinTextureString(absCopper)
    else
        local g = math.floor(absCopper / 10000)
        local s = math.floor((absCopper % 10000) / 100)
        local c = absCopper % 100
        formatted = string.format("%dg %ds %dc", g, s, c)
    end

    if neg then
        return "|cffff6b6b-" .. formatted .. "|r"
    end
    return formatted
end

function NS.GetQualityRGB(quality)
    if quality and C_Item and C_Item.GetItemQualityColor then
        local r, g, b = C_Item.GetItemQualityColor(quality)
        if r then return r, g, b end
    elseif quality and GetItemQualityColor then
        local r, g, b = GetItemQualityColor(quality)
        if r then return r, g, b end
    end
    return 0.95, 0.78, 0.24
end

local function IsInCombat()
    return (InCombatLockdown and InCombatLockdown())
        or (UnitAffectingCombat and UnitAffectingCombat("player"))
        or false
end

local function FormatTimeLeft(seconds)
    if seconds <= 0 then
        return "MAIL READY!"
    end
    local total = math.ceil(seconds)
    local h = math.floor(total / 3600)
    local m = math.floor((total % 3600) / 60)
    local s = total % 60
    if h > 0 then
        return string.format("%dh %02dm", h, m)
    end
    return string.format("%d:%02d", m, s)
end

local function GetCharCache()
    local key = NS.GetCharKey()
    db.auctions[key] = db.auctions[key] or { byID = {}, byName = {} }
    return db.auctions[key]
end

function NS.GetCharPayouts()
    local key = NS.GetCharKey()
    db.payouts[key] = db.payouts[key] or {}
    return db.payouts[key]
end

local function GetCharPayouts()
    return NS.GetCharPayouts()
end

local function GetMaxTimerRows()
    local val = (db and db.maxTimerRows) or DEFAULTS.maxTimerRows
    return math.max(MIN_TIMER_ROWS, math.min(MAX_TIMER_ROWS, math.floor(val)))
end

local function ClampScale(val)
    if not val then return 1.0 end
    if val > 10 and val <= 200 then
        val = val / 100
    end
    val = math.max(MIN_SCALE, math.min(MAX_SCALE, val))
    return math.floor(val * 100 + 0.5) / 100
end

local function PruneOldCache(cache)
    local now = time()
    for id, entry in pairs(cache.byID) do
        if not entry.updatedAt or (now - entry.updatedAt) > CACHE_TTL then
            cache.byID[id] = nil
        end
    end
    for nameKey, entry in pairs(cache.byName) do
        if not entry.updatedAt or (now - entry.updatedAt) > CACHE_TTL then
            cache.byName[nameKey] = nil
        end
    end
end

local function BuildSoldPattern()
    if not ERR_AUCTION_SOLD_S then return nil end
    local escaped = ERR_AUCTION_SOLD_S:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    return "^" .. escaped:gsub("%%%%s", "(.+)") .. "$"
end

local SOLD_PATTERN = BuildSoldPattern()

local function LookupItemMetadata(itemRef)
    if not itemRef then return nil end
    local getInfo = (C_Item and C_Item.GetItemInfo) or GetItemInfo
    if getInfo then
        local name, link, quality, _, _, _, _, maxStack, _, icon = getInfo(itemRef)
        if name then
            return name, link, quality, icon, (maxStack and maxStack > 1)
        end
    end
    if type(itemRef) == "number" then
        local getIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
        local icon = getIcon and getIcon(itemRef)
        local name = (C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(itemRef)) or ("Item #" .. itemRef)
        return name, nil, 1, icon, nil
    end
    return nil
end

------------------------------------------------------------------------
-- Auction Price Caching
------------------------------------------------------------------------
local function StoreByName(name, entry)
    if not name or name == "" then return end
    local cache = GetCharCache()
    cache.byName[NS.NormalizeName(name)] = entry
end

local function RefreshOwnedAuctionsCache()
    if not (C_AuctionHouse and C_AuctionHouse.GetOwnedAuctions) then return end
    local owned = C_AuctionHouse.GetOwnedAuctions()
    if not owned then return end

    local cache = GetCharCache()
    local now = time()

    for _, info in ipairs(owned) do
        local price = (info.buyoutAmount and info.buyoutAmount > 0) and info.buyoutAmount
            or (info.bidAmount and info.bidAmount > 0 and info.bidAmount)
            or 0

        local keyInfo = info.itemKey and C_AuctionHouse.GetItemKeyInfo(info.itemKey)
        local itemName = (keyInfo and keyInfo.itemName) or nil
        local icon = (keyInfo and keyInfo.iconFileID) or nil
        local quality = (keyInfo and keyInfo.quality) or nil
        local isCommodity = (keyInfo and keyInfo.isCommodity) or false
        local itemLink = info.itemLink
        local itemID = info.itemKey and info.itemKey.itemID

        if itemLink and (not itemName or not icon) then
            local n, _, q, tex, stackable = LookupItemMetadata(itemLink)
            itemName = itemName or n
            quality = quality or q
            icon = icon or tex
            if not isCommodity and stackable then
                isCommodity = true
            end
        end

        if not icon and itemID then
            local getIcon = (C_Item and C_Item.GetItemIconByID) or GetItemIcon
            if getIcon then
                icon = getIcon(itemID)
            end
        end

        if itemName and price > 0 then
            local entry = {
                itemID = itemID,
                name = itemName,
                link = itemLink,
                icon = icon,
                quality = quality,
                price = price,
                quantity = info.quantity or 1,
                isCommodity = isCommodity,
                updatedAt = now,
            }
            if info.auctionID then
                cache.byID[info.auctionID] = entry
            end
            cache.byName[NS.NormalizeName(itemName)] = entry
        end
    end

    PruneOldCache(cache)
end

local function LookupSaleData(rawText, auctionID)
    local cache = GetCharCache()
    if auctionID and cache.byID[auctionID] then
        return cache.byID[auctionID], true
    end
    local norm = NS.NormalizeName(rawText)
    if norm ~= "" and cache.byName[norm] then
        return cache.byName[norm], false
    end
    return nil, false
end

------------------------------------------------------------------------
-- Payout Timer Bar List UI (Scrollable + Collapsible + Shrinkable)
------------------------------------------------------------------------
local UpdateTimerBars
local barPool = {}

local function ScrollTimers(delta)
    if not db or db.timersCollapsed or db.timersShrunk then return end
    local list = GetCharPayouts()
    local maxOffset = math.max(0, #list - GetMaxTimerRows())
    if maxOffset <= 0 then
        timerScrollOffset = 0
        return
    end
    local nextOffset = math.max(0, math.min(maxOffset, timerScrollOffset + delta))
    if nextOffset ~= timerScrollOffset then
        timerScrollOffset = nextOffset
        UpdateTimerBars()
    end
end

local timerAnchor = CreateFrame("Frame", "LuckyGavelTimerAnchor", UIParent, "BackdropTemplate")
timerAnchor:SetSize(BAR_WIDTH, 22)
timerAnchor:SetFrameStrata("MEDIUM")
timerAnchor:SetClampedToScreen(true)
timerAnchor:EnableMouse(true)
timerAnchor:EnableMouseWheel(true)
timerAnchor:SetMovable(true)
timerAnchor:RegisterForDrag("LeftButton")
timerAnchor:Hide()

timerAnchor:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
})

timerAnchor:SetScript("OnMouseWheel", function(_, delta)
    ScrollTimers(delta > 0 and -1 or 1)
end)

local function MakeHeaderSmallButton(width, label)
    local b = CreateFrame("Button", nil, timerAnchor, "BackdropTemplate")
    b:SetSize(width, 16)
    b:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("CENTER", 0, 0)
    txt:SetText(label)
    b.txt = txt
    return b
end

-- Collapse / Expand button (- / +)
local collapseBtn = MakeHeaderSmallButton(16, "-")
collapseBtn:SetPoint("LEFT", timerAnchor, "LEFT", 3, 0)
collapseBtn:SetScript("OnClick", function()
    if NS.ToggleCollapse then NS.ToggleCollapse() end
end)
collapseBtn:SetScript("OnEnter", function(self)
    self:SetBackdropBorderColor(1, 0.82, 0.25, 1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine((db and db.timersCollapsed) and "Expand Payout Timers" or "Collapse Payout Timers", 0.54, 0.81, 0.94)
    GameTooltip:AddLine("Fold timer bars into the header line (/gavel collapse)", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end)
collapseBtn:SetScript("OnLeave", function(self)
    local th = NS.GetTheme()
    self:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.75)
    GameTooltip:Hide()
end)

-- Shrink / Mini mode button (>< / <>) right next to Collapse
local shrinkBtn = MakeHeaderSmallButton(20, "><")
shrinkBtn:SetPoint("LEFT", collapseBtn, "RIGHT", 2, 0)
shrinkBtn:SetScript("OnClick", function()
    if NS.ToggleShrink then NS.ToggleShrink() end
end)
shrinkBtn:SetScript("OnEnter", function(self)
    self:SetBackdropBorderColor(1, 0.82, 0.25, 1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    if db and db.timersShrunk then
        GameTooltip:AddLine("Expand Full Timer Header", 0.54, 0.81, 0.94)
        GameTooltip:AddLine("Return to full payout timer view (/gavel shrink)", 0.8, 0.8, 0.8)
    else
        GameTooltip:AddLine("Shrink to Mini Summary", 0.54, 0.81, 0.94)
        GameTooltip:AddLine("Show only shortest timer & incoming gold (/gavel shrink)", 0.8, 0.8, 0.8)
    end
    GameTooltip:Show()
end)
shrinkBtn:SetScript("OnLeave", function(self)
    local th = NS.GetTheme()
    self:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.75)
    GameTooltip:Hide()
end)

-- Quick Ledger button on the right
local ledgerBtn = MakeHeaderSmallButton(32, "Log")
ledgerBtn:SetPoint("RIGHT", timerAnchor, "RIGHT", -3, 0)
ledgerBtn:SetScript("OnClick", function()
    if NS.ToggleLedger then NS.ToggleLedger() end
end)
ledgerBtn:SetScript("OnEnter", function(self)
    self:SetBackdropBorderColor(1, 0.82, 0.25, 1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Open Lucky Gavel Ledger", 0.54, 0.81, 0.94)
    GameTooltip:AddLine("View Sales, Purchases & Craft Profit (/gavel log)", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end)
ledgerBtn:SetScript("OnLeave", function(self)
    local th = NS.GetTheme()
    self:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.75)
    GameTooltip:Hide()
end)

-- Tiny Clear All button next to Log
local clearAllBtn = MakeHeaderSmallButton(24, "Clr")
clearAllBtn:SetPoint("RIGHT", ledgerBtn, "LEFT", -3, 0)
clearAllBtn:SetScript("OnClick", function()
    if not db then return end
    db.payouts[NS.GetCharKey()] = {}
    timerScrollOffset = 0
    UpdateTimerBars()
end)
clearAllBtn:SetScript("OnEnter", function(self)
    self:SetBackdropBorderColor(1, 0.38, 0.38, 1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Clear All Timers", 1, 0.45, 0.45)
    GameTooltip:AddLine("Remove all active payout timers (/gavel clear)", 0.8, 0.8, 0.8)
    GameTooltip:Show()
end)
clearAllBtn:SetScript("OnLeave", function(self)
    local th = NS.GetTheme()
    self:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.75)
    GameTooltip:Hide()
end)

local anchorTitle = timerAnchor:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
anchorTitle:SetPoint("LEFT", shrinkBtn, "RIGHT", 5, 0)
anchorTitle:SetJustifyH("LEFT")
anchorTitle:SetWordWrap(false)
anchorTitle:SetText("GAVEL")

local anchorTotal = timerAnchor:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
anchorTotal:SetPoint("RIGHT", clearAllBtn, "LEFT", -5, 0)
anchorTotal:SetJustifyH("RIGHT")

-- Tooltip when hovering the timer header in Shrunk mode
timerAnchor:SetScript("OnEnter", function(self)
    if not db or not db.timersShrunk then return end
    local list = GetCharPayouts()
    local now = time()
    local ready, totalNet = 0, 0
    for _, e in ipairs(list) do
        if (e.readyAt or 0) <= now then ready = ready + 1 end
        totalNet = totalNet + (e.netPrice or (e.price and math.floor(e.price * (1 - FACTION_AH_CUT) + 0.5)) or 0)
    end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:AddLine("Lucky Gavel — Mini Mode", 0.54, 0.81, 0.94)
    GameTooltip:AddDoubleLine("Pending Payouts:", tostring(#list), 0.8, 0.8, 0.8, 1, 1, 1)
    if ready > 0 then
        GameTooltip:AddDoubleLine("Ready in Mailbox:", tostring(ready), 0.22, 0.92, 0.48, 0.22, 0.92, 0.48)
    elseif list[1] then
        GameTooltip:AddDoubleLine("Next Payout:", FormatTimeLeft((list[1].readyAt or now) - now), 0.8, 0.8, 0.8, 1, 0.85, 0.25)
    end
    if totalNet > 0 then
        GameTooltip:AddDoubleLine("Incoming Gold:", NS.FormatMoney(totalNet) or "-", 0.8, 0.8, 0.8, 1, 1, 1)
    end
    GameTooltip:AddLine("Click <> to expand | Right-click for Ledger", 0.6, 0.6, 0.6)
    GameTooltip:Show()
end)
timerAnchor:SetScript("OnLeave", function()
    GameTooltip:Hide()
end)
timerAnchor:SetScript("OnMouseUp", function(_, button)
    if isUnlocked then return end
    if db and db.timersShrunk and button == "RightButton" then
        if NS.ToggleLedger then NS.ToggleLedger() end
    end
end)

-- Scroll footer bar
local scrollFooter = CreateFrame("Frame", nil, timerAnchor, "BackdropTemplate")
scrollFooter:SetSize(BAR_WIDTH, 18)
scrollFooter:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
})
scrollFooter:EnableMouse(true)
scrollFooter:EnableMouseWheel(true)
scrollFooter:SetScript("OnMouseWheel", function(_, delta)
    ScrollTimers(delta > 0 and -1 or 1)
end)
scrollFooter:Hide()

local footerUpBtn = CreateFrame("Button", nil, scrollFooter, "BackdropTemplate")
footerUpBtn:SetSize(22, 14)
footerUpBtn:SetPoint("LEFT", scrollFooter, "LEFT", 3, 0)
footerUpBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
})
local footerUpTxt = footerUpBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
footerUpTxt:SetPoint("CENTER", 0, -1)
footerUpTxt:SetText("^")
footerUpBtn:SetScript("OnClick", function() ScrollTimers(-1) end)

local footerDownBtn = CreateFrame("Button", nil, scrollFooter, "BackdropTemplate")
footerDownBtn:SetSize(22, 14)
footerDownBtn:SetPoint("RIGHT", scrollFooter, "RIGHT", -3, 0)
footerDownBtn:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 1,
})
local footerDownTxt = footerDownBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
footerDownTxt:SetPoint("CENTER", 0, 1)
footerDownTxt:SetText("v")
footerDownBtn:SetScript("OnClick", function() ScrollTimers(1) end)

local footerText = scrollFooter:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
footerText:SetPoint("LEFT", footerUpBtn, "RIGHT", 4, 0)
footerText:SetPoint("RIGHT", footerDownBtn, "LEFT", -4, 0)
footerText:SetJustifyH("CENTER")

timerAnchor:SetScript("OnDragStart", function(self)
    if isUnlocked then
        self:StartMoving()
    end
end)

timerAnchor:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    db.timerPoint = point
    db.timerRelPoint = relPoint
    db.timerX = math.floor(x + 0.5)
    db.timerY = math.floor(y + 0.5)
end)

local function RemovePayoutByUID(uid)
    local list = GetCharPayouts()
    for i = #list, 1, -1 do
        if list[i].uid == uid then
            table.remove(list, i)
            break
        end
    end
    UpdateTimerBars()
end

local function PulseBarByUID(uid)
    for _, row in ipairs(barPool) do
        if row:IsShown() and row.payoutUID == uid and row.pulseAnim then
            row.pulseAnim:Stop()
            row.pulseAnim:Play()
            break
        end
    end
end

local function ApplyRowThemeAndFont(row)
    local th = NS.GetTheme()
    row:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.86)
    row.bgTex:SetColorTexture(th.bgAlt[1], th.bgAlt[2], th.bgAlt[3], 0.82)
    row.pulseTex:SetColorTexture(th.accent[1], th.accent[2], th.accent[3], 1)
    NS.ApplyFont(row.labelText, 11, "")
    NS.ApplyFont(row.timeText, 11, "")
    NS.ApplyFont(row.iconCount, 10, "OUTLINE")
end

local function CreateTimerBar(index)
    local row = CreateFrame("Frame", nil, timerAnchor, "BackdropTemplate")
    row:SetSize(BAR_WIDTH, BAR_HEIGHT)
    row:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    row:EnableMouse(true)
    row:EnableMouseWheel(true)
    row:SetScript("OnMouseWheel", function(_, delta)
        ScrollTimers(delta > 0 and -1 or 1)
    end)

    local iconFrame = CreateFrame("Frame", nil, row, "BackdropTemplate")
    iconFrame:SetSize(BAR_HEIGHT - 2, BAR_HEIGHT - 2)
    iconFrame:SetPoint("LEFT", row, "LEFT", 1, 0)
    iconFrame:SetBackdrop({
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })

    local icon = iconFrame:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 1, -1)
    icon:SetPoint("BOTTOMRIGHT", -1, 1)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    row.icon = icon
    row.iconFrame = iconFrame

    local iconCount = iconFrame:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    iconCount:SetPoint("BOTTOMRIGHT", iconFrame, "BOTTOMRIGHT", -1, 1)
    iconCount:SetJustifyH("RIGHT")
    iconCount:SetTextColor(1, 0.95, 0.70)
    iconCount:Hide()
    row.iconCount = iconCount

    local bar = CreateFrame("StatusBar", nil, row)
    bar:SetPoint("TOPLEFT", iconFrame, "TOPRIGHT", 1, -1)
    bar:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -1, 1)
    bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    bar:SetMinMaxValues(0, 1)
    bar:SetValue(1)
    row.bar = bar

    local bgTex = bar:CreateTexture(nil, "BACKGROUND")
    bgTex:SetAllPoints(bar)
    row.bgTex = bgTex

    local pulseTex = bar:CreateTexture(nil, "OVERLAY")
    pulseTex:SetAllPoints(bar)
    pulseTex:SetBlendMode("ADD")
    pulseTex:SetAlpha(0)
    row.pulseTex = pulseTex

    local pulseAnim = pulseTex:CreateAnimationGroup()
    local pIn = pulseAnim:CreateAnimation("Alpha")
    pIn:SetOrder(1)
    pIn:SetDuration(0.08)
    pIn:SetFromAlpha(0)
    pIn:SetToAlpha(0.55)

    local pOut = pulseAnim:CreateAnimation("Alpha")
    pOut:SetOrder(2)
    pOut:SetDuration(0.32)
    pOut:SetFromAlpha(0.55)
    pOut:SetToAlpha(0)
    row.pulseAnim = pulseAnim

    local timeText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    timeText:SetPoint("RIGHT", bar, "RIGHT", -5, 0)
    timeText:SetJustifyH("RIGHT")
    row.timeText = timeText

    local labelText = bar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    labelText:SetPoint("LEFT", bar, "LEFT", 5, 0)
    labelText:SetPoint("RIGHT", timeText, "LEFT", -6, 0)
    labelText:SetJustifyH("LEFT")
    labelText:SetWordWrap(false)
    row.labelText = labelText

    row:SetScript("OnMouseUp", function(self, button)
        if button == "RightButton" and self.payoutUID then
            RemovePayoutByUID(self.payoutUID)
        end
    end)

    row:SetScript("OnEnter", function(self)
        if not self.payoutEntry then return end
        local e = self.payoutEntry
        local qty = e.quantity or 1
        local sales = e.salesCount or 1
        local title = e.displayName or e.name or "Auction Payout"
        if qty > 1 then
            title = title .. string.format(" |cff%sx%d|r", NS.GetTheme().accentHex, qty)
        end

        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(title, 1, 1, 1)

        if sales > 1 then
            GameTooltip:AddDoubleLine("Combined Sales:", tostring(sales) .. " mails", 0.8, 0.8, 0.8, 0.54, 0.81, 0.94)
        end
        if e.isCommodity and e.unitPrice and e.unitPrice > 0 then
            GameTooltip:AddDoubleLine("Unit Price:", NS.FormatMoney(e.unitPrice) or "-", 0.8, 0.8, 0.8, 1, 1, 1)
        end
        if e.price and e.price > 0 then
            local net = e.netPrice or math.floor(e.price * (1 - FACTION_AH_CUT) + 0.5)
            GameTooltip:AddDoubleLine("Total Sale Price:", NS.FormatMoney(e.price) or "-", 0.8, 0.8, 0.8, 1, 1, 1)
            GameTooltip:AddDoubleLine("Est. Mail Payout:", NS.FormatMoney(net) or "-", 0.54, 0.81, 0.94, 1, 1, 1)
        end

        local now = time()
        local rem = (e.readyAt or 0) - now
        if rem <= 0 then
            GameTooltip:AddLine("All gold in this batch should be in your mailbox!", 0.22, 0.92, 0.48)
        else
            if sales > 1 and e.firstReadyAt and e.firstReadyAt < (e.readyAt or 0) then
                local firstRem = e.firstReadyAt - now
                GameTooltip:AddDoubleLine("First Mail:", firstRem <= 0 and "|cff38eb7aREADY|r" or FormatTimeLeft(firstRem), 0.8, 0.8, 0.8, 1, 0.85, 0.25)
                GameTooltip:AddDoubleLine("All Ready In:", FormatTimeLeft(rem), 0.8, 0.8, 0.8, 1, 0.85, 0.25)
            else
                GameTooltip:AddDoubleLine("Arrives in:", FormatTimeLeft(rem), 0.8, 0.8, 0.8, 1, 0.85, 0.25)
            end
        end
        GameTooltip:AddLine("Scroll wheel to browse | Right-click to dismiss", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)

    row:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    ApplyRowThemeAndFont(row)
    barPool[index] = row
    return row
end

local function PositionBarRow(row, visualIndex)
    row:ClearAllPoints()
    local offset = (visualIndex - 1) * (BAR_HEIGHT + BAR_SPACING) + BAR_SPACING
    if db.timerGrow == "UP" then
        row:SetPoint("BOTTOMLEFT", timerAnchor, "TOPLEFT", 0, offset)
    else
        row:SetPoint("TOPLEFT", timerAnchor, "BOTTOMLEFT", 0, -offset)
    end
end

UpdateTimerBars = function()
    if not db then return end
    local list = GetCharPayouts()
    local th = NS.GetTheme()

    if not db.showTimers and not isUnlocked then
        timerAnchor:Hide()
        return
    end

    table.sort(list, function(a, b)
        return (a.readyAt or 0) < (b.readyAt or 0)
    end)

    -- Respect the Hide List When No Auctions toggle
    if #list == 0 and db.hideWhenEmpty and not isUnlocked then
        timerScrollOffset = 0
        timerAnchor:Hide()
        return
    end

    timerAnchor:Show()

    local now = time()
    local totalIncoming = 0
    local readyCount = 0
    local playReadyChime = false

    for _, entry in ipairs(list) do
        local p = entry.netPrice or (entry.price and math.floor(entry.price * (1 - FACTION_AH_CUT) + 0.5)) or 0
        totalIncoming = totalIncoming + p
        if (entry.readyAt or 0) <= now then
            readyCount = readyCount + 1
            if not entry.notifiedReady then
                entry.notifiedReady = true
                playReadyChime = true
            end
        end
    end

    if playReadyChime and db.readySound and not IsInCombat() then
        NS.PlayConfiguredSound(db.readySoundKey)
    end

    -- Handle Shrunk (Mini) Mode: only incoming gold + shortest remaining time
    if db.timersShrunk then
        timerAnchor:SetWidth(SHRUNK_WIDTH)
        collapseBtn:Hide()
        ledgerBtn:Hide()
        clearAllBtn:Hide()

        shrinkBtn:ClearAllPoints()
        shrinkBtn:SetPoint("LEFT", timerAnchor, "LEFT", 3, 0)
        shrinkBtn.txt:SetText("<>")

        anchorTitle:ClearAllPoints()
        anchorTitle:SetPoint("LEFT", shrinkBtn, "RIGHT", 6, 0)
        anchorTotal:ClearAllPoints()
        anchorTotal:SetPoint("RIGHT", timerAnchor, "RIGHT", -6, 0)

        if #list == 0 then
            anchorTitle:SetText(isUnlocked and "|cff89cff0MINI (DRAG)|r" or "|cff8892a0No Auctions|r")
            anchorTotal:SetText("")
        else
            if readyCount > 0 then
                anchorTitle:SetText(readyCount > 1
                    and string.format("|cff38eb7a%d READY!|r", readyCount)
                    or "|cff38eb7aREADY!|r")
            else
                local soonest = (list[1].readyAt or now) - now
                if soonest <= 300 then
                    anchorTitle:SetText("|cffffb347" .. FormatTimeLeft(soonest) .. "|r")
                else
                    anchorTitle:SetText(FormatTimeLeft(soonest))
                end
            end
            anchorTotal:SetText(totalIncoming > 0 and NS.FormatMoney(totalIncoming) or "")
        end

        for i = 1, #barPool do
            barPool[i]:Hide()
        end
        scrollFooter:Hide()
        return
    end

    -- Normal / Collapsed Header Layout
    timerAnchor:SetWidth(BAR_WIDTH)
    collapseBtn:Show()
    ledgerBtn:Show()
    clearAllBtn:Show()

    shrinkBtn:ClearAllPoints()
    shrinkBtn:SetPoint("LEFT", collapseBtn, "RIGHT", 2, 0)
    shrinkBtn.txt:SetText("><")

    anchorTitle:ClearAllPoints()
    anchorTitle:SetPoint("LEFT", shrinkBtn, "RIGHT", 5, 0)
    anchorTotal:ClearAllPoints()
    anchorTotal:SetPoint("RIGHT", clearAllBtn, "LEFT", -5, 0)

    collapseBtn.txt:SetText(db.timersCollapsed and "+" or "-")

    local maxRows = GetMaxTimerRows()
    local maxOffset = math.max(0, #list - maxRows)
    timerScrollOffset = math.max(0, math.min(timerScrollOffset, maxOffset))

    anchorTitle:SetText("GAVEL")

    if #list == 0 then
        if isUnlocked then
            anchorTotal:SetText("|cff" .. th.accentHex .. db.timerGrow .. "|r")
        else
            anchorTotal:SetText("|cff7a8294No Auctions|r")
        end
    else
        anchorTotal:SetText(totalIncoming > 0 and NS.FormatMoney(totalIncoming) or "")
    end

    if db.timersCollapsed or #list == 0 then
        for i = 1, #barPool do
            barPool[i]:Hide()
        end
        scrollFooter:Hide()
        return
    end

    local shownCount = math.min(#list - timerScrollOffset, maxRows)
    if shownCount < 0 then shownCount = 0 end

    for i = 1, shownCount do
        local entry = list[timerScrollOffset + i]
        local row = barPool[i] or CreateTimerBar(i)
        PositionBarRow(row, i)

        row.payoutUID = entry.uid
        row.payoutEntry = entry

        row.icon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_Coin_02")
        local qr, qg, qb = NS.GetQualityRGB(entry.quality)
        row.iconFrame:SetBackdropBorderColor(qr, qg, qb, 0.95)

        local qty = entry.quantity or 1
        if qty > 1 then
            row.iconCount:SetText(qty > 999 and "999+" or tostring(qty))
            row.iconCount:Show()
        else
            row.iconCount:Hide()
        end

        local dur = (entry.duration and entry.duration > 0) and entry.duration or 3600
        local remaining = (entry.readyAt or now) - now
        local displayMoney = entry.netPrice
            or (entry.price and db.showNetCut and math.floor(entry.price * (1 - FACTION_AH_CUT) + 0.5))
            or entry.price

        local label = entry.name or entry.displayName or "Auction"
        if qty > 1 then
            label = string.format("%s |cff%sx%d|r", label, th.accentHex, qty)
        end
        if displayMoney and displayMoney > 0 then
            label = label .. "  " .. (NS.FormatMoney(displayMoney) or "")
        end
        row.labelText:SetText(label)

        if remaining <= 0 then
            row.bar:SetValue(1)
            row.bar:SetStatusBarColor(th.barReady[1], th.barReady[2], th.barReady[3], 0.95)
            row:SetBackdropBorderColor(th.toastBorder[1], th.toastBorder[2], th.toastBorder[3], 0.95)
            row.timeText:SetText("|cffffe259MAIL READY!|r")
        else
            local frac = math.max(0, math.min(1, remaining / dur))
            row.bar:SetValue(frac)
            if remaining <= 300 then
                row.bar:SetStatusBarColor(th.barSoon[1], th.barSoon[2], th.barSoon[3], 0.92)
                row:SetBackdropBorderColor(th.barSoon[1], th.barSoon[2], th.barSoon[3], 0.9)
            else
                row.bar:SetStatusBarColor(th.bar[1], th.bar[2], th.bar[3], 0.90)
                row:SetBackdropBorderColor(th.border[1] * 0.65, th.border[2] * 0.65, th.border[3] * 0.65, 0.95)
            end
            row.timeText:SetText(FormatTimeLeft(remaining))
        end

        row:Show()
    end

    for i = shownCount + 1, #barPool do
        barPool[i]:Hide()
    end

    if #list > maxRows then
        local firstIdx = timerScrollOffset + 1
        local lastIdx = timerScrollOffset + shownCount
        footerText:SetText(string.format("%d-%d of %d  |cff%s(Scroll)|r", firstIdx, lastIdx, #list, th.accentHex))

        footerUpBtn:SetEnabled(timerScrollOffset > 0)
        footerUpBtn:SetAlpha(timerScrollOffset > 0 and 1.0 or 0.35)
        footerDownBtn:SetEnabled(timerScrollOffset < maxOffset)
        footerDownBtn:SetAlpha(timerScrollOffset < maxOffset and 1.0 or 0.35)

        scrollFooter:ClearAllPoints()
        local offset = shownCount * (BAR_HEIGHT + BAR_SPACING) + BAR_SPACING
        if db.timerGrow == "UP" then
            scrollFooter:SetPoint("BOTTOMLEFT", timerAnchor, "TOPLEFT", 0, offset)
        else
            scrollFooter:SetPoint("TOPLEFT", timerAnchor, "BOTTOMLEFT", 0, -offset)
        end
        scrollFooter:Show()
    else
        scrollFooter:Hide()
    end
end

NS.UpdateTimerBars = UpdateTimerBars

local barElapsed = 0
timerAnchor:SetScript("OnUpdate", function(_, elapsed)
    barElapsed = barElapsed + elapsed
    if barElapsed >= 0.2 then
        barElapsed = 0
        UpdateTimerBars()
    end
end)

local function AddPayoutTimer(data, customDuration)
    if not db then return end
    local list = GetCharPayouts()
    local now = time()
    local dur = customDuration or db.payoutDelay or 3600
    local cleanName = (data.name and data.name ~= "" and data.name)
        or NS.ParseNameAndQuantity(data.displayName)
        or "Auction Item"
    local normName = NS.NormalizeName(cleanName)
    local qty = (data.quantity and data.quantity > 0) and data.quantity or 1
    local saleGross = (data.price and data.price > 0) and data.price or nil
    local saleNet = saleGross and math.floor(saleGross * (1 - FACTION_AH_CUT) + 0.5) or nil

    local stackWin = db.stackWindow or 0
    if data.isCommodity and stackWin > 0 then
        local target = nil
        local latestSoldAt = -1
        for _, entry in ipairs(list) do
            if entry.isCommodity
                and entry.normName == normName
                and not entry.notifiedReady
                and (entry.readyAt or 0) > now
                and (now - (entry.soldAt or 0)) <= stackWin
            then
                if (entry.soldAt or 0) > latestSoldAt then
                    target = entry
                    latestSoldAt = entry.soldAt or 0
                end
            end
        end

        if target then
            target.quantity = (target.quantity or 1) + qty
            target.salesCount = (target.salesCount or 1) + 1
            if saleGross then
                target.price = (target.price or 0) + saleGross
                target.netPrice = (target.netPrice or 0) + saleNet
            end
            if data.unitPrice and data.unitPrice > 0 then
                target.unitPrice = data.unitPrice
            end
            target.icon = target.icon or data.icon
            target.quality = target.quality or data.quality
            target.firstReadyAt = target.firstReadyAt or target.readyAt
            target.lastSoldAt = now
            target.readyAt = math.max(target.readyAt or 0, now + dur)
            target.duration = math.max(target.duration or dur, dur)

            UpdateTimerBars()
            PulseBarByUID(target.uid)
            return
        end
    end

    nextPayoutUID = nextPayoutUID + 1
    local entry = {
        uid = now .. "_" .. nextPayoutUID,
        name = cleanName,
        displayName = data.displayName or cleanName,
        normName = normName,
        icon = data.icon,
        quality = data.quality,
        price = saleGross,
        netPrice = saleNet,
        unitPrice = data.unitPrice,
        quantity = qty,
        salesCount = 1,
        isCommodity = data.isCommodity and true or false,
        soldAt = now,
        lastSoldAt = now,
        duration = dur,
        firstReadyAt = now + dur,
        readyAt = now + dur,
        notifiedReady = false,
    }

    table.insert(list, entry)
    UpdateTimerBars()
end

------------------------------------------------------------------------
-- Mailbox Sync
------------------------------------------------------------------------
local mailboxSynced = false
local lootedThisVisit = false
local prevUnclaimedMails = {}

local SOLD_MAIL_PATTERN = (function()
    if not AUCTION_SOLD_MAIL_SUBJECT then return nil end
    local escaped = AUCTION_SOLD_MAIL_SUBJECT:gsub("([%(%)%.%%%+%-%*%?%[%]%^%$])", "%%%1")
    return "^" .. escaped:gsub("%%%%s", "(.+)") .. "$"
end)()

local function NamesRoughlyMatch(a, b)
    if not a or not b or a == "" or b == "" then return false end
    if a == b then return true end
    return (a:find(b, 1, true) ~= nil) or (b:find(a, 1, true) ~= nil)
end

local function FindBestPayoutMatch(list, normName, collectedNet, allowAnyReady)
    local now = time()

    -- 1. Exact item name match (prefer already-ready bars, then soonest)
    local bestIdx, bestScore = nil, math.huge
    for i, entry in ipairs(list) do
        if normName ~= "" and entry.normName == normName then
            local readyBias = ((entry.readyAt or 0) <= now) and 0 or 1000000000
            local score = readyBias + (entry.readyAt or 0)
            if score < bestScore then
                bestIdx, bestScore = i, score
            end
        end
    end
    if bestIdx then return bestIdx end

    -- 2. Partial/base name match (handles affixed names like "Mystic Heavy Armor Kit" vs "Heavy Armor Kit")
    bestIdx, bestScore = nil, math.huge
    for i, entry in ipairs(list) do
        if NamesRoughlyMatch(entry.normName, normName) then
            local readyBias = ((entry.readyAt or 0) <= now) and 0 or 1000000000
            local score = readyBias + (entry.readyAt or 0)
            if score < bestScore then
                bestIdx, bestScore = i, score
            end
        end
    end
    if bestIdx then return bestIdx end

    -- 3. Net payout amount match (with tolerance for refunded auction deposits)
    if collectedNet and collectedNet > 0 then
        bestIdx, bestScore = nil, math.huge
        for i, entry in ipairs(list) do
            local expected = entry.netPrice or (entry.price and math.floor(entry.price * (1 - FACTION_AH_CUT) + 0.5))
            if expected and expected > 0 then
                local diff = math.abs(collectedNet - expected)
                local tolerance = math.max(500, expected * 0.25)
                if diff <= tolerance then
                    local readyBias = ((entry.readyAt or 0) <= now) and 0 or 1000000000
                    local score = readyBias + diff
                    if score < bestScore then
                        bestIdx, bestScore = i, score
                    end
                end
            end
        end
        if bestIdx then return bestIdx end
    end

    -- 4. Fallback: oldest MAIL READY! bar when an auction payout was definitely looted
    if allowAnyReady then
        bestIdx, bestScore = nil, math.huge
        for i, entry in ipairs(list) do
            if (entry.readyAt or 0) <= now and (entry.readyAt or 0) < bestScore then
                bestIdx, bestScore = i, (entry.readyAt or 0)
            end
        end
        return bestIdx
    end

    return nil
end

local function ConsumeMatchingPayouts(normName, collectedMails, collectedQty, collectedNet)
    if collectedMails <= 0 then return end
    local list = GetCharPayouts()
    local changed = false

    while collectedMails > 0 do
        local bestIdx = FindBestPayoutMatch(list, normName, collectedNet, lootedThisVisit)
        if not bestIdx then break end

        local entry = list[bestIdx]
        local barSales = entry.salesCount or 1

        if collectedMails >= barSales then
            local ratio = barSales / collectedMails
            collectedMails = collectedMails - barSales
            collectedQty = math.max(0, collectedQty - math.floor(collectedQty * ratio + 0.5))
            collectedNet = math.max(0, collectedNet - math.floor(collectedNet * ratio + 0.5))
            table.remove(list, bestIdx)
        else
            entry.salesCount = barSales - collectedMails
            if collectedQty > 0 and entry.quantity then
                entry.quantity = math.max(entry.salesCount, entry.quantity - collectedQty)
            end
            if collectedNet > 0 and entry.netPrice then
                entry.netPrice = math.max(0, entry.netPrice - collectedNet)
                if entry.price then
                    local approxGross = math.floor(collectedNet / (1 - FACTION_AH_CUT) + 0.5)
                    entry.price = math.max(0, entry.price - approxGross)
                end
            end
            collectedMails = 0
        end
        changed = true
    end

    if changed then
        UpdateTimerBars()
    end
end

local function ScanMailboxForPayouts()
    if not (GetInboxNumItems and GetInboxInvoiceInfo and GetInboxHeaderInfo) then return end
    local numItems, totalItems = GetInboxNumItems()
    local currUnclaimed = {}
    local pendingNorms = {}
    local currTotalUnclaimed = 0
    local list = GetCharPayouts()
    local now = time()
    local changed = false

    for i = 1, numItems do
        local _, _, _, subject, money, _, daysLeft = GetInboxHeaderInfo(i)
        local invoiceType, itemName, _, bid, buyout, deposit, consignment, _, _, _, count = GetInboxInvoiceInfo(i)

        local subjectItem = (SOLD_MAIL_PATTERN and subject) and subject:match(SOLD_MAIL_PATTERN) or nil
        local rawName = itemName or subjectItem
        local norm = rawName and NS.NormalizeName(rawName) or ""

        -- Only count seller mails that still have uncollected gold attached
        local isUnclaimedSale = (money and money > 0) and (invoiceType == "seller" or subjectItem ~= nil)

        if isUnclaimedSale then
            currTotalUnclaimed = currTotalUnclaimed + 1
            local key = (norm ~= "") and norm or "_unknown"
            local bucket = currUnclaimed[key]
            if not bucket then
                bucket = { count = 0, totalNet = 0, totalQty = 0 }
                currUnclaimed[key] = bucket
            end
            bucket.count = bucket.count + 1
            bucket.totalNet = bucket.totalNet + money
            bucket.totalQty = bucket.totalQty + ((count and count > 0) and count or 1)

            for _, entry in ipairs(list) do
                if NamesRoughlyMatch(entry.normName, norm) and (entry.readyAt or 0) > now then
                    if bucket.count >= (entry.salesCount or 1) then
                        entry.readyAt = now
                        if (entry.salesCount or 1) == 1 then
                            entry.netPrice = money
                        end
                        changed = true
                    end
                    break
                end
            end

        elseif invoiceType == "seller_temp_invoice" then
            if norm ~= "" then
                pendingNorms[norm] = true
            end
            if daysLeft and daysLeft > 0 and daysLeft < 0.09 then
                local exactRem = math.floor(daysLeft * 86400)
                local gross = (buyout and buyout > 0) and buyout or (bid or 0)
                local net = math.max(0, gross + (deposit or 0) - (consignment or 0))
                for _, entry in ipairs(list) do
                    if NamesRoughlyMatch(entry.normName, norm) and (entry.salesCount or 1) == 1 then
                        entry.readyAt = now + exactRem
                        if net > 0 then entry.netPrice = net end
                        changed = true
                        break
                    end
                end
            end
        end
    end

    -- Compare against previous snapshot to detect collected payouts
    if mailboxSynced then
        for norm, prev in pairs(prevUnclaimedMails) do
            local curr = currUnclaimed[norm]
            local currCount = curr and curr.count or 0
            if currCount < prev.count then
                lootedThisVisit = true
                local collectedMails = prev.count - currCount
                local collectedQty = math.max(0, prev.totalQty - (curr and curr.totalQty or 0))
                local collectedNet = math.max(0, prev.totalNet - (curr and curr.totalNet or 0))
                ConsumeMatchingPayouts(norm == "_unknown" and "" or norm, collectedMails, collectedQty, collectedNet)
            end
        end
    end

    -- Reconcile stale MAIL READY! bars when inbox has no unclaimed AH payouts left
    if (not totalItems or totalItems <= numItems) and currTotalUnclaimed == 0 then
        for i = #list, 1, -1 do
            local entry = list[i]
            local readyAt = entry.readyAt or 0
            if readyAt <= now then
                local stillPending = false
                for pNorm in pairs(pendingNorms) do
                    if NamesRoughlyMatch(entry.normName, pNorm) then
                        stillPending = true
                        break
                    end
                end
                if not stillPending and (lootedThisVisit or (now - readyAt) >= 60) then
                    table.remove(list, i)
                    changed = true
                end
            end
        end
    end

    prevUnclaimedMails = currUnclaimed
    mailboxSynced = true
    if changed then
        UpdateTimerBars()
    end
end

local function OnMailLootAttempt()
    if not mailboxOpen then return end
    lootedThisVisit = true
    if not mailboxSynced then
        ScanMailboxForPayouts()
    end
end

if TakeInboxMoney then
    hooksecurefunc("TakeInboxMoney", OnMailLootAttempt)
end
if AutoLootMailItem then
    hooksecurefunc("AutoLootMailItem", OnMailLootAttempt)
end

------------------------------------------------------------------------
-- Translucent Toast UI & Animated Gavel
------------------------------------------------------------------------
local toast = CreateFrame("Frame", "LuckyGavelToastFrame", UIParent, "BackdropTemplate")
toast:SetSize(344, 78)
toast:SetFrameStrata("DIALOG")
toast:SetClampedToScreen(true)
toast:EnableMouse(true)
toast:SetMovable(true)
toast:RegisterForDrag("LeftButton")
toast:Hide()

toast:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8x8",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileSize = 16,
    edgeSize = 14,
    insets = { left = 3, right = 3, top = 3, bottom = 3 },
})

local accentBar = toast:CreateTexture(nil, "ARTWORK")
accentBar:SetPoint("TOPLEFT", toast, "TOPLEFT", 4, -4)
accentBar:SetPoint("TOPRIGHT", toast, "TOPRIGHT", -4, -4)
accentBar:SetHeight(3)

local iconBorder = CreateFrame("Frame", nil, toast, "BackdropTemplate")
iconBorder:SetSize(46, 46)
iconBorder:SetPoint("LEFT", toast, "LEFT", 14, -1)
iconBorder:SetBackdrop({
    edgeFile = "Interface\\Buttons\\WHITE8x8",
    edgeSize = 2,
})

local itemIcon = iconBorder:CreateTexture(nil, "ARTWORK")
itemIcon:SetPoint("TOPLEFT", 2, -2)
itemIcon:SetPoint("BOTTOMRIGHT", -2, 2)
itemIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
itemIcon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")

local gavelFrame = CreateFrame("Frame", nil, toast)
gavelFrame:SetSize(42, 42)
gavelFrame:SetPoint("RIGHT", toast, "RIGHT", -14, -1)

local gavelTex = gavelFrame:CreateTexture(nil, "OVERLAY")
gavelTex:SetAllPoints(gavelFrame)
if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("Auctioneer") then
    gavelTex:SetAtlas("Auctioneer", false)
else
    gavelTex:SetTexture("Interface\\Icons\\INV_Hammer_05")
    gavelTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
end

local gavelAnim = gavelTex:CreateAnimationGroup()

local windUp = gavelAnim:CreateAnimation("Rotation")
windUp:SetOrder(1)
windUp:SetDuration(0.14)
windUp:SetDegrees(30)
windUp:SetOrigin("BOTTOMRIGHT", -4, 4)
windUp:SetSmoothing("OUT")

local slamDown = gavelAnim:CreateAnimation("Rotation")
slamDown:SetOrder(2)
slamDown:SetDuration(0.08)
slamDown:SetDegrees(-46)
slamDown:SetOrigin("BOTTOMRIGHT", -4, 4)
slamDown:SetSmoothing("IN")

local bounceBack = gavelAnim:CreateAnimation("Rotation")
bounceBack:SetOrder(3)
bounceBack:SetDuration(0.14)
bounceBack:SetDegrees(16)
bounceBack:SetOrigin("BOTTOMRIGHT", -4, 4)
bounceBack:SetSmoothing("OUT")

local impactGlow = gavelFrame:CreateTexture(nil, "BACKGROUND")
impactGlow:SetSize(54, 54)
impactGlow:SetPoint("CENTER", gavelFrame, "CENTER", -2, -2)
impactGlow:SetTexture("Interface\\Cooldown\\star4")
impactGlow:SetBlendMode("ADD")
impactGlow:SetVertexColor(1, 0.85, 0.25, 0)

local glowAnim = impactGlow:CreateAnimationGroup()
local glowDelay = glowAnim:CreateAnimation("Alpha")
glowDelay:SetOrder(1)
glowDelay:SetDuration(0.20)
glowDelay:SetFromAlpha(0)
glowDelay:SetToAlpha(0)

local glowIn = glowAnim:CreateAnimation("Alpha")
glowIn:SetOrder(2)
glowIn:SetDuration(0.06)
glowIn:SetFromAlpha(0)
glowIn:SetToAlpha(0.85)

local glowOut = glowAnim:CreateAnimation("Alpha")
glowOut:SetOrder(3)
glowOut:SetDuration(0.35)
glowOut:SetFromAlpha(0.85)
glowOut:SetToAlpha(0)

local headerText = toast:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
headerText:SetPoint("TOPLEFT", iconBorder, "TOPRIGHT", 11, -1)
headerText:SetPoint("RIGHT", gavelFrame, "LEFT", -8, 0)
headerText:SetJustifyH("LEFT")
headerText:SetText("AUCTION SOLD!")

local itemText = toast:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
itemText:SetPoint("TOPLEFT", headerText, "BOTTOMLEFT", 0, -2)
itemText:SetPoint("RIGHT", gavelFrame, "LEFT", -8, 0)
itemText:SetJustifyH("LEFT")
itemText:SetWordWrap(false)

local priceText = toast:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
priceText:SetPoint("TOPLEFT", itemText, "BOTTOMLEFT", 0, -3)
priceText:SetPoint("RIGHT", gavelFrame, "LEFT", -8, 0)
priceText:SetJustifyH("LEFT")
priceText:SetWordWrap(false)

local function GetTargetToastAlpha()
    local a = (db and db.toastAlpha) or DEFAULTS.toastAlpha
    return math.max(0.25, math.min(1.0, a))
end

local fadeInAnim = toast:CreateAnimationGroup()
local fadeIn = fadeInAnim:CreateAnimation("Alpha")
fadeIn:SetFromAlpha(0)
fadeIn:SetToAlpha(DEFAULTS.toastAlpha)
fadeIn:SetDuration(0.18)
fadeInAnim:SetScript("OnFinished", function()
    toast:SetAlpha(isHovering and math.min(1.0, GetTargetToastAlpha() + 0.15) or GetTargetToastAlpha())
end)

local fadeOutAnim = toast:CreateAnimationGroup()
local fadeOut = fadeOutAnim:CreateAnimation("Alpha")
fadeOut:SetFromAlpha(DEFAULTS.toastAlpha)
fadeOut:SetToAlpha(0)
fadeOut:SetDuration(0.30)

local ShowNextSale

fadeOutAnim:SetScript("OnFinished", function()
    toast:Hide()
    toast:SetAlpha(GetTargetToastAlpha())
    isShowing = false
    currentToastEntry = nil
    ShowNextSale()
end)

local function ScheduleHide()
    if hideTimer then
        hideTimer:Cancel()
        hideTimer = nil
    end
    if isUnlocked or isHovering then return end

    hideTimer = C_Timer.NewTimer(db.duration or 5.5, function()
        hideTimer = nil
        if not isUnlocked and not isHovering and toast:IsShown() then
            fadeOut:SetFromAlpha(toast:GetAlpha())
            fadeOutAnim:Play()
        end
    end)
end

toast:SetScript("OnDragStart", function(self)
    if isUnlocked then
        self:StartMoving()
    end
end)

toast:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    local point, _, relPoint, x, y = self:GetPoint()
    db.point = point
    db.relativePoint = relPoint
    db.x = math.floor(x + 0.5)
    db.y = math.floor(y + 0.5)
end)

toast:SetScript("OnEnter", function()
    isHovering = true
    if hideTimer then
        hideTimer:Cancel()
        hideTimer = nil
    end
    fadeOutAnim:Stop()
    toast:SetAlpha(math.min(1.0, GetTargetToastAlpha() + 0.15))
end)

toast:SetScript("OnLeave", function()
    isHovering = false
    toast:SetAlpha(GetTargetToastAlpha())
    if not isUnlocked and isShowing then
        ScheduleHide()
    end
end)

toast:SetScript("OnMouseUp", function(_, button)
    if isUnlocked then return end
    if button == "LeftButton" or button == "RightButton" then
        if hideTimer then
            hideTimer:Cancel()
            hideTimer = nil
        end
        fadeInAnim:Stop()
        fadeOutAnim:Stop()
        toast:Hide()
        toast:SetAlpha(GetTargetToastAlpha())
        isShowing = false
        currentToastEntry = nil
        ShowNextSale()
    end
end)

------------------------------------------------------------------------
-- Apply Theme & Font Across Core Frames
------------------------------------------------------------------------
local function ApplyCoreAppearance()
    local th = NS.GetTheme()

    -- Toast styling
    toast:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.82)
    toast:SetBackdropBorderColor(th.toastBorder[1], th.toastBorder[2], th.toastBorder[3], 0.90)
    accentBar:SetColorTexture(th.accent[1], th.accent[2], th.accent[3], 0.88)
    headerText:SetTextColor(th.header[1], th.header[2], th.header[3])

    NS.ApplyFont(headerText, 11, "")
    NS.ApplyFont(itemText, 13, "")
    NS.ApplyFont(priceText, 11, "")

    -- Timer Anchor & Header Buttons
    timerAnchor:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.88)
    timerAnchor:SetBackdropBorderColor(th.border[1], th.border[2], th.border[3], 0.92)
    anchorTitle:SetTextColor(th.accent[1], th.accent[2], th.accent[3])

    NS.ApplyFont(anchorTitle, 11, "")
    NS.ApplyFont(anchorTotal, 11, "")

    for _, btn in ipairs({ collapseBtn, shrinkBtn, clearAllBtn, ledgerBtn }) do
        btn:SetBackdropColor(th.btnBg[1], th.btnBg[2], th.btnBg[3], 0.95)
        btn:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.75)
        btn.txt:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
        NS.ApplyFont(btn.txt, 10, "")
    end

    -- Scroll Footer
    scrollFooter:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.88)
    scrollFooter:SetBackdropBorderColor(th.border[1] * 0.7, th.border[2] * 0.7, th.border[3] * 0.7, 0.9)
    for _, btn in ipairs({ footerUpBtn, footerDownBtn }) do
        btn:SetBackdropColor(th.btnBg[1], th.btnBg[2], th.btnBg[3], 0.95)
        btn:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.7)
    end
    NS.ApplyFont(footerText, 10, "")

    -- Existing timer bars
    for _, row in ipairs(barPool) do
        ApplyRowThemeAndFont(row)
    end
end

------------------------------------------------------------------------
-- Display Queue (Combat-Aware)
------------------------------------------------------------------------
ShowNextSale = function()
    if isUnlocked or isShowing then return end
    if db and db.hideInCombat and IsInCombat() then return end

    local entry = table.remove(saleQueue, 1)
    if not entry then return end

    local th = NS.GetTheme()
    isShowing = true
    currentToastEntry = entry
    currentToastShownAt = GetTime()

    local targetAlpha = GetTargetToastAlpha()
    fadeOutAnim:Stop()
    fadeInAnim:Stop()
    fadeIn:SetFromAlpha(0)
    fadeIn:SetToAlpha(targetAlpha)
    toast:SetAlpha(0)

    headerText:SetText(entry.header or "AUCTION SOLD!")

    local displayTitle = entry.displayName or entry.name or "Unknown Item"
    if (entry.quantity or 1) > 1 then
        displayTitle = displayTitle .. string.format(" |cff%sx%d|r", th.accentHex, entry.quantity)
    end
    itemText:SetText(displayTitle)
    itemIcon:SetTexture(entry.icon or "Interface\\Icons\\INV_Misc_Coin_02")

    local qr, qg, qb = NS.GetQualityRGB(entry.quality)
    iconBorder:SetBackdropBorderColor(qr, qg, qb, 0.95)

    if entry.price and entry.price > 0 then
        local grossStr = NS.FormatMoney(entry.price)
        local suffix = (entry.isCommodity and not entry.hasExplicitQty) and " |cff9aa5b1each|r" or ""
        if db.showNetCut then
            local netStr = NS.FormatMoney(entry.price * (1 - FACTION_AH_CUT))
            priceText:SetText(string.format("%s%s  |cff%s(Net %s)|r", grossStr, suffix, th.accentHex, netStr))
        else
            priceText:SetText(grossStr .. suffix)
        end
    else
        priceText:SetText("|cff9aa5b1Payout arriving in mailbox|r")
    end

    toast:Show()
    fadeInAnim:Play()
    gavelAnim:Stop()
    gavelAnim:Play()
    glowAnim:Stop()
    glowAnim:Play()

    NS.PlayConfiguredSound(db.saleSound)

    ScheduleHide()
end

------------------------------------------------------------------------
-- Public Actions
------------------------------------------------------------------------
function NS.ApplySettings()
    if not db then return end
    db.toastScale = ClampScale(db.toastScale or DEFAULTS.toastScale)
    db.timerScale = ClampScale(db.timerScale or DEFAULTS.timerScale)
    toast:SetScale(db.toastScale)
    toast:SetAlpha(GetTargetToastAlpha())
    timerAnchor:SetScale(db.timerScale)

    ApplyCoreAppearance()
    UpdateTimerBars()

    if NS.ApplyLedgerAppearance then NS.ApplyLedgerAppearance() end
    if NS.UpdateMinimapButton then NS.UpdateMinimapButton() end
    if NS.RefreshOptionsUI then NS.RefreshOptionsUI() end
end

function NS.IsUnlocked()
    return isUnlocked
end

function NS.ToggleMoveMode()
    isUnlocked = not isUnlocked
    local th = NS.GetTheme()
    if isUnlocked then
        if hideTimer then hideTimer:Cancel(); hideTimer = nil end
        fadeInAnim:Stop()
        fadeOutAnim:Stop()
        toast:SetAlpha(GetTargetToastAlpha())
        headerText:SetText("LUCKY GAVEL — UNLOCKED")
        itemText:SetText("Drag popup & timer bar header")
        priceText:SetText("|cff" .. th.accentHex .. "Type /gavel move again to lock|r")
        itemIcon:SetTexture("Interface\\Icons\\INV_Misc_Coin_02")
        iconBorder:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.95)
        toast:Show()
        UpdateTimerBars()
        print("|cff89cff0[Lucky Gavel]|r Both frames unlocked. Drag to reposition, then type |cffffd100/gavel move|r to lock.")
    else
        toast:Hide()
        isShowing = false
        UpdateTimerBars()
        print("|cff89cff0[Lucky Gavel]|r Positions locked and saved.")
        ShowNextSale()
    end
    if NS.RefreshOptionsUI then NS.RefreshOptionsUI() end
end

function NS.ToggleCollapse()
    if not db then return end
    db.timersShrunk = false
    db.timersCollapsed = not db.timersCollapsed
    UpdateTimerBars()
    if NS.RefreshOptionsUI then NS.RefreshOptionsUI() end
end

function NS.ToggleShrink()
    if not db then return end
    db.timersShrunk = not db.timersShrunk
    UpdateTimerBars()
    if NS.RefreshOptionsUI then NS.RefreshOptionsUI() end
end

function NS.ResetLayout()
    if not db then return end
    db.point = DEFAULTS.point
    db.relativePoint = DEFAULTS.relativePoint
    db.x = DEFAULTS.x
    db.y = DEFAULTS.y
    db.toastScale = DEFAULTS.toastScale
    db.toastAlpha = DEFAULTS.toastAlpha

    db.timerPoint = DEFAULTS.timerPoint
    db.timerRelPoint = DEFAULTS.timerRelPoint
    db.timerX = DEFAULTS.timerX
    db.timerY = DEFAULTS.timerY
    db.timerScale = DEFAULTS.timerScale
    db.maxTimerRows = DEFAULTS.maxTimerRows
    db.timersCollapsed = false
    db.timersShrunk = false

    toast:ClearAllPoints()
    toast:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)
    timerAnchor:ClearAllPoints()
    timerAnchor:SetPoint(db.timerPoint, UIParent, db.timerRelPoint, db.timerX, db.timerY)

    NS.ApplySettings()
    print("|cff89cff0[Lucky Gavel]|r Positions, scale, and opacity reset to defaults.")
end

function NS.RunDemo(mode)
    mode = (mode or ""):lower()
    if mode == "scroll" or mode == "list" then
        local samples = {
            { name = "Devilsaur Gauntlets", q = 3, price = 850000, icon = "Interface\\Icons\\INV_Gauntlets_26", dur = 20 },
            { name = "Wicked Leather Belt", q = 2, price = 145000, icon = "Interface\\Icons\\INV_Belt_03", dur = 45 },
            { name = "Thorium Bar", q = 1, price = 98000, icon = "Interface\\Icons\\INV_Ingot_07", dur = 75 },
            { name = "Runecloth Bag", q = 1, price = 42000, icon = "Interface\\Icons\\INV_Misc_Bag_19", dur = 110 },
            { name = "Major Healing Potion", q = 1, price = 64000, icon = "Interface\\Icons\\INV_Potion_54", dur = 160 },
            { name = "Righteous Orb", q = 2, price = 320000, icon = "Interface\\Icons\\INV_Misc_Gem_Pearl_03", dur = 240 },
            { name = "Large Brilliant Shard", q = 3, price = 115000, icon = "Interface\\Icons\\INV_Enchant_ShardBrilliantLarge", dur = 360 },
            { name = "Black Lotus", q = 2, price = 1250000, icon = "Interface\\Icons\\INV_Misc_Herb_BlackLotus", dur = 540 },
        }
        for _, s in ipairs(samples) do
            AddPayoutTimer({
                name = s.name,
                displayName = s.name,
                icon = s.icon,
                quality = s.q,
                price = s.price,
                quantity = 1,
                isCommodity = false,
            }, s.dur)
        end
        print("|cff89cff0[Lucky Gavel]|r Added 8 staggered demo timers.")

    elseif mode == "gear" then
        local gearDemo = {
            header = "AUCTION SOLD!",
            name = "Devilsaur Gauntlets",
            displayName = "|cff0070dd[Devilsaur Gauntlets]|r",
            icon = "Interface\\Icons\\INV_Gauntlets_26",
            quality = 3,
            price = 850000,
            quantity = 1,
            hasExplicitQty = true,
            isCommodity = false,
        }
        table.insert(saleQueue, gearDemo)
        AddPayoutTimer(gearDemo, 25)
        if NS.RecordSale then NS.RecordSale(gearDemo) end
        ShowNextSale()

    elseif mode == "buy" then
        if NS.RecordPurchase then
            NS.RecordPurchase({
                name = "Devilsaur Leather",
                displayName = "|cffffffff[Devilsaur Leather]|r",
                icon = "Interface\\Icons\\INV_Misc_Pelt_03",
                quality = 1,
                quantity = 8,
                price = 480000,
                isCommodity = true,
            })
            print("|cff89cff0[Lucky Gavel]|r Logged demo purchase: Devilsaur Leather x8 (48g).")
        end

    elseif mode == "craft" then
        if NS.CreateProject and NS.RecordPurchase and NS.RecordSale then
            NS.CreateProject("Devilsaur Gauntlets", true)
            NS.RecordPurchase({
                name = "Devilsaur Leather",
                displayName = "|cffffffff[Devilsaur Leather]|r",
                icon = "Interface\\Icons\\INV_Misc_Pelt_03",
                quality = 1,
                quantity = 8,
                price = 480000,
                isCommodity = true,
                project = "Devilsaur Gauntlets",
            })
            NS.RecordPurchase({
                name = "Rugged Leather",
                displayName = "|cffffffff[Rugged Leather]|r",
                icon = "Interface\\Icons\\INV_Misc_LeatherScrap_02",
                quality = 1,
                quantity = 30,
                price = 90000,
                isCommodity = true,
                project = "Devilsaur Gauntlets",
            })
            NS.RecordSale({
                name = "Devilsaur Gauntlets",
                displayName = "|cff0070dd[Devilsaur Gauntlets]|r",
                icon = "Interface\\Icons\\INV_Gauntlets_26",
                quality = 3,
                quantity = 1,
                price = 850000,
                isCommodity = false,
                project = "Devilsaur Gauntlets",
            })
            if NS.OpenLedgerTab then NS.OpenLedgerTab("CRAFT") end
        end

    else
        local qty = 5
        local unitPrice = 24500
        local demo = {
            header = "AUCTION SOLD!",
            name = "Rugged Leather",
            displayName = "|cffffffff[Rugged Leather]|r",
            icon = "Interface\\Icons\\INV_Misc_LeatherScrap_02",
            quality = 1,
            unitPrice = unitPrice,
            price = unitPrice * qty,
            quantity = qty,
            hasExplicitQty = true,
            isCommodity = true,
        }
        table.insert(saleQueue, demo)
        AddPayoutTimer(demo, 25)
        if NS.RecordSale then NS.RecordSale(demo) end
        ShowNextSale()
    end
end

------------------------------------------------------------------------
-- Sale & Purchase Capture
------------------------------------------------------------------------
local function EnqueueSale(rawText, auctionID, source)
    local parsedName, parsedQty = NS.ParseNameAndQuantity(rawText)
    local norm = parsedName:lower()
    local now = GetTime()

    if source == "CHAT" and lastEventName == norm and (now - lastEventTime) < 1.5 then
        return
    end
    if source == "EVENT" then
        lastEventName = norm
        lastEventTime = now
    end

    local cached, matchedByID = LookupSaleData(parsedName, auctionID)
    local cleanName = (cached and cached.name) or (parsedName ~= "" and parsedName) or "Auction Item"
    local displayName = (cached and (cached.link or cached.name)) or cleanName
    local icon = cached and cached.icon
    local quality = cached and cached.quality
    local itemID = cached and cached.itemID
    local isCommodity = cached and cached.isCommodity or nil

    if (not icon or isCommodity == nil) and cleanName ~= "" then
        local n, link, q, tex, stackable = LookupItemMetadata(cleanName)
        cleanName = n or cleanName
        displayName = link or displayName
        quality = quality or q
        icon = icon or tex
        if isCommodity == nil and stackable ~= nil then
            isCommodity = stackable
        end
    end

    local qty = parsedQty
    local hasExplicitQty = parsedQty ~= nil
    if not qty then
        if matchedByID and cached and cached.quantity and not isCommodity then
            qty = cached.quantity
            hasExplicitQty = true
        else
            qty = 1
        end
    end

    local unitPrice = nil
    local totalPrice = nil
    if cached and cached.price and cached.price > 0 then
        if isCommodity then
            unitPrice = cached.price
            totalPrice = cached.price * qty
        else
            totalPrice = cached.price
        end
    end

    local saleData = {
        header = "AUCTION SOLD!",
        itemID = itemID,
        name = cleanName,
        displayName = displayName,
        icon = icon,
        quality = quality,
        price = totalPrice,
        unitPrice = unitPrice,
        quantity = qty,
        hasExplicitQty = hasExplicitQty,
        isCommodity = isCommodity and true or false,
    }

    table.insert(saleQueue, saleData)
    AddPayoutTimer(saleData)

    if NS.RecordSale then
        NS.RecordSale(saleData)
    end

    ShowNextSale()
end

local function CommitCommodityPurchase(eventItemID, eventQty)
    if not pendingCommodity then return end
    local now = GetTime()
    if (now - lastCommodityLogAt) < 0.25 then return end

    local itemID = eventItemID or pendingCommodity.itemID
    local qty = eventQty or pendingCommodity.quantity or 1
    local totalPrice = pendingCommodity.totalPrice
    if (not totalPrice or totalPrice <= 0) and pendingCommodity.unitPrice and pendingCommodity.unitPrice > 0 then
        totalPrice = pendingCommodity.unitPrice * qty
    end

    pendingCommodity = nil
    if not itemID or not totalPrice or totalPrice <= 0 then return end

    lastCommodityLogAt = now
    local name, link, quality, icon = LookupItemMetadata(itemID)
    if NS.RecordPurchase then
        NS.RecordPurchase({
            itemID = itemID,
            name = name or ("Item #" .. tostring(itemID)),
            displayName = link or name or ("Item #" .. tostring(itemID)),
            icon = icon,
            quality = quality or 1,
            quantity = qty,
            price = totalPrice,
            isCommodity = true,
        })
    end
end

local function CommitItemPurchase(auctionID, fallbackItemID)
    local info = auctionID and pendingItemBids[auctionID]
    local matchedKey = auctionID

    if not info and fallbackItemID then
        local now = GetTime()
        for aid, bidInfo in pairs(pendingItemBids) do
            if bidInfo.itemID == fallbackItemID and (now - (bidInfo.ts or 0)) <= 10 then
                info = bidInfo
                matchedKey = aid
                break
            end
        end
    end

    if not info then return end
    pendingItemBids[matchedKey] = nil

    if NS.RecordPurchase then
        NS.RecordPurchase({
            itemID = info.itemID,
            name = info.name or "Auction Item",
            displayName = info.displayName or info.name or "Auction Item",
            icon = info.icon,
            quality = info.quality or 1,
            quantity = info.quantity or 1,
            price = info.price,
            isCommodity = false,
        })
    end
end

------------------------------------------------------------------------
-- Event & Hook Wiring
------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_ENTERING_WORLD")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:RegisterEvent("PLAYER_REGEN_ENABLED")
events:RegisterEvent("AUCTION_HOUSE_SHOW")
events:RegisterEvent("OWNED_AUCTIONS_UPDATED")
events:RegisterEvent("AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION")
events:RegisterEvent("CHAT_MSG_SYSTEM")
events:RegisterEvent("MAIL_SHOW")
events:RegisterEvent("MAIL_INBOX_UPDATE")
events:RegisterEvent("MAIL_CLOSED")
events:RegisterEvent("COMMODITY_PRICE_UPDATED")
events:RegisterEvent("COMMODITY_PURCHASED")
events:RegisterEvent("COMMODITY_PURCHASE_SUCCEEDED")
events:RegisterEvent("COMMODITY_PURCHASE_FAILED")
events:RegisterEvent("AUCTION_HOUSE_PURCHASE_COMPLETED")
events:RegisterEvent("ITEM_PURCHASED")

local function InstallHooks()
    if not C_AuctionHouse then return end

    if C_AuctionHouse.PostItem then
        hooksecurefunc(C_AuctionHouse, "PostItem", function(itemLocation, _, quantity, bid, buyout)
            if not (itemLocation and itemLocation.IsValid and itemLocation:IsValid()) then return end
            local name = C_Item and C_Item.GetItemName(itemLocation)
            local link = C_Item and C_Item.GetItemLink(itemLocation)
            local icon = C_Item and C_Item.GetItemIcon(itemLocation)
            local quality = C_Item and C_Item.GetItemQuality(itemLocation)
            local itemID = C_Item and C_Item.GetItemID(itemLocation)
            local price = (buyout and buyout > 0) and buyout or bid
            if name and price and price > 0 then
                StoreByName(name, {
                    itemID = itemID,
                    name = name,
                    link = link,
                    icon = icon,
                    quality = quality,
                    price = price,
                    quantity = quantity or 1,
                    isCommodity = false,
                    updatedAt = time(),
                })
            end
        end)
    end

    if C_AuctionHouse.PostCommodity then
        hooksecurefunc(C_AuctionHouse, "PostCommodity", function(itemLocation, _, quantity, unitPrice)
            if not (itemLocation and itemLocation.IsValid and itemLocation:IsValid()) then return end
            local name = C_Item and C_Item.GetItemName(itemLocation)
            local link = C_Item and C_Item.GetItemLink(itemLocation)
            local icon = C_Item and C_Item.GetItemIcon(itemLocation)
            local quality = C_Item and C_Item.GetItemQuality(itemLocation)
            local itemID = C_Item and C_Item.GetItemID(itemLocation)
            if name and unitPrice and unitPrice > 0 then
                StoreByName(name, {
                    itemID = itemID,
                    name = name,
                    link = link,
                    icon = icon,
                    quality = quality,
                    price = unitPrice,
                    quantity = quantity or 1,
                    isCommodity = true,
                    updatedAt = time(),
                })
            end
        end)
    end

    if C_AuctionHouse.StartCommoditiesPurchase then
        hooksecurefunc(C_AuctionHouse, "StartCommoditiesPurchase", function(itemID, quantity)
            pendingCommodity = {
                itemID = itemID,
                quantity = quantity or 1,
                unitPrice = nil,
                totalPrice = nil,
                ts = GetTime(),
            }
        end)
    end

    if C_AuctionHouse.ConfirmCommoditiesPurchase then
        hooksecurefunc(C_AuctionHouse, "ConfirmCommoditiesPurchase", function(itemID, quantity)
            pendingCommodity = pendingCommodity or {}
            pendingCommodity.itemID = itemID or pendingCommodity.itemID
            pendingCommodity.quantity = quantity or pendingCommodity.quantity or 1
            pendingCommodity.ts = GetTime()
        end)
    end

    if C_AuctionHouse.CancelCommoditiesPurchase then
        hooksecurefunc(C_AuctionHouse, "CancelCommoditiesPurchase", function()
            pendingCommodity = nil
        end)
    end

    if C_AuctionHouse.PlaceBid then
        hooksecurefunc(C_AuctionHouse, "PlaceBid", function(auctionID, bidAmount)
            if not auctionID or not bidAmount or bidAmount <= 0 then return end

            local itemID, name, displayName, icon, quality, qty = nil, nil, nil, nil, 1, 1
            if C_AuctionHouse.GetAuctionInfoByID then
                local ok, info = pcall(C_AuctionHouse.GetAuctionInfoByID, auctionID)
                if ok and info then
                    qty = info.quantity or 1
                    displayName = info.itemLink
                    itemID = info.itemKey and info.itemKey.itemID
                    if info.itemKey and C_AuctionHouse.GetItemKeyInfo then
                        local ki = C_AuctionHouse.GetItemKeyInfo(info.itemKey)
                        if ki then
                            name = ki.itemName
                            icon = ki.iconFileID
                            quality = ki.quality or quality
                        end
                    end
                end
            end

            if not itemID and AuctionHouseFrame and AuctionHouseFrame.ItemBuyFrame and AuctionHouseFrame.ItemBuyFrame.itemKey then
                itemID = AuctionHouseFrame.ItemBuyFrame.itemKey.itemID
            end

            if (not name or not icon) and (displayName or itemID) then
                local n, link, q, tex = LookupItemMetadata(displayName or itemID)
                name = name or n
                displayName = displayName or link or name
                icon = icon or tex
                quality = quality or q or 1
            end

            pendingItemBids[auctionID] = {
                auctionID = auctionID,
                itemID = itemID,
                name = name or (itemID and ("Item #" .. itemID)) or "Auction Item",
                displayName = displayName or name or "Auction Item",
                icon = icon,
                quality = quality,
                quantity = qty,
                price = bidAmount,
                ts = GetTime(),
            }
        end)
    end
end

events:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        local name = ...
        if name ~= ADDON_NAME then return end

        LuckyGavelDB = LuckyGavelDB or {}
        for k, v in pairs(DEFAULTS) do
            if LuckyGavelDB[k] == nil then
                LuckyGavelDB[k] = (type(v) == "table") and {} or v
            end
        end
        db = LuckyGavelDB

        toast:ClearAllPoints()
        toast:SetPoint(db.point, UIParent, db.relativePoint, db.x, db.y)

        timerAnchor:ClearAllPoints()
        timerAnchor:SetPoint(db.timerPoint, UIParent, db.timerRelPoint, db.timerX, db.timerY)

        InstallHooks()
        if NS.InitLedger then NS.InitLedger() end
        if NS.InitOptions then NS.InitOptions() end
        NS.ApplySettings()

    elseif event == "PLAYER_ENTERING_WORLD" then
        UpdateTimerBars()

    elseif event == "PLAYER_REGEN_DISABLED" then
        if db and db.hideInCombat and isShowing and not isUnlocked then
            if hideTimer then
                hideTimer:Cancel()
                hideTimer = nil
            end
            fadeInAnim:Stop()
            fadeOutAnim:Stop()
            toast:Hide()
            isShowing = false
            if currentToastEntry and (GetTime() - currentToastShownAt) < 2.2 then
                table.insert(saleQueue, 1, currentToastEntry)
            end
            currentToastEntry = nil
        end

    elseif event == "PLAYER_REGEN_ENABLED" then
        if #saleQueue > 0 and not isUnlocked then
            C_Timer.After(0.8, function()
                if not IsInCombat() then
                    ShowNextSale()
                end
            end)
        end

    elseif event == "AUCTION_HOUSE_SHOW" then
        if C_AuctionHouse and C_AuctionHouse.QueryOwnedAuctions then
            C_Timer.After(0.4, function()
                pcall(C_AuctionHouse.QueryOwnedAuctions, {})
            end)
        end

    elseif event == "OWNED_AUCTIONS_UPDATED" then
        RefreshOwnedAuctionsCache()

    elseif event == "AUCTION_HOUSE_SHOW_FORMATTED_NOTIFICATION" then
        local notification, text, auctionID = ...
        if Enum and Enum.AuctionHouseNotification then
            if notification == Enum.AuctionHouseNotification.AuctionSold then
                EnqueueSale(text, auctionID, "EVENT")
            elseif notification == Enum.AuctionHouseNotification.AuctionWon and auctionID then
                CommitItemPurchase(auctionID, nil)
            end
        end

    elseif event == "CHAT_MSG_SYSTEM" then
        local msg = ...
        if SOLD_PATTERN and msg then
            local itemName = msg:match(SOLD_PATTERN)
            if itemName then
                EnqueueSale(itemName, nil, "CHAT")
            end
        end

    elseif event == "COMMODITY_PRICE_UPDATED" then
        local unitPrice, totalPrice = ...
        if pendingCommodity then
            pendingCommodity.unitPrice = unitPrice
            pendingCommodity.totalPrice = totalPrice
        end

    elseif event == "COMMODITY_PURCHASED" then
        local itemID, qty = ...
        if pendingCommodity then
            pendingCommodity.itemID = itemID or pendingCommodity.itemID
            pendingCommodity.quantity = qty or pendingCommodity.quantity
        end

    elseif event == "COMMODITY_PURCHASE_SUCCEEDED" then
        CommitCommodityPurchase(nil, nil)

    elseif event == "COMMODITY_PURCHASE_FAILED" then
        pendingCommodity = nil

    elseif event == "AUCTION_HOUSE_PURCHASE_COMPLETED" then
        local auctionID = ...
        CommitItemPurchase(auctionID, nil)

    elseif event == "ITEM_PURCHASED" then
        local itemID = ...
        CommitItemPurchase(nil, itemID)

    elseif event == "MAIL_SHOW" then
        mailboxOpen = true
        mailboxSynced = false
        lootedThisVisit = false
        prevUnclaimedMails = {}

    elseif event == "MAIL_INBOX_UPDATE" then
        if mailboxOpen then
            ScanMailboxForPayouts()
        end

    elseif event == "MAIL_CLOSED" then
        mailboxOpen = false
        mailboxSynced = false
        lootedThisVisit = false
        prevUnclaimedMails = {}
    end
end)

------------------------------------------------------------------------
-- Slash Commands (/gavel)
------------------------------------------------------------------------
SLASH_LUCKYGAVEL1 = "/gavel"
SLASH_LUCKYGAVEL2 = "/luckygavel"

SlashCmdList["LUCKYGAVEL"] = function(msg)
    local cmd, arg = (msg or ""):match("^%s*(%S*)%s*(.*)$")
    cmd = (cmd or ""):lower()
    local argLower = (arg or ""):lower()

    if cmd == "options" or cmd == "config" or cmd == "settings" then
        if NS.OpenOptions then NS.OpenOptions() end

    elseif cmd == "log" or cmd == "ledger" or cmd == "profit" then
        if NS.ToggleLedger then NS.ToggleLedger() end

    elseif cmd == "theme" then
        local key = ResolveOptionKey(THEME_OPTIONS, arg)
        if key then
            db.theme = key
            NS.ApplySettings()
            print("|cff89cff0[Lucky Gavel]|r Theme set to |cffffd100" .. NS.GetThemeLabel(key) .. "|r.")
        else
            local names = {}
            for _, t in ipairs(THEME_OPTIONS) do table.insert(names, t.label) end
            print("|cff89cff0[Lucky Gavel]|r Themes: " .. table.concat(names, ", "))
        end

    elseif cmd == "font" then
        local key = ResolveOptionKey(FONT_OPTIONS, arg)
        if key then
            db.font = key
            NS.ApplySettings()
            print("|cff89cff0[Lucky Gavel]|r Font set to |cffffd100" .. NS.GetFontLabel(key) .. "|r.")
        else
            local names = {}
            for _, f in ipairs(FONT_OPTIONS) do table.insert(names, f.label) end
            print("|cff89cff0[Lucky Gavel]|r Fonts: " .. table.concat(names, ", "))
        end

    elseif cmd == "shrink" or cmd == "mini" then
        NS.ToggleShrink()
        print("|cff89cff0[Lucky Gavel]|r Mini summary mode: " .. (db.timersShrunk and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "collapse" or cmd == "fold" then
        NS.ToggleCollapse()
        print("|cff89cff0[Lucky Gavel]|r Payout timer bars: " .. (db.timersCollapsed and "|cffffd100COLLAPSED|r" or "|cff00ff00EXPANDED|r"))

    elseif cmd == "empty" or cmd == "autohide" then
        db.hideWhenEmpty = not db.hideWhenEmpty
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Hide timer list when no auctions: " .. (db.hideWhenEmpty and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "minimap" or cmd == "map" then
        db.minimapShow = not db.minimapShow
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Minimap icon: " .. (db.minimapShow and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "scale" then
        local target, rawVal = argLower:match("^(%S+)%s+(%S+)$")
        if target and (target == "toast" or target == "popup" or target == "timers" or target == "bars") then
            local num = tonumber(rawVal)
            if num then
                local clamped = ClampScale(num)
                if target == "toast" or target == "popup" then
                    db.toastScale = clamped
                    NS.ApplySettings()
                    print(string.format("|cff89cff0[Lucky Gavel]|r Toast popup scale set to |cffffd100%d%%|r.", math.floor(clamped * 100 + 0.5)))
                else
                    db.timerScale = clamped
                    NS.ApplySettings()
                    print(string.format("|cff89cff0[Lucky Gavel]|r Timer list scale set to |cffffd100%d%%|r.", math.floor(clamped * 100 + 0.5)))
                end
                return
            end
        end

        local num = tonumber(argLower)
        if num then
            local clamped = ClampScale(num)
            db.toastScale = clamped
            db.timerScale = clamped
            NS.ApplySettings()
            print(string.format("|cff89cff0[Lucky Gavel]|r Popup & timer list scale set to |cffffd100%d%%|r.", math.floor(clamped * 100 + 0.5)))
        else
            print(string.format("|cff89cff0[Lucky Gavel]|r Current scale — Popup: |cffffd100%d%%|r | Timers: |cffffd100%d%%|r",
                math.floor((db.toastScale or 1) * 100 + 0.5),
                math.floor((db.timerScale or 1) * 100 + 0.5)))
        end

    elseif cmd == "rows" or cmd == "size" or cmd == "limit" then
        local count = tonumber(argLower)
        if count and count >= MIN_TIMER_ROWS and count <= MAX_TIMER_ROWS then
            db.maxTimerRows = math.floor(count)
            timerScrollOffset = 0
            NS.ApplySettings()
            print(string.format("|cff89cff0[Lucky Gavel]|r Payout timer list set to show |cffffd100%d row%s|r.", db.maxTimerRows, db.maxTimerRows == 1 and "" or "s"))
        else
            print(string.format("|cff89cff0[Lucky Gavel]|r Showing |cffffd100%d rows|r before scrolling. Usage: /gavel rows 5 (%d-%d)", GetMaxTimerRows(), MIN_TIMER_ROWS, MAX_TIMER_ROWS))
        end

    elseif cmd == "craft" then
        local trimmed = (arg or ""):gsub("^%s+", ""):gsub("%s+$", "")
        if trimmed == "" then
            print("|cff89cff0[Lucky Gavel]|r Usage: |cffffd100/gavel craft Devilsaur Gauntlets|r")
        elseif NS.CreateProject then
            NS.CreateProject(trimmed)
        end

    elseif cmd == "alpha" or cmd == "opacity" then
        local val = tonumber(argLower)
        if val and val > 1 and val <= 100 then
            val = val / 100
        end
        if val and val >= 0.25 and val <= 1.0 then
            db.toastAlpha = math.floor(val * 100 + 0.5) / 100
            NS.ApplySettings()
            print(string.format("|cff89cff0[Lucky Gavel]|r Toast opacity set to |cffffd100%d%%|r.", math.floor(db.toastAlpha * 100 + 0.5)))
        else
            print(string.format("|cff89cff0[Lucky Gavel]|r Current toast opacity: |cffffd100%d%%|r. Usage: /gavel alpha 0.75", math.floor(GetTargetToastAlpha() * 100 + 0.5)))
        end

    elseif cmd == "combat" then
        db.hideInCombat = not db.hideInCombat
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Hide popups during combat: " .. (db.hideInCombat and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "test" then
        NS.RunDemo(argLower)

    elseif cmd == "move" or cmd == "lock" or cmd == "unlock" then
        NS.ToggleMoveMode()

    elseif cmd == "reset" then
        NS.ResetLayout()

    elseif cmd == "stack" then
        local secs = tonumber(argLower)
        if secs and secs >= 0 and secs <= 1800 then
            db.stackWindow = math.floor(secs)
            NS.ApplySettings()
            print(db.stackWindow == 0
                and "|cff89cff0[Lucky Gavel]|r Commodity bar stacking |cffff5555DISABLED|r."
                or string.format("|cff89cff0[Lucky Gavel]|r Commodity stacking window set to |cffffd100%d sec|r.", db.stackWindow))
        else
            print(string.format("|cff89cff0[Lucky Gavel]|r Current stacking window: |cffffd100%d sec|r.", db.stackWindow or 120))
        end

    elseif cmd == "timers" then
        db.showTimers = not db.showTimers
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Payout timer bars: " .. (db.showTimers and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    elseif cmd == "grow" then
        db.timerGrow = (db.timerGrow == "DOWN") and "UP" or "DOWN"
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Timer bar growth direction: |cffffd100" .. db.timerGrow .. "|r")

    elseif cmd == "delay" then
        local mins = tonumber(argLower)
        if mins and mins >= 1 and mins <= 180 then
            db.payoutDelay = math.floor(mins * 60)
            NS.ApplySettings()
            print(string.format("|cff89cff0[Lucky Gavel]|r Default payout timer set to |cffffd100%d min|r.", mins))
        else
            print(string.format("|cff89cff0[Lucky Gavel]|r Current payout delay: |cffffd100%d min|r.", math.floor((db.payoutDelay or 3600) / 60)))
        end

    elseif cmd == "clear" then
        db.payouts[NS.GetCharKey()] = {}
        timerScrollOffset = 0
        UpdateTimerBars()
        print("|cff89cff0[Lucky Gavel]|r Cleared all payout timer bars on this character.")

    elseif cmd == "sound" then
        local sub, val = (arg or ""):match("^(%S+)%s*(.*)$")
        sub = (sub or ""):lower()

        if sub == "" then
            db.sound = not db.sound
            db.readySound = db.sound
            NS.ApplySettings()
            print("|cff89cff0[Lucky Gavel]|r Sounds: " .. (db.sound and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

        elseif sub == "list" then
            local names = {}
            for _, opt in ipairs(SOUND_OPTIONS) do table.insert(names, opt.label) end
            print("|cff89cff0[Lucky Gavel]|r Built-in sounds: " .. table.concat(names, ", "))

        elseif sub == "sale" or sub == "ready" then
            local resolved = ResolveSoundInput(val)
            if resolved then
                if sub == "sale" then
                    db.saleSound = resolved
                    print("|cff89cff0[Lucky Gavel]|r Sale sound set to |cffffd100" .. NS.GetSoundLabel(resolved) .. "|r.")
                else
                    db.readySoundKey = resolved
                    print("|cff89cff0[Lucky Gavel]|r Mail Ready sound set to |cffffd100" .. NS.GetSoundLabel(resolved) .. "|r.")
                end
                NS.ApplySettings()
                NS.PlayConfiguredSound(resolved, true)
            else
                print("|cff89cff0[Lucky Gavel]|r Unknown sound. Type |cffffd100/gavel sound list|r or pick inside |cffffd100/gavel options|r.")
            end

        elseif sub == "channel" then
            local want = (val or ""):lower()
            for _, ch in ipairs(SOUND_CHANNELS) do
                if ch:lower() == want then
                    db.soundChannel = ch
                    NS.ApplySettings()
                    print("|cff89cff0[Lucky Gavel]|r Sound channel set to |cffffd100" .. ch .. "|r.")
                    return
                end
            end
            print("|cff89cff0[Lucky Gavel]|r Channels: Master, SFX, Dialog, Ambience.")
        end

    elseif cmd == "cut" then
        db.showNetCut = not db.showNetCut
        NS.ApplySettings()
        print("|cff89cff0[Lucky Gavel]|r Show net payout after 5% AH cut: " .. (db.showNetCut and "|cff00ff00ON|r" or "|cffff5555OFF|r"))

    else
        print("|cff89cff0[Lucky Gavel]|r Commands:")
        print("  |cffffd100/gavel options|r — Open Lucky Gavel Options (themes, fonts, sounds, scale)")
        print("  |cffffd100/gavel log|r — Open Sales, Purchases & Craft Profit ledger")
        print("  |cffffd100/gavel theme <name>|r | |cffffd100/gavel font <name>|r — Switch theme or font")
        print("  |cffffd100/gavel shrink|r | |cffffd100collapse|r | |cffffd100empty|r — Mini mode, fold, or hide-when-empty")
        print("  |cffffd100/gavel scale 1.0|r | |cffffd100rows 5|r | |cffffd100alpha 0.78|r — Sizing & opacity")
        print("  |cffffd100/gavel minimap|r | |cffffd100move|r | |cffffd100reset|r — Minimap icon & layout")
    end
end