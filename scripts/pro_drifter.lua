-- ============================================================
-- PRO DRIFTER - drifting automatico para jogos de drift (Roblox)
-- Detecta o carro, os gates do mapa e executa drifts estaveis.
-- Place atual: 72708474319092 (Prime Hub / Turbo Soccer)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = workspace
local LP = Players.LocalPlayer

local CFG = {
    -- Alvo de angulo de derrapagem (graus). 25-45 costuma pontuar bem.
    targetAngle = 32,
    angleTolerance = 6,
    -- Velocidade minima para iniciar drift
    minSpeed = 18,
    -- Velocidade maxima (segura o tiro)
    maxSpeed = 70,
    -- Forca do steer
    steerGain = 0.85,
    -- Tempo de transicao
    smooth = 0.18,
    -- Seguir gates automaticamente
    followGates = true,
    -- Auto handbrake no inicio do drift
    autoHandbrake = true,
}

local State = {
    car = nil,
    chassis = nil,
    seat = nil,
    enabled = false,
    gate = nil,
    gateIndex = 0,
    driftDir = 0,
    handbrakeUntil = 0,
    lastGateTime = 0,
}

local function msg(t) print("[ProDrifter] " .. tostring(t)) end

-- Acha o carro que o jogador esta dirigindo
local function findCar()
    local ch = LP.Character
    if not ch then return nil, nil, nil end
    for _, o in ipairs(ch:GetDescendants()) do
        if o:IsA("Seat") or o:IsA("VehicleSeat") then
            if o.Occupant then
                local hum = o.Occupant
                if hum.Parent and hum.Parent:IsA("Model") then
                    local car = hum.Parent
                    local chassis = car:FindFirstChild("Chassis", true)
                    if chassis and chassis:IsA("BasePart") then
                        return car, chassis, o
                    end
                end
            end
        end
    end
    -- fallback: carro com atributo Owner == UserId
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and o:GetAttribute("Owner") == LP.UserId then
            local chassis = o:FindFirstChild("Chassis", true)
            if chassis and chassis:IsA("BasePart") then
                return o, chassis, o:FindFirstChild("DriverSeat", true)
            end
        end
    end
    return nil, nil, nil
end

-- Coleta gates do mapa atual (somente os visiveis no workspace)
local function collectGates()
    local gates = {}
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and (string.find(string.lower(o.Name), "gate") ~= nil) then
            local p = o:FindFirstChild("HumanoidRootPart") or o:FindFirstChild("PrimaryPart") or o:FindFirstChildWhichIsA("BasePart")
            if p and p:IsA("BasePart") then
                table.insert(gates, p)
            end
        elseif o:IsA("BasePart") and string.find(string.lower(o.Name), "gate") then
            table.insert(gates, o)
        end
    end
    table.sort(gates, function(a, b)
        return (a.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude <
               (b.Position - Workspace.CurrentCamera.CFrame.Position).Magnitude
    end)
    return gates
end

local function setCar(car, attr, val)
    if car then pcall(function() car:SetAttribute(attr, val) end) end
end

local function angleBetweenLookAndVel(chassis)
    local v = chassis.AssemblyLinearVelocity
    if v.Magnitude < 0.5 then return 0 end
    local look = chassis.CFrame.LookVector
    local dot = math.clamp(look:Dot(v.Unit), -1, 1)
    return math.deg(math.acos(dot))
end

-- Direcao do gate alvo (esquerda/direita) em relacao ao carro
local function gateSteer(chassis, gate)
    if not gate then return 0 end
    local toGate = (gate.Position - chassis.Position).Unit
    local look = chassis.CFrame.LookVector
    local right = chassis.CFrame.RightVector
    local fwdDot = look:Dot(toGate)
    local sideDot = right:Dot(toGate)
    if fwdDot < -0.3 then
        -- gate atras: vira
        return sideDot >= 0 and 1 or -1
    end
    return math.clamp(sideDot * 1.4, -1, 1)
end

local function driveStep(dt)
    if not State.enabled then return end
    local car, chassis = State.car, State.chassis
    if not car or not chassis then
        local c, ch = findCar()
        if c and ch then
            State.car, State.chassis = c, ch
            car, chassis = c, ch
            msg("carro detectado: " .. car.Name)
        else
            return
        end
    end

    local vel = chassis.AssemblyLinearVelocity
    local speed = vel.Magnitude
    local angle = angleBetweenLookAndVel(chassis)
    local now = os.clock()

    -- Pega gate alvo
    if CFG.followGates and (not State.gate or not State.gate.Parent or now - State.lastGateTime > 12) then
        local gates = collectGates()
        if #gates > 0 then
            State.gate = gates[1]
            State.lastGateTime = now
        end
    end

    local steerTarget
    if CFG.followGates and State.gate then
        steerTarget = gateSteer(chassis, State.gate)
    else
        -- Sem gate: deriva alternando lado a cada 4s
        if now - State.lastGateTime > 4 then
            State.driftDir = State.driftDir == 1 and -1 or 1
            State.lastGateTime = now
        end
        steerTarget = State.driftDir
    end

    -- Controle de angulo de drift
    local steer = 0
    local handbrake = false
    if speed >= CFG.minSpeed then
        if angle < CFG.targetAngle - CFG.angleTolerance then
            -- precisa derrapar mais: steer forte + handbrake curto
            steer = steerTarget * CFG.steerGain
            if CFG.autoHandbrake and now < State.handbrakeUntil then
                handbrake = true
            elseif CFG.autoHandbrake and angle < CFG.targetAngle - 15 then
                State.handbrakeUntil = now + 0.25
                handbrake = true
            end
        elseif angle > CFG.targetAngle + CFG.angleTolerance then
            -- derrapando demais: contra-steer
            steer = -steerTarget * CFG.steerGain * 0.7
        else
            -- faixa ideal: steer leve pra manter
            steer = steerTarget * 0.18
        end
    else
        -- acelerando: alinha o carro
        steer = steerTarget * 0.4
    end

    -- Throttle: acelera ate a velocidade alvo
    local throttle = 0
    if speed < CFG.maxSpeed then
        throttle = 1
        if angle > CFG.targetAngle + 12 then throttle = 0.55 end
    else
        throttle = 0
    end

    -- Aplica suavizacao. Escreve DEPOIS do jogo (Camera+100) para nao ser sobrescrito.
    local a = CFG.smooth
    local curSteer = tonumber(car:GetAttribute("Steer")) or 0
    local newSteer = curSteer + (steer - curSteer) * a
    setCar(car, "Resting", false)
    setCar(car, "Steer", math.clamp(newSteer, -1, 1))
    setCar(car, "LocalThrottle", throttle)
    setCar(car, "Handbrake", handbrake)
end

-- Prioridade Camera+100: roda depois que o jogo escreve os atributos de input
RunService:BindToRenderStep("YDX_ProDrifter", Enum.RenderPriority.Camera.Value + 100, function(dt)
    pcall(driveStep, dt)
end)

-- GUI simples de ligar/desligar
local sg = Instance.new("ScreenGui")
sg.Name = "ProDrifterGui"
sg.ResetOnSpawn = false
sg.Parent = LP:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(220, 92)
panel.Position = UDim2.fromOffset(20, 120)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
panel.BackgroundTransparency = 0.15
panel.BorderSizePixel = 0
panel.Parent = sg

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -20, 0, 34)
toggle.Position = UDim2.fromOffset(10, 10)
toggle.BackgroundColor3 = Color3.fromRGB(40, 200, 140)
toggle.Text = "PRO DRIFTER: OFF"
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 13
toggle.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 30)
status.Position = UDim2.fromOffset(10, 52)
status.BackgroundTransparency = 1
status.Text = "carro: procurando..."
status.TextColor3 = Color3.fromRGB(200, 210, 230)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = panel

toggle.MouseButton1Click:Connect(function()
    State.enabled = not State.enabled
    toggle.Text = "PRO DRIFTER: " .. (State.enabled and "ON" or "OFF")
    toggle.BackgroundColor3 = State.enabled and Color3.fromRGB(40, 200, 140) or Color3.fromRGB(120, 120, 130)
    if State.enabled then
        local c = findCar()
        State.car = c
        State.chassis = c and c:FindFirstChild("Chassis", true) or nil
        if State.car then msg("ativado em " .. State.car.Name) end
    else
        setCar(State.car, "Steer", 0)
        setCar(State.car, "LocalThrottle", 0)
        setCar(State.car, "Handbrake", false)
    end
end)

RunService.Heartbeat:Connect(function()
    local c = State.car
    if c then
        local ch = c.Chassis
        local sp = ch and ch.AssemblyLinearVelocity.Magnitude or 0
        status.Text = string.format("carro: %s | vel: %d | angulo: %do",
            c.Name, math.floor(sp), math.floor(angleBetweenLookAndVel(ch)))
    else
        status.Text = "carro: procurando..."
    end
end)

_G.YDX_PRO_DRIFTER_CLEANUP = function()
    State.enabled = false
    pcall(function() RunService:UnbindFromRenderStep("YDX_ProDrifter") end)
    setCar(State.car, "Steer", 0)
    setCar(State.car, "LocalThrottle", 0)
    setCar(State.car, "Handbrake", false)
    sg:Destroy()
    _G.YDX_PRO_DRIFTER_CLEANUP = nil
end

msg("carregado - clique em PRO DRIFTER para ligar")
