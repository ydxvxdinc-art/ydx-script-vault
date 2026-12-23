-- ============================================================================
-- yDx // Fluxo PVP - Inventory Unlock All (Universe 8856451375)
-- No periodic card rebuild (zero FPS cost after the single initial feed).
-- Equip works: EquipSkinResponse(false, cat, id, "not_owned") is converted into
-- a real local equip by setting PistolSkin / RifleSkin / EffectsKill, whose
-- Changed signals are already wired to InventoryScreenClient + AmmunationClient.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_FLUXO_CLEANUP) == "function" then pcall(GENV.__YDX_FLUXO_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local CFG = { Enabled = true, AutoEquipFix = true }
local STATE = { alive = true, items = 0, equips = 0, status = "idle", Dirty = true }
local conns = {}
local function track(c) table.insert(conns, c); return c end

local SAVE = "ydx_fluxo_config.json"
pcall(function()
    if isfile and isfile(SAVE) and readfile then
        local d = game:GetService("HttpService"):JSONDecode(readfile(SAVE))
        if type(d) == "table" then
            if type(d.Enabled) == "boolean" then CFG.Enabled = d.Enabled end
            if type(d.AutoEquipFix) == "boolean" then CFG.AutoEquipFix = d.AutoEquipFix end
        end
    end
end)
local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, game:GetService("HttpService"):JSONEncode({
            Enabled = CFG.Enabled, AutoEquipFix = CFG.AutoEquipFix,
        }))
    end)
end

local function getPath(root, path)
    local o = root
    for part in string.gmatch(path, "[^.]+") do
        o = o and o:FindFirstChild(part)
        if not o then return nil end
    end
    return o
end

local VALUE_OF = {
    Pistola = "PistolSkin",
    Fuzil   = "RifleSkin",
    Efeitos = "EffectsKill",
}
local MODEL_FOLDER = {
    Pistola = "Glock",
    Fuzil   = "Fuzil",
}

-- Build and equip a local Tool whose visual parts come from ZexisShared.GunModels.
-- The server only sends the real Tool on an owned EquipSkin; on a local equip we
-- replicate that same Tool client-side so the held weapon changes immediately.
local function applyWeaponVisual(cat, id)
    if cat == "Efeitos" then return end
    local folderName = MODEL_FOLDER[cat]
    local models = getPath(RS, "ZexisShared.GunModels." .. folderName)
    local gdMod = getPath(RS, "ZexisShared.Catalogs.GunData")
    if not (models and gdMod) then return end
    local okG, GunData = pcall(require, gdMod)
    if not okG then return end
    local def = type(GunData[cat]) == "table" and GunData[cat][id]
    local model = models:FindFirstChild((def and def.ToolName) or id)
    if not model then return end

    local ch = LP.Character
    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
    if not (ch and hum) then return end

    local old = ch:FindFirstChildOfClass("Tool")
    if old then pcall(function() hum:UnequipTools() end); pcall(function() old:Destroy() end) end

    local tool = Instance.new("Tool")
    tool.Name = (def and def.ToolName) or id
    tool.TextureId = model:IsA("Tool") and model.TextureId or ""
    tool.RequiresHandle = false
    tool.CanBeDropped = false
    for _, child in ipairs(model:GetChildren()) do
        local okCopy, clone = pcall(function() return child:Clone() end)
        if okCopy and clone then
            if clone:IsA("BasePart") then clone.Anchored = false end
            clone.Parent = tool
        end
    end
    tool.Parent = LP:FindFirstChildOfClass("Backpack") or ch
    pcall(function() hum:EquipTool(tool) end)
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
    for cat, src in pairs({
        Fuzil = GunData.Fuzil, Pistola = GunData.Pistola, Efeitos = EffectsData.Efeitos,
    }) do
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

-- ---- One-shot local inventory feed (no timer, no rebuild loop) -------------
local function applyOnce()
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
    if not okList then return end
    local sent = 0
    for _, c in ipairs(list) do
        -- Only InventoryScreenClient renders the inventory cards; feeding all
        -- four listeners rebuilt every 3D shop viewport and tanked FPS.
        if c.Script and c.Script.Name == "InventoryScreenClient" then
            if pcall(c.Function, fake) then sent = sent + 1 end
        end
    end
    STATE.items = n
    STATE.status = string.format("unlocked %d items", n)
    STATE.Dirty = true
end

-- Re-apply only when the inventory actually opens (not on a timer).
local InventoryGui = getPath(LP:FindFirstChildOfClass("PlayerGui"), "Fluxo_Gui.Center.Inventory")
if InventoryGui then
    track(InventoryGui:GetAttributeChangedSignal("PopupClosing"):Connect(function()
        if InventoryGui:GetAttribute("PopupClosing") == false then
            task.defer(applyOnce)
        end
    end))
end

-- ---- Equip fix: convert server "not_owned" into a real local equip --------
local originalHandlers = {}
local function installEquipFix()
    if type(getconnections) ~= "function" then return end
    local resp = RS:FindFirstChild("EquipSkinResponse")
    if not resp then return end
    local okList, list = pcall(getconnections, resp.OnClientEvent)
    if not okList or type(list) ~= "table" then return end

    for _, c in ipairs(list) do
        if c.Script and c.Script:IsDescendantOf(LP.PlayerScripts) then
            local fn = c.Function
            c:Disconnect()
            table.insert(originalHandlers, { script = c.Script, fn = fn })
            track(resp.OnClientEvent:Connect(function(ok, cat, id, extra, ...)
                if CFG.Enabled and CFG.AutoEquipFix and ok == false
                    and type(extra) == "string" and extra == "not_owned"
                    and VALUE_OF[cat] then
                    local val = LP:FindFirstChild(VALUE_OF[cat])
                    if val then
                        val.Value = id
                        pcall(applyWeaponVisual, cat, id)
                        STATE.equips = STATE.equips + 1
                        STATE.status = string.format("equipped %s / %s", cat, id)
                        STATE.Dirty = true
                    end
                    -- Notify the game's own UI handlers as a successful equip
                    pcall(fn, true, cat, id, extra, ...)
                    return
                end
                pcall(fn, ok, cat, id, extra, ...)
            end))
        end
    end
end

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
sg.Name = "YDX_Fluxo_Unlock"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function() local o = p:FindFirstChild("YDX_Fluxo_Unlock"); if o then o:Destroy() end end)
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
        if key == "Enabled" and CFG.Enabled then applyOnce() end
    end)
end
makeToggle("UNLOCK ALL", "Enabled", 56)
makeToggle("EQUIP FIX", "AutoEquipFix", 98)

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

GENV.__YDX_FLUXO_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() sg:Destroy() end)
end

installEquipFix()
task.defer(applyOnce)
print("[yDx | Fluxo PVP] unlock + equip fix armed (no timer).")
