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

-- 3. No cooldown: overwrite local cooldown timestamps each frame.
local function clearCooldowns()
    local now = os.clock()
    if now - STATE.lastCd < 0.2 then return end
    STATE.lastCd = now
    LP:SetAttribute("CooldownShifted", 0)
    if LP:GetAttribute("CannonReadyAt") then LP:SetAttribute("CannonReadyAt", 0) end
    if LP:GetAttribute("TurretReadyAt") then LP:SetAttribute("TurretReadyAt", 0) end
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

-- GUI via ydxhooklib
local libSrc = GENV.__YDX_HOOKLIB_SRC
if type(libSrc) ~= "string" or #libSrc < 1000 then
    pcall(function() libSrc = game:HttpGet("https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/scripts/ydxhooklib.lua?cb=ugc2") end)
end
if type(libSrc) == "string" and #libSrc >= 1000 then
    GENV.__YDX_HOOKLIB_SRC = libSrc
    local okLib, library = pcall(function()
        return loadstring(libSrc)({ cheatname = "ydxhook", gamename = "UGC Suite" })
    end)
    if okLib and library then
        pcall(function() library:init() end)
        local menu = library.NewWindow({ title = "yDxHook | UGC Suite", size = UDim2.new(0, 420, 0, 330) })
        local tab = menu:AddTab("Main", 1)
        local sec = tab:AddSection("Automation", 1)
        sec:AddToggle({ text = "Auto Train (TrainRep)", flag = "ugc_auto_train", state = STATE.autoTrain,
            callback = function(b) STATE.autoTrain = b; save() end })
        sec:AddToggle({ text = "Auto 2x Claim", flag = "ugc_auto_2x", state = STATE.auto2x,
            callback = function(b) STATE.auto2x = b; save() end })
        sec:AddToggle({ text = "No Cooldown", flag = "ugc_no_cd", state = STATE.noCooldown,
            callback = function(b) STATE.noCooldown = b; save() end })
        sec:AddToggle({ text = "Unlock All (one-shot)", flag = "ugc_unlock", state = STATE.unlockAll,
            callback = function(b) STATE.unlockAll = b; if b then unlockTick() end; save() end })
        local rollSec = tab:AddSection("Roll / Claims", 2)
        rollSec:AddToggle({ text = "Auto Roll (test signature)", flag = "ugc_auto_roll", state = STATE.autoRoll,
            callback = function(b) STATE.autoRoll = b; STATE.done.rollFail = false; save() end })
        rollSec:AddSlider({ text = "Roll Delay", flag = "ugc_roll_delay", suffix = "s", min = 0.1, max = 5, increment = 0.1,
            value = STATE.rollDelay, callback = function(v) STATE.rollDelay = math.clamp(v, 0.1, 5); save() end })
        rollSec:AddToggle({ text = "Auto Claims", flag = "ugc_claims", state = STATE.autoClaims,
            callback = function(b) STATE.autoClaims = b; save() end })
    end
end

GENV.__YDX_UGC_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
end

print("[yDxHook | UGC Suite] Loaded. autoTrain=" .. tostring(STATE.autoTrain) .. " auto2x=" .. tostring(STATE.auto2x))
