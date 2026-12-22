-- ============================================================================
-- yDx // Jack Speed Bypass (place 85583247889077)
-- The server does not reject high speed directly. It sends
--   Event:FireClient("Teleport", CFrame, .., "anticheat", true)
-- and JackEventsClient calls snapTo() twice, yanking the player back.
-- This script replaces that ONE connection: legitimate teleports still snap,
-- anticheat teleports are dropped. WalkSpeed is held above the server cap.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_SPD_CLEANUP) == "function" then pcall(GENV.__YDX_SPD_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local CFG = {
    Enabled = false,
    WalkSpeed = 260,
    GuiVisible = true,
}
local STATE = { alive = true, blocked = 0, teleports = 0, status = "idle", Dirty = true }
local conns = {}
local function track(c) table.insert(conns, c); return c end

local SAVE = "ydx_jack_speed.json"
pcall(function()
    if isfile and isfile(SAVE) and readfile then
        local d = game:GetService("HttpService"):JSONDecode(readfile(SAVE))
        if type(d) == "table" then
            if type(d.Enabled) == "boolean" then CFG.Enabled = d.Enabled end
            -- Never let a stale preset (20/40 from an early click) re-enable a
            -- slow cap. Floor at 200 so the bypass is actually active.
            if type(d.WalkSpeed) == "number" then CFG.WalkSpeed = math.clamp(d.WalkSpeed, 200, 500) end
        end
    end
end)
local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, game:GetService("HttpService"):JSONEncode({
            Enabled = CFG.Enabled, WalkSpeed = CFG.WalkSpeed,
        }))
    end)
end

-- ---- Anticheat teleport filter -------------------------------------------
local Ev = RS:WaitForChild("JackRemotes"):WaitForChild("Event")
local function isAntichetArg(a)
    if a == nil then return false end
    if a == "anticheat" then return true end
    return type(a) == "string" and a:lower():find("anticheat") ~= nil
end

-- Layer 2: intercept PivotTo on the character. The event filter handles the
-- known ("Teleport", cf, "anticheat", true) shape; this catches any other path
-- that repositions us while a speed-driven anticheat response is pending.
STATE.pivotGuardUntil = 0
local ncHooked = false
local function installPivotGuard()
    if ncHooked or type(getrawmetatable) ~= "function" or type(hookmetamethod) ~= "function" then return end
    local mt = getrawmetatable(game)
    if not mt then return end
    local old = mt.__namecall
    local ok = pcall(function()
        setreadonly(mt, false)
        mt.__namecall = function(self, ...)
            local method = type(getnamecallmethod) == "function" and getnamecallmethod(self) or nil
            if STATE.pivotGuardUntil > os.clock() and (method == "PivotTo" or method == "SetPrimaryPartCFrame") then
                local ch = LP.Character
                if self == ch or (ch and self == ch:FindFirstChild("HumanoidRootPart")) then
                    STATE.blocked = STATE.blocked + 1
                    STATE.Dirty = true
                    return
                end
            end
            return old(self, ...)
        end
        setreadonly(mt, true)
    end)
    if ok then ncHooked = true end
end

local hooked = false
local function installFilter()
    if hooked or type(getconnections) ~= "function" then return end
    local ok, list = pcall(getconnections, Ev.OnClientEvent)
    if not ok or type(list) ~= "table" then return end
    local target = nil
    for _, c in ipairs(list) do
        if c.Script and c.Script.Name == "JackEventsClient" then
            target = c
            break
        end
    end
    if not target then return end
    local original = target.Function
    target:Disconnect()

    local function snap(cf)
        local ch = LP.Character
        if ch then ch:PivotTo(cf) end
    end

    track(Ev.OnClientEvent:Connect(function(a, b, c, d, e, f)
        if a == "Teleport" and typeof(b) == "CFrame" then
            -- Real server shape: ("Teleport", CFrame, "anticheat", true)
            -- so the tag is the 3rd argument, not the 4th.
            if isAntichetArg(c) or isAntichetArg(d) or isAntichetArg(e) then
                STATE.blocked = STATE.blocked + 1
                -- Arm the PivotTo guard briefly: snapTo() also calls PivotTo
                -- through the original handler in some builds.
                STATE.pivotGuardUntil = os.clock() + 0.6
                STATE.Dirty = true
                return
            end
            STATE.teleports = STATE.teleports + 1
            STATE.Dirty = true
            snap(b)
            task.delay(0.15, function() if STATE.alive then snap(b) end end)
            return
        end
        -- everything else (Lightning, GlobalMsg, ...) keeps its original handler
        if typeof(original) == "function" then pcall(original, a, b, c, d, e, f) end
    end))
    hooked = true
    STATE.status = "filter armed"
    STATE.Dirty = true
end

-- ---- Speed loop -----------------------------------------------------------
track(RunService.Heartbeat:Connect(function()
    if not STATE.alive or not CFG.Enabled then return end
    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    -- Apply unconditionally: the server rewrites WalkSpeed every frame, so a
    -- "only if lower" guard silently stops working after the first correction.
    if hum then hum.WalkSpeed = CFG.WalkSpeed end
    pcall(function() LP:SetAttribute("WalkSpeed", CFG.WalkSpeed) end)
end))

-- ---- Native GUI -----------------------------------------------------------
local C = {
    Ink=Color3.fromRGB(9,13,20), Panel=Color3.fromRGB(17,24,36),
    Line=Color3.fromRGB(46,62,84), Text=Color3.fromRGB(236,244,255),
    Mute=Color3.fromRGB(150,168,192), Amber=Color3.fromRGB(255,176,58),
    Cyan=Color3.fromRGB(79,227,255), Lime=Color3.fromRGB(91,229,154),
    Red=Color3.fromRGB(240,100,96),
}
local guiParent = nil
pcall(function() if gethui then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui",5) end
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_JackSpeed"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _,p in ipairs({guiParent, game:GetService("CoreGui")}) do
    pcall(function() local o=p:FindFirstChild("YDX_JackSpeed"); if o then o:Destroy() end end)
end
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 168)
main.AnchorPoint = Vector2.new(0,0.5)
main.Position = UDim2.new(0,22,0.5,0)
main.BackgroundColor3 = C.Ink
main.BorderSizePixel = 0
main.Parent = sg
local mc = Instance.new("UICorner", main); mc.CornerRadius = UDim.new(0,10)
local ms = Instance.new("UIStroke", main); ms.Color = C.Line; ms.Thickness = 1

local title = Instance.new("TextLabel")
title.Text = "JACK / SPEED BYPASS"
title.Size = UDim2.new(1,-24,0,24)
title.Position = UDim2.fromOffset(12,10)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Oswald
title.TextSize = 18
title.TextColor3 = C.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1,-24,0,14)
status.Position = UDim2.fromOffset(12,34)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextColor3 = C.Cyan
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = main

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1,-24,0,40)
toggle.Position = UDim2.fromOffset(12,58)
toggle.BackgroundColor3 = C.Panel
toggle.AutoButtonColor = false
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 13
toggle.TextColor3 = C.Text
toggle.Parent = main
local tc = Instance.new("UICorner", toggle); tc.CornerRadius = UDim.new(0,7)
local ts = Instance.new("UIStroke", toggle); ts.Color = C.Line; ts.Thickness = 1

local function paintToggle()
    toggle.Text = CFG.Enabled and "SPEED  ON  /  " .. tostring(CFG.WalkSpeed) or "SPEED  OFF"
    toggle.BackgroundColor3 = CFG.Enabled and C.Lime or C.Panel
    toggle.TextColor3 = CFG.Enabled and C.Ink or C.Text
end
paintToggle()

toggle.Activated:Connect(function()
    CFG.Enabled = not CFG.Enabled
    if CFG.Enabled then installFilter(); installPivotGuard() end
    paintToggle()
    save()
end)

-- speed step buttons
local function mkStep(text, pos, delta)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(56,26)
    b.Position = pos
    b.BackgroundColor3 = C.Panel
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = C.Text
    b.Text = text
    b.Parent = main
    local c = Instance.new("UICorner", b); c.CornerRadius = UDim.new(0,5)
    local s = Instance.new("UIStroke", b); s.Color = C.Line; s.Thickness = 1
    b.Activated:Connect(function()
        CFG.WalkSpeed = math.clamp(CFG.WalkSpeed + delta, 100, 500)
        paintToggle(); save()
    end)
end
mkStep("-20", UDim2.fromOffset(12,108), -20)
mkStep("+20", UDim2.fromOffset(76,108), 20)

local counters = Instance.new("TextLabel")
counters.Size = UDim2.new(1,-24,0,14)
counters.Position = UDim2.fromOffset(12,142)
counters.BackgroundTransparency = 1
counters.Font = Enum.Font.Gotham
counters.TextSize = 10
counters.TextColor3 = C.Mute
counters.Parent = main

-- drag
local dragging, ds, ps = false, nil, nil
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; ds = UIS:GetMouseLocation(); ps = main.Position
    end
end)
title.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
track(RunService.RenderStepped:Connect(function()
    if dragging and ds and ps then
        local d = UIS:GetMouseLocation() - ds
        main.Position = ps + UDim2.new(0,d.X,0,d.Y)
    end
    if STATE.Dirty then
        STATE.Dirty = false
        status.Text = string.upper(STATE.status)
        counters.Text = string.format("ANTICHEAT TELEPORTS BLOCKED: %d   |   LEGIT: %d", STATE.blocked, STATE.teleports)
    end
end))

GENV.__YDX_SPD_CLEANUP = function()
    STATE.alive = false
    for _,c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    if hooked then STATE.status = "filter left installed" end
    pcall(function() sg:Destroy() end)
end

-- Install both layers on load regardless of toggle state so the next anticheat
-- teleport is already filtered the moment speed is switched on.
installFilter()
installPivotGuard()
print("[yDx | JackSpeed] loaded. anticheat teleport filter + PivotTo guard armed.")
