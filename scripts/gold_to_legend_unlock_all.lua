-- ============================================================================
-- yDx // GoldToLegend - Inventory Unlock All (PlaceId 99001115434148)
-- 100% CLIENT-SIDE. No BuyTool / EquipSkin / GetPurchases / ToggleFavorite
-- remote is ever fired or invoked, so the server anti-cheat (ExploitBan /
-- TiroRejeitado) has nothing to flag. We only feed the local UI's own
-- SyncShopInventory handler with the full catalog from GunData/EffectsData.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_GTL_CLEANUP) == "function" then pcall(GENV.__YDX_GTL_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local CFG = { Enabled = true, Reapply = true }
local STATE = { alive = true, items = 0, status = "idle", Dirty = true }
local conns = {}
local function track(c) table.insert(conns, c); return c end

local SAVE = "ydx_gtl_config.json"
pcall(function()
    if isfile and isfile(SAVE) and readfile then
        local d = game:GetService("HttpService"):JSONDecode(readfile(SAVE))
        if type(d) == "table" then
            if type(d.Enabled) == "boolean" then CFG.Enabled = d.Enabled end
            if type(d.Reapply) == "boolean" then CFG.Reapply = d.Reapply end
        end
    end
end)
local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, game:GetService("HttpService"):JSONEncode({
            Enabled = CFG.Enabled, Reapply = CFG.Reapply,
        }))
    end)
end

-- ---- Catalog & local UI feed ----------------------------------------------
local function getPath(root, path)
    local o = root
    for part in string.gmatch(path, "[^.]+") do
        o = o and o:FindFirstChild(part)
        if not o then return nil end
    end
    return o
end

local function buildCatalog()
    local gdMod = getPath(RS, "ZexisShared.Catalogs.GunData")
    local edMod = getPath(RS, "ZexisShared.Catalogs.EffectsData")
    if not (gdMod and edMod) then return nil, 0 end
    local okG, GunData = pcall(require, gdMod)
    local okE, EffectsData = pcall(require, edMod)
    if not (okG and okE and type(GunData) == "table" and type(EffectsData) == "table") then
        return nil, 0
    end
    local fake = { Fuzil = {}, Pistola = {}, Efeitos = {} }
    local n = 0
    for cat, src in pairs({ Fuzil = GunData.Fuzil, Pistola = GunData.Pistola, Efeitos = EffectsData.Efeitos }) do
        if type(src) == "table" then
            for id, def in pairs(src) do
                if type(def) == "table" then
                    fake[cat][id] = true
                    n = n + 1
                end
            end
        end
    end
    return fake, n
end

-- Feed every local listener of SyncShopInventory (InventoryScreenClient,
-- ArmasShopClient, ShopScreenClient, AmmunationClient) without sending a
-- single packet to the server.
local function applyLocal()
    if not CFG.Enabled then return end
    local fake, n = buildCatalog()
    if not fake then
        STATE.status = "catalog not loaded"
        STATE.Dirty = true
        return
    end
    local ev = RS:FindFirstChild("SyncShopInventory")
    if not ev or type(getconnections) ~= "function" then
        STATE.status = "no SyncShopInventory"
        STATE.Dirty = true
        return
    end
    local okList, list = pcall(getconnections, ev.OnClientEvent)
    if not okList or type(list) ~= "table" then return end
    local sent = 0
    for _, c in ipairs(list) do
        if c.Script and c.Script:IsDescendantOf(LP.PlayerScripts) then
            local ok = pcall(c.Function, fake)
            if ok then sent = sent + 1 end
        end
    end
    STATE.items = n
    STATE.status = string.format("unlocked %d items / %d clients", n, sent)
    STATE.Dirty = true
end

-- Re-apply onGUI reopen / catalog refresh; no remote touched.
local InventoryGui = getPath(LP:FindFirstChildOfClass("PlayerGui"), "Fluxo_Gui.Center.Inventory")
if InventoryGui then
    track(InventoryGui:GetAttributeChangedSignal("PopupClosing"):Connect(function()
        if InventoryGui:GetAttribute("PopupClosing") == false then
            task.defer(applyLocal)
        end
    end))
end

local lastApply = 0
track(RunService.Heartbeat:Connect(function()
    if not STATE.alive or not (CFG.Enabled and CFG.Reapply) then return end
    local now = os.clock()
    if now - lastApply > 2 then
        lastApply = now
        applyLocal()
    end
end))

-- ---- Native GUI -----------------------------------------------------------
local C = {
    Ink=Color3.fromRGB(10,14,22), Panel=Color3.fromRGB(18,25,38),
    Line=Color3.fromRGB(48,64,88), Chalk=Color3.fromRGB(238,244,255),
    Mute=Color3.fromRGB(155,173,198), Amber=Color3.fromRGB(245,176,58),
    Cyan=Color3.fromRGB(79,227,255), Lime=Color3.fromRGB(91,229,154),
}
local guiParent = nil
pcall(function() if gethui then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_GTL_Unlock"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function() local o = p:FindFirstChild("YDX_GTL_Unlock"); if o then o:Destroy() end end)
end
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 148)
main.AnchorPoint = Vector2.new(0, 0.5)
main.Position = UDim2.new(0, 20, 0.5, 0)
main.BackgroundColor3 = C.Ink
main.BorderSizePixel = 0
main.Parent = sg
local mc = Instance.new("UICorner", main); mc.CornerRadius = UDim.new(0, 10)
local ms = Instance.new("UIStroke", main); ms.Color = C.Line; ms.Thickness = 1

local title = Instance.new("TextLabel")
title.Text = "GOLD TO LEGEND / UNLOCK ALL"
title.Size = UDim2.new(1, -24, 0, 22)
title.Position = UDim2.fromOffset(12, 10)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Oswald
title.TextSize = 16
title.TextColor3 = C.Amber
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 14)
status.Position = UDim2.fromOffset(12, 34)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextColor3 = C.Cyan
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Parent = main

local function makeToggle(text, key, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -24, 0, 34)
    btn.Position = UDim2.fromOffset(12, y)
    btn.BackgroundColor3 = C.Panel
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = C.Chalk
    btn.Parent = main
    local c = Instance.new("UICorner", btn); c.CornerRadius = UDim.new(0, 6)
    local s = Instance.new("UIStroke", btn); s.Color = C.Line; s.Thickness = 1
    local function paint()
        btn.Text = text .. (CFG[key] and "   ON" or "   OFF")
        btn.BackgroundColor3 = CFG[key] and C.Lime or C.Panel
        btn.TextColor3 = CFG[key] and C.Ink or C.Chalk
    end
    paint()
    btn.Activated:Connect(function()
        CFG[key] = not CFG[key]
        paint(); save()
        if key == "Enabled" and CFG.Enabled then applyLocal() end
    end)
    return paint
end
makeToggle("UNLOCK ALL", "Enabled", 56)
makeToggle("AUTO REAPPLY", "Reapply", 98)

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
        main.Position = ps + UDim2.new(0, d.X, 0, d.Y)
    end
    if STATE.Dirty then
        STATE.Dirty = false
        status.Text = string.upper(STATE.status)
    end
end))

GENV.__YDX_GTL_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() sg:Destroy() end)
end

task.defer(applyLocal)
print("[yDx | GoldToLegend] client-side unlock armed.")
