-- ============================================================================
-- yDx // DESTROY PLANETS FOR POWERS! SUITE (place 77455314188256)
-- Auto-train 2x / no-cooldown / unlock-all / auto-roll / traits / claims
-- Every action is a remote call exactly like the real client sends.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_DPF_CLEANUP) == "function" then pcall(GENV.__YDX_DPF_CLEANUP) end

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

local CONFIG_SAVE = "ydx_dpf_suite_config.json"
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
-- ============================================================================
-- FLIGHT DECK - control suite for Destroy Planets for Powers!
-- Not a tab list: a vertical module dock + contextual detail panel + radar.
-- Palette: deep space navy, amber command, cyan telemetry.
-- Every STATE/CFG write, remote call and cleanup path is preserved.
-- ============================================================================
local TweenService = game:GetService("TweenService")

local P = {
    Void    = Color3.fromRGB(7, 10, 17),
    Hull    = Color3.fromRGB(14, 20, 33),
    Deck    = Color3.fromRGB(21, 29, 46),
    Slot    = Color3.fromRGB(28, 38, 58),
    Edge    = Color3.fromRGB(58, 78, 108),
    Ink     = Color3.fromRGB(235, 242, 252),
    Mute    = Color3.fromRGB(148, 166, 194),
    Amber   = Color3.fromRGB(255, 186, 62),
    Cyan    = Color3.fromRGB(64, 220, 240),
    Lime    = Color3.fromRGB(96, 240, 152),
    Coral   = Color3.fromRGB(255, 104, 108),
}
local T_FAST = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_UI   = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local guiParent = nil
pcall(function() if type(gethui) == "function" then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end

local sg = Instance.new("ScreenGui")
sg.Name = "YDX_DPF_Suite"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function() local o = p:FindFirstChild("YDX_DPF_Suite"); if o then o:Destroy() end end)
end
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(470, 342)
main.AnchorPoint = Vector2.new(0, 0.5)
main.Position = UDim2.new(0, 22, 0.5, 0)
main.BackgroundColor3 = P.Void
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = P.Edge
mainStroke.Thickness = 1
local mainScale = Instance.new("UIScale", main)
mainScale.Scale = 0.96

-- ===== Left dock: module tiles =====
local dock = Instance.new("Frame")
dock.Name = "Dock"
dock.Size = UDim2.new(0, 72, 1, 0)
dock.BackgroundColor3 = P.Hull
dock.BorderSizePixel = 0
dock.Parent = main

local brand = Instance.new("TextLabel")
brand.Size = UDim2.new(1, 0, 0, 46)
brand.BackgroundTransparency = 1
brand.Font = Enum.Font.Oswald
brand.TextSize = 22
brand.TextColor3 = P.Amber
brand.Text = "Y/"
brand.Parent = dock
local brandRule = Instance.new("Frame")
brandRule.Size = UDim2.new(1, -20, 0, 1)
brandRule.Position = UDim2.new(0, 10, 0, 46)
brandRule.BackgroundColor3 = P.Edge
brandRule.BorderSizePixel = 0
brandRule.Parent = dock

-- module definitions
local MODULES = {
    { key = "autoTrain",  glyph = "TR", name = "AUTO TRAIN",  desc = "Repete TrainRep no ritmo do servidor para subir Power sem clicar." },
    { key = "auto2x",     glyph = "2X", name = "AUTO 2x",     desc = "Resgata automaticamente a oferta de boost 2x do treino." },
    { key = "noCooldown", glyph = "CD", name = "NO COOLDOWN", desc = "Zera as tabelas privadas de cooldown e os locks de habilidade." },
    { key = "unlockAll",  glyph = "UN", name = "UNLOCK ALL",  desc = "Compra upgrades, itens e armas com moeda do jogo. Nunca toca em Robux." },
    { key = "autoRoll",   glyph = "RL", name = "AUTO ROLL",   desc = "Gira armas repetidamente respeitando o atraso configurado." },
    { key = "autoClaims", glyph = "CL", name = "AUTO CLAIMS", desc = "Coleta conquistas, recompensas, infinito, doces e titulos." },
}
local ORDER = { "autoTrain", "auto2x", "noCooldown", "unlockAll", "autoRoll", "autoClaims" }
local moduleButtons = {}
local moduleDots = {}
local selected = "autoTrain"

local tilesFrame = Instance.new("Frame")
tilesFrame.Size = UDim2.new(1, 0, 0, #MODULES * 44)
tilesFrame.Position = UDim2.fromOffset(0, 52)
tilesFrame.BackgroundTransparency = 1
tilesFrame.Parent = dock

for i, m in ipairs(MODULES) do
    local tile = Instance.new("TextButton")
    tile.Size = UDim2.new(1, -12, 0, 38)
    tile.Position = UDim2.fromOffset(6, (i - 1) * 44)
    tile.BackgroundColor3 = P.Slot
    tile.AutoButtonColor = false
    tile.Text = ""
    tile.Parent = tilesFrame
    Instance.new("UICorner", tile).CornerRadius = UDim.new(0, 6)
    local ts = Instance.new("UIStroke", tile)
    ts.Color = P.Edge
    ts.Thickness = 1

    local glyph = Instance.new("TextLabel")
    glyph.Size = UDim2.new(1, -22, 1, 0)
    glyph.Position = UDim2.fromOffset(4, 0)
    glyph.BackgroundTransparency = 1
    glyph.Font = Enum.Font.GothamBold
    glyph.TextSize = 12
    glyph.TextXAlignment = Enum.TextXAlignment.Center
    glyph.TextColor3 = P.Mute
    glyph.Text = m.glyph
    glyph.Parent = tile

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(6, 6)
    dot.Position = UDim2.new(1, -13, 0.5, -3)
    dot.BackgroundColor3 = P.Edge
    dot.BorderSizePixel = 0
    dot.Parent = tile
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

    moduleButtons[m.key] = { tile = tile, glyph = glyph, stroke = ts }
    moduleDots[m.key] = dot
    tile.Activated:Connect(function() selectModule(m.key) end)
end

-- ===== Right detail panel =====
local panel = Instance.new("Frame")
panel.Name = "Detail"
panel.Size = UDim2.new(1, -72, 1, 0)
panel.Position = UDim2.fromOffset(72, 0)
panel.BackgroundTransparency = 1
panel.Parent = main

local detailHeader = Instance.new("Frame")
detailHeader.Size = UDim2.new(1, -24, 0, 60)
detailHeader.Position = UDim2.fromOffset(12, 12)
detailHeader.BackgroundTransparency = 1
detailHeader.Parent = panel

local detailTitle = Instance.new("TextLabel")
detailTitle.Size = UDim2.new(1, -96, 0, 24)
detailTitle.BackgroundTransparency = 1
detailTitle.Font = Enum.Font.Oswald
detailTitle.TextSize = 22
detailTitle.TextXAlignment = Enum.TextXAlignment.Left
detailTitle.TextColor3 = P.Ink
detailTitle.Text = "AUTO TRAIN"
detailTitle.Parent = detailHeader

local detailGlyph = Instance.new("TextLabel")
detailGlyph.Size = UDim2.fromOffset(72, 44)
detailGlyph.Position = UDim2.new(1, -72, 0, 4)
detailGlyph.BackgroundColor3 = P.Slot
detailGlyph.Font = Enum.Font.Oswald
detailGlyph.TextSize = 26
detailGlyph.TextColor3 = P.Amber
detailGlyph.Text = "TR"
detailGlyph.Parent = detailHeader
Instance.new("UICorner", detailGlyph).CornerRadius = UDim.new(0, 6)

local detailDesc = Instance.new("TextLabel")
detailDesc.Size = UDim2.new(1, -24, 0, 40)
detailDesc.Position = UDim2.fromOffset(12, 62)
detailDesc.BackgroundTransparency = 1
detailDesc.Font = Enum.Font.Gotham
detailDesc.TextSize = 11
detailDesc.TextWrapped = true
detailDesc.TextXAlignment = Enum.TextXAlignment.Left
detailDesc.TextColor3 = P.Mute
detailDesc.Text = ""
detailDesc.Parent = panel

-- Big power action
local action = Instance.new("TextButton")
action.Size = UDim2.new(1, -24, 0, 48)
action.Position = UDim2.fromOffset(12, 112)
action.BackgroundColor3 = P.Slot
action.AutoButtonColor = false
action.Font = Enum.Font.GothamBold
action.TextSize = 14
action.TextColor3 = P.Ink
action.Text = "ENABLE"
action.Parent = panel
Instance.new("UICorner", action).CornerRadius = UDim.new(0, 7)
local actionStroke = Instance.new("UIStroke", action)
actionStroke.Color = P.Edge
actionStroke.Thickness = 1

action.Activated:Connect(function()
    local m = nil
    for _, def in ipairs(MODULES) do if def.key == selected then m = def break end end
    if not m then return end
    STATE[m.key] = not STATE[m.key]
    save()
    if m.key == "unlockAll" and STATE.unlockAll then unlockTick() end
    if m.key == "autoRoll" then STATE.done.rollFail = false end
    refreshDetail()
    refreshDots()
end)

-- Roll-delay strip (only visible when autoRoll selected)
local delayBox = Instance.new("Frame")
delayBox.Size = UDim2.new(1, -24, 0, 54)
delayBox.Position = UDim2.fromOffset(12, 170)
delayBox.BackgroundColor3 = P.Hull
delayBox.BorderSizePixel = 0
delayBox.Parent = panel
Instance.new("UICorner", delayBox).CornerRadius = UDim.new(0, 7)
local delayStroke = Instance.new("UIStroke", delayBox)
delayStroke.Color = P.Edge
delayStroke.Thickness = 1

local delayLbl = Instance.new("TextLabel")
delayLbl.Size = UDim2.new(1, -20, 0, 16)
delayLbl.Position = UDim2.fromOffset(10, 5)
delayLbl.BackgroundTransparency = 1
delayLbl.Font = Enum.Font.Gotham
delayLbl.TextSize = 11
delayLbl.TextColor3 = P.Ink
delayLbl.Text = "ROLL DELAY: 0.5s"
delayLbl.Parent = delayBox

local delayTrack = Instance.new("Frame")
delayTrack.Size = UDim2.new(1, -20, 0, 8)
delayTrack.Position = UDim2.fromOffset(10, 34)
delayTrack.BackgroundColor3 = P.Void
delayTrack.BorderSizePixel = 0
delayTrack.Parent = delayBox
Instance.new("UICorner", delayTrack).CornerRadius = UDim.new(1, 0)
local delayFill = Instance.new("Frame")
delayFill.BackgroundColor3 = P.Cyan
delayFill.BorderSizePixel = 0
delayFill.Parent = delayTrack
Instance.new("UICorner", delayFill).CornerRadius = UDim.new(1, 0)

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.fromOffset(22, 22)
minusBtn.Position = UDim2.fromOffset(10, 26)
minusBtn.BackgroundColor3 = P.Slot
minusBtn.AutoButtonColor = false
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 12
minusBtn.TextColor3 = P.Ink
minusBtn.Text = "-"
minusBtn.Parent = delayBox
minusBtn.Activated:Connect(function()
    STATE.rollDelay = math.clamp(math.floor((STATE.rollDelay - 0.1) * 10) / 10, 0.1, 5)
    save(); refreshDetail()
end)

local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.fromOffset(22, 22)
plusBtn.Position = UDim2.new(1, -32, 0, 26)
plusBtn.BackgroundColor3 = P.Slot
plusBtn.AutoButtonColor = false
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 12
plusBtn.TextColor3 = P.Ink
plusBtn.Text = "+"
plusBtn.Parent = delayBox
plusBtn.Activated:Connect(function()
    STATE.rollDelay = math.clamp(math.floor((STATE.rollDelay + 0.1) * 10) / 10, 0.1, 5)
    save(); refreshDetail()
end)

-- Radar + status strip at bottom of panel
local radar = Instance.new("Frame")
radar.Size = UDim2.fromOffset(54, 54)
radar.Position = UDim2.new(1, -66, 1, -66)
radar.BackgroundColor3 = P.Void
radar.BorderSizePixel = 0
radar.Parent = panel
Instance.new("UICorner", radar).CornerRadius = UDim.new(1, 0)
local radarStroke = Instance.new("UIStroke", radar)
radarStroke.Color = P.Cyan
radarStroke.Thickness = 1
local sweep = Instance.new("Frame")
sweep.Size = UDim2.fromOffset(2, 22)
sweep.Position = UDim2.new(0.5, -1, 0, 4)
sweep.BackgroundColor3 = P.Cyan
sweep.BorderSizePixel = 0
sweep.Parent = radar
sweep.AnchorPoint = Vector2.new(0.5, 1)

local statusLbl = Instance.new("TextLabel")
statusLbl.Name = "Status"
statusLbl.Size = UDim2.new(1, -96, 0, 16)
statusLbl.Position = UDim2.fromOffset(12, 312)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 10
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextTruncate = Enum.TextTruncate.AtEnd
statusLbl.TextColor3 = P.Cyan
statusLbl.Text = "STATUS: IDLE"
statusLbl.Parent = panel

-- ===== helpers =====
function selectModule(key)
    selected = key
    refreshDetail()
    refreshDots()
end

function refreshDots()
    for _, k in ipairs(ORDER) do
        local dot = moduleDots[k]
        if dot then dot.BackgroundColor3 = STATE[k] and P.Lime or P.Edge end
        local b = moduleButtons[k]
        if b then
            b.glyph.TextColor3 = (k == selected) and P.Amber or (STATE[k] and P.Ink or P.Mute)
            b.stroke.Color = (k == selected) and P.Amber or P.Edge
        end
    end
end

function refreshDetail()
    local m = nil
    for _, def in ipairs(MODULES) do if def.key == selected then m = def break end end
    if not m then return end
    detailTitle.Text = m.name
    detailGlyph.Text = m.glyph
    detailDesc.Text = m.desc
    local on = STATE[m.key]
    action.Text = on and "DISABLE" or "ENABLE"
    action.BackgroundColor3 = on and P.Lime or P.Slot
    action.TextColor3 = on and P.Void or P.Ink
    actionStroke.Color = on and P.Lime or P.Edge
    delayBox.Visible = (selected == "autoRoll")
    delayLbl.Text = string.format("ROLL DELAY: %.1fs", STATE.rollDelay)
    delayFill.Size = UDim2.new(math.clamp((STATE.rollDelay - 0.1) / 4.9, 0, 1), 0, 1, 0)
end

refreshDots()
refreshDetail()

-- Drag by brand
local dragging, dragStart, posStart = false, nil, nil
brand.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = UIS:GetMouseLocation()
        posStart = main.Position
    end
end)
brand.InputEnded:Connect(function(input)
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
    sweep.Rotation = (sweep.Rotation + 2.4) % 360
end))

TweenService:Create(mainScale, T_UI, { Scale = 1 }):Play()

GENV.__YDX_DPF_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    pcall(function() sg:Destroy() end)
end

print("[yDxHook | DPF Suite] Loaded. autoTrain=" .. tostring(STATE.autoTrain) .. " auto2x=" .. tostring(STATE.auto2x))
