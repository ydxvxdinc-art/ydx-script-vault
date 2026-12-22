-- ============================================================================
-- yDx // UGC GAME SUITE (place 77455314188256)
-- Auto-train 2x / no-cooldown / unlock-all / auto-roll / traits / claims
-- Every action is a remote call exactly like the real client sends.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_UGC_CLEANUP) == "function" then pcall(GENV.__YDX_UGC_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local Remote = RS:WaitForChild("Remotes")
local function R(name)
    local r = Remote:FindFirstChild(name)
    return r
end

local STATE = {
    alive = true,
    autoTrain = false,
    auto2x = false,
    noCooldown = false,
    unlockAll = false,
    autoRoll = false,
    rollDelay = 0.5,
    autoClaims = false,
    interval = 0.1,
    lastRep = 0,
    last2x = 0,
    lastRoll = 0,
    lastClaim = 0,
    lastCd = 0,
    conns = {},
    done = {},
    status = "idle",
}

local CONFIG_SAVE = "ydx_ugc_suite_config.json"
local function save()
    if type(writefile) ~= "function" then return end
    pcall(function()
        writefile(CONFIG_SAVE, game:GetService("HttpService"):JSONEncode({
            autoTrain = STATE.autoTrain, auto2x = STATE.auto2x,
            noCooldown = STATE.noCooldown, unlockAll = STATE.unlockAll,
            autoRoll = STATE.autoRoll, rollDelay = STATE.rollDelay,
            autoClaims = STATE.autoClaims,
        }))
    end)
end
pcall(function()
    if type(isfile) == "function" and isfile(CONFIG_SAVE) and type(readfile) == "function" then
        local d = game:GetService("HttpService"):JSONDecode(readfile(CONFIG_SAVE))
        if type(d) == "table" then
            for _, k in ipairs({ "autoTrain", "auto2x", "noCooldown", "unlockAll", "autoRoll", "autoClaims" }) do
                if type(d[k]) == "boolean" then STATE[k] = d[k] end
            end
            if type(d.rollDelay) == "number" then STATE.rollDelay = math.clamp(d.rollDelay, 0.1, 5) end
        end
    end
end)

local function callF(name, ...)
    local args = table.pack(...)
    local r = R(name)
    if not (r and r:IsA("RemoteFunction")) then return nil end
    local ok, res = pcall(function() return r:InvokeServer(table.unpack(args, 1, args.n)) end)
    if ok then return res end
    return nil
end
local function fireE(name, ...)
    local args = table.pack(...)
    local r = R(name)
    if not (r and r:IsA("RemoteEvent")) then return false end
    local ok = pcall(function() r:FireServer(table.unpack(args, 1, args.n)) end)
    return ok
end

-- 1. Auto-train: client fires TrainRep(timestamp) each RepTime.
local function doRep()
    local now = os.clock()
    if now - STATE.lastRep < STATE.interval then return end
    STATE.lastRep = now
    -- client passes os.clock() as u94; server uses it as rep timing key
    fireE("TrainRep", now)
end

-- 2. Auto 2x: claim the free boost offer when the server sends Id.
local pendingBoostId = nil
local boostConn = nil
pcall(function()
    local offer = R("TrainBoostOffer")
    if offer then
        boostConn = offer.OnClientEvent:Connect(function(p)
            if type(p) == "table" and type(p.Id) == "number" then
                pendingBoostId = p.Id
            end
        end)
        table.insert(STATE.conns, boostConn)
    end
end)
local function claim2x()
    if not pendingBoostId then return end
    local now = os.clock()
    if now - STATE.last2x < 0.5 then return end
    STATE.last2x = now
    fireE("TrainBoostClaim", pendingBoostId)
    pendingBoostId = nil
end

-- 3. No cooldown: zero the REAL local cooldown tables.
-- u92 (weapons) and u205 (fist) are private upvalues holding os.clock()+cd.
-- CooldownShifted only ADDS cooldown (decreases are ignored), so setting it to
-- 0 did nothing. The tables are located once through the GC and cleared.
local cdTables = {}
local lastCdScan = 0
local function scanCooldownTables()
    if type(getgc) ~= "function" or type(getupvalue) ~= "function" then return end
    local ids = { Haki = true, Storm = true, Strike = true }
    local okW, WC = pcall(function()
        return require(RS.Shared:WaitForChild("WeaponConfig"))
    end)
    if okW and type(WC) == "table" and type(WC.AbilityById) == "table" then
        for id in pairs(WC.AbilityById) do ids[id] = true end
    end
    local okF, FC = pcall(function()
        return require(RS.Shared:WaitForChild("FistSkillConfig"))
    end)
    if okF and type(FC) == "table" and type(FC.ById) == "table" then
        for id in pairs(FC.ById) do ids[id] = true end
    end
    local gc = getgc(true)
    for _, f in ipairs(gc) do
        if type(f) == "function" then
            for i = 1, 16 do
                local ok, val = pcall(getupvalue, f, i)
                if not ok or val == nil then break end
                if type(val) == "table" and not cdTables[val] then
                    local hits, total, allNum = 0, 0, true
                    for k, vv in pairs(val) do
                        total = total + 1
                        if type(vv) ~= "number" then allNum = false end
                        if type(k) == "string" and ids[k] then hits = hits + 1 end
                    end
                    if allNum and hits >= 2 and total <= 40 then
                        cdTables[val] = true
                    end
                end
            end
        end
    end
end
local function clearCooldowns()
    local now = os.clock()
    if now - STATE.lastCd < 0.1 then return end
    STATE.lastCd = now
    if now - lastCdScan > 3 then
        lastCdScan = now
        pcall(scanCooldownTables)
    end
    for t in pairs(cdTables) do
        for k in pairs(t) do t[k] = 0 end
    end
    -- server-time ready gates: keep them behind GetServerTimeNow()
    for _, a in ipairs({ "CannonReadyAt", "TurretReadyAt", "SukunaOpenReady", "SukunaDomainReady" }) do
        if LP:GetAttribute(a) then LP:SetAttribute(a, 0) end
    end
    -- silent ability locks: Gojo blocks EVERY skill while GojoRushUntil > server
    -- time; SukunaBusy does the same. Server keeps rewriting them, so clear often.
    for _, a in ipairs({ "GojoRushUntil", "SukunaBusy", "GojoDomainReady" }) do
        if LP:GetAttribute(a) then LP:SetAttribute(a, 0) end
    end
    local ch = LP.Character
    if ch then
        for _, a in ipairs({ "FistBusy", "FistAt", "WeaponBusy", "DashReadyAt" }) do
            if ch:GetAttribute(a) then ch:SetAttribute(a, 0) end
        end
    end
end

-- 4. Unlock all: buy every upgrade node / shop item / weapon once, then rebirth.
local function unlockTick()
    if STATE.done.unlock then return end
    STATE.done.unlock = true
    task.spawn(function()
        -- upgrade nodes: UpgradeAction("Buy", Node.Id)
        local okU, UpgradeConfig = pcall(function()
            return require(RS.Shared:WaitForChild("UpgradeConfig"))
        end)
        if okU and type(UpgradeConfig) == "table" then
            local ids = {}
            if type(UpgradeConfig.Branches) == "table" then
                for _, branch in pairs(UpgradeConfig.Branches) do
                    if type(branch) == "table" and type(branch.Nodes) == "table" then
                        for _, n in pairs(branch.Nodes) do
                            if type(n) == "table" and n.Id then table.insert(ids, n.Id) end
                        end
                    end
                end
            end
            for _, id in ipairs(UpgradeConfig.WeaponIds or {}) do table.insert(ids, "W_" .. id) end
            for _, id in ipairs(ids) do
                callF("UpgradeAction", "Buy", id)
                task.wait(0.08)
            end
        end
        -- Shop items: ONLY free/in-game-currency items. NEVER touch anything
        -- with Robux / ProductId / PassId - those open real purchase prompts.
        local okS, ShopConfig = pcall(function()
            return require(RS.Shared:WaitForChild("ShopConfig"))
        end)
        local function isRobuxItem(item)
            if type(item) ~= "table" then return false end
            if type(item.Robux) == "number" and item.Robux > 0 then return true end
            if type(item.ProductId) == "number" and item.ProductId ~= 0 then return true end
            if type(item.PassId) == "number" and item.PassId ~= 0 then return true end
            if type(item.Id) == "string" and item.Id:find("Unlock") then return true end
            return false
        end
        if okS and type(ShopConfig) == "table" then
            for id, item in pairs(type(ShopConfig.ById) == "table" and ShopConfig.ById or {}) do
                if not isRobuxItem(item) then
                    callF("ShopAction", "Buy", id)
                    task.wait(0.08)
                end
            end
        end
        local okW, WeaponConfig = pcall(function()
            return require(RS.Shared:WaitForChild("WeaponConfig"))
        end)
        if okW and type(WeaponConfig) == "table" then
            for id in pairs(type(WeaponConfig.ById) == "table" and WeaponConfig.ById or {}) do
                callF("ShopAction", "BuyWeapon", id)
                task.wait(0.08)
            end
        end
        -- rebirth as many times as the server allows
        for _ = 1, 50 do
            local res = callF("RebirthAction", "Rebirth")
            if type(res) == "table" and res.Ok then task.wait(0.1) else break end
        end
        STATE.status = "unlock-all done"
    end)
end

-- 5. Auto-roll: RollAction is a RemoteFunction; signature needs a live test.
local function rollTick()
    local now = os.clock()
    if now - STATE.lastRoll < STATE.rollDelay then return end
    STATE.lastRoll = now
    -- Try the most likely signature used by this game's roll UI.
    local res = callF("RollAction", "Roll")
    if type(res) == "table" and res.Ok then
        STATE.status = "rolled ok"
    else
        STATE.done.rollFail = true
    end
end

-- 6. Claims: achievements / rewards / infinite / candy / titles.
local function claimsTick()
    local now = os.clock()
    if now - STATE.lastClaim < 0.5 then return end
    STATE.lastClaim = now
    local okA, AchievementConfig = pcall(function()
        return require(RS.Shared:WaitForChild("AchievementConfig"))
    end)
    if okA and type(AchievementConfig) == "table" then
        for id in pairs(type(AchievementConfig.ById) == "table" and AchievementConfig.ById or {}) do
            callF("AchievementClaim", tostring(id))
        end
    end
    callF("RewardAction", "ClaimAll")
    fireE("InfiniteAction", "Claim")
    callF("CandyShopAction", "ClaimAll")
    callF("TitleAction", "ClaimAll")
end

-- Main loop
table.insert(STATE.conns, RunService.Heartbeat:Connect(function()
    if not STATE.alive then return end
    if STATE.autoTrain then doRep() end
    if STATE.auto2x then claim2x() end
    if STATE.noCooldown then clearCooldowns() end
    if STATE.unlockAll then unlockTick() end
    if STATE.autoRoll and not STATE.done.rollFail then rollTick() end
    if STATE.autoClaims then claimsTick() end
end))

-- ============================================================================
-- ============================================================================
-- ORBITAL COMMAND DECK - native Roblox GUI for the UGC suite.
-- Direction: cold graphite console, amber command accents, cyan telemetry.
-- One strong idea: a ship's control deck, not a generic settings panel.
-- Every callback, CFG/STATE write and cleanup path is preserved.
-- ============================================================================
local TweenService = game:GetService("TweenService")
local C = {
    Ink      = Color3.fromRGB(10, 14, 18),
    Panel    = Color3.fromRGB(17, 23, 29),
    Raised   = Color3.fromRGB(24, 32, 40),
    Track    = Color3.fromRGB(7, 10, 13),
    Line     = Color3.fromRGB(44, 58, 68),
    Edge     = Color3.fromRGB(78, 98, 110),
    Chalk    = Color3.fromRGB(236, 244, 247),
    Ash      = Color3.fromRGB(166, 183, 192),
    Amber    = Color3.fromRGB(245, 166, 35),
    Cyan     = Color3.fromRGB(53, 214, 232),
    Green    = Color3.fromRGB(64, 226, 138),
    Red      = Color3.fromRGB(240, 96, 92),
    KnobOff  = Color3.fromRGB(86, 100, 110),
}
local TWEEN_FAST = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_UI   = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local guiParent = nil
pcall(function() if type(gethui) == "function" then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end

local sg = Instance.new("ScreenGui")
sg.Name = "YDX_UGC_Suite"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function() local old = p:FindFirstChild("YDX_UGC_Suite"); if old then old:Destroy() end end)
end
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(348, 0)
main.AutomaticSize = Enum.AutomaticSize.Y
main.AnchorPoint = Vector2.new(0, 0.5)
main.Position = UDim2.new(0, 22, 0.5, 0)
main.BackgroundColor3 = C.Ink
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = C.Edge
mainStroke.Thickness = 1
local mainScale = Instance.new("UIScale", main)
mainScale.Scale = 0.96

local rootList = Instance.new("UIListLayout", main)
rootList.SortOrder = Enum.SortOrder.LayoutOrder
rootList.Padding = UDim.new(0, 0)

-- ---------------- Header ----------------
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 56)
header.BackgroundTransparency = 1
header.BorderSizePixel = 0
header.LayoutOrder = 1
header.Parent = main

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.Position = UDim2.fromOffset(14, 13)
dot.BackgroundColor3 = C.Amber
dot.BorderSizePixel = 0
dot.Parent = header
Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 0, 20)
title.Position = UDim2.fromOffset(28, 6)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Oswald
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = C.Chalk
title.Text = "UGC COMMAND DECK"
title.Parent = header

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(1, -120, 0, 13)
sub.Position = UDim2.fromOffset(28, 27)
sub.BackgroundTransparency = 1
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.TextColor3 = C.Ash
sub.Text = "YT. // AUTOMATION SUITE"
sub.Parent = header

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.fromOffset(24, 24)
toggleBtn.Position = UDim2.new(1, -34, 0, 8)
toggleBtn.BackgroundColor3 = C.Panel
toggleBtn.AutoButtonColor = false
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = C.Chalk
toggleBtn.Text = "-"
toggleBtn.Parent = header
Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 5)

local headerRule = Instance.new("Frame")
headerRule.Size = UDim2.new(1, -20, 0, 1)
headerRule.Position = UDim2.new(0, 10, 1, -1)
headerRule.BackgroundColor3 = C.Line
headerRule.BorderSizePixel = 0
headerRule.Parent = header

-- Live status strip
local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "Status"
statusLbl.Size = UDim2.new(1, -28, 0, 14)
statusLbl.Position = UDim2.fromOffset(14, 43)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.TextColor3 = C.Cyan
statusLbl.Text = "STATUS: IDLE"
statusLbl.Parent = header

-- ---------------- Content ----------------
local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 0, 0)
content.AutomaticSize = Enum.AutomaticSize.Y
content.BackgroundTransparency = 1
content.LayoutOrder = 2
content.Parent = main
local contentPad = Instance.new("UIPadding", content)
contentPad.PaddingLeft = UDim.new(0, 10)
contentPad.PaddingRight = UDim.new(0, 10)
contentPad.PaddingTop = UDim.new(0, 10)
contentPad.PaddingBottom = UDim.new(0, 10)
local contentList = Instance.new("UIListLayout", content)
contentList.SortOrder = Enum.SortOrder.LayoutOrder
contentList.Padding = UDim.new(0, 8)

-- Telemetry readout card
local readout
do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 58)
    card.BackgroundColor3 = C.Panel
    card.BorderSizePixel = 0
    card.LayoutOrder = 1
    card.Parent = content
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 7)
    local cs = Instance.new("UIStroke", card)
    cs.Color = C.Line
    cs.Thickness = 1
    local pad = Instance.new("UIPadding", card)
    pad.PaddingLeft = UDim.new(0, 12)
    pad.PaddingRight = UDim.new(0, 12)
    pad.PaddingTop = UDim.new(0, 8)

    local cap = Instance.new("TextLabel")
    cap.Size = UDim2.new(1, 0, 0, 12)
    cap.BackgroundTransparency = 1
    cap.Font = Enum.Font.GothamBold
    cap.TextSize = 9
    cap.TextXAlignment = Enum.TextXAlignment.Left
    cap.TextColor3 = C.Ash
    cap.Text = "SYSTEM TELEMETRY"
    cap.Parent = card

    readout = Instance.new("TextLabel")
    readout.Size = UDim2.new(1, 0, 0, 18)
    readout.Position = UDim2.fromOffset(0, 14)
    readout.BackgroundTransparency = 1
    readout.Font = Enum.Font.Oswald
    readout.TextSize = 16
    readout.TextXAlignment = Enum.TextXAlignment.Left
    readout.TextColor3 = C.Chalk
    readout.Text = "ALL SYSTEMS STANDBY"
    readout.Parent = card

    local barTrack = Instance.new("Frame")
    barTrack.Size = UDim2.new(1, 0, 0, 4)
    barTrack.Position = UDim2.new(0, 0, 1, -10)
    barTrack.BackgroundColor3 = C.Track
    barTrack.BorderSizePixel = 0
    barTrack.Parent = card
    Instance.new("UICorner", barTrack).CornerRadius = UDim.new(1, 0)
    local barFill = Instance.new("Frame")
    barFill.Size = UDim2.new(0.12, 0, 1, 0)
    barFill.BackgroundColor3 = C.Amber
    barFill.BorderSizePixel = 0
    barFill.Parent = barTrack
    Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)
end

-- Segmented tabs
local TAB_ORDER = { "AUTO", "COMBAT", "SYS" }
local Tabs = {}
local Pages = {}
local ActiveTab = "AUTO"

local tabRail = Instance.new("Frame")
tabRail.Size = UDim2.new(1, 0, 0, 30)
tabRail.BackgroundColor3 = C.Track
tabRail.BorderSizePixel = 0
tabRail.LayoutOrder = 2
tabRail.Parent = content
Instance.new("UICorner", tabRail).CornerRadius = UDim.new(0, 6)
local tabsStroke = Instance.new("UIStroke", tabRail)
tabsStroke.Color = C.Line
tabsStroke.Thickness = 1

local pill = Instance.new("Frame")
pill.Size = UDim2.new(1 / #TAB_ORDER, -6, 1, -6)
pill.Position = UDim2.new(0, 3, 0, 3)
pill.BackgroundColor3 = C.Raised
pill.BorderSizePixel = 0
pill.ZIndex = 1
pill.Parent = tabRail
Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 4)
local pillStroke = Instance.new("UIStroke", pill)
pillStroke.Color = C.Edge
pillStroke.Thickness = 1

local pagesContainer = Instance.new("Frame")
pagesContainer.Size = UDim2.new(1, 0, 0, 0)
pagesContainer.AutomaticSize = Enum.AutomaticSize.Y
pagesContainer.BackgroundTransparency = 1
pagesContainer.LayoutOrder = 3
pagesContainer.Parent = content

local function makePage(name)
    local p = Instance.new("Frame")
    p.Size = UDim2.new(1, 0, 0, 0)
    p.AutomaticSize = Enum.AutomaticSize.Y
    p.BackgroundTransparency = 1
    p.Visible = (name == ActiveTab)
    p.Parent = pagesContainer
    local l = Instance.new("UIListLayout", p)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Padding = UDim.new(0, 6)
    Pages[name] = p
    return p
end

local function selectTab(name, instant)
    ActiveTab = name
    local idx = table.find(TAB_ORDER, name) or 1
    for tName, btn in pairs(Tabs) do
        local active = (tName == name)
        btn.TextColor3 = active and C.Chalk or C.Ash
        btn.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
    end
    for pName, page in pairs(Pages) do page.Visible = (pName == name) end
    local target = UDim2.new((idx - 1) / #TAB_ORDER, 3, 0, 3)
    if instant then pill.Position = target else
        TweenService:Create(pill, TWEEN_UI, { Position = target }):Play()
    end
end

for idx, name in ipairs(TAB_ORDER) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1 / #TAB_ORDER, 0, 1, 0)
    btn.Position = UDim2.new((idx - 1) / #TAB_ORDER, 0, 0, 0)
    btn.BackgroundTransparency = 1
    btn.AutoButtonColor = false
    btn.ZIndex = 2
    btn.TextSize = 10
    btn.Text = name
    btn.Parent = tabRail
    Tabs[name] = btn
    makePage(name)
    btn.Activated:Connect(function() selectTab(name, false) end)
end
selectTab("AUTO", true)

local function sectionLabel(parent, text, order)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 18)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 10
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextColor3 = C.Amber
    l.Text = text
    l.LayoutOrder = order
    l.Parent = parent
    return l
end

local toggleRefs = {}
local function addToggle(parent, text, key, order, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 38)
    row.BackgroundColor3 = C.Panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -56, 1, 0)
    lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = C.Chalk
    lbl.Text = text
    lbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.fromOffset(38, 20)
    track.Position = UDim2.new(1, -46, 0.5, -10)
    track.BorderSizePixel = 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.BorderSizePixel = 0
    knob.BackgroundColor3 = C.Chalk
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local on = STATE[key]
        track.BackgroundColor3 = on and C.Green or C.KnobOff
        knob.Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
    end
    refresh()
    toggleRefs[key] = refresh

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.Activated:Connect(function()
        STATE[key] = not STATE[key]
        refresh()
        save()
        if onChange then onChange(STATE[key]) end
    end)
end

local function addSlider(parent, text, key, minV, maxV, step, order)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 44)
    row.BackgroundColor3 = C.Panel
    row.BorderSizePixel = 0
    row.LayoutOrder = order
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 16)
    lbl.Position = UDim2.fromOffset(10, 3)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextColor3 = C.Chalk
    lbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.fromOffset(10, 28)
    track.BackgroundColor3 = C.Track
    track.BorderSizePixel = 0
    track.Parent = row
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.Cyan
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local function refresh()
        local v = STATE[key]
        lbl.Text = string.format("%s  /  %.1fs", text, v)
        fill.Size = UDim2.new(math.clamp((v - minV) / (maxV - minV), 0, 1), 0, 1, 0)
    end
    refresh()

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.MouseButton1Down:Connect(function()
        local conn
        conn = RunService.RenderStepped:Connect(function()
            local ok, m = pcall(function() return UIS:GetMouseLocation().X end)
            if not ok then return end
            local rel = math.clamp((m - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
            local v = minV + rel * (maxV - minV)
            v = math.floor(v / step + 0.5) * step
            STATE[key] = math.clamp(v, minV, maxV)
            refresh()
        end)
        local up
        up = UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                conn:Disconnect(); up:Disconnect(); save()
            end
        end)
        table.insert(STATE.conns, conn); table.insert(STATE.conns, up)
    end)
end

-- AUTO page
local pAuto = Pages.AUTO
sectionLabel(pAuto, "TRAINING", 1)
addToggle(pAuto, "Auto Train", "autoTrain", 2)
addToggle(pAuto, "Auto 2x Claim", "auto2x", 3)
sectionLabel(pAuto, "PROGRESSION", 4)
addToggle(pAuto, "Unlock All (safe)", "unlockAll", 5, function(b) if b then unlockTick() end end)
addToggle(pAuto, "Auto Claims", "autoClaims", 6)

-- COMBAT page
local pCombat = Pages.COMBAT
sectionLabel(pCombat, "COMBAT AUTOMATION", 1)
addToggle(pCombat, "No Cooldown", "noCooldown", 2)
addToggle(pCombat, "Auto Roll", "autoRoll", 3, function() STATE.done.rollFail = false end)
addSlider(pCombat, "Roll Delay", "rollDelay", 0.1, 5, 0.1, 4)

-- SYS page
local pSys = Pages.SYS
sectionLabel(pSys, "SYSTEM", 1)
do
    local info = Instance.new("TextLabel")
    info.Size = UDim2.new(1, 0, 0, 48)
    info.BackgroundTransparency = 1
    info.Font = Enum.Font.Gotham
    info.TextSize = 10
    info.TextWrapped = true
    info.TextXAlignment = Enum.TextXAlignment.Left
    info.TextColor3 = C.Ash
    info.Text = "All actions replay the real client remotes.\nRobux / ProductId / PassId items are never touched."
    info.LayoutOrder = 2
    info.Parent = pSys
end
do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.BackgroundColor3 = C.Raised
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.TextColor3 = C.Chalk
    btn.Text = "RESET STATUS"
    btn.LayoutOrder = 3
    btn.Parent = pSys
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    btn.Activated:Connect(function()
        STATE.status = "idle"
        STATE.done.rollFail = false
        STATE.Dirty = true
    end)
end

-- Draggable by header
local dragging, dragStart, posStart = false, nil, nil
title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = UIS:GetMouseLocation()
        posStart = main.Position
    end
end)
title.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

table.insert(STATE.conns, RunService.RenderStepped:Connect(function()
    if dragging and dragStart and posStart then
        local d = UIS:GetMouseLocation() - dragStart
        main.Position = posStart + UDim2.new(0, d.X, 0, d.Y)
    end
    statusLbl.Text = "STATUS: " .. string.upper(tostring(STATE.status))
    local active = 0
    for _, k in ipairs({ "autoTrain", "auto2x", "noCooldown", "unlockAll", "autoRoll", "autoClaims" }) do
        if STATE[k] then active = active + 1 end
    end
    readout.Text = active .. " / 6 MODULES ACTIVE"
    dot.BackgroundColor3 = active > 0 and C.Green or C.Amber
end))

toggleBtn.Activated:Connect(function()
    content.Visible = not content.Visible
    toggleBtn.Text = content.Visible and "-" or "+"
end)

TweenService:Create(mainScale, TWEEN_UI, { Scale = 1 }):Play()

GENV.__YDX_UGC_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    pcall(function() sg:Destroy() end)
end

print("[yDxHook | UGC Suite] Loaded. autoTrain=" .. tostring(STATE.autoTrain) .. " auto2x=" .. tostring(STATE.auto2x))
