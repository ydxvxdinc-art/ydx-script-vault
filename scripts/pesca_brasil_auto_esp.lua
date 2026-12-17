-- Pesca Brasil - Auto Pesca + ESP Peixes (Nome, Peso, Valor R$)
-- PlaceId: 84771721301438 | GameId: 10775608855

local GENV = (getgenv and getgenv()) or _G
if type(GENV.__PESCA_CLEANUP) == "function" then
    pcall(GENV.__PESCA_CLEANUP)
end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
while not LP do
    task.wait(0.1)
    LP = Players.LocalPlayer
end

local PescaConfig = require(RS:WaitForChild("PescaConfig", 15))
local PescaRemote = RS:WaitForChild("PescaRemote", 15)
local PeixesFolder = workspace:WaitForChild("Peixes", 15)

if not (PescaConfig and PescaRemote) then
    warn("[PescaAuto] PescaConfig ou PescaRemote nao encontrados.")
    return
end

local STATE = {
    alive = true,
    autoFish = true,
    autoCast = false,
    espEnabled = true,
    freioLow = 0.20,
    freioHigh = 0.88,
    espMaxDist = 350,
    espMinVal = 0,
    conns = {},
    espPool = {},
    reeling = false,
    lastLado = 0,
    lastFreio = -1,
    lastFreioAt = 0,
    lastReelCmdAt = 0,
    lastCastAt = 0,
    lastPuxaoAt = 0,
    statusText = "Aguardando vara...",
}

local function findActiveRod()
    local char = LP.Character
    if not char then
        return nil
    end
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Tool") and c:GetAttribute("State") ~= nil then
            return c
        end
    end
    return nil
end

local function sendReel(wantReel)
    local now = os.clock()
    if wantReel and not STATE.reeling then
        if now - STATE.lastReelCmdAt >= 0.06 then
            STATE.reeling = true
            STATE.lastReelCmdAt = now
            PescaRemote:FireServer("ReelStart")
        end
    elseif (not wantReel) and STATE.reeling then
        if now - STATE.lastReelCmdAt >= 0.04 then
            STATE.reeling = false
            STATE.lastReelCmdAt = now
            PescaRemote:FireServer("ReelStop")
        end
    end
end

local function sendLado(dir)
    if STATE.lastLado ~= dir then
        STATE.lastLado = dir
        PescaRemote:FireServer("Lado", dir)
    end
end

local function sendFreio(val)
    local clamped = math.clamp(math.floor(val * 20 + 0.5) / 20, 0.15, 1.0)
    local now = os.clock()
    if math.abs(clamped - STATE.lastFreio) >= 0.04 and (now - STATE.lastFreioAt >= 0.12) then
        STATE.lastFreio = clamped
        STATE.lastFreioAt = now
        PescaRemote:FireServer("Freio", clamped)
    end
end

local function resetRodControls()
    if STATE.reeling then
        STATE.reeling = false
        pcall(PescaRemote.FireServer, PescaRemote, "ReelStop")
    end
    if STATE.lastLado ~= 0 then
        STATE.lastLado = 0
        pcall(PescaRemote.FireServer, PescaRemote, "Lado", 0)
    end
    STATE.lastFreio = -1
end

local function stepAutoFish()
    if not STATE.autoFish then
        if STATE.reeling or STATE.lastLado ~= 0 then
            resetRodControls()
        end
        STATE.statusText = "Auto-Pesca: OFF"
        return
    end

    local rod = findActiveRod()
    if not rod then
        if STATE.reeling or STATE.lastLado ~= 0 then
            resetRodControls()
        end
        STATE.statusText = "Equipe uma vara de pesca"
        return
    end

    local st = rod:GetAttribute("State") or "idle"
    local hooked = rod:GetAttribute("Hooked") == true
    local now = os.clock()

    if st == "idle" then
        if STATE.reeling or STATE.lastLado ~= 0 then
            resetRodControls()
        end
        if STATE.autoCast and (now - STATE.lastCastAt > 1.3) then
            STATE.lastCastAt = now
            local cam = workspace.CurrentCamera
            local look = cam and cam.CFrame.LookVector or Vector3.new(0, 0, -1)
            local tip = rod:FindFirstChild("Tip", true)
            PescaRemote:FireServer("Charge", look)
            task.delay(0.12, function()
                if STATE.alive and STATE.autoFish and STATE.autoCast and rod.Parent == LP.Character then
                    PescaRemote:FireServer("Cast", look, tip and tip.WorldPosition or nil, 0.85)
                end
            end)
            STATE.statusText = "Auto-Cast: lancando..."
        else
            STATE.statusText = "Vara pronta (jogue o fio)"
        end
        return
    end

    if not hooked then
        -- Fio na agua esperando peixe: recolhe ate fisgar
        sendLado(0)
        sendFreio(STATE.freioLow)
        sendReel(true)
        STATE.statusText = "Recolhendo ate fisgar..."
        return
    end

    -- Peixe fisgado! Controla Freio + A/D + Recolher com protecao anti-arrebento
    local stamina = rod:GetAttribute("PeixeStamina")
    if type(stamina) ~= "number" then
        stamina = 1
    end
    local lado = rod:GetAttribute("PeixeLado") or 0
    local tension = rod:GetAttribute("FishTension") or 0
    local risco = rod:GetAttribute("Risco") or 0
    local cabecada = rod:GetAttribute("Cabecada")
    local pulando = rod:GetAttribute("Pulando") == true
    local pirPuxando = rod:GetAttribute("PirPuxando") == true
    local respira = rod:GetAttribute("Respira") == true
    local frouxo = rod:GetAttribute("Frouxo") or 0

    -- 1. Manejo automatico A (-1) / D (+1)
    if lado > 0 then
        sendLado(-1) -- Peixe correndo pra direita -> segure A
    elseif lado < 0 then
        sendLado(1) -- Peixe correndo pra esquerda -> segure D
    else
        sendLado(0)
    end

    -- 2. Controle de Freio (baixo com estamina -> alto sem estamina, aliviando em risco)
    local danger = (risco > 0.03) or (tension > 0.84) or (cabecada == 1) or (cabecada == 2) or pulando or pirPuxando
    if danger then
        sendFreio(math.min(STATE.freioLow, 0.25))
    elseif stamina > 0.08 then
        sendFreio(STATE.freioLow)
    else
        sendFreio(STATE.freioHigh)
    end

    -- 3. Controle de Recolhimento (seguro ou forcado se linha frouxa / respirando)
    if danger then
        sendReel(false)
    elseif respira or frouxo > 0 or tension < 0.78 then
        sendReel(true)
    else
        sendReel(false)
    end

    -- 4. PUXAO automatico: imita soltar/retomar o clique para puxar o peixe.
    -- So quando seguro (sem risco, sem cabecada, sem pulo) e com intervalo.
    if not danger and now - STATE.lastPuxaoAt >= 0.45 then
        local querPuxao = (stamina < 0.35) or respira or (frouxo > 0) or (tension < 0.45)
        if querPuxao and STATE.reeling then
            STATE.lastPuxaoAt = now
            sendReel(false)          -- solta o recolher (como soltar o botao)
            task.delay(0.06, function()
                if STATE.alive and STATE.autoFish then
                    pcall(PescaRemote.FireServer, PescaRemote, "Puxao")
                end
            end)
            task.delay(0.12, function()
                if STATE.alive and STATE.autoFish then
                    sendReel(true)   -- retoma o recolher
                end
            end)
        end
    end

    local sideTag = lado > 0 and "A" or (lado < 0 and "D" or "-")
    STATE.statusText = string.format(
        "Fisgado! Stam:%d%% Tens:%d%% Freio:%d%% [%s]",
        math.floor(stamina * 100 + 0.5),
        math.floor(tension * 100 + 0.5),
        math.floor((STATE.lastFreio > 0 and STATE.lastFreio or STATE.freioLow) * 100 + 0.5),
        sideTag
    )
end

-- === ESP DE PEIXES (ScreenGui IgnoreGuiInset = true para 100% compatibilidade com esticado) ===
local pg = LP:WaitForChild("PlayerGui")
local oldEspGui = pg:FindFirstChild("YDX_PescaEspGui")
if oldEspGui then
    pcall(oldEspGui.Destroy, oldEspGui)
end

local espGui = Instance.new("ScreenGui")
espGui.Name = "YDX_PescaEspGui"
espGui.ResetOnSpawn = false
espGui.IgnoreGuiInset = true
espGui.DisplayOrder = 40
espGui.Parent = pg

local function estimateFishInfo(fish)
    local espId = fish:GetAttribute("Especie") or fish.Name
    local sp = PescaConfig.ESPECIES and PescaConfig.ESPECIES[espId]
    if not sp then
        return nil
    end
    local sc = 1
    if fish:IsA("Model") then
        local okS, val = pcall(fish.GetScale, fish)
        if okS and type(val) == "number" and val > 0 then
            sc = val
        end
    end
    local rawPeso = sp.ref * (sc ^ 3)
    if type(sp.peso) == "table" then
        rawPeso = math.clamp(rawPeso, sp.peso[1] or rawPeso, sp.peso[2] or rawPeso)
    end
    local peso = math.floor(rawPeso * 10 + 0.5) / 10
    if peso < 0.1 then
        peso = 0.1
    end
    local varId = fish:GetAttribute("Variante")
    local valor = PescaConfig.valorPeixe(espId, peso, varId)
    local cls = PescaConfig.classe(espId, peso)
    return {
        nome = sp.nome or espId,
        peso = peso,
        valor = valor,
        classe = cls and cls.nomeM or "",
        cor = (cls and cls.cor) or Color3.fromRGB(220, 235, 255),
    }
end

local function createEspLabel(fish)
    if STATE.espPool[fish] then
        return STATE.espPool[fish]
    end
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundColor3 = Color3.fromRGB(12, 16, 22)
    lbl.BackgroundTransparency = 0.35
    lbl.BorderSizePixel = 0
    lbl.Size = UDim2.fromOffset(180, 20)
    lbl.AnchorPoint = Vector2.new(0.5, 0.5)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = Color3.fromRGB(230, 242, 255)
    lbl.TextStrokeTransparency = 0.2
    lbl.TextStrokeColor3 = Color3.fromRGB(6, 8, 12)
    lbl.Visible = false
    lbl.Parent = espGui
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 5)

    local entry = {
        label = lbl,
        info = estimateFishInfo(fish),
        lastScale = fish:IsA("Model") and fish:GetScale() or 1,
    }
    STATE.espPool[fish] = entry
    return entry
end

local function removeEspLabel(fish)
    local entry = STATE.espPool[fish]
    if entry then
        if entry.label and entry.label.Parent then
            pcall(entry.label.Destroy, entry.label)
        end
        STATE.espPool[fish] = nil
    end
end

if PeixesFolder then
    for _, f in ipairs(PeixesFolder:GetChildren()) do
        createEspLabel(f)
    end
    table.insert(STATE.conns, PeixesFolder.ChildAdded:Connect(function(f)
        if STATE.alive then
            createEspLabel(f)
        end
    end))
    table.insert(STATE.conns, PeixesFolder.ChildRemoved:Connect(function(f)
        removeEspLabel(f)
    end))
end

-- ESP otimizado: so recalcula a cada 1/30s e so escreve na UI quando o valor muda.
local espNextAt = 0
local function stepFishEsp()
    local now = os.clock()
    if now < espNextAt then return end
    espNextAt = now + 1/30
    local cam = workspace.CurrentCamera
    if not (STATE.espEnabled and cam and PeixesFolder) then
        for _, entry in pairs(STATE.espPool) do
            if entry.label.Visible then entry.label.Visible = false end
        end
        return
    end

    local camPos = cam.CFrame.Position
    local maxDistSq = STATE.espMaxDist * STATE.espMaxDist
    local txtCache = {}
    for fish, entry in pairs(STATE.espPool) do
        if not fish.Parent then
            removeEspLabel(fish)
        else
            local info = entry.info
            local dono = fish:GetAttribute("Dono")
            local show = info and (dono == nil or dono == 0) and info.valor >= STATE.espMinVal
            local lbl = entry.label
            if show then
                local okP, piv = pcall(fish.GetPivot, fish)
                local pos = okP and piv and piv.Position
                if pos then
                    local dSq = (pos - camPos).MagnitudeSquared
                    if dSq <= maxDistSq and dSq > 0.01 then
                        local sp, onScreen = cam:WorldToViewportPoint(pos)
                        if onScreen and sp.Z > 0.5 then
                            local txt = string.format("%s | %.1f kg | R$ %d", info.nome, info.peso, info.valor)
                            if entry.lastTxt ~= txt then
                                entry.lastTxt = txt
                                lbl.Text = txt
                                lbl.Size = UDim2.fromOffset(math.max(120, #txt * 6.5 + 12), 18)
                                lbl.TextColor3 = info.cor
                            end
                            lbl.Position = UDim2.fromOffset(sp.X, sp.Y)
                            if not lbl.Visible then lbl.Visible = true end
                        elseif lbl.Visible then
                            lbl.Visible = false
                        end
                    elseif lbl.Visible then
                        lbl.Visible = false
                    end
                elseif lbl.Visible then
                    lbl.Visible = false
                end
            elseif lbl.Visible then
                lbl.Visible = false
            end
        end
    end
end

-- === UI DO PAINEL ===
local oldUi = pg:FindFirstChild("YDX_PescaPanelGui")
if oldUi then
    pcall(oldUi.Destroy, oldUi)
end

local sg = Instance.new("ScreenGui")
sg.Name = "YDX_PescaPanelGui"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 60
sg.Parent = pg

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(264, 246)
frame.Position = UDim2.new(0, 16, 0.5, -123)
frame.BackgroundColor3 = Color3.fromRGB(14, 18, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = sg
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(54, 110, 165)
stroke.Thickness = 1.5
stroke.Parent = frame

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 30)
header.BackgroundColor3 = Color3.fromRGB(22, 30, 44)
header.BorderSizePixel = 0
header.Parent = frame
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.TextColor3 = Color3.fromRGB(235, 244, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "PESCA BRASIL // AUTO + ESP"
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(22, 20)
minBtn.Position = UDim2.new(1, -50, 0, 5)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 68)
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.Text = "-"
minBtn.AutoButtonColor = false
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(22, 20)
closeBtn.Position = UDim2.new(1, -26, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(170, 52, 60)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Text = "X"
closeBtn.AutoButtonColor = false
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -16, 1, -38)
body.Position = UDim2.fromOffset(8, 34)
body.BackgroundTransparency = 1
body.Parent = frame

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, 0, 0, 26)
statusLbl.BackgroundTransparency = 1
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextColor3 = Color3.fromRGB(170, 205, 235)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.TextWrapped = true
statusLbl.Text = STATE.statusText
statusLbl.Parent = body

local function mkBtn(y, bg, txt)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 26)
    b.Position = UDim2.fromOffset(0, y)
    b.BackgroundColor3 = bg
    b.TextColor3 = Color3.fromRGB(245, 248, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    b.Text = txt
    b.AutoButtonColor = false
    b.Parent = body
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    return b
end

local autoBtn = mkBtn(30, Color3.fromRGB(36, 165, 118), "AUTO PESCA: ON")
local castBtn = mkBtn(60, Color3.fromRGB(44, 52, 70), "AUTO CAST: OFF")
local espBtn = mkBtn(90, Color3.fromRGB(36, 165, 118), "ESP PEIXES: ON")
local minValBtn = mkBtn(120, Color3.fromRGB(44, 52, 70), "ESP MIN VALOR: R$ 0+")
local distBtn = mkBtn(150, Color3.fromRGB(44, 52, 70), "ESP DISTANCIA: 350m")

local hintLbl = Instance.new("TextLabel")
hintLbl.Size = UDim2.new(1, 0, 0, 24)
hintLbl.Position = UDim2.fromOffset(0, 182)
hintLbl.BackgroundTransparency = 1
hintLbl.Font = Enum.Font.Gotham
hintLbl.TextSize = 10
hintLbl.TextColor3 = Color3.fromRGB(130, 142, 162)
hintLbl.TextWrapped = true
hintLbl.Text = "RightShift = ocultar | Jogue o fio e deixe puxar"
hintLbl.Parent = body

local VAL_STEPS = { 0, 100, 300, 1000, 5000 }
local DIST_STEPS = { 150, 350, 600, 1200 }

local function refreshUi()
    autoBtn.Text = "AUTO PESCA: " .. (STATE.autoFish and "ON" or "OFF")
    autoBtn.BackgroundColor3 = STATE.autoFish and Color3.fromRGB(36, 165, 118) or Color3.fromRGB(145, 58, 64)
    castBtn.Text = "AUTO CAST: " .. (STATE.autoCast and "ON" or "OFF")
    castBtn.BackgroundColor3 = STATE.autoCast and Color3.fromRGB(52, 120, 195) or Color3.fromRGB(44, 52, 70)
    espBtn.Text = "ESP PEIXES: " .. (STATE.espEnabled and "ON" or "OFF")
    espBtn.BackgroundColor3 = STATE.espEnabled and Color3.fromRGB(36, 165, 118) or Color3.fromRGB(145, 58, 64)
    minValBtn.Text = string.format("ESP MIN VALOR: R$ %d+", STATE.espMinVal)
    distBtn.Text = string.format("ESP DISTANCIA: %dm", STATE.espMaxDist)
end
refreshUi()

autoBtn.Activated:Connect(function()
    STATE.autoFish = not STATE.autoFish
    if not STATE.autoFish then
        resetRodControls()
    end
    refreshUi()
end)

castBtn.Activated:Connect(function()
    STATE.autoCast = not STATE.autoCast
    refreshUi()
end)

espBtn.Activated:Connect(function()
    STATE.espEnabled = not STATE.espEnabled
    refreshUi()
end)

minValBtn.Activated:Connect(function()
    local nxt = VAL_STEPS[1]
    for i, v in ipairs(VAL_STEPS) do
        if v == STATE.espMinVal then
            nxt = VAL_STEPS[(i % #VAL_STEPS) + 1]
            break
        end
    end
    STATE.espMinVal = nxt
    refreshUi()
end)

distBtn.Activated:Connect(function()
    local nxt = DIST_STEPS[1]
    for i, v in ipairs(DIST_STEPS) do
        if v == STATE.espMaxDist then
            nxt = DIST_STEPS[(i % #DIST_STEPS) + 1]
            break
        end
    end
    STATE.espMaxDist = nxt
    refreshUi()
end)

local minimized = false
minBtn.Activated:Connect(function()
    minimized = not minimized
    body.Visible = not minimized
    frame.Size = minimized and UDim2.fromOffset(264, 30) or UDim2.fromOffset(264, 246)
    minBtn.Text = minimized and "+" or "-"
end)

local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = inp.Position
        startPos = frame.Position
    end
end)
table.insert(STATE.conns, UserInputService.InputChanged:Connect(function(inp)
    if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local d = inp.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end))
table.insert(STATE.conns, UserInputService.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

table.insert(STATE.conns, UserInputService.InputBegan:Connect(function(inp, gp)
    if not gp and inp.KeyCode == Enum.KeyCode.RightShift then
        sg.Enabled = not sg.Enabled
    end
end))

table.insert(STATE.conns, RunService.Heartbeat:Connect(function()
    if not STATE.alive then
        return
    end
    pcall(stepAutoFish)
    statusLbl.Text = STATE.statusText
end))

table.insert(STATE.conns, RunService.Heartbeat:Connect(function()
    if not STATE.alive then
        return
    end
    pcall(stepFishEsp)
end))

GENV.__PESCA_CLEANUP = function()
    if not STATE.alive then
        return
    end
    STATE.alive = false
    resetRodControls()
    for _, c in ipairs(STATE.conns) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(STATE.conns)
    for f in pairs(STATE.espPool) do
        removeEspLabel(f)
    end
    if espGui and espGui.Parent then
        pcall(espGui.Destroy, espGui)
    end
    if sg and sg.Parent then
        pcall(sg.Destroy, sg)
    end
end

closeBtn.Activated:Connect(function()
    if type(GENV.__PESCA_CLEANUP) == "function" then
        GENV.__PESCA_CLEANUP()
    end
end)

print("[PescaAuto] Ativado! Auto-Pesca + ESP de Peixes prontos.")
