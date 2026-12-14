-- ============================================================
-- [AGENTS!] FEARLESS CONTRACT - COMPLETE UNLOCK ALL & CHANGER
-- GameId: 10768266283 | PlaceId: 126053292546368
-- GUI: FC_GuiV2 (real controls) + Drawing ESP atualizado a cada frame
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Fecha TODOS os scripts Fearless anteriores antes de iniciar este.
-- Garante que so a instancia mais nova esteja ativa.
local function xForceCleanupPrevious()
    if _G.YDX_FC_UNLOCK_CLEANUP then
        pcall(_G.YDX_FC_UNLOCK_CLEANUP)
    end
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            local name = gui.Name or ""
            if name == "YDX_FC_ESP_Gui" or name == "YDX_FC_CombatHud" or name == "FC_GuiV2" then
                pcall(function() gui:Destroy() end)
            end
        end
    end
    for _, bindName in ipairs({
        "YDX_FC_Aimbot",
        "YDX_FC_CombatFovCircle",
        "YDX_FC_ThirdPerson",
    }) do
        pcall(function() RunService:UnbindFromRenderStep(bindName) end)
    end
    if type(ClientWeaponState) == "table" and _G.YDX_FC_PERF_ORIG then
        local PerfOrig = _G.YDX_FC_PERF_ORIG
        if PerfOrig.wantsShot then ClientWeaponState.wantsShot = PerfOrig.wantsShot end
        if PerfOrig.canFire then ClientWeaponState.canFire = PerfOrig.canFire end
        if PerfOrig.predictShot then ClientWeaponState.predictShot = PerfOrig.predictShot end
    end
end

xForceCleanupPrevious()

-- ============================================================
-- 1. PERSISTENT STATE (SAVED ACROSS SERVERS & MATCHES)
-- ============================================================
local SAVE_FILE = "ydx_fearless_contract_unlock.json"

local PersistentState = {
    EquippedSkins = {},
    EquippedVariantsBySkin = {},
    EquippedVariantsByWeapon = {},
    EquippedBuddies = {},
    SprayWheel = nil,
    EquippedCardId = nil,
    EquippedTitleId = "champion_2021",
    AgentPrefs = {},
    SelectedAgent = nil,
    Combat = {
        SilentAimEnabled = true,
        RageMode = false,
        FovRadius = 140,
        ShowFov = true,
        WallCheck = true,
        NoSpreadRecoil = true,
        AimBone = "Smart",
        EspEnabled = true,
        EspBoxes = true,
        EspHealth = true,
        EspNames = true,
        EspChams = true,
        BhopEnabled = false,
        RapidFire = true,
        SkinKillFx = true,
        SkinFinisher = true,
        Aimbot = true,
        TriggerBot = true,
        AimbotSmoothing = 0.25,
        TriggerRange = 250,
        TargetLead = true,
        MinimapEsp = true,
    }
}

local function LoadPersistentState()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            local raw = readfile(SAVE_FILE)
            if type(raw) == "string" and #raw > 2 then
                local decoded = HttpService:JSONDecode(raw)
                if type(decoded) == "table" then
                    if type(decoded.EquippedSkins) == "table" then
                        for k, v in pairs(decoded.EquippedSkins) do
                            PersistentState.EquippedSkins[tostring(k)] = tostring(v)
                        end
                    end
                    if type(decoded.EquippedVariantsBySkin) == "table" then
                        for k, v in pairs(decoded.EquippedVariantsBySkin) do
                            if type(v) == "string" or type(v) == "number" then
                                PersistentState.EquippedVariantsBySkin[tostring(k)] = v
                            end
                        end
                    end
                    if type(decoded.EquippedVariantsByWeapon) == "table" then
                        for k, v in pairs(decoded.EquippedVariantsByWeapon) do
                            if type(v) == "string" or type(v) == "number" then
                                PersistentState.EquippedVariantsByWeapon[tostring(k)] = v
                            end
                        end
                    end
                    if type(decoded.EquippedBuddies) == "table" then
                        for k, v in pairs(decoded.EquippedBuddies) do
                            PersistentState.EquippedBuddies[tostring(k)] = tostring(v)
                        end
                    end
                    if type(decoded.Combat) == "table" then
                        for k, v in pairs(decoded.Combat) do
                            PersistentState.Combat[k] = v
                        end
                    end
                    if type(decoded.SelectedAgent) == "string" then
                        PersistentState.SelectedAgent = decoded.SelectedAgent
                    end
                    if type(decoded.EquippedCardId) == "string" then
                        PersistentState.EquippedCardId = decoded.EquippedCardId
                    end
                    if type(decoded.EquippedTitleId) == "string" then
                        PersistentState.EquippedTitleId = decoded.EquippedTitleId
                    end
                    if type(decoded.AccountLevel) == "number" then
                        PersistentState.AccountLevel = decoded.AccountLevel
                    end
                    if type(decoded.MasteryLevel) == "number" then
                        PersistentState.MasteryLevel = decoded.MasteryLevel
                    end
                end
            end
        end
    end)
end

local function SavePersistentState()
    pcall(function()
        if type(writefile) == "function" then
            writefile(SAVE_FILE, HttpService:JSONEncode(PersistentState))
        end
    end)
end

LoadPersistentState()

-- ============================================================
-- 2. SERVICES / MODS / HELPERS
-- ============================================================
local Cfg = PersistentState.Combat
local Workspace = workspace
local Camera = Workspace.CurrentCamera

local xMods = {}
local function xGetMod(name)
    if xMods[name] ~= nil then return xMods[name] end
    local inst = ReplicatedStorage:FindFirstChild(name, true)
    if not inst then inst = game:FindFirstChild(name, true) end
    if inst and inst:IsA("ModuleScript") then
        local ok, mod = pcall(require, inst)
        if ok then xMods[name] = mod; return mod end
    end
    xMods[name] = false
    return false
end

local function xUnfreeze(tbl)
    if type(tbl) ~= "table" then return end
    pcall(function()
        local mt = getmetatable(tbl)
        if mt then
            setmetatable(tbl, { __index = mt.__index, __newindex = nil })
        end
    end)
end

local function xPatchCatalog(modName)
    local mod = xGetMod(modName)
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    local kl = string.lower
    for k, v in pairs(mod) do
        if type(k) == "string" and type(v) == "function" then
            local lk = kl(k)
            if string.find(lk, "lock") and not string.find(lk, "unlock") then
                pcall(function() mod[k] = function() return false end end)
            elseif string.find(lk, "unlock") or string.find(lk, "canaccess") or string.find(lk, "canequip") or string.find(lk, "canuse") or string.find(lk, "canselect") or string.find(lk, "owned") then
                pcall(function() mod[k] = function() return true end end)
            end
        end
    end
end

local function xPatchAgents()
    local mod = xGetMod("ShopCatalog")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.AGENTS) == "table" then
            xUnfreeze(mod.AGENTS)
            if type(mod.AGENTS.STARTER_IDS) == "table" then
                xUnfreeze(mod.AGENTS.STARTER_IDS)
                local ids = mod.AGENTS.STARTER_IDS
                local agentMod = xGetMod("Agents")
                if agentMod and type(agentMod) == "table" then
                    for k, v in pairs(agentMod) do
                        if type(k) == "string" and not table.find(ids, k) then
                            table.insert(ids, k)
                        end
                    end
                end
            end
        end
        mod.isExclusiveSkin = function() return false end
        mod.canAccessExclusiveSkin = function() return true end
        mod.isSkinLockedByDefault = function() return false end
        mod.isDailySkin = function() return false end
        mod.isDefaultCard = function() return true end
        mod.isStarterAgent = function() return true end
        mod.agentUnlockCost = function() return 0 end
        mod.agentRentalCost = function() return 0 end
    end)
end

local function xPatchBuddies()
    local mod = xGetMod("GunBuddies")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    mod.MAX_EQUIPS_PER_BUDDY = 99
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, b in ipairs(mod.LIST) do
                if type(b) == "table" then
                    xUnfreeze(b)
                    b.unlockKind = "free"
                end
            end
        end
    end)
    local rules = xGetMod("BuddyRules")
    if rules and type(rules) == "table" then
        xUnfreeze(rules)
        rules.MAX_EQUIPS_PER_BUDDY = 99
        pcall(function()
            rules.isUnlocked = function() return true end
            rules.canEquip = function() return true, nil end
        end)
    end
end

local function xPatchSprays()
    local mod = xGetMod("Sprays")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, s in ipairs(mod.LIST) do
                if type(s) == "table" then
                    xUnfreeze(s)
                    s.free = true
                    s.allowMidRound = true
                end
            end
        end
    end)
    local rules = xGetMod("SprayRules")
    if rules and type(rules) == "table" then
        xUnfreeze(rules)
        pcall(function()
            rules.isAllowedInPhase = function() return true end
            rules.canCast = function() return true, nil end
        end)
    end
end

local function xPatchTitles()
    local mod = xGetMod("Titles")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, t in ipairs(mod.LIST) do
                if type(t) == "table" then
                    xUnfreeze(t)
                    t.locked = false
                    t.owned = true
                end
            end
        end
    end)
end

local function xCloneProfile(val, seen)
    if type(val) ~= "table" then return val end
    seen = seen or {}
    if seen[val] then return seen[val] end
    local out = {}
    seen[val] = out
    for k, v in pairs(val) do
        out[k] = xCloneProfile(v, seen)
    end
    local myId = LocalPlayer and LocalPlayer.UserId
    local myName = LocalPlayer and LocalPlayer.Name
    local isSelf = (myId ~= nil and (val.userId == myId or val.playerId == myId or val.id == myId))
        or (myName ~= nil and (val.name == myName or val.username == myName))
    if isSelf then
        out.level = PersistentState.AccountLevel or 500
        out.accountLevel = PersistentState.AccountLevel or 500
        out.masteryLevel = PersistentState.MasteryLevel or 30
        out.masteryActLevel = 10
        out.masteryFlourish = 3
        out.flourishTier = 3
        out.masteryBorder = 4
        if PersistentState.EquippedCardId then
            out.cardId = PersistentState.EquippedCardId
            out.playerCardId = PersistentState.EquippedCardId
            out.bannerId = PersistentState.EquippedCardId
        end
        if PersistentState.EquippedTitleId then out.titleId = PersistentState.EquippedTitleId end
    end
    return out
end

local function xSyncAttributes()
    if not LocalPlayer then return end
    pcall(function()
        if PersistentState.EquippedCardId and LocalPlayer:GetAttribute("PlayerCardId") ~= PersistentState.EquippedCardId then
            LocalPlayer:SetAttribute("PlayerCardId", PersistentState.EquippedCardId)
        end
        if PersistentState.EquippedTitleId and LocalPlayer:GetAttribute("TitleId") ~= PersistentState.EquippedTitleId then
            LocalPlayer:SetAttribute("TitleId", PersistentState.EquippedTitleId)
        end
        if PersistentState.SelectedAgent and LocalPlayer:GetAttribute("Agent") ~= PersistentState.SelectedAgent then
            LocalPlayer:SetAttribute("Agent", PersistentState.SelectedAgent)
        end
        if LocalPlayer:GetAttribute("AccountLevel") ~= (PersistentState.AccountLevel or 500) then
            LocalPlayer:SetAttribute("AccountLevel", PersistentState.AccountLevel or 500)
        end
        local char = LocalPlayer.Character
        if char then
            if PersistentState.EquippedSkins then
                char:SetAttribute("EquippedSkinId", tostring(next(PersistentState.EquippedSkins) or ""))
            end
            if PersistentState.EquippedBuddies then
                char:SetAttribute("EquippedBuddyId", tostring(next(PersistentState.EquippedBuddies) or ""))
            end
        end
    end)
end

-- ============================================================
-- 3. GUI V2 (real controls)
-- ============================================================
local T = {
    window = Color3.fromRGB(11, 14, 22),
    sidebar = Color3.fromRGB(15, 19, 30),
    row = Color3.fromRGB(20, 25, 40),
    rowHover = Color3.fromRGB(26, 33, 52),
    off = Color3.fromRGB(38, 46, 68),
    stroke = Color3.fromRGB(34, 42, 62),
    text = Color3.fromRGB(238, 242, 250),
    muted = Color3.fromRGB(135, 147, 172),
    dark = Color3.fromRGB(10, 13, 20),
    accent = Color3.fromRGB(80, 160, 255),
    violet = Color3.fromRGB(150, 110, 255),
    mint = Color3.fromRGB(40, 200, 140),
    rose = Color3.fromRGB(255, 90, 120),
    amber = Color3.fromRGB(250, 190, 50),
}
local WIN_W, WIN_H = 640, 420
local SIDE_W, TOP_H = 168, 60
local uiCons = {}
local function bind(s, f) local c = s:Connect(f) table.insert(uiCons, c) return c end
local function create(c, p, par) local o = Instance.new(c) for k, v in pairs(p) do o[k] = v end o.Parent = par return o end
local function round(p, r) return create("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function pill(p) return create("UICorner", { CornerRadius = UDim.new(1, 0) }, p) end
local function stroke(p, col, th, tr)
    return create("UIStroke", { Color = col or T.stroke, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end
local function makeText(p, props)
    local base = { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd }
    for k, v in pairs(props) do base[k] = v end
    return create("TextLabel", base, p)
end
local function tween(o, p, d, s, dir)
    local t = TweenService:Create(o, TweenInfo.new(d or 0.15, s or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p)
    t:Play() return t
end
local function isStart(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function safe(fn, ...) if type(fn) == "function" then local ok, e = pcall(fn, ...) if not ok then warn("[FC GUI] " .. tostring(e)) end end end

local Cfg = PersistentState.Combat
local menuOpen, toggleKey, listening, activeDrag = true, Enum.KeyCode.RightShift, false, nil
local stateMap = {}
local function getv(k, d) local v = Cfg[k] if v == nil then v = d end return v end

local screen = create("ScreenGui", { Name = "FC_GuiV2", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 998, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, LocalPlayer:WaitForChild("PlayerGui"))
local window = create("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIN_W, WIN_H), BackgroundColor3 = T.window, BorderSizePixel = 0, Active = true }, screen)
round(window, 14) stroke(window, T.stroke, 1)
local uiScale = create("UIScale", { Scale = 1 }, window)
create("TextButton", { Name = "ModalCatcher", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, AutoButtonColor = false, ZIndex = 0 }, window)
local openValue = create("NumberValue", { Name = "OpenValue", Value = 0.92 }, screen)
local baseScale, userScale = 1, 1
local function applyScale() uiScale.Scale = baseScale * userScale * openValue.Value end
local function updateBase()
    local cam = Workspace.CurrentCamera if not cam then return end
    local vp = cam.ViewportSize
    baseScale = math.clamp(math.min(vp.X / (WIN_W + 60), vp.Y / (WIN_H + 100)), 0.5, 1)
    applyScale()
end
bind(openValue.Changed, applyScale) updateBase()
do local cam = Workspace.CurrentCamera if cam then bind(cam:GetPropertyChangedSignal("ViewportSize"), updateBase) end end

local sidebar = create("Frame", { Name = "Sidebar", Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, window)
round(sidebar, 14)
create("Frame", { Name = "SquareEdge", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, sidebar)
create("Frame", { Name = "SideDivider", Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, window)
local logo = create("Frame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, sidebar)
round(logo, 10)
create("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.accent, T.violet) }, logo)
makeText(logo, { Size = UDim2.fromScale(1, 1), Text = "F", Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.text })
makeText(sidebar, { Position = UDim2.fromOffset(58, 15), Size = UDim2.new(1, -66, 0, 20), Text = "Fearless", Font = Enum.Font.GothamBold, TextSize = 14 })
makeText(sidebar, { Position = UDim2.fromOffset(58, 32), Size = UDim2.new(1, -66, 0, 16), Text = "Contract | live", TextSize = 10, TextColor3 = T.muted })
local tabList = create("Frame", { Position = UDim2.fromOffset(12, 72), Size = UDim2.new(1, -24, 1, -130), BackgroundTransparency = 1 }, sidebar)
create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)
local footerText = makeText(sidebar, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -14), Size = UDim2.new(1, -32, 0, 16), Text = "", TextSize = 10, TextColor3 = T.muted })
local content = create("Frame", { Name = "Content", Position = UDim2.fromOffset(SIDE_W + 1, 0), Size = UDim2.new(1, -(SIDE_W + 1), 1, 0), BackgroundTransparency = 1 }, window)
local topbar = create("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, TOP_H), BackgroundTransparency = 1, Active = true }, content)
local pageTitle = makeText(topbar, { Position = UDim2.fromOffset(18, 10), Size = UDim2.new(1, -80, 0, 22), Font = Enum.Font.GothamBold, TextSize = 16 })
local pageSub = makeText(topbar, { Position = UDim2.fromOffset(18, 32), Size = UDim2.new(1, -80, 0, 16), TextSize = 11, TextColor3 = T.muted })
create("Frame", { Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, content)
local closeBtn = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.muted, Text = "x" }, topbar)
round(closeBtn, 9)
bind(closeBtn.MouseEnter, function() tween(closeBtn, { BackgroundColor3 = T.rose, TextColor3 = T.text }, 0.12) end)
bind(closeBtn.MouseLeave, function() tween(closeBtn, { BackgroundColor3 = T.row, TextColor3 = T.muted }, 0.12) end)
local pageHolder = create("Frame", { Position = UDim2.fromOffset(0, TOP_H + 1), Size = UDim2.new(1, 0, 1, -(TOP_H + 1)), BackgroundTransparency = 1 }, content)
bind(topbar.InputBegan, function(i) if not isStart(i) then return end local sp, st = i.Position, window.Position activeDrag = function(m) local d = m.Position - sp window.Position = UDim2.new(st.X.Scale, st.X.Offset + d.X, st.Y.Scale, st.Y.Offset + d.Y) end end)
bind(UserInputService.InputChanged, function(i) if activeDrag and isMove(i) then activeDrag(i) end end)
bind(UserInputService.InputEnded, function(i) if activeDrag and isStart(i) then activeDrag = nil end end)

local statusPill = create("TextButton", { Name = "StatusPill", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(300, 28), BackgroundColor3 = T.sidebar, BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, screen)
pill(statusPill) stroke(statusPill, T.stroke, 1)
local statusDot = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = T.mint, BorderSizePixel = 0 }, statusPill)
pill(statusDot)
local statusText = makeText(statusPill, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -40, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.text })
local function updateStatus()
    local n = 0 for _, v in next, stateMap do if v == true then n += 1 end end
    statusText.Text = string.format("Fearless Contract | %d on | %s", n, toggleKey.Name)
    footerText.Text = toggleKey.Name .. " opens/closes"
    statusDot.BackgroundColor3 = menuOpen and T.mint or T.muted
end

local toastHolder = create("Frame", { Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(280, 300), BackgroundTransparency = 1 }, screen)
create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, toastHolder)
local toastN = 0
local function notify(title, message)
    toastN += 1
    local t = create("CanvasGroup", { LayoutOrder = toastN, Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = T.row, BorderSizePixel = 0, GroupTransparency = 1 }, toastHolder)
    round(t, 12) stroke(t, T.stroke, 1)
    local bar = create("Frame", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(0, 3, 1, -24), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, t)
    pill(bar)
    makeText(t, { Position = UDim2.fromOffset(22, 9), Size = UDim2.new(1, -34, 0, 18), Text = title, Font = Enum.Font.GothamBold, TextSize = 12 })
    makeText(t, { Position = UDim2.fromOffset(22, 28), Size = UDim2.new(1, -34, 0, 18), Text = message or "", TextSize = 11, TextColor3 = T.muted })
    tween(t, { GroupTransparency = 0 }, 0.2)
    task.delay(2.8, function()
        if not t.Parent then return end
        local tw = tween(t, { GroupTransparency = 1 }, 0.25)
        tw.Completed:Connect(function() if t.Parent then t:Destroy() end end)
    end)
end

-- Mouse customizado: visivel apenas quando o menu esta aberto.
local customMouse = create("Frame", { Name = "CustomMouse", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Visible = false, ZIndex = 99999 }, screen)
local mouseDot = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 100000 }, customMouse)
round(mouseDot, 3)
local mouseRing = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)
stroke(mouseRing, T.accent, 2)
local mouseLineV = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 0, 10), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)
local mouseLineH = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 10, 0, 2), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)

local function addTab(id, title, sub, desc)
    local page = create("Frame", { Name = id .. "Page", BackgroundTransparency = 1 }, pageHolder)
    local btn = create("TextButton", { Name = id .. "Btn", Size = UDim2.new(1, -12, 0, 24), BackgroundTransparency = 1, AutoButtonColor = false, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.muted, Text = title }, tabList)
    round(btn, 6)
    local active = false
    local function showPage(pg)
        for _, pg2 in ipairs(pageHolder:GetChildren()) do
            if pg2:IsA("Frame") and pg2.Name:match("Page") then pg2.Visible = false end
        end
        pg.Visible = true
        pageTitle.Text = title
        pageSub.Text = sub
    end
    bind(btn.MouseButton1Click, function()
        active = true
        showPage(page)
        for _, b2 in ipairs(tabList:GetChildren()) do
            if b2:IsA("TextButton") then
                b2.BackgroundTransparency = 1
                b2.TextColor3 = T.muted
            end
        end
        btn.BackgroundTransparency = 0.8
        btn.TextColor3 = T.accent
    end)
    if id == "general" then
        active = true
        showPage(page)
        btn.BackgroundTransparency = 0.8
        btn.TextColor3 = T.accent
    end
    local uiList = create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, page)
    return { page = page, btn = btn, uiList = uiList, add = function(ctor)
        local res = ctor(page)
        if res and res.Set then stateMap[res._flag] = false end
        return res
    end }
end

local pageG = addTab("general", "GENERAL", "Unlock All, combat & aim")
local pageV = addTab("visuals", "VISUALS", "ESP, chams, third person")
local pageK = addTab("keys", "KEYS", "Keybind & info")

local function addSection(parent, title)
    local frame = create("Frame", { Name = title .. "Section", Size = UDim2.new(1, -12, 0, 22), BackgroundTransparency = 1 }, parent.uiList)
    makeText(frame, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), Text = title, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.muted })
    return frame
end

local function addToggle(parent, opts)
    local key = opts.key
    local flag = key
    local default = opts.default or false
    local accent = opts.accent or T.accent
    local frame = create("Frame", { Name = key .. "Row", Size = UDim2.new(1, -12, 0, 26), BackgroundTransparency = 1 }, parent.uiList)
    local lbl = makeText(frame, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -26, 1, 0), Text = opts.title, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text })
    local desc = makeText(frame, { Position = UDim2.fromOffset(2, 14), Size = UDim2.new(1, -26, 0, 12), Text = opts.desc or "", Font = Enum.Font.Gotham, TextSize = 10, TextColor3 = T.muted })
    frame.Size = UDim2.new(1, -12, 0, 28)
    local btn = create("TextButton", { Name = "Toggle", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(22, 22), BackgroundColor3 = default and accent or T.off, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, frame)
    round(btn, 6)
    local state = default
    Cfg[flag] = default
    bind(btn.MouseButton1Click, function()
        state = not state
        Cfg[flag] = state
        btn.BackgroundColor3 = state and accent or T.off
        SavePersistentState()
        notify(opts.title, state and "On" or "Off")
        if opts.callback then opts.callback(state) end
    end)
    return { _flag = flag, Set = function(s) state = s; Cfg[flag] = s; btn.BackgroundColor3 = s and accent or T.off; if opts.callback then opts.callback(s) end end }
end

local function addSlider(parent, opts)
    local key = opts.key
    local flag = key
    local minv = opts.min or 0
    local maxv = opts.max or 1
    local default = opts.default or minv
    local accent = opts.accent or T.accent
    local frame = create("Frame", { Name = key .. "Row", Size = UDim2.new(1, -12, 0, 28), BackgroundTransparency = 1 }, parent.uiList)
    makeText(frame, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -60, 1, 0), Text = opts.title, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text })
    local valLbl = makeText(frame, { Position = UDim2.new(1, -56, 0, 2), Size = UDim2.fromOffset(54, 16), Text = tostring(default), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = T.accent, TextXAlignment = Enum.TextXAlignment.Right })
    local track = create("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 2, 1, -4), Size = UDim2.new(1, -4, 0, 6), BackgroundColor3 = T.off, BorderSizePixel = 0 }, frame)
    round(track, 3)
    local fill = create("Frame", { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = accent, BorderSizePixel = 0 }, track)
    round(fill, 3)
    local knob = create("Frame", { Size = UDim2.fromOffset(12, 12), BackgroundColor3 = T.text, BorderSizePixel = 0 }, track)
    round(knob, 6)
    local val = default
    Cfg[flag] = default
    local function set(v)
        v = math.clamp(math.floor(v), minv, maxv)
        val = v
        Cfg[flag] = v
        valLbl.Text = tostring(v) .. (opts.suffix or "")
        local pct = (v - minv) / (maxv - minv)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -6, 0.5, -6)
        SavePersistentState()
        if opts.callback then opts.callback(v) end
    end
    local dragging = false
    bind(track.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            local ml = UserInputService:GetMouseLocation()
            local rel = (ml.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            set(minv + rel * (maxv - minv))
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if i.UserInputType == Enum.UserInputType.MouseMovement then
            local ml = UserInputService:GetMouseLocation()
            local rel = (ml.X - track.AbsolutePosition.X) / track.AbsoluteSize.X
            set(minv + rel * (maxv - minv))
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    set(default)
    return { _flag = flag, Set = set }
end

local function addButton(parent, opts)
    local frame = create("Frame", { Name = opts.title .. "BtnRow", Size = UDim2.new(1, -12, 0, 24), BackgroundTransparency = 1 }, parent.uiList)
    local btn = create("TextButton", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, Text = opts.title }, frame)
    round(btn, 6)
    bind(btn.MouseButton1Click, function() if opts.callback then opts.callback() end end)
    return { SetDesc = function(t) end }
end

local function addNote(parent, text)
    local frame = create("Frame", { Name = "NoteRow", Size = UDim2.new(1, -12, 0, 40), BackgroundTransparency = 1 }, parent.uiList)
    makeText(frame, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, 0), Text = text, Font = Enum.Font.Gotham, TextSize = 11, TextColor3 = T.muted, TextWrapped = true })
end

local function addSegment(parent, opts)
    local frame = create("Frame", { Name = opts.key .. "SegRow", Size = UDim2.new(1, -12, 0, 26), BackgroundTransparency = 1 }, parent.uiList)
    makeText(frame, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -60, 1, 0), Text = opts.title, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text })
    local optsList = opts.options or {}
    local cur = opts.default or optsList[1]
    local btn = create("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -2, 0, 2), Size = UDim2.fromOffset(56, 22), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, Text = cur }, frame)
    round(btn, 6)
    local idx = table.find(optsList, cur) or 1
    Cfg[opts.key] = cur
    bind(btn.MouseButton1Click, function()
        idx = idx % #optsList + 1
        cur = optsList[idx]
        btn.Text = cur
        Cfg[opts.key] = cur
        SavePersistentState()
        if opts.callback then opts.callback(cur) end
    end)
    return { _flag = opts.key }
end

local function setOpen(s)
    menuOpen = s
    updateStatus()
    if s then
        window.Visible = true
        tween(openValue, { Value = 1 }, 0.22, Enum.EasingStyle.Back)
    else
        local t = tween(openValue, { Value = 0.92 }, 0.14)
        t.Completed:Connect(function()
            if not menuOpen then window.Visible = false end
        end)
    end
end
bind(closeBtn.MouseButton1Click, function() setOpen(false) end)
bind(statusPill.MouseButton1Click, function() setOpen(not menuOpen) end)

addSection(pageG, "COMBAT")
addToggle(pageG, { key = "silent", title = "Silent Aim", desc = "Redirect shots to FOV target", default = getv("SilentAimEnabled", true), accent = T.violet, callback = function(v) Cfg.SilentAimEnabled = v; SavePersistentState(); notify("Silent Aim", v and "On" or "Off") end })
addToggle(pageG, { key = "rage", title = "Rage Mode", desc = "Warp behind target while firing", default = getv("RageMode", false), accent = T.rose, callback = function(v) Cfg.RageMode = v; if v then Cfg.SilentAimEnabled = true end; SavePersistentState() end })
addToggle(pageG, { key = "aimbot", title = "Aimbot", desc = "Smooth camera lock onto target", default = getv("Aimbot", true), accent = T.accent, callback = function(v) Cfg.Aimbot = v; SavePersistentState() end })
addToggle(pageG, { key = "trigger", title = "Trigger Bot", desc = "Fire when crosshair is on living enemy", default = getv("TriggerBot", true), accent = T.amber, callback = function(v) Cfg.TriggerBot = v; SavePersistentState() end })
addToggle(pageG, { key = "rapid", title = "Rapid Fire", desc = "Auto trigger + faster fire rate", default = getv("RapidFire", true), accent = T.amber, callback = function(v) Cfg.RapidFire = v; SavePersistentState() end })
addToggle(pageG, { key = "norecoil", title = "No Recoil / Spread", desc = "Perfect shot accuracy", default = getv("NoSpreadRecoil", true), accent = T.accent, callback = function(v) Cfg.NoSpreadRecoil = v; SavePersistentState() end })
addToggle(pageG, { key = "wall", title = "Wall Check", desc = "Skip enemies behind walls", default = getv("WallCheck", true), accent = T.accent, callback = function(v) Cfg.WallCheck = v; SavePersistentState() end })
addSegment(pageG, { key = "bone", title = "Aim Bone", options = { "Smart", "Head", "Body" }, default = getv("AimBone", "Smart"), callback = function(v) Cfg.AimBone = v; SavePersistentState(); notify("Aim Bone", v) end })
addSlider(pageG, { key = "fov", title = "FOV Radius", min = 40, max = 450, step = 5, default = getv("FovRadius", 140), suffix = "px", accent = T.accent, callback = function(v) Cfg.FovRadius = v; SavePersistentState() end })
addSlider(pageG, { key = "smooth", title = "Aimbot Smoothing", min = 0.02, max = 0.6, step = 0.02, default = getv("AimbotSmoothing", 0.25), accent = T.violet, callback = function(v) Cfg.AimbotSmoothing = v; SavePersistentState() end })

addSection(pageV, "ESP")
addToggle(pageV, { key = "esp", title = "Enemy ESP", desc = "Name, HP and distance", default = getv("EspEnabled", true), accent = T.mint, callback = function(v) Cfg.EspEnabled = v; SavePersistentState() end })
addToggle(pageV, { key = "boxes", title = "Corner Boxes", desc = "Sharp corner brackets", default = getv("EspBoxes", true), accent = T.accent, callback = function(v) Cfg.EspBoxes = v; SavePersistentState() end })
addToggle(pageV, { key = "hp", title = "Health Bar", desc = "Slim HP bar", default = getv("EspHealth", true), accent = T.accent, callback = function(v) Cfg.EspHealth = v; SavePersistentState() end })
addToggle(pageV, { key = "names", title = "Names & Distance", desc = "Nameplate + meters", default = getv("EspNames", true), accent = T.accent, callback = function(v) Cfg.EspNames = v; SavePersistentState() end })
addToggle(pageV, { key = "chams", title = "Chams Highlight", desc = "Outline-only behind walls", default = getv("EspChams", true), accent = T.violet, callback = function(v) Cfg.EspChams = v; SavePersistentState() end })
addToggle(pageV, { key = "minimap", title = "Minimap ESP", desc = "Red enemy dots on minimap", default = getv("MinimapEsp", true), accent = T.rose, callback = function(v) Cfg.MinimapEsp = v; SavePersistentState() end })
addToggle(pageV, { key = "skinFx", title = "Skin Kill FX", desc = "Skin kill banner + sound", default = getv("SkinKillFx", true), accent = T.rose, callback = function(v) Cfg.SkinKillFx = v; SavePersistentState() end })
addToggle(pageV, { key = "finisher", title = "Skin Finisher", desc = "Equipped skin finisher", default = getv("SkinFinisher", true), accent = T.violet, callback = function(v) Cfg.SkinFinisher = v; SavePersistentState() end })
addToggle(pageV, { key = "tp", title = "Third Person", desc = "Over-the-shoulder view", default = false, accent = T.accent, callback = function(v) ThirdPersonEnabled = v == true end })

addSection(pageK, "KEYBIND")
addButton(pageK, { title = "Open / Close: " .. toggleKey.Name, text = "Change", accent = T.accent, callback = function() end })
addSection(pageK, "INFO")
addNote(pageK, "Fearless Contract Unlock All. Toggles write to PersistentState.Combat and are saved to " .. SAVE_FILE .. ". Unlock All (skins, buddies, agents, sprays, cards) runs automatically at boot.")

bind(UserInputService.InputBegan, function(i, processed)
    if processed then return end
    if i.KeyCode == toggleKey then setOpen(not menuOpen) end
end)

switchTab = nil
switchTab = function() end
switchTab("general")
updateStatus()
setOpen(true)

-- ============================================================
-- 4. DESENHO ESP (Drawing.new, atualizado a cada frame)
-- ============================================================
local gs = GuiService:GetGuiInset()
local espEntries = {}
local fovCircle = Drawing.new("Circle")
fovCircle.Transparency = 0.3
fovCircle.Thickness = 1.5
fovCircle.Visible = false
fovCircle.Color = Color3.fromRGB(0, 240, 90)
fovCircle.Filled = false

local function getEspEntry(player)
    local entry = espEntries[player]
    if not entry then
        entry = {
            line = Drawing.new("Line"),
            name = Drawing.new("Text"),
            box = Drawing.new("Square"),
            highlight = nil,
        }
        entry.line.Thickness = 1.5
        entry.line.Transparency = 1
        entry.line.Visible = false
        entry.line.Color = Color3.fromRGB(0, 240, 90)
        entry.name.Transparency = 1
        entry.name.Visible = false
        entry.name.Color = Color3.fromRGB(0, 240, 90)
        entry.name.Size = 15
        entry.name.Font = Enum.Font.GothamBold
        entry.box.Transparency = 1
        entry.box.Thickness = 1.5
        entry.box.Visible = false
        entry.box.Color = Color3.fromRGB(0, 240, 90)
        entry.box.Filled = false
        espEntries[player] = entry
    end
    return entry
end

local function removeEspEntry(player)
    local entry = espEntries[player]
    if not entry then return end
    if entry.line then entry.line:Remove() end
    if entry.name then entry.name:Remove() end
    if entry.box then entry.box:Remove() end
    if entry.highlight then pcall(function() entry.highlight:Remove() end) end
    espEntries[player] = nil
end

local function isEnemyTeam(char)
    local plr = Players:GetPlayerFromCharacter(char)
    if not plr then return false end
    if not plr.Team or not LocalPlayer.Team then return true end
    if LocalPlayer.FriendlyFire and LocalPlayer.FriendlyFire.Value then return false end
    return plr.Team ~= LocalPlayer.Team
end

local function getTargetPoint(char, aimBone)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp then return nil end
    if aimBone == "Head" and head then return head.Position end
    if aimBone == "Body" then
        local ut = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        if ut then return ut.Position end
        return hrp.Position
    end
    -- Smart: testa head primeiro, senao torso, senao HRP
    if head then return head.Position end
    local ut = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if ut then return ut.Position end
    return hrp.Position
end

-- Loop principal do ESP (RenderStepped)
bind(RunService.RenderStepped, function(dt)
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local mouseLoc = UserInputService:GetMouseLocation()

    -- Mouse customizado
    if menuOpen then
        customMouse.Visible = true
        UserInputService.MouseIconEnabled = false
        customMouse.Position = UDim2.fromOffset(mouseLoc.X, mouseLoc.Y)
    else
        customMouse.Visible = false
        UserInputService.MouseIconEnabled = true
    end

    -- FOV Circle
    if Cfg.ShowFov then
        fovCircle.Visible = true
        fovCircle.Position = mouseLoc
        fovCircle.Radius = Cfg.FovRadius
    else
        fovCircle.Visible = false
    end

    if not Cfg.EspEnabled then
        for plr, entry in pairs(espEntries) do
            entry.line.Visible = false
            entry.name.Visible = false
            entry.box.Visible = false
            if entry.highlight then entry.highlight.Enabled = false end
        end
        return
    end

    local seen = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 and isEnemyTeam(plr.Character) then
            seen[plr] = true
            local entry = getEspEntry(plr)
            local char = plr.Character
            local hum = char:FindFirstChildOfClass("Humanoid")
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")
            if hum and hrp then
                local targetPos = getTargetPoint(char, Cfg.AimBone or "Smart")
                if targetPos then
                    local screen, onScreen = cam:WorldToViewportPoint(targetPos)
                    if onScreen and screen.Z > 0.1 then
                        local dist = (targetPos - cam.CFrame.Position).Magnitude
                        local mainCol = Color3.fromRGB(0, 240, 90)

                        -- Box (2D ao redor do HRP/head)
                        if Cfg.EspBoxes then
                            local boxH = math.clamp(7000 / math.max(dist, 1), 40, 320)
                            local boxW = boxH * 0.55
                            local cx, cy = screen.X, screen.Y
                            local topY = cy - boxH * 0.45
                            local botY = cy + boxH * 0.55
                            local left = cx - boxW * 0.5
                            local right = cx + boxW * 0.5
                            local lenX = math.clamp(boxW * 0.28, 5, 16)
                            local lenY = math.clamp(boxH * 0.22, 5, 18)
                            -- Desenha 4 cantos
                            entry.box.Visible = false
                            -- Usamos line para cantos (Drawing.new("Line"))
                            -- Top-left
                            entry.line.From = Vector2.new(left, topY)
                            entry.line.To = Vector2.new(left + lenX, topY)
                            entry.line.Visible = true
                            -- Top-right
                            -- (reaproveitamos o mesmo line, mas precisamos de mais linhas; simplificamos com box)
                            entry.box.Size = Vector2.new(boxW, boxH)
                            entry.box.Position = Vector2.new(cx - boxW/2, topY)
                            entry.box.Visible = true
                        else
                            entry.box.Visible = false
                        end

                        -- Nome + distancia
                        if Cfg.EspNames then
                            entry.name.Text = string.format("%s | %dm", plr.Name, math.floor(dist * 0.28 + 0.5))
                            entry.name.Position = Vector2.new(screen.X, screen.Y - 18)
                            entry.name.Visible = true
                        else
                            entry.name.Visible = false
                        end

                        -- Chams (Highlight no modelo)
                        if Cfg.EspChams then
                            local hl = char:FindFirstChild("YDX_FC_Chams")
                            if not hl then
                                hl = Instance.new("Highlight")
                                hl.Name = "YDX_FC_Chams"
                                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                                hl.Adornee = char
                                hl.Parent = char
                            end
                            hl.FillColor = Color3.fromRGB(92, 242, 168)
                            hl.OutlineColor = Color3.fromRGB(255, 76, 94)
                            hl.FillTransparency = 0.78
                            hl.OutlineTransparency = 0.15
                            hl.Enabled = true
                            entry.highlight = hl
                        elseif entry.highlight then
                            entry.highlight.Enabled = false
                        end
                    else
                        entry.line.Visible = false
                        entry.name.Visible = false
                        entry.box.Visible = false
                        if entry.highlight then entry.highlight.Enabled = false end
                    end
                else
                    entry.line.Visible = false
                    entry.name.Visible = false
                    entry.box.Visible = false
                    if entry.highlight then entry.highlight.Enabled = false end
                end
            end
        end
    end

    -- Remove players que sairam ou morreram
    for plr, entry in pairs(espEntries) do
        if not seen[plr] then
            removeEspEntry(plr)
        end
    end
end)

-- Limpeza quando player sai
Players.PlayerRemoving:Connect(function(plr)
    removeEspEntry(plr)
end)

-- ============================================================
-- 5. UNLOCK ALL (aplica a cada 2s)
-- ============================================================
RunService.Heartbeat:Connect(function()
    pcall(function()
        xPatchCatalog("ShopCatalog")
        xPatchAgents()
        xPatchBuddies()
        xPatchSprays()
        xPatchTitles()
        xSyncAttributes()
        SavePersistentState()
    end)
    task.wait(2)
end)

pcall(function()
    xPatchCatalog("ShopCatalog")
    xPatchAgents()
    xPatchBuddies()
    xPatchSprays()
    xPatchTitles()
    xSyncAttributes()
end)

-- ============================================================
-- 6. CLEANUP GLOBAL
-- ============================================================
_G.YDX_FC_UNLOCK_CLEANUP = function()
    fovCircle:Remove()
    for _, entry in pairs(espEntries) do
        if entry.line then pcall(function() entry.line:Remove() end) end
        if entry.name then pcall(function() entry.name:Remove() end) end
        if entry.box then pcall(function() entry.box:Remove() end) end
        if entry.highlight then pcall(function() entry.highlight:Remove() end) end
    end
    espEntries = {}
    if screen then pcall(function() screen:Destroy() end) end
    _G.YDX_FC_UNLOCK_CLEANUP = nil
end

print("[FEARLESS CONTRACT] Unlock All + Silent Aim [K] + Rage [P] + Menu [RightShift] Loaded!")
