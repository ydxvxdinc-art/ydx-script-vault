-- ============================================================================
-- Volleyball Legends - Free Skip Spin Gamepass + Sleek Bottom-Right Toast Spoiler
-- ============================================================================
-- 1. Unlocks the StyleSkip & AbilitySkip gamepass client-side so clicking
--    "SKIP" immediately skips the roll animation without prompting Robux.
-- 2. Monitors StyleController / AbilityController (SpinArray, PendingRoll)
--    so the instant you click "SPIN", a single sleek dark bottom-right toast
--    notification slides in showing the exact Style/Ability name and Rarity!
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if _G.YDX_VBL_SkipSpinCleanup then
    pcall(_G.YDX_VBL_SkipSpinCleanup)
end

local Connections = {}
local function trackConn(c)
    if c then
        table.insert(Connections, c)
    end
    return c
end

local getIdentity = getthreadidentity or getidentity or getthreadcontext
local setIdentity = setthreadidentity or setidentity or setthreadcontext

local function withNormalIdentity(fn, ...)
    if setIdentity and getIdentity then
        local okId, oldId = pcall(getIdentity)
        if okId and oldId and oldId > 2 then
            pcall(setIdentity, 2)
            local results = { pcall(fn, ...) }
            pcall(setIdentity, oldId)
            if results[1] then
                return table.unpack(results, 2)
            else
                error(results[2], 2)
            end
        end
    end
    return fn(...)
end

local function requireSafe(mod)
    return withNormalIdentity(require, mod)
end

local Packages = ReplicatedStorage:WaitForChild("Packages", 10)
local Content = ReplicatedStorage:WaitForChild("Content", 10)
local Knit = Packages and requireSafe(Packages:WaitForChild("Knit"))

if Knit then
    pcall(function()
        withNormalIdentity(function()
            Knit.OnStart():expect()
        end)
    end)
end

local StyleController = nil
local AbilityController = nil
local MonetizationService = nil
local Persistence = nil
local GamepassesList = nil
local StyleContent = nil
local AbilityContent = nil
local RarityConfig = nil
local StylesScreenState = nil
local AbilitiesScreenState = nil

pcall(function() StyleController = Knit.GetController("StyleController") end)
pcall(function() AbilityController = Knit.GetController("AbilityController") end)
pcall(function() MonetizationService = Knit.GetService("MonetizationService") end)
pcall(function()
    Persistence = requireSafe(ReplicatedFirst:WaitForChild("Components", 5):WaitForChild("Persistence", 5))
end)
pcall(function()
    GamepassesList = requireSafe(Content:WaitForChild("Monetization", 5):WaitForChild("Gamepasses", 5))
end)
pcall(function()
    StyleContent = requireSafe(Content:WaitForChild("Style", 5))
end)
pcall(function()
    AbilityContent = requireSafe(Content:WaitForChild("Ability", 5))
end)
pcall(function()
    RarityConfig = requireSafe(ReplicatedStorage:WaitForChild("Configuration", 5):WaitForChild("Rarity", 5))
end)
pcall(function()
    StylesScreenState = requireSafe(ReplicatedFirst:WaitForChild("UI", 5):WaitForChild("Screens", 5):WaitForChild("Styles", 5):WaitForChild("State", 5))
end)
pcall(function()
    local screens = ReplicatedFirst:WaitForChild("UI", 5):WaitForChild("Screens", 5)
    local abFolder = screens:FindFirstChild("Abilities") or screens:FindFirstChild("Ability")
    if abFolder and abFolder:FindFirstChild("State") then
        AbilitiesScreenState = requireSafe(abFolder.State)
    end
end)

-- ============================================================================
-- Sleek Bottom-Right Toast Notification Stack (Only creates ScreenGui, never touches other GUIs!)
-- ============================================================================
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 5)
local toastContainers = {}

if playerGui then
    pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "YDX_VBL_SpinPreviewGui"
        sg.ResetOnSpawn = false
        sg.IgnoreGuiInset = true
        sg.DisplayOrder = 999999
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        sg.Parent = playerGui

        local stack = Instance.new("Frame")
        stack.Name = "ToastStack"
        stack.AnchorPoint = Vector2.new(1, 1)
        stack.Size = UDim2.new(0, 275, 0, 320)
        stack.Position = UDim2.new(1, -22, 1, -24)
        stack.BackgroundTransparency = 1
        stack.BorderSizePixel = 0
        stack.ZIndex = 100
        stack.Parent = sg

        local layout = Instance.new("UIListLayout")
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
        layout.Padding = UDim.new(0, 10)
        layout.Parent = stack

        table.insert(toastContainers, {
            Gui = sg,
            Stack = stack
        })
    end)
end

local lastShownRollRef = { Style = nil, Ability = nil }
local lastShownRollAt = { Style = 0, Ability = 0 }
local toastOrderCounter = 0

local function resolveSpinItemDetails(kind, itemId)
    local displayName = tostring(itemId or "?")
    local rarityName = "UNKNOWN"
    local rarityColor = Color3.fromRGB(165, 170, 185)

    pcall(function()
        withNormalIdentity(function()
            local lib = (kind == "Ability") and AbilityContent or StyleContent
            local data = lib and type(lib.Get) == "function" and lib:Get(itemId) or nil
            if not data and StyleContent and type(StyleContent.Get) == "function" then
                data = StyleContent:Get(itemId)
                lib = StyleContent
            end
            if not data and AbilityContent and type(AbilityContent.Get) == "function" then
                data = AbilityContent:Get(itemId)
                lib = AbilityContent
            end
            if type(data) == "table" then
                if data.DisplayName then
                    displayName = tostring(data.DisplayName)
                end
                local rId = data.Rarity
                if rId then
                    local rInfo = (lib and lib.Rarity and lib.Rarity.Data and lib.Rarity.Data[rId])
                        or (RarityConfig and RarityConfig.Data and RarityConfig.Data[rId])
                    if type(rInfo) == "table" then
                        if rInfo.Name then
                            rarityName = tostring(rInfo.Name):upper()
                        end
                        if typeof(rInfo.Color) == "Color3" then
                            rarityColor = rInfo.Color
                        end
                    end
                end
            end
        end)
    end)

    return displayName, rarityName, rarityColor
end

local function spawnBottomRightToast(titleText, subText, accentColor, duration)
    toastOrderCounter = toastOrderCounter + 1
    local order = toastOrderCounter
    local life = duration or 5.0

    for _, container in ipairs(toastContainers) do
        pcall(function()
            local stack = container.Stack
            if not (stack and stack.Parent) then return end

            local children = {}
            for _, ch in ipairs(stack:GetChildren()) do
                if ch:IsA("Frame") then
                    table.insert(children, ch)
                end
            end
            if #children >= 3 then
                table.sort(children, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
                pcall(function() children[1]:Destroy() end)
            end

            local holder = Instance.new("Frame")
            holder.Name = "Toast_" .. tostring(order)
            holder.LayoutOrder = order
            holder.Size = UDim2.new(0, 265, 0, 58)
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.ZIndex = 101
            holder.Parent = stack

            local card = Instance.new("Frame")
            card.Name = "Card"
            card.Size = UDim2.new(1, 0, 1, 0)
            card.Position = UDim2.new(0, 50, 0, 0)
            card.BackgroundColor3 = Color3.fromRGB(16, 17, 23)
            card.BackgroundTransparency = 0.05
            card.BorderSizePixel = 0
            card.ClipsDescendants = true
            card.ZIndex = 102
            card.Parent = holder

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, 12)
            corner.Parent = card

            local stroke = Instance.new("UIStroke")
            stroke.Color = Color3.fromRGB(36, 38, 48)
            stroke.Thickness = 1
            stroke.Transparency = 0.25
            stroke.Parent = card

            local progressBg = Instance.new("Frame")
            progressBg.Name = "ProgressFill"
            progressBg.Size = UDim2.new(1, 0, 1, 0)
            progressBg.Position = UDim2.new(0, 0, 0, 0)
            progressBg.BackgroundColor3 = Color3.fromRGB(25, 27, 36)
            progressBg.BackgroundTransparency = 0.15
            progressBg.BorderSizePixel = 0
            progressBg.ZIndex = 102
            progressBg.Parent = card

            local pCorner = Instance.new("UICorner")
            pCorner.CornerRadius = UDim.new(0, 12)
            pCorner.Parent = progressBg

            local titleLbl = Instance.new("TextLabel")
            titleLbl.Size = UDim2.new(1, -48, 0, 22)
            titleLbl.Position = UDim2.new(0, 16, 0, 9)
            titleLbl.BackgroundTransparency = 1
            titleLbl.Font = Enum.Font.GothamMedium
            titleLbl.Text = tostring(titleText)
            titleLbl.TextColor3 = Color3.fromRGB(245, 247, 252)
            titleLbl.TextSize = 15
            titleLbl.TextXAlignment = Enum.TextXAlignment.Left
            titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
            titleLbl.ZIndex = 104
            titleLbl.Parent = card

            local subLbl = Instance.new("TextLabel")
            subLbl.Size = UDim2.new(1, -48, 0, 18)
            subLbl.Position = UDim2.new(0, 16, 0, 31)
            subLbl.BackgroundTransparency = 1
            subLbl.Font = Enum.Font.GothamMedium
            subLbl.Text = tostring(subText)
            subLbl.TextColor3 = accentColor or Color3.fromRGB(150, 156, 170)
            subLbl.TextSize = 12
            subLbl.TextXAlignment = Enum.TextXAlignment.Left
            subLbl.TextTruncate = Enum.TextTruncate.AtEnd
            subLbl.ZIndex = 104
            subLbl.Parent = card

            local closeBtn = Instance.new("TextButton")
            closeBtn.Name = "CloseBtn"
            closeBtn.Size = UDim2.new(0, 26, 0, 26)
            closeBtn.Position = UDim2.new(1, -34, 0, 8)
            closeBtn.BackgroundTransparency = 1
            closeBtn.Font = Enum.Font.GothamMedium
            closeBtn.Text = "x"
            closeBtn.TextColor3 = Color3.fromRGB(150, 155, 168)
            closeBtn.TextSize = 15
            closeBtn.ZIndex = 105
            closeBtn.Parent = card

            local dismissed = false
            local function dismissToast()
                if dismissed then return end
                dismissed = true
                pcall(function()
                    TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                        Position = UDim2.new(0, 60, 0, 0),
                        BackgroundTransparency = 1
                    }):Play()
                    TweenService:Create(titleLbl, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                    TweenService:Create(subLbl, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                    TweenService:Create(closeBtn, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                    TweenService:Create(progressBg, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
                    TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 1 }):Play()
                end)
                task.delay(0.22, function()
                    pcall(function()
                        if holder and holder.Parent then
                            holder:Destroy()
                        end
                    end)
                end)
            end

            closeBtn.MouseButton1Click:Connect(dismissToast)

            TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Position = UDim2.new(0, 0, 0, 0)
            }):Play()

            TweenService:Create(progressBg, TweenInfo.new(life, Enum.EasingStyle.Linear), {
                Size = UDim2.new(0, 0, 1, 0)
            }):Play()

            task.delay(life, dismissToast)
        end)
    end
end

local function showSpinSpoiler(kind, finalId, isLucky, refObj)
    if type(finalId) ~= "string" or finalId == "" then
        return
    end
    local now = os.clock()
    if refObj ~= nil and lastShownRollRef[kind] == refObj then
        return
    end
    if (now - (lastShownRollAt[kind] or 0)) < 0.25 and lastShownRollRef[kind] == finalId then
        return
    end
    lastShownRollRef[kind] = refObj or finalId
    lastShownRollAt[kind] = now

    local globalSig = tostring(kind) .. ":" .. tostring(refObj or finalId)
    if _G.__YDX_LastSpinToastSig == globalSig and (now - (_G.__YDX_LastSpinToastTime or 0)) < 1.5 then
        return
    end
    _G.__YDX_LastSpinToastSig = globalSig
    _G.__YDX_LastSpinToastTime = now

    local displayName, rarityName, rarityColor = resolveSpinItemDetails(kind, finalId)
    local subLine = string.format(
        "%s%s",
        rarityName,
        isLucky and "  |  LUCKY SPIN" or string.format("  |  %s", (kind == "Ability" and "ABILITY" or "STYLE"))
    )

    spawnBottomRightToast(displayName, subLine, rarityColor, 5.5)
end

local function extractFinalRolledIdFromCtrl(ctrl, screenState)
    if ctrl then
        if type(ctrl.SpinArray) == "function" then
            local okA, arr = pcall(ctrl.SpinArray)
            if okA and type(arr) == "table" and #arr > 0 and type(arr[#arr]) == "string" then
                return arr[#arr], arr
            end
        end
        if type(ctrl.PendingRoll) == "function" then
            local okP, pr = pcall(ctrl.PendingRoll)
            if okP and type(pr) == "table" and type(pr.Name) == "string" and pr.Name ~= "" then
                return pr.Name, pr
            end
        end
    end
    if screenState and type(screenState.spinArray) == "function" then
        local okS, arr = pcall(screenState.spinArray)
        if okS and type(arr) == "table" and #arr > 0 and type(arr[#arr]) == "string" then
            return arr[#arr], arr
        end
    end
    return nil, nil
end

pcall(function()
    local _, refS = extractFinalRolledIdFromCtrl(StyleController, StylesScreenState)
    lastShownRollRef.Style = refS
    local _, refA = extractFinalRolledIdFromCtrl(AbilityController, AbilitiesScreenState)
    lastShownRollRef.Ability = refA
end)

trackConn(RunService.Heartbeat:Connect(function()
    if StyleController then
        local finalId, refObj = extractFinalRolledIdFromCtrl(StyleController, StylesScreenState)
        if finalId and refObj ~= nil and refObj ~= lastShownRollRef.Style then
            showSpinSpoiler("Style", finalId, StyleController.IsLucky == true, refObj)
        end
    end

    if AbilityController then
        local finalId, refObj = extractFinalRolledIdFromCtrl(AbilityController, AbilitiesScreenState)
        if finalId and refObj ~= nil and refObj ~= lastShownRollRef.Ability then
            showSpinSpoiler("Ability", finalId, AbilityController.IsLucky == true, refObj)
        end
    end
end))

local fastSkipTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function unlockSkipSpinGamepass()
    pcall(function()
        if LocalPlayer:GetAttribute("User_CanSkip") ~= true then
            LocalPlayer:SetAttribute("User_CanSkip", true)
        end
        if StyleController and type(StyleController.CanSkip) == "function" then
            StyleController.CanSkip(true)
        end
        if AbilityController and type(AbilityController.CanSkip) == "function" then
            AbilityController.CanSkip(true)
        end
        if Persistence and type(Persistence.bindToData) == "function" then
            local gpCell = Persistence.bindToData("Gamepasses")
            if gpCell then
                local gp = table.clone(gpCell() or {})
                if type(GamepassesList) == "table" then
                    for _, entry in ipairs(GamepassesList) do
                        if type(entry) == "table" and entry.Id then
                            local name = tostring(entry.Name or "")
                            if name == "StyleSkip" or name == "AbilitySkip" or name:find("Skip") then
                                gp[tostring(entry.Id)] = true
                                gp[entry.Id] = true
                            end
                        end
                    end
                end
                gpCell(gp)
            end
        end
    end)
end

unlockSkipSpinGamepass()

trackConn(LocalPlayer:GetAttributeChangedSignal("User_CanSkip"):Connect(function()
    if LocalPlayer:GetAttribute("User_CanSkip") ~= true then
        unlockSkipSpinGamepass()
    end
end))

local function hookControllerSkip(ctrl, screenState, kind)
    if not ctrl then return end
    pcall(function()
        if type(ctrl.CanSkip) == "function" then
            ctrl.CanSkip(true)
        end
        if ctrl.SpinIndexIntValue and ctrl.SpinIndexIntValue:IsA("IntValue") then
            trackConn(ctrl.SpinIndexIntValue.Changed:Connect(function(val)
                if val == 1 then
                    local finalId, refObj = extractFinalRolledIdFromCtrl(ctrl, screenState)
                    if finalId and refObj ~= nil and refObj ~= lastShownRollRef[kind] then
                        showSpinSpoiler(kind, finalId, ctrl.IsLucky == true, refObj)
                    end
                end
            end))
        end
        if type(ctrl.Skip) == "function" then
            ctrl.__vblOrigSkip = ctrl.__vblOrigSkip or ctrl.Skip
            ctrl.Skip = function(self, ...)
                unlockSkipSpinGamepass()
                if self.IsRolling then
                    return
                end
                local isSpinning = (type(self.IsSpinning) == "function" and self.IsSpinning()) or false
                if not isSpinning then
                    return
                end
                if self.SpinTween then
                    pcall(function() self.SpinTween:Cancel() end)
                end
                local arr = (type(self.SpinArray) == "function" and self.SpinArray()) or nil
                local targetIdx = (type(arr) == "table" and #arr > 0) and #arr or nil
                if self.SpinIndexIntValue and targetIdx then
                    self.SpinTween = TweenService:Create(self.SpinIndexIntValue, fastSkipTweenInfo, {
                        Value = targetIdx
                    })
                    self.SpinTween:Play()
                elseif type(ctrl.__vblOrigSkip) == "function" then
                    return withNormalIdentity(ctrl.__vblOrigSkip, self, ...)
                end
            end
        end
    end)
end

hookControllerSkip(StyleController, StylesScreenState, "Style")
hookControllerSkip(AbilityController, AbilitiesScreenState, "Ability")

if MonetizationService and type(MonetizationService.RequestPurchaseName) == "function" then
    MonetizationService.__vblOrigRequestPurchaseName = MonetizationService.__vblOrigRequestPurchaseName or MonetizationService.RequestPurchaseName
    local origReq = MonetizationService.__vblOrigRequestPurchaseName
    MonetizationService.RequestPurchaseName = function(self, productName, ...)
        local nameStr = tostring(productName or "")
        if nameStr == "StyleSkip" or nameStr == "AbilitySkip" or nameStr:find("Skip") then
            unlockSkipSpinGamepass()
            if StyleController and type(StyleController.Skip) == "function" then
                pcall(StyleController.Skip, StyleController)
            end
            if AbilityController and type(AbilityController.Skip) == "function" then
                pcall(AbilityController.Skip, AbilityController)
            end
            return
        end
        return origReq(self, productName, ...)
    end
end

-- ============================================================================
-- AUTO SPIN FOR TSH (TIMESKIP HINTO) - keeps rolling until TSH is obtained
-- ============================================================================
local scriptRunToken = os.clock()
_G.__YDX_VBL_SkipSpinToken = scriptRunToken

-- The catalog entry is Id="TimeskipShoyo", DisplayName="Timeskip Hinto",
-- OldDisplayName="Timeskip Hinoto". All aliases are accepted so the loop
-- never stops on a different style name/spelling.
local TARGET_STYLES = {
    tsh = true,
    timeskipshoyo = true,
    timeskiphinto = true,
    timeskiphinoto = true,
    timeskiphinata = true,
    timeskipshoyo1 = true,
}

local function targetKey(value)
    if type(value) ~= "string" then return "" end
    return value:lower():gsub("[^%w]", "")
end

local function isTargetStyle(styleIdOrName)
    if type(styleIdOrName) ~= "string" or styleIdOrName == "" then
        return false
    end
    if TARGET_STYLES[targetKey(styleIdOrName)] then
        return true
    end
    if StyleContent and type(StyleContent.Get) == "function" then
        local ok, st = pcall(withNormalIdentity, StyleContent.Get, StyleContent, styleIdOrName)
        if ok and type(st) == "table" then
            if type(st.Id) == "string" and TARGET_STYLES[targetKey(st.Id)] then
                return true
            end
            if type(st.DisplayName) == "string" and TARGET_STYLES[targetKey(st.DisplayName)] then
                return true
            end
            if type(st.OldDisplayName) == "string" and TARGET_STYLES[targetKey(st.OldDisplayName)] then
                return true
            end
        end
    end
    return false
end

local function findStyleServiceRF(rfName)
    local rf = nil
    pcall(function()
        local idx = ReplicatedStorage:FindFirstChild("Packages")
            and ReplicatedStorage.Packages:FindFirstChild("_Index")
        if idx then
            for _, child in ipairs(idx:GetChildren()) do
                if child.Name:lower():find("knit") and child:FindFirstChild("knit") then
                    local services = child.knit:FindFirstChild("Services")
                    local ss = services and services:FindFirstChild("StyleService")
                    local rfFolder = ss and ss:FindFirstChild("RF")
                    if rfFolder and rfFolder:FindFirstChild(rfName) then
                        rf = rfFolder[rfName]
                        break
                    end
                end
            end
        end
    end)
    return rf
end

local RollRF = findStyleServiceRF("Roll")
local ToggleLockSlotRF = findStyleServiceRF("ToggleLockSlot")

local function getCurrentActiveSlot()
    if StyleController and type(StyleController.CurrentStyleSlot) == "function" then
        local ok, slot = pcall(StyleController.CurrentStyleSlot)
        if ok and type(slot) == "number" then
            return slot
        end
    end
    return 1
end

local function isSlotCurrentlyLocked(slotIdx)
    if StyleController and type(StyleController.LockedSlots) == "function" then
        local ok, locks = pcall(StyleController.LockedSlots)
        if ok and type(locks) == "table" then
            return locks[slotIdx] == true
        end
    end
    return false
end

local function getEquippedStyleInSlot(slotIdx)
    if StyleController then
        if type(StyleController.GetPendingStyleData) == "function" then
            local okP, pData = pcall(StyleController.GetPendingStyleData, StyleController)
            if okP and type(pData) == "table" and (pData.Id or pData.DisplayName) then
                if isTargetStyle(pData.Id) or isTargetStyle(pData.DisplayName) or isTargetStyle(pData.OldDisplayName) then
                    return pData.DisplayName or pData.Id
                end
            end
        end
        if type(StyleController.Styles) == "function" then
            local okS, styles = pcall(StyleController.Styles)
            if okS and type(styles) == "table" and type(styles[slotIdx]) == "string" then
                return styles[slotIdx]
            end
        end
    end
    return nil
end

local function lockActiveSlotImmediately(slotIdx)
    if isSlotCurrentlyLocked(slotIdx) then
        return true
    end
    if ToggleLockSlotRF and ToggleLockSlotRF:IsA("RemoteFunction") then
        pcall(function()
            ToggleLockSlotRF:InvokeServer(slotIdx)
        end)
        return true
    end
    pcall(function()
        local ss = Knit.GetService("StyleService")
        if ss and type(ss.ToggleLockSlot) == "function" then
            ss:ToggleLockSlot(slotIdx)
        end
    end)
    return true
end

local autoSpinActive = false

if toastContainers[1] and toastContainers[1].Gui then
    local sg = toastContainers[1].Gui

    local panel = Instance.new("Frame")
    panel.Name = "AutoSpinPanel"
    panel.Size = UDim2.new(0, 220, 0, 56)
    panel.Position = UDim2.new(0, 20, 1, -135)
    panel.BackgroundColor3 = Color3.fromRGB(16, 17, 23)
    panel.BackgroundTransparency = 0.04
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.ZIndex = 200
    panel.Parent = sg

    local pCorner = Instance.new("UICorner")
    pCorner.CornerRadius = UDim.new(0, 12)
    pCorner.Parent = panel

    local pStroke = Instance.new("UIStroke")
    pStroke.Color = Color3.fromRGB(48, 52, 68)
    pStroke.Thickness = 1.5
    pStroke.Parent = panel

    local btn = Instance.new("TextButton")
    btn.Name = "ToggleBtn"
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.ZIndex = 202
    btn.Parent = panel

    local titleLbl = Instance.new("TextLabel")
    titleLbl.Size = UDim2.new(1, -24, 0, 22)
    titleLbl.Position = UDim2.new(0, 14, 0, 8)
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = Enum.Font.GothamBold
    titleLbl.Text = "Auto Spin: OFF [TSH (Timeskip Hinto)]"
    titleLbl.TextColor3 = Color3.fromRGB(245, 247, 252)
    titleLbl.TextSize = 13
    titleLbl.TextXAlignment = Enum.TextXAlignment.Left
    titleLbl.ZIndex = 201
    titleLbl.Parent = panel

    local subLbl = Instance.new("TextLabel")
    subLbl.Size = UDim2.new(1, -24, 0, 18)
    subLbl.Position = UDim2.new(0, 14, 0, 30)
    subLbl.BackgroundTransparency = 1
    subLbl.Font = Enum.Font.GothamMedium
    subLbl.Text = "Target: TSH (TIMESKIP HINTO) (0.4s)"
    subLbl.TextColor3 = Color3.fromRGB(150, 156, 170)
    subLbl.TextSize = 11
    subLbl.TextXAlignment = Enum.TextXAlignment.Left
    subLbl.ZIndex = 201
    subLbl.Parent = panel

    do
        local UserInputService = game:GetService("UserInputService")
        local dragging, dragInput, dragStart, startPos
        btn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton2 then
                dragging = true
                dragStart = input.Position
                startPos = panel.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        btn.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                dragInput = input
            end
        end)
        trackConn(UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end))
    end

    local function updateAutoSpinUI(statusText, accentCol)
        if autoSpinActive then
            titleLbl.Text = "Auto Spin: ON [TSH (Timeskip Hinto)]"
            titleLbl.TextColor3 = Color3.fromRGB(80, 255, 150)
            pStroke.Color = Color3.fromRGB(80, 255, 150)
        else
            titleLbl.Text = "Auto Spin: OFF [TSH (Timeskip Hinto)]"
            titleLbl.TextColor3 = Color3.fromRGB(245, 247, 252)
            pStroke.Color = Color3.fromRGB(48, 52, 68)
        end
        if statusText then
            subLbl.Text = statusText
        else
            subLbl.Text = "Target: TSH (TIMESKIP HINTO) (0.4s)"
        end
        subLbl.TextColor3 = accentCol or (autoSpinActive and Color3.fromRGB(190, 235, 210) or Color3.fromRGB(150, 156, 170))
    end

    updateAutoSpinUI()

    local function stopAutoSpin(reason, toastTitle, toastSub, toastCol)
        autoSpinActive = false
        updateAutoSpinUI(reason, toastCol)
        if toastTitle then
            spawnBottomRightToast(toastTitle, toastSub or "AUTO SPIN STOPPED", toastCol or Color3.fromRGB(150, 156, 170), 6.5)
        end
    end

    local function runAutoSpinLoop()
        task.spawn(function()
            while autoSpinActive and _G.__YDX_VBL_SkipSpinToken == scriptRunToken do
                local slotIdx = getCurrentActiveSlot()

                if isSlotCurrentlyLocked(slotIdx) then
                    stopAutoSpin("Slot " .. tostring(slotIdx) .. " ja esta LOCKED!", "Auto Spin", "SLOT " .. tostring(slotIdx) .. " LOCKED", Color3.fromRGB(255, 195, 60))
                    break
                end

                local currentStyle = getEquippedStyleInSlot(slotIdx)
                if currentStyle and isTargetStyle(currentStyle) then
                    lockActiveSlotImmediately(slotIdx)
                    local dName, rName, rCol = resolveSpinItemDetails("Style", currentStyle)
                    stopAutoSpin("PEGOU: " .. dName .. " (Slot Locked!)", dName, "TARGET HIT!  |  SLOT " .. tostring(slotIdx) .. " LOCKED", rCol)
                    break
                end

                local luckyCount = (StyleController and type(StyleController.LuckySpins) == "function" and tonumber(StyleController.LuckySpins())) or 0
                local normalCount = (StyleController and type(StyleController.Spins) == "function" and tonumber(StyleController.Spins())) or 0
                local useLucky = false

                if luckyCount > 0 then
                    useLucky = true
                elseif normalCount > 0 then
                    useLucky = false
                else
                    stopAutoSpin("Sem spins restantes (0 Lucky / 0 Normal)", "Auto Spin", "OUT OF SPINS", Color3.fromRGB(255, 95, 95))
                    break
                end

                updateAutoSpinUI(string.format("Girando Slot %d (%s)...", slotIdx, useLucky and ("Lucky: " .. luckyCount) or ("Normal: " .. normalCount)))

                RollRF = RollRF or findStyleServiceRF("Roll")
                if not RollRF then
                    stopAutoSpin("Erro: StyleService.RF.Roll nao encontrado", "Auto Spin", "RF NOT FOUND", Color3.fromRGB(255, 95, 95))
                    break
                end

                local okInvoke, r1, r2 = pcall(function()
                    return RollRF:InvokeServer(useLucky)
                end)

                if not autoSpinActive then
                    break
                end

                local rollArr = (type(r1) == "table" and r1) or (type(r2) == "table" and r2) or nil
                if not okInvoke or type(rollArr) ~= "table" or #rollArr == 0 then
                    stopAutoSpin("Spin recusado pelo servidor (verifique slot/spins)", "Auto Spin", "STOPPED", Color3.fromRGB(255, 140, 80))
                    break
                end

                local finalId = rollArr[#rollArr]
                local dName, rName, rCol = resolveSpinItemDetails("Style", finalId)
                lastShownRollRef.Style = rollArr

                local subLine = string.format("%s  |  %s", rName, useLucky and "LUCKY SPIN" or "NORMAL SPIN")
                spawnBottomRightToast(dName, subLine, rCol, 3.5)

                if isTargetStyle(finalId) or isTargetStyle(dName) then
                    autoSpinActive = false
                    lockActiveSlotImmediately(slotIdx)
                    updateAutoSpinUI("PEGOU " .. dName:upper() .. "! SLOT " .. tostring(slotIdx) .. " LOCKED!", Color3.fromRGB(80, 255, 150))
                    spawnBottomRightToast(
                        dName .. " OBTIDO!",
                        "SLOT " .. tostring(slotIdx) .. " BLOQUEADO AUTOMATICAMENTE!",
                        Color3.fromRGB(80, 255, 150),
                        10.0
                    )
                    break
                end

                local waited = 0
                while waited < 0.4 and autoSpinActive do
                    local step = task.wait(0.05)
                    waited = waited + (step or 0.05)
                end
            end
        end)
    end

    btn.MouseButton1Click:Connect(function()
        autoSpinActive = not autoSpinActive
        if autoSpinActive then
            updateAutoSpinUI("Iniciando Auto Spin (TSH / Timeskip Hinto)...")
            spawnBottomRightToast("Auto Spin", "ENABLED (Target: Koruto / Yogan)", Color3.fromRGB(80, 255, 150), 3.5)
            runAutoSpinLoop()
        else
            updateAutoSpinUI("Auto Spin pausado pelo usuario")
            spawnBottomRightToast("Auto Spin", "DISABLED", Color3.fromRGB(150, 156, 170), 3.5)
        end
    end)
end

_G.YDX_VBL_SkipSpinCleanup = function()
    autoSpinActive = false
    _G.__YDX_VBL_SkipSpinToken = nil
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    for _, container in ipairs(toastContainers) do
        pcall(function()
            if container.Gui and container.Gui.Parent then
                container.Gui:Destroy()
            end
        end)
    end
end

print("[YDX Free Skip Spin + Auto Spin (TSH (Timeskip Hinto))] Loaded!")
