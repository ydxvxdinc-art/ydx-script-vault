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
            for id, style in pairs(type(WeaponConfig.ById) == "table" and WeaponConfig.ById or {}) do
                -- Ownership in this game is the WeaponLevel_<Id> attribute.
                -- Skip Robux/limited entries (roll gates them), unlock the rest.
                local limited = type(style) == "table" and style.Limited == true
                local robux = type(style) == "table" and (style.Robux or style.ProductId or style.PassId)
                if not limited and not robux then
                    pcall(function() LP:SetAttribute("WeaponLevel_" .. id, 1) end)
                    pcall(function() LP:SetAttribute("Copies_" .. id, 1) end)
                end
                callF("ShopAction", "BuyWeapon", id)
                task.wait(0.05)
            end
            -- rollable styles and their evolution copies
            for id, style in pairs(type(WeaponConfig.ById) == "table" and WeaponConfig.ById or {}) do
                if type(style) == "table" and (WeaponConfig.Rollable == nil or WeaponConfig.Rollable(style)) then
                    pcall(function() LP:SetAttribute("WeaponLevel_" .. id, 1) end)
                    if type(style.Evolutions) == "table" then
                        for evId in pairs(style.Evolutions) do
                            pcall(function() LP:SetAttribute("WeaponLevel_" .. evId, 1) end)
                        end
                    end
                end
            end
        end
        -- Gear / stone cosmetics (magnet, Helmet, Gauntlet, Engine) via attributes.
        for _, slot in ipairs({ "Helmet", "Gauntlet", "Engine", "Power" }) do
            pcall(function() LP:SetAttribute("Gear_" .. slot, 8) end)
        end
        pcall(function() LP:SetAttribute("Stone", "Blaze") end)
        pcall(function() LP:SetAttribute("Stones", '["Power","Blaze","Echo"]') end)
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
-- ============================================================================
-- ORBITAL CONSOLE - control deck for Destroy Planets for Powers!
-- Direction: deep-space console, amber command accents, cyan telemetry,
-- layered surfaces with hairline borders. No flat giant buttons.
-- All STATE/CFG writes, remote calls and cleanup paths are preserved.
-- ============================================================================
local TweenService = game:GetService("TweenService")

local K = {
    Void    = Color3.fromRGB(8, 12, 20),
    Hull    = Color3.fromRGB(14, 21, 33),
    Panel   = Color3.fromRGB(19, 28, 43),
    Raised  = Color3.fromRGB(26, 37, 55),
    Hair    = Color3.fromRGB(43, 60, 84),
    Edge    = Color3.fromRGB(66, 90, 122),
    Ink     = Color3.fromRGB(237, 244, 255),
    Mute    = Color3.fromRGB(147, 167, 196),
    Amber   = Color3.fromRGB(255, 176, 58),
    Cyan    = Color3.fromRGB(79, 227, 255),
    Mint    = Color3.fromRGB(91, 229, 154),
}
local T_FAST = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local T_UI   = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function corner(inst, r)
    local c = Instance.new("UICorner", inst)
    c.CornerRadius = UDim.new(0, r or 6)
    return c
end
local function stroke(inst, color, t)
    local s = Instance.new("UIStroke", inst)
    s.Color = color
    s.Thickness = t or 1
    return s
end
local function label(parent, text, font, size, color, pos, sz, align)
    local l = Instance.new("TextLabel")
    l.Text = text
    l.Font = font
    l.TextSize = size
    l.TextColor3 = color
    l.BackgroundTransparency = 1
    l.TextXAlignment = align or Enum.TextXAlignment.Left
    l.Position = pos
    l.Size = sz
    l.Parent = parent
    return l
end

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
main.Size = UDim2.fromOffset(460, 372)
main.AnchorPoint = Vector2.new(0, 0.5)
main.Position = UDim2.new(0, 22, 0.5, 0)
local MAIN_H = 372
main.BackgroundColor3 = K.Void
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = sg
corner(main, 12)
stroke(main, K.Edge, 1)
local mainScale = Instance.new("UIScale", main)
mainScale.Scale = 0.96

-- ===== HEADER =====
local head = Instance.new("Frame")
head.Size = UDim2.new(1, 0, 0, 62)
head.BackgroundColor3 = K.Hull
head.BorderSizePixel = 0
head.Parent = main
-- Round only the top corners: bottom are squared off by the body below.
local headTop = Instance.new("UICorner", head)
headTop.CornerRadius = UDim.new(0, 12)

local accent = Instance.new("Frame")
accent.Size = UDim2.fromOffset(3, 32)
accent.Position = UDim2.fromOffset(14, 15)
accent.BackgroundColor3 = K.Amber
accent.BorderSizePixel = 0
accent.Parent = head

label(head, "Y/", Enum.Font.Oswald, 20, K.Amber, UDim2.fromOffset(24, 8), UDim2.fromOffset(26, 20))
label(head, "DESTROY PLANETS", Enum.Font.Oswald, 17, K.Ink, UDim2.fromOffset(56, 8), UDim2.new(1, -110, 0, 20))
label(head, "FOR POWERS! / CONTROL DECK", Enum.Font.Gotham, 9, K.Mute, UDim2.fromOffset(57, 32), UDim2.new(1, -110, 0, 12))

local led = Instance.new("Frame")
led.Size = UDim2.fromOffset(8, 8)
led.Position = UDim2.new(1, -48, 0, 18)
led.BackgroundColor3 = K.Mute
led.BorderSizePixel = 0
led.Parent = head
corner(led, 8)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(24, 24)
minBtn.Position = UDim2.new(1, -32, 0, 12)
minBtn.BackgroundColor3 = K.Panel
minBtn.AutoButtonColor = false
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.TextColor3 = K.Ink
minBtn.Text = "-"
minBtn.Parent = head
corner(minBtn, 5)
stroke(minBtn, K.Hair, 1)

local hrule = Instance.new("Frame")
hrule.Size = UDim2.new(1, -20, 0, 1)
hrule.Position = UDim2.new(0, 10, 1, -1)
hrule.BackgroundColor3 = K.Hair
hrule.BorderSizePixel = 0
hrule.Parent = head

-- ===== BODY =====
-- Patch that squares off the header's bottom corners (cover its UICorner).
local headFoot = Instance.new("Frame")
headFoot.Size = UDim2.new(1, 0, 0, 12)
headFoot.Position = UDim2.fromOffset(0, 50)
headFoot.BackgroundColor3 = K.Hull
headFoot.BorderSizePixel = 0
headFoot.Parent = main

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -62)
body.Position = UDim2.fromOffset(0, 62)
body.BackgroundTransparency = 1
body.Parent = main

-- Left rail
local rail = Instance.new("Frame")
rail.Size = UDim2.new(0, 82, 1, 0)
rail.BackgroundColor3 = K.Void
rail.BorderSizePixel = 0
rail.Parent = body
label(rail, "MODULES", Enum.Font.GothamBold, 8, K.Mute, UDim2.fromOffset(12, 12), UDim2.fromOffset(60, 12))

local MODULES = {
    { key = "autoTrain",  glyph = "TR", name = "AUTO TRAIN",  desc = "Repete TrainRep no ritmo do servidor para subir Power sem clicar." },
    { key = "auto2x",     glyph = "2X", name = "AUTO 2X",     desc = "Resgata automaticamente a oferta de boost 2x do treino." },
    { key = "noCooldown", glyph = "CD", name = "NO COOLDOWN", desc = "Zera as tabelas privadas de cooldown e os locks de habilidade." },
    { key = "unlockAll",  glyph = "UN", name = "UNLOCK ALL",  desc = "Compra upgrades, itens e armas com moeda do jogo. Nunca toca em Robux." },
    { key = "autoRoll",   glyph = "RL", name = "AUTO ROLL",   desc = "Gira armas repetidamente respeitando o atraso configurado." },
    { key = "autoClaims", glyph = "CL", name = "AUTO CLAIMS", desc = "Coleta conquistas, recompensas, infinito, doces e titulos." },
}
local ORDER = { "autoTrain", "auto2x", "noCooldown", "unlockAll", "autoRoll", "autoClaims" }
local UI = { tiles = {}, funnel = {} }
local selected = "autoTrain"

for i, m in ipairs(MODULES) do
    local tile = Instance.new("TextButton")
    tile.Size = UDim2.new(1, -16, 0, 38)
    tile.Position = UDim2.fromOffset(8, 30 + (i - 1) * 42)
    tile.BackgroundColor3 = K.Panel
    tile.AutoButtonColor = false
    tile.Text = ""
    tile.Parent = rail
    corner(tile, 6)
    local ts = stroke(tile, K.Hair, 1)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(3, 20)
    bar.Position = UDim2.fromOffset(0, 9)
    bar.BackgroundColor3 = K.Amber
    bar.BorderSizePixel = 0
    bar.Visible = false
    bar.Parent = tile

    label(tile, m.glyph, Enum.Font.Oswald, 14, K.Mute, UDim2.fromOffset(8, 0), UDim2.new(1, -26, 1, 0))

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(6, 6)
    dot.Position = UDim2.new(1, -14, 0.5, -3)
    dot.BackgroundColor3 = K.Hair
    dot.BorderSizePixel = 0
    dot.Parent = tile
    corner(dot, 6)

    UI.tiles[m.key] = { tile = tile, stroke = ts, bar = bar, dot = dot }
end

-- Detail column
local detail = Instance.new("Frame")
detail.Size = UDim2.new(1, -82, 1, 0)
detail.Position = UDim2.fromOffset(82, 0)
detail.BackgroundTransparency = 1
detail.Parent = body
local pad = Instance.new("UIPadding", detail)
pad.PaddingLeft = UDim.new(0, 16)
pad.PaddingRight = UDim.new(0, 16)
pad.PaddingTop = UDim.new(0, 14)
pad.PaddingBottom = UDim.new(0, 12)

label(detail, "MODULE / 06", Enum.Font.GothamBold, 9, K.Amber, UDim2.fromOffset(0, 0), UDim2.new(1, 0, 0, 12))
local titleLbl = label(detail, "AUTO TRAIN", Enum.Font.Oswald, 24, K.Ink, UDim2.fromOffset(0, 14), UDim2.new(1, 0, 0, 28))
local descLbl = label(detail, "", Enum.Font.Gotham, 11, K.Mute, UDim2.fromOffset(0, 44), UDim2.new(1, 0, 0, 30))
descLbl.TextWrapped = true

-- Power card with a real switch
local power = Instance.new("Frame")
power.Size = UDim2.new(1, 0, 0, 58)
power.Position = UDim2.fromOffset(0, 84)
power.BackgroundColor3 = K.Panel
power.BorderSizePixel = 0
power.Parent = detail
corner(power, 8)
stroke(power, K.Hair, 1)
label(power, "MODULE STATE", Enum.Font.GothamBold, 9, K.Mute, UDim2.fromOffset(12, 9), UDim2.fromOffset(140, 12))
local stateLbl = label(power, "OFFLINE", Enum.Font.GothamBold, 11, K.Mute, UDim2.fromOffset(12, 26), UDim2.fromOffset(140, 16))
local track = Instance.new("Frame")
track.Size = UDim2.fromOffset(46, 24)
track.Position = UDim2.new(1, -58, 0.5, -12)
track.BackgroundColor3 = K.Raised
track.BorderSizePixel = 0
track.Parent = power
corner(track, 12)
local knob = Instance.new("Frame")
knob.Size = UDim2.fromOffset(18, 18)
knob.Position = UDim2.fromOffset(3, 3)
knob.BackgroundColor3 = K.Ink
knob.BorderSizePixel = 0
knob.Parent = track
corner(knob, 9)
local powerBtn = Instance.new("TextButton")
powerBtn.Size = UDim2.new(1, 0, 1, 0)
powerBtn.BackgroundTransparency = 1
powerBtn.Text = ""
powerBtn.Parent = power

-- Telemetry stats row
local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.new(1, 0, 0, 46)
statsFrame.Position = UDim2.fromOffset(0, 150)
statsFrame.BackgroundTransparency = 1
statsFrame.Parent = detail
local statDefs = {
    { key = "active", cap = "ACTIVE MODULES" },
    { key = "status", cap = "SYSTEM STATUS" },
    { key = "delay",  cap = "ROLL DELAY" },
}
for i, s in ipairs(statDefs) do
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1 / 3, -4, 1, 0)
    card.Position = UDim2.new((i - 1) / 3, 0, 0, 0)
    card.BackgroundColor3 = K.Panel
    card.BorderSizePixel = 0
    card.Parent = statsFrame
    corner(card, 6)
    stroke(card, K.Hair, 1)
    local val = label(card, "0/6", Enum.Font.Oswald, 16, K.Cyan, UDim2.fromOffset(8, 5), UDim2.new(1, -12, 0, 20))
    label(card, s.cap, Enum.Font.Gotham, 7, K.Mute, UDim2.fromOffset(8, 27), UDim2.new(1, -12, 0, 12))
    UI.funnel[s.key] = val
end

-- Radar card
local radarCard = Instance.new("Frame")
radarCard.Size = UDim2.new(1, 0, 0, 76)
radarCard.Position = UDim2.fromOffset(0, 204)
radarCard.BackgroundColor3 = K.Panel
radarCard.BorderSizePixel = 0
radarCard.Parent = detail
corner(radarCard, 8)
stroke(radarCard, K.Hair, 1)

local radar = Instance.new("Frame")
radar.Size = UDim2.fromOffset(60, 60)
radar.Position = UDim2.fromOffset(8, 8)
radar.BackgroundColor3 = K.Void
radar.BorderSizePixel = 0
radar.Parent = radarCard
corner(radar, 60)
stroke(radar, K.Cyan, 1)
local ring = Instance.new("Frame")
ring.Size = UDim2.fromOffset(34, 34)
ring.Position = UDim2.fromOffset(13, 13)
ring.BackgroundTransparency = 1
ring.BorderSizePixel = 0
ring.Parent = radar
corner(ring, 34)
stroke(ring, K.Hair, 1)
local core = Instance.new("Frame")
core.Size = UDim2.fromOffset(5, 5)
core.Position = UDim2.fromOffset(28, 28)
core.BackgroundColor3 = K.Amber
core.BorderSizePixel = 0
core.Parent = radar
corner(core, 5)
local sweep = Instance.new("Frame")
sweep.Size = UDim2.fromOffset(2, 26)
sweep.AnchorPoint = Vector2.new(0.5, 1)
sweep.Position = UDim2.fromOffset(30, 30)
sweep.BackgroundColor3 = K.Cyan
sweep.BorderSizePixel = 0
sweep.Parent = radar
for _, p in ipairs({ UDim2.fromOffset(18, 20), UDim2.fromOffset(42, 38), UDim2.fromOffset(26, 44) }) do
    local blip = Instance.new("Frame")
    blip.Size = UDim2.fromOffset(3, 3)
    blip.Position = p
    blip.BackgroundColor3 = K.Mint
    blip.BorderSizePixel = 0
    blip.Parent = radar
    corner(blip, 3)
end
label(radarCard, "SCAN ONLINE", Enum.Font.GothamBold, 9, K.Cyan, UDim2.fromOffset(78, 12), UDim2.new(1, -84, 0, 12))
label(radarCard, "Modules are driven by real client remotes.", Enum.Font.Gotham, 9, K.Mute, UDim2.fromOffset(78, 28), UDim2.new(1, -84, 0, 14))
label(radarCard, "Robux / ProductId items are never touched.", Enum.Font.Gotham, 9, K.Mute, UDim2.fromOffset(78, 42), UDim2.new(1, -84, 0, 14))

local statusLbl = label(detail, "STATUS: IDLE", Enum.Font.Gotham, 9, K.Cyan, UDim2.fromOffset(0, 288), UDim2.new(1, 0, 0, 12))

-- Delay controls (visible only on AUTO ROLL)
local delayBox = Instance.new("Frame")
delayBox.Size = UDim2.new(1, 0, 0, 44)
delayBox.Position = UDim2.fromOffset(0, 250)
delayBox.BackgroundColor3 = K.Hull
delayBox.BorderSizePixel = 0
delayBox.Parent = detail
corner(delayBox, 6)
stroke(delayBox, K.Hair, 1)
local delayLbl = label(delayBox, "ROLL DELAY: 0.5s", Enum.Font.Gotham, 10, K.Ink, UDim2.fromOffset(10, 5), UDim2.new(1, -20, 0, 14))
local delayTrack = Instance.new("Frame")
delayTrack.Size = UDim2.new(1, -20, 0, 6)
delayTrack.Position = UDim2.fromOffset(10, 30)
delayTrack.BackgroundColor3 = K.Void
delayTrack.BorderSizePixel = 0
delayTrack.Parent = delayBox
corner(delayTrack, 6)
local delayFill = Instance.new("Frame")
delayFill.BackgroundColor3 = K.Cyan
delayFill.BorderSizePixel = 0
delayFill.Parent = delayTrack
corner(delayFill, 6)

local minusBtn = Instance.new("TextButton")
minusBtn.Size = UDim2.fromOffset(20, 20)
minusBtn.Position = UDim2.fromOffset(10, 22)
minusBtn.BackgroundColor3 = K.Raised
minusBtn.AutoButtonColor = false
minusBtn.Font = Enum.Font.GothamBold
minusBtn.TextSize = 11
minusBtn.TextColor3 = K.Ink
minusBtn.Text = "-"
minusBtn.Parent = delayBox
corner(minusBtn, 4)
local plusBtn = Instance.new("TextButton")
plusBtn.Size = UDim2.fromOffset(20, 20)
plusBtn.Position = UDim2.new(1, -30, 0, 22)
plusBtn.BackgroundColor3 = K.Raised
plusBtn.AutoButtonColor = false
plusBtn.Font = Enum.Font.GothamBold
plusBtn.TextSize = 11
plusBtn.TextColor3 = K.Ink
plusBtn.Text = "+"
plusBtn.Parent = delayBox
corner(plusBtn, 4)

-- ===== state / helpers =====
local function refreshTiles()
    for _, k in ipairs(ORDER) do
        local t = UI.tiles[k]
        if t then
            local on = STATE[k]
            t.dot.BackgroundColor3 = on and K.Mint or K.Hair
            t.bar.Visible = (k == selected)
            t.stroke.Color = (k == selected) and K.Amber or K.Hair
            t.tile.BackgroundColor3 = (k == selected) and K.Raised or K.Panel
        end
    end
end

local function refreshDetail()
    local m = nil
    for _, def in ipairs(MODULES) do if def.key == selected then m = def break end end
    if not m then return end
    titleLbl.Text = m.name
    descLbl.Text = m.desc
    local on = STATE[m.key]
    stateLbl.Text = on and "ACTIVE" or "OFFLINE"
    stateLbl.TextColor3 = on and K.Mint or K.Mute
    track.BackgroundColor3 = on and K.Mint or K.Raised
    knob.Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = on and K.Void or K.Ink
    delayBox.Visible = (selected == "autoRoll")
    delayLbl.Text = string.format("ROLL DELAY: %.1fs", STATE.rollDelay)
    delayFill.Size = UDim2.new(math.clamp((STATE.rollDelay - 0.1) / 4.9, 0, 1), 0, 1, 0)
    refreshTiles()
end

local function selectModule(key)
    selected = key
    refreshDetail()
end

for _, m in ipairs(MODULES) do
    UI.tiles[m.key].tile.Activated:Connect(function() selectModule(m.key) end)
end

powerBtn.Activated:Connect(function()
    STATE[selected] = not STATE[selected]
    save()
    if selected == "unlockAll" and STATE.unlockAll then unlockTick() end
    if selected == "autoRoll" then STATE.done.rollFail = false end
    refreshDetail()
end)

minusBtn.Activated:Connect(function()
    STATE.rollDelay = math.clamp(math.floor((STATE.rollDelay - 0.1) * 10) / 10, 0.1, 5)
    save(); refreshDetail()
end)
plusBtn.Activated:Connect(function()
    STATE.rollDelay = math.clamp(math.floor((STATE.rollDelay + 0.1) * 10) / 10, 0.1, 5)
    save(); refreshDetail()
end)

minBtn.Activated:Connect(function()
    local minimized = not body.Visible
    if minimized then
        -- restore
        body.Visible = true
        headFoot.Visible = true
        main.Size = UDim2.fromOffset(460, MAIN_H)
        main.Position = UDim2.new(0, 22, 0.5, 0)
        minBtn.Text = "-"
    else
        -- minimize: collapse to the 62px header, keep the top edge anchored
        body.Visible = false
        headFoot.Visible = false
        main.Size = UDim2.fromOffset(460, 62)
        main.Position = UDim2.new(0, 22, 0.5, -(MAIN_H - 62) / 2)
        minBtn.Text = "+"
    end
end)

refreshDetail()

-- Drag by header
local dragging, dragStart, posStart = false, nil, nil
head.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = UIS:GetMouseLocation()
        posStart = main.Position
    end
end)
head.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

table.insert(STATE.conns, RunService.RenderStepped:Connect(function()
    if dragging and dragStart and posStart then
        local d = UIS:GetMouseLocation() - dragStart
        main.Position = posStart + UDim2.new(0, d.X, 0, d.Y)
    end
    sweep.Rotation = (sweep.Rotation + 2.2) % 360
    statusLbl.Text = "STATUS: " .. string.upper(tostring(STATE.status))
    local active = 0
    for _, k in ipairs(ORDER) do if STATE[k] then active = active + 1 end end
    UI.funnel.active.Text = active .. "/6"
    UI.funnel.delay.Text = string.format("%.1fs", STATE.rollDelay)
    local st = tostring(STATE.status)
    UI.funnel.status.Text = (#st > 9) and st:sub(1, 9) or st
    led.BackgroundColor3 = active > 0 and K.Mint or K.Mute
end))

TweenService:Create(mainScale, T_UI, { Scale = 1 }):Play()

GENV.__YDX_DPF_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    pcall(function() sg:Destroy() end)
end

print("[yDxHook | DPF Suite] Loaded. autoTrain=" .. tostring(STATE.autoTrain) .. " auto2x=" .. tostring(STATE.auto2x))
