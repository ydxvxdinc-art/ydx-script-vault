-- ============================================================================
-- TypeLab / typeflo - Auto Type with adjustable WPM + natural human rhythm
-- ============================================================================
-- Types each word from the game's live state into the focused Input TextBox,
-- character by character, then sends a space to commit it. WPM is adjustable
-- and every key has jitter/pauses so it reads like a fast human typist.
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

if type(_G.YDX_TYP_AUTOTYPE_CLEANUP) == "function" then pcall(_G.YDX_TYP_AUTOTYPE_CLEANUP) end

local Settings = { Enabled = false, MinWPM = 100, MaxWPM = 150 }
local Connections = {}
local function track(c) if c then table.insert(Connections, c) end return c end

local function getGui()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    return pg and pg:FindFirstChild("TypeLab")
end
local function getInput()
    local g = getGui()
    local root = g and g:FindFirstChild("Root")
    return root and root:FindFirstChild("Input")
end

-- Live state: function with constants savedWords/cur/typed, first upvalue = state.
local function getRunState()
    if type(getgc) ~= "function" then return nil end
    for _, f in ipairs(getgc(true)) do
        if type(f) == "function" then
            local ok, cs = pcall(debug.getconstants, f)
            if ok and type(cs) == "table" then
                local sw, cu, ty = false, false, false
                for _, x in ipairs(cs) do
                    if x == "savedWords" then sw = true end
                    if x == "cur" then cu = true end
                    if x == "typed" then ty = true end
                end
                if sw and cu and ty then
                    local oku, u = pcall(debug.getupvalues, f)
                    if oku and type(u) == "table" and type(u[1]) == "table"
                        and type(u[1].cur) == "number" and type(u[1].words) == "table" then
                        return u[1]
                    end
                end
            end
        end
    end
    return nil
end

-- Focus handling: if the game's focus setting is off, keystrokes go to chat.
local function ensureGameFocus()
    local g = getGui()
    if not g then return end
    for _, o in ipairs(g:GetDescendants()) do
        if o:IsA("TextLabel") and string.find(tostring(o.Text or ""):lower(), "focus: off") then
            for _, b in ipairs(g:GetDescendants()) do
                if b:IsA("TextButton") and string.find(tostring(b.Text or ""):lower(), "focus") then
                    pcall(function() b.MouseButton1Click:Fire() end)
                    break
                end
            end
            break
        end
    end
end

-- Start a test if the game is idle.
local lastStartAt = 0
local function ensureTestRunning()
    local st = getRunState()
    if not st or st.state == "running" then return end
    local now = os.clock()
    if now - lastStartAt < 1.5 then return end
    lastStartAt = now
    local g = getGui()
    if not g then return end
    for _, o in ipairs(g:GetDescendants()) do
        if o:IsA("TextButton") and o.Visible then
            local t = tostring(o.Text or ""):lower()
            if string.find(t, "next test") or string.find(t, "repeat test") or t == "test" then
                pcall(function() o.MouseButton1Click:Fire() end)
                return
            end
        end
    end
end

----------------------------------------------------------------------
-- Timing
----------------------------------------------------------------------
local function keyDelay(ch)
    local wpm = Settings.MinWPM + math.random() * math.max(0, Settings.MaxWPM - Settings.MinWPM)
    local d = 60 / (math.max(20, wpm) * 5)
    d = d * (0.65 + math.random() * 0.7)
    if ch == " " then d = d * 1.3 end
    if math.random() < 0.02 then d = d * (2 + math.random() * 2) end
    return math.max(0.02, d)
end

----------------------------------------------------------------------
-- GUI
----------------------------------------------------------------------
-- Remove the old/orphaned panel if a previous run left one behind.
pcall(function()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, old in ipairs(pg:GetChildren()) do
            if old:IsA("ScreenGui") and old.Name == "YDX_TypeLab_AutoType" then old:Destroy() end
        end
    end
end)

local sg = Instance.new("ScreenGui")
sg.Name = "YDX_TypeLab_AutoType"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 2147483647
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = LocalPlayer.PlayerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"; panel.Size = UDim2.new(0, 268, 0, 158)
panel.Position = UDim2.new(0, 18, 0.18, 0)
panel.BackgroundColor3 = Color3.fromRGB(14, 15, 22); panel.BackgroundTransparency = 0.03
panel.BorderSizePixel = 0; panel.Active = true; panel.ZIndex = 10; panel.Parent = sg
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = panel
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(80, 255, 150); stroke.Thickness = 1.5; stroke.Parent = panel

-- Draggable header (use this to move the whole panel).
local header = Instance.new("TextButton")
header.Name = "DragHandle"; header.Size = UDim2.new(1, 0, 0, 32)
header.Position = UDim2.new(0, 0, 0, 0)
header.BackgroundColor3 = Color3.fromRGB(24, 28, 40); header.BackgroundTransparency = 0.1
header.BorderSizePixel = 0; header.Text = ""; header.ZIndex = 12; header.Parent = panel
local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 12); hc.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -44, 0, 32); title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 13; title.Parent = header

local dragHint = Instance.new("TextLabel")
dragHint.Size = UDim2.new(0, 30, 0, 32); dragHint.Position = UDim2.new(1, -34, 0, 0)
dragHint.BackgroundTransparency = 1; dragHint.Font = Enum.Font.GothamBold; dragHint.TextSize = 13
dragHint.Text = "::: "; dragHint.TextColor3 = Color3.fromRGB(150, 156, 170)
dragHint.ZIndex = 13; dragHint.Parent = header

local minLabel = Instance.new("TextLabel")
minLabel.Size = UDim2.new(0, 92, 0, 16); minLabel.Position = UDim2.new(0, 12, 0, 38)
minLabel.BackgroundTransparency = 1; minLabel.Font = Enum.Font.GothamMedium; minLabel.TextSize = 10
minLabel.Text = "MIN WPM"; minLabel.TextColor3 = Color3.fromRGB(160, 166, 180)
minLabel.ZIndex = 12; minLabel.Parent = panel

local maxLabel = Instance.new("TextLabel")
maxLabel.Size = UDim2.new(0, 92, 0, 16); maxLabel.Position = UDim2.new(0, 150, 0, 38)
maxLabel.BackgroundTransparency = 1; maxLabel.Font = Enum.Font.GothamMedium; maxLabel.TextSize = 10
maxLabel.Text = "MAX WPM"; maxLabel.TextColor3 = Color3.fromRGB(160, 166, 180)
maxLabel.ZIndex = 12; maxLabel.Parent = panel

local minBox = Instance.new("TextBox")
minBox.Size = UDim2.new(0, 110, 0, 30); minBox.Position = UDim2.new(0, 12, 0, 56)
minBox.BackgroundColor3 = Color3.fromRGB(30, 34, 46); minBox.BorderSizePixel = 0
minBox.Font = Enum.Font.GothamBold; minBox.TextSize = 16; minBox.Text = "100"
minBox.TextColor3 = Color3.fromRGB(245, 247, 252); minBox.ZIndex = 12; minBox.Parent = panel
minBox.ClearTextOnFocus = false
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 8); c1.Parent = minBox

local maxBox = Instance.new("TextBox")
maxBox.Size = UDim2.new(0, 110, 0, 30); maxBox.Position = UDim2.new(0, 146, 0, 56)
maxBox.BackgroundColor3 = Color3.fromRGB(30, 34, 46); maxBox.BorderSizePixel = 0
maxBox.Font = Enum.Font.GothamBold; maxBox.TextSize = 16; maxBox.Text = "150"
maxBox.TextColor3 = Color3.fromRGB(245, 247, 252); maxBox.ZIndex = 12; maxBox.Parent = panel
maxBox.ClearTextOnFocus = false
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 8); c2.Parent = maxBox

local applyBtn = Instance.new("TextButton")
applyBtn.Name = "ApplyBtn"; applyBtn.Size = UDim2.new(1, -24, 0, 26)
applyBtn.Position = UDim2.new(0, 12, 0, 92)
applyBtn.BackgroundColor3 = Color3.fromRGB(70, 52, 22); applyBtn.BorderSizePixel = 0
applyBtn.Font = Enum.Font.GothamBold; applyBtn.TextSize = 12; applyBtn.Text = "APPLY WPM"
applyBtn.TextColor3 = Color3.fromRGB(255, 225, 130); applyBtn.ZIndex = 12; applyBtn.Parent = panel
local cA = Instance.new("UICorner"); cA.CornerRadius = UDim.new(0, 7); cA.Parent = applyBtn

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -24, 0, 16); statusLbl.Position = UDim2.new(0, 12, 0, 120)
statusLbl.BackgroundTransparency = 1; statusLbl.Font = Enum.Font.GothamMedium; statusLbl.TextSize = 10
statusLbl.TextColor3 = Color3.fromRGB(160, 166, 180); statusLbl.ZIndex = 12; statusLbl.Parent = panel

local toggle = Instance.new("TextButton")
toggle.Name = "ToggleBtn"; toggle.Size = UDim2.new(1, -24, 0, 30)
toggle.Position = UDim2.new(0, 12, 0, 138)
toggle.BackgroundColor3 = Color3.fromRGB(40, 44, 58); toggle.BorderSizePixel = 0
toggle.Font = Enum.Font.GothamBold; toggle.TextSize = 13; toggle.Text = "AUTO TYPE: OFF"
toggle.TextColor3 = Color3.fromRGB(245, 247, 252); toggle.ZIndex = 12; toggle.Parent = panel
local c3 = Instance.new("UICorner"); c3.CornerRadius = UDim.new(0, 8); c3.Parent = toggle

-- Make sure every control can receive clicks.
for _, el in ipairs({ panel, header, minBox, maxBox, applyBtn, toggle }) do
    pcall(function() el.Active = true; el.Selectable = true; el.Interactable = true end)
end

local function refreshUI()
    title.Text = string.format("AUTO TYPE | %d-%d WPM", Settings.MinWPM, Settings.MaxWPM)
    toggle.Text = Settings.Enabled and "AUTO TYPE: ON" or "AUTO TYPE: OFF"
    toggle.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(30, 90, 55) or Color3.fromRGB(40, 44, 58)
    stroke.Color = Settings.Enabled and Color3.fromRGB(80, 255, 150) or Color3.fromRGB(48, 52, 68)
end
refreshUI()

local function applyWPM()
    local lo = tonumber((minBox.Text or ""):match("%d+"))
    local hi = tonumber((maxBox.Text or ""):match("%d+"))
    lo = lo and math.clamp(math.floor(lo), 20, 300) or Settings.MinWPM
    hi = hi and math.clamp(math.floor(hi), 20, 300) or Settings.MaxWPM
    if lo > hi then lo, hi = hi, lo end
    Settings.MinWPM, Settings.MaxWPM = lo, hi
    minBox.Text = tostring(lo); maxBox.Text = tostring(hi)
    refreshUI()
end
track(applyBtn.MouseButton1Click:Connect(applyWPM))
track(minBox.FocusLost:Connect(applyWPM))
track(maxBox.FocusLost:Connect(applyWPM))

-- Drag by the header using UserInputService (reliable, works on touch/mouse).
local UIS = game:GetService("UserInputService")
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
track(header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end))
track(header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end))
track(UIS.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end))

----------------------------------------------------------------------
-- Main loop
----------------------------------------------------------------------
local token = os.clock()
_G.YDX_TYP_TOKEN = token
local activation = 0

local function autoLoop()
    activation += 1
    local myActivation = activation
    task.spawn(function()
        while Settings.Enabled and _G.YDX_TYP_TOKEN == token and activation == myActivation do
            ensureTestRunning()
            ensureGameFocus()
            local input = getInput()
            if input then
                if not input:IsFocused() then pcall(function() input:CaptureFocus() end) end
                local st = getRunState()
                if st and st.state == "running" and input:IsFocused() then
                    local w = st.words[st.cur]
                    local target = type(w) == "table" and tostring(w.target or "") or ""
                    if target ~= "" then
                        -- Type the whole word, one character per tick.
                        for i = 1, #target do
                            if not Settings.Enabled or activation ~= myActivation then break end
                            pcall(function() input.Text = target:sub(i, i) end)
                            statusLbl.Text = string.format("typing %d/%d | %d-%d WPM", i, #target, Settings.MinWPM, Settings.MaxWPM)
                            task.wait(keyDelay(target:sub(i, i)))
                        end
                        -- Commit the word with a space.
                        pcall(function() input.Text = " " end)
                        task.wait(keyDelay(" "))
                    else
                        task.wait(0.15)
                    end
                else
                    task.wait(0.15)
                end
            else
                task.wait(0.1)
            end
        end
    end)
end

track(toggle.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    activation += 1
    refreshUI()
    if Settings.Enabled then autoLoop() end
end))

_G.YDX_TYP_AUTOTYPE_CLEANUP = function()
    Settings.Enabled = false
    activation += 1
    _G.YDX_TYP_TOKEN = nil
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    pcall(function() sg:Destroy() end)
end

print("[YDX TypeLab Auto Type] Loaded - choose WPM and toggle ON")
