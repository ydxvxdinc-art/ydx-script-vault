-- ============================================================================
-- yDx // Fluxo PVP - Head Hitbox Expander (Universe 8856451375)
-- Standalone script (kept separate from fluxo_pvp_unlock_all.lua).
-- Expands the real Head BasePart locally on every enemy target. SpecialMesh
-- rendering does not scale with BasePart.Size, so the visible head keeps its
-- normal look while the native Caster / Mouse raycasts get a bigger hit volume
-- and still report the real "Head" instance to the server (headshot intact).
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_FLUXO_HITBOX_CLEANUP) == "function" then
    pcall(GENV.__YDX_FLUXO_HITBOX_CLEANUP)
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local SAVE = "ydx_fluxo_hitbox_config.json"
local MIN_SCALE, MAX_SCALE, SCALE_STEP, DEFAULT_SCALE = 1.0, 3.0, 0.1, 2.0
local MIN_FOV, MAX_FOV, FOV_STEP, DEFAULT_FOV = 10, 180, 5, 90
local CFG = {
    Enabled = true,
    Scale = DEFAULT_SCALE,
    ShowBoxes = false,
    SilentAim = false,
    SilentAimFOV = DEFAULT_FOV,
    Collapsed = false,
    PanelX = nil,
    PanelY = nil,
}

local function round1(v)
    return math.floor((tonumber(v) or DEFAULT_SCALE) * 10 + 0.5) / 10
end
local function clampScale(v)
    return math.clamp(round1(v), MIN_SCALE, MAX_SCALE)
end
local function fmtScale(v)
    return string.format("%.1fx", v)
end
local function roundFov(v)
    local n = tonumber(v) or DEFAULT_FOV
    return math.floor(n / FOV_STEP + 0.5) * FOV_STEP
end
local function clampFov(v)
    return math.clamp(roundFov(v), MIN_FOV, MAX_FOV)
end

pcall(function()
    if isfile and readfile and isfile(SAVE) then
        local d = HttpService:JSONDecode(readfile(SAVE))
        if type(d) == "table" then
            if type(d.Enabled) == "boolean" then CFG.Enabled = d.Enabled end
            if type(d.Scale) == "number" then CFG.Scale = clampScale(d.Scale) end
            if type(d.ShowBoxes) == "boolean" then CFG.ShowBoxes = d.ShowBoxes end
            if type(d.SilentAim) == "boolean" then CFG.SilentAim = d.SilentAim end
            if type(d.SilentAimFOV) == "number" then CFG.SilentAimFOV = clampFov(d.SilentAimFOV) end
            if type(d.Collapsed) == "boolean" then CFG.Collapsed = d.Collapsed end
            if type(d.PanelX) == "number" then CFG.PanelX = d.PanelX end
            if type(d.PanelY) == "number" then CFG.PanelY = d.PanelY end
        end
    end
end)

local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, HttpService:JSONEncode({
            Enabled = CFG.Enabled,
            Scale = CFG.Scale,
            ShowBoxes = CFG.ShowBoxes,
            SilentAim = CFG.SilentAim,
            SilentAimFOV = CFG.SilentAimFOV,
            Collapsed = CFG.Collapsed,
            PanelX = CFG.PanelX,
            PanelY = CFG.PanelY,
        }))
    end)
end

local alive = true
local conns = {}
local function keepConn(c)
    table.insert(conns, c)
    return c
end

local EPS = 0.002
local function vecNear(a, b, eps)
    eps = eps or EPS
    return math.abs(a.X - b.X) <= eps and math.abs(a.Y - b.Y) <= eps and math.abs(a.Z - b.Z) <= eps
end
local function vecMul(v, f)
    return Vector3.new(v.X * f, v.Y * f, v.Z * f)
end

local refreshUI
local headMeta = setmetatable({}, { __mode = "k" })
local states = {}
local boxes = setmetatable({}, { __mode = "k" })
local visualsFolder = nil

local applyHead, restoreHead
local ensureHeadMeta

function ensureHeadMeta(head)
    local m = headMeta[head]
    if m then return m end
    m = { base = head.Size, applied = nil, applying = false, conn = nil }
    headMeta[head] = m
    local ok, c = pcall(function()
        return head:GetPropertyChangedSignal("Size"):Connect(function()
            if not alive or m.applying then return end
            local cur = head.Size
            if m.applied and vecNear(cur, m.applied) then return end
            -- External resize (skin/rig script): adopt it as the new base size.
            m.base = cur
            m.applied = nil
            if CFG.Enabled and CFG.Scale > 1.0001 and head.Parent then
                applyHead(head)
            end
        end)
    end)
    if ok then m.conn = c end
    return m
end

function applyHead(head)
    if not head or not head:IsA("BasePart") or not head.Parent then return end
    local m = ensureHeadMeta(head)
    if not (CFG.Enabled and CFG.Scale > 1.0001) then
        restoreHead(head)
        return
    end
    local desired = vecMul(m.base, CFG.Scale)
    if not vecNear(head.Size, desired) then
        m.applying = true
        local ok = pcall(function() head.Size = desired end)
        m.applying = false
        if not ok then return end
    end
    m.applied = desired
end

function restoreHead(head)
    if not head or not head:IsA("BasePart") then return end
    local m = headMeta[head]
    if not m then return end
    if m.applied and head.Parent and vecNear(head.Size, m.applied) then
        m.applying = true
        pcall(function() head.Size = m.base end)
        m.applying = false
    end
    m.applied = nil
end

local function ensureVisualsFolder()
    if visualsFolder and visualsFolder.Parent then return visualsFolder end
    local old = workspace:FindFirstChild("YDX_Fluxo_HitboxVisuals")
    if old then pcall(function() old:Destroy() end) end
    local f = Instance.new("Folder")
    f.Name = "YDX_Fluxo_HitboxVisuals"
    f.Parent = workspace
    visualsFolder = f
    return f
end

local function clearBox(head)
    local box = boxes[head]
    if box then
        pcall(function() box:Destroy() end)
        boxes[head] = nil
    end
end

local function updateBox(head)
    local want = CFG.Enabled and CFG.ShowBoxes and CFG.Scale > 1.0001 and head and head.Parent ~= nil
    local box = boxes[head]
    if want then
        if not box or not box.Parent then
            box = Instance.new("SelectionBox")
            box.Name = "YDX_HeadBox"
            box.Color3 = Color3.fromRGB(79, 227, 255)
            box.LineThickness = 0.09
            box.SurfaceTransparency = 1
            box.Transparency = 0.25
            box.Adornee = head
            box.Parent = ensureVisualsFolder()
            boxes[head] = box
        end
        box.Adornee = head
        box.Visible = true
    elseif box then
        clearBox(head)
    end
end

local function countExpanded()
    local n = 0
    for _, st in pairs(states) do
        local h = st.head
        if h and h.Parent then
            local m = headMeta[h]
            if m and m.applied then n = n + 1 end
        end
    end
    return n
end

local function applyAll()
    for _, st in pairs(states) do
        if st.head and st.head.Parent then
            applyHead(st.head)
            updateBox(st.head)
        end
    end
end

local function restoreAll()
    for _, st in pairs(states) do
        if st.head then
            restoreHead(st.head)
            updateBox(st.head)
        end
    end
end

local function detachHead(st)
    local h = st.head
    if not h then return end
    st.head = nil
    restoreHead(h)
    clearBox(h)
end

local function attachHead(player, st, head)
    if not head or not head:IsA("BasePart") then return end
    if st.head ~= head then
        detachHead(st)
        st.head = head
    end
    local m = ensureHeadMeta(head)
    if m.applied and head.Parent and not vecNear(head.Size, m.applied) then
        m.base = head.Size
        m.applied = nil
    end
    applyHead(head)
    updateBox(head)
    if refreshUI then refreshUI(false) end
end

local function unbindCharacter(st)
    for _, c in ipairs(st.charConns) do pcall(function() c:Disconnect() end) end
    table.clear(st.charConns)
    detachHead(st)
    st.char = nil
end

local function bindCharacter(player, st, char)
    if not char then return end
    if st.char == char and #st.charConns > 0 then
        local head = char:FindFirstChild("Head")
        if head and head:IsA("BasePart") and st.head ~= head then
            attachHead(player, st, head)
        end
        return
    end
    unbindCharacter(st)
    st.char = char
    table.insert(st.charConns, char.ChildAdded:Connect(function(inst)
        if inst.Name == "Head" and inst:IsA("BasePart") then
            attachHead(player, st, inst)
        end
    end))
    table.insert(st.charConns, char.ChildRemoved:Connect(function(inst)
        if inst == st.head then
            detachHead(st)
            if refreshUI then refreshUI(false) end
        end
    end))
    local head = char:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        attachHead(player, st, head)
    end
end

local function teardownPlayer(player)
    local st = states[player]
    if not st then return end
    for _, c in ipairs(st.conns) do pcall(function() c:Disconnect() end) end
    unbindCharacter(st)
    states[player] = nil
    if refreshUI then refreshUI(false) end
end

local function setupPlayer(player)
    if not alive or player == LP or states[player] then return end
    local st = { conns = {}, charConns = {}, char = nil, head = nil }
    states[player] = st
    table.insert(st.conns, player.CharacterAdded:Connect(function(char)
        if not alive or states[player] ~= st then return end
        bindCharacter(player, st, char)
    end))
    bindCharacter(player, st, player.Character)
    if refreshUI then refreshUI(false) end
end

for _, p in ipairs(Players:GetPlayers()) do
    setupPlayer(p)
end
keepConn(Players.PlayerAdded:Connect(function(p) setupPlayer(p) end))
keepConn(Players.PlayerRemoving:Connect(function(p) teardownPlayer(p) end))

-- ============================================================================
-- Shot normalization assist
-- Local shots that hit the expanded part of a Head are snapped into the real
-- Head box for both the outgoing Fire endpoint and the hit registration
-- position, keeping server geometry validation and headshot logic consistent.
-- Only the game's own module/controller tables are wrapped (no metatable or
-- namecall hooks, nothing on game/RunService).
-- ============================================================================
local RS = game:GetService("ReplicatedStorage")
local pendingShots = {}
local silentShots = {}
local silentHandled = {}
local shotAssist = { installed = false, sendWrapped = false, controller = nil, caster = nil, originalCast = nil, originalSendRequest = nil }

local function prunePendingShots()
    local now = os.clock()
    for uid, info in pairs(pendingShots) do
        if now - info.at > 2 then pendingShots[uid] = nil end
    end
end

local function pruneSilent()
    local now = os.clock()
    for uid, info in pairs(silentShots) do
        if now - info.at > 2 then silentShots[uid] = nil end
    end
    for uid, at in pairs(silentHandled) do
        if now - at > 3 then silentHandled[uid] = nil end
    end
end

local function findExpandedHeadAt(point)
    local best, bestDist = nil, math.huge
    for _, st in pairs(states) do
        local h = st.head
        if h and h.Parent then
            local m = headMeta[h]
            if m and m.applied then
                local rel = h.CFrame:PointToObjectSpace(point)
                local hb = m.base * 0.5
                local he = m.applied * 0.5
                local tol = 0.2
                if math.abs(rel.X) <= he.X + tol and math.abs(rel.Y) <= he.Y + tol and math.abs(rel.Z) <= he.Z + tol then
                    local outside = math.abs(rel.X) > hb.X - 0.02 or math.abs(rel.Y) > hb.Y - 0.02 or math.abs(rel.Z) > hb.Z - 0.02
                    if outside then
                        local dist = (point - h.Position).Magnitude
                        if dist < bestDist then
                            best, bestDist = h, dist
                        end
                    end
                end
            end
        end
    end
    return best
end

local function clampPointToBaseHead(head, point)
    local m = headMeta[head]
    if not m then return point end
    local hb = m.base * 0.5
    local rel = head.CFrame:PointToObjectSpace(point)
    local margin = 0.05
    local cx = math.clamp(rel.X, -hb.X + margin, hb.X - margin)
    local cy = math.clamp(rel.Y, -hb.Y + margin, hb.Y - margin)
    local cz = math.clamp(rel.Z, -hb.Z + margin, hb.Z - margin)
    return head.CFrame:PointToWorldSpace(Vector3.new(cx, cy, cz))
end

local function isCharAlive(char)
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    if hum.Health <= 0 then return false end
    if hum:GetAttribute("Dead") == true then return false end
    local h = hum:GetAttribute("Health")
    if type(h) == "number" and h <= 0 then return false end
    return true
end

-- Picks the head closest to the camera crosshair inside the configured FOV
-- cone (full angle, so FOV 180 = entire front hemisphere) with clear line of
-- sight from the muzzle (walls and other bodies block).
local function findSilentTarget(origin, range)
    local cam = workspace.CurrentCamera
    if not cam then return nil end
    local camCF = cam.CFrame
    local camPos = camCF.Position
    local look = camCF.LookVector
    local cosLimit = math.cos(math.rad(CFG.SilentAimFOV * 0.5))
    local localChar = LP.Character
    local best, bestScore = nil, math.huge
    range = tonumber(range) or 500
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local char = p.Character
            local head = char:FindFirstChild("Head")
            if head and head:IsA("BasePart") and isCharAlive(char) then
                local point = head.Position
                local toPoint = point - camPos
                local distCam = toPoint.Magnitude
                if distCam > 0.05 then
                    local dot = look:Dot(toPoint / distCam)
                    if dot >= cosLimit then
                        local distMuzzle = (point - origin).Magnitude
                        if distMuzzle <= range + 2 then
                            local params = RaycastParams.new()
                            params.FilterType = Enum.RaycastFilterType.Exclude
                            local exclude = { char }
                            if localChar then table.insert(exclude, localChar) end
                            params.FilterDescendantsInstances = exclude
                            local hit = workspace:Raycast(origin, point - origin, params)
                            if not hit then
                                local angle = math.acos(math.clamp(dot, -1, 1))
                                local score = angle * 1000 + distMuzzle * 0.01
                                if score < bestScore then
                                    bestScore = score
                                    best = { player = p, char = char, head = head, point = point, angle = angle, distance = distMuzzle }
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return best
end

local function installShotAssist()
    local okZS, ZS = pcall(function() return RS:WaitForChild("ZexisShared", 12) end)
    if not (okZS and ZS) then return false end
    local okCast, casterMod = pcall(function()
        return require(ZS:WaitForChild("Modules", 8):WaitForChild("Caster", 8))
    end)
    if okCast and type(casterMod) == "table" and type(casterMod.Cast) == "function" and not shotAssist.originalCast then
        shotAssist.caster = casterMod
        shotAssist.originalCast = casterMod.Cast
        local origCast = shotAssist.originalCast
        casterMod.Cast = function(origin, config, filter, spread, process, uid)
            local o, hitPoint, newUid = origCast(origin, config, filter, spread, process, uid)
            if process == true and o and newUid and typeof(hitPoint) == "Vector3" then
                prunePendingShots()
                pruneSilent()
                -- Silent aim: redirect the shot endpoint and the hit request to
                -- the best head inside FOV, keeping the camera/mouse untouched.
                if CFG.SilentAim and shotAssist.sendWrapped and shotAssist.originalSendRequest then
                    local range = (type(config) == "table" and tonumber(config.Range)) or 500
                    local okT, target = pcall(findSilentTarget, o, range)
                    if okT and target then
                        silentShots[newUid] = {
                            char = target.char,
                            head = target.head,
                            point = target.point,
                            player = target.player.Name,
                            angle = target.angle,
                            at = os.clock(),
                        }
                        return o, target.point, newUid
                    end
                end
                -- Expanded-head shell normalization (silent aim off or no target).
                local head = findExpandedHeadAt(hitPoint)
                if head then
                    local clamped = clampPointToBaseHead(head, hitPoint)
                    pendingShots[newUid] = { head = head, point = clamped, at = os.clock() }
                    return o, clamped, newUid
                end
            end
            return o, hitPoint, newUid
        end
    end
    task.spawn(function()
        local okK, Knit = pcall(function()
            return require(ZS:WaitForChild("Packages", 8):WaitForChild("Knit", 8))
        end)
        if not (okK and type(Knit) == "table" and type(Knit.GetController) == "function") then return end
        while alive do
            local okG, ctrl = pcall(Knit.GetController, "CombatController")
            if okG and type(ctrl) == "table" and type(ctrl.SendRequest) == "function" then
                if alive and shotAssist.controller ~= ctrl then
                    shotAssist.controller = ctrl
                    shotAssist.originalSendRequest = ctrl.SendRequest
                    local origSend = shotAssist.originalSendRequest
                    ctrl.SendRequest = function(self, ...)
                        local n = select("#", ...)
                        local cmd = ...
                        if cmd == "Fire" then
                            local bullets = select(2, ...)
                            local res = origSend(self, ...)
                            if type(bullets) == "table" and next(silentShots) then
                                local hasSilent = false
                                for _, b in ipairs(bullets) do
                                    if type(b) == "table" and type(b.UID) == "string" and silentShots[b.UID] then
                                        hasSilent = true
                                        break
                                    end
                                end
                                if hasSilent then
                                    pruneSilent()
                                    for _, b in ipairs(bullets) do
                                        if type(b) == "table" and type(b.UID) == "string" then
                                            local info = silentShots[b.UID]
                                            if info then
                                                silentShots[b.UID] = nil
                                                silentHandled[b.UID] = os.clock()
                                                pcall(origSend, self, "56d2123a3d", info.char, info.head, b.UID, info.point)
                                            end
                                        end
                                    end
                                end
                            end
                            return res
                        end
                        if cmd == "56d2123a3d" and n == 5 then
                            local char, part, uid = select(2, ...)
                            if type(uid) == "string" then
                                if silentHandled[uid] then
                                    -- Original FastCast ray hit another body; silent hit was already sent.
                                    return
                                end
                                local info = pendingShots[uid]
                                if info then
                                    pendingShots[uid] = nil
                                    return origSend(self, "56d2123a3d", char, info.head, uid, info.point)
                                end
                            end
                            return origSend(self, ...)
                        end
                        return origSend(self, ...)
                    end
                    shotAssist.sendWrapped = true
                end
                break
            end
            task.wait(0.2)
        end
    end)
    shotAssist.installed = shotAssist.originalCast ~= nil
    return true
end

-- ============================================================================
-- GUI (mobile-friendly drag panel)
-- ============================================================================
local C = {
    Ink = Color3.fromRGB(10, 14, 22),
    Panel = Color3.fromRGB(18, 25, 38),
    PanelHi = Color3.fromRGB(26, 36, 54),
    Line = Color3.fromRGB(48, 64, 88),
    Chalk = Color3.fromRGB(238, 244, 255),
    Mute = Color3.fromRGB(155, 173, 198),
    Faint = Color3.fromRGB(104, 122, 148),
    Amber = Color3.fromRGB(245, 176, 58),
    Cyan = Color3.fromRGB(79, 227, 255),
    Lime = Color3.fromRGB(91, 229, 154),
    LineOn = Color3.fromRGB(42, 84, 74),
}
local PANEL_W, EXPANDED_H, COLLAPSED_H = 320, 404, 52
local FOV_TRACK_W, FOV_KNOB_W = 192, 18

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = parent
    return c
end
local function stroke(parent, color, thickness, trans)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = trans or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end
local function tw(obj, dur, props)
    local t = TweenService:Create(obj, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local guiParent = nil
pcall(function() if gethui then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function()
        local o = p and p:FindFirstChild("YDX_Fluxo_Hitbox")
        if o then o:Destroy() end
    end)
end
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_Fluxo_Hitbox"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0, 0)
main.Size = UDim2.fromOffset(PANEL_W, CFG.Collapsed and COLLAPSED_H or EXPANDED_H)
main.BackgroundColor3 = C.Ink
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.ZIndex = 2
main.Parent = sg
corner(main, 16)
stroke(main, C.Line, 1)

local fovRing = Instance.new("Frame")
fovRing.Name = "SilentAimFovRing"
fovRing.AnchorPoint = Vector2.new(0.5, 0.5)
fovRing.Position = UDim2.fromScale(0.5, 0.5)
fovRing.Size = UDim2.fromOffset(160, 160)
fovRing.BackgroundTransparency = 1
fovRing.BorderSizePixel = 0
fovRing.Visible = false
fovRing.ZIndex = 1
fovRing.Parent = sg
local fovRingCorner = Instance.new("UICorner")
fovRingCorner.CornerRadius = UDim.new(1, 0)
fovRingCorner.Parent = fovRing
local fovRingStroke = stroke(fovRing, C.Cyan, 1.5, 0.55)

local accent = Instance.new("Frame")
accent.Size = UDim2.fromOffset(3, 16)
accent.Position = UDim2.fromOffset(12, 15)
accent.BackgroundColor3 = C.Amber
accent.BorderSizePixel = 0
accent.Parent = main
corner(accent, 2)

local title = Instance.new("TextLabel")
title.Text = "Fluxo Hitbox"
title.Font = Enum.Font.Oswald
title.TextSize = 18
title.TextColor3 = C.Chalk
title.TextXAlignment = Enum.TextXAlignment.Left
title.BackgroundTransparency = 1
title.Size = UDim2.fromOffset(170, 20)
title.Position = UDim2.fromOffset(21, 8)
title.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Text = "Head expander + silent aim"
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 9
subtitle.TextColor3 = C.Mute
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.BackgroundTransparency = 1
subtitle.Size = UDim2.fromOffset(170, 12)
subtitle.Position = UDim2.fromOffset(22, 27)
subtitle.Parent = main

local headerSummary = Instance.new("TextLabel")
headerSummary.Text = ""
headerSummary.Font = Enum.Font.GothamBold
headerSummary.TextSize = 11
headerSummary.TextColor3 = C.Lime
headerSummary.TextXAlignment = Enum.TextXAlignment.Right
headerSummary.BackgroundTransparency = 1
headerSummary.Size = UDim2.fromOffset(110, 20)
headerSummary.Position = UDim2.new(1, -46, 0, 15)
headerSummary.AnchorPoint = Vector2.new(1, 0)
headerSummary.Visible = CFG.Collapsed
headerSummary.Parent = main

local collapseBtn = Instance.new("TextButton")
collapseBtn.Size = UDim2.fromOffset(26, 26)
collapseBtn.Position = UDim2.new(1, -38, 0, 11)
collapseBtn.BackgroundColor3 = C.Panel
collapseBtn.Text = ""
collapseBtn.AutoButtonColor = false
collapseBtn.BorderSizePixel = 0
collapseBtn.Parent = main
corner(collapseBtn, 8)
stroke(collapseBtn, C.Line, 1)

local collapseGlyph = Instance.new("TextLabel")
collapseGlyph.Text = CFG.Collapsed and "^" or "v"
collapseGlyph.Font = Enum.Font.Oswald
collapseGlyph.TextSize = 15
collapseGlyph.TextColor3 = C.Mute
collapseGlyph.BackgroundTransparency = 1
collapseGlyph.Size = UDim2.fromScale(1, 1)
collapseGlyph.Parent = collapseBtn

local headerDrag = Instance.new("Frame")
headerDrag.Name = "HeaderDrag"
headerDrag.BackgroundTransparency = 1
headerDrag.Size = UDim2.fromOffset(278, 46)
headerDrag.Position = UDim2.fromOffset(0, 0)
headerDrag.ZIndex = 5
headerDrag.Parent = main

local body = Instance.new("Frame")
body.Name = "Body"
body.BackgroundTransparency = 1
body.Position = UDim2.fromOffset(0, 46)
body.Size = UDim2.fromOffset(PANEL_W, EXPANDED_H - 46)
body.Visible = not CFG.Collapsed
body.Parent = main

local master = Instance.new("TextButton")
master.Text = ""
master.AutoButtonColor = false
master.Size = UDim2.fromOffset(PANEL_W - 24, 58)
master.Position = UDim2.fromOffset(12, 0)
master.BackgroundColor3 = C.Panel
master.BorderSizePixel = 0
master.Parent = body
corner(master, 12)
local masterStroke = stroke(master, C.Line, 1)

local masterDot = Instance.new("Frame")
masterDot.Size = UDim2.fromOffset(8, 8)
masterDot.Position = UDim2.fromOffset(14, 25)
masterDot.BackgroundColor3 = C.Lime
masterDot.BorderSizePixel = 0
masterDot.Parent = master
corner(masterDot, 4)

local masterTitle = Instance.new("TextLabel")
masterTitle.Text = "Hitbox ativa"
masterTitle.Font = Enum.Font.GothamBold
masterTitle.TextSize = 13
masterTitle.TextColor3 = C.Chalk
masterTitle.TextXAlignment = Enum.TextXAlignment.Left
masterTitle.BackgroundTransparency = 1
masterTitle.Size = UDim2.fromOffset(170, 18)
masterTitle.Position = UDim2.fromOffset(30, 9)
masterTitle.Parent = master

local masterSub = Instance.new("TextLabel")
masterSub.Text = ""
masterSub.Font = Enum.Font.Gotham
masterSub.TextSize = 9
masterSub.TextColor3 = C.Mute
masterSub.TextXAlignment = Enum.TextXAlignment.Left
masterSub.BackgroundTransparency = 1
masterSub.Size = UDim2.fromOffset(178, 14)
masterSub.Position = UDim2.fromOffset(30, 28)
masterSub.Parent = master

local switchState = Instance.new("TextLabel")
switchState.Text = "ON"
switchState.Font = Enum.Font.GothamBold
switchState.TextSize = 10
switchState.TextColor3 = C.Lime
switchState.TextXAlignment = Enum.TextXAlignment.Right
switchState.BackgroundTransparency = 1
switchState.Size = UDim2.fromOffset(34, 18)
switchState.Position = UDim2.fromOffset(198, 20)
switchState.Parent = master

local switch = Instance.new("Frame")
switch.Size = UDim2.fromOffset(46, 26)
switch.Position = UDim2.fromOffset(238, 16)
switch.BackgroundColor3 = C.Lime
switch.BorderSizePixel = 0
switch.Parent = master
corner(switch, 13)

local switchKnob = Instance.new("Frame")
switchKnob.Size = UDim2.fromOffset(20, 20)
switchKnob.Position = UDim2.fromOffset(23, 3)
switchKnob.BackgroundColor3 = C.Chalk
switchKnob.BorderSizePixel = 0
switchKnob.Parent = switch
corner(switchKnob, 10)

local scaleCard = Instance.new("Frame")
scaleCard.Position = UDim2.fromOffset(12, 66)
scaleCard.Size = UDim2.fromOffset(PANEL_W - 24, 108)
scaleCard.BackgroundColor3 = C.Panel
scaleCard.BorderSizePixel = 0
scaleCard.Parent = body
corner(scaleCard, 12)
stroke(scaleCard, C.Line, 1)

local scaleLabel = Instance.new("TextLabel")
scaleLabel.Text = "Escala da cabeca"
scaleLabel.Font = Enum.Font.GothamBold
scaleLabel.TextSize = 10
scaleLabel.TextColor3 = C.Mute
scaleLabel.TextXAlignment = Enum.TextXAlignment.Left
scaleLabel.BackgroundTransparency = 1
scaleLabel.Size = UDim2.fromOffset(170, 16)
scaleLabel.Position = UDim2.fromOffset(12, 9)
scaleLabel.Parent = scaleCard

local scaleValue = Instance.new("TextLabel")
scaleValue.Text = fmtScale(CFG.Scale)
scaleValue.Font = Enum.Font.Oswald
scaleValue.TextSize = 20
scaleValue.TextColor3 = C.Cyan
scaleValue.TextXAlignment = Enum.TextXAlignment.Right
scaleValue.BackgroundTransparency = 1
scaleValue.Size = UDim2.fromOffset(90, 22)
scaleValue.Position = UDim2.fromOffset(194, 5)
scaleValue.Parent = scaleCard

local minusBtn = Instance.new("TextButton")
minusBtn.Text = "-"
minusBtn.Font = Enum.Font.Oswald
minusBtn.TextSize = 20
minusBtn.TextColor3 = C.Chalk
minusBtn.AutoButtonColor = false
minusBtn.Size = UDim2.fromOffset(38, 38)
minusBtn.Position = UDim2.fromOffset(12, 31)
minusBtn.BackgroundColor3 = C.PanelHi
minusBtn.BorderSizePixel = 0
minusBtn.Parent = scaleCard
corner(minusBtn, 10)
local minusStroke = stroke(minusBtn, C.Line, 1)

local plusBtn = Instance.new("TextButton")
plusBtn.Text = "+"
plusBtn.Font = Enum.Font.Oswald
plusBtn.TextSize = 20
plusBtn.TextColor3 = C.Chalk
plusBtn.AutoButtonColor = false
plusBtn.Size = UDim2.fromOffset(38, 38)
plusBtn.Position = UDim2.fromOffset(246, 31)
plusBtn.BackgroundColor3 = C.PanelHi
plusBtn.BorderSizePixel = 0
plusBtn.Parent = scaleCard
corner(plusBtn, 10)
local plusStroke = stroke(plusBtn, C.Line, 1)

local track = Instance.new("TextButton")
track.Text = ""
track.AutoButtonColor = false
track.Size = UDim2.fromOffset(180, 38)
track.Position = UDim2.fromOffset(58, 31)
track.BackgroundTransparency = 1
track.BorderSizePixel = 0
track.Parent = scaleCard

local trackBg = Instance.new("Frame")
trackBg.Size = UDim2.fromOffset(180, 8)
trackBg.Position = UDim2.fromOffset(0, 15)
trackBg.BackgroundColor3 = C.PanelHi
trackBg.BorderSizePixel = 0
trackBg.Parent = track
corner(trackBg, 4)

local trackFill = Instance.new("Frame")
trackFill.Size = UDim2.fromOffset(11, 8)
trackFill.Position = UDim2.fromOffset(0, 15)
trackFill.BackgroundColor3 = C.Cyan
trackFill.BorderSizePixel = 0
trackFill.Parent = track
corner(trackFill, 4)

local trackKnob = Instance.new("Frame")
trackKnob.Size = UDim2.fromOffset(22, 22)
trackKnob.Position = UDim2.fromOffset(0, 8)
trackKnob.BackgroundColor3 = C.Chalk
trackKnob.BorderSizePixel = 0
trackKnob.Parent = track
corner(trackKnob, 11)
stroke(trackKnob, C.Cyan, 2)

local PRESETS = {
    { label = "1.5x", value = 1.5 },
    { label = "2.0x", value = 2.0 },
    { label = "2.5x", value = 2.5 },
    { label = "3.0x", value = 3.0 },
}
local presetBtns = {}
for i, p in ipairs(PRESETS) do
    local b = Instance.new("TextButton")
    b.Text = p.label
    b.Font = Enum.Font.GothamBold
    b.TextSize = 10
    b.TextColor3 = C.Mute
    b.AutoButtonColor = false
    b.Size = UDim2.fromOffset(63, 24)
    b.Position = UDim2.fromOffset(13 + (i - 1) * 69, 77)
    b.BackgroundColor3 = C.PanelHi
    b.BorderSizePixel = 0
    b.Parent = scaleCard
    corner(b, 7)
    local st = stroke(b, C.Line, 1, 0.35)
    presetBtns[i] = { btn = b, stroke = st, value = p.value }
end

-- Silent Aim card
local silentCard = Instance.new("Frame")
silentCard.Name = "SilentCard"
silentCard.Position = UDim2.fromOffset(12, 182)
silentCard.Size = UDim2.fromOffset(PANEL_W - 24, 92)
silentCard.BackgroundColor3 = C.Panel
silentCard.BorderSizePixel = 0
silentCard.Parent = body
corner(silentCard, 12)
local silentCardStroke = stroke(silentCard, C.Line, 1)

local silentBtn = Instance.new("TextButton")
silentBtn.Text = ""
silentBtn.AutoButtonColor = false
silentBtn.Size = UDim2.fromOffset(PANEL_W - 24, 34)
silentBtn.Position = UDim2.fromOffset(0, 0)
silentBtn.BackgroundTransparency = 1
silentBtn.BorderSizePixel = 0
silentBtn.Parent = silentCard

local silentTitle = Instance.new("TextLabel")
silentTitle.Text = "Silent Aim"
silentTitle.Font = Enum.Font.GothamBold
silentTitle.TextSize = 11
silentTitle.TextColor3 = C.Chalk
silentTitle.TextXAlignment = Enum.TextXAlignment.Left
silentTitle.BackgroundTransparency = 1
silentTitle.Size = UDim2.fromOffset(150, 16)
silentTitle.Position = UDim2.fromOffset(12, 6)
silentTitle.Parent = silentBtn

local silentSub = Instance.new("TextLabel")
silentSub.Text = "desligado"
silentSub.Font = Enum.Font.Gotham
silentSub.TextSize = 9
silentSub.TextColor3 = C.Mute
silentSub.TextXAlignment = Enum.TextXAlignment.Left
silentSub.BackgroundTransparency = 1
silentSub.Size = UDim2.fromOffset(180, 12)
silentSub.Position = UDim2.fromOffset(12, 20)
silentSub.Parent = silentBtn

local silentState = Instance.new("TextLabel")
silentState.Text = "OFF"
silentState.Font = Enum.Font.GothamBold
silentState.TextSize = 10
silentState.TextColor3 = C.Mute
silentState.TextXAlignment = Enum.TextXAlignment.Right
silentState.BackgroundTransparency = 1
silentState.Size = UDim2.fromOffset(32, 16)
silentState.Position = UDim2.fromOffset(212, 9)
silentState.Parent = silentBtn

local silentSwitch = Instance.new("Frame")
silentSwitch.Size = UDim2.fromOffset(40, 22)
silentSwitch.Position = UDim2.fromOffset(246, 6)
silentSwitch.BackgroundColor3 = C.PanelHi
silentSwitch.BorderSizePixel = 0
silentSwitch.Parent = silentBtn
corner(silentSwitch, 11)

local silentKnob = Instance.new("Frame")
silentKnob.Size = UDim2.fromOffset(16, 16)
silentKnob.Position = UDim2.fromOffset(3, 3)
silentKnob.BackgroundColor3 = C.Chalk
silentKnob.BorderSizePixel = 0
silentKnob.Parent = silentSwitch
corner(silentKnob, 8)

local fovTrack = Instance.new("TextButton")
fovTrack.Text = ""
fovTrack.AutoButtonColor = false
fovTrack.Size = UDim2.fromOffset(FOV_TRACK_W, 24)
fovTrack.Position = UDim2.fromOffset(12, 38)
fovTrack.BackgroundTransparency = 1
fovTrack.BorderSizePixel = 0
fovTrack.Parent = silentCard

local fovTrackBg = Instance.new("Frame")
fovTrackBg.Size = UDim2.fromOffset(FOV_TRACK_W, 6)
fovTrackBg.Position = UDim2.fromOffset(0, 9)
fovTrackBg.BackgroundColor3 = C.PanelHi
fovTrackBg.BorderSizePixel = 0
fovTrackBg.Parent = fovTrack
corner(fovTrackBg, 3)

local fovTrackFill = Instance.new("Frame")
fovTrackFill.Size = UDim2.fromOffset(14, 6)
fovTrackFill.Position = UDim2.fromOffset(0, 9)
fovTrackFill.BackgroundColor3 = C.Cyan
fovTrackFill.BorderSizePixel = 0
fovTrackFill.Parent = fovTrack
corner(fovTrackFill, 3)

local fovKnob = Instance.new("Frame")
fovKnob.Size = UDim2.fromOffset(FOV_KNOB_W, FOV_KNOB_W)
fovKnob.Position = UDim2.fromOffset(0, 3)
fovKnob.BackgroundColor3 = C.Chalk
fovKnob.BorderSizePixel = 0
fovKnob.Parent = fovTrack
corner(fovKnob, 9)
stroke(fovKnob, C.Cyan, 2)

local silentFovValue = Instance.new("TextLabel")
silentFovValue.Text = tostring(CFG.SilentAimFOV)
silentFovValue.Font = Enum.Font.Oswald
silentFovValue.TextSize = 20
silentFovValue.TextColor3 = C.Cyan
silentFovValue.TextXAlignment = Enum.TextXAlignment.Right
silentFovValue.BackgroundTransparency = 1
silentFovValue.Size = UDim2.fromOffset(72, 24)
silentFovValue.Position = UDim2.fromOffset(212, 38)
silentFovValue.Parent = silentCard

local FOV_PRESETS = { 10, 45, 90, 180 }
local fovPresetBtns = {}
for i, val in ipairs(FOV_PRESETS) do
    local b = Instance.new("TextButton")
    b.Text = tostring(val)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.TextColor3 = C.Mute
    b.AutoButtonColor = false
    b.Size = UDim2.fromOffset(63, 22)
    b.Position = UDim2.fromOffset(12 + (i - 1) * 69, 68)
    b.BackgroundColor3 = C.PanelHi
    b.BorderSizePixel = 0
    b.Parent = silentCard
    corner(b, 7)
    local st = stroke(b, C.Line, 1, 0.35)
    fovPresetBtns[i] = { btn = b, stroke = st, value = val }
end

local showBoxBtn = Instance.new("TextButton")
showBoxBtn.Text = ""
showBoxBtn.AutoButtonColor = false
showBoxBtn.Size = UDim2.fromOffset(184, 40)
showBoxBtn.Position = UDim2.fromOffset(12, 282)
showBoxBtn.BackgroundColor3 = C.Panel
showBoxBtn.BorderSizePixel = 0
showBoxBtn.Parent = body
corner(showBoxBtn, 12)
stroke(showBoxBtn, C.Line, 1)

local showBoxCheck = Instance.new("Frame")
showBoxCheck.Size = UDim2.fromOffset(14, 14)
showBoxCheck.Position = UDim2.fromOffset(12, 13)
showBoxCheck.BackgroundColor3 = C.PanelHi
showBoxCheck.BorderSizePixel = 0
showBoxCheck.Parent = showBoxBtn
corner(showBoxCheck, 4)
stroke(showBoxCheck, C.Line, 1)

local showBoxInner = Instance.new("Frame")
showBoxInner.Size = UDim2.fromOffset(8, 8)
showBoxInner.Position = UDim2.fromOffset(3, 3)
showBoxInner.BackgroundColor3 = C.Cyan
showBoxInner.BorderSizePixel = 0
showBoxInner.Visible = false
showBoxInner.Parent = showBoxCheck
corner(showBoxInner, 2)

local showBoxTitle = Instance.new("TextLabel")
showBoxTitle.Text = "Mostrar caixa"
showBoxTitle.Font = Enum.Font.GothamBold
showBoxTitle.TextSize = 11
showBoxTitle.TextColor3 = C.Chalk
showBoxTitle.TextXAlignment = Enum.TextXAlignment.Left
showBoxTitle.BackgroundTransparency = 1
showBoxTitle.Size = UDim2.fromOffset(130, 15)
showBoxTitle.Position = UDim2.fromOffset(34, 6)
showBoxTitle.Parent = showBoxBtn

local showBoxSub = Instance.new("TextLabel")
showBoxSub.Text = "contorno da hitbox"
showBoxSub.Font = Enum.Font.Gotham
showBoxSub.TextSize = 9
showBoxSub.TextColor3 = C.Mute
showBoxSub.TextXAlignment = Enum.TextXAlignment.Left
showBoxSub.BackgroundTransparency = 1
showBoxSub.Size = UDim2.fromOffset(140, 13)
showBoxSub.Position = UDim2.fromOffset(34, 21)
showBoxSub.Parent = showBoxBtn

local resetBtn = Instance.new("TextButton")
resetBtn.Text = "Reset 2.0x"
resetBtn.Font = Enum.Font.GothamBold
resetBtn.TextSize = 10
resetBtn.TextColor3 = C.Mute
resetBtn.AutoButtonColor = false
resetBtn.Size = UDim2.fromOffset(104, 40)
resetBtn.Position = UDim2.fromOffset(204, 282)
resetBtn.BackgroundColor3 = C.Panel
resetBtn.BorderSizePixel = 0
resetBtn.Parent = body
corner(resetBtn, 12)
stroke(resetBtn, C.Line, 1)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.fromOffset(6, 6)
statusDot.Position = UDim2.fromOffset(14, 332)
statusDot.BackgroundColor3 = C.Lime
statusDot.BorderSizePixel = 0
statusDot.Parent = body
corner(statusDot, 3)

local statusLabel = Instance.new("TextLabel")
statusLabel.Text = ""
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 9
statusLabel.TextColor3 = C.Mute
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.BackgroundTransparency = 1
statusLabel.Size = UDim2.fromOffset(172, 16)
statusLabel.Position = UDim2.fromOffset(24, 327)
statusLabel.Parent = body

local hintLabel = Instance.new("TextLabel")
hintLabel.Text = "H hit / F aim"
hintLabel.Font = Enum.Font.Gotham
hintLabel.TextSize = 9
hintLabel.TextColor3 = C.Faint
hintLabel.TextXAlignment = Enum.TextXAlignment.Right
hintLabel.BackgroundTransparency = 1
hintLabel.Size = UDim2.fromOffset(108, 16)
hintLabel.Position = UDim2.fromOffset(200, 327)
hintLabel.Parent = body

local function getViewportSize()
    local cam = workspace.CurrentCamera
    if cam then return cam.ViewportSize end
    return Vector2.new(1280, 720)
end

local function updateFovRing()
    if not fovRing then return end
    if not (alive and CFG.SilentAim) then
        fovRing.Visible = false
        return
    end
    local vp = getViewportSize()
    local cam = workspace.CurrentCamera
    local camFov = (cam and tonumber(cam.FieldOfView)) or 70
    if camFov < 1 then camFov = 70 end
    local halfAng = math.rad(math.min(CFG.SilentAimFOV, 178) * 0.5)
    local camHalf = math.rad(camFov * 0.5)
    local radius = math.tan(halfAng) / math.tan(camHalf) * (vp.Y * 0.5)
    radius = math.clamp(radius, 6, math.max(vp.X, vp.Y))
    local d = math.floor(radius * 2 + 0.5)
    fovRing.Size = UDim2.fromOffset(d, d)
    fovRing.Visible = true
end

local function clampPos(x, y)
    local vp = getViewportSize()
    local h = CFG.Collapsed and COLLAPSED_H or EXPANDED_H
    local margin = 8
    local maxX = math.max(margin, vp.X - PANEL_W - margin)
    local maxY = math.max(margin, vp.Y - h - margin)
    return math.clamp(x, margin, maxX), math.clamp(y, margin, maxY)
end

local function setPanelPos(x, y)
    main.Position = UDim2.fromOffset(x, y)
end

refreshUI = function(animate)
    if not (alive and main) then return end
    local on = CFG.Enabled
    local active = on and CFG.Scale > 1.0001
    local count = countExpanded()

    local subText
    if not on then
        subText = "OFF - desativada"
    elseif CFG.Scale <= 1.0001 then
        subText = "ON - escala 1.0x"
    else
        subText = string.format("ON - %d alvo%s", count, count == 1 and "" or "s")
    end
    masterSub.Text = subText

    local switchBg = on and C.Lime or C.PanelHi
    local knobX = on and 23 or 3
    local stateText = on and "ON" or "OFF"
    local stateColor = on and C.Lime or C.Mute
    local dotColor = (on and count > 0) and C.Lime or (on and C.Amber or C.Mute)
    if animate then
        tw(switch, 0.14, { BackgroundColor3 = switchBg })
        tw(switchKnob, 0.14, { Position = UDim2.fromOffset(knobX, 3) })
        tw(switchState, 0.14, { TextColor3 = stateColor })
        tw(masterDot, 0.14, { BackgroundColor3 = dotColor })
        tw(masterStroke, 0.14, { Color = on and C.LineOn or C.Line })
    else
        switch.BackgroundColor3 = switchBg
        switchKnob.Position = UDim2.fromOffset(knobX, 3)
        switchState.TextColor3 = stateColor
        masterDot.BackgroundColor3 = dotColor
        masterStroke.Color = on and C.LineOn or C.Line
    end
    switchState.Text = stateText

    scaleValue.Text = fmtScale(CFG.Scale)
    local frac = (CFG.Scale - MIN_SCALE) / (MAX_SCALE - MIN_SCALE)
    local kx = frac * 158
    local fillW = 11 + frac * 158
    if animate then
        tw(trackKnob, 0.12, { Position = UDim2.fromOffset(kx, 8) })
    else
        trackKnob.Position = UDim2.fromOffset(kx, 8)
    end
    trackFill.Size = UDim2.fromOffset(fillW, 8)
    scaleValue.TextColor3 = active and C.Cyan or C.Mute

    for _, item in ipairs(presetBtns) do
        local selected = math.abs(CFG.Scale - item.value) < 0.05
        item.btn.BackgroundColor3 = selected and C.Lime or C.PanelHi
        item.btn.TextColor3 = selected and C.Ink or C.Mute
        item.stroke.Color = selected and C.Lime or C.Line
        item.stroke.Transparency = selected and 0 or 0.35
    end

    local silentOn = CFG.SilentAim
    local silentBg = silentOn and C.Cyan or C.PanelHi
    local silentKnobX = silentOn and 21 or 3
    local silentStateText = silentOn and "ON" or "OFF"
    local silentStateColor = silentOn and C.Cyan or C.Mute
    if animate then
        tw(silentSwitch, 0.14, { BackgroundColor3 = silentBg })
        tw(silentKnob, 0.14, { Position = UDim2.fromOffset(silentKnobX, 3) })
        tw(silentState, 0.14, { TextColor3 = silentStateColor })
        tw(silentCardStroke, 0.14, { Color = silentOn and C.Cyan or C.Line })
    else
        silentSwitch.BackgroundColor3 = silentBg
        silentKnob.Position = UDim2.fromOffset(silentKnobX, 3)
        silentState.TextColor3 = silentStateColor
        silentCardStroke.Color = silentOn and C.Cyan or C.Line
    end
    silentState.Text = silentStateText
    silentSub.Text = silentOn and string.format("FOV %d graus - ativo", CFG.SilentAimFOV) or "desligado"
    silentFovValue.Text = tostring(CFG.SilentAimFOV)
    silentFovValue.TextColor3 = silentOn and C.Cyan or C.Mute
    local fovFrac = (CFG.SilentAimFOV - MIN_FOV) / (MAX_FOV - MIN_FOV)
    local fkx = fovFrac * (FOV_TRACK_W - FOV_KNOB_W)
    local ffillW = 9 + fovFrac * (FOV_TRACK_W - 9)
    if animate then
        tw(fovKnob, 0.12, { Position = UDim2.fromOffset(fkx, 3) })
    else
        fovKnob.Position = UDim2.fromOffset(fkx, 3)
    end
    fovTrackFill.Size = UDim2.fromOffset(ffillW, 6)
    for _, item in ipairs(fovPresetBtns) do
        local selected = math.abs(CFG.SilentAimFOV - item.value) < 0.01
        item.btn.BackgroundColor3 = selected and C.Cyan or C.PanelHi
        item.btn.TextColor3 = selected and C.Ink or C.Mute
        item.stroke.Color = selected and C.Cyan or C.Line
        item.stroke.Transparency = selected and 0 or 0.35
    end

    showBoxInner.Visible = CFG.ShowBoxes
    showBoxCheck.BackgroundColor3 = CFG.ShowBoxes and C.Cyan or C.PanelHi
    showBoxTitle.TextColor3 = CFG.ShowBoxes and C.Cyan or C.Chalk

    if not on then
        if CFG.SilentAim then
            statusLabel.Text = string.format("Silent Aim ON - FOV %d", CFG.SilentAimFOV)
        else
            statusLabel.Text = "Hitbox desligada"
        end
    elseif CFG.Scale <= 1.0001 then
        statusLabel.Text = "Escala 1.0x (sem efeito)"
    elseif count == 0 then
        statusLabel.Text = "Aguardando alvos..."
    else
        statusLabel.Text = string.format("%d alvo%s expandido%s", count, count == 1 and "" or "s", count == 1 and "" or "s")
    end
    if active and count > 0 then
        statusDot.BackgroundColor3 = C.Lime
    elseif on then
        statusDot.BackgroundColor3 = C.Amber
    elseif CFG.SilentAim then
        statusDot.BackgroundColor3 = C.Cyan
    else
        statusDot.BackgroundColor3 = C.Mute
    end

    headerSummary.Text = on and (fmtScale(CFG.Scale) .. " ON") or "OFF"
    headerSummary.TextColor3 = on and C.Lime or C.Mute
    collapseGlyph.Text = CFG.Collapsed and "^" or "v"
    body.Visible = not CFG.Collapsed
    updateFovRing()
end

local function setEnabled(v)
    CFG.Enabled = v and true or false
    if CFG.Enabled then
        applyAll()
    else
        restoreAll()
    end
    for _, st in pairs(states) do
        if st.head then updateBox(st.head) end
    end
    save()
    refreshUI(true)
end

local function setShowBoxes(v)
    CFG.ShowBoxes = v and true or false
    for _, st in pairs(states) do
        if st.head then updateBox(st.head) end
    end
    save()
    refreshUI(true)
end

local function setScale(v, doSave)
    local nv = clampScale(v)
    if nv == CFG.Scale then
        refreshUI(false)
        if doSave then save() end
        return
    end
    CFG.Scale = nv
    if CFG.Enabled then
        applyAll()
    end
    for _, st in pairs(states) do
        if st.head then updateBox(st.head) end
    end
    refreshUI(false)
    if doSave then save() end
end

local function setSilentAim(v, doSave)
    CFG.SilentAim = v and true or false
    if not CFG.SilentAim then
        for uid in pairs(silentShots) do silentShots[uid] = nil end
        for uid in pairs(silentHandled) do silentHandled[uid] = nil end
    end
    if doSave ~= false then save() end
    refreshUI(true)
end

local function setSilentFov(v, doSave)
    local nv = clampFov(v)
    if nv == CFG.SilentAimFOV then
        refreshUI(false)
        if doSave then save() end
        return
    end
    CFG.SilentAimFOV = nv
    refreshUI(false)
    if doSave then save() end
end

local function setCollapsed(v, animate)
    CFG.Collapsed = v and true or false
    collapseGlyph.Text = CFG.Collapsed and "^" or "v"
    headerSummary.Visible = CFG.Collapsed
    body.Visible = not CFG.Collapsed
    local target = UDim2.fromOffset(PANEL_W, CFG.Collapsed and COLLAPSED_H or EXPANDED_H)
    if animate then
        tw(main, 0.16, { Size = target })
    else
        main.Size = target
    end
    local pos = main.Position
    local x, y = clampPos(pos.X.Offset, pos.Y.Offset)
    setPanelPos(x, y)
    if CFG.PanelX or CFG.PanelY then
        CFG.PanelX, CFG.PanelY = x, y
    end
    refreshUI(animate)
end

-- ============================================================================
-- Interaction wiring
-- ============================================================================
local dragInput, dragStart, startPanelX, startPanelY
local sliderTouch, sliderActive = nil, false

local function sliderFromX(screenX)
    local frac = math.clamp((screenX - track.AbsolutePosition.X - 11) / 158, 0, 1)
    return MIN_SCALE + frac * (MAX_SCALE - MIN_SCALE)
end

local function endSlider()
    if not sliderActive then return end
    sliderActive = false
    sliderTouch = nil
    save()
end

track.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        sliderActive = true
        sliderTouch = input
        setScale(sliderFromX(input.Position.X), false)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                endSlider()
            end
        end)
    end
end)

local fovTouch, fovActive = nil, false
local function fovFromX(screenX)
    local frac = math.clamp((screenX - fovTrack.AbsolutePosition.X - 9) / (FOV_TRACK_W - FOV_KNOB_W), 0, 1)
    return MIN_FOV + frac * (MAX_FOV - MIN_FOV)
end
local function endFovSlider()
    if not fovActive then return end
    fovActive = false
    fovTouch = nil
    save()
end
fovTrack.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        fovActive = true
        fovTouch = input
        setSilentFov(fovFromX(input.Position.X), false)
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                endFovSlider()
            end
        end)
    end
end)

headerDrag.Active = true
headerDrag.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
        dragStart = input.Position
        local pos = main.Position
        startPanelX, startPanelY = pos.X.Offset, pos.Y.Offset
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End and dragInput == input then
                dragInput = nil
                local fp = main.Position
                local x, y = clampPos(fp.X.Offset, fp.Y.Offset)
                CFG.PanelX, CFG.PanelY = x, y
                setPanelPos(x, y)
                save()
            end
        end)
    end
end)

keepConn(UIS.InputChanged:Connect(function(input)
    if not alive then return end
    local ut = input.UserInputType
    if sliderActive and (ut == Enum.UserInputType.MouseMovement or input == sliderTouch) then
        setScale(sliderFromX(input.Position.X), false)
    end
    if fovActive and (ut == Enum.UserInputType.MouseMovement or input == fovTouch) then
        setSilentFov(fovFromX(input.Position.X), false)
    end
    if dragInput and (ut == Enum.UserInputType.MouseMovement or input == dragInput) then
        local d = input.Position - dragStart
        setPanelPos(clampPos(startPanelX + d.X, startPanelY + d.Y))
    end
end))

local function reclampPanel()
    if not (alive and main) then return end
    local p = main.Position
    local x, y = clampPos(p.X.Offset, p.Y.Offset)
    setPanelPos(x, y)
    if CFG.PanelX or CFG.PanelY then
        CFG.PanelX, CFG.PanelY = x, y
    end
end

local function bindCameraSignals()
    local cam = workspace.CurrentCamera
    if not cam then return end
    pcall(function()
        keepConn(cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            reclampPanel()
            updateFovRing()
        end))
    end)
    pcall(function()
        keepConn(cam:GetPropertyChangedSignal("FieldOfView"):Connect(updateFovRing))
    end)
end
bindCameraSignals()
pcall(function()
    keepConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        bindCameraSignals()
        reclampPanel()
        updateFovRing()
    end))
end)

master.Activated:Connect(function()
    if alive then setEnabled(not CFG.Enabled) end
end)
collapseBtn.Activated:Connect(function()
    if not alive then return end
    setCollapsed(not CFG.Collapsed, true)
    save()
end)
minusBtn.Activated:Connect(function()
    if alive then setScale(CFG.Scale - SCALE_STEP, true) end
end)
plusBtn.Activated:Connect(function()
    if alive then setScale(CFG.Scale + SCALE_STEP, true) end
end)
for _, item in ipairs(presetBtns) do
    item.btn.Activated:Connect(function()
        if alive then setScale(item.value, true) end
    end)
end
showBoxBtn.Activated:Connect(function()
    if alive then setShowBoxes(not CFG.ShowBoxes) end
end)
resetBtn.Activated:Connect(function()
    if alive then setScale(DEFAULT_SCALE, true) end
end)
silentBtn.Activated:Connect(function()
    if alive then setSilentAim(not CFG.SilentAim) end
end)
for _, item in ipairs(fovPresetBtns) do
    item.btn.Activated:Connect(function()
        if alive then setSilentFov(item.value, true) end
    end)
end

keepConn(UIS.InputBegan:Connect(function(input)
    if not alive then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    elseif input.KeyCode == Enum.KeyCode.H then
        if UIS:GetFocusedTextBox() then return end
        setEnabled(not CFG.Enabled)
    elseif input.KeyCode == Enum.KeyCode.F then
        if UIS:GetFocusedTextBox() then return end
        setSilentAim(not CFG.SilentAim)
    end
end))

-- Initial layout
do
    local vp0 = getViewportSize()
    local ix = CFG.PanelX or math.max(16, vp0.X - PANEL_W - 16)
    local iy = CFG.PanelY or math.floor((vp0.Y - (CFG.Collapsed and COLLAPSED_H or EXPANDED_H)) / 2)
    ix, iy = clampPos(ix, iy)
    setPanelPos(ix, iy)
end
refreshUI(false)

-- ============================================================================
-- Cleanup
-- ============================================================================
local function cleanup()
    if not alive then return end
    alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)

    for player, st in pairs(states) do
        for _, c in ipairs(st.charConns) do pcall(function() c:Disconnect() end) end
        for _, c in ipairs(st.conns) do pcall(function() c:Disconnect() end) end
        if st.head then restoreHead(st.head) end
        states[player] = nil
    end

    local headList = {}
    for head in pairs(headMeta) do table.insert(headList, head) end
    for _, head in ipairs(headList) do
        local m = headMeta[head]
        if m then
            pcall(function()
                if m.applied and head.Parent and vecNear(head.Size, m.applied) then
                    head.Size = m.base
                end
            end)
            if m.conn then pcall(function() m.conn:Disconnect() end) end
            headMeta[head] = nil
        end
    end

    for head in pairs(boxes) do
        local box = boxes[head]
        if box then pcall(function() box:Destroy() end) end
        boxes[head] = nil
    end
    if visualsFolder then
        pcall(function() visualsFolder:Destroy() end)
        visualsFolder = nil
    end
    if shotAssist.caster and shotAssist.originalCast then
        pcall(function() shotAssist.caster.Cast = shotAssist.originalCast end)
    end
    if shotAssist.controller and shotAssist.originalSendRequest then
        pcall(function() shotAssist.controller.SendRequest = shotAssist.originalSendRequest end)
    end
    shotAssist.installed = false
    shotAssist.sendWrapped = false
    for uid in pairs(pendingShots) do pendingShots[uid] = nil end
    for uid in pairs(silentShots) do silentShots[uid] = nil end
    for uid in pairs(silentHandled) do silentHandled[uid] = nil end
    if sg then
        pcall(function() sg:Destroy() end)
        sg = nil
    end
    GENV.__YDX_FLUXO_HITBOX_CLEANUP = nil
    print("[yDx | Fluxo Hitbox] cleanup complete.")
end
GENV.__YDX_FLUXO_HITBOX_CLEANUP = cleanup
GENV.__YDX_FLUXO_HITBOX = {
    Config = CFG,
    ApplyAll = applyAll,
    RestoreAll = restoreAll,
    SetEnabled = setEnabled,
    SetScale = setScale,
    SetShowBoxes = setShowBoxes,
    SetSilentAim = setSilentAim,
    SetSilentFOV = setSilentFov,
    SetCollapsed = setCollapsed,
    GetCount = countExpanded,
    FindSilentTarget = findSilentTarget,
    SilentShots = silentShots,
    Save = save,
    ShotAssist = shotAssist,
}

installShotAssist()
print(string.format("[yDx | Fluxo Hitbox] armed - enabled=%s scale=%.1fx targets=%d assist=%s silent=%s fov=%d", tostring(CFG.Enabled), CFG.Scale, countExpanded(), tostring(shotAssist.installed), tostring(CFG.SilentAim), CFG.SilentAimFOV))
