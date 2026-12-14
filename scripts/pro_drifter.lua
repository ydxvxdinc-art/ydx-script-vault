-- ============================================================
-- PRO DRIFTER - auto drift + direcao automatica (Roblox drift games)
-- Injeta os controles direto no RaycastCar.step do jogo.
-- Place: 72708474319092 (Prime Hub / Turbo Soccer)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace
local LP = Players.LocalPlayer

local CFG = {
    targetAngle = 30,
    angleTol = 6,
    minSpeed = 16,
    maxSpeed = 75,
    steerGain = 0.9,
    smooth = 0.15,
    followGates = true,
    maxAngle = 55,
}

local State = {
    enabled = false,
    car = nil,
    chassis = nil,
    gate = nil,
    gateTime = 0,
    dir = 1,
    dirTime = 0,
    steerSmooth = 0,
    stepCount = 0,
}

local function msg(t) print("[ProDrifter] " .. tostring(t)) end

local function findCar()
    local ch = LP.Character
    if ch then
        for _, o in ipairs(ch:GetDescendants()) do
            if o:IsA("Seat") or o:IsA("VehicleSeat") then
                local hum = o.Occupant
                if hum and hum.Parent and hum.Parent:IsA("Model") then
                    local car = hum.Parent
                    local chassis = car:FindFirstChild("Chassis", true)
                    if chassis and chassis:IsA("BasePart") then
                        return car, chassis
                    end
                end
            end
        end
    end
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and o:GetAttribute("Owner") == LP.UserId then
            local chassis = o:FindFirstChild("Chassis", true)
            if chassis and chassis:IsA("BasePart") then
                return o, chassis
            end
        end
    end
    return nil, nil
end

local function collectGates()
    local gates = {}
    local camPos = Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position or Vector3.new()
    for _, o in ipairs(Workspace:GetDescendants()) do
        local nm = string.lower(o.Name)
        if (o:IsA("Model") or o:IsA("BasePart")) and string.find(nm, "gate") then
            local p = o:IsA("BasePart") and o or (o:FindFirstChild("HumanoidRootPart") or o:FindFirstChild("PrimaryPart") or o:FindFirstChildWhichIsA("BasePart"))
            if p and p:IsA("BasePart") and (p.Position - camPos).Magnitude < 1500 then
                table.insert(gates, p)
            end
        end
    end
    table.sort(gates, function(a, b)
        return (a.Position - camPos).Magnitude < (b.Position - camPos).Magnitude
    end)
    return gates
end

local function angleOf(chassis)
    local v = chassis.AssemblyLinearVelocity
    if v.Magnitude < 0.5 then return 0 end
    return math.deg(math.acos(math.clamp(chassis.CFrame.LookVector:Dot(v.Unit), -1, 1)))
end

local function steerToGate(chassis, gate)
    if not gate then return 0 end
    local to = (gate.Position - chassis.Position).Unit
    local look = chassis.CFrame.LookVector
    local right = chassis.CFrame.RightVector
    local fwd = look:Dot(to)
    local side = right:Dot(to)
    if fwd < -0.2 then return side >= 0 and 1 or -1 end
    return math.clamp(side * 1.5, -1, 1)
end

-- Hook do RaycastCar.step: injeta throttle/steer/handbrake no ctrl que o jogo ja usa.
local okRC, RC = pcall(function() return require(ReplicatedStorage.Shared.Cars.RaycastCar) end)
if not okRC or type(RC) ~= "table" or type(RC.step) ~= "function" then
    msg("ERRO: RaycastCar.step nao encontrado")
    return
end

local origStep = RC.step

RC.step = function(estado, ctrl, dt)
    if not State.enabled then
        return origStep(estado, ctrl, dt)
    end

    State.stepCount = State.stepCount + 1
    local chassis = estado and estado.chassis
    if not chassis then
        return origStep(estado, ctrl, dt)
    end

    local now = os.clock()
    local vel = chassis.AssemblyLinearVelocity
    local speed = vel.Magnitude
    local angle = angleOf(chassis)

    if CFG.followGates and (not State.gate or not State.gate.Parent or now - State.gateTime > 10) then
        local gates = collectGates()
        if #gates > 0 then
            State.gate = gates[1]
            State.gateTime = now
        end
    end

    local target
    if CFG.followGates and State.gate then
        target = steerToGate(chassis, State.gate)
    else
        if now - State.dirTime > 4 then
            State.dir = -State.dir
            State.dirTime = now
        end
        target = State.dir
    end

    local steer = 0
    local handbrake = false

    if angle > CFG.maxAngle then
        steer = -target * 0.7
    elseif speed >= CFG.minSpeed then
        if angle < CFG.targetAngle - CFG.angleTol then
            steer = target * CFG.steerGain
            handbrake = (State.stepCount % 48) < 16
        elseif angle > CFG.targetAngle + CFG.angleTol then
            steer = -target * CFG.steerGain * 0.6
        else
            steer = target * 0.15
        end
    else
        steer = target * 0.5
    end

    State.steerSmooth = State.steerSmooth + (steer - State.steerSmooth) * CFG.smooth

    ctrl.throttle = speed < CFG.maxSpeed and 1 or 0.35
    ctrl.steer = math.clamp(State.steerSmooth, -1, 1)
    ctrl.handbrake = handbrake

    if speed < 3 then ctrl.throttle = 1 end

    return origStep(estado, ctrl, dt)
end

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "ProDrifterGui"
sg.ResetOnSpawn = false
sg.Parent = LP:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(230, 96)
panel.Position = UDim2.fromOffset(20, 120)
panel.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
panel.BackgroundTransparency = 0.15
panel.BorderSizePixel = 0
panel.Parent = sg

local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(1, -20, 0, 34)
toggle.Position = UDim2.fromOffset(10, 10)
toggle.BackgroundColor3 = Color3.fromRGB(120, 120, 130)
toggle.Text = "PRO DRIFTER: OFF"
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 13
toggle.Parent = panel

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 40)
status.Position = UDim2.fromOffset(10, 50)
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
        local car, chassis = findCar()
        State.car, State.chassis = car, chassis
        if car then msg("ativado em " .. car.Name) else msg("carro nao encontrado") end
    end
end)

RunService.Heartbeat:Connect(function()
    local car = State.car
    if not car then
        car = findCar()
        State.car = car
        State.chassis = car and car:FindFirstChild("Chassis", true) or nil
    end
    if car then
        local chassis = State.chassis
        local sp = chassis and chassis.AssemblyLinearVelocity.Magnitude or 0
        status.Text = string.format("carro: %s | vel: %d | angulo: %do",
            car.Name, math.floor(sp), math.floor(angleOf(chassis)))
    else
        status.Text = "carro: procurando..."
    end
end)

_G.YDX_PRO_DRIFTER_CLEANUP = function()
    State.enabled = false
    RC.step = origStep
    sg:Destroy()
    _G.YDX_PRO_DRIFTER_CLEANUP = nil
end

msg("carregado - clique em PRO DRIFTER para ligar")
