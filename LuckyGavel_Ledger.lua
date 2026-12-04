local ADDON_NAME, NS = ...

local MAX_LEDGER_ENTRIES = 600
local VISIBLE_ROWS = 10
local ROW_HEIGHT = 26

local activeTab = "SALES"
local scrollOffset = 0
local nextLedgerID = 1

local frame, topAccent, titleText, summaryBox, listFrame, headerBg
local summarySalesVal, summarySpentVal, summaryNetVal
local tabButtons = {}
local rangeButtons = {}
local scopeBtn, scopeBtnText
local headerLabels = {}
local rows = {}
local emptyHint
local scrollStatus, scrollUpBtn, scrollDownBtn
local craftBar, craftInput, addCraftBtn
local tagMenu
local tagMenuButtons = {}

------------------------------------------------------------------------
-- Data & Auto-Rule Helpers
------------------------------------------------------------------------
local function FindAutoProject(kind, normName)
    local db = NS.GetDB()
    if not db or not normName or normName == "" then return nil end

    for projName, proj in pairs(db.projects) do
        if kind == "PURCHASE" and proj.mats and proj.mats[normName] then
            return projName
        elseif kind == "SALE" and proj.crafted and proj.crafted[normName] then
            return projName
        end
    end
    return nil
end

local function ItemHasAnyAutoRule(kind, normName)
    return FindAutoProject(kind, normName) ~= nil
end

local function TrimLedger(db)
    while #db.ledger > MAX_LEDGER_ENTRIES do
        table.remove(db.ledger, 1)
    end
end

function NS.CreateProject(name, silent)
    local db = NS.GetDB()
    if not db then return end
    local clean = (name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if clean == "" then return end

    if not db.projects[clean] then
        db.projects[clean] = {
            createdAt = time(),
            mats = {},
            crafted = {},
        }
        if not silent then
            print("|cff89cff0[Lucky Gavel]|r Created Craft Project: |cffffd100" .. clean .. "|r")
        end
    end

    if NS.RefreshLedger then NS.RefreshLedger() end
end

local function DeleteProject(projName)
    local db = NS.GetDB()
    if not db or not db.projects[projName] then return end
    db.projects[projName] = nil
    for _, entry in ipairs(db.ledger) do
        if entry.project == projName then
            entry.project = nil
        end
    end
    if NS.RefreshLedger then NS.RefreshLedger() end
end

local function AssignEntryToProject(entry, projName)
    local db = NS.GetDB()
    if not db or not entry then return end

    if not projName then
        entry.project = nil
        if NS.RefreshLedger then NS.RefreshLedger() end
        return
    end

    if not db.projects[projName] then
        NS.CreateProject(projName, true)
    end

    local proj = db.projects[projName]
    entry.project = projName

    local norm = entry.normName or NS.NormalizeName(entry.name)
    if norm ~= "" and not ItemHasAnyAutoRule(entry.kind, norm) then
        if entry.kind == "PURCHASE" then
            proj.mats = proj.mats or {}
            proj.mats[norm] = true
        else
            proj.crafted = proj.crafted or {}
            proj.crafted[norm] = true
        end
    end

    if NS.RefreshLedger then NS.RefreshLedger() end
end

local function RecordLedgerEntry(kind, data)
    local db = NS.GetDB()
    if not db or not data then return end

    local cleanName = (data.name and data.name ~= "" and data.name)
        or NS.ParseNameAndQuantity(data.displayName)
        or "Auction Item"
    local normName = NS.NormalizeName(cleanName)
    local qty = (data.quantity and data.quantity > 0) and data.quantity or 1
    local gross = (data.price and data.price > 0) and math.floor(data.price + 0.5) or 0
    local net = (kind == "SALE" and gross > 0)
        and math.floor(gross * (1 - NS.FACTION_AH_CUT) + 0.5)
        or gross

    local project = data.project or FindAutoProject(kind, normName)
    if project and db.projects[project] then
        local proj = db.projects[project]
        if kind == "PURCHASE" then
            proj.mats = proj.mats or {}
            proj.mats[normName] = true
        else
            proj.crafted = proj.crafted or {}
            proj.crafted[normName] = true
        end
    end

    nextLedgerID = nextLedgerID + 1
    table.insert(db.ledger, {
        id = time() .. "_" .. nextLedgerID,
        kind = kind,
        ts = time(),
        char = NS.GetCharKey(),
        itemID = data.itemID,
        name = cleanName,
        normName = normName,
        displayName = data.displayName or cleanName,
        icon = data.icon,
        quality = data.quality or 1,
        quantity = qty,
        gross = gross,
        net = net,
        project = project,
    })

    TrimLedger(db)
    if frame and frame:IsShown() and NS.RefreshLedger then
        NS.RefreshLedger()
    end
end

function NS.RecordSale(data)
    RecordLedgerEntry("SALE", data)
end

function NS.RecordPurchase(data)
    RecordLedgerEntry("PURCHASE", data)
end

local function DeleteLedgerEntryByID(entryID)
    local db = NS.GetDB()
    if not db then return end
    for i = #db.ledger, 1, -1 do
        if db.ledger[i].id == entryID then
            table.remove(db.ledger, i)
            break
        end
    end
    if NS.RefreshLedger then NS.RefreshLedger() end
end

local function PassesFilters(entry)
    local db = NS.GetDB()
    if not db then return false end

    if not db.ledgerAllChars and entry.char ~= NS.GetCharKey() then
        return false
    end

    local range = db.ledgerRange or "ALL"
    if range == "TODAY" then
        local t = date("*t")
        local startOfDay = time({ year = t.year, month = t.month, day = t.day, hour = 0, min = 0, sec = 0 })
        if (entry.ts or 0) < startOfDay then return false end
    elseif range == "WEEK" then
        if (entry.ts or 0) < (time() - 7 * 86400) then return false end
    end

    return true
end

------------------------------------------------------------------------
-- Tag Picker Popup
------------------------------------------------------------------------
local function ShowTagMenu(anchorBtn, entry)
    local db = NS.GetDB()
    if not db or not tagMenu then return end
    local th = NS.GetTheme()

    local projectNames = {}
    for projName in pairs(db.projects) do
        table.insert(projectNames, projName)
    end
    table.sort(projectNames)

    local options = {}
    for _, projName in ipairs(projectNames) do
        table.insert(options, {
            label = (entry.project == projName and "|cff38eb7a* |r" or "") .. projName,
            onClick = function()
                AssignEntryToProject(entry, projName)
                tagMenu:Hide()
            end,
        })
    end

    table.insert(options, {
        label = "|cff" .. th.accentHex .. "+ New Craft Project...|r",
        onClick = function()
            tagMenu:Hide()
            activeTab = "CRAFT"
            scrollOffset = 0
            NS.RefreshLedger()
            if craftInput then
                craftInput:SetText(entry.kind == "SALE" and (entry.name or "") or "")
                craftInput:SetFocus()
            end
        end,
    })

    if entry.project then
        table.insert(options, {
            label = "|cffff6b6bClear Tag|r",
            onClick = function()
                AssignEntryToProject(entry, nil)
                tagMenu:Hide()
            end,
        })
    end

    local btnH = 20
    tagMenu:SetSize(186, #options * btnH + 10)
    tagMenu:ClearAllPoints()
    tagMenu:SetPoint("TOPRIGHT", anchorBtn, "BOTTOMRIGHT", 0, -2)

    for i, opt in ipairs(options) do
        local b = tagMenuButtons[i]
        if not b then
            b = CreateFrame("Button", nil, tagMenu)
            b:SetSize(176, btnH)
            local hl = b:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints()
            b.hl = hl

            local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            txt:SetPoint("LEFT", 6, 0)
            txt:SetPoint("RIGHT", -6, 0)
            txt:SetJustifyH("LEFT")
            txt:SetWordWrap(false)
            b.txt = txt
            tagMenuButtons[i] = b
        end
        b.hl:SetColorTexture(th.border[1], th.border[2], th.border[3], 0.35)
        NS.ApplyFont(b.txt, 11, "")
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", tagMenu, "TOPLEFT", 5, -5 - (i - 1) * btnH)
        b.txt:SetText(opt.label)
        b:SetScript("OnClick", opt.onClick)
        b:Show()
    end

    for i = #options + 1, #tagMenuButtons do
        tagMenuButtons[i]:Hide()
    end

    tagMenu:Show()
end

------------------------------------------------------------------------
-- Styling Helper
------------------------------------------------------------------------
local function StylePillButton(btn, isActive)
    local th = NS.GetTheme()
    if isActive then
        btn:SetBackdropColor(th.btnBg[1] * 1.45, th.btnBg[2] * 1.45, th.btnBg[3] * 1.45, 0.95)
        btn:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.95)
        btn.txt:SetTextColor(1, 1, 1)
    else
        btn:SetBackdropColor(th.bgAlt[1], th.bgAlt[2], th.bgAlt[3], 0.9)
        btn:SetBackdropBorderColor(th.border[1] * 0.55, th.border[2] * 0.55, th.border[3] * 0.55, 0.9)
        btn.txt:SetTextColor(0.75, 0.80, 0.88)
    end
    NS.ApplyFont(btn.txt, 11, "")
end

function NS.ApplyLedgerAppearance()
    if not frame then return end
    local th = NS.GetTheme()

    frame:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.94)
    frame:SetBackdropBorderColor(th.border[1], th.border[2], th.border[3], 0.95)
    topAccent:SetColorTexture(th.accent[1], th.accent[2], th.accent[3], 0.9)
    titleText:SetTextColor(th.accent[1], th.accent[2], th.accent[3])
    NS.ApplyFont(titleText, 13, "")

    summaryBox:SetBackdropColor(th.bgAlt[1], th.bgAlt[2], th.bgAlt[3], 0.92)
    summaryBox:SetBackdropBorderColor(th.border[1] * 0.55, th.border[2] * 0.55, th.border[3] * 0.55, 0.9)
    NS.ApplyFont(summarySalesVal, 12, "")
    NS.ApplyFont(summarySpentVal, 12, "")
    NS.ApplyFont(summaryNetVal, 12, "")

    craftBar:SetBackdropColor(th.bgAlt[1], th.bgAlt[2], th.bgAlt[3], 0.92)
    craftBar:SetBackdropBorderColor(th.border[1] * 0.55, th.border[2] * 0.55, th.border[3] * 0.55, 0.9)
    addCraftBtn:SetBackdropColor(th.btnBg[1], th.btnBg[2], th.btnBg[3], 0.95)
    addCraftBtn:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.9)
    NS.ApplyFont(craftInput, 11, "")

    listFrame:SetBackdropColor(th.bg[1] * 0.85, th.bg[2] * 0.85, th.bg[3] * 0.85, 0.90)
    listFrame:SetBackdropBorderColor(th.border[1] * 0.5, th.border[2] * 0.5, th.border[3] * 0.5, 0.9)
    headerBg:SetColorTexture(th.bgAlt[1], th.bgAlt[2], th.bgAlt[3], 0.95)

    for _, lbl in ipairs(headerLabels) do
        NS.ApplyFont(lbl, 10, "")
    end

    for i, r in ipairs(rows) do
        local c = (i % 2 == 0) and th.bgAlt or th.bg
        r.bg:SetColorTexture(c[1], c[2], c[3], 0.85)
        NS.ApplyFont(r.col1, 10, "")
        NS.ApplyFont(r.col2, 11, "")
        NS.ApplyFont(r.col3, 11, "")
        NS.ApplyFont(r.col4, 11, "")
        NS.ApplyFont(r.actionBtn.txt, 10, "")
    end

    tagMenu:SetBackdropColor(th.bg[1], th.bg[2], th.bg[3], 0.98)
    tagMenu:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.95)

    NS.ApplyFont(scrollStatus, 10, "")
    NS.ApplyFont(emptyHint, 12, "")

    if frame:IsShown() then
        NS.RefreshLedger()
    end
end

------------------------------------------------------------------------
-- Build Ledger Window
------------------------------------------------------------------------
local function CreateLedgerUI()
    if frame then return end
    local db = NS.GetDB()

    frame = CreateFrame("Frame", "LuckyGavelLedgerFrame", UIParent, "BackdropTemplate")
    frame:SetSize(580, 446)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:Hide()
    table.insert(UISpecialFrames, "LuckyGavelLedgerFrame")

    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = true,
        tileSize = 16,
        edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 },
    })

    frame:ClearAllPoints()
    frame:SetPoint(db.ledgerPoint or "CENTER", UIParent, db.ledgerRelPoint or "CENTER", db.ledgerX or 0, db.ledgerY or 0)

    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        db.ledgerPoint, db.ledgerRelPoint = p, rp
        db.ledgerX, db.ledgerY = math.floor(x + 0.5), math.floor(y + 0.5)
    end)
    frame:SetScript("OnHide", function()
        if tagMenu then tagMenu:Hide() end
    end)

    topAccent = frame:CreateTexture(nil, "ARTWORK")
    topAccent:SetPoint("TOPLEFT", 4, -4)
    topAccent:SetPoint("TOPRIGHT", -4, -4)
    topAccent:SetHeight(3)

    titleText = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    titleText:SetPoint("TOPLEFT", 14, -14)
    titleText:SetText("Lucky Gavel — AH Ledger & Craft Profit")

    local closeBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
    closeBtn:SetSize(22, 22)
    closeBtn:SetPoint("TOPRIGHT", -10, -11)
    closeBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    closeBtn:SetBackdropColor(0.18, 0.10, 0.14, 0.9)
    closeBtn:SetBackdropBorderColor(0.55, 0.25, 0.30, 0.9)
    local closeTxt = closeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    closeTxt:SetPoint("CENTER", 0, 1)
    closeTxt:SetText("x")
    closeBtn:SetScript("OnClick", function() frame:Hide() end)

    summaryBox = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    summaryBox:SetPoint("TOPLEFT", 12, -38)
    summaryBox:SetPoint("TOPRIGHT", -12, -38)
    summaryBox:SetHeight(42)
    summaryBox:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })

    local function MakeStatColumn(label, xOffset)
        local lbl = summaryBox:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        lbl:SetPoint("TOPLEFT", summaryBox, "TOPLEFT", xOffset, -6)
        lbl:SetText(label)

        local val = summaryBox:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        val:SetPoint("TOPLEFT", lbl, "BOTTOMLEFT", 0, -2)
        val:SetText("-")
        return val
    end

    summarySalesVal = MakeStatColumn("SALES (NET)", 14)
    summarySpentVal = MakeStatColumn("PURCHASES", 198)
    summaryNetVal = MakeStatColumn("NET PROFIT", 382)

    local tabsSpec = {
        { key = "SALES", label = "Sales" },
        { key = "PURCHASES", label = "Purchases" },
        { key = "CRAFT", label = "Craft Profit" },
    }
    for i, spec in ipairs(tabsSpec) do
        local b = CreateFrame("Button", nil, frame, "BackdropTemplate")
        b:SetSize(88, 22)
        b:SetPoint("TOPLEFT", 12 + (i - 1) * 92, -88)
        b:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("CENTER")
        txt:SetText(spec.label)
        b.txt = txt
        b:SetScript("OnClick", function()
            activeTab = spec.key
            scrollOffset = 0
            if tagMenu then tagMenu:Hide() end
            NS.RefreshLedger()
        end)
        tabButtons[spec.key] = b
    end

    local rangesSpec = {
        { key = "TODAY", label = "Today", w = 48 },
        { key = "WEEK", label = "7d", w = 32 },
        { key = "ALL", label = "All", w = 32 },
    }
    local rightX = -12
    for i = #rangesSpec, 1, -1 do
        local spec = rangesSpec[i]
        local b = CreateFrame("Button", nil, frame, "BackdropTemplate")
        b:SetSize(spec.w, 22)
        b:SetPoint("TOPRIGHT", rightX, -88)
        rightX = rightX - spec.w - 4
        b:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("CENTER")
        txt:SetText(spec.label)
        b.txt = txt
        b:SetScript("OnClick", function()
            db.ledgerRange = spec.key
            scrollOffset = 0
            NS.RefreshLedger()
        end)
        rangeButtons[spec.key] = b
    end

    scopeBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
    scopeBtn:SetSize(74, 22)
    scopeBtn:SetPoint("TOPRIGHT", rightX - 6, -88)
    scopeBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    scopeBtnText = scopeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    scopeBtnText:SetPoint("CENTER")
    scopeBtn.txt = scopeBtnText
    scopeBtn:SetScript("OnClick", function()
        db.ledgerAllChars = not db.ledgerAllChars
        scrollOffset = 0
        NS.RefreshLedger()
    end)

    craftBar = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    craftBar:SetPoint("TOPLEFT", 12, -116)
    craftBar:SetPoint("TOPRIGHT", -12, -116)
    craftBar:SetHeight(26)
    craftBar:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    craftBar:Hide()

    local craftLbl = craftBar:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    craftLbl:SetPoint("LEFT", 8, 0)
    craftLbl:SetText("New Craft:")

    craftInput = CreateFrame("EditBox", nil, craftBar, "BackdropTemplate")
    craftInput:SetSize(210, 18)
    craftInput:SetPoint("LEFT", craftLbl, "RIGHT", 8, 0)
    craftInput:SetAutoFocus(false)
    craftInput:SetFontObject("GameFontHighlightSmall")
    craftInput:SetTextInsets(5, 5, 0, 0)
    craftInput:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    craftInput:SetBackdropColor(0.04, 0.05, 0.08, 0.95)
    craftInput:SetBackdropBorderColor(0.35, 0.38, 0.50, 0.9)

    addCraftBtn = CreateFrame("Button", nil, craftBar, "BackdropTemplate")
    addCraftBtn:SetSize(74, 18)
    addCraftBtn:SetPoint("LEFT", craftInput, "RIGHT", 6, 0)
    addCraftBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    local addCraftTxt = addCraftBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    addCraftTxt:SetPoint("CENTER")
    addCraftTxt:SetText("+ Create")

    local function SubmitNewCraft()
        local name = craftInput:GetText()
        if name and name:gsub("%s+", "") ~= "" then
            NS.CreateProject(name)
            craftInput:SetText("")
            craftInput:ClearFocus()
        end
    end

    addCraftBtn:SetScript("OnClick", SubmitNewCraft)
    craftInput:SetScript("OnEnterPressed", SubmitNewCraft)
    craftInput:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)

    local craftTip = craftBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    craftTip:SetPoint("RIGHT", -8, 0)
    craftTip:SetText("Tag mats & sales in other tabs")

    listFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    listFrame:SetPoint("TOPLEFT", 12, -146)
    listFrame:SetPoint("BOTTOMRIGHT", -12, 34)
    listFrame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    listFrame:EnableMouseWheel(true)

    local headerBar = CreateFrame("Frame", nil, listFrame)
    headerBar:SetPoint("TOPLEFT", 0, 0)
    headerBar:SetPoint("TOPRIGHT", 0, 0)
    headerBar:SetHeight(20)

    headerBg = headerBar:CreateTexture(nil, "BACKGROUND")
    headerBg:SetAllPoints()

    local colPositions = { 8, 92, 304, 424 }
    for i = 1, 4 do
        local fs = headerBar:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        fs:SetPoint("LEFT", headerBar, "LEFT", colPositions[i], 0)
        headerLabels[i] = fs
    end

    for i = 1, VISIBLE_ROWS do
        local r = CreateFrame("Frame", nil, listFrame)
        r:SetPoint("TOPLEFT", 2, -21 - (i - 1) * ROW_HEIGHT)
        r:SetPoint("TOPRIGHT", -2, -21 - (i - 1) * ROW_HEIGHT)
        r:SetHeight(ROW_HEIGHT - 2)
        r:EnableMouse(true)

        local bg = r:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        r.bg = bg

        local col1 = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
        col1:SetPoint("LEFT", 6, 0)
        col1:SetWidth(80)
        col1:SetJustifyH("LEFT")
        col1:SetWordWrap(false)
        r.col1 = col1

        local icon = r:CreateTexture(nil, "ARTWORK")
        icon:SetSize(18, 18)
        icon:SetPoint("LEFT", 90, 0)
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.icon = icon

        local col2 = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        col2:SetPoint("LEFT", 112, 0)
        col2:SetWidth(188)
        col2:SetJustifyH("LEFT")
        col2:SetWordWrap(false)
        r.col2 = col2

        local col3 = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        col3:SetPoint("LEFT", 302, 0)
        col3:SetWidth(116)
        col3:SetJustifyH("LEFT")
        col3:SetWordWrap(false)
        r.col3 = col3

        local col4 = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        col4:SetPoint("LEFT", 422, 0)
        col4:SetWidth(110)
        col4:SetJustifyH("LEFT")
        col4:SetWordWrap(false)
        r.col4 = col4

        local actionBtn = CreateFrame("Button", nil, r, "BackdropTemplate")
        actionBtn:SetSize(116, 18)
        actionBtn:SetPoint("RIGHT", -6, 0)
        actionBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        actionBtn:SetBackdropColor(0.12, 0.14, 0.22, 0.95)
        actionBtn:SetBackdropBorderColor(0.32, 0.36, 0.48, 0.9)
        local actionTxt = actionBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        actionTxt:SetPoint("LEFT", 5, 0)
        actionTxt:SetPoint("RIGHT", -5, 0)
        actionTxt:SetJustifyH("CENTER")
        actionTxt:SetWordWrap(false)
        actionBtn.txt = actionTxt
        r.actionBtn = actionBtn

        local delBtn = CreateFrame("Button", nil, r, "BackdropTemplate")
        delBtn:SetSize(18, 18)
        delBtn:SetPoint("RIGHT", -6, 0)
        delBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        delBtn:SetBackdropColor(0.22, 0.10, 0.12, 0.9)
        delBtn:SetBackdropBorderColor(0.55, 0.25, 0.30, 0.9)
        local delTxt = delBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        delTxt:SetPoint("CENTER", 0, 1)
        delTxt:SetText("x")
        delBtn:Hide()
        r.delBtn = delBtn

        r:SetScript("OnMouseUp", function(self, button)
            if button == "RightButton" and self.entryData and activeTab ~= "CRAFT" then
                DeleteLedgerEntryByID(self.entryData.id)
            end
        end)

        r:SetScript("OnEnter", function(self)
            if activeTab == "CRAFT" and self.craftSummary then
                local cs = self.craftSummary
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(cs.name, 0.54, 0.81, 0.94)
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Materials Purchased:", 1, 0.65, 0.55)
                if next(cs.matItems) == nil then
                    GameTooltip:AddLine("  None logged yet", 0.6, 0.6, 0.6)
                else
                    for itemName, info in pairs(cs.matItems) do
                        GameTooltip:AddDoubleLine(
                            string.format("  %s x%d", itemName, info.qty),
                            NS.FormatMoney(info.gold, true) or "-",
                            0.9, 0.9, 0.9, 1, 0.75, 0.70
                        )
                    end
                end
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Crafted Items Sold (Net):", 0.54, 0.81, 0.94)
                if next(cs.soldItems) == nil then
                    GameTooltip:AddLine("  None logged yet", 0.6, 0.6, 0.6)
                else
                    for itemName, info in pairs(cs.soldItems) do
                        GameTooltip:AddDoubleLine(
                            string.format("  %s x%d", itemName, info.qty),
                            NS.FormatMoney(info.gold, true) or "-",
                            0.9, 0.9, 0.9, 0.54, 0.95, 0.70
                        )
                    end
                end
                GameTooltip:Show()
            elseif self.entryData then
                local e = self.entryData
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:AddLine(e.displayName or e.name, 1, 1, 1)
                GameTooltip:AddDoubleLine("Character:", e.char or "-", 0.7, 0.7, 0.7, 1, 1, 1)
                GameTooltip:AddDoubleLine("Logged:", date("%Y-%m-%d %H:%M", e.ts or time()), 0.7, 0.7, 0.7, 1, 1, 1)
                if e.kind == "SALE" and e.gross and e.gross > 0 then
                    GameTooltip:AddDoubleLine("Sale Price:", NS.FormatMoney(e.gross) or "-", 0.7, 0.7, 0.7, 1, 1, 1)
                    GameTooltip:AddDoubleLine("Net Payout (95%):", NS.FormatMoney(e.net) or "-", 0.54, 0.81, 0.94, 1, 1, 1)
                elseif e.kind == "PURCHASE" and e.gross and e.gross > 0 then
                    GameTooltip:AddDoubleLine("Total Spent:", NS.FormatMoney(e.gross) or "-", 1, 0.65, 0.55, 1, 1, 1)
                end
                if e.project then
                    GameTooltip:AddDoubleLine("Craft Project:", e.project, 0.7, 0.7, 0.7, 0.54, 0.81, 0.94)
                end
                GameTooltip:AddLine("Right-click row to remove entry", 0.6, 0.6, 0.6)
                GameTooltip:Show()
            end
        end)

        r:SetScript("OnLeave", function()
            GameTooltip:Hide()
        end)

        r:Hide()
        rows[i] = r
    end

    emptyHint = listFrame:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    emptyHint:SetPoint("CENTER", listFrame, "CENTER", 0, -10)
    emptyHint:Hide()

    scrollStatus = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    scrollStatus:SetPoint("BOTTOMLEFT", 14, 12)

    scrollDownBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
    scrollDownBtn:SetSize(52, 18)
    scrollDownBtn:SetPoint("BOTTOMRIGHT", -12, 9)
    scrollDownBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    scrollDownBtn:SetBackdropColor(0.11, 0.12, 0.18, 0.95)
    scrollDownBtn:SetBackdropBorderColor(0.30, 0.33, 0.44, 0.9)
    local dnTxt = scrollDownBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    dnTxt:SetPoint("CENTER")
    dnTxt:SetText("Next")

    scrollUpBtn = CreateFrame("Button", nil, frame, "BackdropTemplate")
    scrollUpBtn:SetSize(52, 18)
    scrollUpBtn:SetPoint("RIGHT", scrollDownBtn, "LEFT", -6, 0)
    scrollUpBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    scrollUpBtn:SetBackdropColor(0.11, 0.12, 0.18, 0.95)
    scrollUpBtn:SetBackdropBorderColor(0.30, 0.33, 0.44, 0.9)
    local upTxt = scrollUpBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    upTxt:SetPoint("CENTER")
    upTxt:SetText("Prev")

    scrollUpBtn:SetScript("OnClick", function()
        scrollOffset = math.max(0, scrollOffset - 5)
        NS.RefreshLedger()
    end)
    scrollDownBtn:SetScript("OnClick", function()
        scrollOffset = scrollOffset + 5
        NS.RefreshLedger()
    end)

    listFrame:SetScript("OnMouseWheel", function(_, delta)
        if delta > 0 then
            scrollOffset = math.max(0, scrollOffset - 2)
        else
            scrollOffset = scrollOffset + 2
        end
        NS.RefreshLedger()
    end)

    tagMenu = CreateFrame("Frame", nil, frame, "BackdropTemplate")
    tagMenu:SetFrameStrata("TOOLTIP")
    tagMenu:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    tagMenu:Hide()

    NS.ApplyLedgerAppearance()
end

------------------------------------------------------------------------
-- Refresh & Render Ledger Data
------------------------------------------------------------------------
function NS.RefreshLedger()
    if not frame then return end
    local db = NS.GetDB()
    if not db then return end
    local th = NS.GetTheme()

    for k, btn in pairs(tabButtons) do
        StylePillButton(btn, activeTab == k)
    end
    for k, btn in pairs(rangeButtons) do
        StylePillButton(btn, (db.ledgerRange or "ALL") == k)
    end
    scopeBtnText:SetText(db.ledgerAllChars and "All Chars" or "This Char")
    StylePillButton(scopeBtn, not db.ledgerAllChars)

    local totalSalesNet, totalSpent = 0, 0
    local filteredEntries = {}

    for i = #db.ledger, 1, -1 do
        local e = db.ledger[i]
        if PassesFilters(e) then
            if e.kind == "SALE" then
                totalSalesNet = totalSalesNet + (e.net or 0)
            elseif e.kind == "PURCHASE" then
                totalSpent = totalSpent + (e.gross or 0)
            end
            table.insert(filteredEntries, e)
        end
    end

    local netProfit = totalSalesNet - totalSpent
    summarySalesVal:SetText(NS.FormatMoney(totalSalesNet, true) or "0")
    summarySpentVal:SetText(NS.FormatMoney(totalSpent, true) or "0")
    if netProfit > 0 then
        summaryNetVal:SetText("|cff38eb7a+|r" .. (NS.FormatMoney(netProfit, true) or "0"))
    else
        summaryNetVal:SetText(NS.FormatMoney(netProfit, true) or "0")
    end

    local listItems = {}

    if activeTab == "CRAFT" then
        craftBar:Show()
        headerLabels[1]:SetText("CRAFT PROJECT")
        headerLabels[2]:SetText("")
        headerLabels[3]:SetText("MATS SPENT")
        headerLabels[4]:SetText("SOLD / PROFIT")

        local projectStats = {}
        for projName in pairs(db.projects) do
            projectStats[projName] = {
                name = projName,
                matsSpent = 0,
                craftedSold = 0,
                matItems = {},
                soldItems = {},
            }
        end

        for _, e in ipairs(filteredEntries) do
            if e.project then
                local st = projectStats[e.project]
                if not st then
                    st = { name = e.project, matsSpent = 0, craftedSold = 0, matItems = {}, soldItems = {} }
                    projectStats[e.project] = st
                end
                if e.kind == "PURCHASE" then
                    st.matsSpent = st.matsSpent + (e.gross or 0)
                    local b = st.matItems[e.name] or { qty = 0, gold = 0 }
                    b.qty = b.qty + (e.quantity or 1)
                    b.gold = b.gold + (e.gross or 0)
                    st.matItems[e.name] = b
                elseif e.kind == "SALE" then
                    st.craftedSold = st.craftedSold + (e.net or 0)
                    local b = st.soldItems[e.name] or { qty = 0, gold = 0 }
                    b.qty = b.qty + (e.quantity or 1)
                    b.gold = b.gold + (e.net or 0)
                    st.soldItems[e.name] = b
                end
            end
        end

        for _, st in pairs(projectStats) do
            table.insert(listItems, st)
        end
        table.sort(listItems, function(a, b)
            return a.name:lower() < b.name:lower()
        end)
    else
        craftBar:Hide()
        headerLabels[1]:SetText("TIME")
        headerLabels[2]:SetText("ITEM")
        headerLabels[3]:SetText(activeTab == "SALES" and "NET PAYOUT" or "SPENT")
        headerLabels[4]:SetText("CRAFT PROJECT")

        local wantKind = (activeTab == "SALES") and "SALE" or "PURCHASE"
        for _, e in ipairs(filteredEntries) do
            if e.kind == wantKind then
                table.insert(listItems, e)
            end
        end
    end

    local maxOffset = math.max(0, #listItems - VISIBLE_ROWS)
    scrollOffset = math.max(0, math.min(scrollOffset, maxOffset))

    if #listItems == 0 then
        if activeTab == "CRAFT" then
            emptyHint:SetText("Create a Craft Project above, or run /gavel test craft to preview.")
        elseif activeTab == "SALES" then
            emptyHint:SetText("No AH sales logged for this filter yet.")
        else
            emptyHint:SetText("No AH purchases logged for this filter yet.")
        end
        emptyHint:Show()
    else
        emptyHint:Hide()
    end

    for i = 1, VISIBLE_ROWS do
        local row = rows[i]
        local item = listItems[scrollOffset + i]
        if item then
            if activeTab == "CRAFT" then
                row.entryData = nil
                row.craftSummary = item
                row.icon:Hide()
                row.actionBtn:Hide()
                row.delBtn:Show()
                row.col1:SetWidth(286)
                row.col1:SetTextColor(1, 1, 1)
                row.col1:SetText(item.name)
                row.col2:SetText("")

                row.col3:SetText(NS.FormatMoney(item.matsSpent, true) or "0")
                local profit = item.craftedSold - item.matsSpent
                local marginStr = ""
                if item.matsSpent > 0 then
                    local pct = math.floor((profit / item.matsSpent) * 100 + 0.5)
                    marginStr = string.format(" (%s%d%%)", pct >= 0 and "+" or "", pct)
                end
                local profitColor = profit >= 0 and "|cff38eb7a" or "|cffff6b6b"
                local prefix = profit > 0 and "+" or ""
                row.col4:SetWidth(124)
                row.col4:SetText(profitColor .. prefix .. (NS.FormatMoney(math.abs(profit), true) or "0") .. marginStr .. "|r")

                row.delBtn:SetScript("OnClick", function()
                    DeleteProject(item.name)
                end)
            else
                row.entryData = item
                row.craftSummary = nil
                row.delBtn:Hide()
                row.actionBtn:Show()
                row.icon:Show()
                row.icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_Coin_02")

                row.col1:SetWidth(80)
                row.col1:SetTextColor(0.65, 0.70, 0.78)
                row.col1:SetText(date("%m/%d %H:%M", item.ts or time()))

                local label = item.displayName or item.name or "Item"
                if (item.quantity or 1) > 1 then
                    label = label .. string.format(" |cff%sx%d|r", th.accentHex, item.quantity)
                end
                row.col2:SetText(label)

                local amount = (item.kind == "SALE") and item.net or item.gross
                row.col3:SetText((amount and amount > 0) and NS.FormatMoney(amount) or "|cff888888Unknown|r")
                row.col4:SetText("")

                if item.project then
                    row.actionBtn.txt:SetText("|cff" .. th.accentHex .. item.project .. "|r")
                    row.actionBtn:SetBackdropBorderColor(th.accent[1], th.accent[2], th.accent[3], 0.85)
                else
                    row.actionBtn.txt:SetText("|cff8c96a8+ Tag Craft|r")
                    row.actionBtn:SetBackdropBorderColor(0.30, 0.33, 0.44, 0.8)
                end

                row.actionBtn:SetScript("OnClick", function(btn)
                    ShowTagMenu(btn, item)
                end)
            end
            row:Show()
        else
            row.entryData = nil
            row.craftSummary = nil
            row:Hide()
        end
    end

    if #listItems > 0 then
        local firstIdx = scrollOffset + 1
        local lastIdx = math.min(#listItems, scrollOffset + VISIBLE_ROWS)
        scrollStatus:SetText(string.format("Showing %d-%d of %d", firstIdx, lastIdx, #listItems))
    else
        scrollStatus:SetText("0 entries")
    end

    scrollUpBtn:SetEnabled(scrollOffset > 0)
    scrollDownBtn:SetEnabled(scrollOffset < maxOffset)
end

function NS.InitLedger()
    CreateLedgerUI()
end

function NS.ToggleLedger()
    if not frame then CreateLedgerUI() end
    if frame:IsShown() then
        frame:Hide()
    else
        NS.RefreshLedger()
        frame:Show()
    end
end

function NS.OpenLedgerTab(tabKey)
    if not frame then CreateLedgerUI() end
    activeTab = tabKey or "SALES"
    scrollOffset = 0
    NS.RefreshLedger()
    frame:Show()
end