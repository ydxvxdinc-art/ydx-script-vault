-- ============================================================================
-- TypeLab / typeflo - Auto Type with adjustable WPM + human-like rhythm
-- ============================================================================
-- Writes one character at a time into the focused TextBox.Input so the game's
-- own input handler processes it (real keystrokes, real WPM/accuracy on server).
-- Timing is never constant: every key gets a natural jitter, spaces get a
-- slightly longer pause, and occasional "thinking" pauses are inserted.
-- ============================================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

if type(_G.YDX_TYP_AUTOTYPE_CLEANUP) == "function" then pcall(_G.YDX_TYP_AUTOTYPE_CLEANUP) end

local Settings = {
    Enabled = false,
    MinWPM = 100,
    MaxWPM = 150,
}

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

----------------------------------------------------------------------
-- UI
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
    title.Text = string.format("AUTO TYPE  |  %d-%d WPM", Settings.MinWPM, Settings.MaxWPM)
    toggle.Text = Settings.Enabled and "AUTO TYPE: ON" or "AUTO TYPE: OFF"
    toggle.BackgroundColor3 = Settings.Enabled and Color3.fromRGB(30, 90, 55) or Color3.fromRGB(40, 44, 58)
    stroke.Color = Settings.Enabled and Color3.fromRGB(80, 255, 150) or Color3.fromRGB(48, 52, 68)
end
refreshUI()

local function parseWPM(box, fallback)
    local n = tonumber((box.Text or ""):match("%d+"))
    if not n then return fallback end
    return math.clamp(math.floor(n), 20, 300)
end

track(minBox.FocusLost:Connect(function()
    Settings.MinWPM = parseWPM(minBox, Settings.MinWPM)
    if Settings.MinWPM > Settings.MaxWPM then Settings.MaxWPM = Settings.MinWPM end
    minBox.Text = tostring(Settings.MinWPM)
    maxBox.Text = tostring(Settings.MaxWPM)
    refreshUI()
end))
track(maxBox.FocusLost:Connect(function()
    Settings.MaxWPM = parseWPM(maxBox, Settings.MaxWPM)
    if Settings.MaxWPM < Settings.MinWPM then Settings.MinWPM = Settings.MaxWPM end
    minBox.Text = tostring(Settings.MinWPM)
    maxBox.Text = tostring(Settings.MaxWPM)
    refreshUI()
end))

----------------------------------------------------------------------
-- Human-like timing
----------------------------------------------------------------------
local function wpmDelay()
    local wpm = Settings.MinWPM + math.random() * (Settings.MaxWPM - Settings.MinWPM)
    local base = 60 / (wpm * 5) -- seconds per character
    return base
end

local function keyDelay(ch)
    local d = wpmDelay()
    d = d * (0.62 + math.random() * 0.76) -- jitter 62%-138%
    if ch == " " then d = d * (1.25 + math.random() * 0.5) end
    if math.random() < 0.02 then d = d * (2.2 + math.random() * 2.0) end -- thinking pause
    return math.max(0.02, d)
end

local function stripTags(s)
    s = tostring(s or "")
    s = s:gsub("<[^>]->", "")
    s = s:gsub("&nbsp;", " ")
    return s
end

-- Find the real run state: the function whose constants contain savedWords,
-- cur and typed, and whose first upvalue is the live state table.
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

local function nextChars()
    local st = getRunState()
    if not st or st.state ~= "running" then return nil end
    local w = st.words[st.cur]
    if type(w) ~= "table" then return nil end
    local target = tostring(w.target or "")
    local typed = tostring(w.typed or "")
    if target == "" then return nil end
    -- If typed already matches target, send space to confirm the word.
    if typed == target then return " " end
    -- Otherwise send the remaining characters of the correct target.
    local start = 1
    if typed:sub(1, #target) == target then
        start = #target + 1
    else
        -- typed drifted (e.g. "withoutwwww"): restart from the beginning.
        start = 1
    end
    if start > #target then return " " end
    return target:sub(start)
end

----------------------------------------------------------------------
-- Main loop
----------------------------------------------------------------------
local running = false
local function autoLoop()
    if running then return end
    running = true
    task.spawn(function()
        while Settings.Enabled and _G.YDX_TYP_TOKEN == token do
            local input = getInput()
            if input and input:IsFocused() then
                local text = nextChars() or ""
                if text ~= "" then
                    for i = 1, #text do
                        if not Settings.Enabled then break end
                        local ch = text:sub(i, i)
                        input.Text = ch
                        statusLbl.Text = string.format("typing... %d chars left", #text - i)
                        task.wait(keyDelay(ch))
                    end
                else
                    task.wait(0.2)
                end
            else
                task.wait(0.1)
            end
        end
        running = false
    end)
end

local token = os.clock()
_G.YDX_TYP_TOKEN = token

track(toggle.MouseButton1Click:Connect(function()
    Settings.Enabled = not Settings.Enabled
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
