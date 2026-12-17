-- ============================================================
-- AUTO 2x TRAINING - clica automaticamente no botao 2x durante treino
-- Detecta o botao pelo texto/nome (x2, 2x, double) no PlayerGui.
-- Place: 121027922204766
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
    clickInterval = 0.12,
    lastClick = 0,
    conns = {},
    found = nil,
    status = "Procurando botao 2x...",
}

local function is2x(obj)
    local nm = string.lower(tostring(obj.Name or ""))
    if string.find(nm, "2x") or string.find(nm, "x2") or string.find(nm, "double") then
        return true
    end
    if obj:IsA("TextLabel") or obj:IsA("TextButton") then
        local t = string.lower(tostring(obj.Text or ""))
        if string.find(t, "2x") or string.find(t, "x2") then return true end
    end
    if obj:IsA("ImageButton") or obj:IsA("ImageLabel") then
        local img = string.lower(tostring(obj.Image or ""))
        if string.find(img, "2x") or string.find(img, "double") then return true end
    end
    return false
end

local function find2xButton()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    for _, sg in ipairs(pg:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled then
            for _, obj in ipairs(sg:GetDescendants()) do
                if (obj:IsA("TextButton") or obj:IsA("ImageButton") or obj:IsA("TextLabel") or obj:IsA("ImageLabel")) then
                    if is2x(obj) and obj.Visible then
                        -- prefer the clickable one
                        if obj:IsA("TextButton") or obj:IsA("ImageButton") then return obj end
                    end
                end
            end
        end
    end
    return nil
end

local function isTraining()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return false end
    local foundExit = false
    for _, sg in ipairs(pg:GetChildren()) do
        if sg:IsA("ScreenGui") and sg.Enabled then
            for _, obj in ipairs(sg:GetDescendants()) do
                if obj:IsA("TextLabel") or obj:IsA("TextButton") then
                    local t = string.lower(tostring(obj.Text or ""))
                    if string.find(t, "sair") or string.find(t, "exit") or string.find(t, "leave") then
                        foundExit = true
                    end
                end
            end
        end
    end
    return foundExit
end

local function click2x(btn)
    local now = os.clock()
    if now - STATE.lastClick < STATE.clickInterval then return end
    STATE.lastClick = now
    pcall(function()
        if btn:IsA("TextButton") or btn:IsA("ImageButton") then
            if type(btn.Activated) == "RBXScriptSignal" then
                btn.Activated:Fire()
            elseif type(btn.MouseButton1Click) == "RBXScriptSignal" then
                btn.MouseButton1Click:Fire()
            end
        end
    end)
    -- also try firing every connection on the button (covers Activated/MouseButton1Down)
    pcall(function()
        if type(getconnections) == "function" then
            for _, sigName in ipairs({ "Activated", "MouseButton1Click", "MouseButton1Down" }) do
                local sig = btn[sigName]
                if typeof(sig) == "RBXScriptSignal" then
                    for _, c in ipairs(getconnections(sig)) do
                        if c.Function and c.Enabled ~= false then
                            task.spawn(pcall, c.Function)
                        end
                    end
                end
            end
        end
    end)
end

-- ---------- UI ----------
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_Auto2xGui"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 70
sg.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(220, 92)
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
        local training = isTraining()
        if not training then
            if STATE.status ~= "Aguardando treino..." then STATE.status = "Aguardando treino..." status.Text = STATE.status end
            return
        end
        local btn = find2xButton()
        if btn then
            STATE.found = btn
            click2x(btn)
            local txt = "2x encontrado - clicando"
            if STATE.status ~= txt then STATE.status = txt status.Text = STATE.status end
        else
            local txt = "Treino ativo - 2x nao encontrado"
            if STATE.status ~= txt then STATE.status = txt status.Text = STATE.status end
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

print("[Auto2x] Loaded!")
