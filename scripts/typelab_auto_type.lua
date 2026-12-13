-- ============================================================================
-- TypeLab / typeflo - Auto Type with adjustable WPM + natural human rhythm
-- ============================================================================
-- Types the exact `target` word from the game's live state, one character at
-- a time, into the focused Input TextBox. Uses the real word (including any
-- punctuation) and sends a space to commit each word. WPM range is editable
-- and every keystroke gets jitter + occasional natural pauses.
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

-- Locate the live state table: function with constants savedWords/cur/typed.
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

-- Returns the next character to type for the current word.
local lastWord = nil
-- TypeLab has an in-game "focus" setting. When it is off, keystrokes go to
-- chat instead of the test, so the Input TextBox silently ignores them.
local function ensureGameFocus()
    local g = getGui()
    if not g then return false end
    local focusOff = false
    for _, o in ipairs(g:GetDescendants()) do
        if o:IsA("TextLabel") or o:IsA("TextButton") then
            local t = tostring(o.Text or "")
            if string.find(t:lower(), "focus: off") then focusOff = true end
        end
    end
    if not focusOff then return true end
    for _, o in ipairs(g:GetDescendants()) do
        if o:IsA("TextButton") then
            local t = tostring(o.Text or ""):lower()
            if string.find(t, "click here") or string.find(t, "press any key") or string.find(t, "focus") then
                pcall(function() o.MouseButton1Click:Fire() end)
                return true
            end
        end
    end
    return false
end

-- When the test is idle ("ready"/"ended"), press the UI button that starts a
-- new test so the auto type can keep running continuously.
local lastStartAt = 0
local function ensureTestRunning()
    local st = getRunState()
    if not st then return end
    if st.state == "running" then return end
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

local function nextChar()
    local st = getRunState()
    if not st or st.state ~= "running" then return nil end
    local w = st.words[st.cur]
    if type(w) ~= "table" then return nil end
    local target = tostring(w.target or "")
    if target == "" then return nil end

    -- New word: reset the retry counter.
    if lastWord ~= st.cur then
        lastWord = st.cur
    end

    -- Comparison must be exact: if typed has drifted (e.g. "considercccc"),
    -- typing more letters never fixes it. Send space to move on instead.
    local typed = tostring(w.typed or "")
    if typed == target then return " " end
    if (#typed > #target) or (typed:sub(1, #target) ~= target) then
        return " " -- drifted: skip this word, space advances to the next
    end
    return target:sub(#typed + 1, #typed + 1)
end

----------------------------------------------------------------------
-- Human-like timing
----------------------------------------------------------------------
local function wpmDelay()
    local wpm = Settings.MinWPM + math.random() * math.max(0, Settings.MaxWPM - Settings.MinWPM)
    return 60 / (math.max(20, wpm) * 5)
end
local function keyDelay(ch)
    local d = wpmDelay() * (0.62 + math.random() * 0.76)
    if ch == " " then d = d * 1.35 end
    if math.random() < 0.02 then d = d * (2.2 + math.random() * 2) end
    return math.max(0.02, d)
end

----------------------------------------------------------------------
-- GUI
----------------------------------------------------------------------
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_TypeLab_AutoType"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = LocalPlayer.PlayerGui

local panel = Instance.new("Frame")
panel.Name = "Panel"
panel.Size = UDim2.new(0, 250, 0, 132)
panel.Position = UDim2.new(0, 18, 1, -160)
panel.BackgroundColor3 = Color3.fromRGB(16, 17, 23)
panel.BackgroundTransparency = 0.04
panel.BorderSizePixel = 0
panel.Active = true
panel.ZIndex = 10
panel.Parent = sg
local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = panel
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(80, 255, 150); stroke.Thickness = 1.5; stroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 24); title.Position = UDim2.new(0, 12, 0, 8)
title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 11; title.Parent = panel

local minBox = Instance.new("TextBox")
minBox.Size = UDim2.new(0, 92, 0, 30); minBox.Position = UDim2.new(0, 12, 0, 40)
minBox.BackgroundColor3 = Color3.fromRGB(28, 30, 40); minBox.BorderSizePixel = 0
minBox.Font = Enum.Font.GothamMedium; minBox.TextSize = 14; minBox.Text = "100"
minBox.TextColor3 = Color3.fromRGB(245, 247, 252); minBox.ZIndex = 11; minBox.Parent = panel
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 8); c1.Parent = minBox

local maxBox = Instance.new("TextBox")
maxBox.Size = UDim2.new(0, 92, 0, 30); maxBox.Position = UDim2.new(0, 116, 0, 40)
maxBox.BackgroundColor3 = Color3.fromRGB(28, 30, 40); maxBox.BorderSizePixel = 0
maxBox.Font = Enum.Font.GothamMedium; maxBox.TextSize = 14; maxBox.Text = "150"
maxBox.TextColor3 = Color3.fromRGB(245, 247, 252); maxBox.ZIndex = 11; maxBox.Parent = panel
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 8); c2.Parent = maxBox

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -24, 0, 20); statusLbl.Position = UDim2.new(0, 12, 0, 76)
statusLbl.BackgroundTransparency = 1; statusLbl.Font = Enum.Font.GothamMedium; statusLbl.TextSize = 11
statusLbl.TextColor3 = Color3.fromRGB(160, 166, 180); statusLbl.ZIndex = 11; statusLbl.Parent = panel

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -24, 0, 28); toggle.Position = UDim2.new(0, 12, 0, 98)
toggle.BackgroundColor3 = Color3.fromRGB(40, 44, 58); toggle.BorderSizePixel = 0
toggle.Font = Enum.Font.GothamBold; toggle.TextSize = 13; toggle.Text = "AUTO TYPE: OFF"
toggle.TextColor3 = Color3.fromRGB(245, 247, 252); toggle.ZIndex = 11; toggle.Parent = panel
local c3 = Instance.new("UICorner"); c3.CornerRadius = UDim.new(0, 8); c3.Parent = toggle

local function refreshUI()
    title.Text = string.format("AUTO TYPE | %d-%d WPM", Settings.MinWPM, Settings.MaxWPM)
    toggle.Text = Settings.Enabled and "AUTO TYPE: ON" or "AUTO TYPE: OFF"
    toggle.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(30, 90, 55) or Color3.fromRGB(40, 44, 58)
    stroke.Color = Settings.Enabled and Color3.fromRGB(80, 255, 150) or Color3.fromRGB(48, 52, 68)
end
refreshUI()

local function parseWPM(box, fallback)
    local n = tonumber((box.Text or ""):match("%d+"))
    return n and math.clamp(math.floor(n), 20, 300) or fallback
end
track(minBox.FocusLost:Connect(function()
    Settings.MinWPM = parseWPM(minBox, Settings.MinWPM)
    if Settings.MinWPM > Settings.MaxWPM then Settings.MaxWPM = Settings.MinWPM end
    minBox.Text = tostring(Settings.MinWPM); maxBox.Text = tostring(Settings.MaxWPM); refreshUI()
end))
track(maxBox.FocusLost:Connect(function()
    Settings.MaxWPM = parseWPM(maxBox, Settings.MaxWPM)
    if Settings.MaxWPM < Settings.MinWPM then Settings.MinWPM = Settings.MaxWPM end
    minBox.Text = tostring(Settings.MinWPM); maxBox.Text = tostring(Settings.MaxWPM); refreshUI()
end))

----------------------------------------------------------------------
-- Main loop
----------------------------------------------------------------------
local token = os.clock()
_G.YDX_TYP_TOKEN = token
local activation = 0

local function autoLoop()
    -- Each activation gets its own token; older loops stop automatically.
    activation += 1
    local myActivation = activation
    task.spawn(function()
        while Settings.Enabled and _G.YDX_TYP_TOKEN == token and activation == myActivation do
            ensureGameFocus()
            local input = getInput()
            if input then
                if not input:IsFocused() then
                    -- The game ignores typed characters while focus is off.
                    pcall(function() input:CaptureFocus() end)
                    task.wait(0.05)
                end
                if input:IsFocused() then
                    local ch = nextChar()
                    if ch then
                        pcall(function() input.Text = ch end)
                        statusLbl.Text = string.format("typing '%s' | %d-%d WPM", ch == " " and "SPACE" or ch, Settings.MinWPM, Settings.MaxWPM)
                        task.wait(keyDelay(ch))
                    else
                        task.wait(0.15)
                    end
                else
                    -- Some modes need the "click here to focus" button fired.
                    local g = getGui()
                    if g then
                        for _, o in ipairs(g:GetDescendants()) do
                            if o:IsA("TextButton") and string.find(tostring(o.Text or ""), "focus") then
                                pcall(function() o.MouseButton1Click:Fire() end)
                                break
                            end
                        end
                    end
                    task.wait(0.1)
                end
            else
                task.wait(0.1)
            end
        end
    end)
end

track(toggle.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
    lastWord = nil
    refreshUI()
    if Settings.Enabled then autoLoop() end
end))

_G.YDX_TYP_AUTOTYPE_CLEANUP = function()
    Settings.Enabled = false
    _G.YDX_TYP_TOKEN = nil
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    pcall(function() sg:Destroy() end)
end

print("[YDX TypeLab Auto Type] Loaded - choose WPM and toggle ON")
