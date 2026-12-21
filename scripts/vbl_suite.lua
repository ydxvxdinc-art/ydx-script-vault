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
        -- with Robux / ProductId / PassId — those open real purchase prompts.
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
-- NATIVE GUI (no external lib) — real GuiObjects, never a black Drawing box.
-- ============================================================================
local C = {
    bg      = Color3.fromRGB(9, 12, 20),
    panel   = Color3.fromRGB(18, 24, 38),
    row     = Color3.fromRGB(26, 34, 52),
    accent  = Color3.fromRGB(0, 229, 255),
    green   = Color3.fromRGB(43, 255, 136),
    text    = Color3.fromRGB(235, 242, 255),
    dim     = Color3.fromRGB(130, 145, 175),
}
local guiParent = nil
pcall(function() if type(gethui) == "function" then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end

local sg = Instance.new("ScreenGui")
sg.Name = "YDX_UGC_Suite"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 330, 0, 376)
main.Position = UDim2.new(0, 24, 0.5, -188)
main.BackgroundColor3 = C.bg
main.BorderSizePixel = 0
main.Parent = sg
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 10); corner.Parent = main
local stroke = Instance.new("UIStroke"); stroke.Color = C.accent; stroke.Thickness = 1; stroke.Transparency = 0.5; stroke.Parent = main

local title = Instance.new("TextLabel")
title.Text = "yDx  //  UGC SUITE"
title.Size = UDim2.new(1, -24, 0, 36)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextColor3 = C.accent
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "Status"
statusLbl.Size = UDim2.new(1, -24, 0, 18)
statusLbl.Position = UDim2.new(0, 12, 0, 34)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextColor3 = C.dim
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Text = "status: idle"
statusLbl.Parent = main

local list = Instance.new("Frame")
list.Size = UDim2.new(1, -24, 1, -70)
list.Position = UDim2.new(0, 12, 0, 60)
list.BackgroundTransparency = 1
list.Parent = main
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local function sectionLabel(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, 0, 0, 20)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 11
    l.TextColor3 = C.dim
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = list
    return l
end

local toggleRefs = {}
local function addToggle(text, key, onChange)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Parent = list
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = C.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Text = text
    lbl.Parent = row

    local box = Instance.new("TextLabel")
    box.Size = UDim2.new(0, 26, 0, 26)
    box.Position = UDim2.new(1, -32, 0.5, -13)
    box.Font = Enum.Font.GothamBold
    box.TextSize = 14
    box.BorderSizePixel = 0
    box.Parent = row
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 5); bc.Parent = box

    local function refresh()
        local on = STATE[key]
        box.Text = on and "ON" or "OFF"
        box.BackgroundColor3 = on and C.green or C.panel
        box.TextColor3 = on and C.bg or C.dim
    end
    refresh()
    toggleRefs[key] = refresh

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = row
    btn.MouseButton1Click:Connect(function()
        STATE[key] = not STATE[key]
        refresh()
        save()
        if onChange then onChange(STATE[key]) end
    end)
end

local function addSlider(text, key, minV, maxV, step)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 42)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Parent = list
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 6); rc.Parent = row
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 18)
    lbl.Position = UDim2.new(0, 10, 0, 2)
    lbl.BackgroundTransparency = 1
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = C.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 28)
    track.BackgroundColor3 = C.panel
    track.BorderSizePixel = 0
    track.Parent = row
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(1, 0); tc.Parent = track
    local fill = Instance.new("Frame")
    fill.BackgroundColor3 = C.accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = fill

    local function refresh()
        local v = STATE[key]
        lbl.Text = string.format("%s: %.1fs", text, v)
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

sectionLabel("AUTOMATION")
addToggle("Auto Train (TrainRep)", "autoTrain")
addToggle("Auto 2x Claim", "auto2x")
addToggle("No Cooldown", "noCooldown")
addToggle("Unlock All (safe items)", "unlockAll", function(b) if b then unlockTick() end end)
sectionLabel("ROLL / CLAIMS")
addToggle("Auto Roll", "autoRoll", function() STATE.done.rollFail = false end)
addSlider("Roll Delay", "rollDelay", 0.1, 5, 0.1)
addToggle("Auto Claims", "autoClaims")

-- draggable by title bar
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
    statusLbl.Text = "status: " .. tostring(STATE.status)
end))

GENV.__YDX_UGC_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    pcall(function() sg:Destroy() end)
end

print("[yDxHook | UGC Suite] Loaded. autoTrain=" .. tostring(STATE.autoTrain) .. " auto2x=" .. tostring(STATE.auto2x))
