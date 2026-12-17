-- ============================================================
-- ANIMAL ESP - ESP de animais com filtro de valor e raridade
-- Place: 121027922204766
-- Usa AnimalConfig.Species + EconomyConfig.IncomeFor
-- ============================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__ANIMAL_ESP_CLEANUP) == "function" then
    pcall(GENV.__ANIMAL_ESP_CLEANUP)
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1) LP = Players.LocalPlayer end

local okAC, AC = pcall(function() return require(RS.Shared.Modules.Game.AnimalConfig) end)
local okEC, EC = pcall(function() return require(RS.Shared.Modules.Game.EconomyConfig) end)
local AnimalsFolder = workspace:FindFirstChild("Animals")

if not okAC or not okEC or type(AC) ~= "table" or type(EC) ~= "table" then
    warn("[AnimalESP] AnimalConfig/EconomyConfig nao encontrados")
    return
end

local RARITY_ORDER = {
    "Common", "Uncommon", "Rare", "Epic", "Legendary",
    "Mythic", "Divine", "Ancient", "Ethereal", "Secret", "Cosmic",
}
local RARITY_COLOR = {
    Common    = Color3.fromRGB(200, 205, 215),
    Uncommon  = Color3.fromRGB(110, 230, 130),
    Rare      = Color3.fromRGB(90, 170, 255),
    Epic      = Color3.fromRGB(190, 120, 255),
    Legendary = Color3.fromRGB(255, 195, 70),
    Mythic    = Color3.fromRGB(255, 120, 200),
    Divine    = Color3.fromRGB(255, 240, 150),
    Ancient   = Color3.fromRGB(255, 145, 90),
    Ethereal  = Color3.fromRGB(150, 255, 240),
    Secret    = Color3.fromRGB(255, 90, 90),
    Cosmic    = Color3.fromRGB(255, 255, 255),
}

local STATE = {
    alive = true,
    enabled = true,
    minValue = 0,
    maxDist = 600,
    rarityFilter = {},   -- empty = all
    showOffscreen = true,
    conns = {},
    pool = {},
    espNextAt = 0,
}

-- ---------- value lookup ----------
local valueCache = {}
local function speciesValue(speciesId)
    if not speciesId then return 0 end
    if valueCache[speciesId] ~= nil then return valueCache[speciesId] end
    local v = 0
    pcall(function()
        local ok, res = pcall(function() return EC.IncomeFor(speciesId, 1) end)
        if ok and type(res) == "number" then
            v = res
        elseif ok and type(res) == "table" then
            v = tonumber(res.Income or res.Value or res.Cash or res[1]) or 0
        end
    end)
    if v <= 0 and type(AC.Species) == "table" then
        local def = AC.Species[speciesId]
        if type(def) == "table" then
            v = tonumber(def.Income or def.Value or def.Cash or 0) or 0
        end
    end
    valueCache[speciesId] = v
    return v
end

local function animalInfo(animal)
    local speciesId = animal:GetAttribute("SpeciesId") or animal:GetAttribute("Species") or animal.Name
    local name = animal:GetAttribute("Species") or tostring(speciesId)
    local rarity = animal:GetAttribute("Rarity") or "Unknown"
    local odds = animal:GetAttribute("Odds") or 0
    local zone = animal:GetAttribute("Zone") or 0
    local def = type(AC.Species) == "table" and AC.Species[speciesId] or nil
    if type(def) == "table" then
        name = def.Name or name
        rarity = def.Rarity or rarity
        odds = def.Odds or odds
    end
    return {
        id = speciesId,
        name = tostring(name),
        rarity = tostring(rarity),
        odds = tonumber(odds) or 0,
        zone = tonumber(zone) or 0,
        value = speciesValue(speciesId),
        color = RARITY_COLOR[rarity] or Color3.fromRGB(220, 230, 245),
    }
end

-- ---------- UI ----------
local pg = LP:WaitForChild("PlayerGui")
local espGui = Instance.new("ScreenGui")
espGui.Name = "YDX_AnimalEsp"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.DisplayOrder = 50
espGui.Parent = pg

local hud = Instance.new("ScreenGui")
hud.Name = "YDX_AnimalEspPanel"
hud.ResetOnSpawn = false
hud.IgnoreGuiInset = true
hud.DisplayOrder = 60
hud.Parent = pg

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(268, 320)
frame.Position = UDim2.new(0, 16, 0.5, -160)
frame.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = hud
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(210, 170, 90)
stroke.Thickness = 1.5

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 30)
header.BackgroundColor3 = Color3.fromRGB(24, 28, 40)
header.BorderSizePixel = 0
header.Parent = frame
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextColor3 = Color3.fromRGB(240, 230, 200)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "ANIMAL ESP"
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(22, 20)
minBtn.Position = UDim2.new(1, -50, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 68)
minBtn.TextColor3 = Color3.new(1,1,1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.Text = "-"
minBtn.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(22, 20)
closeBtn.Position = UDim2.new(1, -26, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(170, 52, 60)
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Text = "X"
closeBtn.Parent = header

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -16, 1, -38)
body.Position = UDim2.fromOffset(8, 34)
body.BackgroundTransparency = 1
body.Parent = frame

local function mkBtn(y, text, bg)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 24)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = bg or Color3.fromRGB(40, 50, 68)
    b.TextColor3 = Color3.fromRGB(245, 248, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = text
    b.Parent = body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local toggleBtn = mkBtn(0, "ESP: ON", Color3.fromRGB(36, 165, 118))
local valBtn = mkBtn(28, "MIN VALUE: R$ 0+")
local distBtn = mkBtn(56, "DISTANCE: 600m")
local rarBtn = mkBtn(84, "RARITY: ALL")
local offBtn = mkBtn(112, "OFFSCREEN: ON", Color3.fromRGB(36, 165, 118))

local rarLabel = Instance.new("TextLabel")
rarLabel.Size = UDim2.new(1, 0, 0, 100)
rarLabel.Position = UDim2.fromOffset(0, 142)
rarLabel.BackgroundTransparency = 1
rarLabel.Font = Enum.Font.Gotham
rarLabel.TextSize = 10
rarLabel.TextColor3 = Color3.fromRGB(170, 185, 205)
rarLabel.TextWrapped = true
rarLabel.TextXAlignment = Enum.TextXAlignment.Left
rarLabel.Parent = body

local countLabel = Instance.new("TextLabel")
countLabel.Size = UDim2.new(1, 0, 0, 20)
countLabel.Position = UDim2.fromOffset(0, 246)
countLabel.BackgroundTransparency = 1
countLabel.Font = Enum.Font.Gotham
countLabel.TextSize = 10
countLabel.TextColor3 = Color3.fromRGB(140, 155, 175)
countLabel.Parent = body

local VALUE_STEPS = { 0, 100, 500, 1000, 5000, 10000, 50000, 100000 }
local DIST_STEPS = { 150, 350, 600, 1200, 3000 }

local function cycle(tbl, cur)
    for i, v in ipairs(tbl) do
        if v == cur then return tbl[(i % #tbl) + 1] end
    end
    return tbl[1]
end

local function refreshUI()
    toggleBtn.Text = "ESP: " .. (STATE.enabled and "ON" or "OFF")
    toggleBtn.BackgroundColor3 = STATE.enabled and Color3.fromRGB(36,165,118) or Color3.fromRGB(145,58,64)
    valBtn.Text = string.format("MIN VALUE: R$ %d+", STATE.minValue)
    distBtn.Text = string.format("DISTANCE: %dm", STATE.maxDist)
    offBtn.Text = "OFFSCREEN: " .. (STATE.showOffscreen and "ON" or "OFF")
    offBtn.BackgroundColor3 = STATE.showOffscreen and Color3.fromRGB(36,165,118) or Color3.fromRGB(145,58,64)
    local selected = {}
    for r, on in pairs(STATE.rarityFilter) do if on then table.insert(selected, r) end end
    if #selected == 0 then
        rarBtn.Text = "RARITY: ALL"
        rarLabel.Text = "Click to cycle rarity filter.\nCommon | Uncommon | Rare | Epic | Legendary\nMythic | Divine | Ancient | Ethereal | Secret | Cosmic\n(current: ALL)"
    else
        rarBtn.Text = "RARITY: " .. table.concat(selected, ",")
        rarLabel.Text = "Filtered: " .. table.concat(selected, ", ") .. "\nClick the button again to add/remove rarities."
    end
end
refreshUI()

toggleBtn.MouseButton1Click:Connect(function()
    STATE.enabled = not STATE.enabled
    if not STATE.enabled then
        for _, e in pairs(STATE.pool) do
            if e.label and e.label.Parent then e.label:Destroy() end
            if e.dot and e.dot.Parent then e.dot:Destroy() end
        end
        STATE.pool = {}
    end
    refreshUI()
end)
valBtn.MouseButton1Click:Connect(function() STATE.minValue = cycle(VALUE_STEPS, STATE.minValue) refreshUI() end)
distBtn.MouseButton1Click:Connect(function() STATE.maxDist = cycle(DIST_STEPS, STATE.maxDist) refreshUI() end)
offBtn.MouseButton1Click:Connect(function() STATE.showOffscreen = not STATE.showOffscreen refreshUI() end)
rarBtn.MouseButton1Click:Connect(function()
    -- cycle through rarities: each click adds the next one; after all, resets to ALL
    local nextIdx = 1
    for i, r in ipairs(RARITY_ORDER) do
        if STATE.rarityFilter[r] then nextIdx = i + 1 end
    end
    if nextIdx > #RARITY_ORDER then
        STATE.rarityFilter = {}
    else
        STATE.rarityFilter[RARITY_ORDER[nextIdx]] = true
    end
    refreshUI()
end)
minBtn.MouseButton1Click:Connect(function()
    local mini = body.Visible
    body.Visible = not mini
    frame.Size = mini and UDim2.fromOffset(268, 30) or UDim2.fromOffset(268, 320)
    minBtn.Text = mini and "+" or "-"
end)
closeBtn.MouseButton1Click:Connect(function()
    if type(GENV.__ANIMAL_ESP_CLEANUP) == "function" then GENV.__ANIMAL_ESP_CLEANUP() end
end)

local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = inp.Position; startPos = frame.Position
    end
end)
table.insert(STATE.conns, UIS.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end))
table.insert(STATE.conns, UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = false end
end))
table.insert(STATE.conns, UIS.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.RightShift then hud.Enabled = not hud.Enabled end
end))

-- ---------- ESP rendering (throttled 30Hz) ----------
local function getEntry(animal)
    local e = STATE.pool[animal]
    if e and e.label and e.label.Parent then return e end
    if e then
        if e.label and e.label.Parent then e.label:Destroy() end
        if e.dot and e.dot.Parent then e.dot:Destroy() end
    end
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
    lbl.BackgroundTransparency = 0.35
    lbl.BorderSizePixel = 0
    lbl.Size = UDim2.fromOffset(200, 18)
    lbl.AnchorPoint = Vector2.new(0.5, 0.5)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextStrokeTransparency = 0.2
    lbl.TextStrokeColor3 = Color3.fromRGB(6, 8, 12)
    lbl.Visible = false
    lbl.Parent = espGui
    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(10, 10)
    dot.AnchorPoint = Vector2.new(0.5, 0.5)
    dot.BorderSizePixel = 0
    dot.Parent = espGui
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    local info = animalInfo(animal)
    local width = math.max(150, #info.name * 5 + 70)
    e = { label = lbl, dot = dot, info = info, width = width }
    STATE.pool[animal] = e
    return e
end

local function passesFilter(info)
    if info.value < STATE.minValue then return false end
    local next = next(STATE.rarityFilter)
    if next ~= nil and not STATE.rarityFilter[info.rarity] then return false end
    return true
end

table.insert(STATE.conns, RunService.Heartbeat:Connect(function()
    if not STATE.alive then return end
    local now = os.clock()
    if now < STATE.espNextAt then return end
    STATE.espNextAt = now + 1/20 -- 20Hz: suave e leve

    if not STATE.enabled or not AnimalsFolder then
        for _, e in pairs(STATE.pool) do
            if e.label.Visible then e.label.Visible = false end
            if e.dot.Visible then e.dot.Visible = false end
        end
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then return end
    local camCF = cam.CFrame
    local camPos = camCF.Position
    local look = camCF.LookVector
    local right = camCF.RightVector
    local up = camCF.UpVector
    local vpX = cam.ViewportSize.X * 0.5
    local vpY = cam.ViewportSize.Y * 0.5
    local edgeX = cam.ViewportSize.X * 0.45
    local edgeY = cam.ViewportSize.Y * 0.45
    local screenX = cam.ViewportSize.X
    local screenY = cam.ViewportSize.Y
    local maxDist = STATE.maxDist
    local visibleCount = 0
    local cacheCount = 0

    for animal, e in pairs(STATE.pool) do
        local parent = animal.Parent
        if not parent then
            if e.label and e.label.Parent then e.label:Destroy() end
            if e.dot and e.dot.Parent then e.dot:Destroy() end
            STATE.pool[animal] = nil
        else
            cacheCount = cacheCount + 1
            local pos = e.pos
            -- GetPivot is cheap for a Model; no pcall per frame
            local ok, piv = pcall(animal.GetPivot, animal)
            if ok and piv then
                pos = piv.Position
                e.pos = pos
            end
            local show = pos and passesFilter(e.info)
            if show then
                local dx = pos.X - camPos.X
                local dy = pos.Y - camPos.Y
                local dz = pos.Z - camPos.Z
                local dist = math.sqrt(dx*dx + dy*dy + dz*dz)
                if dist <= maxDist then
                    -- reuse cached text; only format when distance bucket changes
                    local bucket = math.floor(dist / 5)
                    if e.bucket ~= bucket or e.txt == nil then
                        e.bucket = bucket
                        local valStr = e.valStr or (e.info.value >= 1000 and string.format("%.1fk", e.info.value / 1000) or tostring(e.info.value))
                        e.valStr = valStr
                        e.txt = string.format("%s [%s] R$%s | %dm", e.info.name, e.info.rarity, valStr, bucket * 5)
                        e.label.Text = e.txt
                        e.label.TextColor3 = e.info.color
                        e.label.Size = UDim2.fromOffset(e.width or 170, 18)
                    end
                    local sp, onScreen = cam:WorldToViewportPoint(pos)
                    if onScreen and sp.Z > 0.5 then
                        e.label.Position = UDim2.fromOffset(sp.X, sp.Y - 14)
                        if not e.label.Visible then e.label.Visible = true end
                        if e.dot.Visible then e.dot.Visible = false end
                        visibleCount = visibleCount + 1
                    elseif STATE.showOffscreen then
                        local x = dx * right.X + dy * right.Y + dz * right.Z
                        local y = -(dx * up.X + dy * up.Y + dz * up.Z)
                        local z = dx * look.X + dy * look.Y + dz * look.Z
                        if z < 0.1 then x = -x; y = -y; z = -z end
                        local sc = math.min(edgeX / math.max(math.abs(x), 0.001), edgeY / math.max(math.abs(y), 0.001))
                        local sx = math.clamp(vpX + x * (sc / math.max(z, 0.001)), 12, screenX - 12)
                        local sy = math.clamp(vpY + y * (sc / math.max(z, 0.001)), 12, screenY - 12)
                        e.dot.Position = UDim2.fromOffset(sx, sy)
                        if e.dot.BackgroundColor3 ~= e.info.color then e.dot.BackgroundColor3 = e.info.color end
                        if not e.dot.Visible then e.dot.Visible = true end
                        if e.label.Visible then e.label.Visible = false end
                    else
                        if e.label.Visible then e.label.Visible = false end
                        if e.dot.Visible then e.dot.Visible = false end
                    end
                else
                    if e.label.Visible then e.label.Visible = false end
                    if e.dot.Visible then e.dot.Visible = false end
                end
            else
                if e.label.Visible then e.label.Visible = false end
                if e.dot.Visible then e.dot.Visible = false end
            end
        end
    end

    -- add new animals only when the folder changes (cheap count check)
    local kids = AnimalsFolder:GetChildren()
    if #kids ~= cacheCount then
        for _, animal in ipairs(kids) do
            if not STATE.pool[animal] then getEntry(animal) end
        end
    end
    if countLabel.Text ~= ("Visible: " .. visibleCount .. " | Cached: " .. cacheCount) then
        countLabel.Text = "Visible: " .. visibleCount .. " | Cached: " .. cacheCount
    end
end))

GENV.__ANIMAL_ESP_CLEANUP = function()
    if not STATE.alive then return end
    STATE.alive = false
    STATE.enabled = false
    for _, c in ipairs(STATE.conns) do pcall(function() c:Disconnect() end) end
    table.clear(STATE.conns)
    for _, e in pairs(STATE.pool) do
        if e.label and e.label.Parent then pcall(function() e.label:Destroy() end) end
        if e.dot and e.dot.Parent then pcall(function() e.dot:Destroy() end) end
    end
    table.clear(STATE.pool)
    if espGui and espGui.Parent then pcall(function() espGui:Destroy() end) end
    if hud and hud.Parent then pcall(function() hud:Destroy() end) end
    GENV.__ANIMAL_ESP_CLEANUP = nil
end

print("[AnimalESP] Loaded! " .. (function() local n=0 for _ in pairs(STATE.pool) do n=n+1 end return n end)() .. " animals")
