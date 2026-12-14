-- ============================================================
-- PRO DRIFTER - auto drive + drift seguindo a pista real
-- Usa o modulo Courses do jogo: detecta o mapa, converte o path
-- (coordenadas de layout) para o mundo e segue com lookahead.
-- Injeta os controles direto no RaycastCar.step.
-- Place: 72708474319092 (Prime Hub / Turbo Soccer)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace
local LP = Players.LocalPlayer

local MPH_PER_STUD = 0.6818   -- conversao do velocimetro do jogo

local CFG = {
    lookahead = 10,       -- pontos a frente (menos em curva = mais preciso)
    targetAngle = 26,
    angleTol = 7,
    maxAngle = 50,
    minSpeed = 12,
    targetMPH = 52,       -- velocidade alvo (mais baixa = menos batida)
    cornerMPH = 32,       -- velocidade em curva
    steerGain = 1.6,      -- vira mais
    smooth = 0.35,        -- responde mais rapido
    handbrakeEvery = 60,
    handbrakeLen = 12,
    stuckSpeed = 5,       -- abaixo disso = preso na parede
    stuckTime = 1.2,
}

local stuckSince = 0

local function mphToStuds(mph) return mph / MPH_PER_STUD end
local function studsToMph(s) return s * MPH_PER_STUD end

local S = {
    enabled = false,
    car = nil,
    chassis = nil,
    course = nil,
    courseId = "",
    pathWorld = {},
    nearest = 1,
    scale = 0.204,
    offX = 0,
    offZ = 0,
    dir = 1,
    steerSmooth = 0,
    step = 0,
    lastRecalc = 0,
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
                    if chassis and chassis:IsA("BasePart") then return car, chassis end
                end
            end
        end
    end
    for _, o in ipairs(Workspace:GetDescendants()) do
        if o:IsA("Model") and o:FindFirstChild("Chassis", true) and o:GetAttribute("Owner") == LP.UserId then
            return o, o:FindFirstChild("Chassis", true)
        end
    end
    return nil, nil
end

-- Detecta em qual pista o carro esta e deriva a conversao layout->mundo
local function setupCourse(pos)
    local ok, Courses = pcall(function() return require(ReplicatedStorage.Shared.Courses) end)
    if not ok or type(Courses) ~= "table" or type(Courses.byId) ~= "table" then return false end

    local found = nil
    for id, c in pairs(Courses.byId) do
        if type(c) == "table" and type(c.contains) == "function" then
            local okc, inside = pcall(function() return c.contains(pos) end)
            if okc and inside and type(c.path) == "table" and #c.path > 10 then
                found = id
                break
            end
        end
    end
    if not found then return false end

    local c = Courses.byId[found]
    local okl, l0 = pcall(function() return c.toLayout(pos) end)
    local okx, lx = pcall(function() return c.toLayout(pos + Vector3.new(10, 0, 0)) end)
    local okz, lz = pcall(function() return c.toLayout(pos + Vector3.new(0, 0, 10)) end)
    if not (okl and okx and okz) then return false end

    local sx = (lx - l0).X / 10
    local sz = (lz - l0).Y / 10
    if math.abs(sx) < 0.0001 or math.abs(sz) < 0.0001 then return false end

    S.scale = math.abs(sx)
    S.offX = l0.X - pos.X * sx
    S.offZ = l0.Y - pos.Z * sz
    S.course = c
    S.courseId = found

    local world = {}
    for i, p in ipairs(c.path) do
        world[i] = Vector3.new((p.X - S.offX) / sx, pos.Y, (p.Y - S.offZ) / sz)
    end
    S.pathWorld = world
    S.nearest = 1
    msg("pista: " .. found .. " (" .. #world .. " pts)")
    return true
end

local function updateNearest(pos)
    local best, bestD = S.nearest, math.huge
    local world = S.pathWorld
    if #world == 0 then return end
    -- procura perto do indice atual (pista e sequencial)
    local from = math.max(1, S.nearest - 40)
    local to = math.min(#world, S.nearest + 120)
    for i = from, to do
        local d = (world[i] - pos).Magnitude
        if d < bestD then bestD = d; best = i end
    end
    -- se perdeu a pista, varre tudo
    if bestD > 120 then
        for i = 1, #world do
            local d = (world[i] - pos).Magnitude
            if d < bestD then bestD = d; best = i end
        end
    end
    S.nearest = best
end

-- Altura real do terreno no ponto (x,z), para nao mirar no ar ou embaixo da pista
local groundParams = RaycastParams.new()
groundParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundY(x, z, car)
    local from = Vector3.new(x, 2000, z)
    local ok, hit = pcall(function()
        groundParams.FilterDescendantsInstances = car and { car } or {}
        return workspace:Raycast(from, Vector3.new(0, -4000, 0), groundParams)
    end)
    if ok and hit and hit.Instance then return hit.Position.Y end
    return nil
end

local function curvatureAt(idx)
    local world = S.pathWorld
    local a = world[math.max(1, idx - 6)]
    local b = world[idx]
    local c = world[math.min(#world, idx + 6)]
    if not (a and b and c) then return 0 end
    local v1 = (b - a).Unit
    local v2 = (c - b).Unit
    return math.deg(math.acos(math.clamp(v1:Dot(v2), -1, 1)))
end

local RC, origStep

local function drive(estado, ctrl, dt)
    if not S.enabled then return origStep(estado, ctrl, dt) end
    S.step = S.step + 1
    local chassis = estado and estado.chassis
    if not chassis then return origStep(estado, ctrl, dt) end

    local pos = chassis.Position
    local now = os.clock()

    if not S.course or #S.pathWorld == 0 or now - S.lastRecalc > 20 then
        if not setupCourse(pos) then
            -- sem pista: so anda reto acelerando
            ctrl.throttle = 1
            ctrl.steer = 0
            return origStep(estado, ctrl, dt)
        end
        S.lastRecalc = now
    end

    updateNearest(pos)
    local world = S.pathWorld
    local idx = S.nearest

    local vel = chassis.AssemblyLinearVelocity
    local speed = vel.Magnitude
    local look = chassis.CFrame.LookVector
    local right = chassis.CFrame.RightVector

    -- Recuperacao: preso na parede por muito tempo => desfaz e recua
    if speed < CFG.stuckSpeed then
        if stuckSince == 0 then stuckSince = now end
        if now - stuckSince > CFG.stuckTime then
            ctrl.throttle = 0
            ctrl.steer = -S.steerSmooth
            ctrl.handbrake = true
            return origStep(estado, ctrl, dt)
        end
    else
        stuckSince = 0
    end

    local aim = world[math.min(#world, idx + CFG.lookahead)]
    if not aim then aim = world[idx] end
    -- Altura real do terreno no alvo (a pista tem elevacao)
    local gy = groundY(aim.X, aim.Z, S.car)
    if gy then aim = Vector3.new(aim.X, gy, aim.Z) end

    local to = (aim - pos).Unit
    local side = right:Dot(to)
    local fwd = look:Dot(to)
    local steerAlvo = math.clamp(side * 1.6, -1, 1)
    if fwd < -0.3 then steerAlvo = side >= 0 and 1 or -1 end

    local curve = curvatureAt(idx + CFG.lookahead)
    -- Velocidade alvo em MPH (a que o velocimetro mostra), convertida para studs/s.
    local wantMPH = math.clamp(CFG.cornerMPH + (CFG.targetMPH - CFG.cornerMPH) * (1 - math.clamp(curve / 45, 0, 1)), CFG.cornerMPH, CFG.targetMPH)
    local wantSpeed = mphToStuds(wantMPH)

    local angle = 0
    if speed > 0.5 then
        angle = math.deg(math.acos(math.clamp(look:Dot(vel.Unit), -1, 1)))
    end

    local steer = steerAlvo * CFG.steerGain
    local handbrake = false
    if curve > 18 and speed > CFG.minSpeed then
        if angle < CFG.targetAngle - CFG.angleTol then
            handbrake = (S.step % CFG.handbrakeEvery) < CFG.handbrakeLen
        end
    end
    if angle > CFG.maxAngle then steer = -steerAlvo * 0.8 end

    S.steerSmooth = S.steerSmooth + (steer - S.steerSmooth) * CFG.smooth

    ctrl.throttle = speed < wantSpeed and 1 or 0
    if speed < 4 then ctrl.throttle = 1 end
    ctrl.steer = math.clamp(S.steerSmooth, -1, 1)
    ctrl.handbrake = handbrake

    return origStep(estado, ctrl, dt)
end

local okRC, mod = pcall(function() return require(ReplicatedStorage.Shared.Cars.RaycastCar) end)
if not okRC or type(mod) ~= "table" or type(mod.step) ~= "function" then
    msg("ERRO: RaycastCar.step nao encontrado")
    return
end
RC = mod
origStep = RC.step
RC.step = drive

-- GUI
local sg = Instance.new("ScreenGui")
sg.Name = "ProDrifterGui"
sg.ResetOnSpawn = false
sg.Parent = LP:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(250, 100)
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
status.Size = UDim2.new(1, -20, 0, 44)
status.Position = UDim2.fromOffset(10, 50)
status.BackgroundTransparency = 1
status.Text = "carro: procurando..."
status.TextColor3 = Color3.fromRGB(200, 210, 230)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = panel

toggle.MouseButton1Click:Connect(function()
    S.enabled = not S.enabled
    toggle.Text = "PRO DRIFTER: " .. (S.enabled and "ON" or "OFF")
    toggle.BackgroundColor3 = S.enabled and Color3.fromRGB(40, 200, 140) or Color3.fromRGB(120, 120, 130)
    if S.enabled then
        local car, chassis = findCar()
        S.car, S.chassis = car, chassis
        msg(car and ("ativado em " .. car.Name) or "carro nao encontrado")
    end
end)

RunService.Heartbeat:Connect(function()
    if not S.car then
        local car, chassis = findCar()
        S.car, S.chassis = car, chassis
    end
    if S.car then
        local chassis = S.chassis
        local sp = chassis and chassis.AssemblyLinearVelocity.Magnitude or 0
        local angle = chassis and (function() local v=chassis.AssemblyLinearVelocity if v.Magnitude<0.5 then return 0 end return math.deg(math.acos(math.clamp(chassis.CFrame.LookVector:Dot(v.Unit),-1,1))) end)() or 0
        status.Text = string.format("carro: %s | pista: %s | vel: %d MPH | alvo: %d | ang: %d",
            S.car.Name, S.courseId ~= "" and S.courseId or "?", math.floor(studsToMph(sp)), CFG.targetMPH, math.floor(angle))
    else
        status.Text = "carro: procurando..."
    end
end)

_G.YDX_PRO_DRIFTER_CLEANUP = function()
    S.enabled = false
    RC.step = origStep
    sg:Destroy()
    _G.YDX_PRO_DRIFTER_CLEANUP = nil
end

msg("carregado")
