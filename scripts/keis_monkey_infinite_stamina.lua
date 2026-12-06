-- [KEIS] jogo de macaco sem título (PlaceId 78203199643918) - Infinite Stamina
-- Locks MovementClass sprint stamina at 100% + clears exhausted state every frame.

if _G.YDX_MONKEY_STAM_CLEANUP then
    pcall(_G.YDX_MONKEY_STAM_CLEANUP)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)

local Source = ReplicatedStorage:WaitForChild("Source", 15)
local ReplicatedDictionaries = Source:WaitForChild("ReplicatedDictionaries", 15)
local MovementDictionary = require(ReplicatedDictionaries:WaitForChild("MovementDictionary", 15))

_G.YDX_MONKEY_ORIG = _G.YDX_MONKEY_ORIG or {
    StaminaMax = MovementDictionary.StaminaMax,
    StaminaRegen = MovementDictionary.StaminaRegen,
}

local Enabled = true
local Connections = {}
local CachedStepFn = nil
local CachedStamIdx = nil
local CachedExhIdx = nil
local StatusBtn = nil

local function FindMovementStep()
    if CachedStepFn and CachedStamIdx and CachedExhIdx then
        return CachedStepFn, CachedStamIdx, CachedExhIdx
    end
    if type(getconnections) ~= "function" or not debug or type(debug.getupvalues) ~= "function" then
        return nil
    end

    for _, conn in ipairs(getconnections(RunService.Heartbeat)) do
        local fn = conn.Function
        if fn then
            local uvs = debug.getupvalues(fn)
            for idx, val in pairs(uvs) do
                if val == MovementDictionary then
                    -- Step upvalues: MovementDictionary (idx), u9, u11, TryVault (fn), Stamina (num), Exhausted (bool)
                    local sIdx = idx + 4
                    local eIdx = idx + 5
                    if type(uvs[idx + 3]) == "function" and type(uvs[sIdx]) == "number" and type(uvs[eIdx]) == "boolean" then
                        CachedStepFn = fn
                        CachedStamIdx = sIdx
                        CachedExhIdx = eIdx
                        return fn, sIdx, eIdx
                    end
                    for k = idx + 1, idx + 12 do
                        if type(uvs[k]) == "function" and type(uvs[k + 1]) == "number" and type(uvs[k + 2]) == "boolean" then
                            CachedStepFn = fn
                            CachedStamIdx = k + 1
                            CachedExhIdx = k + 2
                            return fn, k + 1, k + 2
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function ApplyStaminaDictionary()
    if Enabled then
        MovementDictionary.StaminaRegen = 10000
    else
        MovementDictionary.StaminaRegen = _G.YDX_MONKEY_ORIG.StaminaRegen
    end
end

local function RefillStaminaNow()
    if not Enabled then return end
    local fn, sIdx, eIdx = FindMovementStep()
    if fn and debug and type(debug.setupvalue) == "function" then
        pcall(debug.setupvalue, fn, sIdx, MovementDictionary.StaminaMax or 4)
        pcall(debug.setupvalue, fn, eIdx, false)
    end
    if LocalPlayer:GetAttribute("Stamina") ~= 1 then
        pcall(function() LocalPlayer:SetAttribute("Stamina", 1) end)
    end
end

ApplyStaminaDictionary()
RefillStaminaNow()

table.insert(Connections, RunService.RenderStepped:Connect(RefillStaminaNow))
table.insert(Connections, RunService.Heartbeat:Connect(RefillStaminaNow))

-- Compact Toggle Pill
if PlayerGui then
    local old = PlayerGui:FindFirstChild("YDX_Monkey_InfStamina")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "YDX_Monkey_InfStamina"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = PlayerGui

    local btn = Instance.new("TextButton")
    btn.Name = "TogglePill"
    btn.AnchorPoint = Vector2.new(0.5, 0)
    btn.Position = UDim2.new(0.5, 0, 0, 12)
    btn.Size = UDim2.fromOffset(250, 28)
    btn.BackgroundColor3 = Color3.fromRGB(12, 18, 30)
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = sg
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Thickness = 1.2

    local function UpdatePill()
        if Enabled then
            btn.Text = "INF STAMINA: ON  ·  [RightShift / Click]"
            btn.TextColor3 = Color3.fromRGB(74, 222, 128)
            stroke.Color = Color3.fromRGB(74, 222, 128)
        else
            btn.Text = "INF STAMINA: OFF  ·  [RightShift / Click]"
            btn.TextColor3 = Color3.fromRGB(148, 163, 184)
            stroke.Color = Color3.fromRGB(71, 85, 105)
        end
    end

    btn.MouseButton1Click:Connect(function()
        Enabled = not Enabled
        ApplyStaminaDictionary()
        RefillStaminaNow()
        UpdatePill()
    end)

    table.insert(Connections, UserInputService.InputBegan:Connect(function(inp)
        if UserInputService:GetFocusedTextBox() then return end
        if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == Enum.KeyCode.RightShift then
            Enabled = not Enabled
            ApplyStaminaDictionary()
            RefillStaminaNow()
            UpdatePill()
        end
    end))

    StatusBtn = sg
    UpdatePill()
end

_G.YDX_MONKEY_STAM_CLEANUP = function()
    MovementDictionary.StaminaMax = _G.YDX_MONKEY_ORIG.StaminaMax
    MovementDictionary.StaminaRegen = _G.YDX_MONKEY_ORIG.StaminaRegen
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    if StatusBtn then
        pcall(function() StatusBtn:Destroy() end)
        StatusBtn = nil
    end
end

local foundFn, sIdx, eIdx = FindMovementStep()
print(string.format("[INF STAMINA] Loaded! StepHook=%s (uv=%s/%s) | Press [RightShift] or click pill to toggle.",
    tostring(foundFn ~= nil), tostring(sIdx), tostring(eIdx)))
