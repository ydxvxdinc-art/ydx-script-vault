-- ============================================================
-- AUTO 2x TRAINING - clica no bubble 2x durante treino
-- ALVO EXATO: PlayerGui.HUD.TrainBubble (ImageLabel do 2x no treino)
-- Nunca toca em loja, ofertas, produtos Robux ou Claim2x offline.
-- ============================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__AUTO2X_CLEANUP) == "function" then pcall(GENV.__AUTO2X_CLEANUP) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1) LP = Players.LocalPlayer end

local STATE = {
    alive = true,
    enabled = true,
    interval = 0.15,
    lastClick = 0,
    conns = {},
    status = "Procurando HUD.TrainBubble...",
}

local function getTrainBubble()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    local hud = pg and pg:FindFirstChild("HUD")
    if not hud then return nil end
    local tb = hud:FindFirstChild("TrainBubble")
    if tb and tb:IsA("GuiObject") and tb.Visible then
        return tb
    end
    return nil
end

local function fireGuiClick(gui)
    if not gui then return end
    local signals = { "MouseButton1Down", "MouseButton1Up", "MouseButton1Click", "Activated", "InputBegan", "TouchTap" }
    for _, name in ipairs(signals) do
        pcall(function()
            local sig = gui[name]
            if typeof(sig) ~= "RBXScriptSignal" then return end
            if name == "InputBegan" then
                -- InputBegan expects an InputObject; skip firing it directly
                for _, c in ipairs(getconnections(sig) or {}) do
                    if c.Function and c.Enabled ~= false then
                        -- call with a lightweight input-like table; handlers usually just check UserInputType
                        task.spawn(pcall, c.Function, { UserInputType = Enum.UserInputType.Touch, UserInputState = Enum.UserInputState.Begin })
                    end
                end
            else
                if type(sig.Fire) == "function" then
                    if name == "Activated" then
                        sig:Fire()
                    else
                        sig:Fire()
                    end
                end
                for _, c in ipairs(getconnections(sig) or {}) do
                    if c.Function and c.Enabled ~= false then task.spawn(pcall, c.Function) end
                end
            end
        end)
    end
end

local function do2x(bubble)
    local now = os.clock()
    if now - STATE.lastClick < STATE.interval then return end
    STATE.lastClick = now
    -- fire on the bubble itself and on its closest clickable ancestors (within HUD only)
    fireGuiClick(bubble)
    local p = bubble.Parent
    if p and p:IsDescendantOf(LP.PlayerGui.HUD) then fireGuiClick(p) end
    -- also try the Hand/Disk/X2 children
    for _, cn in ipairs({ "Hand", "Disk", "X2", "Ring" }) do
        local child = bubble:FindFirstChild(cn)
        if child then fireGuiClick(child) end
    end
end

-- ---------- UI ----------
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_Auto2xGui"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 70
sg.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(222, 92)
frame.Position = UDim2.fromOffset(20, 240)
frame.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
frame.BackgroundTransparency = 0.1
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 9)

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -20, 0, 32)
toggle.Position = UDim2.fromOffset(10, 8)
toggle.BackgroundColor3 = Color3.fromRGB(36, 165, 118)
toggle.TextColor3 = Color3.fromRGB(255,255,255)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 12
toggle.Text = "AUTO 2X: ON"
toggle.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 36)
status.Position = UDim2.fromOffset(10, 46)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextColor3 = Color3.fromRGB(180, 200, 225)
status.Text = STATE.status
status.Parent = frame

toggle.MouseButton1Click:Connect(function()
    STATE.enabled = not STATE.enabled
    toggle.Text = "AUTO 2X: " .. (STATE.enabled and "ON" or "OFF")
    toggle.BackgroundColor3 = STATE.enabled and Color3.fromRGB(36,165,118) or Color3.fromRGB(145,58,64)
end)

local dragging, ds, sp = false, nil, nil
frame.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true; ds = inp.Position; sp = frame.Position
    end
end)
table.insert(STATE.conns, UIS.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - ds
        frame.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
    end
end))
table.insert(STATE.conns, UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))
table.insert(STATE.conns, UIS.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.RightShift then sg.Enabled = not sg.Enabled end
end))

-- ---------- loop ----------
table.insert(STATE.conns, RunService.Heartbeat:Connect(function()
    if not STATE.alive then return end
    pcall(function()
        if not STATE.enabled then
            if STATE.status ~= "Desligado" then STATE.status = "Desligado" status.Text = STATE.status end
            return
        end
        local tb = getTrainBubble()
        if tb then
            do2x(tb)
            local s = "TrainBubble visivel - clicando 2x"
            if STATE.status ~= s then STATE.status = s status.Text = STATE.status end
        else
            local s = "Aguardando treino (TrainBubble)..."
            if STATE.status ~= s then STATE.status = s status.Text = STATE.status end
        end
    end)
end))

GENV.__AUTO2X_CLEANUP = function()
    if not STATE.alive then return end
    STATE.alive = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    if sg and sg.Parent then pcall(function() sg:Destroy() end) end
    GENV.__AUTO2X_CLEANUP = nil
end

print("[Auto2x] Loaded - alvo HUD.TrainBubble")
