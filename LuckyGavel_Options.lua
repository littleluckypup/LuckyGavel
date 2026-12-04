local ADDON_NAME, NS = ...

local minimapBtn
local optionsPanel
local optionsCategoryID
local controls = {}
local isRefreshingUI = false
local popupMenu
local popupMenuButtons = {}
local activePopupPicker = nil

------------------------------------------------------------------------
-- Draggable Minimap Button
------------------------------------------------------------------------
local function PositionMinimapButton()
    local db = NS.GetDB()
    if not minimapBtn or not db then return end

    local angle = math.rad(db.minimapAngle or 220)
    local radius = ((Minimap and Minimap:GetWidth() or 140) * 0.5) + 6
    local x = math.cos(angle) * radius
    local y = math.sin(angle) * radius

    minimapBtn:ClearAllPoints()
    minimapBtn:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

local function CreateMinimapButton()
    if minimapBtn or not Minimap then return end

    minimapBtn = CreateFrame("Button", "LuckyGavelMinimapButton", Minimap)
    minimapBtn:SetSize(31, 31)
    minimapBtn:SetFrameStrata("MEDIUM")
    minimapBtn:SetFrameLevel(8)
    minimapBtn:SetMovable(true)
    minimapBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    minimapBtn:RegisterForDrag("LeftButton")
    minimapBtn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = minimapBtn:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetPoint("CENTER", 0, 1)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetVertexColor(0.08, 0.08, 0.14, 0.92)

    local icon = minimapBtn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetPoint("CENTER", 0, 1)
    if C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("Auctioneer") then
        icon:SetAtlas("Auctioneer", false)
    else
        icon:SetTexture("Interface\\Icons\\INV_Hammer_05")
        icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    end

    local border = minimapBtn:CreateTexture(nil, "OVERLAY")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT", 0, 0)
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")

    minimapBtn:SetScript("OnDragStart", function(self)
        self.isDragging = true
        self:SetScript("OnUpdate", function()
            local db = NS.GetDB()
            if not db then return end
            local mx, my = Minimap:GetCenter()
            local scale = Minimap:GetEffectiveScale()
            local cx, cy = GetCursorPosition()
            cx, cy = cx / scale, cy / scale
            local deg = math.deg(math.atan2(cy - my, cx - mx))
            db.minimapAngle = math.floor(deg + 0.5)
            PositionMinimapButton()
        end)
    end)

    minimapBtn:SetScript("OnDragStop", function(self)
        self.isDragging = false
        self:SetScript("OnUpdate", nil)
    end)

    minimapBtn:SetScript("OnClick", function(_, button)
        if IsShiftKeyDown() then
            if button == "LeftButton" then
                if NS.ToggleMoveMode then NS.ToggleMoveMode() end
            else
                if NS.ToggleShrink then NS.ToggleShrink() end
            end
        elseif button == "LeftButton" then
            if NS.ToggleLedger then NS.ToggleLedger() end
        elseif button == "RightButton" then
            if NS.OpenOptions then NS.OpenOptions() end
        end
    end)

    minimapBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("Lucky Gavel", 0.54, 0.81, 0.94)

        local list = NS.GetCharPayouts and NS.GetCharPayouts() or {}
        if #list > 0 then
            local now = time()
            local ready, totalNet = 0, 0
            for _, e in ipairs(list) do
                if (e.readyAt or 0) <= now then ready = ready + 1 end
                totalNet = totalNet + (e.netPrice or 0)
            end
            GameTooltip:AddDoubleLine("Pending Payouts:", tostring(#list), 0.8, 0.8, 0.8, 1, 1, 1)
            if ready > 0 then
                GameTooltip:AddDoubleLine("Ready in Mailbox:", tostring(ready), 0.22, 0.92, 0.48, 0.22, 0.92, 0.48)
            end
            if totalNet > 0 then
                GameTooltip:AddDoubleLine("Incoming Gold:", NS.FormatMoney(totalNet) or "-", 0.8, 0.8, 0.8, 1, 0.85, 0.25)
            end
            GameTooltip:AddLine(" ")
        end

        GameTooltip:AddLine("|cff89cff0Left-Click:|r Open AH Ledger", 0.9, 0.9, 0.9)
        GameTooltip:AddLine("|cff89cff0Right-Click:|r Open Lucky Gavel Options", 0.9, 0.9, 0.9)
        GameTooltip:AddLine("|cff89cff0Shift + Left-Click:|r Unlock / Lock Frames", 0.75, 0.75, 0.75)
        GameTooltip:AddLine("|cff89cff0Shift + Right-Click:|r Toggle Mini Summary Mode", 0.75, 0.75, 0.75)
        GameTooltip:AddLine("|cff888888Drag to move around minimap|r", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)

    minimapBtn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)

    PositionMinimapButton()
end

function NS.UpdateMinimapButton()
    local db = NS.GetDB()
    if not db then return end
    if not minimapBtn then CreateMinimapButton() end
    if not minimapBtn then return end

    if db.minimapShow then
        PositionMinimapButton()
        minimapBtn:Show()
    else
        minimapBtn:Hide()
    end
end

------------------------------------------------------------------------
-- Custom Zero-Template Controls
------------------------------------------------------------------------
local function CreateCheckbox(parent, x, y, label, onToggle)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(256, 20)
    btn:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local box = CreateFrame("Frame", nil, btn, "BackdropTemplate")
    box:SetSize(15, 15)
    box:SetPoint("LEFT", 0, 0)
    box:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    box:SetBackdropColor(0.08, 0.09, 0.14, 0.95)
    box:SetBackdropBorderColor(0.45, 0.48, 0.60, 0.95)

    local fill = box:CreateTexture(nil, "ARTWORK")
    fill:SetPoint("TOPLEFT", 3, -3)
    fill:SetPoint("BOTTOMRIGHT", -3, 3)
    fill:SetColorTexture(0.54, 0.81, 0.94, 0.95)

    local text = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    text:SetPoint("LEFT", box, "RIGHT", 8, 0)
    text:SetText(label)

    btn.checked = false
    function btn:SetChecked(val)
        self.checked = val and true or false
        if self.checked then
            fill:Show()
            box:SetBackdropBorderColor(0.54, 0.81, 0.94, 1)
        else
            fill:Hide()
            box:SetBackdropBorderColor(0.42, 0.45, 0.56, 0.9)
        end
    end

    btn:SetScript("OnClick", function(self)
        if isRefreshingUI then return end
        self:SetChecked(not self.checked)
        if onToggle then onToggle(self.checked) end
    end)

    return btn
end

local function CreateSlider(parent, x, y, width, label, minVal, maxVal, step, formatFn, onChange)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width, 38)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local title = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    title:SetPoint("TOPLEFT", 0, 0)
    title:SetText(label)

    local valText = holder:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    valText:SetPoint("TOPRIGHT", 0, 0)
    valText:SetTextColor(0.54, 0.81, 0.94)

    local slider = CreateFrame("Slider", nil, holder, "BackdropTemplate")
    slider:SetPoint("TOPLEFT", 0, -14)
    slider:SetPoint("TOPRIGHT", 0, -14)
    slider:SetHeight(14)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    slider:SetBackdropColor(0.08, 0.09, 0.14, 0.95)
    slider:SetBackdropBorderColor(0.32, 0.35, 0.46, 0.95)

    local thumb = slider:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(12, 16)
    thumb:SetColorTexture(0.54, 0.81, 0.94, 1)
    slider:SetThumbTexture(thumb)

    local function RoundStep(v)
        local snapped = minVal + math.floor(((v - minVal) / step) + 0.5) * step
        return math.max(minVal, math.min(maxVal, snapped))
    end

    function holder:SetValue(v)
        local clamped = RoundStep(v or minVal)
        slider:SetValue(clamped)
        valText:SetText(formatFn(clamped))
    end

    slider:SetScript("OnValueChanged", function(_, raw)
        local snapped = RoundStep(raw)
        valText:SetText(formatFn(snapped))
        if not isRefreshingUI and onChange then
            onChange(snapped)
        end
    end)

    return holder
end

local function CreateActionButton(parent, x, y, width, height, label, onClick)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetSize(width, height)
    b:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    b:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    b:SetBackdropColor(0.18, 0.12, 0.34, 0.95)
    b:SetBackdropBorderColor(0.54, 0.81, 0.94, 0.85)

    local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    txt:SetPoint("CENTER")
    txt:SetText(label)
    b.txt = txt

    b:SetScript("OnEnter", function(self)
        self:SetBackdropBorderColor(1, 0.82, 0.25, 1)
    end)
    b:SetScript("OnLeave", function(self)
        self:SetBackdropBorderColor(0.54, 0.81, 0.94, 0.85)
    end)
    b:SetScript("OnClick", onClick)
    return b
end

------------------------------------------------------------------------
-- Shared Zero-Taint Popup Menu (Themes, Fonts & Sounds)
------------------------------------------------------------------------
local function OpenPickerMenu(picker, optionsList, currentKey, mode, openUpward, onSelect)
    if not popupMenu then
        popupMenu = CreateFrame("Frame", "LuckyGavelPickerMenu", UIParent, "BackdropTemplate")
        popupMenu:SetFrameStrata("TOOLTIP")
        popupMenu:SetClampedToScreen(true)
        popupMenu:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        popupMenu:SetBackdropColor(0.07, 0.08, 0.13, 0.98)
        popupMenu:SetBackdropBorderColor(0.54, 0.81, 0.94, 0.95)
        popupMenu:Hide()
    end

    if popupMenu:IsShown() and activePopupPicker == picker then
        popupMenu:Hide()
        activePopupPicker = nil
        return
    end
    activePopupPicker = picker

    local rowH = 19
    local menuW = math.max(190, picker.selectBtn:GetWidth())
    popupMenu:SetSize(menuW, #optionsList * rowH + 10)
    popupMenu:ClearAllPoints()
    if openUpward then
        popupMenu:SetPoint("BOTTOMLEFT", picker.selectBtn, "TOPLEFT", 0, 2)
    else
        popupMenu:SetPoint("TOPLEFT", picker.selectBtn, "BOTTOMLEFT", 0, -2)
    end

    for i, opt in ipairs(optionsList) do
        local b = popupMenuButtons[i]
        if not b then
            b = CreateFrame("Button", nil, popupMenu)
            local hl = b:CreateTexture(nil, "HIGHLIGHT")
            hl:SetAllPoints()
            hl:SetColorTexture(0.49, 0.23, 0.93, 0.40)

            local swatch = b:CreateTexture(nil, "ARTWORK")
            swatch:SetSize(10, 10)
            swatch:SetPoint("LEFT", 6, 0)
            swatch:Hide()
            b.swatch = swatch

            local txt = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
            txt:SetJustifyH("LEFT")
            txt:SetWordWrap(false)
            b.txt = txt
            popupMenuButtons[i] = b
        end

        b:SetSize(menuW - 10, rowH)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", popupMenu, "TOPLEFT", 5, -5 - (i - 1) * rowH)

        local isSelected = (currentKey == opt.key)
        local prefix = isSelected and "|cff38eb7a* |r" or "  "

        if mode == "THEME" and opt.swatch then
            b.swatch:SetColorTexture(opt.swatch[1], opt.swatch[2], opt.swatch[3], 1)
            b.swatch:Show()
            b.txt:ClearAllPoints()
            b.txt:SetPoint("LEFT", b.swatch, "RIGHT", 6, 0)
            b.txt:SetPoint("RIGHT", -6, 0)
            NS.ApplyFont(b.txt, 11, "", "DEFAULT")
        elseif mode == "FONT" then
            b.swatch:Hide()
            b.txt:ClearAllPoints()
            b.txt:SetPoint("LEFT", 6, 0)
            b.txt:SetPoint("RIGHT", -6, 0)
            NS.ApplyFont(b.txt, 11, "", opt.key)
        else
            b.swatch:Hide()
            b.txt:ClearAllPoints()
            b.txt:SetPoint("LEFT", 6, 0)
            b.txt:SetPoint("RIGHT", -6, 0)
            NS.ApplyFont(b.txt, 11, "", "DEFAULT")
        end

        b.txt:SetText(prefix .. opt.label)
        b:SetScript("OnClick", function()
            popupMenu:Hide()
            activePopupPicker = nil
            if onSelect then onSelect(opt.key) end
        end)
        b:Show()
    end

    for i = #optionsList + 1, #popupMenuButtons do
        popupMenuButtons[i]:Hide()
    end

    popupMenu:Show()
end

local function CreateDropdown(parent, x, y, width, label, optionsList, mode, openUpward, getKeyFn, getLabelFn, onSelect, showPlayBtn)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(width, 35)
    holder:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)

    local lbl = holder:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    lbl:SetPoint("TOPLEFT", 0, 0)
    lbl:SetText(label)

    local selectBtn = CreateFrame("Button", nil, holder, "BackdropTemplate")
    selectBtn:SetHeight(20)
    selectBtn:SetPoint("BOTTOMLEFT", 0, 0)
    selectBtn:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8x8",
        edgeFile = "Interface\\Buttons\\WHITE8x8",
        edgeSize = 1,
    })
    selectBtn:SetBackdropColor(0.08, 0.09, 0.14, 0.95)
    selectBtn:SetBackdropBorderColor(0.35, 0.38, 0.50, 0.95)

    if showPlayBtn then
        local playBtn = CreateFrame("Button", nil, holder, "BackdropTemplate")
        playBtn:SetSize(44, 20)
        playBtn:SetPoint("BOTTOMRIGHT", 0, 0)
        playBtn:SetBackdrop({
            bgFile = "Interface\\Buttons\\WHITE8x8",
            edgeFile = "Interface\\Buttons\\WHITE8x8",
            edgeSize = 1,
        })
        playBtn:SetBackdropColor(0.18, 0.12, 0.34, 0.95)
        playBtn:SetBackdropBorderColor(0.54, 0.81, 0.94, 0.85)
        local playTxt = playBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        playTxt:SetPoint("CENTER")
        playTxt:SetText("Play")
        playBtn:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(1, 0.82, 0.25, 1) end)
        playBtn:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(0.54, 0.81, 0.94, 0.85) end)
        playBtn:SetScript("OnClick", function()
            NS.PlayConfiguredSound(getKeyFn(), true)
        end)
        selectBtn:SetPoint("RIGHT", playBtn, "LEFT", -6, 0)
    else
        selectBtn:SetPoint("BOTTOMRIGHT", 0, 0)
    end

    local arrow = selectBtn:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    arrow:SetPoint("RIGHT", -6, 0)
    arrow:SetText("v")

    local valTxt = selectBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    valTxt:SetPoint("LEFT", 6, 0)
    valTxt:SetPoint("RIGHT", arrow, "LEFT", -4, 0)
    valTxt:SetJustifyH("LEFT")
    valTxt:SetWordWrap(false)

    holder.selectBtn = selectBtn
    holder.valTxt = valTxt

    selectBtn:SetScript("OnEnter", function(self) self:SetBackdropBorderColor(0.54, 0.81, 0.94, 1) end)
    selectBtn:SetScript("OnLeave", function(self) self:SetBackdropBorderColor(0.35, 0.38, 0.50, 0.95) end)
    selectBtn:SetScript("OnClick", function()
        OpenPickerMenu(holder, optionsList, getKeyFn(), mode, openUpward, function(newKey)
            onSelect(newKey)
            holder:Refresh()
        end)
    end)

    function holder:Refresh()
        valTxt:SetText(getLabelFn(getKeyFn()))
    end

    return holder
end

------------------------------------------------------------------------
-- Blizzard AddOn Options Panel ("Lucky Gavel")
------------------------------------------------------------------------
function NS.RefreshOptionsUI()
    local db = NS.GetDB()
    if not optionsPanel or not db then return end

    isRefreshingUI = true

    controls.minimapShow:SetChecked(db.minimapShow)
    controls.hideInCombat:SetChecked(db.hideInCombat)
    controls.sound:SetChecked(db.sound)
    controls.showNetCut:SetChecked(db.showNetCut)

    controls.themePicker:Refresh()
    controls.fontPicker:Refresh()
    controls.toastAlpha:SetValue(math.floor((db.toastAlpha or 0.78) * 100 + 0.5))
    controls.toastScale:SetValue(math.floor((db.toastScale or 1.0) * 100 + 0.5))

    controls.saleSound:Refresh()
    controls.readySound:Refresh()
    controls.channelBtn.txt:SetText("Audio Channel: " .. (db.soundChannel or "Master"))

    controls.showTimers:SetChecked(db.showTimers)
    controls.hideWhenEmpty:SetChecked(db.hideWhenEmpty)
    controls.timersCollapsed:SetChecked(db.timersCollapsed)
    controls.timersShrunk:SetChecked(db.timersShrunk)
    controls.growBtn.txt:SetText("Growth Direction: " .. (db.timerGrow or "DOWN"))

    controls.timerScale:SetValue(math.floor((db.timerScale or 1.0) * 100 + 0.5))
    controls.maxRows:SetValue(db.maxTimerRows or 5)
    controls.stackWindow:SetValue(db.stackWindow or 120)
    controls.payoutDelay:SetValue(math.floor((db.payoutDelay or 3600) / 60 + 0.5))

    if NS.IsUnlocked and NS.IsUnlocked() then
        controls.moveBtn.txt:SetText("Lock Frames")
    else
        controls.moveBtn.txt:SetText("Unlock Frames")
    end

    isRefreshingUI = false
end

local function CreateOptionsPanel()
    if optionsPanel then return end

    optionsPanel = CreateFrame("Frame", "LuckyGavelOptionsPanel", UIParent)
    optionsPanel.name = "Lucky Gavel"

    -- Header
    local title = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -12)
    title:SetTextColor(0.54, 0.81, 0.94)
    title:SetText("Lucky Gavel")

    local sub = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
    sub:SetTextColor(0.75, 0.78, 0.86)
    sub:SetText("Animated gavel sale alerts, payout countdown bars, and AH Craft Profit ledger  (/gavel)")

    local divider = optionsPanel:CreateTexture(nil, "ARTWORK")
    divider:SetPoint("TOPLEFT", 16, -48)
    divider:SetPoint("TOPRIGHT", -16, -48)
    divider:SetHeight(1)
    divider:SetColorTexture(0.49, 0.23, 0.93, 0.75)

    -- Left Column: General, Theme, Font, Toast & Sounds
    local leftHdr = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    leftHdr:SetPoint("TOPLEFT", 16, -58)
    leftHdr:SetTextColor(1, 0.82, 0.25)
    leftHdr:SetText("General, Theme & Alert Sounds")

    controls.minimapShow = CreateCheckbox(optionsPanel, 16, -78, "Show Minimap Icon", function(val)
        NS.GetDB().minimapShow = val
        NS.ApplySettings()
    end)

    controls.hideInCombat = CreateCheckbox(optionsPanel, 16, -100, "Hide Sale Toast in Combat", function(val)
        NS.GetDB().hideInCombat = val
    end)

    controls.sound = CreateCheckbox(optionsPanel, 16, -122, "Enable Sound Alerts", function(val)
        local db = NS.GetDB()
        db.sound = val
        db.readySound = val
    end)

    controls.showNetCut = CreateCheckbox(optionsPanel, 16, -144, "Show Net Payout (After 5% AH Cut)", function(val)
        NS.GetDB().showNetCut = val
        NS.ApplySettings()
    end)

    controls.themePicker = CreateDropdown(
        optionsPanel, 16, -172, 256, "Color Theme", NS.THEME_OPTIONS, "THEME", false,
        function() return NS.GetDB().theme end,
        NS.GetThemeLabel,
        function(k)
            NS.GetDB().theme = k
            NS.ApplySettings()
        end,
        false
    )

    controls.fontPicker = CreateDropdown(
        optionsPanel, 16, -214, 256, "Font Style", NS.FONT_OPTIONS, "FONT", false,
        function() return NS.GetDB().font end,
        NS.GetFontLabel,
        function(k)
            NS.GetDB().font = k
            NS.ApplySettings()
        end,
        false
    )

    controls.toastAlpha = CreateSlider(
        optionsPanel, 16, -258, 256, "Toast Opacity", 25, 100, 1,
        function(v) return v .. "%" end,
        function(v)
            NS.GetDB().toastAlpha = v / 100
            NS.ApplySettings()
        end
    )

    controls.toastScale = CreateSlider(
        optionsPanel, 16, -300, 256, "Toast Popup Scale", 50, 180, 5,
        function(v) return v .. "%" end,
        function(v)
            NS.GetDB().toastScale = v / 100
            NS.ApplySettings()
        end
    )

    controls.saleSound = CreateDropdown(
        optionsPanel, 16, -344, 256, "Item Sold Sound", NS.SOUND_OPTIONS, "SOUND", true,
        function() return NS.GetDB().saleSound end,
        NS.GetSoundLabel,
        function(k)
            NS.GetDB().saleSound = k
            NS.PlayConfiguredSound(k, true)
        end,
        true
    )

    controls.readySound = CreateDropdown(
        optionsPanel, 16, -386, 256, "Mail Ready Sound", NS.SOUND_OPTIONS, "SOUND", true,
        function() return NS.GetDB().readySoundKey end,
        NS.GetSoundLabel,
        function(k)
            NS.GetDB().readySoundKey = k
            NS.PlayConfiguredSound(k, true)
        end,
        true
    )

    -- Right Column: Payout Timer List
    local rightX = 304
    local rightHdr = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    rightHdr:SetPoint("TOPLEFT", rightX, -58)
    rightHdr:SetTextColor(1, 0.82, 0.25)
    rightHdr:SetText("Payout Timer List")

    controls.showTimers = CreateCheckbox(optionsPanel, rightX, -78, "Show Payout Timer Bars", function(val)
        NS.GetDB().showTimers = val
        NS.ApplySettings()
    end)

    controls.hideWhenEmpty = CreateCheckbox(optionsPanel, rightX, -100, "Hide List When No Auctions", function(val)
        NS.GetDB().hideWhenEmpty = val
        NS.ApplySettings()
    end)

    controls.timersCollapsed = CreateCheckbox(optionsPanel, rightX, -122, "Collapse Timers to Header Line", function(val)
        local db = NS.GetDB()
        db.timersShrunk = false
        db.timersCollapsed = val
        NS.ApplySettings()
    end)

    controls.timersShrunk = CreateCheckbox(optionsPanel, rightX, -144, "Shrink to Mini Pill (Gold + Next)", function(val)
        NS.GetDB().timersShrunk = val
        NS.ApplySettings()
    end)

    controls.growBtn = CreateActionButton(optionsPanel, rightX, -172, 256, 22, "Growth Direction: DOWN", function()
        local db = NS.GetDB()
        db.timerGrow = (db.timerGrow == "DOWN") and "UP" or "DOWN"
        NS.ApplySettings()
    end)

    controls.channelBtn = CreateActionButton(optionsPanel, rightX, -200, 256, 22, "Audio Channel: Master", function()
        local db = NS.GetDB()
        local channels = NS.SOUND_CHANNELS
        local idx = 1
        for i, ch in ipairs(channels) do
            if ch == db.soundChannel then
                idx = i
                break
            end
        end
        db.soundChannel = channels[(idx % #channels) + 1]
        NS.RefreshOptionsUI()
        NS.PlayConfiguredSound(db.saleSound, true)
    end)

    controls.timerScale = CreateSlider(
        optionsPanel, rightX, -234, 256, "Timer List Scale", 50, 180, 5,
        function(v) return v .. "%" end,
        function(v)
            NS.GetDB().timerScale = v / 100
            NS.ApplySettings()
        end
    )

    controls.maxRows = CreateSlider(
        optionsPanel, rightX, -276, 256, "Visible Timer Rows (Scrollable)", NS.MIN_TIMER_ROWS, NS.MAX_TIMER_ROWS, 1,
        function(v) return v .. (v == 1 and " row" or " rows") end,
        function(v)
            NS.GetDB().maxTimerRows = v
            NS.ApplySettings()
        end
    )

    controls.stackWindow = CreateSlider(
        optionsPanel, rightX, -318, 256, "Commodity Stack Window", 0, 600, 10,
        function(v) return v == 0 and "Off" or (v .. "s") end,
        function(v)
            NS.GetDB().stackWindow = v
        end
    )

    controls.payoutDelay = CreateSlider(
        optionsPanel, rightX, -360, 256, "Default Mailbox Payout Delay", 10, 120, 5,
        function(v) return v .. " min" end,
        function(v)
            NS.GetDB().payoutDelay = v * 60
        end
    )

    local customTip = optionsPanel:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    customTip:SetPoint("TOPLEFT", rightX, -402)
    customTip:SetWidth(256)
    customTip:SetJustifyH("LEFT")
    customTip:SetText("Custom .ogg/.mp3 or SoundKit ID:\n/gavel sound sale <id or path>")

    -- Bottom Quick Actions
    local actDivider = optionsPanel:CreateTexture(nil, "ARTWORK")
    actDivider:SetPoint("TOPLEFT", 16, -432)
    actDivider:SetPoint("TOPRIGHT", -16, -432)
    actDivider:SetHeight(1)
    actDivider:SetColorTexture(0.28, 0.31, 0.42, 0.85)

    controls.moveBtn = CreateActionButton(optionsPanel, 16, -442, 130, 24, "Unlock Frames", function()
        if NS.ToggleMoveMode then NS.ToggleMoveMode() end
    end)

    CreateActionButton(optionsPanel, 154, -442, 130, 24, "Open AH Ledger", function()
        if NS.ToggleLedger then NS.ToggleLedger() end
    end)

    CreateActionButton(optionsPanel, 292, -442, 130, 24, "Test Gavel Popup", function()
        if NS.RunDemo then NS.RunDemo("") end
    end)

    CreateActionButton(optionsPanel, 430, -442, 130, 24, "Reset Layout", function()
        if NS.ResetLayout then NS.ResetLayout() end
    end)

    optionsPanel:SetScript("OnShow", function()
        NS.RefreshOptionsUI()
    end)
    optionsPanel:SetScript("OnHide", function()
        if popupMenu then popupMenu:Hide() end
        activePopupPicker = nil
    end)

    -- Register as "Lucky Gavel" in Blizzard Settings -> AddOns (keeping numeric category ID)
    if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
        local category = Settings.RegisterCanvasLayoutCategory(optionsPanel, "Lucky Gavel")
        Settings.RegisterAddOnCategory(category)
        optionsCategoryID = category:GetID()
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(optionsPanel)
    end
end

function NS.OpenOptions()
    if InCombatLockdown and InCombatLockdown() then
        print("|cff89cff0[Lucky Gavel]|r Options cannot be opened during combat.")
        return
    end
    if Settings and Settings.OpenToCategory and optionsCategoryID then
        Settings.OpenToCategory(optionsCategoryID)
    elseif InterfaceOptionsFrame_OpenToCategory and optionsPanel then
        InterfaceOptionsFrame_OpenToCategory(optionsPanel)
        InterfaceOptionsFrame_OpenToCategory(optionsPanel)
    end
end

function NS.InitOptions()
    CreateMinimapButton()
    CreateOptionsPanel()
    NS.UpdateMinimapButton()
end