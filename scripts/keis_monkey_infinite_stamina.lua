-- [KEIS] jogo de macaco sem titulo (PlaceId 78203199643918) - Stealth Infinite Stamina Bypass
-- Zero _G globals | Zero PlayerGui footprint | Zero MovementDictionary mutation | Zero extra Heartbeat loops

local env = (type(getgenv) == "function" and getgenv()) or {}
if env.__YDX_MK_STAM_CLEANUP then
    pcall(env.__YDX_MK_STAM_CLEANUP)
end

local cloneRef = (type(cloneref) == "function" and cloneref) or function(inst) return inst end
local wrapClosure = (type(newcclosure) == "function" and newcclosure) or function(fn) return fn end

local Players = cloneRef(game:GetService("Players"))
local ReplicatedStorage = cloneRef(game:GetService("ReplicatedStorage"))
local RunService = cloneRef(game:GetService("RunService"))
local UserInputService = cloneRef(game:GetService("UserInputService"))
local CoreGui = cloneRef(game:GetService("CoreGui"))

local Source = ReplicatedStorage:FindFirstChild("Source")
local RepDict = Source and Source:FindFirstChild("ReplicatedDictionaries")
local MoveDictMod = RepDict and RepDict:FindFirstChild("MovementDictionary")
if not MoveDictMod then
    warn("[STEALTH STAMINA] MovementDictionary nao encontrado neste PlaceId (" .. tostring(game.PlaceId) .. "). Entre no [KEIS] jogo de macaco e execute novamente.")
    return
end

local MovementDictionary = require(MoveDictMod)

local State = {
    Enabled = true,
    Mode = "STEALTH", -- "STEALTH" (drena natural + recarrega antes de zerar) | "FULL" (100% constante)
    SurgeActive = false,
}

local Connections = {}
local HookedFn = nil
local OrigStep = env.__YDX_MK_ORIG_STEP
local StamIdx = env.__YDX_MK_STAM_IDX
local ExhIdx = env.__YDX_MK_EXH_IDX
local UiRoot = nil

local function LocateStepFunction()
    if HookedFn and StamIdx and ExhIdx then
        return HookedFn, StamIdx, ExhIdx
    end
    if type(getconnections) ~= "function" or not debug or type(debug.getupvalues) ~= "function" then
        return nil
    end

    for _, conn in ipairs(getconnections(RunService.Heartbeat)) do
        local fn = conn.Function
        if fn then
            local ok, uvs = pcall(debug.getupvalues, fn)
            if ok and type(uvs) == "table" then
                for idx, val in pairs(uvs) do
                    if val == MovementDictionary then
                        local sIdx = idx + 4
                        local eIdx = idx + 5
                        if type(uvs[idx + 3]) == "function" and type(uvs[sIdx]) == "number" and type(uvs[eIdx]) == "boolean" then
                            HookedFn = fn
                            StamIdx = sIdx
                            ExhIdx = eIdx
                            return fn, sIdx, eIdx
                        end
                        for k = idx + 1, idx + 12 do
                            if type(uvs[k]) == "function" and type(uvs[k + 1]) == "number" and type(uvs[k + 2]) == "boolean" then
                                HookedFn = fn
                                StamIdx = k + 1
                                ExhIdx = k + 2
                                return fn, k + 1, k + 2
                            end
                        end
                    end
                end
            end
        end
    end
    return nil
end

local stepFn, sIdx, eIdx = LocateStepFunction()
if stepFn and type(hookfunction) == "function" then
    env.__YDX_MK_STAM_IDX = sIdx
    env.__YDX_MK_EXH_IDX = eIdx

    env.__YDX_MK_STEP_FILTER = function(dt)
        if not State.Enabled or type(dt) ~= "number" or not debug or type(debug.getupvalue) ~= "function" then
            return
        end
        local maxStam = MovementDictionary.StaminaMax or 4
        local okS, curStam = pcall(debug.getupvalue, stepFn, sIdx)
        local okE, isExh = pcall(debug.getupvalue, stepFn, eIdx)

        if okE and isExh == true then
            pcall(debug.setupvalue, stepFn, eIdx, false)
        end

        if okS and type(curStam) == "number" then
            if State.Mode == "FULL" then
                pcall(debug.setupvalue, stepFn, sIdx, maxStam)
            else
                local floorMin = maxStam * 0.34
                local topCap = maxStam * 0.96
                if curStam <= floorMin then
                    State.SurgeActive = true
                elseif curStam >= topCap then
                    State.SurgeActive = false
                end

                if State.SurgeActive then
                    local nextVal = math.min(maxStam, curStam + dt * (2.6 + (MovementDictionary.StaminaRegen or 0.7)))
                    pcall(debug.setupvalue, stepFn, sIdx, nextVal)
                elseif curStam < (maxStam * 0.32) then
                    pcall(debug.setupvalue, stepFn, sIdx, floorMin + 0.05)
                end
            end
        end
    end

    if not env.__YDX_MK_ORIG_STEP then
        local function PermanentHook(dt, ...)
            local f = env.__YDX_MK_STEP_FILTER
            if f then
                pcall(f, dt)
            end
            return env.__YDX_MK_ORIG_STEP(dt, ...)
        end
        env.__YDX_MK_ORIG_STEP = hookfunction(stepFn, wrapClosure(PermanentHook))
    end
elseif stepFn then
    -- Fallback caso executor nao tenha hookfunction: usa conexao unica leve em Heartbeat
    table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
        if not State.Enabled or not debug or type(debug.setupvalue) ~= "function" then return end
        local maxStam = MovementDictionary.StaminaMax or 4
        local okS, curStam = pcall(debug.getupvalue, stepFn, sIdx)
        pcall(debug.setupvalue, stepFn, eIdx, false)
        if okS and type(curStam) == "number" then
            if State.Mode == "FULL" then
                pcall(debug.setupvalue, stepFn, sIdx, maxStam)
            elseif curStam <= maxStam * 0.34 then
                State.SurgeActive = true
            elseif curStam >= maxStam * 0.96 then
                State.SurgeActive = false
            end
            if State.SurgeActive then
                pcall(debug.setupvalue, stepFn, sIdx, math.min(maxStam, curStam + dt * 3.0))
            end
        end
    end))
end

-- Stealth UI inside gethui() / CoreGui (zero PlayerGui detection)
local function GetSafeGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    return CoreGui
end

local safeParent = GetSafeGuiParent()
if safeParent then
    local old = safeParent:FindFirstChild("PerfOverlayMonitor")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "PerfOverlayMonitor"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = safeParent
    UiRoot = sg

    local pill = Instance.new("TextButton")
    pill.Name = "Badge"
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 10)
    pill.Size = UDim2.fromOffset(310, 24)
    pill.BackgroundColor3 = Color3.fromRGB(10, 15, 25)
    pill.BackgroundTransparency = 0.18
    pill.BorderSizePixel = 0
    pill.AutoButtonColor = false
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 10
    pill.Parent = sg
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 7)
    local stroke = Instance.new("UIStroke", pill)
    stroke.Thickness = 1

    local function RefreshUI()
        if State.Enabled then
            local m = (State.Mode == "STEALTH") and "BYPASS STEALTH" or "FULL 100%"
            pill.Text = string.format("STAMINA: %s · [RShift] Modo · [F6] ON/OFF", m)
            pill.TextColor3 = Color3.fromRGB(74, 222, 128)
            stroke.Color = Color3.fromRGB(74, 222, 128)
        else
            pill.Text = "STAMINA: OFF · [F6] ON/OFF · [End] Ocultar"
            pill.TextColor3 = Color3.fromRGB(148, 163, 184)
            stroke.Color = Color3.fromRGB(71, 85, 105)
        end
    end

    pill.MouseButton1Click:Connect(function()
        State.Enabled = not State.Enabled
        State.SurgeActive = false
        RefreshUI()
    end)

    table.insert(Connections, UserInputService.InputBegan:Connect(function(inp)
        if UserInputService:GetFocusedTextBox() then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard then
            if inp.KeyCode == Enum.KeyCode.F6 then
                State.Enabled = not State.Enabled
                State.SurgeActive = false
                RefreshUI()
            elseif inp.KeyCode == Enum.KeyCode.RightShift then
                State.Mode = (State.Mode == "STEALTH") and "FULL" or "STEALTH"
                State.SurgeActive = false
                RefreshUI()
            elseif inp.KeyCode == Enum.KeyCode.End then
                sg.Enabled = not sg.Enabled
            end
        end
    end))

    RefreshUI()
end

env.__YDX_MK_STAM_CLEANUP = function()
    env.__YDX_MK_STEP_FILTER = nil
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    if UiRoot then
        pcall(function() UiRoot:Destroy() end)
        UiRoot = nil
    end
end

print(string.format("[STEALTH STAMINA] Ativo (%s) | StepHook=%s | Zero PlayerGui / Zero _G / Zero Dict Edit",
    State.Mode, tostring(stepFn ~= nil)))
