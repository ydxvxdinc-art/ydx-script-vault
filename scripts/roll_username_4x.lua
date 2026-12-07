-- Roll a Username (PlaceId 92988546226876 / GameId 10777301850)
-- 4x Multi-Roll Unlocker: desbloqueia X4 e abre 4 nomes reais por giro no GeneratorPad
-- Usa Proxy de Upvalues puro em Luau (sem hookmetamethod/__namecall -> zero bugs de yield)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 15)
local Nameroll = ReplicatedStorage:WaitForChild("Nameroll", 15)
if not Nameroll then
    warn("[YDX 4x Roll] Nameroll folder not found")
    return
end

local Remotes = Nameroll:WaitForChild("Remotes", 15)
local GenScript = PlayerScripts and PlayerScripts:WaitForChild("GeneratorPad", 15)

local AutoSell = nil
pcall(function()
    local mod = Nameroll:FindFirstChild("AutoSell")
    if mod then
        AutoSell = require(mod)
    end
end)

local env = (type(getgenv) == "function" and getgenv()) or _G
if not env.__YDX_ROLL4X_STATE then
    env.__YDX_ROLL4X_STATE = {
        enabled = true,
        conns = {},
        alreadySold = {},
        storedMap = {},
        gui = nil,
        realRoll = nil,
        realSell = nil,
        realStorePending = nil,
        realInventoryAction = nil,
        fakeRoll = nil,
        fakeSell = nil,
        fakeStorePending = nil,
        patchedRoll = nil,
        patchedSell = nil,
        patchedStore = nil,
        handler = nil,
    }
end

local state = env.__YDX_ROLL4X_STATE

-- Garantir que qualquer handler antigo de __namecall nao interfira
state.handler = nil
state.enabled = true

for _, conn in ipairs(state.conns) do
    pcall(function() conn:Disconnect() end)
end
table.clear(state.conns)
if state.gui then
    pcall(function() state.gui:Destroy() end)
    state.gui = nil
end
table.clear(state.alreadySold)
table.clear(state.storedMap)

-- Guardar sempre os RemoteFunctions reais (mesmo em re-execucoes)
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

local RollReal = state.realRoll
local SellReal = state.realSell
local StorePendingReal = state.realStorePending
local InventoryActionReal = state.realInventoryAction

local function isNewBestResult(r)
    if type(r) ~= "table" then return false end
    if r.record then return true end
    local best = tonumber(LocalPlayer:GetAttribute("BestRollOdds")) or 0
    local odds = tonumber(r.odds) or 0
    return odds > best
end

local function decideAutoSell(r)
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
    if type(res) ~= "table" then return 0 end
    local added = 0
    if type(res.results) == "table" and #res.results > 0 then
        for _, item in ipairs(res.results) do
            table.insert(dst, item)
            added = added + 1
        end
    elseif res.name then
        table.insert(dst, res)
        added = added + 1
    end
    return added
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

    local ok1, res1 = pcall(function()
        return RollReal:InvokeServer(requestedCount, serverSellIds)
    end)
    if not ok1 or type(res1) ~= "table" or not res1.ok then
        return res1
    end

    local collected = {}
    appendRollResults(collected, res1)

    local totalCost = tonumber(res1.cost) or 0
    local lastRaw = res1
    local extraSoldEcho = {}

    if type(prevAutoSellIds) == "table" then
        for _, pid in ipairs(prevAutoSellIds) do
            table.insert(extraSoldEcho, pid)
        end
    end

    while #collected < requestedCount do
        local prevItem = collected[#collected]
        local nextSellIds = {}
        local canContinue = true

        if prevItem and prevItem.id ~= nil then
            local dec = decideAutoSell(prevItem)
            if dec == "sell" then
                table.insert(nextSellIds, prevItem.id)
                state.alreadySold[prevItem.id] = {
                    value = tonumber(prevItem.value) or 0,
                    crit = false,
                }
            else
                local stOk, stRes = pcall(function()
                    return StorePendingReal:InvokeServer(prevItem.id)
                end)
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

        if not canContinue then
            break
        end

        local okNext, resNext = false, nil
        for _ = 1, 16 do
            okNext, resNext = pcall(function()
                return RollReal:InvokeServer(1, nextSellIds)
            end)
            if okNext and type(resNext) == "table" then
                if resNext.ok then
                    break
                end
                if tostring(resNext.reason):lower():find("moment") then
                    task.wait(0.06)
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

        local added = appendRollResults(collected, resNext)
        if added <= 0 then
            break
        end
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

-- Criar / atualizar Proxies puros em Luau (mantendo a mesma referencia de tabela entre re-execucoes)
state.patchedRoll = function(_, reqCount, sellIds)
    local n = tonumber(reqCount) or 1
    if state.enabled and n > 1 then
        return performMultiRoll(math.clamp(math.floor(n), 1, 4), sellIds)
    end
    return RollReal:InvokeServer(reqCount, sellIds)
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
    return StorePendingReal:InvokeServer(pid)
end

if not state.fakeRoll then
    state.fakeRoll = {
        InvokeServer = function(self, ...)
            return state.patchedRoll(self, ...)
        end,
    }
end
if not state.fakeSell then
    state.fakeSell = {
        InvokeServer = function(self, ...)
            return state.patchedSell(self, ...)
        end,
    }
end
if not state.fakeStorePending then
    state.fakeStorePending = {
        InvokeServer = function(self, ...)
            return state.patchedStore(self, ...)
        end,
    }
end

-- Injetar os Proxies diretamente nas upvalues do GeneratorPad (sem metamethod!)
local function patchGeneratorPad()
    if type(getgc) ~= "function" or not debug or type(debug.getupvalues) ~= "function" or type(debug.setupvalue) ~= "function" then
        warn("[YDX 4x Roll] getgc/debug.setupvalue indisponivel")
        return 0
    end
    local swapped = 0
    for _, fn in ipairs(getgc(false)) do
        if type(fn) == "function" and not iscclosure(fn) then
            local okEnv, fenv = pcall(getfenv, fn)
            if okEnv and type(fenv) == "table" and fenv.script == GenScript then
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
                        end
                    end
                end
            end
        end
    end
    return swapped
end

local swappedCount = patchGeneratorPad()

-- Destravar MultiRoll = 4 no LocalPlayer e impedir downgrade pelo servidor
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

-- Selecionar automaticamente X4 na UI do GeneratorPad
local function selectX4Picker()
    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pgui then return end
    local genUI = pgui:FindFirstChild("GeneratorUI")
    local picker = genUI and genUI:FindFirstChild("Window")
        and genUI.Window:FindFirstChild("Footer")
        and genUI.Window.Footer:FindFirstChild("MultiPicker")
    local x4 = picker and picker:FindFirstChild("X4")
    if x4 then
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

task.spawn(function()
    task.wait(0.15)
    enforceMultiRoll()
    selectX4Picker()
end)

-- Mini HUD discreto (gethui/CoreGui) para ligar/desligar rapido [RightShift]
local function buildHud()
    local parentGui = (type(gethui) == "function" and gethui()) or CoreGui
    local sg = Instance.new("ScreenGui")
    sg.Name = "YdxRoll4xHud"
    sg.ResetOnSpawn = false
    sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(172, 32)
    pill.Position = UDim2.new(0.5, -86, 0, 10)
    pill.BackgroundColor3 = Color3.fromRGB(16, 22, 34)
    pill.BorderSizePixel = 0
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 12
    pill.TextColor3 = Color3.fromRGB(74, 222, 128)
    pill.Text = "4x GIRO: ON  [RShift]"
    pill.AutoButtonColor = false
    pill.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = pill

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(34, 197, 94)
    stroke.Thickness = 1.4
    stroke.Parent = pill

    local function syncVisual()
        if state.enabled then
            pill.Text = "4x GIRO: ON  [RShift]"
            pill.TextColor3 = Color3.fromRGB(74, 222, 128)
            stroke.Color = Color3.fromRGB(34, 197, 94)
        else
            pill.Text = "4x GIRO: OFF [RShift]"
            pill.TextColor3 = Color3.fromRGB(248, 113, 113)
            stroke.Color = Color3.fromRGB(239, 68, 68)
        end
    end

    pill.Activated:Connect(function()
        state.enabled = not state.enabled
        syncVisual()
        if state.enabled then
            enforceMultiRoll()
            selectX4Picker()
        end
    end)

    table.insert(state.conns, UserInputService.InputBegan:Connect(function(inp, gp)
        if gp then return end
        if inp.KeyCode == Enum.KeyCode.RightShift then
            pill.Visible = not pill.Visible
        end
    end))

    sg.Parent = parentGui
    state.gui = sg
end

pcall(buildHud)
print(string.format("[YDX] 4x Multi-Roll Proxy ativado! (upvals=%d) X4 selecionado.", swappedCount))
