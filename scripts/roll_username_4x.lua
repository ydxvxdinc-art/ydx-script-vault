-- Roll a Username (PlaceId 92988546226876 / GameId 10777301850)
-- 4x Multi-Roll + Instant/Ultra-Fast Roll + Auto Arcade Luck (Real Server Boost) + Visual Luck
-- Pure Luau upvalue proxy (sem __namecall/newcclosure -> zero bugs de yield)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
local Nameroll = ReplicatedStorage:WaitForChild("Nameroll", 15)
if not Nameroll then
    warn("[YDX Roll Suite] Nameroll folder not found")
    return
end

local Remotes = Nameroll:WaitForChild("Remotes", 15)
local GenScript = PlayerScripts and PlayerScripts:WaitForChild("GeneratorPad", 15)
local InvScript = PlayerScripts and PlayerScripts:FindFirstChild("InventoryController")
local InvCacheMod = Nameroll:FindFirstChild("InventoryCache")

local AutoSell, Config, Events, Trading = nil, nil, nil, nil
pcall(function() AutoSell = require(Nameroll:FindFirstChild("AutoSell")) end)
pcall(function() Config = require(Nameroll:FindFirstChild("Config")) end)
pcall(function() Events = require(Nameroll:FindFirstChild("Events")) end)
pcall(function() Trading = require(Nameroll:FindFirstChild("Trading")) end)

local env = (type(getgenv) == "function" and getgenv()) or _G
if not env.__YDX_ROLL4X_STATE then
    env.__YDX_ROLL4X_STATE = {
        enabled = true,
        instantRoll = true,
        autoArcadeLuck = true,
        infiniteStorage = true,
        autoMarket = true,
        multiTarget = 4,
        marketThreshold = 20000,
        marketPriceMult = 2,
        turboFarm = false,
        realInvMax = tonumber(LocalPlayer:GetAttribute("InventoryMax")) or 65,
        visualLuckMult = 0, -- 0 = OFF (usa Luck real), >0 = mostra Luck * N ou valor fixo
        visualLuckValue = 0, -- >0 = forca texto Luck ex: 100x
        conns = {},
        alreadySold = {},
        storedMap = {},
        gui = nil,
        arcadeThread = nil,
        turboThread = nil,
        marketThread = nil,
        marketBusy = false,
        marketStatusText = "Market (>20k): --",
        onMarketUpdate = nil,
        realRoll = nil,
        realSell = nil,
        realStorePending = nil,
        realInventoryAction = nil,
        realGetInventory = nil,
        realTrade = nil,
        realArcade = nil,
        fakeRoll = nil,
        fakeSell = nil,
        fakeStorePending = nil,
        fakeGetInventory = nil,
        origRollSpeed = nil,
        origRwait = nil,
        origRevealName = nil,
        origLayoutGrid = nil,
        origMeasure = nil,
        wrappedRollSpeed = nil,
        wrappedRwait = nil,
        wrappedRevealName = nil,
        wrappedLayoutGrid = nil,
        wrappedMeasure = nil,
        gridCardsRef = nil,
        gridModUtilRef = nil,
        gridFrameRef = nil,
        gridRelayoutRef = nil,
        timingTable = nil,
        origTiming = nil,
        patchedRoll = nil,
        patchedSell = nil,
        patchedStore = nil,
        patchedGetInv = nil,
        handler = nil,
    }
end

local state = env.__YDX_ROLL4X_STATE
state.handler = nil
state.enabled = true
state.instantRoll = true
state.infiniteStorage = true
state.autoMarket = true
state.autoArcadeLuck = state.autoArcadeLuck ~= false
state.multiTarget = math.clamp(tonumber(state.multiTarget) or 4, 4, 25)
state.marketThreshold = state.marketThreshold or 20000
state.marketPriceMult = state.marketPriceMult or 2
state.visualLuckMult = tonumber(state.visualLuckMult) or 0
state.visualLuckValue = tonumber(state.visualLuckValue) or 0
state.marketBusy = false
state.turboFarm = state.turboFarm == true
do
    local curMax = tonumber(LocalPlayer:GetAttribute("InventoryMax"))
    if curMax and curMax > 0 and curMax < 900000 then
        state.realInvMax = curMax
    end
end

for _, conn in ipairs(state.conns) do
    pcall(function() conn:Disconnect() end)
end
table.clear(state.conns)
if state.arcadeThread then
    pcall(task.cancel, state.arcadeThread)
    state.arcadeThread = nil
end
if state.turboThread then
    pcall(task.cancel, state.turboThread)
    state.turboThread = nil
end
if state.marketThread then
    pcall(task.cancel, state.marketThread)
    state.marketThread = nil
end
if state.gui then
    pcall(function() state.gui:Destroy() end)
    state.gui = nil
end
table.clear(state.alreadySold)
table.clear(state.storedMap)

-- Referencias reais aos Remotes
if not state.realRoll or typeof(state.realRoll) ~= "Instance" then
    state.realRoll = Remotes:WaitForChild("Roll", 15)
end
if not state.realSell or typeof(state.realSell) ~= "Instance" then
    state.realSell = Remotes:WaitForChild("Sell", 15)
end
if not state.realStorePending or typeof(state.realStorePending) ~= "Instance" then
    state.realStorePending = Remotes:WaitForChild("StorePending", 15)
end
if not state.realInventoryAction or typeof(state.realInventoryAction) ~= "Instance" then
    state.realInventoryAction = Remotes:WaitForChild("InventoryAction", 15)
end
if not state.realGetInventory or typeof(state.realGetInventory) ~= "Instance" then
    state.realGetInventory = Remotes:WaitForChild("GetInventory", 15)
end
if not state.realTrade or typeof(state.realTrade) ~= "Instance" then
    state.realTrade = Remotes:FindFirstChild("Trade")
end
if not state.realArcade or typeof(state.realArcade) ~= "Instance" then
    state.realArcade = Remotes:FindFirstChild("Arcade")
end

local RollReal = state.realRoll
local SellReal = state.realSell
local StorePendingReal = state.realStorePending
local InventoryActionReal = state.realInventoryAction
local GetInventoryReal = state.realGetInventory
local TradeReal = state.realTrade
local ArcadeReal = state.realArcade

local function getEquippedIdSet()
    local equippedSet = {}
    pcall(function()
        local raw = LocalPlayer:GetAttribute("EquippedJSON")
        if type(raw) == "string" and #raw > 0 then
            local dec = HttpService:JSONDecode(raw)
            if type(dec) == "table" then
                for _, entry in pairs(dec) do
                    if type(entry) == "table" and entry.id ~= nil then
                        equippedSet[entry.id] = true
                    elseif entry ~= nil then
                        equippedSet[entry] = true
                    end
                end
            end
        end
    end)
    return equippedSet
end

local function tryAutoListMarket()
    if not state.autoMarket or not TradeReal or state.marketBusy then
        return
    end
    state.marketBusy = true
    pcall(function()
        local maxListings = (Trading and tonumber(Trading.MAX_LISTINGS)) or 5
        local okM, mine = pcall(function()
            return TradeReal:InvokeServer("mine")
        end)
        if not (okM and type(mine) == "table" and mine.ok ~= false) then
            return
        end

        local listedCount = type(mine.listed) == "table" and #mine.listed or 0
        state.marketStatusText = string.format("Market (>20k): %d/%d slots", listedCount, maxListings)
        if state.onMarketUpdate then pcall(state.onMarketUpdate) end
        if listedCount >= maxListings then
            return
        end

        local okI, inv = pcall(function()
            return GetInventoryReal:InvokeServer()
        end)
        if not (okI and type(inv) == "table" and type(inv.items) == "table") then
            return
        end

        local equippedSet = getEquippedIdSet()
        local threshold = tonumber(state.marketThreshold) or 20000
        local eligible = {}
        for _, item in ipairs(inv.items) do
            if type(item) == "table" and item.id ~= nil then
                local val = tonumber(item.value) or 0
                local isBlocked = item.locked == true or item.equipped == true or item.listed ~= nil or equippedSet[item.id] == true
                if val > threshold and not isBlocked then
                    table.insert(eligible, item)
                end
            end
        end

        if #eligible == 0 then
            return
        end

        table.sort(eligible, function(a, b)
            return (tonumber(a.value) or 0) > (tonumber(b.value) or 0)
        end)

        local mult = tonumber(state.marketPriceMult) or 2
        local maxPrice = (Trading and tonumber(Trading.MAX_PRICE)) or 1000000000000
        for _, item in ipairs(eligible) do
            if listedCount >= maxListings or not state.autoMarket then
                break
            end
            local val = tonumber(item.value) or 0
            local minP = math.max(1, math.ceil(val))
            local listPrice = math.clamp(math.floor(val * mult + 0.5), minP, maxPrice)
            local okL, resL = pcall(function()
                return TradeReal:InvokeServer("list", item.id, "m", listPrice)
            end)
            if okL and type(resL) == "table" and not resL.ok and tostring(resL.reason):lower():find("auction") then
                okL, resL = pcall(function()
                    return TradeReal:InvokeServer("list", item.id, "a", listPrice)
                end)
            end
            if okL and type(resL) == "table" and resL.ok then
                listedCount = listedCount + 1
                state.marketStatusText = string.format("Market (>20k): %d/%d (+@%s)", listedCount, maxListings, tostring(item.name))
                if state.onMarketUpdate then pcall(state.onMarketUpdate) end
                task.wait(0.15)
            else
                local rsn = type(resL) == "table" and tostring(resL.reason) or ""
                if rsn:lower():find("max") or rsn:lower():find("limit") or rsn:lower():find("full") then
                    break
                end
            end
        end
    end)
    state.marketBusy = false
end

local function freeWorstSlots(countNeeded)
    if not state.infiniteStorage then return false end
    local okInv, inv = pcall(function()
        return GetInventoryReal:InvokeServer()
    end)
    if not (okInv and type(inv) == "table" and type(inv.items) == "table") then
        return false
    end

    local equippedSet = getEquippedIdSet()
    local marketThresh = tonumber(state.marketThreshold) or 20000

    local candidates = {}
    for _, item in ipairs(inv.items) do
        if type(item) == "table" and item.id ~= nil then
            local val = tonumber(item.value) or 0
            local isProtected = item.locked == true
                or item.equipped == true
                or item.listed ~= nil
                or equippedSet[item.id] == true
                or item.tier == "Secret"
                or item.tier == "Celestial"
                or item.original == true
                or item.m ~= nil
                or (state.autoMarket and val > marketThresh)
            if not isProtected then
                table.insert(candidates, item)
            end
        end
    end

    if #candidates == 0 then
        return false
    end

    table.sort(candidates, function(a, b)
        local oa = tonumber(a.odds) or 0
        local ob = tonumber(b.odds) or 0
        if oa ~= ob then return oa < ob end
        return (tonumber(a.value) or 0) < (tonumber(b.value) or 0)
    end)

    local toSell = {}
    for i = 1, math.min(countNeeded or 1, #candidates) do
        table.insert(toSell, candidates[i].id)
    end
    if #toSell == 0 then
        return false
    end

    local okSell, resSell = pcall(function()
        return InventoryActionReal:InvokeServer("sell", toSell, nil)
    end)
    return okSell and type(resSell) == "table" and resSell.ok ~= false
end

local function storePendingWithInfinite(pid)
    local stOk, stRes = pcall(function()
        return StorePendingReal:InvokeServer(pid)
    end)
    if stOk and type(stRes) == "table" and stRes.reason == "InventoryFull" and state.infiniteStorage then
        if freeWorstSlots(1) then
            stOk, stRes = pcall(function()
                return StorePendingReal:InvokeServer(pid)
            end)
        end
    end
    return stOk, stRes
end

local function rollWithInfinite(countArg, sellArg)
    local ok, res = pcall(function()
        return RollReal:InvokeServer(countArg, sellArg)
    end)
    if ok and type(res) == "table" and not res.ok and res.reason == "InventoryFull" and state.infiniteStorage then
        if freeWorstSlots(1) then
            ok, res = pcall(function()
                return RollReal:InvokeServer(countArg, sellArg)
            end)
        end
    end
    return ok, res
end

local function isNewBestResult(r)
    if type(r) ~= "table" then return false end
    if r.record then return true end
    local best = tonumber(LocalPlayer:GetAttribute("BestRollOdds")) or 0
    local odds = tonumber(r.odds) or 0
    return odds > best
end

local function decideAutoSell(r)
    if state.autoMarket and type(r) == "table" and (tonumber(r.value) or 0) > (tonumber(state.marketThreshold) or 20000) then
        return "keep", "Market >20k"
    end
    if not AutoSell or type(AutoSell.decide) ~= "function" then
        return nil
    end
    local ok, dec = pcall(AutoSell.decide, r, isNewBestResult(r))
    if ok then
        return dec
    end
    return nil
end

local function appendRollResults(dst, res)
    local newlyAdded = {}
    if type(res) ~= "table" then return 0, newlyAdded end
    local added = 0
    if type(res.results) == "table" and #res.results > 0 then
        for _, item in ipairs(res.results) do
            table.insert(dst, item)
            table.insert(newlyAdded, item)
            added = added + 1
        end
    elseif res.name then
        table.insert(dst, res)
        table.insert(newlyAdded, res)
        added = added + 1
    end
    return added, newlyAdded
end

local function flushPrevAutoSellIds(prevIds)
    local serverSellIds = {}
    local invSellIds = {}
    if type(prevIds) ~= "table" then
        return serverSellIds
    end
    for _, pid in ipairs(prevIds) do
        if state.alreadySold[pid] then
            state.alreadySold[pid] = nil
        elseif state.storedMap[pid] then
            local info = state.storedMap[pid]
            if info and info.itemId ~= nil then
                table.insert(invSellIds, info.itemId)
            end
            state.storedMap[pid] = nil
        else
            table.insert(serverSellIds, pid)
        end
    end
    if #invSellIds > 0 then
        pcall(function()
            return InventoryActionReal:InvokeServer("sell", invSellIds, nil)
        end)
    end
    return serverSellIds
end

local function performMultiRoll(requestedCount, prevAutoSellIds)
    local serverSellIds = flushPrevAutoSellIds(prevAutoSellIds)

    local ok1, res1 = rollWithInfinite(requestedCount, serverSellIds)
    if not ok1 or type(res1) ~= "table" or not res1.ok then
        return res1
    end

    local collected = {}
    local _, lastBatch = appendRollResults(collected, res1)

    local totalCost = tonumber(res1.cost) or 0
    local lastRaw = res1
    local extraSoldEcho = {}

    if type(prevAutoSellIds) == "table" then
        for _, pid in ipairs(prevAutoSellIds) do
            table.insert(extraSoldEcho, pid)
        end
    end

    local retryDelay = state.instantRoll and 0 or 0.05

    while #collected < requestedCount do
        pcall(function()
            local pgui = LocalPlayer:FindFirstChild("PlayerGui")
            local oddsLbl = pgui and pgui:FindFirstChild("GeneratorUI")
                and pgui.GeneratorUI:FindFirstChild("Dock")
                and pgui.GeneratorUI.Dock:FindFirstChild("Meta")
                and pgui.GeneratorUI.Dock.Meta:FindFirstChild("Odds")
            if oddsLbl then
                oddsLbl.Text = string.format("Rolling %d/%d...", #collected, requestedCount)
            end
        end)

        local nextSellIds = {}
        local canContinue = true

        for _, prevItem in ipairs(lastBatch) do
            if type(prevItem) == "table" and prevItem.id ~= nil then
                local dec = decideAutoSell(prevItem)
                if dec == "sell" then
                    table.insert(nextSellIds, prevItem.id)
                    state.alreadySold[prevItem.id] = {
                        value = tonumber(prevItem.value) or 0,
                        crit = false,
                    }
                else
                    local stOk, stRes = storePendingWithInfinite(prevItem.id)
                    if stOk and type(stRes) == "table" and stRes.ok then
                        state.storedMap[prevItem.id] = {
                            itemId = stRes.itemId,
                            value = tonumber(prevItem.value) or 0,
                            r = prevItem,
                        }
                    elseif type(stRes) == "table" and stRes.reason == "InventoryFull" then
                        canContinue = false
                    end
                end
            end
        end

        if not canContinue then
            break
        end

        local wantMore = math.max(1, requestedCount - #collected)
        local okNext, resNext = false, nil
        for _ = 1, 20 do
            okNext, resNext = rollWithInfinite(wantMore, nextSellIds)
            if okNext and type(resNext) == "table" then
                if resNext.ok then
                    break
                end
                if tostring(resNext.reason):lower():find("moment") then
                    if retryDelay > 0 then
                        task.wait(retryDelay)
                    else
                        task.wait()
                    end
                else
                    break
                end
            else
                break
            end
        end

        if not (okNext and type(resNext) == "table" and resNext.ok) then
            break
        end

        local added, batch2 = appendRollResults(collected, resNext)
        if added <= 0 then
            break
        end
        lastBatch = batch2
        totalCost = totalCost + (tonumber(resNext.cost) or 0)
        lastRaw = resNext
    end

    local combined = {}
    if type(lastRaw) == "table" then
        for k, v in pairs(lastRaw) do
            combined[k] = v
        end
    end
    combined.ok = true
    combined.results = collected
    combined.cost = totalCost
    if #extraSoldEcho > 0 then
        combined.autoSold = extraSoldEcho
    end
    return combined
end

local function handleSellCall(pendingId)
    if pendingId ~= nil then
        local preSold = state.alreadySold[pendingId]
        if preSold then
            state.alreadySold[pendingId] = nil
            return { ok = true, value = preSold.value or 0, crit = preSold.crit or false }
        end

        local stored = state.storedMap[pendingId]
        if stored then
            state.storedMap[pendingId] = nil
            if stored.itemId ~= nil then
                local ok, invRes = pcall(function()
                    return InventoryActionReal:InvokeServer("sell", { stored.itemId }, nil)
                end)
                if ok and type(invRes) == "table" and invRes.ok ~= false then
                    return {
                        ok = true,
                        value = tonumber(invRes.value) or stored.value or 0,
                        crit = invRes.crit == true,
                    }
                end
            end
            return { ok = false, reason = "Nothing to sell" }
        end

        return SellReal:InvokeServer(pendingId)
    end

    local sales = {}
    local totalValue = 0
    local anyCrit = false
    local invIds = {}
    local pendingByItemId = {}

    for pid, info in pairs(state.storedMap) do
        if info and info.itemId ~= nil then
            table.insert(invIds, info.itemId)
            pendingByItemId[info.itemId] = { pid = pid, value = info.value or 0 }
        end
    end

    if #invIds > 0 then
        local ok, invRes = pcall(function()
            return InventoryActionReal:InvokeServer("sell", invIds, nil)
        end)
        if ok and type(invRes) == "table" and invRes.ok ~= false then
            for _, meta in pairs(pendingByItemId) do
                state.storedMap[meta.pid] = nil
                table.insert(sales, {
                    id = meta.pid,
                    value = meta.value,
                    crit = false,
                })
            end
            totalValue = totalValue + (tonumber(invRes.value) or 0)
            if invRes.crit then anyCrit = true end
        end
    end

    local okPending, pendingRes = pcall(function()
        return SellReal:InvokeServer()
    end)
    if okPending and type(pendingRes) == "table" and pendingRes.ok then
        totalValue = totalValue + (tonumber(pendingRes.value) or 0)
        if pendingRes.crit then anyCrit = true end
        if type(pendingRes.sales) == "table" then
            for _, s in ipairs(pendingRes.sales) do
                table.insert(sales, s)
            end
        end
    end

    for pid, info in pairs(state.alreadySold) do
        table.insert(sales, { id = pid, value = info.value or 0, crit = false })
        totalValue = totalValue + (info.value or 0)
        state.alreadySold[pid] = nil
    end

    if #sales > 0 or totalValue > 0 then
        return {
            ok = true,
            value = totalValue,
            crit = anyCrit,
            sales = sales,
        }
    end
    return pendingRes or { ok = false, reason = "Nothing to sell" }
end

-- Wrappers para Remote Proxy e Speed (Instant Roll)
state.patchedRoll = function(_, reqCount, sellIds)
    local n = tonumber(reqCount) or 1
    if state.enabled and n > 1 then
        local target = math.clamp(math.floor(math.max(n, tonumber(state.multiTarget) or 4)), 2, 25)
        return performMultiRoll(target, sellIds)
    end
    local _, res = rollWithInfinite(reqCount, sellIds)
    return res
end

state.patchedSell = function(_, pid)
    if state.enabled and (pid == nil or state.alreadySold[pid] or state.storedMap[pid]) then
        return handleSellCall(pid)
    end
    return SellReal:InvokeServer(pid)
end

state.patchedStore = function(_, pid)
    if state.enabled and pid ~= nil then
        local stored = state.storedMap[pid]
        if stored and stored.itemId ~= nil then
            return { ok = true, itemId = stored.itemId }
        end
    end
    local _, res = storePendingWithInfinite(pid)
    return res
end

state.patchedGetInv = function(_, ...)
    local res = GetInventoryReal:InvokeServer(...)
    if state.infiniteStorage and type(res) == "table" then
        if type(res.capacity) == "number" and res.capacity < 900000 then
            state.realInvMax = res.capacity
        end
        res.capacity = 999999
        res.full = false
    end
    return res
end

if not state.fakeRoll then
    state.fakeRoll = { InvokeServer = function(self, ...) return state.patchedRoll(self, ...) end }
end
if not state.fakeSell then
    state.fakeSell = { InvokeServer = function(self, ...) return state.patchedSell(self, ...) end }
end
if not state.fakeStorePending then
    state.fakeStorePending = { InvokeServer = function(self, ...) return state.patchedStore(self, ...) end }
end
if not state.fakeGetInventory then
    state.fakeGetInventory = { InvokeServer = function(self, ...) return state.patchedGetInv(self, ...) end }
end

if not state.wrappedRollSpeed then
    state.wrappedRollSpeed = function(...)
        if state.instantRoll then
            return 10000
        end
        if state.origRollSpeed then
            return state.origRollSpeed(...)
        end
        return 3
    end
end

if not state.wrappedRwait then
    state.wrappedRwait = function(sec)
        if state.instantRoll then
            return 0
        end
        if state.origRwait then
            return state.origRwait(sec)
        end
        return task.wait(sec)
    end
end

if not state.wrappedRevealName then
    state.wrappedRevealName = function(reel, name, tier, prev)
        if state.instantRoll and state.origRevealName then
            return state.origRevealName(reel, name, tier, nil)
        end
        if state.origRevealName then
            return state.origRevealName(reel, name, tier, prev)
        end
    end
end

if not state.wrappedMeasure then
    state.wrappedMeasure = function(reel)
        if reel and not reel.main and (tonumber(reel.h) or 200) < 155 then
            local w = tonumber(reel.w) or 200
            local h = tonumber(reel.h) or 100
            local sw = math.clamp(math.floor(math.min((w - 20) / 9.4, math.max(7, (h - 46) / 1.85))), 7, 72)
            reel.slotWidth = sw
            reel.slotHeight = math.floor(sw * 1.58)
            reel.fontSize = math.floor(sw * 1.52)
            return
        end
        if state.origMeasure then
            return state.origMeasure(reel)
        end
    end
end

if not state.wrappedLayoutGrid then
    state.wrappedLayoutGrid = function()
        local cards = state.gridCardsRef
        local frame = state.gridFrameRef
        local modU = state.gridModUtilRef
        local relayoutFn = state.gridRelayoutRef
        if type(cards) ~= "table" or not frame then
            if state.origLayoutGrid then return state.origLayoutGrid() end
            return
        end
        local n = #cards
        if n == 0 then return end
        if n <= 4 and state.origLayoutGrid then
            return state.origLayoutGrid()
        end

        local sz = (modU and type(modU.local_) == "function" and modU.local_(frame)) or frame.AbsoluteSize
        local X, Y = sz.X, sz.Y
        local cols = (n <= 6 and 3) or (n <= 8 and 4) or (n <= 10 and 5) or (n <= 12 and 4) or 5
        local rows = math.ceil(n / cols)
        local gap = n >= 12 and 6 or 10
        local cellW = math.max(84, math.floor((X - gap * (cols - 1)) / cols))
        local cellH = math.max(72, math.floor((Y - gap * (rows - 1)) / rows))
        local compact = cellH < 130

        for i, v in ipairs(cards) do
            local rIdx = (i - 1) // cols
            local cIdx = (i - 1) % cols
            local rowCount = math.min(cols, n - rIdx * cols)
            local xPos = cIdx * (cellW + gap)
            if rowCount < cols then
                xPos = math.floor((X - (rowCount * cellW + (rowCount - 1) * gap)) / 2) + cIdx * (cellW + gap)
            end
            v.frame.Position = UDim2.fromOffset(xPos, rIdx * (cellH + gap))
            v.frame.Size = UDim2.fromOffset(cellW, cellH)
            v.w = cellW
            v.h = cellH
            if compact then
                local topBar = v.frame:FindFirstChild("Top")
                if topBar then
                    topBar.Position = UDim2.fromOffset(8, 4)
                    topBar.Size = UDim2.new(1, -16, 0, 18)
                end
                local botBar = v.frame:FindFirstChild("Bottom")
                if botBar then
                    botBar.Position = UDim2.new(0, 8, 1, -4)
                    botBar.Size = UDim2.new(1, -16, 0, 24)
                end
                if v.sell then
                    v.sell.Size = UDim2.new(0, math.min(110, math.floor(cellW * 0.56)), 1, 0)
                    v.sell.TextSize = 11
                end
                if v.card then
                    v.card.Position = UDim2.new(0.5, 0, 0.5, -1)
                end
            end
            if relayoutFn then
                relayoutFn(v)
            end
        end
    end
end

local function applyTimingTable(instant)
    local t = state.timingTable
    if type(t) ~= "table" then return end
    if not state.origTiming then
        state.origTiming = {
            FLICKER_RATE = t.FLICKER_RATE,
            ADD_FIRST = t.ADD_FIRST,
            LENGTH_PAUSE = t.LENGTH_PAUSE,
            REVEAL_TOTAL = t.REVEAL_TOTAL,
            REVEAL_MIN = t.REVEAL_MIN,
            REVEAL_MAX = t.REVEAL_MAX,
            HESITATE_JITTER = t.HESITATE_JITTER,
            BORDER_FLICKER_SLOW = t.BORDER_FLICKER_SLOW,
            BORDER_FLICKER_FAST = t.BORDER_FLICKER_FAST,
            HESITATE_BEFORE = {},
            BUILD_TIME = {},
        }
        if type(t.HESITATE_BEFORE) == "table" then
            for k, v in pairs(t.HESITATE_BEFORE) do state.origTiming.HESITATE_BEFORE[k] = v end
        end
        if type(t.BUILD_TIME) == "table" then
            for k, v in pairs(t.BUILD_TIME) do state.origTiming.BUILD_TIME[k] = v end
        end
    end

    if instant then
        t.ADD_FIRST = 0
        t.LENGTH_PAUSE = 0
        t.REVEAL_TOTAL = 0.005
        t.REVEAL_MIN = 0
        t.REVEAL_MAX = 0
        t.HESITATE_JITTER = 0
        t.BORDER_FLICKER_SLOW = 0.005
        t.BORDER_FLICKER_FAST = 0.005
        if type(t.HESITATE_BEFORE) == "table" then
            for k in pairs(t.HESITATE_BEFORE) do t.HESITATE_BEFORE[k] = 0 end
        end
        if type(t.BUILD_TIME) == "table" then
            for k in pairs(t.BUILD_TIME) do t.BUILD_TIME[k] = 0 end
        end
    else
        local o = state.origTiming
        t.FLICKER_RATE = o.FLICKER_RATE
        t.ADD_FIRST = o.ADD_FIRST
        t.LENGTH_PAUSE = o.LENGTH_PAUSE
        t.REVEAL_TOTAL = o.REVEAL_TOTAL
        t.REVEAL_MIN = o.REVEAL_MIN
        t.REVEAL_MAX = o.REVEAL_MAX
        t.HESITATE_JITTER = o.HESITATE_JITTER
        t.BORDER_FLICKER_SLOW = o.BORDER_FLICKER_SLOW
        t.BORDER_FLICKER_FAST = o.BORDER_FLICKER_FAST
        if type(t.HESITATE_BEFORE) == "table" then
            for k, v in pairs(o.HESITATE_BEFORE) do t.HESITATE_BEFORE[k] = v end
        end
        if type(t.BUILD_TIME) == "table" then
            for k, v in pairs(o.BUILD_TIME) do t.BUILD_TIME[k] = v end
        end
    end
end

-- Patch unico nas upvalues de GeneratorPad (Remotes + Speed + Timing)
local function patchGeneratorPad()
    if type(getgc) ~= "function" or not debug or type(debug.getupvalues) ~= "function" or type(debug.setupvalue) ~= "function" then
        warn("[YDX Roll Suite] getgc/debug.setupvalue indisponivel")
        return 0
    end
    local swapped = 0
    local genFns = {}

    for _, fn in ipairs(getgc(false)) do
        if type(fn) == "function" and not iscclosure(fn) then
            local okEnv, fenv = pcall(getfenv, fn)
            if okEnv and type(fenv) == "table" and (fenv.script == GenScript or (InvScript and fenv.script == InvScript) or (InvCacheMod and fenv.script == InvCacheMod)) then
                table.insert(genFns, fn)
                if fenv.script == GenScript then
                    local info = debug.getinfo(fn)
                    if info and info.name == "rollSpeed" and fn ~= state.wrappedRollSpeed then
                        state.origRollSpeed = fn
                    elseif info and info.name == "rwait" and fn ~= state.wrappedRwait then
                        state.origRwait = fn
                    elseif info and info.name == "revealName" and fn ~= state.wrappedRevealName then
                        state.origRevealName = fn
                    elseif info and info.name == "measure" and fn ~= state.wrappedMeasure then
                        state.origMeasure = fn
                    elseif info and info.name == "layoutGrid" and fn ~= state.wrappedLayoutGrid then
                        state.origLayoutGrid = fn
                        local okLG, lgUps = pcall(debug.getupvalues, fn)
                        if okLG and type(lgUps) == "table" then
                            for _, uv in pairs(lgUps) do
                                if typeof(uv) == "Instance" and uv:IsA("GuiObject") then
                                    state.gridFrameRef = uv
                                elseif type(uv) == "function" then
                                    state.gridRelayoutRef = uv
                                elseif type(uv) == "table" and type(uv.local_) == "function" then
                                    state.gridModUtilRef = uv
                                elseif type(uv) == "table" and not uv.local_ then
                                    state.gridCardsRef = uv
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    for _, fn in ipairs(genFns) do
        local okUp, ups = pcall(debug.getupvalues, fn)
        if okUp and type(ups) == "table" then
            for idx, val in pairs(ups) do
                if val == RollReal then
                    pcall(debug.setupvalue, fn, idx, state.fakeRoll)
                    swapped = swapped + 1
                elseif val == SellReal then
                    pcall(debug.setupvalue, fn, idx, state.fakeSell)
                    swapped = swapped + 1
                elseif val == StorePendingReal then
                    pcall(debug.setupvalue, fn, idx, state.fakeStorePending)
                    swapped = swapped + 1
                elseif val == GetInventoryReal then
                    pcall(debug.setupvalue, fn, idx, state.fakeGetInventory)
                    swapped = swapped + 1
                elseif state.origRollSpeed and val == state.origRollSpeed then
                    pcall(debug.setupvalue, fn, idx, state.wrappedRollSpeed)
                    swapped = swapped + 1
                elseif state.origRwait and val == state.origRwait then
                    pcall(debug.setupvalue, fn, idx, state.wrappedRwait)
                    swapped = swapped + 1
                elseif state.origRevealName and val == state.origRevealName then
                    pcall(debug.setupvalue, fn, idx, state.wrappedRevealName)
                    swapped = swapped + 1
                elseif state.origMeasure and val == state.origMeasure then
                    pcall(debug.setupvalue, fn, idx, state.wrappedMeasure)
                    swapped = swapped + 1
                elseif state.origLayoutGrid and val == state.origLayoutGrid then
                    pcall(debug.setupvalue, fn, idx, state.wrappedLayoutGrid)
                    swapped = swapped + 1
                elseif type(val) == "table" and val.REVEAL_TOTAL ~= nil and val.ADD_FIRST ~= nil then
                    state.timingTable = val
                end
            end
        end
    end
    applyTimingTable(state.instantRoll)
    return swapped
end

local swappedCount = patchGeneratorPad()

-- Destravar MultiRoll = 4 & Storage Infinito (999999 + Auto-Free no Servidor)
local function enforceInfiniteStorage()
    if state.infiniteStorage then
        local cCap = tonumber(LocalPlayer:GetAttribute("InventoryCapacity")) or 0
        local cMax = tonumber(LocalPlayer:GetAttribute("InventoryMax")) or 0
        if cCap > 0 and cCap < 900000 then state.realInvMax = cCap end
        if cMax > 0 and cMax < 900000 then state.realInvMax = cMax end
        if cCap ~= 999999 then LocalPlayer:SetAttribute("InventoryCapacity", 999999) end
        if cMax ~= 999999 then LocalPlayer:SetAttribute("InventoryMax", 999999) end
    else
        local restore = tonumber(state.realInvMax) or 65
        if (tonumber(LocalPlayer:GetAttribute("InventoryCapacity")) or 0) >= 900000 then
            LocalPlayer:SetAttribute("InventoryCapacity", restore)
        end
        if (tonumber(LocalPlayer:GetAttribute("InventoryMax")) or 0) >= 900000 then
            LocalPlayer:SetAttribute("InventoryMax", restore)
        end
    end
end

enforceInfiniteStorage()
for _, attrName in ipairs({ "InventoryCapacity", "InventoryMax" }) do
    table.insert(state.conns, LocalPlayer:GetAttributeChangedSignal(attrName):Connect(function()
        if state.infiniteStorage then
            local v = tonumber(LocalPlayer:GetAttribute(attrName)) or 0
            if v > 0 and v < 900000 then
                state.realInvMax = v
                task.defer(enforceInfiniteStorage)
            end
        end
    end))
end

-- Destravar MultiRoll = 4 no LocalPlayer
local function enforceMultiRoll()
    if not state.enabled then return end
    local cur = tonumber(LocalPlayer:GetAttribute("MultiRoll")) or 1
    if cur < 4 then
        LocalPlayer:SetAttribute("MultiRoll", 4)
    end
end

enforceMultiRoll()
table.insert(state.conns, LocalPlayer:GetAttributeChangedSignal("MultiRoll"):Connect(function()
    if state.enabled then
        task.defer(enforceMultiRoll)
    end
end))

-- Selecionar automaticamente X4 na UI
local function selectX4Picker()
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pgui then return end
    local genUI = pgui:FindFirstChild("GeneratorUI")
    local picker = genUI and genUI:FindFirstChild("Window")
        and genUI.Window:FindFirstChild("Footer")
        and genUI.Window.Footer:FindFirstChild("MultiPicker")
    local x4 = picker and picker:FindFirstChild("X4")
    if x4 then
        local mt = tonumber(state.multiTarget) or 4
        if mt > 4 then
            x4.Text = "x" .. tostring(mt)
        end
        if type(firesignal) == "function" then
            pcall(firesignal, x4.Activated)
        elseif type(getconnections) == "function" then
            for _, c in ipairs(getconnections(x4.Activated)) do
                if type(c.Function) == "function" then
                    task.spawn(c.Function)
                end
            end
        end
    end
end

-- Visual Luck Override no HUD (opcional, rotulado claramente como visual se > 0)
local function applyVisualLuck()
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    local genUI = pgui and pgui:FindFirstChild("GeneratorUI")
    if not genUI then return end
    local luckVal = genUI:FindFirstChild("Window")
        and genUI.Window:FindFirstChild("Body")
        and genUI.Window.Body:FindFirstChild("Stage")
        and genUI.Window.Body.Stage:FindFirstChild("StageChips")
        and genUI.Window.Body.Stage.StageChips:FindFirstChild("LuckChip")
        and genUI.Window.Body.Stage.StageChips.LuckChip:FindFirstChild("Value")
    if not luckVal or not luckVal:IsA("TextLabel") then return end

    local realBase = tonumber(LocalPlayer:GetAttribute("Luck")) or 1
    local evMult = (Events and type(Events.mult) == "function" and Events.mult("luck")) or 1
    local target = nil
    if state.visualLuckValue > 0 then
        target = state.visualLuckValue
    elseif state.visualLuckMult > 0 then
        target = realBase * evMult * state.visualLuckMult
    else
        target = realBase * evMult
    end
    if Config and type(Config.luckText) == "function" then
        luckVal.Text = Config.luckText(target)
    else
        luckVal.Text = string.format("x%g", math.floor(target * 10 + 0.5) / 10)
    end
end

table.insert(state.conns, LocalPlayer:GetAttributeChangedSignal("Luck"):Connect(function()
    if (tonumber(state.visualLuckValue) or 0) > 0 or (tonumber(state.visualLuckMult) or 0) > 0 then
        task.defer(applyVisualLuck)
    end
end))

-- Auto Arcade Luck (boost REAL no servidor de ate 5x via Remotes.Arcade)
local function startArcadeLuckLoop()
    if state.arcadeThread then
        pcall(task.cancel, state.arcadeThread)
        state.arcadeThread = nil
    end
    if not state.autoArcadeLuck or not ArcadeReal then return end
    state.arcadeThread = task.spawn(function()
        while state.autoArcadeLuck do
            pcall(function()
                ArcadeReal:InvokeServer("start", "blocks")
            end)
            -- 2.2s acumula ~1.6x-2.0x real constante (teto server = 5x em ~10s)
            local waited = 0
            while waited < 2.2 and state.autoArcadeLuck do
                task.wait(0.25)
                waited = waited + 0.25
            end
            if not state.autoArcadeLuck then break end
            pcall(function()
                ArcadeReal:InvokeServer("result", "blocks", 12000)
            end)
            task.wait(0.15)
        end
    end)
end

startArcadeLuckLoop()

-- Turbo Farm Headless Loop: gira direto no limite maximo do servidor (~2 nomes a cada ~0.2s)
-- sem esperar UI do Grid, vendendo os descartados na mesma chamada Roll e guardando os raros
local function startTurboFarmLoop()
    if state.turboThread then
        pcall(task.cancel, state.turboThread)
        state.turboThread = nil
    end
    if not state.turboFarm then return end
    state.turboThread = task.spawn(function()
        local sellIds = {}
        while state.turboFarm do
            local ok, res = rollWithInfinite(4, sellIds)
            if ok and type(res) == "table" and res.ok then
                table.clear(sellIds)
                local batch = {}
                appendRollResults(batch, res)
                for _, item in ipairs(batch) do
                    if type(item) == "table" and item.id ~= nil then
                        local dec = decideAutoSell(item)
                        if dec == "sell" or (AutoSell and AutoSell.config and not AutoSell.config.enabled and (tonumber(item.odds) or 0) < 500) then
                            table.insert(sellIds, item.id)
                        else
                            storePendingWithInfinite(item.id)
                        end
                    end
                end
            elseif ok and type(res) == "table" and tostring(res.reason):lower():find("moment") then
                task.wait()
            elseif ok and type(res) == "table" and res.reason == "NoMoney" then
                table.clear(sellIds)
                task.wait(0.3)
            else
                task.wait(0.1)
            end
        end
        if #sellIds > 0 then
            pcall(function() SellReal:InvokeServer() end)
        end
    end)
end

startTurboFarmLoop()

local function startAutoMarketLoop()
    if state.marketThread then
        pcall(task.cancel, state.marketThread)
        state.marketThread = nil
    end
    if not state.autoMarket then return end
    local invChanged = Remotes:FindFirstChild("InventoryChanged")
    if invChanged and invChanged:IsA("RemoteEvent") then
        table.insert(state.conns, invChanged.OnClientEvent:Connect(function()
            if state.autoMarket then
                task.delay(0.15, tryAutoListMarket)
            end
        end))
    end
    state.marketThread = task.spawn(function()
        tryAutoListMarket()
        while state.autoMarket do
            task.wait(1.2)
            if state.autoMarket then
                tryAutoListMarket()
            end
        end
    end)
end

startAutoMarketLoop()

task.spawn(function()
    task.wait(0.15)
    enforceMultiRoll()
    selectX4Picker()
end)

-- Painel compacto + Mini Pill arrastavel [RightShift]
local function buildHud()
    local parentGui = (type(gethui) == "function" and gethui()) or CoreGui
    local sg = Instance.new("ScreenGui")
    sg.Name = "YdxRoll4xHud"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(220, 30)
    pill.Position = UDim2.new(0.5, -110, 0, 8)
    pill.BackgroundColor3 = Color3.fromRGB(14, 19, 30)
    pill.BorderSizePixel = 0
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.TextColor3 = Color3.fromRGB(74, 222, 128)
    pill.Text = "YDX 4x + INSTANT | MENU [RShift]"
    pill.AutoButtonColor = false
    pill.Parent = sg
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
    local pillStroke = Instance.new("UIStroke", pill)
    pillStroke.Color = Color3.fromRGB(34, 197, 94)
    pillStroke.Thickness = 1.3

    local panel = Instance.new("Frame")
    panel.Size = UDim2.fromOffset(274, 448)
    panel.Position = UDim2.new(0, 18, 0.5, -224)
    panel.BackgroundColor3 = Color3.fromRGB(14, 18, 28)
    panel.BorderSizePixel = 0
    panel.Visible = false
    panel.Active = true
    panel.Draggable = true
    panel.Parent = sg
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
    local pStroke = Instance.new("UIStroke", panel)
    pStroke.Color = Color3.fromRGB(56, 189, 248)
    pStroke.Thickness = 1.4

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -24, 0, 28)
    title.Position = UDim2.fromOffset(12, 8)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 13
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(241, 245, 249)
    title.Text = "ROLL A USERNAME // YDX"
    title.Parent = panel

    local function makeToggle(y, labelText, getVal, onToggle)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -24, 0, 32)
        btn.Position = UDim2.fromOffset(12, y)
        btn.BackgroundColor3 = Color3.fromRGB(24, 32, 48)
        btn.BorderSizePixel = 0
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 11
        btn.AutoButtonColor = false
        btn.Parent = panel
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
        local function refresh()
            local v = getVal()
            btn.Text = labelText .. (v and ": ON" or ": OFF")
            btn.TextColor3 = v and Color3.fromRGB(74, 222, 128) or Color3.fromRGB(248, 113, 113)
            btn.BackgroundColor3 = v and Color3.fromRGB(20, 42, 36) or Color3.fromRGB(38, 24, 30)
        end
        btn.Activated:Connect(function()
            onToggle()
            refresh()
        end)
        refresh()
        return refresh
    end

    makeToggle(42, "Multi-Roll Custom (X4+)", function() return state.enabled end, function()
        state.enabled = not state.enabled
        if state.enabled then
            enforceMultiRoll()
            selectX4Picker()
        end
    end)

    local countRow = Instance.new("Frame")
    countRow.Size = UDim2.new(1, -24, 0, 26)
    countRow.Position = UDim2.fromOffset(12, 78)
    countRow.BackgroundTransparency = 1
    countRow.Parent = panel
    local countLayout = Instance.new("UIListLayout", countRow)
    countLayout.FillDirection = Enum.FillDirection.Horizontal
    countLayout.Padding = UDim.new(0, 6)

    local countOpts = { 4, 6, 10, 20 }
    local cBtns = {}
    local function syncPickerBadge()
        local pgui = LocalPlayer:FindFirstChild("PlayerGui")
        local genUI = pgui and pgui:FindFirstChild("GeneratorUI")
        local x4 = genUI and genUI:FindFirstChild("Window")
            and genUI.Window:FindFirstChild("Footer")
            and genUI.Window.Footer:FindFirstChild("MultiPicker")
            and genUI.Window.Footer.MultiPicker:FindFirstChild("X4")
        if x4 then
            x4.Text = "x" .. tostring(state.multiTarget)
        end
    end
    local function paintCounts()
        for _, info in ipairs(cBtns) do
            local active = (state.multiTarget == info.val)
            info.btn.BackgroundColor3 = active and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(30, 41, 59)
            info.btn.TextColor3 = active and Color3.fromRGB(15, 23, 42) or Color3.fromRGB(226, 232, 240)
        end
        syncPickerBadge()
    end
    for _, cv in ipairs(countOpts) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.25, -4.5, 1, 0)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Text = tostring(cv) .. "x"
        b.AutoButtonColor = false
        b.Parent = countRow
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(function()
            state.multiTarget = cv
            paintCounts()
            if state.enabled then
                enforceMultiRoll()
                selectX4Picker()
            end
        end)
        table.insert(cBtns, { btn = b, val = cv })
    end
    paintCounts()

    makeToggle(112, "Instant Roll (Zero Anim)", function() return state.instantRoll end, function()
        state.instantRoll = not state.instantRoll
        applyTimingTable(state.instantRoll)
    end)

    makeToggle(150, "Storage Infinito (Smart)", function() return state.infiniteStorage end, function()
        state.infiniteStorage = not state.infiniteStorage
        enforceInfiniteStorage()
    end)

    makeToggle(188, "Turbo Farm (Headless 2x/0.2s)", function() return state.turboFarm end, function()
        state.turboFarm = not state.turboFarm
        startTurboFarmLoop()
    end)

    makeToggle(226, "Auto Market (>20k)", function() return state.autoMarket end, function()
        state.autoMarket = not state.autoMarket
        if state.autoMarket then
            startAutoMarketLoop()
        elseif state.marketThread then
            pcall(task.cancel, state.marketThread)
            state.marketThread = nil
        end
    end)

    local marketLabel = Instance.new("TextLabel")
    marketLabel.Size = UDim2.new(1, -24, 0, 16)
    marketLabel.Position = UDim2.fromOffset(12, 260)
    marketLabel.BackgroundTransparency = 1
    marketLabel.Font = Enum.Font.Gotham
    marketLabel.TextSize = 10
    marketLabel.TextXAlignment = Enum.TextXAlignment.Left
    marketLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    marketLabel.Text = state.marketStatusText or "Market (>20k): --"
    marketLabel.Parent = panel
    state.onMarketUpdate = function()
        marketLabel.Text = state.marketStatusText or "Market (>20k): --"
    end

    local mRow = Instance.new("Frame")
    mRow.Size = UDim2.new(1, -24, 0, 26)
    mRow.Position = UDim2.fromOffset(12, 278)
    mRow.BackgroundTransparency = 1
    mRow.Parent = panel
    local mLayout = Instance.new("UIListLayout", mRow)
    mLayout.FillDirection = Enum.FillDirection.Horizontal
    mLayout.Padding = UDim.new(0, 6)

    local mMults = {
        { label = "1.5x", val = 1.5 },
        { label = "2x",   val = 2 },
        { label = "3x",   val = 3 },
        { label = "5x",   val = 5 },
    }
    local mBtns = {}
    local function paintMMults()
        for _, info in ipairs(mBtns) do
            local active = (state.marketPriceMult == info.val)
            info.btn.BackgroundColor3 = active and Color3.fromRGB(34, 197, 94) or Color3.fromRGB(30, 41, 59)
            info.btn.TextColor3 = active and Color3.fromRGB(15, 23, 42) or Color3.fromRGB(226, 232, 240)
        end
    end
    for _, mp in ipairs(mMults) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.25, -4.5, 1, 0)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Text = "MKT " .. mp.label
        b.AutoButtonColor = false
        b.Parent = mRow
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(function()
            state.marketPriceMult = mp.val
            paintMMults()
        end)
        table.insert(mBtns, { btn = b, val = mp.val })
    end
    paintMMults()

    local arcadeLabel = Instance.new("TextLabel")
    arcadeLabel.Size = UDim2.new(1, -24, 0, 16)
    arcadeLabel.Position = UDim2.fromOffset(12, 346)
    arcadeLabel.BackgroundTransparency = 1
    arcadeLabel.Font = Enum.Font.Gotham
    arcadeLabel.TextSize = 10
    arcadeLabel.TextXAlignment = Enum.TextXAlignment.Left
    arcadeLabel.TextColor3 = Color3.fromRGB(148, 163, 184)
    arcadeLabel.Text = "ArcadeLuck Server (Real, max 5x): --"
    arcadeLabel.Parent = panel

    makeToggle(310, "Auto Arcade Luck (Real)", function() return state.autoArcadeLuck end, function()
        state.autoArcadeLuck = not state.autoArcadeLuck
        startArcadeLuckLoop()
    end)

    table.insert(state.conns, LocalPlayer:GetAttributeChangedSignal("ArcadeLuck"):Connect(function()
        local al = tonumber(LocalPlayer:GetAttribute("ArcadeLuck")) or 1
        arcadeLabel.Text = string.format("ArcadeLuck Server (Real, max 5x): x%.1f", al)
    end))

    local visTitle = Instance.new("TextLabel")
    visTitle.Size = UDim2.new(1, -24, 0, 16)
    visTitle.Position = UDim2.fromOffset(12, 368)
    visTitle.BackgroundTransparency = 1
    visTitle.Font = Enum.Font.GothamBold
    visTitle.TextSize = 10
    visTitle.TextXAlignment = Enum.TextXAlignment.Left
    visTitle.TextColor3 = Color3.fromRGB(250, 204, 21)
    visTitle.Text = "LUCK HUD [Visual Only - RNG is Server]:"
    visTitle.Parent = panel

    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 28)
    row.Position = UDim2.fromOffset(12, 388)
    row.BackgroundTransparency = 1
    row.Parent = panel
    local layout = Instance.new("UIListLayout", row)
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.Padding = UDim.new(0, 6)

    local presets = {
        { label = "REAL", val = 0 },
        { label = "100x", val = 100 },
        { label = "500x", val = 500 },
        { label = "1000x", val = 1000 },
    }
    local pBtns = {}
    local function paintPresets()
        for _, info in ipairs(pBtns) do
            local active = (state.visualLuckValue == info.val)
            info.btn.BackgroundColor3 = active and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(30, 41, 59)
            info.btn.TextColor3 = active and Color3.fromRGB(15, 23, 42) or Color3.fromRGB(226, 232, 240)
        end
    end
    for _, p in ipairs(presets) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(0.25, -4.5, 1, 0)
        b.BorderSizePixel = 0
        b.Font = Enum.Font.GothamBold
        b.TextSize = 11
        b.Text = p.label
        b.AutoButtonColor = false
        b.Parent = row
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(function()
            state.visualLuckValue = p.val
            applyVisualLuck()
            paintPresets()
        end)
        table.insert(pBtns, { btn = b, val = p.val })
    end
    paintPresets()

    local note = Instance.new("TextLabel")
    note.Size = UDim2.new(1, -24, 0, 18)
    note.Position = UDim2.fromOffset(12, 422)
    note.BackgroundTransparency = 1
    note.Font = Enum.Font.Gotham
    note.TextSize = 10
    note.TextXAlignment = Enum.TextXAlignment.Left
    note.TextColor3 = Color3.fromRGB(148, 163, 184)
    note.Text = "Luck 100x nao altera RNG do servidor (so Visual + Arcade)"
    note.Parent = panel

    pill.Activated:Connect(function()
        panel.Visible = not panel.Visible
    end)

    table.insert(state.conns, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.RightShift then
            panel.Visible = not panel.Visible
        end
    end))

    sg.Parent = parentGui
    state.gui = sg
end

pcall(buildHud)
print(string.format("[YDX] 4x + Instant Roll + Auto Arcade Luck ativado! (upvals=%d)", swappedCount))
