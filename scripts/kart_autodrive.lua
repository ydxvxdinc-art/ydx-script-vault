-- ============================================================================
-- yDxHook | Kart Racing - Pro Auto Drive + Optimal Racing Line + Speed/Grip Booster
-- ============================================================================
-- Game: Kart Racing (PlaceId: 80562843988763 / GameId: 10775131515)
-- Features:
--   1. Pro Auto Drive (Optimal Racing Line Solver):
--      - Uses the game's internal kerbs & curvature relaxation solver (`Race.Lines` + `Race.LineData`)
--        to follow the true minimum-curvature racing line (outside -> apex -> exit) on every track:
--        Monaco, Abu Dhabi, Harbor, Sphinx, Foundry, Cruise, Jungle, Rally, Timber, Midnight, Kaldera, Drag!
--      - Dynamic lookahead Pure-Pursuit + Heading + Curvature Feed-Forward steering controller.
--      - Exact backward-integrated braking profile (`Lines.profile`) with configurable Corner Speed %
--        and Braking Late % so it brakes at the absolute latest possible point and accelerates
--        out of the apex immediately.
--      - Automatic Opponent Overtake & Obstacle Avoidance (checks karts ahead and shifts racing line
--        smoothly left/right to pass without losing speed).
--      - Automatic Stuck / Spin / Off-Track Recovery.
--      - Auto NOS on Drag Strip / Straights.
--   2. Kart Physics & Handling Boosters (Live `KartDrive.sim.stats` + `Karts.Sim` Hook):
--      - Grip Multiplier (1.0x - 3.0x): Take corners flat-out at much higher speeds without sliding!
--      - Top Speed Multiplier (1.0x - 2.0x)
--      - Acceleration Multiplier (1.0x - 2.5x)
--      - Brake Power Multiplier (1.0x - 2.5x)
--      - Instant Tyre Warmth (Locks all 4 tyres at optimal 81C for maximum tempGrip + warmSteer bonus)
--      - No Off-Road / Grass Slowdown (100% road grip & 0 extra drag on Grass/Dirt/Sand/Water)
--      - No Kerb Bounce / Slowdown (Disables kerb velocity penalty & angular kick)
--   3. 3D Optimal Racing Line & Target Point Visualizer:
--      - Draws the active target lookahead point and speed-colored racing line in 3D.
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

if _G.YDX_KartAutoDriveCleanup then
    pcall(_G.YDX_KartAutoDriveCleanup)
end

local scriptRunToken = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
_G.__YDX_KartAutoDriveToken = scriptRunToken

-- Safe thread identity wrapper
local getIdentity = getthreadidentity or getidentity or getthreadcontext
local setIdentity = setthreadidentity or setidentity or setthreadcontext

local function withNormalIdentity(fn, ...)
    if setIdentity and getIdentity then
        local okId, oldId = pcall(getIdentity)
        if okId then
            pcall(setIdentity, 2)
            local results = { pcall(fn, ...) }
            pcall(setIdentity, oldId)
            if results[1] then
                return table.unpack(results, 2)
            else
                error(results[2], 2)
            end
        end
    end
    return fn(...)
end

local function requireSafe(mod)
    local ok, res = pcall(withNormalIdentity, require, mod)
    if ok then
        return res
    end
    return nil
end

-- ============================================================================
-- Configuration & Persistence
-- ============================================================================
local Config = {
    AutoDriveEnabled = false,
    AutoDriveKey = Enum.KeyCode.G,
    AutoDriveMouseBtn = nil,

    -- Cornering & Racing Line Tuning
    CornerAggrPct = 130,      -- 80% - 160%: Scales lateral G limit in Lines.profile (higher = faster cornering)
    BrakeLatePct = 130,       -- 80% - 160%: Scales braking G limit in Lines.profile (higher = brakes later into corners)
    LookaheadScale = 95,      -- 50% - 150%: Scales dynamic lookahead distance
    SteerSharpness = 125,     -- 60% - 180%: Steering response gain
    OvertakeEnabled = true,   -- Automatically shifts racing line to overtake slower karts ahead
    AutoRecoverEnabled = true,-- Automatically recovers if stuck/flipped
    AutoShiftEnabled = true,  -- Automatically shifts gears at optimal RPM when in manual mode
    AutoNosEnabled = true,    -- Automatically triggers NOS after launch / on straights
    WorldRecordBot = true,    -- Locks kart velocity vector to the optimal apex tangent (zero speed loss in corners!)

    -- Physics Boosters
    AntiDriftEnabled = true,  -- Zero lateral tyre slide (slideGrip = 1.0 + lateral slip velocity killer)
    GripBoostEnabled = true,
    GripMultiplier = 1.65,    -- 1.00x - 3.00x

    SpeedBoostEnabled = false,
    TopSpeedMultiplier = 1.15,-- 1.00x - 2.00x
    AccelMultiplier = 1.25,   -- 1.00x - 2.50x
    BrakeMultiplier = 1.25,   -- 1.00x - 2.50x

    PerfectTyreTemp = true,   -- Keeps all 4 tyres at 81C (max tempGrip + max warmSteer bonus)
    NoOffroadSlowdown = true, -- Removes grass/sand/mud/water grip loss & drag
    NoKerbPenalty = true,     -- Prevents kerbs from kicking or slowing down the kart
    NoPitLimiter = true,      -- Bypasses pit lane speed limiter
    BypassTrackLimits = true, -- Bypasses Track Limits / Lap Deleted ("VOLTA ANULADA / LIMITES DA PISTA")

    -- Visuals
    ShowTargetMarker = true,  -- 3D neon marker showing the exact apex/lookahead point & target speed
    ShowGameDrivingLine = true,
}

local CONFIG_SAVE_FILE = "ydx_kart_autodrive_config.json"

local function saveKartConfig()
    if type(writefile) ~= "function" then return end
    pcall(function()
        local payload = {
            AutoDriveEnabled = Config.AutoDriveEnabled,
            AutoDriveKeyName = Config.AutoDriveKey and Config.AutoDriveKey.Name or nil,
            AutoDriveMouseBtnName = Config.AutoDriveMouseBtn and Config.AutoDriveMouseBtn.Name or nil,
            CornerAggrPct = Config.CornerAggrPct,
            BrakeLatePct = Config.BrakeLatePct,
            LookaheadScale = Config.LookaheadScale,
            SteerSharpness = Config.SteerSharpness,
            OvertakeEnabled = Config.OvertakeEnabled,
            AutoRecoverEnabled = Config.AutoRecoverEnabled,
            AutoShiftEnabled = Config.AutoShiftEnabled,
            AutoNosEnabled = Config.AutoNosEnabled,
            WorldRecordBot = Config.WorldRecordBot,
            AntiDriftEnabled = Config.AntiDriftEnabled,
            GripBoostEnabled = Config.GripBoostEnabled,
            GripMultiplier = Config.GripMultiplier,
            SpeedBoostEnabled = Config.SpeedBoostEnabled,
            TopSpeedMultiplier = Config.TopSpeedMultiplier,
            AccelMultiplier = Config.AccelMultiplier,
            BrakeMultiplier = Config.BrakeMultiplier,
            PerfectTyreTemp = Config.PerfectTyreTemp,
            NoOffroadSlowdown = Config.NoOffroadSlowdown,
            NoKerbPenalty = Config.NoKerbPenalty,
            NoPitLimiter = Config.NoPitLimiter,
            BypassTrackLimits = Config.BypassTrackLimits,
            ShowTargetMarker = Config.ShowTargetMarker,
            ShowGameDrivingLine = Config.ShowGameDrivingLine,
        }
        writefile(CONFIG_SAVE_FILE, HttpService:JSONEncode(payload))
    end)
end

local function loadKartConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    pcall(function()
        if not isfile(CONFIG_SAVE_FILE) then return end
        local raw = readfile(CONFIG_SAVE_FILE)
        if type(raw) ~= "string" or raw == "" then return end
        local data = HttpService:JSONDecode(raw)
        if type(data) ~= "table" then return end

        if type(data.AutoDriveEnabled) == "boolean" then Config.AutoDriveEnabled = data.AutoDriveEnabled end
        if type(data.CornerAggrPct) == "number" then Config.CornerAggrPct = math.clamp(data.CornerAggrPct, 80, 160) end
        if type(data.BrakeLatePct) == "number" then Config.BrakeLatePct = math.clamp(data.BrakeLatePct, 80, 160) end
        if type(data.LookaheadScale) == "number" then Config.LookaheadScale = math.clamp(data.LookaheadScale, 50, 150) end
        if type(data.SteerSharpness) == "number" then Config.SteerSharpness = math.clamp(data.SteerSharpness, 60, 180) end
        if type(data.OvertakeEnabled) == "boolean" then Config.OvertakeEnabled = data.OvertakeEnabled end
        if type(data.AutoRecoverEnabled) == "boolean" then Config.AutoRecoverEnabled = data.AutoRecoverEnabled end
        if type(data.AutoShiftEnabled) == "boolean" then Config.AutoShiftEnabled = data.AutoShiftEnabled end
        if type(data.AutoNosEnabled) == "boolean" then Config.AutoNosEnabled = data.AutoNosEnabled end
        if type(data.WorldRecordBot) == "boolean" then Config.WorldRecordBot = data.WorldRecordBot end
        if type(data.AntiDriftEnabled) == "boolean" then Config.AntiDriftEnabled = data.AntiDriftEnabled end
        if type(data.GripBoostEnabled) == "boolean" then Config.GripBoostEnabled = data.GripBoostEnabled end
        if type(data.GripMultiplier) == "number" then Config.GripMultiplier = math.clamp(data.GripMultiplier, 1.0, 3.0) end
        if type(data.SpeedBoostEnabled) == "boolean" then Config.SpeedBoostEnabled = data.SpeedBoostEnabled end
        if type(data.TopSpeedMultiplier) == "number" then Config.TopSpeedMultiplier = math.clamp(data.TopSpeedMultiplier, 1.0, 2.0) end
        if type(data.AccelMultiplier) == "number" then Config.AccelMultiplier = math.clamp(data.AccelMultiplier, 1.0, 2.5) end
        if type(data.BrakeMultiplier) == "number" then Config.BrakeMultiplier = math.clamp(data.BrakeMultiplier, 1.0, 2.5) end
        if type(data.PerfectTyreTemp) == "boolean" then Config.PerfectTyreTemp = data.PerfectTyreTemp end
        if type(data.NoOffroadSlowdown) == "boolean" then Config.NoOffroadSlowdown = data.NoOffroadSlowdown end
        if type(data.NoKerbPenalty) == "boolean" then Config.NoKerbPenalty = data.NoKerbPenalty end
        if type(data.NoPitLimiter) == "boolean" then Config.NoPitLimiter = data.NoPitLimiter end
        if type(data.BypassTrackLimits) == "boolean" then Config.BypassTrackLimits = data.BypassTrackLimits end
        if type(data.ShowTargetMarker) == "boolean" then Config.ShowTargetMarker = data.ShowTargetMarker end
        if type(data.ShowGameDrivingLine) == "boolean" then Config.ShowGameDrivingLine = data.ShowGameDrivingLine end

        if type(data.AutoDriveKeyName) == "string" and Enum.KeyCode[data.AutoDriveKeyName] then
            Config.AutoDriveKey = Enum.KeyCode[data.AutoDriveKeyName]
            Config.AutoDriveMouseBtn = nil
        elseif type(data.AutoDriveMouseBtnName) == "string" and Enum.UserInputType[data.AutoDriveMouseBtnName] then
            Config.AutoDriveKey = nil
            Config.AutoDriveMouseBtn = Enum.UserInputType[data.AutoDriveMouseBtnName]
        end
    end)
end

loadKartConfig()

-- ============================================================================
-- 1. Load Kart Racing Game Modules
-- ============================================================================
local KartsFolder = ReplicatedStorage:FindFirstChild("Karts")
local RaceFolder = ReplicatedStorage:FindFirstChild("Race")

local KartConfigMod = KartsFolder and KartsFolder:FindFirstChild("Config") and requireSafe(KartsFolder.Config)
local KartSimMod = KartsFolder and KartsFolder:FindFirstChild("Sim") and requireSafe(KartsFolder.Sim)
local RaceConfigMod = RaceFolder and RaceFolder:FindFirstChild("Config") and requireSafe(RaceFolder.Config)
local RaceTracksMod = RaceFolder and RaceFolder:FindFirstChild("Tracks") and requireSafe(RaceFolder.Tracks)
local RaceLinesMod = RaceFolder and RaceFolder:FindFirstChild("Lines") and requireSafe(RaceFolder.Lines)
local RaceTurnsMod = RaceFolder and RaceFolder:FindFirstChild("Turns") and requireSafe(RaceFolder.Turns)
local RaceRemotes = RaceFolder and RaceFolder:FindFirstChild("Remotes")
local NosRemote = ReplicatedStorage:FindFirstChild("Nos") and ReplicatedStorage.Nos:FindFirstChild("Ask")

local KartDriveMod = nil
local RaceStateMod = nil

pcall(function()
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    if ps then
        local kc = ps:FindFirstChild("KartClient")
        if kc and kc:FindFirstChild("KartDrive") then
            KartDriveMod = requireSafe(kc.KartDrive)
        end
        local rc = ps:FindFirstChild("RaceClient")
        if rc and rc:FindFirstChild("State") then
            RaceStateMod = requireSafe(rc.State)
        end
    end
end)

local Connections = {}
local OrigSurfaces = {}
if KartConfigMod and type(KartConfigMod.SURFACE) == "table" then
    for mat, tbl in pairs(KartConfigMod.SURFACE) do
        if type(tbl) == "table" then
            OrigSurfaces[mat] = { grip = tbl.grip, drag = tbl.drag }
        end
    end
end

local function applySurfaceOverrides()
    if not (KartConfigMod and type(KartConfigMod.SURFACE) == "table") then return end
    for mat, orig in pairs(OrigSurfaces) do
        local entry = KartConfigMod.SURFACE[mat]
        if type(entry) == "table" then
            if Config.NoOffroadSlowdown then
                entry.grip = 1.0
                entry.drag = 0
            else
                entry.grip = orig.grip
                entry.drag = orig.drag
            end
        end
    end
end
applySurfaceOverrides()

-- ============================================================================
-- 2. Physics Stats & Karts.Sim Stepper Hook
-- ============================================================================
local BaseSimStatsCache = setmetatable({}, { __mode = "k" })

local function getCleanBaseStats(sim)
    if not (sim and type(sim.stats) == "table") then return nil end
    local base = BaseSimStatsCache[sim]
    if not base then
        local kartModel = sim.kart
        local decoded = nil
        if kartModel then
            local rawStats = kartModel:GetAttribute("Stats")
            if type(rawStats) == "string" and rawStats ~= "" then
                local ok, res = pcall(HttpService.JSONDecode, HttpService, rawStats)
                if ok and type(res) == "table" then
                    decoded = res
                end
            end
            if not decoded and KartConfigMod and type(KartConfigMod.stats) == "function" then
                local ok, res = pcall(withNormalIdentity, KartConfigMod.stats, kartModel:GetAttribute("KartId"))
                if ok and type(res) == "table" then
                    decoded = res
                end
            end
        end
        base = {}
        local src = decoded or sim.stats
        for k, v in pairs(src) do
            base[k] = v
        end
        BaseSimStatsCache[sim] = base
    end
    return base
end

local function applySimStatMultipliers(sim)
    if not (sim and type(sim.stats) == "table") then return end
    local base = getCleanBaseStats(sim)
    if not base then return end

    local gripMul = Config.GripBoostEnabled and (tonumber(Config.GripMultiplier) or 1.0) or 1.0
    local topMul = Config.SpeedBoostEnabled and (tonumber(Config.TopSpeedMultiplier) or 1.0) or 1.0
    local accMul = Config.SpeedBoostEnabled and (tonumber(Config.AccelMultiplier) or 1.0) or 1.0
    local brkMul = Config.SpeedBoostEnabled and (tonumber(Config.BrakeMultiplier) or 1.0) or 1.0

    if base.grip then
        sim.stats.grip = base.grip * gripMul
    end
    if base.topSpeed then
        sim.stats.topSpeed = base.topSpeed * topMul
    end
    if base.accel then
        sim.stats.accel = base.accel * accMul
    end
    if base.brake then
        sim.stats.brake = base.brake * brkMul
    end
    if Config.NoOffroadSlowdown then
        sim.stats.offroad = 1.0
    else
        sim.stats.offroad = base.offroad
    end

    -- Anti-Drift: prevent rear/front grip drop when tyres reach lateral limit
    if Config.AntiDriftEnabled or Config.AutoDriveEnabled then
        sim.stats.slideGrip = 1.0
        sim.stats.slideGripRear = 1.0
        sim.stats.assist = math.max(base.assist or 18, 32)
        sim.stats.slipLimit = 0.5
        if Config.AutoDriveEnabled and Config.WorldRecordBot then
            sim.stats.grip = math.max(sim.stats.grip or 3.5, (base.grip or 3.2) * 1.65)
            sim.stats.frontGrip = math.max(base.frontGrip or 1.25, 1.45)
            sim.stats.rearGrip = math.max(base.rearGrip or 1.2, 1.45)
        end
    else
        sim.stats.slideGrip = base.slideGrip
        sim.stats.slideGripRear = base.slideGripRear
        sim.stats.frontGrip = base.frontGrip
        sim.stats.rearGrip = base.rearGrip
    end

    if Config.PerfectTyreTemp and type(sim.wheels) == "table" then
        for _, w in ipairs(sim.wheels) do
            if type(w) == "table" then
                w.temp = 81.0 -- Right inside WARM_STEER (75..82) and TYRE_TEMP.best (80..82) for 100% grip + +12% warmSteer!
            end
        end
    end
end

-- ============================================================================
-- 3. Optimal Racing Line & High-Precision Auto-Drive Controller
-- ============================================================================
local ActiveLineState = {
    mapId = nil,
    trackModel = nil,
    kerbAttr = nil,
    offset = Vector3.new(0, 0, 0),
    line = nil,
    profile = nil,
    profileKey = nil,
    nearestIdx = nil,
    centerIdx = nil,
    lastSteer = 0,
    lateralOffset = 0,       -- Smooth lateral offset for overtaking
    targetLateralOffset = 0,
    stuckTime = 0,
    lastRecoverAt = -100,
    lastShiftAt = -100,
    lastNosAt = -100,
    currentTargetWorld = nil,
    currentTargetSpeedKmh = 0,
    currentSpeedKmh = 0,
    isBraking = false,
    currentCenterPt2D = nil,
    currentHalfWidth = 14.5,
    currentAimDir3D = nil,
    currentTangent3D = nil,
}

local function getMyKartAndRoot()
    local sim = KartDriveMod and KartDriveMod.sim
    if sim and sim.kart and sim.kart.Parent and sim.root and sim.root.Parent then
        return sim.kart, sim.root, sim
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local kart = seat and seat.Parent
    if kart and kart:IsA("Model") and kart:FindFirstChild("Root") then
        return kart, kart.Root, sim
    end
    local kartsFolder = workspace:FindFirstChild("Karts")
    local namedKart = kartsFolder and kartsFolder:FindFirstChild("Kart_" .. LocalPlayer.Name)
    if namedKart and namedKart:FindFirstChild("Root") then
        return namedKart, namedKart.Root, sim
    end
    return nil, nil, nil
end

local function getCurrentMapAndTrack()
    if not LocalPlayer then
        LocalPlayer = Players.LocalPlayer
    end
    local mapId = LocalPlayer and LocalPlayer:GetAttribute("Track")
    if type(mapId) ~= "string" or mapId == "" then
        if RaceStateMod and type(RaceStateMod.mapId) == "function" then
            local ok, res = pcall(withNormalIdentity, RaceStateMod.mapId)
            if ok and type(res) == "string" then
                mapId = res
            end
        end
    end
    if type(mapId) ~= "string" or mapId == "" then
        mapId = workspace:GetAttribute("MapId") or "Monaco"
    end
    local tracksFolder = workspace:FindFirstChild("Tracks")
    local trackModel = tracksFolder and tracksFolder:FindFirstChild(mapId) or workspace:FindFirstChild("Map")
    return mapId, trackModel
end

local function findNearestIndex2D(pts, pos2D, hintIdx, backWin, fwdWin, isOpen)
    local n = #pts
    if n == 0 then return 1, math.huge end
    local bestIdx = 1
    local bestDist = math.huge

    if hintIdx then
        for i = -backWin, fwdWin do
            local idx
            if isOpen then
                idx = math.clamp(hintIdx + i, 1, n)
            else
                idx = (hintIdx + i - 1) % n + 1
            end
            local d = (pts[idx] - pos2D).Magnitude
            if d < bestDist then
                bestDist = d
                bestIdx = idx
            end
        end
        if bestDist < 36 then
            return bestIdx, bestDist
        end
    end

    for i = 1, n do
        local d = (pts[i] - pos2D).Magnitude
        if d < bestDist then
            bestDist = d
            bestIdx = i
        end
    end
    return bestIdx, bestDist
end

local function computeOvertakeOffset(myKart, root, lineDir2D, lineHalfWidth, currentLatOffset)
    if not Config.OvertakeEnabled then
        return 0
    end
    local kartsFolder = workspace:FindFirstChild("Karts")
    if not kartsFolder then
        return 0
    end

    local myPos = root.Position
    local myVel = root.AssemblyLinearVelocity
    local mySpeed = Vector3.new(myVel.X, 0, myVel.Z).Magnitude
    local fwd3D = Vector3.new(lineDir2D.X, 0, lineDir2D.Y)
    if fwd3D.Magnitude < 0.001 then
        fwd3D = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
    end
    fwd3D = fwd3D.Unit
    local right3D = Vector3.new(-fwd3D.Z, 0, fwd3D.X)

    local closestDistAhead = math.huge
    local obstacleLat = nil

    for _, otherKart in ipairs(kartsFolder:GetChildren()) do
        if otherKart ~= myKart then
            local otherRoot = otherKart:FindFirstChild("Root")
            if otherRoot and otherRoot:IsA("BasePart") then
                local delta = otherRoot.Position - myPos
                if math.abs(delta.Y) < 7 then
                    local along = delta:Dot(fwd3D)
                    local lat = delta:Dot(right3D)
                    local otherVel = otherRoot.AssemblyLinearVelocity
                    local otherSpeed = Vector3.new(otherVel.X, 0, otherVel.Z).Magnitude
                    local lookRange = math.clamp(16 + (mySpeed - otherSpeed) * 0.9, 14, 48)
                    if along > -2 and along < lookRange and math.abs(lat - currentLatOffset) < 5.2 then
                        if along < closestDistAhead then
                            closestDistAhead = along
                            obstacleLat = lat
                        end
                    end
                end
            end
        end
    end

    if not obstacleLat then
        return 0
    end

    local maxSafeOffset = math.max(2.5, (lineHalfWidth or 14) - 5.5)
    -- Pass on the side with more room
    local passShift = (obstacleLat >= 0) and -4.8 or 4.8
    local desired = obstacleLat + passShift
    if math.abs(desired) > maxSafeOffset then
        desired = obstacleLat - passShift
    end
    return math.clamp(desired, -maxSafeOffset, maxSafeOffset)
end

local function clampPointAndCheckLimits(pt2D, offset, trackModel, line)
    if not Config.BypassTrackLimits or not trackModel then
        return pt2D, 0
    end
    local resPt = pt2D
    local edgeGuardPush = 0

    -- 1. Keep target point safely inside the track centre-line width if line.cpts exists
    if line and type(line.cpts) == "table" and #line.cpts > 0 then
        local cIdx = findNearestIndex2D(line.cpts, resPt, ActiveLineState.centerIdx, 8, 16, line.open == true)
        ActiveLineState.centerIdx = cIdx
        local cPt = line.cpts[cIdx]
        if cPt then
            local deltaC = resPt - cPt
            local maxSafeFromCenter = math.max(3.0, (line.halfWidth or 14.5) - 4.2)
            if deltaC.Magnitude > maxSafeFromCenter then
                resPt = cPt + deltaC.Unit * maxSafeFromCenter
            end
        end
    end

    -- 2. Check proximity to any Track.Race.Limits box and push away from it
    local raceFolder = trackModel:FindFirstChild("Race")
    local limitsFolder = raceFolder and raceFolder:FindFirstChild("Limits")
    if limitsFolder then
        local wPos = Vector3.new(resPt.X + offset.X, 4.35, resPt.Y + offset.Z)
        for _, lim in ipairs(limitsFolder:GetChildren()) do
            if lim:IsA("BasePart") then
                local rel = lim.CFrame:PointToObjectSpace(wPos)
                local half = lim.Size * 0.5
                local margin = 4.6
                if math.abs(rel.X) <= half.X + margin and math.abs(rel.Z) <= half.Z + margin then
                    local pushX = (rel.X >= 0) and (half.X + margin + 0.6) or -(half.X + margin + 0.6)
                    local safeWorld = lim.CFrame:PointToWorldSpace(Vector3.new(pushX, rel.Y, rel.Z))
                    resPt = Vector2.new(safeWorld.X - offset.X, safeWorld.Z - offset.Z)
                end
            end
        end
    end

    return resPt, edgeGuardPush
end

local function computeAutoDriveInputs(dt)
    local myKart, root, sim = getMyKartAndRoot()
    if not (myKart and root and sim and sim.stats) then
        ActiveLineState.currentTargetWorld = nil
        return nil
    end

    -- Hold check before lights go out
    local isHeld = myKart:GetAttribute("Hold") == true
    if isHeld then
        local goAt = myKart:GetAttribute("GoAt")
        if type(goAt) == "number" and goAt <= workspace:GetServerTimeNow() then
            isHeld = false
        end
    end

    local mapId, trackModel = getCurrentMapAndTrack()

    -- Drag Strip special optimal straight-line launch & NOS handler
    if mapId == "Drag" then
        local look = root.CFrame.LookVector
        local vel = root.AssemblyLinearVelocity
        local flatSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
        ActiveLineState.currentSpeedKmh = flatSpeed * (KartConfigMod and KartConfigMod.STUD_KMH or 1.008)
        ActiveLineState.currentTargetSpeedKmh = (sim.stats.topSpeed or 120) * 1.008
        ActiveLineState.isBraking = false

        -- Keep straight down the lane (-Z direction or SpawnRootCF forward)
        local spawnCF = myKart:GetAttribute("SpawnRootCF")
        local laneFwd = (typeof(spawnCF) == "CFrame" and spawnCF.LookVector) or Vector3.new(0, 0, -1)
        local laneOrigin = (typeof(spawnCF) == "CFrame" and spawnCF.Position) or root.Position
        local targetPos = laneOrigin + laneFwd * ( (root.Position - laneOrigin):Dot(laneFwd) + 35 )
        ActiveLineState.currentTargetWorld = Vector3.new(targetPos.X, root.Position.Y, targetPos.Z)

        local toTarget = Vector2.new(targetPos.X - root.Position.X, targetPos.Z - root.Position.Z)
        local look2D = Vector2.new(look.X, look.Z)
        local steerCmd = 0
        if toTarget.Magnitude > 0.01 and look2D.Magnitude > 0.01 then
            local uLook = look2D.Unit
            local uTarg = toTarget.Unit
            local cross = uLook.X * uTarg.Y - uLook.Y * uTarg.X
            local dot = uLook:Dot(uTarg)
            steerCmd = math.clamp(math.atan2(cross, dot) * 2.8, -1, 1)
        end

        if not isHeld and Config.AutoNosEnabled and flatSpeed > 15 and (os.clock() - ActiveLineState.lastNosAt) > 1.5 then
            local nosUntil = myKart:GetAttribute("NosUntil")
            if type(nosUntil) ~= "number" or workspace:GetServerTimeNow() >= nosUntil then
                ActiveLineState.lastNosAt = os.clock()
                if NosRemote and NosRemote:IsA("RemoteFunction") then
                    task.spawn(function()
                        pcall(withNormalIdentity, NosRemote.InvokeServer, NosRemote, "use")
                    end)
                end
            end
        end

        return {
            throttle = 1.0,
            brake = 0.0,
            steer = steerCmd,
            handbrake = false,
            drift = false,
        }
    end

    if not (RaceLinesMod and trackModel) then
        return nil
    end

    local kerbAttr = trackModel:GetAttribute("LineKerbs")
    if ActiveLineState.mapId ~= mapId or ActiveLineState.trackModel ~= trackModel or ActiveLineState.kerbAttr ~= kerbAttr or not ActiveLineState.line then
        local okL, lineObj = pcall(withNormalIdentity, RaceLinesMod.get, mapId, trackModel)
        if okL and type(lineObj) == "table" and type(lineObj.pts) == "table" then
            ActiveLineState.mapId = mapId
            ActiveLineState.trackModel = trackModel
            ActiveLineState.kerbAttr = kerbAttr
            ActiveLineState.offset = trackModel:GetAttribute("Offset") or Vector3.new(0, 0, 0)
            ActiveLineState.line = lineObj
            ActiveLineState.nearestIdx = nil
            ActiveLineState.centerIdx = nil
            ActiveLineState.profile = nil
            ActiveLineState.profileKey = nil
        else
            return nil
        end
    end

    local line = ActiveLineState.line
    if not line then return nil end

    -- Rebuild optimal speed profile whenever kart stats or user corner/brake sliders change
    local stats = sim.stats
    local wrBonus = (Config.WorldRecordBot ~= false) and 1.18 or 1.0
    local cornerScale = (math.clamp(tonumber(Config.CornerAggrPct) or 128, 80, 180) / 100.0) * wrBonus
    local brakeScale = (math.clamp(tonumber(Config.BrakeLatePct) or 130, 80, 180) / 100.0) * wrBonus
    local latSafe = 0.88 * cornerScale
    local brakeSafe = 0.82 * brakeScale

    local profKey = string.format(
        "%s|%.2f|%.2f|%.2f|%.2f|%.2f|%.2f",
        tostring(mapId),
        tonumber(stats.topSpeed) or 85,
        tonumber(stats.grip) or 3.2,
        tonumber(stats.frontGrip) or 1.25,
        tonumber(stats.brake) or 60,
        latSafe,
        brakeSafe
    )

    if ActiveLineState.profileKey ~= profKey or not ActiveLineState.profile then
        local okP, prof = pcall(withNormalIdentity, RaceLinesMod.profile, line, stats, latSafe, {
            brakeSafe = brakeSafe,
            win = 3, -- Tighter curvature window so brief chicanes don't over-slow the surrounding straight
        })
        if okP and type(prof) == "table" then
            ActiveLineState.profile = prof
            ActiveLineState.profileKey = profKey
        end
    end

    local prof = ActiveLineState.profile
    if not prof then return nil end

    local offset = ActiveLineState.offset
    local posWorld = root.Position
    local pos2D = Vector2.new(posWorld.X - offset.X, posWorld.Z - offset.Z)
    local isOpen = line.open == true
    local n = line.n
    local stepLen = line.step

    local idx, distToLine = findNearestIndex2D(line.pts, pos2D, ActiveLineState.nearestIdx, 18, 45, isOpen)
    ActiveLineState.nearestIdx = idx

    -- Track nearest center-line point for physical Track-Limits enforcement
    if type(line.cpts) == "table" and #line.cpts > 0 then
        local cIdx = findNearestIndex2D(line.cpts, pos2D, ActiveLineState.centerIdx, 10, 20, isOpen)
        ActiveLineState.centerIdx = cIdx
        ActiveLineState.currentCenterPt2D = line.cpts[cIdx]
    else
        ActiveLineState.currentCenterPt2D = line.pts[idx]
    end
    ActiveLineState.currentHalfWidth = line.halfWidth or 14.5

    local vel = root.AssemblyLinearVelocity
    local flatVel = Vector3.new(vel.X, 0, vel.Z)
    local speed = flatVel.Magnitude
    local look3D = root.CFrame.LookVector
    local look2D = Vector2.new(look3D.X, look3D.Z)
    if look2D.Magnitude < 0.001 then
        look2D = Vector2.new(0, -1)
    else
        look2D = look2D.Unit
    end

    local vF = sim.vF or vel:Dot(look3D)

    -- Compute continuous distance `s` along the optimal racing line
    local segDir = line.dir[idx] or Vector2.new(0, -1)
    local sNow = (idx - 1) * stepLen + (pos2D - line.pts[idx]):Dot(segDir)

    -- Overtake lateral offset update
    ActiveLineState.targetLateralOffset = computeOvertakeOffset(
        myKart,
        root,
        segDir,
        line.halfWidth or 14,
        ActiveLineState.lateralOffset
    )
    ActiveLineState.lateralOffset = ActiveLineState.lateralOffset
        + (ActiveLineState.targetLateralOffset - ActiveLineState.lateralOffset) * math.min(1, dt * 6.0)

    -- Dynamic lookahead: shorter in tight hairpins (high curvature) to clip the apex accurately,
    -- longer on high-speed straights for rock-solid stability
    local curK = math.abs(line.k and line.k[idx] or 0)
    local upcomingMaxK = curK
    if line.k then
        local scanSteps = math.clamp(math.ceil((speed * 0.45 + 8) / stepLen), 4, 28)
        for i = 1, scanSteps do
            local kIdx = isOpen and math.clamp(idx + i, 1, n) or ((idx + i - 1) % n + 1)
            local kVal = math.abs(line.k[kIdx] or 0)
            if kVal > upcomingMaxK then
                upcomingMaxK = kVal
            end
        end
    end

    local lookScale = math.clamp(tonumber(Config.LookaheadScale) or 100, 50, 150) / 100.0
    local cornerTightness = math.clamp(upcomingMaxK / 0.035, 0, 1)
    local baseLook = 6.5 - cornerTightness * 2.2
    local speedLook = speed * (0.29 - cornerTightness * 0.11)
    local lookDist = math.clamp((baseLook + speedLook) * lookScale, 4.5, 42.0)

    local okSample, targetPt2D, targetTangent2D = pcall(withNormalIdentity, RaceLinesMod.sample, line, sNow + lookDist)
    if not okSample or typeof(targetPt2D) ~= "Vector2" then
        targetPt2D = line.pts[idx]
        targetTangent2D = segDir
    end

    if math.abs(ActiveLineState.lateralOffset) > 0.05 and targetTangent2D.Magnitude > 0.001 then
        local rightNormal2D = Vector2.new(-targetTangent2D.Y, targetTangent2D.X).Unit
        targetPt2D = targetPt2D + rightNormal2D * ActiveLineState.lateralOffset
    end

    targetPt2D = clampPointAndCheckLimits(targetPt2D, offset, trackModel, line)

    ActiveLineState.currentTargetWorld = Vector3.new(targetPt2D.X + offset.X, posWorld.Y + 0.5, targetPt2D.Y + offset.Z)

    -- Pure Pursuit + Heading Alignment + Ackermann Curvature Feed-Forward Steering
    local toTarget2D = targetPt2D - pos2D
    local aimDir2D = (toTarget2D.Magnitude > 0.001) and toTarget2D.Unit or targetTangent2D

    ActiveLineState.currentAimDir3D = Vector3.new(aimDir2D.X, 0, aimDir2D.Y)
    if targetTangent2D and targetTangent2D.Magnitude > 0.001 then
        local uTan = targetTangent2D.Unit
        ActiveLineState.currentTangent3D = Vector3.new(uTan.X, 0, uTan.Y)
    else
        ActiveLineState.currentTangent3D = ActiveLineState.currentAimDir3D
    end

    -- Blend target direction with tangent when very close to the line
    local crossErr = aimDir2D.X * look2D.Y - aimDir2D.Y * look2D.X
    -- Wait: in KartDrive.steerAssist (line 29738):
    --   v66 = Unit.X * Unit2.Y - Unit.Y * Unit2.X
    --   v67 = Unit:Dot(Unit2)
    --   v68 = math.atan2(v66, v67) * 2.6
    -- Let's use the exact same sign convention as KartDrive.steerAssist!
    local sinHeading = look2D.X * aimDir2D.Y - look2D.Y * aimDir2D.X
    local cosHeading = look2D:Dot(aimDir2D)
    local headingAngle = math.atan2(sinHeading, cosHeading)

    -- Velocity slip angle compensation (counter-steer damping when rear slides out)
    local yawRate = root.AssemblyAngularVelocity:Dot(root.CFrame.UpVector)
    local steerGain = (math.clamp(tonumber(Config.SteerSharpness) or 115, 60, 180) / 100.0) * 2.45

    -- Curvature feed-forward at a short preview ahead
    local ffIdx = isOpen and math.clamp(idx + 3, 1, n) or ((idx + 2) % n + 1)
    local signedK = -(line.k and line.k[ffIdx] or 0) -- negative because line.k sign is 2D cross product
    local maxSteerRad = (KartSimMod and type(KartSimMod.maxSteer) == "function")
        and KartSimMod.maxSteer(stats, sim.wheelbase or 4.5, math.max(speed, 1), false)
        or math.rad(stats.steerLock or 32)
    local ackermannAngle = math.atan((sim.wheelbase or 4.5) * signedK)
    local ffSteer = (maxSteerRad > 0.001) and math.clamp(ackermannAngle / maxSteerRad, -1, 1) * 0.22 or 0

    local rawSteer = headingAngle * steerGain + ffSteer + yawRate * 0.045
    local steerCmd = math.clamp(rawSteer, -1, 1)

    -- Optimal Speed & Braking Controller
    -- Check target brake speed slightly ahead to account for brake ramp time
    local brakePreviewDist = math.clamp(speed * 0.14, 1.5, 11.0)
    local brakeIdx = math.floor(((sNow + brakePreviewDist) / stepLen))
    if isOpen then
        brakeIdx = math.clamp(brakeIdx + 1, 1, n)
    else
        brakeIdx = brakeIdx % n + 1
    end

    local targetBrakeSpeed = prof.brake[brakeIdx] or stats.topSpeed or 85
    local targetLiftSpeed = prof.lift[brakeIdx] or targetBrakeSpeed
    local curIdxBrakeSpeed = prof.brake[idx] or targetBrakeSpeed
    local effectiveTargetSpeed = math.min(targetBrakeSpeed, curIdxBrakeSpeed * 1.03)

    local studKmh = (KartConfigMod and KartConfigMod.STUD_KMH) or 1.008
    ActiveLineState.currentSpeedKmh = speed * studKmh
    ActiveLineState.currentTargetSpeedKmh = effectiveTargetSpeed * studKmh

    local throttleCmd = 1.0
    local brakeCmd = 0.0
    local handbrakeCmd = false

    -- Wrong way or reversing recovery
    local dotAlongTrack = look2D:Dot(segDir)
    if vF < -1.5 and dotAlongTrack > 0.2 then
        -- Rolling backwards while facing forward
        throttleCmd = 1.0
        brakeCmd = 0.0
    elseif dotAlongTrack < -0.35 and distToLine < (line.halfWidth or 14) + 10 then
        -- Facing backwards on track: full turn around
        throttleCmd = 0.65
        brakeCmd = 0.0
        steerCmd = (sinHeading >= 0) and 1.0 or -1.0
    else
        local overSpeed = speed - effectiveTargetSpeed
        if overSpeed > 1.2 then
            -- Trail-braking: modulate brake smoothly with overspeed and reduce brake slightly at full steering lock
            -- so front tyres retain lateral budget (`v.budget`) to rotate into the apex!
            local rawBrake = math.clamp(overSpeed / 10.5, 0.18, 1.0)
            local trailFactor = 1.0 - math.clamp(math.abs(steerCmd) - 0.55, 0, 0.45) * 0.55
            brakeCmd = math.clamp(rawBrake * trailFactor, 0.12, 1.0)
            throttleCmd = 0.0
            ActiveLineState.isBraking = true

            -- For cross-karts with hydraulic handbrake on super tight hairpins (heading error > 38 deg)
            if stats.handbrake and math.abs(headingAngle) > 0.66 and speed > 18 then
                handbrakeCmd = true
            end
        elseif speed > targetLiftSpeed + 0.8 and math.abs(headingAngle) > 0.22 then
            -- Short coast/partial throttle into medium corners
            local liftAlpha = math.clamp((speed - targetLiftSpeed) / math.max(1.0, effectiveTargetSpeed - targetLiftSpeed), 0, 1)
            throttleCmd = math.clamp(1.0 - liftAlpha * 0.75, 0.25, 1.0)
            brakeCmd = 0.0
            ActiveLineState.isBraking = false
        else
            -- Full power exit!
            throttleCmd = 1.0
            brakeCmd = 0.0
            ActiveLineState.isBraking = false
        end
    end

    -- Auto Manual Gear Shifting (if player uses MANUAL gearbox)
    if Config.AutoShiftEnabled and sim.manual and (stats.gears or 1) > 1 and type(sim.shift) == "function" then
        local numGears = stats.gears
        local curGear = sim.gear or 1
        local normSpd = math.clamp(math.abs(vF) / ((stats.topSpeed or 85) * 1.03), 0, 1.05)
        local upThresh = (curGear >= numGears) and 9 or ((curGear / numGears) ^ 0.85)
        local downThresh = (curGear <= 1) and 0 or (((curGear - 1) / numGears) ^ 0.85) * 0.86

        if (os.clock() - ActiveLineState.lastShiftAt) > 0.12 then
            if curGear < numGears and normSpd >= upThresh * 0.985 and throttleCmd > 0.5 then
                ActiveLineState.lastShiftAt = os.clock()
                pcall(withNormalIdentity, sim.shift, sim, 1)
            elseif curGear > 1 and normSpd < downThresh then
                ActiveLineState.lastShiftAt = os.clock()
                pcall(withNormalIdentity, sim.shift, sim, -1)
            end
        end
    end

    -- Auto Stuck / Wall / Off-Track Recovery
    if Config.AutoRecoverEnabled and not isHeld and not root.Anchored then
        local raceState = LocalPlayer:GetAttribute("RaceState")
        local isLiveOrPractice = (raceState == "live" or LocalPlayer:GetAttribute("RaceMode") == "practice")
        if isLiveOrPractice and speed < 2.2 and (throttleCmd > 0.3 or brakeCmd > 0.3) then
            ActiveLineState.stuckTime = ActiveLineState.stuckTime + dt
            if ActiveLineState.stuckTime > 2.2 and (os.clock() - ActiveLineState.lastRecoverAt) > 4.0 then
                ActiveLineState.stuckTime = 0
                ActiveLineState.lastRecoverAt = os.clock()
                task.spawn(function()
                    if (raceState == "live" or raceState == "out" or raceState == "wait") and RaceRemotes and RaceRemotes:FindFirstChild("Ask") then
                        local okR, s1, cf = pcall(withNormalIdentity, RaceRemotes.Ask.InvokeServer, RaceRemotes.Ask, "recover")
                        if okR and s1 and typeof(cf) == "CFrame" and KartDriveMod and type(KartDriveMod.place) == "function" then
                            pcall(withNormalIdentity, KartDriveMod.place, cf)
                            return
                        end
                    end
                    if sim and type(sim.recover) == "function" then
                        pcall(withNormalIdentity, sim.recover, sim)
                    end
                end)
            end
        else
            ActiveLineState.stuckTime = 0
        end
    end

    ActiveLineState.lastSteer = steerCmd

    return {
        throttle = throttleCmd,
        brake = brakeCmd,
        steer = steerCmd,
        handbrake = handbrakeCmd,
        drift = false,
    }
end

-- ============================================================================
-- 4. Hook `Karts.Sim.step` (Zero-Latency PreSimulation Auto-Drive + Physics Boost)
-- ============================================================================
local OriginalSimStep = KartSimMod and KartSimMod.step
local OriginalSimTempGrip = KartSimMod and KartSimMod.tempGrip
local OriginalSimWarmSteer = KartSimMod and KartSimMod.warmSteer
local isInsideTopSimStep = false

if KartSimMod and type(OriginalSimTempGrip) == "function" then
    KartSimMod.tempGrip = function(tempVal, ...)
        if Config.PerfectTyreTemp then
            return 1.0
        end
        return withNormalIdentity(OriginalSimTempGrip, tempVal, ...)
    end
end

if KartSimMod and type(OriginalSimWarmSteer) == "function" then
    KartSimMod.warmSteer = function(simObj, ...)
        if Config.PerfectTyreTemp then
            if type(simObj) == "table" then
                simObj.warmSteerOn = 1
            end
            local bonus = (KartSimMod.WARM_STEER and KartSimMod.WARM_STEER.bonus) or 0.12
            return 1 + bonus
        end
        return withNormalIdentity(OriginalSimWarmSteer, simObj, ...)
    end
end

if KartSimMod and type(OriginalSimStep) == "function" then
    KartSimMod.step = function(simObj, dt, inputTbl, ...)
        local mySim = KartDriveMod and KartDriveMod.sim
        local isOwnSim = (simObj == mySim) or (type(simObj) == "table" and simObj.kart and simObj.kart:GetAttribute("Owner") == LocalPlayer.UserId)

        if isOwnSim and not isInsideTopSimStep then
            isInsideTopSimStep = true

            -- 1. Apply physics multipliers & tyre temp lock
            applySimStatMultipliers(simObj)

            -- 2. If Auto-Drive is enabled, compute optimal inputs and write directly into KartDrive.input (`inputTbl`)
            if Config.AutoDriveEnabled and type(inputTbl) == "table" then
                local okAuto, autoCmd = pcall(computeAutoDriveInputs, math.clamp(tonumber(dt) or 0.016, 0.004, 0.05))
                if okAuto and type(autoCmd) == "table" then
                    inputTbl.throttle = autoCmd.throttle
                    inputTbl.brake = autoCmd.brake
                    inputTbl.steer = autoCmd.steer
                    inputTbl.playerSteer = autoCmd.steer
                    inputTbl.handbrake = autoCmd.handbrake
                    inputTbl.drift = autoCmd.drift
                    inputTbl.rawThrottle = autoCmd.throttle
                    inputTbl.rawBrake = autoCmd.brake
                end
            end

            local okStep, errStep = pcall(withNormalIdentity, OriginalSimStep, simObj, dt, inputTbl, ...)

            -- 3. Post-Step Anti-Drift, World-Record Velocity Vectoring & Physical Track-Limits Wall
            pcall(function()
                local root = simObj and simObj.root
                if not (root and root.Parent and not root.Anchored) then
                    return
                end

                local cf = root.CFrame
                local lookVec = cf.LookVector
                local rightVec = cf.RightVector
                local upVec = cf.UpVector
                local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
                local flatRight = Vector3.new(rightVec.X, 0, rightVec.Z)
                if flatLook.Magnitude < 0.001 or flatRight.Magnitude < 0.001 then
                    return
                end
                flatLook = flatLook.Unit
                flatRight = flatRight.Unit

                local vel = root.AssemblyLinearVelocity
                local flatVel = Vector3.new(vel.X, 0, vel.Z)
                local horizSpeed = flatVel.Magnitude

                -- A) ANTI-DRIFT: Zero out lateral tyre slip and redirect kinetic energy into forward traction!
                if Config.AntiDriftEnabled or (Config.AutoDriveEnabled and Config.WorldRecordBot) then
                    if type(simObj.wheels) == "table" then
                        for _, w in ipairs(simObj.wheels) do
                            if type(w) == "table" then
                                w.sliding = false
                                w.slide = 0
                            end
                        end
                    end
                    simObj.sliding = false
                    simObj.drifting = false
                    simObj.driftInput = false

                    if horizSpeed > 1.5 then
                        local fwdSpd = flatVel:Dot(flatLook)
                        local latSpd = flatVel:Dot(flatRight)

                        if fwdSpd > 0 then
                            -- World-Record Vectoring: blend velocity vector directly toward the optimal racing line aim vector
                            if Config.AutoDriveEnabled and Config.WorldRecordBot and ActiveLineState.currentAimDir3D then
                                local aim3D = ActiveLineState.currentAimDir3D
                                local tan3D = ActiveLineState.currentTangent3D or aim3D
                                local desiredDir = (flatLook * 0.42 + aim3D * 0.38 + tan3D * 0.20)
                                if desiredDir.Magnitude > 0.001 then
                                    desiredDir = desiredDir.Unit
                                    -- Preserve 100% of horizontal kinetic energy along the corner arc (zero scrub loss!)
                                    local newFlatVel = desiredDir * horizSpeed
                                    vel = Vector3.new(newFlatVel.X, vel.Y, newFlatVel.Z)
                                    root.AssemblyLinearVelocity = vel
                                    simObj.vF = vel:Dot(lookVec)
                                end

                                -- Assist yaw rotation smoothly toward aim3D without any rear-end snap or spin
                                local sinYaw = flatLook.X * aim3D.Z - flatLook.Z * aim3D.X
                                local cosYaw = flatLook:Dot(aim3D)
                                local yawErr = math.atan2(sinYaw, cosYaw)
                                local angVel = root.AssemblyAngularVelocity
                                local curYawRate = angVel:Dot(upVec)
                                local targetYawRate = math.clamp(yawErr * 7.5, -3.4, 3.4)
                                local newYawRate = curYawRate + (targetYawRate - curYawRate) * 0.65
                                root.AssemblyAngularVelocity = angVel + upVec * (newYawRate - curYawRate)
                            else
                                -- Pure Anti-Drift (Manual or standard Auto-Drive): kill 92% of lateral slip and convert it to forward speed
                                local keepLat = latSpd * 0.08
                                local recoveredFwd = math.sqrt(math.max(0, horizSpeed * horizSpeed - keepLat * keepLat))
                                local newFlatVel = flatLook * recoveredFwd + flatRight * keepLat
                                vel = Vector3.new(newFlatVel.X, vel.Y, newFlatVel.Z)
                                root.AssemblyLinearVelocity = vel
                                simObj.vF = vel:Dot(lookVec)

                                -- Dampen excessive oversteer yaw rate
                                local angVel = root.AssemblyAngularVelocity
                                local curYawRate = angVel:Dot(upVec)
                                local maxAllowedYaw = 2.6
                                if math.abs(curYawRate) > maxAllowedYaw then
                                    local clampedYaw = math.clamp(curYawRate, -maxAllowedYaw, maxAllowedYaw)
                                    root.AssemblyAngularVelocity = angVel + upVec * (clampedYaw - curYawRate)
                                end
                            end
                        end
                    end
                end

                -- B) HARD PHYSICAL TRACK-LIMITS GUARD: Never let all 4 wheels cross the white line or touch Limits boxes!
                if Config.BypassTrackLimits and ActiveLineState.currentCenterPt2D then
                    local offset = ActiveLineState.offset
                    local posW = root.Position
                    local pos2D = Vector2.new(posW.X - offset.X, posW.Z - offset.Z)
                    local center2D = ActiveLineState.currentCenterPt2D
                    local deltaC = pos2D - center2D
                    local distFromCenter = deltaC.Magnitude
                    local halfW = ActiveLineState.currentHalfWidth or 14.5
                    local safeCorridor = math.max(3.5, halfW - 3.4)

                    if distFromCenter > safeCorridor and distFromCenter > 0.001 then
                        local outwardDir2D = deltaC.Unit
                        local outwardDir3D = Vector3.new(outwardDir2D.X, 0, outwardDir2D.Y)
                        local curVel = root.AssemblyLinearVelocity
                        local outwardVel = curVel:Dot(outwardDir3D)
                        local overshoot = distFromCenter - safeCorridor
                        local inwardPush = math.clamp(overshoot * 14.0, 2.0, 26.0)
                        if outwardVel > -inwardPush then
                            root.AssemblyLinearVelocity = curVel - outwardDir3D * (outwardVel + inwardPush)
                        end
                    end
                end
            end)

            isInsideTopSimStep = false
            if not okStep then
                error(errStep, 2)
            end
            return
        end

        return withNormalIdentity(OriginalSimStep, simObj, dt, inputTbl, ...)
    end
end

-- Kerb Tag Removal / Restore for NoKerbPenalty
local CachedKerbInstances = {}
local function updateKerbProtection()
    if Config.NoKerbPenalty then
        for _, inst in ipairs(CollectionService:GetTagged("Kerb")) do
            CachedKerbInstances[inst] = true
            pcall(function()
                CollectionService:RemoveTag(inst, "Kerb")
            end)
        end
    else
        for inst in pairs(CachedKerbInstances) do
            if inst and inst.Parent then
                pcall(function()
                    CollectionService:AddTag(inst, "Kerb")
                end)
            end
        end
        table.clear(CachedKerbInstances)
    end
end
updateKerbProtection()

table.insert(Connections, CollectionService:GetInstanceAddedSignal("Kerb"):Connect(function(inst)
    if Config.NoKerbPenalty and inst then
        CachedKerbInstances[inst] = true
        task.defer(function()
            if Config.NoKerbPenalty and inst and inst.Parent then
                pcall(function()
                    CollectionService:RemoveTag(inst, "Kerb")
                end)
            end
        end)
    end
end))

-- Pit Lane Speed Limit Bypass
local function updatePitLaneBypass()
    local _, trackModel = getCurrentMapAndTrack()
    local pitLane = trackModel and trackModel:FindFirstChild("Race") and trackModel.Race:FindFirstChild("PitLane")
    if pitLane then
        if Config.NoPitLimiter then
            if not pitLane:GetAttribute("OrigSpeedLimit") then
                pitLane:SetAttribute("OrigSpeedLimit", pitLane:GetAttribute("SpeedLimit") or 49.6)
            end
            pitLane:SetAttribute("SpeedLimit", 999)
        else
            local orig = pitLane:GetAttribute("OrigSpeedLimit")
            if orig then
                pitLane:SetAttribute("SpeedLimit", orig)
            end
        end
    end
end
updatePitLaneBypass()

-- ============================================================================
-- Track Limits / Lap Deleted ("VOLTA ANULADA") Complete Bypass
-- ============================================================================
local InputDeviceRemote = RaceRemotes and RaceRemotes:FindFirstChild("InputDevice")
local lastTrackLimitsSync = 0
local LapMomentMod = nil

pcall(function()
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local rc = ps and ps:FindFirstChild("RaceClient")
    if rc and rc:FindFirstChild("LapMoment") then
        LapMomentMod = requireSafe(rc.LapMoment)
    end
end)

local OriginalLapMomentShow = LapMomentMod and LapMomentMod.show
if LapMomentMod and type(OriginalLapMomentShow) == "function" then
    LapMomentMod.show = function(lapData, extra, ...)
        if Config.BypassTrackLimits and type(lapData) == "table" then
            lapData.valid = true
            lapData.soft = nil
        end
        return withNormalIdentity(OriginalLapMomentShow, lapData, extra, ...)
    end
end

local function disableInputReportConnections()
    if type(getconnections) ~= "function" then
        return
    end
    pcall(function()
        for _, conn in ipairs(getconnections(UserInputService.LastInputTypeChanged)) do
            local fn = conn.Function
            if type(fn) == "function" then
                local okInfo, src = pcall(debug.info, fn, "s")
                if okInfo and type(src) == "string" and string.find(src, "InputReport", 1, true) then
                    if type(conn.Disable) == "function" then
                        conn:Disable()
                    elseif type(conn.Disconnect) == "function" then
                        conn:Disconnect()
                    end
                end
            end
        end
    end)
end

local function enforceTrackLimitsBypass()
    if not Config.BypassTrackLimits then
        return
    end

    disableInputReportConnections()

    -- 1. Keep TouchInput = true on the server so the server disables Track Limits warnings & lap deletion!
    local now = os.clock()
    if InputDeviceRemote and (LocalPlayer:GetAttribute("TouchInput") ~= true or (now - lastTrackLimitsSync) > 1.5) then
        lastTrackLimitsSync = now
        pcall(function()
            InputDeviceRemote:FireServer(true)
        end)
    end

    -- 2. Clear client-side LapInvalid, TLWarnings, and TLPenalty attributes immediately
    if LocalPlayer:GetAttribute("LapInvalid") == true then
        pcall(function()
            LocalPlayer:SetAttribute("LapInvalid", false)
        end)
    end
    if (tonumber(LocalPlayer:GetAttribute("TLWarnings")) or 0) > 0 then
        pcall(function()
            LocalPlayer:SetAttribute("TLWarnings", 0)
        end)
    end
    if (tonumber(LocalPlayer:GetAttribute("TLPenalty")) or 0) > 0 then
        pcall(function()
            LocalPlayer:SetAttribute("TLPenalty", 0)
        end)
    end

    -- 3. Hide TrackLimitsMsg banner if it ever pops up
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local tlMsg = pg and pg:FindFirstChild("TrackLimitsMsg")
    if tlMsg and tlMsg:IsA("ScreenGui") and tlMsg.Enabled then
        tlMsg.Enabled = false
    end
end

enforceTrackLimitsBypass()

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("LapInvalid"):Connect(function()
    if Config.BypassTrackLimits and LocalPlayer:GetAttribute("LapInvalid") == true then
        pcall(function()
            LocalPlayer:SetAttribute("LapInvalid", false)
        end)
    end
end))

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("TouchInput"):Connect(function()
    if Config.BypassTrackLimits and LocalPlayer:GetAttribute("TouchInput") ~= true and InputDeviceRemote then
        pcall(function()
            InputDeviceRemote:FireServer(true)
        end)
    end
end))

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("TLWarnings"):Connect(function()
    if Config.BypassTrackLimits and (tonumber(LocalPlayer:GetAttribute("TLWarnings")) or 0) > 0 then
        pcall(function()
            LocalPlayer:SetAttribute("TLWarnings", 0)
        end)
    end
end))

-- ============================================================================
-- 5. 3D Target Apex Marker & Telemetry Visual
-- ============================================================================
local visualMarkerPart = nil
local visualBillboard = nil
local visualTextLabel = nil

local function ensureTargetMarker()
    if visualMarkerPart and visualMarkerPart.Parent then
        return
    end
    visualMarkerPart = Instance.new("Part")
    visualMarkerPart.Name = "YDX_KartApexTarget"
    visualMarkerPart.Shape = Enum.PartType.Ball
    visualMarkerPart.Material = Enum.Material.Neon
    visualMarkerPart.Size = Vector3.new(1.8, 1.8, 1.8)
    visualMarkerPart.Anchored = true
    visualMarkerPart.CanCollide = false
    visualMarkerPart.CanQuery = false
    visualMarkerPart.CanTouch = false
    visualMarkerPart.CastShadow = false
    visualMarkerPart.Transparency = 0.2
    visualMarkerPart.Color = Color3.fromRGB(50, 255, 130)
    visualMarkerPart.Parent = workspace

    visualBillboard = Instance.new("BillboardGui")
    visualBillboard.Name = "ApexInfo"
    visualBillboard.Size = UDim2.fromOffset(180, 44)
    visualBillboard.StudsOffset = Vector3.new(0, 2.5, 0)
    visualBillboard.AlwaysOnTop = true
    visualBillboard.Adornee = visualMarkerPart
    visualBillboard.Parent = visualMarkerPart

    visualTextLabel = Instance.new("TextLabel")
    visualTextLabel.BackgroundTransparency = 1
    visualTextLabel.Size = UDim2.fromScale(1, 1)
    visualTextLabel.Font = Enum.Font.Code
    visualTextLabel.TextSize = 14
    visualTextLabel.TextStrokeTransparency = 0.2
    visualTextLabel.TextColor3 = Color3.fromRGB(80, 255, 140)
    visualTextLabel.Text = "AUTO DRIVE"
    visualTextLabel.Parent = visualBillboard
end

local function hideTargetMarker()
    if visualMarkerPart then
        visualMarkerPart.Transparency = 1
    end
    if visualBillboard then
        visualBillboard.Enabled = false
    end
end

table.insert(Connections, RunService.RenderStepped:Connect(function()
    if Config.NoPitLimiter then
        updatePitLaneBypass()
    end
    if Config.BypassTrackLimits then
        enforceTrackLimitsBypass()
    end

    if not (Config.AutoDriveEnabled and Config.ShowTargetMarker and ActiveLineState.currentTargetWorld) then
        hideTargetMarker()
        return
    end

    ensureTargetMarker()
    visualMarkerPart.Position = ActiveLineState.currentTargetWorld
    visualMarkerPart.Transparency = 0.25
    visualBillboard.Enabled = true

    local col = ActiveLineState.isBraking and Color3.fromRGB(255, 75, 75) or Color3.fromRGB(55, 255, 130)
    visualMarkerPart.Color = col
    visualTextLabel.TextColor3 = col
    visualTextLabel.Text = string.format(
        "%s | %.0f / %.0f KM/H",
        ActiveLineState.isBraking and "BRAKE" or "APEX",
        ActiveLineState.currentSpeedKmh or 0,
        ActiveLineState.currentTargetSpeedKmh or 0
    )
end))

-- ============================================================================
-- 6. yDxHook UI Window (Octohook / ydxhooklib)
-- ============================================================================
local isInitializingUI = true
local library = nil

pcall(function()
    local libSrc = nil
    local urls = {
        "https://pastefy.app/hmlJxCKY/raw",
        "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/ydxhooklib.lua",
        "https://ydx-script-vault.pages.dev/ydxhooklib.lua",
    }
    for _, url in ipairs(urls) do
        local ok, res = pcall(function()
            return game:HttpGet(url)
        end)
        if ok and type(res) == "string" and #res > 1000 then
            libSrc = res
            break
        end
    end
    if not libSrc and type(readfile) == "function" and type(isfile) == "function" and isfile("ydxhooklib.lua") then
        libSrc = readfile("ydxhooklib.lua")
    end
    if libSrc then
        library = loadstring(libSrc)()
    end
end)

if library then
    library.cheatname = "yDxHook"
    library.gamename = "Kart Racing"
    library.fileext = ".json"
    library:init()

    local Window = library.NewWindow({
        title = "yDxHook | Kart Racing (Auto Drive)",
        size = UDim2.new(0, 560, 0, 440),
        position = UDim2.new(0, 260, 0, 120)
    })

    local MainTab = Window:AddTab("Auto Drive", 1)
    local BoostTab = Window:AddTab("Physics & Grip", 2)
    library:CreateSettingsTab(Window)

    local AutoSection = MainTab:AddSection("Optimal Racing Line AI", 1)
    local TuneSection = MainTab:AddSection("Cornering & Braking AI", 2)

    local autoDriveToggle = AutoSection:AddToggle({
        text = "Enable Auto Drive (Optimal Line)",
        flag = "kart_autodrive_enabled",
        state = Config.AutoDriveEnabled,
        callback = function(bool)
            Config.AutoDriveEnabled = bool
            if bool and Config.ShowGameDrivingLine then
                pcall(function()
                    LocalPlayer:SetAttribute("Setline", "FULL")
                end)
            end
            if not bool then
                ActiveLineState.currentTargetWorld = nil
                hideTargetMarker()
                if LocalPlayer:GetAttribute("KartAuto") ~= nil then
                    pcall(function() LocalPlayer:SetAttribute("KartAuto", nil) end)
                end
            end
            if not isInitializingUI then
                saveKartConfig()
            end
        end
    })

    autoDriveToggle:AddBind({
        text = "Auto Drive",
        flag = "kart_autodrive_bind",
        bind = Config.AutoDriveKey or Config.AutoDriveMouseBtn or Enum.KeyCode.G,
        mode = "toggle",
        keycallback = function(newBind)
            if typeof(newBind) == "EnumItem" then
                if newBind.EnumType == Enum.KeyCode then
                    Config.AutoDriveKey = newBind
                    Config.AutoDriveMouseBtn = nil
                elseif newBind.EnumType == Enum.UserInputType then
                    Config.AutoDriveKey = nil
                    Config.AutoDriveMouseBtn = newBind
                end
            elseif newBind == "none" then
                Config.AutoDriveKey = nil
                Config.AutoDriveMouseBtn = nil
            end
            if not isInitializingUI then
                saveKartConfig()
            end
        end,
        callback = function(bool)
            if isInitializingUI then return end
            if autoDriveToggle.state ~= bool then
                autoDriveToggle:SetState(bool)
            end
        end
    })

    AutoSection:AddToggle({
        text = "World Record Bot Mode (Max Pace)",
        flag = "kart_world_record_bot",
        state = Config.WorldRecordBot,
        callback = function(bool)
            Config.WorldRecordBot = bool
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    AutoSection:AddToggle({
        text = "Auto Overtake Karts",
        flag = "kart_auto_overtake",
        state = Config.OvertakeEnabled,
        callback = function(bool)
            Config.OvertakeEnabled = bool
            if not isInitializingUI then saveKartConfig() end
        end
    })

    AutoSection:AddToggle({
        text = "Auto Gear Shift (Manual)",
        flag = "kart_auto_shift",
        state = Config.AutoShiftEnabled,
        callback = function(bool)
            Config.AutoShiftEnabled = bool
            if not isInitializingUI then saveKartConfig() end
        end
    })

    AutoSection:AddToggle({
        text = "Auto NOS (Drag / Straights)",
        flag = "kart_auto_nos",
        state = Config.AutoNosEnabled,
        callback = function(bool)
            Config.AutoNosEnabled = bool
            if not isInitializingUI then saveKartConfig() end
        end
    })

    AutoSection:AddToggle({
        text = "Auto Stuck Recovery",
        flag = "kart_auto_recover",
        state = Config.AutoRecoverEnabled,
        callback = function(bool)
            Config.AutoRecoverEnabled = bool
            if not isInitializingUI then saveKartConfig() end
        end
    })

    AutoSection:AddToggle({
        text = "Show 3D Apex Target Marker",
        flag = "kart_show_target_marker",
        state = Config.ShowTargetMarker,
        callback = function(bool)
            Config.ShowTargetMarker = bool
            if not bool then hideTargetMarker() end
            if not isInitializingUI then saveKartConfig() end
        end
    })

    TuneSection:AddSlider({
        text = "Corner Entry Speed",
        flag = "kart_corner_aggr",
        suffix = "%",
        min = 80,
        max = 160,
        increment = 1,
        value = Config.CornerAggrPct,
        callback = function(val)
            Config.CornerAggrPct = math.clamp(tonumber(val) or 115, 80, 160)
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    TuneSection:AddSlider({
        text = "Late Braking Aggression",
        flag = "kart_brake_late",
        suffix = "%",
        min = 80,
        max = 160,
        increment = 1,
        value = Config.BrakeLatePct,
        callback = function(val)
            Config.BrakeLatePct = math.clamp(tonumber(val) or 115, 80, 160)
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    TuneSection:AddSlider({
        text = "Apex Lookahead Distance",
        flag = "kart_lookahead_scale",
        suffix = "%",
        min = 50,
        max = 150,
        increment = 1,
        value = Config.LookaheadScale,
        callback = function(val)
            Config.LookaheadScale = math.clamp(tonumber(val) or 100, 50, 150)
            if not isInitializingUI then saveKartConfig() end
        end
    })

    TuneSection:AddSlider({
        text = "Steering Sharpness",
        flag = "kart_steer_sharpness",
        suffix = "%",
        min = 60,
        max = 180,
        increment = 1,
        value = Config.SteerSharpness,
        callback = function(val)
            Config.SteerSharpness = math.clamp(tonumber(val) or 115, 60, 180)
            if not isInitializingUI then saveKartConfig() end
        end
    })

    -- Tab 2: Physics & Grip Boosters
    local GripSection = BoostTab:AddSection("Corner Grip & Tyre Exploits", 1)
    local SpeedSection = BoostTab:AddSection("Engine & Brake Multipliers", 2)

    GripSection:AddToggle({
        text = "Anti-Drift (Zero Lateral Slide)",
        flag = "kart_antidrift_enabled",
        state = Config.AntiDriftEnabled,
        callback = function(bool)
            Config.AntiDriftEnabled = bool
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "Enable Corner Grip Boost",
        flag = "kart_grip_boost_enabled",
        state = Config.GripBoostEnabled,
        callback = function(bool)
            Config.GripBoostEnabled = bool
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddSlider({
        text = "Grip Multiplier",
        flag = "kart_grip_mul",
        suffix = "x",
        min = 1.0,
        max = 3.0,
        increment = 0.05,
        value = Config.GripMultiplier,
        callback = function(val)
            Config.GripMultiplier = math.clamp(tonumber(val) or 1.35, 1.0, 3.0)
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "Instant Optimal Tyre Temp (81C)",
        flag = "kart_perfect_tyre_temp",
        state = Config.PerfectTyreTemp,
        callback = function(bool)
            Config.PerfectTyreTemp = bool
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "No Off-Road / Grass Slowdown",
        flag = "kart_no_offroad",
        state = Config.NoOffroadSlowdown,
        callback = function(bool)
            Config.NoOffroadSlowdown = bool
            applySurfaceOverrides()
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "No Kerb Bounce / Slowdown",
        flag = "kart_no_kerb_penalty",
        state = Config.NoKerbPenalty,
        callback = function(bool)
            Config.NoKerbPenalty = bool
            updateKerbProtection()
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "Bypass Pit Lane Speed Limiter",
        flag = "kart_no_pit_limiter",
        state = Config.NoPitLimiter,
        callback = function(bool)
            Config.NoPitLimiter = bool
            updatePitLaneBypass()
            if not isInitializingUI then saveKartConfig() end
        end
    })

    GripSection:AddToggle({
        text = "Bypass Track Limits (No Lap Deleted)",
        flag = "kart_bypass_track_limits",
        state = Config.BypassTrackLimits,
        callback = function(bool)
            Config.BypassTrackLimits = bool
            if bool then
                enforceTrackLimitsBypass()
            elseif InputDeviceRemote then
                pcall(function()
                    InputDeviceRemote:FireServer(false)
                end)
            end
            if not isInitializingUI then saveKartConfig() end
        end
    })

    SpeedSection:AddToggle({
        text = "Enable Speed / Accel / Brake Boost",
        flag = "kart_speed_boost_enabled",
        state = Config.SpeedBoostEnabled,
        callback = function(bool)
            Config.SpeedBoostEnabled = bool
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    SpeedSection:AddSlider({
        text = "Top Speed Multiplier",
        flag = "kart_topspeed_mul",
        suffix = "x",
        min = 1.0,
        max = 2.0,
        increment = 0.05,
        value = Config.TopSpeedMultiplier,
        callback = function(val)
            Config.TopSpeedMultiplier = math.clamp(tonumber(val) or 1.15, 1.0, 2.0)
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    SpeedSection:AddSlider({
        text = "Acceleration Multiplier",
        flag = "kart_accel_mul",
        suffix = "x",
        min = 1.0,
        max = 2.5,
        increment = 0.05,
        value = Config.AccelMultiplier,
        callback = function(val)
            Config.AccelMultiplier = math.clamp(tonumber(val) or 1.25, 1.0, 2.5)
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    SpeedSection:AddSlider({
        text = "Brake Power Multiplier",
        flag = "kart_brake_mul",
        suffix = "x",
        min = 1.0,
        max = 2.5,
        increment = 0.05,
        value = Config.BrakeMultiplier,
        callback = function(val)
            Config.BrakeMultiplier = math.clamp(tonumber(val) or 1.25, 1.0, 2.5)
            if KartDriveMod and KartDriveMod.sim then
                applySimStatMultipliers(KartDriveMod.sim)
            end
            ActiveLineState.profileKey = nil
            if not isInitializingUI then saveKartConfig() end
        end
    })

    pcall(function()
        AutoSection:UpdateOptions()
        TuneSection:UpdateOptions()
        MainTab:UpdateSections()
        GripSection:UpdateOptions()
        SpeedSection:UpdateOptions()
        BoostTab:UpdateSections()
    end)

    table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.RightShift then
            if library and type(library.SetOpen) == "function" then
                library:SetOpen(not library.open)
            end
        end
    end))
end

isInitializingUI = false

-- ============================================================================
-- Cleanup Handler
-- ============================================================================
_G.YDX_KartAutoDriveCleanup = function()
    _G.__YDX_KartAutoDriveToken = nil
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)

    if KartSimMod then
        if OriginalSimStep then KartSimMod.step = OriginalSimStep end
        if OriginalSimTempGrip then KartSimMod.tempGrip = OriginalSimTempGrip end
        if OriginalSimWarmSteer then KartSimMod.warmSteer = OriginalSimWarmSteer end
    end

    if LapMomentMod and OriginalLapMomentShow then
        LapMomentMod.show = OriginalLapMomentShow
    end

    if KartConfigMod and type(KartConfigMod.SURFACE) == "table" then
        for mat, orig in pairs(OrigSurfaces) do
            if type(KartConfigMod.SURFACE[mat]) == "table" then
                KartConfigMod.SURFACE[mat].grip = orig.grip
                KartConfigMod.SURFACE[mat].drag = orig.drag
            end
        end
    end

    for inst in pairs(CachedKerbInstances) do
        if inst and inst.Parent then
            pcall(function() CollectionService:AddTag(inst, "Kerb") end)
        end
    end
    table.clear(CachedKerbInstances)

    if KartDriveMod and KartDriveMod.sim then
        local base = BaseSimStatsCache[KartDriveMod.sim]
        if base and type(KartDriveMod.sim.stats) == "table" then
            for k, v in pairs(base) do
                KartDriveMod.sim.stats[k] = v
            end
        end
    end

    if visualMarkerPart then
        pcall(function() visualMarkerPart:Destroy() end)
        visualMarkerPart = nil
    end

    if library and type(library.Unload) == "function" then
        pcall(function() library:Unload() end)
    end
end

print("[yDxHook | Kart Racing] Pro Auto Drive + Optimal Racing Line Loaded!")
