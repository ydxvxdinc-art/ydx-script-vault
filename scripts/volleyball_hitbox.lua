-- ============================================================================
-- Volleyball Legends - True Ball Hitbox Expander + Lead Feet + Jump-Snap ShiftLock
-- ============================================================================
-- Features:
--   1. True Ball Hitbox Sphere (100% Real Edge):
--      - Expands the Ball's physical queryable sphere to the exact stud reach
--        you choose, while locking your character's move probe to the center
--        so the visual sphere edge is 100% the real maximum hit boundary.
--      - Changes color from CYAN -> BRIGHT GREEN the instant you are in range!
--   2. Lead Feet (Bindable Instant Air-Slam + Native Shockwave & Sound Effects):
--      - Press [X] (or click the Keybind button in the HUD to bind ANY key or
--        mouse button!) while in the air to slam straight down to the court
--        with the exact Lead Feet downward pull, shockwave/impact VFX, camera
--        shake, flash, and Lead Feet sound!
--   3. Free ShiftLock + Instant Jump Snap (Bindable ON / OFF):
--      - When ON: While ShiftLock (Trava Shift) is active on the ground, your
--        camera stays locked to the mouse as usual, but your character does NOT
--        follow the mouse (walks/turns freely toward WASD as if ShiftLock were
--        disabled). Then, the exact instant you JUMP with ShiftLock active,
--        your character snaps 100% instantaneously to face where your mouse/
--        camera is pointing!
--
-- Controls:
--   [RightShift] : Show / Hide Menu
--   [H]          : Toggle Hitbox Expander ON / OFF
--   [V]          : Toggle Visual Ball Sphere ON / OFF
--   [X] (Default): Trigger Lead Feet (when in the air) - Click button to rebind!
--   [Z] (Default): Toggle Free ShiftLock + Jump Snap ON / OFF - Click button to rebind!
--   [- / +]      : Adjust Exact Max Hit Range (in studs)
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Clean up previous execution if re-run
if _G.YDX_VBL_HitboxCleanup then
    pcall(_G.YDX_VBL_HitboxCleanup)
end

local scriptRunToken = tostring(os.clock()) .. "_" .. tostring(math.random(100000, 999999))
_G.__YDX_VBL_HitboxToken = scriptRunToken

local httpRequest = (syn and syn.request)
    or (http and http.request)
    or http_request
    or (fluxus and fluxus.request)
    or request

local P2P_RELAYS = {
    "https://ntfy.sh",
    "https://ntfy.envs.net",
    "https://ntfy.adminforge.de",
    "https://ntfy.hostux.net"
}
local rawJobId = tostring(game.JobId ~= "" and game.JobId or ("place_" .. tostring(game.PlaceId))):gsub("[^%w]", "")
local P2P_LEADFEET_TOPIC = "vbl_lf_p2p_v1_" .. rawJobId:sub(1, 24)
local P2P_LEADFEET_URL = P2P_RELAYS[1] .. "/" .. P2P_LEADFEET_TOPIC
local handleIncomingVisualP2P = nil
local hasActiveVisualPeers = false

-- Safe thread identity wrapper (prevents RobloxScript require errors)
local getIdentity = getthreadidentity or getidentity or getthreadcontext
local setIdentity = setthreadidentity or setidentity or setthreadcontext

local function withNormalIdentity(fn, ...)
    if setIdentity and getIdentity then
        local okId, oldId = pcall(getIdentity)
        if okId and oldId then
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
    return withNormalIdentity(require, mod)
end

-- ============================================================================
-- Configuration & State
-- ============================================================================
local Config = {
    Enabled = true,
    --Diameter of the Ball Sphere in studs (Radius = Diameter / 2).
    SphereDiameter = 22.0,     -- Adjustable from 4 to 60 studs (Radius = 2 to 30 studs)
    TrueSphereMode = true,     -- TRUE: Only hits when your character is inside the visible Ball Sphere (100% accurate visual!)
    ShowBallVisual = true,     -- Translucent sphere around the ball (turns GREEN when you are inside hit range!)
    BallSphereVisibility = 0.25, -- 1 = 100% Solid (Transparency 0), 0 = Invisible (Transparency 1)
    ShowMoveHitbox = false,    -- Game._DebugHitboxes
    BypassCanInteract = true,  -- Hooks Physics.canInteract within the sphere radius

    -- Visuals: Ball Trajectory Prediction & Player Body Aim Lines
    BallPredictionEnabled = true,       -- Smooth gradient trajectory arc + landing ring
    BallLandingRingEnabled = true,      -- The ring showing where the ball will land (toggle independently)
    HeadLookDirectionEnabled = false,   -- Straight line showing where each player's whole body is aiming
    HeadLookLineLength = 22.0,          -- Length in studs of the body aim line
    HeadLookLineVisibility = 0.85,      -- 1 = 100% Solid (Transparency 0), 0 = Invisible (Transparency 1)
    HeadLookLineThickness = 0.18,       -- Width in studs of the body aim line

    -- Lead Feet configuration (Exact values from ReplicatedStorage.Content.Ability.LeadFeet)
    LeadFeetEnabled = true,
    LeadFeetKey = Enum.KeyCode.X,       -- Default keybind: X (rebindable in UI to any KeyCode or MouseButton)
    LeadFeetMouseBtn = nil,             -- Optional Enum.UserInputType (e.g. MouseButton4 / MouseButton5 / MouseButton3)
    LeadFeetAcceleration = -10000,      -- Exact LeadFeet Metadata.Acceleration = -10000
    LeadFeetTerminalVelocity = -300,    -- Exact LeadFeet Metadata.TerminalVelocity = -300
    LeadFeetDuration = 2.0,             -- Exact LeadFeet Metadata.Duration = 2
    LeadFeetCooldown = 0.20,            -- Minimum seconds between Lead Feet uses

    -- Free ShiftLock + Instant Jump Snap configuration
    FreeShiftLockEnabled = false,       -- Toggleable ON / OFF via HUD button or keybind
    FreeShiftLockKey = Enum.KeyCode.Z,  -- Default keybind: Z (rebindable in UI to any KeyCode or MouseButton)
    FreeShiftLockMouseBtn = nil,        -- Optional Enum.UserInputType

    -- Hitbox Reach Step Binds (+0.5 / -0.5 studs without opening menu)
    ReachUpKey = Enum.KeyCode.Equals,
    ReachUpMouseBtn = nil,
    ReachDownKey = Enum.KeyCode.Minus,
    ReachDownMouseBtn = nil,

    -- Spike / Serve Power Booster (0 to 100%)
    SpikePowerEnabled = false,
    SpikePowerValue = 100,

    -- Inf TSH Bar (Always keeps Timeskip Shoyo / Charge Special bar at 100% max regardless of direction changes or stops)
    InfTSHBarEnabled = false,

    -- Inf Ronin Katana (Always keeps Ronin / Samurai Katana bar at 100% max charge and gives 100% charged Katana Spikes)
    InfRoninKatanaEnabled = false,

    -- Visual Profile Spoofer (Custom Name, Winstreak, Rank, Level)
    CustomNameEnabled = true,
    CustomNameValue = "yDxHook",
    CustomStreakEnabled = false,
    CustomStreakValue = "999",
    CustomRankEnabled = false,
    CustomRankValue = "Ultimate Champion",
    CustomLevelEnabled = false,
    CustomLevelValue = "999",

    -- Apply custom name everywhere: chat, point/kill banners, replays, MVP
    CustomNameEverywhere = true,
    -- Ranked banner: oscillating wins/losses (W 300-500, L 100-200)
    CustomRankStatsEnabled = true,
    RankWinsMin = 300,
    RankWinsMax = 500,
    RankLossesMin = 100,
    RankLossesMax = 200,
    RankStatsUpdateEvery = 3, -- seconds between oscillations

    -- Saved HUD position & visibility
    MenuVisible = true,
    PosXScale = 1,
    PosXOffset = -262,
    PosYScale = 0,
    PosYOffset = 80,
}

local CONFIG_SAVE_FILE = "ydx_vbl_hitbox_config.json"

local function saveHitboxConfig()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        local payload = {
            Enabled = Config.Enabled,
            SphereDiameter = Config.SphereDiameter,
            TrueSphereMode = Config.TrueSphereMode,
            ShowBallVisual = Config.ShowBallVisual,
            BallSphereVisibility = Config.BallSphereVisibility,
            ShowMoveHitbox = Config.ShowMoveHitbox,
            BypassCanInteract = Config.BypassCanInteract,
            BallPredictionEnabled = Config.BallPredictionEnabled,
            BallLandingRingEnabled = Config.BallLandingRingEnabled,
            HeadLookDirectionEnabled = Config.HeadLookDirectionEnabled,
            HeadLookLineLength = Config.HeadLookLineLength,
            HeadLookLineVisibility = Config.HeadLookLineVisibility,
            HeadLookLineThickness = Config.HeadLookLineThickness,
            LeadFeetEnabled = Config.LeadFeetEnabled,
            LeadFeetKeyName = Config.LeadFeetKey and Config.LeadFeetKey.Name or nil,
            LeadFeetMouseBtnName = Config.LeadFeetMouseBtn and Config.LeadFeetMouseBtn.Name or nil,
            LeadFeetTerminalVelocity = Config.LeadFeetTerminalVelocity,
            FreeShiftLockEnabled = Config.FreeShiftLockEnabled,
            FreeShiftLockKeyName = Config.FreeShiftLockKey and Config.FreeShiftLockKey.Name or nil,
            FreeShiftLockMouseBtnName = Config.FreeShiftLockMouseBtn and Config.FreeShiftLockMouseBtn.Name or nil,
            ReachUpKeyName = Config.ReachUpKey and Config.ReachUpKey.Name or nil,
            ReachUpMouseBtnName = Config.ReachUpMouseBtn and Config.ReachUpMouseBtn.Name or nil,
            ReachDownKeyName = Config.ReachDownKey and Config.ReachDownKey.Name or nil,
            ReachDownMouseBtnName = Config.ReachDownMouseBtn and Config.ReachDownMouseBtn.Name or nil,
            SpikePowerEnabled = Config.SpikePowerEnabled,
            SpikePowerValue = Config.SpikePowerValue,
            InfTSHBarEnabled = Config.InfTSHBarEnabled,
            InfRoninKatanaEnabled = Config.InfRoninKatanaEnabled,
            CustomNameEnabled = Config.CustomNameEnabled,
            CustomNameValue = Config.CustomNameValue,
            CustomStreakEnabled = Config.CustomStreakEnabled,
            CustomStreakValue = Config.CustomStreakValue,
            CustomRankEnabled = Config.CustomRankEnabled,
            CustomRankValue = Config.CustomRankValue,
            CustomLevelEnabled = Config.CustomLevelEnabled,
            CustomLevelValue = Config.CustomLevelValue,
            CustomNameEverywhere = Config.CustomNameEverywhere,
            CustomRankStatsEnabled = Config.CustomRankStatsEnabled,
            RankWinsMin = Config.RankWinsMin,
            RankWinsMax = Config.RankWinsMax,
            RankLossesMin = Config.RankLossesMin,
            RankLossesMax = Config.RankLossesMax,
            MenuVisible = Config.MenuVisible,
            PosXScale = Config.PosXScale,
            PosXOffset = Config.PosXOffset,
            PosYScale = Config.PosYScale,
            PosYOffset = Config.PosYOffset,
        }
        writefile(CONFIG_SAVE_FILE, HttpService:JSONEncode(payload))
    end)
end

local function loadHitboxConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    pcall(function()
        if not isfile(CONFIG_SAVE_FILE) then
            return
        end
        local raw = readfile(CONFIG_SAVE_FILE)
        if type(raw) ~= "string" or raw == "" then
            return
        end
        local data = HttpService:JSONDecode(raw)
        if type(data) ~= "table" then
            return
        end

        if type(data.Enabled) == "boolean" then Config.Enabled = data.Enabled end
        if type(data.SphereDiameter) == "number" then Config.SphereDiameter = math.clamp(data.SphereDiameter, 4.0, 60.0) end
        Config.TrueSphereMode = true
        if type(data.ShowBallVisual) == "boolean" then Config.ShowBallVisual = data.ShowBallVisual end
        if type(data.BallSphereVisibility) == "number" then Config.BallSphereVisibility = math.clamp(data.BallSphereVisibility, 0, 1) end
        if type(data.ShowMoveHitbox) == "boolean" then Config.ShowMoveHitbox = data.ShowMoveHitbox end
        Config.BypassCanInteract = true
        if type(data.BallPredictionEnabled) == "boolean" then Config.BallPredictionEnabled = data.BallPredictionEnabled end
        if type(data.BallLandingRingEnabled) == "boolean" then Config.BallLandingRingEnabled = data.BallLandingRingEnabled end
        if type(data.HeadLookDirectionEnabled) == "boolean" then Config.HeadLookDirectionEnabled = data.HeadLookDirectionEnabled end
        if type(data.HeadLookLineLength) == "number" then Config.HeadLookLineLength = math.clamp(data.HeadLookLineLength, 6.0, 50.0) end
        if type(data.HeadLookLineVisibility) == "number" then Config.HeadLookLineVisibility = math.clamp(data.HeadLookLineVisibility, 0, 1) end
        if type(data.HeadLookLineThickness) == "number" then Config.HeadLookLineThickness = math.clamp(data.HeadLookLineThickness, 0.04, 1.0) end
        if type(data.LeadFeetEnabled) == "boolean" then Config.LeadFeetEnabled = data.LeadFeetEnabled end
        if type(data.LeadFeetTerminalVelocity) == "number" then Config.LeadFeetTerminalVelocity = -math.clamp(math.abs(data.LeadFeetTerminalVelocity), 100, 600) end
        if type(data.FreeShiftLockEnabled) == "boolean" then Config.FreeShiftLockEnabled = data.FreeShiftLockEnabled end
        if type(data.SpikePowerEnabled) == "boolean" then Config.SpikePowerEnabled = data.SpikePowerEnabled end
        if type(data.SpikePowerValue) == "number" then Config.SpikePowerValue = math.clamp(data.SpikePowerValue, 0, 100) end
        if type(data.InfTSHBarEnabled) == "boolean" then Config.InfTSHBarEnabled = data.InfTSHBarEnabled end
        if type(data.InfRoninKatanaEnabled) == "boolean" then Config.InfRoninKatanaEnabled = data.InfRoninKatanaEnabled end
        -- Custom name is ON by default in this build so banners/chat show the
        -- configured name immediately; an old saved config must not re-disable it.
        Config.CustomNameEnabled = true
        if type(data.CustomNameValue) == "string" and data.CustomNameValue ~= "" then Config.CustomNameValue = data.CustomNameValue end
        if type(data.CustomStreakEnabled) == "boolean" then Config.CustomStreakEnabled = data.CustomStreakEnabled end
        if type(data.CustomStreakValue) == "string" and data.CustomStreakValue ~= "" then Config.CustomStreakValue = data.CustomStreakValue end
        if type(data.CustomRankEnabled) == "boolean" then Config.CustomRankEnabled = data.CustomRankEnabled end
        if type(data.CustomRankValue) == "string" and data.CustomRankValue ~= "" then Config.CustomRankValue = data.CustomRankValue end
        if type(data.CustomLevelEnabled) == "boolean" then Config.CustomLevelEnabled = data.CustomLevelEnabled end
        if type(data.CustomLevelValue) == "string" and data.CustomLevelValue ~= "" then Config.CustomLevelValue = data.CustomLevelValue end
        if type(data.CustomNameEverywhere) == "boolean" then Config.CustomNameEverywhere = data.CustomNameEverywhere end
        if type(data.CustomRankStatsEnabled) == "boolean" then Config.CustomRankStatsEnabled = data.CustomRankStatsEnabled end
        if tonumber(data.RankWinsMin) then Config.RankWinsMin = math.floor(tonumber(data.RankWinsMin)) end
        if tonumber(data.RankWinsMax) then Config.RankWinsMax = math.floor(tonumber(data.RankWinsMax)) end
        if tonumber(data.RankLossesMin) then Config.RankLossesMin = math.floor(tonumber(data.RankLossesMin)) end
        if tonumber(data.RankLossesMax) then Config.RankLossesMax = math.floor(tonumber(data.RankLossesMax)) end
        if type(data.MenuVisible) == "boolean" then Config.MenuVisible = data.MenuVisible end
        if type(data.PosXScale) == "number" then Config.PosXScale = data.PosXScale end
        if type(data.PosXOffset) == "number" then Config.PosXOffset = data.PosXOffset end
        if type(data.PosYScale) == "number" then Config.PosYScale = data.PosYScale end
        if type(data.PosYOffset) == "number" then Config.PosYOffset = data.PosYOffset end

        if type(data.LeadFeetKeyName) == "string" and Enum.KeyCode[data.LeadFeetKeyName] then
            Config.LeadFeetKey = Enum.KeyCode[data.LeadFeetKeyName]
            Config.LeadFeetMouseBtn = nil
        elseif type(data.LeadFeetMouseBtnName) == "string" and Enum.UserInputType[data.LeadFeetMouseBtnName] then
            Config.LeadFeetKey = nil
            Config.LeadFeetMouseBtn = Enum.UserInputType[data.LeadFeetMouseBtnName]
        end

        if type(data.FreeShiftLockKeyName) == "string" and Enum.KeyCode[data.FreeShiftLockKeyName] then
            Config.FreeShiftLockKey = Enum.KeyCode[data.FreeShiftLockKeyName]
            Config.FreeShiftLockMouseBtn = nil
        elseif type(data.FreeShiftLockMouseBtnName) == "string" and Enum.UserInputType[data.FreeShiftLockMouseBtnName] then
            Config.FreeShiftLockKey = nil
            Config.FreeShiftLockMouseBtn = Enum.UserInputType[data.FreeShiftLockMouseBtnName]
        end

        if type(data.ReachUpKeyName) == "string" and Enum.KeyCode[data.ReachUpKeyName] then
            Config.ReachUpKey = Enum.KeyCode[data.ReachUpKeyName]
            Config.ReachUpMouseBtn = nil
        elseif type(data.ReachUpMouseBtnName) == "string" and Enum.UserInputType[data.ReachUpMouseBtnName] then
            Config.ReachUpKey = nil
            Config.ReachUpMouseBtn = Enum.UserInputType[data.ReachUpMouseBtnName]
        end

        if type(data.ReachDownKeyName) == "string" and Enum.KeyCode[data.ReachDownKeyName] then
            Config.ReachDownKey = Enum.KeyCode[data.ReachDownKeyName]
            Config.ReachDownMouseBtn = nil
        elseif type(data.ReachDownMouseBtnName) == "string" and Enum.UserInputType[data.ReachDownMouseBtnName] then
            Config.ReachDownKey = nil
            Config.ReachDownMouseBtn = Enum.UserInputType[data.ReachDownMouseBtnName]
        end
    end)
end

loadHitboxConfig()
_G.YDX_VBL_HitboxConfig = Config

local Connections = {}
local BallExpanderParts = {} -- [Model] = BasePart

-- ============================================================================
-- 1. Load Game Modules Safely
-- ============================================================================
local HitboxMod = nil
local PhysicsMod = nil
local GameConfig = nil
local ClientHitboxMod = nil
local StyleSpecialMod = nil
local JumpMod = nil
local JumpPhysicsMod = nil
local JumpValidationMod = nil
local HandlersMod = nil
local GameControllerMod = nil
local MouseLockControllerMod = nil
local BallControllerMod = nil
local SpecialControllerMod = nil
local SpecialMoveMod = nil
local SamuraiUtilityMod = nil
local SamuraiCustomUXMod = nil
local BallClassMod = nil
local KnitMod = nil
local SoundTool = nil
local EffectMod = nil
local AbilityMod = nil
local FlashMod = nil
local StateMod = nil
local OrchestratorMod = nil
local DoMoveGameMod = nil
local RegistryDoMoveMod = nil
local RegistryTossMod = nil
local InterfaceControllerMod = nil
local ComponentsMod = nil
local WiringMod = nil
local BallServiceMod = nil
local GameServiceMod = nil
local UserGameSettings = nil

pcall(function()
    UserGameSettings = UserSettings():GetService("UserGameSettings")
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Tools") and ReplicatedStorage.Tools:FindFirstChild("Hitbox") then
        HitboxMod = requireSafe(ReplicatedStorage.Tools.Hitbox)
    end
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Common") then
        if ReplicatedStorage.Common:FindFirstChild("Physics") then
            PhysicsMod = requireSafe(ReplicatedStorage.Common.Physics)
        end
        if ReplicatedStorage.Common:FindFirstChild("State") then
            StateMod = requireSafe(ReplicatedStorage.Common.State)
        end
    end
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Configuration") and ReplicatedStorage.Configuration:FindFirstChild("Game") then
        GameConfig = requireSafe(ReplicatedStorage.Configuration.Game)
    end
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Tools") and ReplicatedStorage.Tools:FindFirstChild("Sound") then
        SoundTool = requireSafe(ReplicatedStorage.Tools.Sound)
    end
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Content") then
        if ReplicatedStorage.Content:FindFirstChild("Effect") then
            EffectMod = requireSafe(ReplicatedStorage.Content.Effect)
        end
        if ReplicatedStorage.Content:FindFirstChild("Ability") then
            AbilityMod = requireSafe(ReplicatedStorage.Content.Ability)
        end
        local specialFolder = ReplicatedStorage.Content:FindFirstChild("Special")
        local samuraiSpec = specialFolder and specialFolder:FindFirstChild("Samurai")
        if samuraiSpec and samuraiSpec:FindFirstChild("Utility") then
            SamuraiUtilityMod = requireSafe(samuraiSpec.Utility)
        end
        local styleFolder = ReplicatedStorage.Content:FindFirstChild("Style")
        local samuraiStyle = styleFolder and styleFolder:FindFirstChild("Samurai")
        local samuraiStyleSpec = samuraiStyle and samuraiStyle:FindFirstChild("Special")
        if samuraiStyleSpec and samuraiStyleSpec:FindFirstChild("CustomUX") then
            SamuraiCustomUXMod = requireSafe(samuraiStyleSpec.CustomUX)
        end
    end
end)

pcall(function()
    if ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Knit") then
        KnitMod = requireSafe(ReplicatedStorage.Packages.Knit)
        if KnitMod and type(KnitMod.GetController) == "function" then
            local okGC, gcCtrl = pcall(withNormalIdentity, KnitMod.GetController, "GameController")
            if okGC and gcCtrl then
                GameControllerMod = gcCtrl
            end
            local okML, mlCtrl = pcall(withNormalIdentity, KnitMod.GetController, "MouseLockController")
            if okML and mlCtrl then
                MouseLockControllerMod = mlCtrl
            end
            local okBC, bcCtrl = pcall(withNormalIdentity, KnitMod.GetController, "BallController")
            if okBC and bcCtrl then
                BallControllerMod = bcCtrl
            end
            local okIC, icCtrl = pcall(withNormalIdentity, KnitMod.GetController, "InterfaceController")
            if okIC and icCtrl then
                InterfaceControllerMod = icCtrl
            end
            local okSC, scCtrl = pcall(withNormalIdentity, KnitMod.GetController, "SpecialController")
            if okSC and scCtrl then
                SpecialControllerMod = scCtrl
            end
        end
        if KnitMod and type(KnitMod.GetService) == "function" then
            local okBS, bsSvc = pcall(withNormalIdentity, KnitMod.GetService, "BallService")
            if okBS and bsSvc then
                BallServiceMod = bsSvc
            end
            local okGS, gsSvc = pcall(withNormalIdentity, KnitMod.GetService, "GameService")
            if okGS and gsSvc then
                GameServiceMod = gsSvc
            end
        end
    end
end)

pcall(function()
    local bcFolder = ReplicatedFirst:FindFirstChild("Controllers")
        and ReplicatedFirst.Controllers:FindFirstChild("BallController")
    if bcFolder and bcFolder:FindFirstChild("Ball") then
        BallClassMod = requireSafe(bcFolder.Ball)
    end
    local scFolder = ReplicatedFirst:FindFirstChild("Controllers")
        and ReplicatedFirst.Controllers:FindFirstChild("SpecialController")
    if scFolder and scFolder:FindFirstChild("Move") then
        SpecialMoveMod = requireSafe(scFolder.Move)
    end
end)

pcall(function()
    if ReplicatedFirst:FindFirstChild("Components") and ReplicatedFirst.Components:FindFirstChild("Flash") then
        FlashMod = requireSafe(ReplicatedFirst.Components.Flash)
    end
    local uiFolder = ReplicatedFirst:FindFirstChild("UI")
    local screensFolder = uiFolder and uiFolder:FindFirstChild("Screens")
    local gameScreen = screensFolder and screensFolder:FindFirstChild("Game")
    if gameScreen and gameScreen:FindFirstChild("Wiring") then
        WiringMod = requireSafe(gameScreen.Wiring)
    end
end)

pcall(function()
    local gc = ReplicatedFirst:FindFirstChild("Controllers")
        and ReplicatedFirst.Controllers:FindFirstChild("GameController")
    if gc then
        if gc:FindFirstChild("Handlers") then
            HandlersMod = requireSafe(gc.Handlers)
        end
        if gc:FindFirstChild("Components") then
            ComponentsMod = requireSafe(gc.Components)
        end
        local actionsFolder = gc:FindFirstChild("Actions")
        local bindFolder = actionsFolder and actionsFolder:FindFirstChild("Binding")
        local regFolder = bindFolder and bindFolder:FindFirstChild("Registry")
        if regFolder then
            if regFolder:FindFirstChild("DoMove") then
                RegistryDoMoveMod = requireSafe(regFolder.DoMove)
            end
            if regFolder:FindFirstChild("Toss") then
                RegistryTossMod = requireSafe(regFolder.Toss)
            end
        end
        local moveFolder = actionsFolder and actionsFolder:FindFirstChild("Move")
        if moveFolder then
            local doMove = moveFolder:FindFirstChild("DoMove")
            if doMove then
                if doMove:FindFirstChild("ClientHitbox") then
                    ClientHitboxMod = requireSafe(doMove.ClientHitbox)
                end
                if doMove:FindFirstChild("StyleSpecial") then
                    StyleSpecialMod = requireSafe(doMove.StyleSpecial)
                end
                if doMove:FindFirstChild("Orchestrator") then
                    OrchestratorMod = requireSafe(doMove.Orchestrator)
                end
                if doMove:FindFirstChild("Game") then
                    DoMoveGameMod = requireSafe(doMove.Game)
                end
            end
            local jumpModule = moveFolder:FindFirstChild("Jump")
            if jumpModule then
                JumpMod = requireSafe(jumpModule)
                if jumpModule:FindFirstChild("Physics") then
                    JumpPhysicsMod = requireSafe(jumpModule.Physics)
                end
                if jumpModule:FindFirstChild("Validation") then
                    JumpValidationMod = requireSafe(jumpModule.Validation)
                end
            end
        end
    end
end)

-- ============================================================================
-- 2. True Ball Physical Hitbox Sphere (CollectionService "Ball" Tag)
-- ============================================================================
local COLOR_OUT_OF_RANGE = Color3.fromRGB(0, 210, 255) -- Cyan when out of range
local COLOR_IN_RANGE     = Color3.fromRGB(0, 255, 110) -- Bright green as soon as you can hit it!

local function getSphereDiameter()
    if not Config.Enabled then
        return 2.5
    end
    return math.clamp(Config.SphereDiameter, 4.0, 60.0)
end

local function isCharacterInsideSphere(ballPos, diameter)
    local char = LocalPlayer.Character
    local root = char and char.PrimaryPart
    if not root then
        return false, math.huge
    end
    local dist = (ballPos - root.Position).Magnitude
    local radius = diameter * 0.5
    return dist <= (radius + 0.5), dist
end

local function getBallSphereTransparency()
    local vis = math.clamp(tonumber(Config.BallSphereVisibility) or 0.25, 0, 1)
    return 1.0 - vis
end

local function updateBallExpanderPart(ballModel, expanderPart)
    if not (ballModel and ballModel.Parent and expanderPart and expanderPart.Parent) then
        return
    end
    local primary = ballModel.PrimaryPart or ballModel:FindFirstChildWhichIsA("BasePart")
    if not primary then
        return
    end

    local diameter = getSphereDiameter()
    expanderPart.Size = Vector3.new(diameter, diameter, diameter)
    expanderPart.CFrame = primary.CFrame
    expanderPart.CanQuery = Config.Enabled

    local vis = math.clamp(tonumber(Config.BallSphereVisibility) or 0.25, 0, 1)
    if Config.Enabled and Config.ShowBallVisual and vis > 0 then
        local inRange = isCharacterInsideSphere(primary.Position, diameter)
        expanderPart.Transparency = 1.0 - vis
        expanderPart.Color = inRange and COLOR_IN_RANGE or COLOR_OUT_OF_RANGE
    else
        expanderPart.Transparency = 1
    end
end

local function attachExpanderToBall(ballModel)
    if not (ballModel and ballModel:IsA("Model")) then
        return
    end
    if BallExpanderParts[ballModel] and BallExpanderParts[ballModel].Parent then
        return
    end

    local primary = ballModel.PrimaryPart or ballModel:FindFirstChildWhichIsA("BasePart")
    if not primary then
        task.spawn(function()
            local waited = 0
            while ballModel.Parent and not (ballModel.PrimaryPart or ballModel:FindFirstChildWhichIsA("BasePart")) and waited < 2 do
                waited = waited + task.wait()
            end
            if ballModel.Parent then
                attachExpanderToBall(ballModel)
            end
        end)
        return
    end

    local part = Instance.new("Part")
    part.Name = "YDX_BallHitbox"
    part.Shape = Enum.PartType.Ball
    local diameter = getSphereDiameter()
    part.Size = Vector3.new(diameter, diameter, diameter)
    part.CFrame = primary.CFrame
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = Config.Enabled
    part.Massless = true
    part.CastShadow = false
    part.Material = Enum.Material.ForceField
    part.Color = COLOR_OUT_OF_RANGE
    part.Transparency = (Config.Enabled and Config.ShowBallVisual) and getBallSphereTransparency() or 1
    part.Parent = ballModel

    BallExpanderParts[ballModel] = part
end

for _, ball in ipairs(CollectionService:GetTagged("Ball")) do
    attachExpanderToBall(ball)
end

table.insert(Connections, CollectionService:GetInstanceAddedSignal("Ball"):Connect(function(inst)
    attachExpanderToBall(inst)
end))

table.insert(Connections, CollectionService:GetInstanceRemovedSignal("Ball"):Connect(function(inst)
    local part = BallExpanderParts[inst]
    if part then
        pcall(function() part:Destroy() end)
        BallExpanderParts[inst] = nil
    end
end))

-- ============================================================================
-- 3. Move Hitbox Calibration (Locks MovePart to Character Center for 100% Accuracy)
-- ============================================================================
local OriginalHitboxGet = HitboxMod and HitboxMod.get
local OriginalClientHitboxNew = ClientHitboxMod and ClientHitboxMod.new
local OriginalComputeSpecialHitbox = StyleSpecialMod and StyleSpecialMod.computeSpecialHitboxParams

local PROBE_SIZE = Vector3.new(1, 1, 1)
local ZERO_OFFSET = CFrame.new(0, 0, 0)

local function flushCachedHitbox()
    if ClientHitboxMod then
        ClientHitboxMod._cachedHitbox = nil
    end
    if GameConfig then
        GameConfig._DebugHitboxes = Config.Enabled and Config.ShowMoveHitbox or false
    end
end

if HitboxMod and type(OriginalHitboxGet) == "function" then
    HitboxMod.get = function(params, ...)
        local res = withNormalIdentity(OriginalHitboxGet, params, ...)
        if not (Config.Enabled and type(res) == "table" and typeof(res.Size) == "Vector3") then
            return res
        end

        local cloned = table.clone(res)
        if Config.TrueSphereMode then
            cloned.Size = PROBE_SIZE
            cloned.Offset = ZERO_OFFSET
            -- AdjustBoundsLocal is left untouched: overriding it broke the
            -- natural Kijo/Sanju tilt and sent hits to the side.
            if type(res.Custom) == "table" then
                cloned.Custom = table.clone(res.Custom)
            end
        end

        return cloned
    end
end

if StyleSpecialMod and type(OriginalComputeSpecialHitbox) == "function" then
    StyleSpecialMod.computeSpecialHitboxParams = function(moveName, ...)
        local size, offset, tilt = withNormalIdentity(OriginalComputeSpecialHitbox, moveName, ...)
        if Config.Enabled and Config.TrueSphereMode then
            if size ~= nil then
                size = PROBE_SIZE
            end
            if offset ~= nil then
                offset = Vector3.new(0, 0, 0)
            end
            -- tilt is returned unchanged: zeroing it broke the tilt meter.
        end
        return size, offset, tilt
    end
end

if ClientHitboxMod and type(OriginalClientHitboxNew) == "function" then
    ClientHitboxMod.new = function(opts, ...)
        if Config.Enabled and Config.TrueSphereMode and type(opts) == "table" then
            opts = table.clone(opts)
            opts.HitboxSize = PROBE_SIZE
            opts.HitboxOffset = Vector3.new(0, 0, 0)
            -- SpeedFactor / TiltFactor are preserved so the game's own tilt
            -- meter still decides the spike direction.
        end
        if GameConfig then
            GameConfig._DebugHitboxes = Config.Enabled and Config.ShowMoveHitbox or false
        end
        return withNormalIdentity(OriginalClientHitboxNew, opts, ...)
    end
end

-- ============================================================================
-- 4. Hook Physics.canInteract (Matches Exact Sphere Radius!)
-- ============================================================================
local OriginalCanInteract = PhysicsMod and PhysicsMod.canInteract

if PhysicsMod and type(OriginalCanInteract) == "function" then
    PhysicsMod.canInteract = function(player, moveName, ballPos, ...)
        if Config.Enabled and player == LocalPlayer then
            if Config.TrueSphereMode then
                if typeof(ballPos) == "Vector3" then
                    local inside = isCharacterInsideSphere(ballPos, getSphereDiameter())
                    return inside
                end
            end
        end

        local ok = withNormalIdentity(OriginalCanInteract, player, moveName, ballPos, ...)
        if ok then
            return true
        end

        if Config.Enabled and Config.BypassCanInteract and player == LocalPlayer then
            if typeof(ballPos) == "Vector3" then
                local inside = isCharacterInsideSphere(ballPos, getSphereDiameter())
                if inside then
                    return true
                end
            end
        end

        return ok
    end
end

flushCachedHitbox()

-- ============================================================================
-- 4B. POWER BOOSTERS (Spike Power, Pass/Set Power, Block Power: 0-100%)
-- ============================================================================
local BasePlayerMultipliers = {}
local isApplyingPowerMultipliers = false
local lastWrittenPowerMultipliers = {}

local POWER_ATTR_KEYS = {
    "SpikePower",
    "TiltPower",
    "ServePower",
    "DrawPower",
    "BumpPower",
    "SetPower",
    "BlockPower",
    "ParryPower"
}

local StyleModuleForBase = nil
pcall(function()
    local content = ReplicatedStorage:FindFirstChild("Content")
    if content and content:FindFirstChild("Style") then
        StyleModuleForBase = requireSafe(content.Style)
    end
end)

local function getCleanStyleBaseMultiplier(key)
    local val = nil
    pcall(function()
        if StyleModuleForBase and type(StyleModuleForBase.Get) == "function" then
            local curStyleId = LocalPlayer:GetAttribute("Gameplay_Style")
            if type(curStyleId) == "string" and curStyleId ~= "" then
                local st = withNormalIdentity(StyleModuleForBase.Get, StyleModuleForBase, curStyleId)
                if type(st) == "table" and type(st.Multipliers) == "table" and type(st.Multipliers[key]) == "number" then
                    val = st.Multipliers[key]
                end
            end
        end
    end)
    if type(val) == "number" and val > 0 and val < 10 then
        return val
    end
    local attrVal = LocalPlayer:GetAttribute("Multiplier_" .. key)
    if type(attrVal) == "number" and attrVal > 0 and attrVal < 10 then
        return attrVal
    end
    return 1.0
end

local function captureBasePlayerMultipliers()
    for _, key in ipairs(POWER_ATTR_KEYS) do
        BasePlayerMultipliers[key] = getCleanStyleBaseMultiplier(key)
    end
end

captureBasePlayerMultipliers()

pcall(function()
    table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("Gameplay_Style"):Connect(function()
        captureBasePlayerMultipliers()
    end))
end)

local function getBoostedMultiplierValue(key, baseVal)
    baseVal = tonumber(baseVal)
    if not baseVal or baseVal <= 0 or baseVal >= 10 then
        baseVal = BasePlayerMultipliers[key] or 1.0
    end
    -- Pure ADDITIVE BOOST on top of your base power (0% = +0% normal power, 100% = +200% / 3.0x power!)
    -- SpikePower / TiltPower are EXCLUDED on purpose: on Kijo and Sanju the
    -- game reads Multiplier_SpikePower and Multiplier_TiltPower as the TILT
    -- METER (50% = half tilt, 100% = maximum right). Boosting them makes the
    -- spike veer sideways. Hit force is amplified only via Charge / Power /
    -- SpecialCharge in the Orchestrator + BallService hooks below.
    if key == "ServePower" or key == "DrawPower" then
        if Config.SpikePowerEnabled then
            local pct = math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
            return baseVal * (1.0 + pct * 2.0)
        end
    end
    return baseVal
end

local function applyPlayerPowerMultipliers()
    if isApplyingPowerMultipliers then return end
    isApplyingPowerMultipliers = true
    pcall(function()
        for _, key in ipairs(POWER_ATTR_KEYS) do
            local attrName = "Multiplier_" .. key
            local baseVal = BasePlayerMultipliers[key]
            if type(baseVal) ~= "number" or baseVal <= 0 or baseVal >= 10 then
                baseVal = getCleanStyleBaseMultiplier(key)
                BasePlayerMultipliers[key] = baseVal
            end
            local targetVal = getBoostedMultiplierValue(key, baseVal)
            local curAttr = LocalPlayer:GetAttribute(attrName)
            if type(curAttr) ~= "number" or math.abs(curAttr - targetVal) > 1e-5 then
                lastWrittenPowerMultipliers[key] = targetVal
                LocalPlayer:SetAttribute(attrName, targetVal)
            end
        end
    end)
    isApplyingPowerMultipliers = false
end

for _, key in ipairs(POWER_ATTR_KEYS) do
    local attrName = "Multiplier_" .. key
    pcall(function()
        table.insert(Connections, LocalPlayer:GetAttributeChangedSignal(attrName):Connect(function()
            if isApplyingPowerMultipliers then return end
            local newServerVal = LocalPlayer:GetAttribute(attrName)
            if type(newServerVal) ~= "number" or newServerVal <= 0 or newServerVal >= 10 then
                return
            end
            if lastWrittenPowerMultipliers[key] and math.abs(newServerVal - lastWrittenPowerMultipliers[key]) < 1e-4 then
                return
            end
            BasePlayerMultipliers[key] = newServerVal
            applyPlayerPowerMultipliers()
        end))
    end)
end

local function getMovePowerPct(moveName)
    if moveName == "Spike" or moveName == "ServeSpike" then
        if Config.SpikePowerEnabled then
            return true, math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
        end
    end
    return false, 0
end

-- Pure ADDITIVE POWER BOOSTER (Never reduces your power! 0% = normal base power, 100% = maximum overdrive boost!)
--   * Charge: boosted upward -> `curCharge + (1 - curCharge) * pct` (never below your natural charge, and reaches 1.0 + overdrive at 100%)
--   * SpecialCharge: boosted upward -> `math.max(curSpecCharge, pct)`
--   * Serve Power (Toss & Serve hit): boosted upward -> `curServePower + (1.1 - curServePower) * pct` (guarantees max/rainbow serve at 100%!)
-- Direction/tilt is NEVER touched: the game's own tilt meter (Kijo airborne
-- tilt, Sanju fixed tilt) decides the angle. This slider is force-only.
local function computeBoostedCharge(curCharge, pct)
    local c = tonumber(curCharge) or 1.0
    if pct <= 0 then
        return c
    end
    return math.clamp(c + (1.0 - c) * pct, 0, 1)
end

local function computeBoostedServePower(curPower, pct)
    local p = tonumber(curPower) or 0
    if pct <= 0 then
        return p
    end
    -- Boosts any serve bar timing toward 1.0 (or 1.1 for Rainbow Serve / Super Serve threshold) proportional to 0-100% slider
    local targetMax = 1.0
    if LocalPlayer:GetAttribute("Gameplay_Special") == "TimeskipToru" then
        targetMax = 1.1
    end
    return math.max(p, p + (targetMax - p) * pct)
end

local OrigHooks = {
    WiringPower = WiringMod and WiringMod.power,
    TossGetCharge = RegistryTossMod and RegistryTossMod.getSpecialChargeAndReset,
    GameServiceServe = GameServiceMod and GameServiceMod.Serve,
    GetSpecialChargeAndReset = StyleSpecialMod and StyleSpecialMod.getSpecialChargeAndReset,
    GetSpecialChargeSpringed = StyleSpecialMod and StyleSpecialMod.getSpecialChargeSpringed,
    SpecialAngleBetween = SpecialMoveMod and SpecialMoveMod.angleBetween,
    SpecialGetDirection = SpecialMoveMod and SpecialMoveMod.getDirection,
    SpecialDebounceSprings = SpecialControllerMod and SpecialControllerMod.DebounceSprings,
    SamuraiGetBankedCharge = SamuraiUtilityMod and SamuraiUtilityMod.getBankedCharge,
    SamuraiComputeHeldCharge = SamuraiUtilityMod and SamuraiUtilityMod.computeHeldSpecialCharge,
    SamuraiEndCharge = SamuraiUtilityMod and SamuraiUtilityMod.endCharge,
    SamuraiCustomUXGetCharge = SamuraiCustomUXMod and SamuraiCustomUXMod.getSpecialCharge,
    GetPowerAndReset = DoMoveGameMod and DoMoveGameMod.getPowerAndReset,
    StateGet = StateMod and StateMod.get,
    OrchestratorPrepare = OrchestratorMod and OrchestratorMod.prepare,
    OrchestratorBuildContext = OrchestratorMod and OrchestratorMod.buildContext,
    BallServiceInteract = BallServiceMod and BallServiceMod.Interact,
    BallServiceCreateHitbox = BallServiceMod and BallServiceMod.CreateHitbox,
    BallClassUpdate = BallClassMod and BallClassMod.Update,
}

-- Hook Wiring.power, Registry_Toss.getSpecialChargeAndReset, Registry_Toss.executeToss, and GameService:Serve
-- so Spike Power ALSO boosts your Serve power (Forca do Saque)!
if WiringMod and type(OrigHooks.WiringPower) == "function" then
    WiringMod.power = function(...)
        local rawPwr = withNormalIdentity(OrigHooks.WiringPower, ...)
        if Config.SpikePowerEnabled then
            local pct = math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
            return computeBoostedServePower(rawPwr, pct)
        end
        return rawPwr
    end
end

if RegistryTossMod and type(OrigHooks.TossGetCharge) == "function" then
    RegistryTossMod.getSpecialChargeAndReset = function(...)
        local rawPwr = withNormalIdentity(OrigHooks.TossGetCharge, ...)
        if Config.SpikePowerEnabled then
            local pct = math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
            return computeBoostedServePower(rawPwr, pct)
        end
        return rawPwr
    end
end

if GameServiceMod and type(OrigHooks.GameServiceServe) == "function" then
    GameServiceMod.Serve = function(self, tossDir, servePower, ...)
        if type(servePower) == "number" then
            if Config.SpikePowerEnabled then
                local pct = math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
                servePower = computeBoostedServePower(servePower, pct)
            end
        end
        return withNormalIdentity(OrigHooks.GameServiceServe, self, tossDir, servePower, ...)
    end
end

-- Hook StyleSpecial.getSpecialChargeAndReset & getSpecialChargeSpringed so the active move BOOSTS charge upward (never reduces!)
if StyleSpecialMod and type(OrigHooks.GetSpecialChargeAndReset) == "function" then
    StyleSpecialMod.getSpecialChargeAndReset = function(...)
        local origCharge = withNormalIdentity(OrigHooks.GetSpecialChargeAndReset, ...)
        local curMove = HandlersMod and HandlersMod.Values and HandlersMod.Values.CurrentMove
        if type(curMove) == "string" then
            local enabled, pct = getMovePowerPct(curMove)
            if enabled and pct > 0 then
                return computeBoostedCharge(origCharge, pct)
            end
        end
        return origCharge
    end
end

-- ============================================================================
-- 4C. INF TSH BAR & INF RONIN KATANA
-- ============================================================================
local function isChargeTypeSpecialActive()
    if not Config.InfTSHBarEnabled then
        return false
    end
    local ok, isCharge = pcall(function()
        if SpecialControllerMod and type(SpecialControllerMod.Special) == "function" then
            local sp = withNormalIdentity(SpecialControllerMod.Special)
            if type(sp) == "table" then
                if sp.Type == "Charge" or tostring(sp.Id or ""):find("TimeskipShoyo") then
                    return true
                end
            end
        end
        local attrSpec = LocalPlayer:GetAttribute("Gameplay_Special") or LocalPlayer:GetAttribute("Gameplay_Style")
        if type(attrSpec) == "string" and attrSpec:find("TimeskipShoyo") then
            return true
        end
        return false
    end)
    return (ok and isCharge == true) or Config.InfTSHBarEnabled
end

local function isRoninSpecialActive()
    if not Config.InfRoninKatanaEnabled then
        return false
    end
    local ok, isRonin = pcall(function()
        if SpecialControllerMod and type(SpecialControllerMod.Special) == "function" then
            local sp = withNormalIdentity(SpecialControllerMod.Special)
            if type(sp) == "table" then
                local spId = tostring(sp.Id or "")
                if spId:find("Samurai") or spId:find("Ronin") then
                    return true
                end
            end
        end
        local attrSpec = tostring(LocalPlayer:GetAttribute("Gameplay_Special") or "")
        local attrStyle = tostring(LocalPlayer:GetAttribute("Gameplay_Style") or "")
        if attrSpec:find("Samurai") or attrSpec:find("Ronin") or attrStyle:find("Samurai") or attrStyle:find("Ronin") then
            return true
        end
        return false
    end)
    return ok and isRonin == true
end

local function forceMaxTSHChargeState()
    if not Config.InfTSHBarEnabled or not SpecialControllerMod then
        return
    end
    pcall(function()
        withNormalIdentity(function()
            local sp = type(SpecialControllerMod.Special) == "function" and SpecialControllerMod.Special() or nil
            if type(sp) == "table" and sp.Type ~= "Charge" and not tostring(sp.Id or ""):find("TimeskipShoyo") then
                return
            end
            SpecialControllerMod.Debounce = false
            if type(SpecialControllerMod.Charge) == "function" then
                if SpecialControllerMod.Charge() ~= 1 then
                    SpecialControllerMod.Charge(1)
                end
            end
            if type(SpecialControllerMod.ChargeSpring) == "function" then
                if SpecialControllerMod.ChargeSpring() ~= 1 then
                    SpecialControllerMod.ChargeSpring(1)
                end
            end
        end)
    end)
end

local function forceMaxRoninKatanaState()
    if not Config.InfRoninKatanaEnabled then
        return
    end
    pcall(function()
        withNormalIdentity(function()
            if not isRoninSpecialActive() then
                return
            end
            if LocalPlayer:GetAttribute("Special_SamuraiSheathed") ~= nil then
                LocalPlayer:SetAttribute("Special_SamuraiSheathed", nil)
            end
            local curChargeAttr = tonumber(LocalPlayer:GetAttribute("Special_Charge")) or 0
            if curChargeAttr < 144 then
                LocalPlayer:SetAttribute("Special_Charge", 144)
            end
            if SpecialControllerMod then
                SpecialControllerMod.Debounce = false
                if type(SpecialControllerMod.Charge) == "function" then
                    if SpecialControllerMod.Charge() ~= 1 then
                        SpecialControllerMod.Charge(1)
                    end
                end
                if type(SpecialControllerMod.ChargeSpring) == "function" then
                    if SpecialControllerMod.ChargeSpring() ~= 1 then
                        SpecialControllerMod.ChargeSpring(1)
                    end
                end
            end
        end)
    end)
end

if SamuraiUtilityMod then
    if type(OrigHooks.SamuraiGetBankedCharge) == "function" then
        SamuraiUtilityMod.getBankedCharge = function(plr, ...)
            if Config.InfRoninKatanaEnabled and (plr == nil or plr == LocalPlayer) then
                return 1.0
            end
            return withNormalIdentity(OrigHooks.SamuraiGetBankedCharge, plr, ...)
        end
    end
    if type(OrigHooks.SamuraiComputeHeldCharge) == "function" then
        SamuraiUtilityMod.computeHeldSpecialCharge = function(plr, holdDur, ...)
            if Config.InfRoninKatanaEnabled and (plr == nil or plr == LocalPlayer) then
                return 1.0
            end
            return withNormalIdentity(OrigHooks.SamuraiComputeHeldCharge, plr, holdDur, ...)
        end
    end
    if type(OrigHooks.SamuraiEndCharge) == "function" then
        SamuraiUtilityMod.endCharge = function(plr, ...)
            if Config.InfRoninKatanaEnabled and (plr == nil or plr == LocalPlayer) then
                local origCharge, origHold = withNormalIdentity(OrigHooks.SamuraiEndCharge, plr, ...)
                return 1.0, math.max(tonumber(origHold) or 0, 0.65)
            end
            return withNormalIdentity(OrigHooks.SamuraiEndCharge, plr, ...)
        end
    end
end

if SamuraiCustomUXMod and type(OrigHooks.SamuraiCustomUXGetCharge) == "function" then
    SamuraiCustomUXMod.getSpecialCharge = function(...)
        if Config.InfRoninKatanaEnabled then
            forceMaxRoninKatanaState()
            return 1.0
        end
        return withNormalIdentity(OrigHooks.SamuraiCustomUXGetCharge, ...)
    end
end

-- Inf TSH Bar only fills the charge bar (force). SpecialMove.angleBetween and
-- SpecialMove.getDirection are left alone: forcing angle to 0 or overwriting
-- SpecialController.Direction was changing the direction the special is aimed.

if SpecialControllerMod and type(OrigHooks.SpecialDebounceSprings) == "function" then
    SpecialControllerMod.DebounceSprings = function(self, ...)
        if Config.InfTSHBarEnabled and isChargeTypeSpecialActive() then
            self.Debounce = false
            forceMaxTSHChargeState()
            return
        end
        if Config.InfRoninKatanaEnabled and isRoninSpecialActive() then
            self.Debounce = false
            forceMaxRoninKatanaState()
            return
        end
        return withNormalIdentity(OrigHooks.SpecialDebounceSprings, self, ...)
    end
end

-- PERF: These force functions do 3 pcalls + 2 thread-identity swaps each.
-- Running them on BOTH RenderStepped and Heartbeat (2x per frame) destroyed
-- the real FPS. A single throttled loop at ~12Hz is plenty to keep the bar
-- full; the hooks above already cover the exact-moment cases.
local lastChargeForceAt = 0
table.insert(Connections, RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - lastChargeForceAt < 0.08 then return end
    lastChargeForceAt = now
    if Config.InfTSHBarEnabled then
        forceMaxTSHChargeState()
    end
    if Config.InfRoninKatanaEnabled then
        forceMaxRoninKatanaState()
    end
end))

if StyleSpecialMod and type(OrigHooks.GetSpecialChargeSpringed) == "function" then
    StyleSpecialMod.getSpecialChargeSpringed = function(...)
        if Config.InfTSHBarEnabled and isChargeTypeSpecialActive() then
            forceMaxTSHChargeState()
            return 1.0
        end
        if Config.InfRoninKatanaEnabled and isRoninSpecialActive() then
            forceMaxRoninKatanaState()
            return 1.0
        end
        local origSpecialCharge = withNormalIdentity(OrigHooks.GetSpecialChargeSpringed, ...)
        local curMove = (OrchestratorMod and OrchestratorMod._activeContext and OrchestratorMod._activeContext.Move)
            or (HandlersMod and HandlersMod.Values and HandlersMod.Values.CurrentMove)
        if type(curMove) == "string" then
            local enabled, pct = getMovePowerPct(curMove)
            if enabled and pct > 0 then
                local cur = tonumber(origSpecialCharge) or 0
                return math.clamp(math.max(cur, cur + (1.0 - cur) * pct), 0, 1)
            end
        end
        return origSpecialCharge
    end
end

-- Hook DoMove.Game.getPowerAndReset so ServeSpike always gets boosted serve power on top of your toss timing
if DoMoveGameMod and type(OrigHooks.GetPowerAndReset) == "function" then
    DoMoveGameMod.getPowerAndReset = function(...)
        local origPwr = withNormalIdentity(OrigHooks.GetPowerAndReset, ...)
        if origPwr ~= nil then
            if Config.SpikePowerEnabled then
                local pct = math.clamp(tonumber(Config.SpikePowerValue) or 0, 0, 100) / 100.0
                return computeBoostedServePower(origPwr, pct)
            end
        end
        return origPwr
    end
end

if StateMod and type(OrigHooks.StateGet) == "function" then
    StateMod.get = function(inst, category, key, defaultVal, ...)
        local res = withNormalIdentity(OrigHooks.StateGet, inst, category, key, defaultVal, ...)
        if inst == LocalPlayer and category == (StateMod.Id and StateMod.Id.Multiplier or "Multiplier") and type(key) == "string" then
            local baseVal = BasePlayerMultipliers[key] or (type(res) == "number" and res < 10 and res) or (type(defaultVal) == "number" and defaultVal) or 1.0
            return getBoostedMultiplierValue(key, baseVal)
        end
        return res
    end
end

if OrchestratorMod and type(OrigHooks.OrchestratorPrepare) == "function" then
    OrchestratorMod.prepare = function(actionData, ...)
        local okPrep, chargeVal, powerVal = withNormalIdentity(OrigHooks.OrchestratorPrepare, actionData, ...)
        if okPrep and type(actionData) == "table" and type(actionData.ActionName) == "string" then
            local enabled, pct = getMovePowerPct(actionData.ActionName)
            if enabled and pct > 0 then
                chargeVal = computeBoostedCharge(chargeVal, pct)
                if powerVal ~= nil then
                    powerVal = computeBoostedServePower(powerVal, pct)
                end
            end
        end
        return okPrep, chargeVal, powerVal
    end
end

if OrchestratorMod and type(OrigHooks.OrchestratorBuildContext) == "function" then
    OrchestratorMod.buildContext = function(actionData, chargeVal, powerVal, ...)
        if type(actionData) == "table" and type(actionData.ActionName) == "string" then
            local enabled, pct = getMovePowerPct(actionData.ActionName)
            if enabled and pct > 0 then
                chargeVal = computeBoostedCharge(chargeVal, pct)
                if powerVal ~= nil then
                    powerVal = computeBoostedServePower(powerVal, pct)
                end
            end
        end
        local ctx = withNormalIdentity(OrigHooks.OrchestratorBuildContext, actionData, chargeVal, powerVal, ...)
        if type(ctx) == "table" and type(ctx.Move) == "string" then
            if Config.InfRoninKatanaEnabled and ctx.Move == "Spike" and isRoninSpecialActive() then
                ctx.SpecialCharge = 1.0
                ctx.ClientCanRunSpecial = true
                ctx.CustomClient = type(ctx.CustomClient) == "table" and table.clone(ctx.CustomClient) or {}
                ctx.CustomClient.HoldDuration = math.max(tonumber(ctx.CustomClient.HoldDuration) or 0, 0.65)
            end
            local enabled, pct = getMovePowerPct(ctx.Move)
            if enabled and pct > 0 then
                ctx.Charge = computeBoostedCharge(ctx.Charge, pct)

                if ctx.Power ~= nil and type(ctx.Power) == "number" then
                    ctx.Power = computeBoostedServePower(ctx.Power, pct)
                end

                -- Spike Power only boosts FORCE (charge/power/perfect-timing).
                -- MoveDirection/TiltDirection are left untouched: Kijo/Sanju
                -- keep their own natural tilt degree and tilt-meter behaviour.

                if ctx.Move == "Spike" then
                    ctx.CustomClient = type(ctx.CustomClient) == "table" and table.clone(ctx.CustomClient) or {}
                    ctx.CustomClient.BonusPowerLength = 0.01
                    ctx.CustomClient.IsPerfectSpike = true
                    ctx.CustomClient.HoldDuration = math.max(tonumber(ctx.CustomClient.HoldDuration) or 0, 1.5 * pct)
                end
            end
        end
        return ctx
    end
end

if BallServiceMod and type(OrigHooks.BallServiceCreateHitbox) == "function" then
    BallServiceMod.CreateHitbox = function(self, payload, ...)
        if type(payload) == "table" and type(payload.Move) == "string" then
            local enabled, pct = getMovePowerPct(payload.Move)
            if enabled and pct > 0 then
                payload = table.clone(payload)
                payload.Charge = computeBoostedCharge(payload.Charge, pct)
            end
        end
        return withNormalIdentity(OrigHooks.BallServiceCreateHitbox, self, payload, ...)
    end
end

if BallServiceMod and type(OrigHooks.BallServiceInteract) == "function" then
    BallServiceMod.Interact = function(self, payload, ...)
        if type(payload) == "table" and type(payload.Move) == "string" then
            if Config.InfTSHBarEnabled and payload.Move == "Spike" and isChargeTypeSpecialActive() then
                payload = table.clone(payload)
                payload.SpecialCharge = 1.0
                payload.ClientCanRunSpecial = true
            end
            if Config.InfRoninKatanaEnabled and payload.Move == "Spike" and isRoninSpecialActive() then
                payload = table.clone(payload)
                payload.SpecialCharge = 1.0
                payload.ClientCanRunSpecial = true
                payload.CustomClient = type(payload.CustomClient) == "table" and table.clone(payload.CustomClient) or {}
                payload.CustomClient.HoldDuration = math.max(tonumber(payload.CustomClient.HoldDuration) or 0, 0.65)
            end
            local enabled, pct = getMovePowerPct(payload.Move)
            if enabled and pct > 0 then
                payload = table.clone(payload)
                payload.Charge = computeBoostedCharge(payload.Charge, pct)

                local curSpec = tonumber(payload.SpecialCharge) or 0
                payload.SpecialCharge = math.clamp(math.max(curSpec, curSpec + (1.0 - curSpec) * pct), 0, 1)

                -- Force only: never rewrite MoveDirection/TiltDirection here.
                -- The game's own tilt meter (Kijo airborne tilt / Sanju fixed
                -- tilt) decides the angle; this slider only raises hit power.

                if payload.Move == "Spike" then
                    payload.CustomClient = type(payload.CustomClient) == "table" and table.clone(payload.CustomClient) or {}
                    payload.CustomClient.BonusPowerLength = 0.01
                    payload.CustomClient.IsPerfectSpike = true
                    payload.CustomClient.HoldDuration = math.max(tonumber(payload.CustomClient.HoldDuration) or 0, 1.5 * pct)
                end
            end
        end
        return withNormalIdentity(OrigHooks.BallServiceInteract, self, payload, ...)
    end
end

-- Client-side Ball Velocity Amplifier: immediately after a local hit (Spike / Serve / Pass / Block),
-- scales the active ball's velocity vector in BallController.ActiveBalls / Jecs World so both local physics
-- and trajectory prediction reflect the increased power!
local lastLocalHitTimestamp = 0
local lastLocalHitMove = nil
local lastBoostedBallStepId = nil

if BallServiceMod and type(BallServiceMod.Interact) == "function" then
    local wrappedInteract = BallServiceMod.Interact
    BallServiceMod.Interact = function(self, payload, ...)
        if type(payload) == "table" and type(payload.Move) == "string" then
            local enabled, pct = getMovePowerPct(payload.Move)
            if enabled and pct > 0 then
                lastLocalHitTimestamp = os.clock()
                lastLocalHitMove = payload.Move
                lastBoostedBallStepId = nil
            end
        end
        return wrappedInteract(self, payload, ...)
    end
end

if BallClassMod and type(OrigHooks.BallClassUpdate) == "function" then
    BallClassMod.Update = function(ballObj, newCF, newVel, ...)
        if typeof(newVel) == "Vector3" and (os.clock() - lastLocalHitTimestamp) < 0.35 and lastLocalHitMove then
            local enabled, pct = getMovePowerPct(lastLocalHitMove)
            if enabled and pct > 0 and newVel.Magnitude > 8.0 then
                local velBoost = 1.0 + (pct * 0.45) -- Up to +45% extra ball velocity on top of max server velocity!
                newVel = newVel * velBoost
            end
        end
        return withNormalIdentity(OrigHooks.BallClassUpdate, ballObj, newCF, newVel, ...)
    end
end

applyPlayerPowerMultipliers()

-- ============================================================================
-- 5. LEAD FEET (100% Exact Implementation from LeadFeet.rbxm + LeadFeetFX.luau)
-- ============================================================================
-- Decompiled LeadFeetFX.luau:
--   Effect:Play("Particle")({ Name = "LeadFeetVFX", Parent = p2.Player.Character.PrimaryPart })
--   Sound.fromName("LeadFeet")({ Parent = p2.Player.Character.PrimaryPart })
-- Decompiled LeadFeet.OnActivation:
--   u2.IsBusy(false)
--   Effect:Play("LeadFeetFX")({ Player = p5 })
--   u3.stop() -- Jump.stop()
--   u2.IsBusy(true)
--   Heartbeat loop until Humanoid.FloorMaterial ~= Enum.Material.Air or timeout:
--     PrimaryPart.AssemblyLinearVelocity = Vector3.new(X, math.max(Y + (-10000) * dt, -300), Z)
--   On land: u2.IsBusy(false), u7:Disconnect()
-- ============================================================================
local lastLeadFeetTime = 0
local activeLeadFeetConn = nil
local isBindingLeadFeetKey = false

local function isPlayerInAir()
    local char = LocalPlayer.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
    if not (hum and root) then return false end

    if hum.FloorMaterial == Enum.Material.Air then
        return true
    end
    if char:GetAttribute("Jumping") == true then
        return true
    end
    if HandlersMod and HandlersMod.States and type(HandlersMod.States.IsJumping) == "function" then
        local ok, jumping = pcall(HandlersMod.States.IsJumping)
        if ok and jumping then
            return true
        end
    end
    if JumpMod and JumpMod._CachedContext ~= nil then
        return true
    end
    return false
end

local function setGameBusy(state)
    pcall(function()
        withNormalIdentity(function()
            if GameControllerMod and type(GameControllerMod.IsBusy) == "function" then
                GameControllerMod.IsBusy(state)
            elseif HandlersMod and HandlersMod.States and type(HandlersMod.States.IsBusy) == "function" then
                HandlersMod.States.IsBusy(state)
            end
        end)
    end)
end

local function playExactLeadFeetFX(targetPlayer, char, root, isLocalTrigger)
    if not (targetPlayer and char and root) then
        return
    end

    -- 1. Try Effect:Play("LeadFeetFX") or Effect:Play("LeadFeet") AND verify if it actually spawned LeadFeetVFX
    local beforeChildren = #root:GetChildren()
    local playedFX = false
    pcall(function()
        withNormalIdentity(function()
            if EffectMod and type(EffectMod.Play) == "function" then
                for _, effName in ipairs({ "LeadFeetFX", "LeadFeet" }) do
                    local okF, fn = pcall(EffectMod.Play, EffectMod, effName)
                    if okF and type(fn) == "function" then
                        pcall(fn, { Player = targetPlayer, Character = char, Parent = root })
                        if #root:GetChildren() > beforeChildren or root:FindFirstChild("LeadFeetVFX") then
                            playedFX = true
                            break
                        end
                    end
                end
            end
        end)
    end)

    -- 2. If LeadFeetFX didn't spawn LeadFeetVFX on root, run the exact inner body of LeadFeetFX.luau:
    --    Effect:Play("Particle")({ Name = "LeadFeetVFX", Parent = root })
    --    Sound.fromName("LeadFeet")({ Parent = root })
    if not playedFX then
        local emittedParticle = false
        local beforeParticle = #root:GetChildren()
        pcall(function()
            withNormalIdentity(function()
                if EffectMod and type(EffectMod.Play) == "function" then
                    local okP, fnP = pcall(EffectMod.Play, EffectMod, "Particle")
                    if okP and type(fnP) == "function" then
                        pcall(fnP, {
                            Name = "LeadFeetVFX",
                            Parent = root
                        })
                        if #root:GetChildren() > beforeParticle or root:FindFirstChild("LeadFeetVFX") then
                            emittedParticle = true
                        end
                    end
                end
            end)
        end)

        -- Direct clone fallback from ReplicatedStorage.Assets.Effects.LeadFeetVFX if Effect:Play("Particle") didn't attach it
        if not emittedParticle then
            pcall(function()
                withNormalIdentity(function()
                    local assets = ReplicatedStorage:FindFirstChild("Assets")
                    local effects = assets and assets:FindFirstChild("Effects")
                    local vfxTemplate = effects and effects:FindFirstChild("LeadFeetVFX")
                    if vfxTemplate then
                        local clone = vfxTemplate:Clone()
                        if clone:IsA("BasePart") then
                            clone.CFrame = root.CFrame
                            clone.Anchored = false
                            clone.CanCollide = false
                            clone.CanQuery = false
                            clone.Massless = true
                            local weld = Instance.new("WeldConstraint")
                            weld.Part0 = root
                            weld.Part1 = clone
                            weld.Parent = clone
                        end
                        clone.Parent = root
                        for _, desc in ipairs(clone:GetDescendants()) do
                            if desc:IsA("ParticleEmitter") then
                                local emitCount = desc:GetAttribute("EmitCount") or 1
                                local emitDelay = desc:GetAttribute("EmitDelay")
                                if emitDelay and emitDelay > 0 then
                                    task.delay(emitDelay, function()
                                        if desc.Parent then
                                            desc:Emit(emitCount)
                                        end
                                    end)
                                else
                                    desc:Emit(emitCount)
                                end
                            end
                        end
                        Debris:AddItem(clone, 2.5)
                    end
                end)
            end)
        end

        pcall(function()
            withNormalIdentity(function()
                if SoundTool and type(SoundTool.fromName) == "function" then
                    local okS, fnS = pcall(SoundTool.fromName, "LeadFeet")
                    if okS and type(fnS) == "function" then
                        pcall(fnS, { Parent = root })
                    end
                end
            end)
        end)
    end

    -- 3. Only trigger screen Flash + CameraShake for the local player who pressed Lead Feet
    if isLocalTrigger then
        pcall(function()
            withNormalIdentity(function()
                if FlashMod and type(FlashMod) == "function" then
                    pcall(FlashMod)
                end
                if EffectMod and type(EffectMod.Play) == "function" then
                    EffectMod:Play("CameraShake")({
                        Amplitude = 0.3,
                        Frequency = 5,
                        FadeInTime = 0.1,
                        FadeOutTime = 1,
                        PositionInfluence = Vector3.new(1, 1, 1),
                        RotationInfluence = Vector3.new(1, 1, 1)
                    })
                end
            end)
        end)
    end
end

-- ============================================================================
-- P2P + INSTANT POSITION/VELOCITY SYNC (Everyone sees & hears Lead Feet!)
-- ============================================================================
local localLeadFeetSeq = 0
local peerLeadFeetLastSeq = {}      -- [uidStr] = number
local peerLeadFeetLastTrigger = {}  -- [Player] = os.clock()
local peerPhysicsState = {}         -- [Player] = { lastPos, lastY, lastTime, prevVelY, airFrames, downFrames, wasJumpingAttr, peakAirY, wasInAir, ignoreUntil }
local globalLeadFeetIgnoreUntil = os.clock() + 1.5

local function resetAllPeerLeadFeetStates(graceSeconds)
    local untilTime = os.clock() + (graceSeconds or 1.2)
    if untilTime > globalLeadFeetIgnoreUntil then
        globalLeadFeetIgnoreUntil = untilTime
    end
    for _, st in pairs(peerPhysicsState) do
        if type(st) == "table" then
            st.wasInAir = false
            st.wasJumpingAttr = false
            st.airFrames = 0
            st.downFrames = 0
            st.prevVelY = 0
            st.ignoreUntil = untilTime
        end
    end
end

pcall(function()
    table.insert(Connections, ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
        resetAllPeerLeadFeetStates(1.6)
    end))
    table.insert(Connections, ReplicatedStorage:GetAttributeChangedSignal("ServedBy"):Connect(function()
        resetAllPeerLeadFeetStates(1.0)
    end))
end)

local function hookPeerCharacterRespawn(p)
    if not p or p == LocalPlayer then return end
    table.insert(Connections, p.CharacterAdded:Connect(function()
        peerPhysicsState[p] = nil
    end))
end
for _, p in ipairs(Players:GetPlayers()) do
    hookPeerCharacterRespawn(p)
end
table.insert(Connections, Players.PlayerAdded:Connect(hookPeerCharacterRespawn))

local function triggerPeerLeadFeetFX(peerPlayer)
    if not peerPlayer or peerPlayer == LocalPlayer then
        return
    end
    local now = os.clock()
    if now < globalLeadFeetIgnoreUntil then
        return
    end
    if peerLeadFeetLastTrigger[peerPlayer] and (now - peerLeadFeetLastTrigger[peerPlayer]) < 0.45 then
        return
    end
    local char = peerPlayer.Character
    local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    if not (char and root) then
        return
    end
    peerLeadFeetLastTrigger[peerPlayer] = now
    playExactLeadFeetFX(peerPlayer, char, root, false)
end

local function broadcastLeadFeetP2P()
    localLeadFeetSeq = localLeadFeetSeq + 1
    if type(httpRequest) ~= "function" then
        return
    end
    local seq = localLeadFeetSeq
    local payload = HttpService:JSONEncode({
        uid = tostring(LocalPlayer.UserId),
        lfSeq = seq
    })
    for _, relayBase in ipairs(P2P_RELAYS) do
        local relayUrl = relayBase .. "/" .. P2P_LEADFEET_TOPIC
        task.spawn(function()
            pcall(httpRequest, {
                Url = relayUrl,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "text/plain",
                    ["Title"] = "VBLLF",
                    ["Priority"] = "default"
                },
                Body = payload
            })
        end)
    end
end

-- 1. Zero-latency replicated position delta + velocity detector (with Spawn/Round Teleport Filter):
table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
    local now = os.clock()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if char and root and hum and hum.Health > 0 then
                local curPos = root.Position
                local curY = curPos.Y
                local st = peerPhysicsState[p]
                if not st or st.char ~= char then
                    peerPhysicsState[p] = {
                        char = char,
                        lastPos = curPos,
                        lastY = curY,
                        lastTime = now,
                        prevVelY = 0,
                        airFrames = 0,
                        downFrames = 0,
                        wasJumpingAttr = false,
                        peakAirY = curY,
                        wasInAir = false,
                        ignoreUntil = now + 1.0
                    }
                else
                    local elapsed = now - st.lastTime
                    if elapsed >= 0.014 then
                        local deltaVec = curPos - st.lastPos
                        local dY = curY - st.lastY
                        local dXZ = Vector3.new(deltaVec.X, 0, deltaVec.Z).Magnitude
                        local horizSpeed = dXZ / elapsed

                        -- SPAWN / ROUND TELEPORT FILTER:
                        -- If the player moved >13.5 studs in a single frame, or snapped horizontally (>6.5 studs in 1 frame / >60 st/s),
                        -- or we are inside a round transition grace period, it is a server teleport, NOT Lead Feet!
                        local isTeleport = (deltaVec.Magnitude > 13.5)
                            or (dXZ > 6.5)
                            or (math.abs(dY) > 13.0)
                            or (horizSpeed > 60.0)
                            or (elapsed > 0.25)

                        if isTeleport or now < globalLeadFeetIgnoreUntil or now < (st.ignoreUntil or 0) then
                            st.wasInAir = false
                            st.wasJumpingAttr = false
                            st.airFrames = 0
                            st.downFrames = 0
                            st.prevVelY = 0
                            st.peakAirY = curY
                            if isTeleport then
                                st.ignoreUntil = now + 0.85
                            end
                            st.lastPos = curPos
                            st.lastY = curY
                            st.lastTime = now
                        else
                            local posVelY = dY / elapsed
                            local propVelY = root.AssemblyLinearVelocity.Y
                            local effectiveVelY = math.min(posVelY, propVelY)

                            local isJumpingAttr = (char:GetAttribute("Jumping") == true)
                            local inAir = (hum.FloorMaterial == Enum.Material.Air) or isJumpingAttr

                            if inAir then
                                if not st.wasInAir then
                                    st.wasInAir = true
                                    st.airFrames = 1
                                    st.downFrames = 0
                                    st.peakAirY = curY
                                    st.wasJumpingAttr = isJumpingAttr or (posVelY > 8.0)
                                else
                                    st.airFrames = st.airFrames + 1
                                    if isJumpingAttr or posVelY > 8.0 then
                                        st.wasJumpingAttr = true
                                    end
                                    if curY > st.peakAirY then
                                        st.peakAirY = curY
                                    end
                                end
                            end

                            local dropFromPeak = st.peakAirY - curY

                            -- Count consecutive frames of genuine high-speed downward slam (non-teleport)
                            if st.wasInAir and st.wasJumpingAttr and effectiveVelY <= -115 and dY < -1.0 and horizSpeed <= 52.0 then
                                st.downFrames = st.downFrames + 1
                            elseif effectiveVelY > -80 then
                                st.downFrames = 0
                            end

                            -- Require genuine jump arc (>= 3 airborne frames, Jumping attribute/upward arc, >= 2 consecutive slam frames, and >= 2.2 studs drop)
                            if st.wasInAir and st.wasJumpingAttr and st.airFrames >= 3 and st.downFrames >= 2 and dropFromPeak >= 2.2 then
                                st.wasJumpingAttr = false
                                st.downFrames = 0
                                triggerPeerLeadFeetFX(p)
                            end

                            if not inAir and math.abs(posVelY) < 4.0 then
                                st.wasInAir = false
                                st.wasJumpingAttr = false
                                st.airFrames = 0
                                st.downFrames = 0
                                st.peakAirY = curY
                            end

                            st.prevVelY = effectiveVelY
                            st.lastPos = curPos
                            st.lastY = curY
                            st.lastTime = now
                        end
                    end
                end
            else
                peerPhysicsState[p] = nil
            end
        end
    end
end))

-- 2. P2P network listener via multi-relay ntfy (syncs both Lead Feet FX and Visual Tab P2P profiles across script users!)
do
    local startUnix = os.time()
    for idx, relayBase in ipairs(P2P_RELAYS) do
        local relayUrl = relayBase .. "/" .. P2P_LEADFEET_TOPIC
        local pollInterval = (idx <= 2) and 1.5 or 3.2
        task.spawn(function()
            local sinceParam = "10m"
            while _G.__YDX_VBL_HitboxToken == scriptRunToken do
                local ok, rawBody = pcall(function()
                    if type(httpRequest) == "function" then
                        local r = httpRequest({
                            Url = relayUrl .. "/json?poll=1&since=" .. sinceParam,
                            Method = "GET"
                        })
                        return r and r.Body
                    else
                        return game:HttpGet(relayUrl .. "/json?poll=1&since=" .. sinceParam)
                    end
                end)
                if ok and type(rawBody) == "string" and #rawBody > 0 then
                    for line in rawBody:gmatch("[^\r\n]+") do
                        local okLine, env = pcall(function()
                            return HttpService:JSONDecode(line)
                        end)
                        if okLine and type(env) == "table" then
                            if env.id then
                                sinceParam = tostring(env.id)
                            end
                            if env.event == "message" and type(env.message) == "string" then
                                local okMsg, msgData = pcall(function()
                                    return HttpService:JSONDecode(env.message)
                                end)
                                if okMsg and type(msgData) == "table" and msgData.uid then
                                    local uidStr = tostring(msgData.uid)
                                    if uidStr ~= tostring(LocalPlayer.UserId) then
                                        if msgData.lfSeq then
                                            local seq = tonumber(msgData.lfSeq) or 0
                                            local isRecent = (type(env.time) ~= "number") or ((os.time() - env.time) <= 8) or (env.time >= startUnix)
                                            if seq > (peerLeadFeetLastSeq[uidStr] or 0) then
                                                peerLeadFeetLastSeq[uidStr] = seq
                                                if isRecent then
                                                    local peerPlayer = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
                                                    if peerPlayer then
                                                        triggerPeerLeadFeetFX(peerPlayer)
                                                    end
                                                end
                                            end
                                        end
                                        if type(msgData.vis) == "table" and type(handleIncomingVisualP2P) == "function" then
                                            pcall(handleIncomingVisualP2P, uidStr, msgData)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                task.wait(pollInterval)
            end
        end)
    end
end

local function activateLeadFeet()
    if not Config.LeadFeetEnabled then
        return
    end
    local now = os.clock()
    if now - lastLeadFeetTime < Config.LeadFeetCooldown then
        return
    end
    if not isPlayerInAir() then
        return
    end

    local char = LocalPlayer.Character
    local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and root and hum) then
        return
    end

    lastLeadFeetTime = now

    if activeLeadFeetConn then
        pcall(function() activeLeadFeetConn:Disconnect() end)
        activeLeadFeetConn = nil
    end

    -- Exact replica of ReplicatedStorage.Content.Ability.LeadFeet.OnActivation:
    setGameBusy(false)

    -- 1. Play LeadFeetFX locally & broadcast via P2P so everyone using the script sees & hears it!
    playExactLeadFeetFX(LocalPlayer, char, root, true)
    broadcastLeadFeetP2P()

    -- 2. Stop Jump controller loop immediately (`u3.stop()`) so Jump.Physics stops overriding AssemblyLinearVelocity!
    pcall(function()
        withNormalIdentity(function()
            if JumpMod and type(JumpMod.stop) == "function" then
                JumpMod.stop()
            end
        end)
    end)

    setGameBusy(true)

    local endTime = os.clock() + (Config.LeadFeetDuration or 2.0)
    local accel = Config.LeadFeetAcceleration or -10000
    local termVel = -math.abs(Config.LeadFeetTerminalVelocity or -300)

    -- Apply first-frame downward impulse immediately so there's zero frame delay
    local initVel = root.AssemblyLinearVelocity
    local firstY = math.max(initVel.Y + accel * (1 / 60), termVel)
    root.AssemblyLinearVelocity = Vector3.new(initVel.X, firstY, initVel.Z)

    -- 3. Exact Heartbeat loop from LeadFeet.OnActivation (lines 48-61):
    activeLeadFeetConn = RunService.Heartbeat:Connect(function(dt)
        if not (char.Parent and root.Parent and hum.Parent) then
            setGameBusy(false)
            if activeLeadFeetConn then
                activeLeadFeetConn:Disconnect()
                activeLeadFeetConn = nil
            end
            return
        end

        local timedOut = endTime <= os.clock()
        if hum.FloorMaterial ~= Enum.Material.Air or timedOut then
            setGameBusy(false)
            if activeLeadFeetConn then
                activeLeadFeetConn:Disconnect()
                activeLeadFeetConn = nil
            end
            return
        end

        local curVel = root.AssemblyLinearVelocity
        local nextY = math.max(curVel.Y + accel * dt, termVel)
        root.AssemblyLinearVelocity = Vector3.new(curVel.X, nextY, curVel.Z)
    end)
end

-- ============================================================================
-- 5B. FREE SHIFTLOCK + INSTANT JUMP SNAP TO MOUSE
-- ============================================================================
-- Behavior when Config.FreeShiftLockEnabled == true:
--   * While ShiftLock (Trava Shift / MouseLock) is active on the ground:
--     The camera stays locked to the mouse as usual, but the character does NOT
--     follow the mouse (UserGameSettings.RotationType is forced to MovementRelative
--     and AutoRotate stays true on the ground, just like when ShiftLock is off).
--   * The exact instant you JUMP while ShiftLock is active:
--     Your character snaps 100% instantaneously to face the camera/mouse look
--     direction (`CFrame.Angles(0, camYaw, 0)`) and stays locked in that
--     direction throughout the jump so your Spike / Block / Set aims directly
--     where your mouse was pointing!
-- ============================================================================
local isBindingFreeShiftKey = false
local wasInJumpLastFrame = false
local lockedAirYaw = nil
local OriginalEnterJumpState = JumpValidationMod and JumpValidationMod.enterJumpState

local function isShiftLockActive()
    if MouseLockControllerMod and type(MouseLockControllerMod.Enabled) == "function" then
        local ok, enabled = pcall(withNormalIdentity, MouseLockControllerMod.Enabled)
        if ok and type(enabled) == "boolean" then
            return enabled
        end
    end
    if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
        return true
    end
    if UserGameSettings and UserGameSettings.RotationType == Enum.RotationType.CameraRelative then
        return true
    end
    return false
end

local function getCameraFlatYaw()
    local cam = workspace.CurrentCamera
    if not cam then
        return nil
    end
    local look = cam.CFrame.LookVector
    local flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.001 then
        local _, y, _ = cam.CFrame.Rotation:ToOrientation()
        return y
    end
    return math.atan2(-flat.X, -flat.Z)
end

local function snapCharacterToCameraYaw(yawOverride)
    local char = LocalPlayer.Character
    local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    if not root then
        return nil
    end
    local yaw = yawOverride or getCameraFlatYaw()
    if not yaw then
        return nil
    end
    local rot = CFrame.Angles(0, yaw, 0)
    root.CFrame = CFrame.new(root.Position) * rot
    if JumpMod and JumpMod._CachedContext and JumpMod._CachedContext.State then
        JumpMod._CachedContext.State.CameraDirection = rot
    end
    return yaw
end

if JumpValidationMod and type(OriginalEnterJumpState) == "function" then
    JumpValidationMod.enterJumpState = function(ctx, ...)
        local res = withNormalIdentity(OriginalEnterJumpState, ctx, ...)
        if Config.FreeShiftLockEnabled and isShiftLockActive() then
            local yaw = snapCharacterToCameraYaw()
            lockedAirYaw = yaw
            wasInJumpLastFrame = true
            local hum = ctx and ctx.Client and ctx.Client.Humanoid
                or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"))
            if hum and not (ctx and ctx.Properties and ctx.Properties.IsRedirect) then
                hum.AutoRotate = false
            end
        end
        return res
    end
end

RunService:BindToRenderStep("YDX_VBL_FreeShiftLock", Enum.RenderPriority.Camera.Value + 2, function()
    if not Config.FreeShiftLockEnabled then
        wasInJumpLastFrame = false
        lockedAirYaw = nil
        return
    end

    local char = LocalPlayer.Character
    local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (char and root and hum) then
        wasInJumpLastFrame = false
        lockedAirYaw = nil
        return
    end

    local shiftLocked = isShiftLockActive()
    if not shiftLocked then
        wasInJumpLastFrame = false
        lockedAirYaw = nil
        return
    end

    -- Keep camera locked in ShiftLock, but stop Roblox's PlayerModule from rotating the character toward the mouse!
    if UserGameSettings and UserGameSettings.RotationType == Enum.RotationType.CameraRelative then
        UserGameSettings.RotationType = Enum.RotationType.MovementRelative
    end

    local jumpingNow = isPlayerInAir()
    local isDiving = (HandlersMod and HandlersMod.States and type(HandlersMod.States.IsDiving) == "function" and HandlersMod.States.IsDiving()) or false

    if jumpingNow then
        if not wasInJumpLastFrame then
            -- Instant transition from ground -> air: snap character immediately to mouse/camera direction!
            wasInJumpLastFrame = true
            lockedAirYaw = snapCharacterToCameraYaw()
        elseif lockedAirYaw then
            local ctx = JumpMod and JumpMod._CachedContext
            local isRedirect = ctx and ctx.Properties and ctx.Properties.IsRedirect
            if not isRedirect then
                hum.AutoRotate = false
                root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, lockedAirYaw, 0)
            end
        end
    else
        wasInJumpLastFrame = false
        lockedAirYaw = nil
        -- On the ground: walk/turn freely with WASD without facing the mouse
        if not isDiving and not char:GetAttribute("IsWatchingCharacter") then
            hum.AutoRotate = true
        end
    end
end)

table.insert(Connections, UserGameSettings and UserGameSettings:GetPropertyChangedSignal("RotationType"):Connect(function()
    if Config.FreeShiftLockEnabled and isShiftLockActive() then
        if UserGameSettings.RotationType == Enum.RotationType.CameraRelative then
            UserGameSettings.RotationType = Enum.RotationType.MovementRelative
        end
    end
end) or nil)

local function attachCharacterJumpSnapWatcher(char)
    if not char then return end
    table.insert(Connections, char:GetAttributeChangedSignal("Jumping"):Connect(function()
        if Config.FreeShiftLockEnabled and char:GetAttribute("Jumping") == true and isShiftLockActive() then
            wasInJumpLastFrame = true
            lockedAirYaw = snapCharacterToCameraYaw()
        end
    end))
    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
    if hum then
        table.insert(Connections, hum.StateChanged:Connect(function(_, newState)
            if Config.FreeShiftLockEnabled and newState == Enum.HumanoidStateType.Jumping and isShiftLockActive() then
                wasInJumpLastFrame = true
                lockedAirYaw = snapCharacterToCameraYaw()
            end
        end))
    end
end

if LocalPlayer.Character then
    attachCharacterJumpSnapWatcher(LocalPlayer.Character)
end
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(attachCharacterJumpSnapWatcher))

-- ============================================================================
-- 5C. SMOOTH BALL TRAJECTORY PREDICTION & PLAYER HEAD AIM LINES
-- ============================================================================
local PRED_MAX_STEPS = 32
local PRED_STEP_DT = 0.055 -- Simulates up to ~1.76s ahead with smooth curve segments

local visualsContainer = nil
local visualsOriginPart = nil
local predAttachments = {}
local predBeams = {}
local predLandingOuterRing = nil
local predLandingInnerDot = nil
local headAimPool = {}      -- [Player] = { Att0 = Attachment, Att1 = Attachment, Beam = Beam }
local ballVelHistory = {}   -- [Model] = { lastPos = Vector3, lastTime = number, vel = Vector3 }

local COLOR_PRED_START = Color3.fromRGB(70, 225, 255) -- Soft Sky Cyan
local COLOR_PRED_END   = Color3.fromRGB(75, 255, 165) -- Soft Mint Green
local COLOR_AIM_START  = Color3.fromRGB(255, 75, 125) -- Vibrant Coral Rose
local COLOR_AIM_END    = Color3.fromRGB(255, 210, 115) -- Soft Warm Gold

local function lerpColor3(c0, c1, alpha)
    alpha = math.clamp(alpha, 0, 1)
    return Color3.new(
        c0.R + (c1.R - c0.R) * alpha,
        c0.G + (c1.G - c0.G) * alpha,
        c0.B + (c1.B - c0.B) * alpha
    )
end

local function ensureVisualsOrigin()
    local cam = workspace.CurrentCamera or workspace
    if visualsOriginPart and visualsOriginPart.Parent and visualsContainer and visualsContainer.Parent == cam then
        return visualsOriginPart
    end

    if visualsContainer then
        pcall(function() visualsContainer:Destroy() end)
    end
    table.clear(predAttachments)
    table.clear(predBeams)
    table.clear(headAimPool)

    visualsContainer = Instance.new("Folder")
    visualsContainer.Name = "YDX_VBL_Visuals"
    visualsContainer.Parent = cam

    visualsOriginPart = Instance.new("Part")
    visualsOriginPart.Name = "YDX_VisualOrigin"
    visualsOriginPart.Size = Vector3.new(0.1, 0.1, 0.1)
    visualsOriginPart.CFrame = CFrame.new(0, 0, 0)
    visualsOriginPart.Anchored = true
    visualsOriginPart.CanCollide = false
    visualsOriginPart.CanQuery = false
    visualsOriginPart.CanTouch = false
    visualsOriginPart.Massless = true
    visualsOriginPart.CastShadow = false
    visualsOriginPart.Transparency = 1
    visualsOriginPart.Parent = visualsContainer

    for i = 1, PRED_MAX_STEPS + 1 do
        local att = Instance.new("Attachment")
        att.Name = "PredAtt_" .. tostring(i)
        att.Parent = visualsOriginPart
        predAttachments[i] = att
    end

    for i = 1, PRED_MAX_STEPS do
        local alpha0 = (i - 1) / PRED_MAX_STEPS
        local alpha1 = i / PRED_MAX_STEPS
        local col0 = lerpColor3(COLOR_PRED_START, COLOR_PRED_END, alpha0)
        local col1 = lerpColor3(COLOR_PRED_START, COLOR_PRED_END, alpha1)

        local t0 = 0.15 + alpha0 * 0.55
        local t1 = 0.15 + alpha1 * 0.55

        local beam = Instance.new("Beam")
        beam.Name = "PredBeam_" .. tostring(i)
        beam.Attachment0 = predAttachments[i]
        beam.Attachment1 = predAttachments[i + 1]
        beam.FaceCamera = true
        beam.Segments = 1
        beam.Width0 = 0.24 - (alpha0 * 0.10)
        beam.Width1 = 0.24 - (alpha1 * 0.10)
        beam.LightEmission = 0.85
        beam.LightInfluence = 0
        beam.Color = ColorSequence.new(col0, col1)
        beam.Transparency = NumberSequence.new(t0, t1)
        beam.Enabled = false
        beam.Parent = visualsOriginPart
        predBeams[i] = beam
    end

    -- Sleek landing indicator on the court floor (hollow glowing ring + soft center dot)
    predLandingOuterRing = Instance.new("CylinderHandleAdornment")
    predLandingOuterRing.Name = "PredLandingRing"
    predLandingOuterRing.Adornee = visualsOriginPart
    predLandingOuterRing.InnerRadius = 1.35
    predLandingOuterRing.Radius = 1.65
    predLandingOuterRing.Height = 0.04
    predLandingOuterRing.Color3 = COLOR_PRED_END
    predLandingOuterRing.Transparency = 0.20
    predLandingOuterRing.AlwaysOnTop = false
    predLandingOuterRing.ZIndex = 1
    predLandingOuterRing.Visible = false
    predLandingOuterRing.Parent = visualsContainer

    predLandingInnerDot = Instance.new("CylinderHandleAdornment")
    predLandingInnerDot.Name = "PredLandingDot"
    predLandingInnerDot.Adornee = visualsOriginPart
    predLandingInnerDot.InnerRadius = 0
    predLandingInnerDot.Radius = 0.32
    predLandingInnerDot.Height = 0.05
    predLandingInnerDot.Color3 = Color3.fromRGB(200, 255, 225)
    predLandingInnerDot.Transparency = 0.25
    predLandingInnerDot.AlwaysOnTop = false
    predLandingInnerDot.ZIndex = 1
    predLandingInnerDot.Visible = false
    predLandingInnerDot.Parent = visualsContainer

    return visualsOriginPart
end

local function hideBallPredictionVisuals()
    for i = 1, #predBeams do
        if predBeams[i] then
            predBeams[i].Enabled = false
        end
    end
    if predLandingOuterRing then
        predLandingOuterRing.Visible = false
    end
    if predLandingInnerDot then
        predLandingInnerDot.Visible = false
    end
end

local function hideAllHeadAimLines()
    for _, entry in pairs(headAimPool) do
        if entry and entry.Cylinder then
            entry.Cylinder.Transparency = 1
            entry.Cylinder.Parent = nil
        end
    end
end

local function getActiveBallVelocity(ballModel, primaryPart)
    -- 1. Try reading directly from the game's client Ball wrapper (`BallClassMod.All` / `BallControllerMod.ActiveBalls`)
    if BallClassMod and type(BallClassMod.All) == "table" then
        for _, wrapper in pairs(BallClassMod.All) do
            if type(wrapper) == "table" and wrapper.Ball == ballModel and typeof(wrapper.Velocity) == "Vector3" then
                if wrapper.Velocity.Magnitude > 0.05 then
                    return wrapper.Velocity
                end
            end
        end
    end
    if BallControllerMod and type(BallControllerMod.ActiveBalls) == "table" then
        for _, wrapper in pairs(BallControllerMod.ActiveBalls) do
            if type(wrapper) == "table" and wrapper.Ball == ballModel and typeof(wrapper.Velocity) == "Vector3" then
                if wrapper.Velocity.Magnitude > 0.05 then
                    return wrapper.Velocity
                end
            end
        end
    end

    -- 2. Fallback: frame-to-frame smoothed position derivative
    local now = os.clock()
    local curPos = primaryPart.Position
    local tracker = ballVelHistory[ballModel]
    if not tracker then
        ballVelHistory[ballModel] = {
            lastPos = curPos,
            lastTime = now,
            vel = primaryPart.AssemblyLinearVelocity
        }
        return primaryPart.AssemblyLinearVelocity
    end

    local dt = now - tracker.lastTime
    if dt >= 0.008 then
        local rawVel = (curPos - tracker.lastPos) / dt
        if dt < 0.25 and rawVel.Magnitude < 500 then
            tracker.vel = tracker.vel:Lerp(rawVel, 0.55)
        else
            tracker.vel = rawVel
        end
        tracker.lastPos = curPos
        tracker.lastTime = now
    end
    return tracker.vel
end

local function queryFloorHeightAt(pos)
    if PhysicsMod and type(PhysicsMod.calculateFloorHeight) == "function" then
        local ok, h = pcall(withNormalIdentity, PhysicsMod.calculateFloorHeight, pos)
        if ok and type(h) == "number" then
            return h
        end
    end
    return 0
end

local function updateBallPredictionVisual()
    if not Config.BallPredictionEnabled then
        hideBallPredictionVisuals()
        return
    end

    local balls = CollectionService:GetTagged("Ball")
    if #balls == 0 then
        hideBallPredictionVisuals()
        return
    end

    -- Pick the primary active ball (closest moving ball or first valid ball)
    local bestBall = nil
    local bestPrimary = nil
    local bestVel = nil
    for _, ballModel in ipairs(balls) do
        local primary = ballModel.PrimaryPart or ballModel:FindFirstChildWhichIsA("BasePart")
        if primary then
            local vel = getActiveBallVelocity(ballModel, primary)
            if not bestBall or (vel and vel.Magnitude > (bestVel and bestVel.Magnitude or 0)) then
                bestBall = ballModel
                bestPrimary = primary
                bestVel = vel
            end
        end
    end

    if not (bestBall and bestPrimary and bestVel) or bestVel.Magnitude < 2.2 then
        hideBallPredictionVisuals()
        return
    end

    ensureVisualsOrigin()

    local timeScale = ReplicatedStorage:GetAttribute("GlobalTimeScale") or 1
    local stepDt = PRED_STEP_DT * timeScale
    local curPos = bestPrimary.Position
    local curVel = bestVel
    local ballRadius = math.max(bestPrimary.Size.Y * 0.5, 1.1)

    local points = { curPos }
    local landingPos = nil
    local dummyBallCtx = {
        Ball = bestBall,
        Velocity = curVel
    }

    for step = 1, PRED_MAX_STEPS do
        local nextPos = nil
        local nextVel = nil
        local hitDetected = false

        if PhysicsMod and type(PhysicsMod.calculateBallPhysics) == "function" then
            dummyBallCtx.Velocity = curVel
            local ok, res = pcall(withNormalIdentity, PhysicsMod.calculateBallPhysics, stepDt, curVel, curPos, dummyBallCtx)
            if ok and type(res) == "table" and typeof(res.Goal) == "Vector3" and typeof(res.Velocity) == "Vector3" then
                nextPos = curPos + res.Goal
                nextVel = res.Velocity
                if res.Hit then
                    hitDetected = true
                end
            end
        end

        if not nextPos then
            -- Smooth parabolic fallback matching Volleyball Legends gravity
            local grav = Vector3.new(0, -workspace.Gravity * 0.36, 0)
            nextVel = curVel + grav * stepDt
            nextPos = curPos + ((curVel + nextVel) * 0.5) * stepDt
        end

        local floorY = queryFloorHeightAt(nextPos)
        local floorContactY = floorY + ballRadius

        if nextPos.Y <= floorContactY then
            local dy = curPos.Y - nextPos.Y
            local alpha = (dy > 0.0001) and math.clamp((curPos.Y - floorContactY) / dy, 0, 1) or 1
            local hitPoint = curPos:Lerp(nextPos, alpha)
            table.insert(points, hitPoint)
            landingPos = Vector3.new(hitPoint.X, floorY + 0.06, hitPoint.Z)
            break
        end

        table.insert(points, nextPos)

        if hitDetected and nextPos.Y <= (floorY + ballRadius + 1.5) then
            landingPos = Vector3.new(nextPos.X, floorY + 0.06, nextPos.Z)
            break
        end

        curPos = nextPos
        curVel = nextVel
        if curVel.Magnitude < 1.0 then
            break
        end
    end

    local numSegments = math.min(#points - 1, PRED_MAX_STEPS)
    if numSegments < 1 then
        hideBallPredictionVisuals()
        return
    end

    for i = 1, numSegments + 1 do
        predAttachments[i].WorldPosition = points[i]
    end

    for i = 1, PRED_MAX_STEPS do
        local beam = predBeams[i]
        if i <= numSegments then
            local a0 = (i - 1) / numSegments
            local a1 = i / numSegments
            beam.Color = ColorSequence.new(
                lerpColor3(COLOR_PRED_START, COLOR_PRED_END, a0),
                lerpColor3(COLOR_PRED_START, COLOR_PRED_END, a1)
            )
            beam.Transparency = NumberSequence.new(0.12 + a0 * 0.55, 0.12 + a1 * 0.55)
            beam.Enabled = true
        else
            beam.Enabled = false
        end
    end

    if landingPos and predLandingOuterRing and predLandingInnerDot and Config.BallLandingRingEnabled then
        local ringCF = CFrame.new(landingPos) * CFrame.Angles(math.rad(90), 0, 0)
        local pulse = 1.0 + 0.08 * math.sin(os.clock() * 7.0)
        predLandingOuterRing.InnerRadius = 1.30 * pulse
        predLandingOuterRing.Radius = 1.60 * pulse
        predLandingOuterRing.CFrame = ringCF
        predLandingOuterRing.Visible = true

        predLandingInnerDot.CFrame = ringCF
        predLandingInnerDot.Visible = true
    else
        if predLandingOuterRing then predLandingOuterRing.Visible = false end
        if predLandingInnerDot then predLandingInnerDot.Visible = false end
    end
end

local function applyAimCylinderStyle(cyl)
    if not cyl then return end
    local vis = math.clamp(tonumber(Config.HeadLookLineVisibility) or 0.85, 0, 1)
    if not Config.HeadLookDirectionEnabled or vis <= 0 then
        cyl.Transparency = 1
        cyl.Parent = nil
        return
    end
    local thick = math.clamp(tonumber(Config.HeadLookLineThickness) or 0.18, 0.04, 1.0)
    local lineLen = math.clamp(tonumber(Config.HeadLookLineLength) or 22.0, 6.0, 50.0)
    -- Uniform opacity across the entire 3D cylinder (NO fade-out!)
    cyl.Transparency = math.clamp(1.0 - vis, 0, 1)
    cyl.Size = Vector3.new(lineLen, thick, thick)
    cyl.Color = COLOR_AIM_START
end

local function refreshAllAimBeamStyles()
    for _, entry in pairs(headAimPool) do
        if entry and entry.Cylinder then
            applyAimCylinderStyle(entry.Cylinder)
        end
    end
end

local function getOrCreateHeadAimEntry(player)
    ensureVisualsOrigin()
    local entry = headAimPool[player]
    if entry and entry.Cylinder then
        return entry
    end

    local cyl = Instance.new("Part")
    cyl.Name = "AimCylinder_" .. tostring(player.UserId)
    cyl.Shape = Enum.PartType.Cylinder
    cyl.Material = Enum.Material.Neon
    cyl.Color = COLOR_AIM_START
    cyl.Anchored = true
    cyl.CanCollide = false
    cyl.CanQuery = false
    cyl.CanTouch = false
    cyl.CastShadow = false
    cyl.Massless = true
    cyl.Transparency = 1
    cyl.Parent = nil

    entry = {
        Cylinder = cyl,
        SmoothedDir = nil
    }
    headAimPool[player] = entry
    return entry
end

-- Computes the true whole-body aim/hit direction of a character instead of relying on
-- the animated Head part (which twists sideways during Spike/Set/Block animations!).
-- Combines HumanoidRootPart + UpperTorso + LowerTorso horizontal facing vectors so it
-- always points in the true direction the player's body will hit the ball.
local function computeCharacterBodyAimDirection(char, root, head)
    local sumX, sumZ = 0, 0

    local function addPartFlatLook(part, weight)
        if part and part:IsA("BasePart") then
            local lv = part.CFrame.LookVector
            local flat = Vector3.new(lv.X, 0, lv.Z)
            local mag = flat.Magnitude
            if mag > 0.001 then
                sumX = sumX + (flat.X / mag) * weight
                sumZ = sumZ + (flat.Z / mag) * weight
            end
        end
    end

    -- HumanoidRootPart is the authoritative physics/server hit direction in Volleyball Legends (weight 3.0)
    -- LowerTorso & UpperTorso/Torso anchor the full body posture (weight 1.25 each)
    addPartFlatLook(root, 3.0)
    addPartFlatLook(char:FindFirstChild("LowerTorso"), 1.25)
    addPartFlatLook(char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"), 1.0)

    local combined = Vector3.new(sumX, 0, sumZ)
    if combined.Magnitude < 0.001 then
        local fallback = (root and root.CFrame.LookVector) or (head and head.CFrame.LookVector) or Vector3.new(0, 0, -1)
        local flatFb = Vector3.new(fallback.X, 0, fallback.Z)
        if flatFb.Magnitude > 0.001 then
            return flatFb.Unit
        end
        return Vector3.new(0, 0, -1)
    end
    return combined.Unit
end

local function updatePlayerHeadAimLines()
    local vis = math.clamp(tonumber(Config.HeadLookLineVisibility) or 0.85, 0, 1)
    if not Config.HeadLookDirectionEnabled or vis <= 0 then
        hideAllHeadAimLines()
        return
    end

    ensureVisualsOrigin()
    local lineLen = math.clamp(tonumber(Config.HeadLookLineLength) or 22.0, 6.0, 50.0)
    local thick = math.clamp(tonumber(Config.HeadLookLineThickness) or 0.18, 0.04, 1.0)
    local activePlayers = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local char = p.Character
            local root = char and (char.PrimaryPart or char:FindFirstChild("HumanoidRootPart"))
            local head = char and char:FindFirstChild("Head")
            local upperTorso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local anchorPart = root or upperTorso or head
            if anchorPart and anchorPart:IsA("BasePart") and (not hum or hum.Health > 0) then
                activePlayers[p] = true
                local entry = getOrCreateHeadAimEntry(p)
                local rawDir = computeCharacterBodyAimDirection(char, root or anchorPart, head)
                local lookDir = rawDir
                if entry.SmoothedDir then
                    if entry.SmoothedDir:Dot(rawDir) < 0.75 then
                        lookDir = rawDir
                    else
                        local lerped = entry.SmoothedDir:Lerp(rawDir, 0.55)
                        if lerped.Magnitude > 0.001 then
                            lookDir = lerped.Unit
                        end
                    end
                end
                entry.SmoothedDir = lookDir

                -- Glue cylinder origin directly to the character's Head (while keeping whole-body aim direction)
                local headOrigin = (head and head.Position) or (upperTorso and (upperTorso.Position + Vector3.new(0, 1.2, 0))) or (root and (root.Position + Vector3.new(0, 1.5, 0))) or anchorPart.Position
                local startOffset = (head and math.max(0.35, (head.Size.Z * 0.5) - 0.05)) or 0.45
                local startPos = headOrigin + lookDir * startOffset
                local midPos = startPos + lookDir * (lineLen * 0.5)

                local cyl = entry.Cylinder
                cyl.Size = Vector3.new(lineLen, thick, thick)
                -- Roblox Cylinder height axis is local +X; rotate lookAt (-Z) by +90 deg Y so +X aligns with lookDir
                cyl.CFrame = CFrame.lookAt(midPos, midPos + lookDir) * CFrame.Angles(0, math.rad(90), 0)
                cyl.Transparency = math.clamp(1.0 - vis, 0, 1)
                if cyl.Parent ~= visualsContainer then
                    cyl.Parent = visualsContainer
                end
            end
        end
    end

    for p, entry in pairs(headAimPool) do
        if not activePlayers[p] and entry and entry.Cylinder then
            entry.Cylinder.Transparency = 1
            entry.Cylinder.Parent = nil
        end
    end
end

table.insert(Connections, Players.PlayerRemoving:Connect(function(p)
    local entry = headAimPool[p]
    if entry then
        pcall(function() if entry.Cylinder then entry.Cylinder:Destroy() end end)
        headAimPool[p] = nil
    end
    peerPhysicsState[p] = nil
    peerLeadFeetLastTrigger[p] = nil
end))

-- ============================================================================
-- 6. yDxHook UI Library (Minimalist Layout + Non-Blocking World Clicks)
-- ============================================================================
local guiParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
local oldGui = guiParent:FindFirstChild("YDX_VBL_HitboxGui")
if oldGui then
    pcall(function() oldGui:Destroy() end)
end

if getgenv and getgenv().library and type(getgenv().library.Unload) == "function" then
    pcall(function() getgenv().library:Unload() end)
end

if type(cleardrawcache) == "function" then
    pcall(cleardrawcache)
end

local isInitializingUI = true

local YDXHOOK_PASTE_URL = "https://pastefy.app/hmlJxCKY/raw"
local YDXHOOK_RAW_URL = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/scripts/ydxhooklib.lua"
local ydxLibSource = _G.__YDX_HOOKLIB_SRC
if (type(ydxLibSource) ~= "string" or #ydxLibSource < 1000) and type(isfile) == "function" and type(readfile) == "function" and isfile("ydxhooklib_cache.lua") then
    pcall(function()
        ydxLibSource = readfile("ydxhooklib_cache.lua")
    end)
end
if type(ydxLibSource) ~= "string" or #ydxLibSource < 1000 then
    pcall(function()
        ydxLibSource = game:HttpGet(YDXHOOK_PASTE_URL)
    end)
end
if type(ydxLibSource) ~= "string" or #ydxLibSource < 1000 then
    pcall(function()
        ydxLibSource = game:HttpGet(YDXHOOK_RAW_URL)
    end)
end
if (type(ydxLibSource) ~= "string" or #ydxLibSource < 1000) and type(isfile) == "function" and type(readfile) == "function" and isfile("ydxhooklib.lua") then
    pcall(function()
        ydxLibSource = readfile("ydxhooklib.lua")
    end)
end
if type(ydxLibSource) == "string" and #ydxLibSource >= 1000 then
    _G.__YDX_HOOKLIB_SRC = ydxLibSource
    if type(writefile) == "function" then
        pcall(writefile, "ydxhooklib_cache.lua", ydxLibSource)
    end
end

local library = loadstring(ydxLibSource)({
    cheatname = "ydxhook",
    gamename = "Volleyball Legends"
})
library:init()

local menu = library.NewWindow({
    title = "yDxHook | Volleyball Legends",
    size = UDim2.new(0, 485, 0, 355)
})

-- Tabs
local MainTab = menu:AddTab("Main", 1)
local VisualTab = menu:AddTab("Visual", 2)
local MiscTab = menu:AddTab("Misc", 3)
local SettingsTab = library:CreateSettingsTab(menu)

-- Symmetrical, Minimalist 2x2 Section Layout
local HitboxSection = MainTab:AddSection("Ball Hitbox", 1)
local BallVisSection = MainTab:AddSection("Ball Visuals & Predict", 1)
local LeadFeetSection = MainTab:AddSection("Movement & Slam", 2)
local AimSection = MainTab:AddSection("Body Aim Cylinder (3D)", 2)

-- 1. Ball Hitbox Section (Left Top)
local hitboxToggle = HitboxSection:AddToggle({
    text = "Enable Hitbox",
    flag = "vbl_hitbox_enabled",
    state = Config.Enabled,
    callback = function(bool)
        Config.Enabled = bool
        flushCachedHitbox()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

hitboxToggle:AddBind({
    text = "Hitbox Toggle",
    flag = "vbl_hitbox_toggle_bind",
    bind = Enum.KeyCode.H,
    mode = "toggle",
    callback = function(bool)
        if isInitializingUI then return end
        if hitboxToggle.state ~= bool then
            hitboxToggle:SetState(bool)
        end
    end
})

local hitReachSlider = HitboxSection:AddSlider({
    text = "Hit Reach",
    flag = "vbl_hitbox_reach",
    suffix = " studs",
    min = 2,
    max = 30,
    increment = 0.5,
    value = math.clamp(Config.SphereDiameter * 0.5, 2, 30),
    callback = function(val)
        Config.SphereDiameter = math.clamp((tonumber(val) or 11) * 2.0, 4.0, 60.0)
        flushCachedHitbox()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

local function stepHitboxReach(delta)
    local curReach = (hitReachSlider and tonumber(hitReachSlider.value)) or math.clamp(Config.SphereDiameter * 0.5, 2, 30)
    local newReach = math.clamp(math.floor((curReach + delta) * 2 + 0.5) / 2, 2, 30)
    if hitReachSlider and type(hitReachSlider.SetValue) == "function" then
        hitReachSlider:SetValue(newReach)
    else
        Config.SphereDiameter = math.clamp(newReach * 2.0, 4.0, 60.0)
        flushCachedHitbox()
        saveHitboxConfig()
    end
    if library and type(library.SendNotification) == "function" then
        pcall(function()
            library:SendNotification(string.format("Hit Reach: %.1f studs", newReach), 1.5)
        end)
    end
end

HitboxSection:AddBind({
    text = "Increase Reach (+0.5)",
    flag = "vbl_hitbox_reach_up_bind",
    bind = Config.ReachUpKey or Config.ReachUpMouseBtn or Enum.KeyCode.Equals,
    mode = "toggle",
    noindicator = true,
    keycallback = function(newBind)
        if typeof(newBind) == "EnumItem" then
            if newBind.EnumType == Enum.KeyCode then
                Config.ReachUpKey = newBind
                Config.ReachUpMouseBtn = nil
            elseif newBind.EnumType == Enum.UserInputType then
                Config.ReachUpKey = nil
                Config.ReachUpMouseBtn = newBind
            end
        elseif newBind == "none" then
            Config.ReachUpKey = nil
            Config.ReachUpMouseBtn = nil
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end,
    callback = function()
        if isInitializingUI then return end
        stepHitboxReach(0.5)
    end
})

HitboxSection:AddBind({
    text = "Decrease Reach (-0.5)",
    flag = "vbl_hitbox_reach_down_bind",
    bind = Config.ReachDownKey or Config.ReachDownMouseBtn or Enum.KeyCode.Minus,
    mode = "toggle",
    noindicator = true,
    keycallback = function(newBind)
        if typeof(newBind) == "EnumItem" then
            if newBind.EnumType == Enum.KeyCode then
                Config.ReachDownKey = newBind
                Config.ReachDownMouseBtn = nil
            elseif newBind.EnumType == Enum.UserInputType then
                Config.ReachDownKey = nil
                Config.ReachDownMouseBtn = newBind
            end
        elseif newBind == "none" then
            Config.ReachDownKey = nil
            Config.ReachDownMouseBtn = nil
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end,
    callback = function()
        if isInitializingUI then return end
        stepHitboxReach(-0.5)
    end
})

-- 2. Ball Visuals & Predict Section (Left Bottom)
local ballVisToggle = BallVisSection:AddToggle({
    text = "Show Hitbox Sphere",
    flag = "vbl_show_ball_visual",
    state = Config.ShowBallVisual,
    callback = function(bool)
        Config.ShowBallVisual = bool
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

ballVisToggle:AddBind({
    text = "Sphere Visual",
    flag = "vbl_ball_vis_bind",
    bind = Enum.KeyCode.V,
    mode = "toggle",
    callback = function(bool)
        if isInitializingUI then return end
        if ballVisToggle.state ~= bool then
            ballVisToggle:SetState(bool)
        end
    end
})

BallVisSection:AddSlider({
    text = "Sphere Visibility",
    flag = "vbl_ball_sphere_vis",
    suffix = "",
    min = 0,
    max = 1,
    increment = 0.05,
    value = math.clamp(tonumber(Config.BallSphereVisibility) or 0.25, 0, 1),
    callback = function(val)
        Config.BallSphereVisibility = math.clamp(tonumber(val) or 0.25, 0, 1)
        for ball, part in pairs(BallExpanderParts) do
            updateBallExpanderPart(ball, part)
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

BallVisSection:AddToggle({
    text = "Ball Trajectory Predict",
    flag = "vbl_ball_predict",
    state = Config.BallPredictionEnabled,
    callback = function(bool)
        Config.BallPredictionEnabled = bool
        if not bool then
            hideBallPredictionVisuals()
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

BallVisSection:AddToggle({
    text = "Ball Landing Ring (where it falls)",
    flag = "vbl_ball_landing_ring",
    state = Config.BallLandingRingEnabled,
    callback = function(bool)
        Config.BallLandingRingEnabled = bool
        if not bool then
            if predLandingOuterRing then predLandingOuterRing.Visible = false end
            if predLandingInnerDot then predLandingInnerDot.Visible = false end
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

BallVisSection:AddToggle({
    text = "Custom Name Everywhere (chat/banners/replays)",
    flag = "vbl_custom_name_everywhere",
    state = Config.CustomNameEverywhere,
    callback = function(bool)
        Config.CustomNameEverywhere = bool
        if not bool and type(restoreGuiTexts) == "function" then restoreGuiTexts() end
        if bool and type(replaceNameInGuiTexts) == "function" then task.spawn(replaceNameInGuiTexts) end
        if not isInitializingUI then saveHitboxConfig() end
    end
})


-- 3. Movement & Slam Section (Right Top)
local leadFeetBind = nil
LeadFeetSection:AddToggle({
    text = "Lead Feet (Air Slam)",
    flag = "vbl_leadfeet_enabled",
    state = Config.LeadFeetEnabled,
    callback = function(bool)
        Config.LeadFeetEnabled = bool
        if leadFeetBind and type(leadFeetBind.SetActive) == "function" then
            leadFeetBind:SetActive(bool)
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

leadFeetBind = LeadFeetSection:AddBind({
    text = "Lead Feet",
    flag = "vbl_leadfeet_key",
    bind = Config.LeadFeetKey or Config.LeadFeetMouseBtn or Enum.KeyCode.X,
    mode = "toggle",
    noindicator = false,
    state = Config.LeadFeetEnabled,
    keycallback = function(newBind)
        if typeof(newBind) == "EnumItem" then
            if newBind.EnumType == Enum.KeyCode then
                Config.LeadFeetKey = newBind
                Config.LeadFeetMouseBtn = nil
            elseif newBind.EnumType == Enum.UserInputType then
                Config.LeadFeetKey = nil
                Config.LeadFeetMouseBtn = newBind
            end
        elseif newBind == "none" then
            Config.LeadFeetKey = nil
            Config.LeadFeetMouseBtn = nil
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end,
    callback = function()
        if leadFeetBind and type(leadFeetBind.SetActive) == "function" then
            leadFeetBind:SetActive(Config.LeadFeetEnabled)
        end
        if isInitializingUI then return end
        if Config.LeadFeetEnabled then
            activateLeadFeet()
        end
    end
})
if leadFeetBind and type(leadFeetBind.SetActive) == "function" then
    leadFeetBind:SetActive(Config.LeadFeetEnabled)
end

LeadFeetSection:AddSlider({
    text = "Slam Speed",
    flag = "vbl_leadfeet_vel",
    suffix = " st/s",
    min = 100,
    max = 600,
    increment = 25,
    value = math.clamp(math.abs(Config.LeadFeetTerminalVelocity or 300), 100, 600),
    callback = function(val)
        Config.LeadFeetTerminalVelocity = -math.clamp(math.abs(tonumber(val) or 300), 100, 600)
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

local freeShiftToggle = LeadFeetSection:AddToggle({
    text = "Free ShiftLock (Jump)",
    flag = "vbl_freeshift_enabled",
    state = Config.FreeShiftLockEnabled,
    callback = function(bool)
        Config.FreeShiftLockEnabled = bool
        if not Config.FreeShiftLockEnabled and UserGameSettings and isShiftLockActive() then
            pcall(function()
                UserGameSettings.RotationType = Enum.RotationType.CameraRelative
            end)
        end
        if not isInitializingUI then
            saveHitboxConfig()
            if library and type(library.SendNotification) == "function" then
                pcall(function()
                    library:SendNotification("Jump ShiftLock: " .. (bool and "ENABLED" or "DISABLED"), 2)
                end)
            end
        end
    end
})

freeShiftToggle:AddBind({
    text = "Jump ShiftLock",
    flag = "vbl_freeshift_bind",
    bind = Config.FreeShiftLockKey or Config.FreeShiftLockMouseBtn or Enum.KeyCode.Z,
    mode = "toggle",
    keycallback = function(newBind)
        if typeof(newBind) == "EnumItem" then
            if newBind.EnumType == Enum.KeyCode then
                Config.FreeShiftLockKey = newBind
                Config.FreeShiftLockMouseBtn = nil
            elseif newBind.EnumType == Enum.UserInputType then
                Config.FreeShiftLockKey = nil
                Config.FreeShiftLockMouseBtn = newBind
            end
        elseif newBind == "none" then
            Config.FreeShiftLockKey = nil
            Config.FreeShiftLockMouseBtn = nil
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end,
    callback = function(bool)
        if isInitializingUI then return end
        if freeShiftToggle.state ~= bool then
            freeShiftToggle:SetState(bool)
        end
    end
})

-- 4. Body Aim Cylinder (3D) Section (Right Bottom)
AimSection:AddToggle({
    text = "Enable 3D Aim Cylinder",
    flag = "vbl_head_aim_lines",
    state = Config.HeadLookDirectionEnabled,
    callback = function(bool)
        Config.HeadLookDirectionEnabled = bool
        if not bool then
            hideAllHeadAimLines()
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

AimSection:AddSlider({
    text = "Visibility",
    flag = "vbl_head_aim_vis",
    suffix = "",
    min = 0,
    max = 1,
    increment = 0.05,
    value = math.clamp(tonumber(Config.HeadLookLineVisibility) or 0.85, 0, 1),
    callback = function(val)
        Config.HeadLookLineVisibility = math.clamp(tonumber(val) or 0.85, 0, 1)
        if Config.HeadLookLineVisibility <= 0 then
            hideAllHeadAimLines()
        else
            refreshAllAimBeamStyles()
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

AimSection:AddSlider({
    text = "Thickness",
    flag = "vbl_head_aim_thick",
    suffix = " st",
    min = 0.05,
    max = 0.80,
    increment = 0.05,
    value = math.clamp(tonumber(Config.HeadLookLineThickness) or 0.18, 0.05, 0.80),
    callback = function(val)
        Config.HeadLookLineThickness = math.clamp(tonumber(val) or 0.18, 0.05, 0.80)
        refreshAllAimBeamStyles()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

AimSection:AddSlider({
    text = "Length",
    flag = "vbl_head_aim_len",
    suffix = " st",
    min = 8,
    max = 45,
    increment = 1,
    value = math.clamp(tonumber(Config.HeadLookLineLength) or 22, 8, 45),
    callback = function(val)
        Config.HeadLookLineLength = math.clamp(tonumber(val) or 22, 8, 45)
        refreshAllAimBeamStyles()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

pcall(function()
    HitboxSection:UpdateOptions()
    BallVisSection:UpdateOptions()
    LeadFeetSection:UpdateOptions()
    AimSection:UpdateOptions()
    MainTab:UpdateSections()
end)

-- ============================================================================
-- 6B. Misc Tab: Spin Until (Auto Style Roller + Auto Slot Lock), Power Boosters & Load Unlock All
-- ============================================================================
;(function()
local SpinSection = MiscTab:AddSection("Auto Roll", 1)
local UtilSection = MiscTab:AddSection("Scripts & Utilities", 1)
local PowerSection = MiscTab:AddSection("Power Multipliers", 2)

local StyleServiceRF = nil
local StyleControllerRef = nil
local StyleContentMod = nil
local RarityConfigMod = nil

pcall(function()
    local knitServices = ReplicatedStorage:FindFirstChild("Packages")
        and ReplicatedStorage.Packages:FindFirstChild("_Index")
    if knitServices then
        for _, child in ipairs(knitServices:GetChildren()) do
            if child.Name:find("knit") and child:FindFirstChild("knit") then
                local services = child.knit:FindFirstChild("Services")
                local styleSvc = services and services:FindFirstChild("StyleService")
                if styleSvc and styleSvc:FindFirstChild("RF") then
                    StyleServiceRF = styleSvc.RF
                    break
                end
            end
        end
    end
end)

pcall(function()
    withNormalIdentity(function()
        local KnitPkg = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Knit")
        if KnitPkg then
            local Knit = require(KnitPkg)
            StyleControllerRef = Knit.GetController("StyleController")
        end
    end)
end)

pcall(function()
    withNormalIdentity(function()
        local contentFolder = ReplicatedStorage:FindFirstChild("Content")
        if contentFolder and contentFolder:FindFirstChild("Style") then
            StyleContentMod = require(contentFolder.Style)
        end
        local cfgFolder = ReplicatedStorage:FindFirstChild("Configuration")
        if cfgFolder and cfgFolder:FindFirstChild("Rarity") then
            RarityConfigMod = require(cfgFolder.Rarity)
        end
    end)
end)

-- Build sorted style list & lookup tables (label -> matching internal IDs / DisplayNames)
local styleDropdownLabels = {}
local labelToStyleIds = {}       -- [label] = { [idOrDisplay] = true }
local styleIdToDisplay = {}      -- [id] = "[Rarity] DisplayName"

do
    local rarityNames = {
        [-2] = "Evo",
        [-1] = "Ultra",
        [0]  = "Secret",
        [1]  = "Godly",
        [2]  = "Legendary",
        [3]  = "Mythic",
        [4]  = "Rare",
        [5]  = "Common",
    }
    if RarityConfigMod and type(RarityConfigMod.Data) == "table" then
        for rId, rData in pairs(RarityConfigMod.Data) do
            if type(rData) == "table" and type(rData.Name) == "string" then
                rarityNames[rId] = rData.Name
            end
        end
    end

    local byDisplay = {} -- [displayName] = { display = str, rarity = num, rName = str, ids = {} }
    local function registerStyleEntry(id, display, rarity)
        if type(id) ~= "string" or id == "" or id == "UnobtainableStyle" then
            return
        end
        display = (type(display) == "string" and display ~= "") and display or id
        if display == "Unobtainable" then
            return
        end
        rarity = tonumber(rarity) or 5
        local entry = byDisplay[display]
        if not entry then
            entry = {
                display = display,
                rarity = rarity,
                rName = rarityNames[rarity] or "Style",
                ids = {}
            }
            byDisplay[display] = entry
        else
            if rarity < entry.rarity then
                entry.rarity = rarity
                entry.rName = rarityNames[rarity] or entry.rName
            end
        end
        entry.ids[id] = true
        entry.ids[display] = true
    end

    if StyleContentMod and type(StyleContentMod.GetActive) == "function" then
        pcall(function()
            withNormalIdentity(function()
                for _, s in ipairs(StyleContentMod:GetActive()) do
                    if type(s) == "table" then
                        registerStyleEntry(s.Id, s.DisplayName, s.Rarity)
                    end
                end
            end)
        end)
    end

    local styleFolder = ReplicatedStorage:FindFirstChild("Content") and ReplicatedStorage.Content:FindFirstChild("Style")
    if styleFolder then
        for _, m in ipairs(styleFolder:GetChildren()) do
            if m:IsA("ModuleScript") then
                pcall(function()
                    withNormalIdentity(function()
                        local s = require(m)
                        if type(s) == "table" then
                            registerStyleEntry(s.Id or m.Name, s.DisplayName or m.Name, s.Rarity)
                        end
                    end)
                end)
            end
        end
    end

    local sortedEntries = {}
    for _, entry in pairs(byDisplay) do
        table.insert(sortedEntries, entry)
    end
    table.sort(sortedEntries, function(a, b)
        if a.rarity ~= b.rarity then
            return a.rarity < b.rarity
        end
        return a.display < b.display
    end)

    for _, entry in ipairs(sortedEntries) do
        local label = string.format("[%s] %s", tostring(entry.rName), tostring(entry.display))
        table.insert(styleDropdownLabels, label)
        labelToStyleIds[label] = entry.ids
        for idKey in pairs(entry.ids) do
            styleIdToDisplay[idKey] = label
        end
    end
end

local SpinConfig = {
    Active = false,
    Targets = {},
    UseLucky = true,
    UseNormal = true,
    Delay = 0.25,
}
local spinLoopToken = 0

local function getCurrentStyleAndSlot()
    local slotIdx = tonumber(LocalPlayer:GetAttribute("Game_StyleSlot")) or 1
    local styleId = LocalPlayer:GetAttribute("Gameplay_Style")
    local isLocked = false

    pcall(function()
        if StyleControllerRef then
            if type(StyleControllerRef.CurrentStyleSlot) == "function" then
                slotIdx = tonumber(StyleControllerRef.CurrentStyleSlot()) or slotIdx
            end
            if type(StyleControllerRef.Styles) == "function" then
                local stylesTbl = StyleControllerRef.Styles()
                if type(stylesTbl) == "table" and stylesTbl[slotIdx] then
                    styleId = stylesTbl[slotIdx]
                end
            end
            if type(StyleControllerRef.LockedSlots) == "function" then
                local locksTbl = StyleControllerRef.LockedSlots()
                if type(locksTbl) == "table" then
                    isLocked = (locksTbl[slotIdx] == true)
                end
            end
        end
    end)

    return slotIdx, styleId, isLocked
end

local function isStyleInTargets(styleId)
    if type(styleId) ~= "string" or styleId == "" then
        return false, nil
    end
    local selectedLabels = (library and library.flags and library.flags.vbl_spin_targets) or SpinConfig.Targets
    if type(selectedLabels) ~= "table" then
        return false, nil
    end
    for _, label in ipairs(selectedLabels) do
        local idMap = labelToStyleIds[label]
        if (idMap and idMap[styleId]) or label == styleId then
            return true, label
        end
    end
    return false, nil
end

local function lockActiveStyleSlot(slotIdx)
    if not StyleServiceRF then return end
    local toggleLockRF = StyleServiceRF:FindFirstChild("ToggleLockSlot")
    if not toggleLockRF then return end

    local _, _, alreadyLocked = getCurrentStyleAndSlot()
    if alreadyLocked then
        return
    end
    pcall(function()
        withNormalIdentity(function()
            toggleLockRF:InvokeServer(slotIdx)
        end)
    end)
end

local function getAvailableSpinCounts()
    local lucky, normal = nil, nil
    pcall(function()
        if StyleControllerRef then
            if type(StyleControllerRef.LuckySpins) == "function" then
                lucky = tonumber(StyleControllerRef.LuckySpins())
            end
            if type(StyleControllerRef.Spins) == "function" then
                normal = tonumber(StyleControllerRef.Spins())
            end
        end
    end)
    return lucky, normal
end

SpinSection:AddList({
    text = "Target Styles",
    flag = "vbl_spin_targets",
    multi = true,
    values = styleDropdownLabels,
    selected = {},
    callback = function(val)
        if type(val) == "table" then
            SpinConfig.Targets = val
        end
    end
})

SpinSection:AddToggle({
    text = "Use Lucky Spin",
    flag = "vbl_spin_lucky",
    state = SpinConfig.UseLucky,
    callback = function(bool)
        SpinConfig.UseLucky = bool
    end
})

SpinSection:AddToggle({
    text = "Use Normal Spin",
    flag = "vbl_spin_normal",
    state = SpinConfig.UseNormal,
    callback = function(bool)
        SpinConfig.UseNormal = bool
    end
})

SpinSection:AddSlider({
    text = "Spin Delay",
    flag = "vbl_spin_delay",
    suffix = "s",
    min = 0.1,
    max = 1.0,
    increment = 0.05,
    value = SpinConfig.Delay,
    callback = function(val)
        SpinConfig.Delay = math.clamp(tonumber(val) or 0.25, 0.1, 1.0)
    end
})

local spinUntilToggle = nil
spinUntilToggle = SpinSection:AddToggle({
    text = "Spin Until Target",
    flag = "vbl_spin_until_active",
    state = false,
    callback = function(bool)
        SpinConfig.Active = bool
        spinLoopToken = spinLoopToken + 1
        local myToken = spinLoopToken

        if not bool then
            return
        end

        local selectedLabels = (library and library.flags and library.flags.vbl_spin_targets) or SpinConfig.Targets
        local hasTarget = false
        if type(selectedLabels) == "table" then
            for _, v in ipairs(selectedLabels) do
                if v ~= "none" and v ~= "" then
                    hasTarget = true
                    break
                end
            end
        end

        if not hasTarget then
            library:SendNotification("Spin Until: Select at least 1 Target Style!", 4, Color3.fromRGB(255, 80, 80))
            task.defer(function()
                if spinUntilToggle and spinUntilToggle.state then
                    spinUntilToggle:SetState(false)
                end
            end)
            return
        end

        if not SpinConfig.UseLucky and not SpinConfig.UseNormal then
            library:SendNotification("Spin Until: Enable Lucky or Normal Spin!", 4, Color3.fromRGB(255, 80, 80))
            task.defer(function()
                if spinUntilToggle and spinUntilToggle.state then
                    spinUntilToggle:SetState(false)
                end
            end)
            return
        end

        if not (StyleServiceRF and StyleServiceRF:FindFirstChild("Roll")) then
            library:SendNotification("Spin Until: StyleService Roll not available in this place!", 4, Color3.fromRGB(255, 80, 80))
            task.defer(function()
                if spinUntilToggle and spinUntilToggle.state then
                    spinUntilToggle:SetState(false)
                end
            end)
            return
        end

        task.spawn(function()
            local rollRF = StyleServiceRF:FindFirstChild("Roll")
            while SpinConfig.Active and spinLoopToken == myToken and _G.__YDX_VBL_HitboxToken == scriptRunToken do
                local slotIdx, curStyleId, isLocked = getCurrentStyleAndSlot()
                local matched, matchedLabel = isStyleInTargets(curStyleId)
                if matched then
                    lockActiveStyleSlot(slotIdx)
                    library:SendNotification("Rolled Target: " .. tostring(matchedLabel) .. " [Slot " .. tostring(slotIdx) .. " Locked!]", 6, Color3.fromRGB(65, 255, 130))
                    if spinUntilToggle and spinUntilToggle.state then
                        spinUntilToggle:SetState(false)
                    end
                    break
                end

                if isLocked then
                    library:SendNotification("Slot " .. tostring(slotIdx) .. " is locked! Unlock it to spin.", 4, Color3.fromRGB(255, 180, 50))
                    if spinUntilToggle and spinUntilToggle.state then
                        spinUntilToggle:SetState(false)
                    end
                    break
                end

                -- Determine spin type: if both Lucky and Normal are active, prioritize Lucky Spin first!
                local luckyCount, normalCount = getAvailableSpinCounts()
                local useLucky = false
                if SpinConfig.UseLucky and SpinConfig.UseNormal then
                    if luckyCount == nil or luckyCount > 0 then
                        useLucky = true
                    elseif normalCount == nil or normalCount > 0 then
                        useLucky = false
                    else
                        library:SendNotification("Spin Until: Out of Lucky & Normal Spins!", 5, Color3.fromRGB(255, 80, 80))
                        if spinUntilToggle and spinUntilToggle.state then
                            spinUntilToggle:SetState(false)
                        end
                        break
                    end
                elseif SpinConfig.UseLucky then
                    if luckyCount ~= nil and luckyCount <= 0 then
                        library:SendNotification("Spin Until: Out of Lucky Spins!", 5, Color3.fromRGB(255, 80, 80))
                        if spinUntilToggle and spinUntilToggle.state then
                            spinUntilToggle:SetState(false)
                        end
                        break
                    end
                    useLucky = true
                elseif SpinConfig.UseNormal then
                    if normalCount ~= nil and normalCount <= 0 then
                        library:SendNotification("Spin Until: Out of Normal Spins!", 5, Color3.fromRGB(255, 80, 80))
                        if spinUntilToggle and spinUntilToggle.state then
                            spinUntilToggle:SetState(false)
                        end
                        break
                    end
                    useLucky = false
                end

                local okCall, rollSuccess, rollArray = pcall(function()
                    return withNormalIdentity(function()
                        return rollRF:InvokeServer(useLucky)
                    end)
                end)

                -- If Lucky Spin failed because Lucky Spins ran out and Normal Spin is also enabled, fallback immediately to Normal Spin
                if okCall and not rollSuccess and useLucky and SpinConfig.UseNormal then
                    okCall, rollSuccess, rollArray = pcall(function()
                        return withNormalIdentity(function()
                            return rollRF:InvokeServer(false)
                        end)
                    end)
                end

                if not okCall or not rollSuccess then
                    library:SendNotification("Spin Until stopped: " .. tostring(rollArray or "No spins remaining"), 5, Color3.fromRGB(255, 180, 50))
                    if spinUntilToggle and spinUntilToggle.state then
                        spinUntilToggle:SetState(false)
                    end
                    break
                end

                local rolledId = (type(rollArray) == "table" and #rollArray > 0 and rollArray[#rollArray]) or nil
                if rolledId then
                    -- Sync StyleController UI immediately if open
                    pcall(function()
                        if StyleControllerRef then
                            if type(StyleControllerRef.SpinArray) == "function" then
                                StyleControllerRef.SpinArray(rollArray)
                            end
                            if type(StyleControllerRef.SpinIndex) == "function" then
                                StyleControllerRef.SpinIndex(#rollArray)
                            end
                        end
                    end)

                    local hitTarget, hitLabel = isStyleInTargets(rolledId)
                    if hitTarget then
                        lockActiveStyleSlot(slotIdx)
                        library:SendNotification("Got Target: " .. tostring(hitLabel) .. " [Slot " .. tostring(slotIdx) .. " Locked!]", 6, Color3.fromRGB(65, 255, 130))
                        if spinUntilToggle and spinUntilToggle.state then
                            spinUntilToggle:SetState(false)
                        end
                        break
                    else
                        local disp = styleIdToDisplay[rolledId] or tostring(rolledId)
                        library:SendNotification("Rolled: " .. disp, 1.5)
                    end
                end

                task.wait(math.clamp(tonumber(SpinConfig.Delay) or 0.25, 0.1, 1.0))
            end
        end)
    end
})

-- Ability roll (spin abilities too)
local AbilityServiceRF = nil
local AbilityControllerRef = nil
local AbilityContentMod = nil
pcall(function()
    local knitServices = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("_Index")
    if knitServices then
        for _, child in ipairs(knitServices:GetChildren()) do
            if child.Name:find("knit") and child:FindFirstChild("knit") then
                local services = child.knit:FindFirstChild("Services")
                local abSvc = services and services:FindFirstChild("AbilityService")
                if abSvc and abSvc:FindFirstChild("RF") then AbilityServiceRF = abSvc.RF break end
            end
        end
    end
end)
pcall(function() withNormalIdentity(function()
    local KnitPkg = ReplicatedStorage:FindFirstChild("Packages") and ReplicatedStorage.Packages:FindFirstChild("Knit")
    if KnitPkg then local Knit = require(KnitPkg) AbilityControllerRef = Knit.GetController("AbilityController") end
end) end)
pcall(function() withNormalIdentity(function()
    local contentFolder = ReplicatedStorage:FindFirstChild("Content")
    if contentFolder and contentFolder:FindFirstChild("Ability") then AbilityContentMod = require(contentFolder.Ability) end
end) end)

local abilityDropdownLabels, labelToAbilityIds, abilityIdToDisplay = {}, {}, {}
do
    local rarityNames = { [-2]="Evo",[-1]="Ultra",[0]="Secret",[1]="Godly",[2]="Legendary",[3]="Mythic",[4]="Rare",[5]="Common" }
    if RarityConfigMod and type(RarityConfigMod.Data) == "table" then
        for rId, rData in pairs(RarityConfigMod.Data) do if type(rData)=="table" and type(rData.Name)=="string" then rarityNames[rId]=rData.Name end end
    end
    local byDisplay = {}
    local function reg(id, display, rarity)
        if type(id) ~= "string" or id == "" then return end
        display = (type(display) == "string" and display ~= "") and display or id
        rarity = tonumber(rarity) or 5
        local e = byDisplay[display]
        if not e then e = {display=display, rarity=rarity, rName=rarityNames[rarity] or "Ability", ids={}} byDisplay[display]=e
        elseif rarity < e.rarity then e.rarity = rarity e.rName = rarityNames[rarity] or e.rName end
        e.ids[id]=true e.ids[display]=true
    end
    if AbilityContentMod and type(AbilityContentMod.GetActive) == "function" then
        pcall(function() withNormalIdentity(function()
            for _, s in ipairs(AbilityContentMod:GetActive()) do if type(s)=="table" then reg(s.Id, s.DisplayName, s.Rarity) end end
        end) end)
    end
    local abFolder = ReplicatedStorage:FindFirstChild("Content") and ReplicatedStorage.Content:FindFirstChild("Ability")
    if abFolder then
        for _, m in ipairs(abFolder:GetChildren()) do
            if m:IsA("ModuleScript") then
                pcall(function() withNormalIdentity(function()
                    local s = require(m)
                    if type(s)=="table" then reg(s.Id or m.Name, s.DisplayName or m.Name, s.Rarity) end
                end) end)
            end
        end
    end
    local sorted = {}
    for _, e in pairs(byDisplay) do table.insert(sorted,e) end
    table.sort(sorted, function(a,b) if a.rarity~=b.rarity then return a.rarity<b.rarity end return a.display<b.display end)
    for _, e in ipairs(sorted) do
        local label = string.format("[%s] %s", tostring(e.rName), tostring(e.display))
        table.insert(abilityDropdownLabels, label)
        labelToAbilityIds[label] = e.ids
        for idKey in pairs(e.ids) do abilityIdToDisplay[idKey] = label end
    end
end

local AbSpinConfig = { Active=false, Targets={}, UseLucky=true, UseNormal=true, Delay=0.25 }
local abSpinLoopToken = 0
local function getCurrentAbilityAndSlot()
    local slotIdx = tonumber(LocalPlayer:GetAttribute("Game_AbilitySlot")) or 1
    local abId = LocalPlayer:GetAttribute("Gameplay_Ability")
    local isLocked = false
    pcall(function()
        if AbilityControllerRef then
            if type(AbilityControllerRef.CurrentAbilitySlot) == "function" then slotIdx = tonumber(AbilityControllerRef.CurrentAbilitySlot()) or slotIdx end
            if type(AbilityControllerRef.Abilities) == "function" then local t = AbilityControllerRef.Abilities() if type(t)=="table" and t[slotIdx] then abId = t[slotIdx] end end
            if type(AbilityControllerRef.LockedSlots) == "function" then local locks = AbilityControllerRef.LockedSlots() if type(locks)=="table" then isLocked = locks[slotIdx] == true end end
        end
    end)
    return slotIdx, abId, isLocked
end
local function isAbilityInTargets(abId)
    if type(abId)~="string" or abId=="" then return false,nil end
    local selected = (library and library.flags and library.flags.vbl_spin_ab_targets) or AbSpinConfig.Targets
    if type(selected)~="table" then return false,nil end
    for _, label in ipairs(selected) do local map = labelToAbilityIds[label] if (map and map[abId]) or label == abId then return true,label end end
    return false,nil
end
local function lockActiveAbilitySlot(slotIdx)
    if not AbilityServiceRF then return end
    local rf = AbilityServiceRF:FindFirstChild("ToggleLockSlot")
    if not rf then return end
    local _,_,locked = getCurrentAbilityAndSlot()
    if locked then return end
    pcall(function() withNormalIdentity(function() rf:InvokeServer(slotIdx) end) end)
end
local function getAvailableAbilitySpinCounts()
    local lucky, normal = nil,nil
    pcall(function()
        if AbilityControllerRef then
            if type(AbilityControllerRef.LuckySpins) == "function" then lucky = tonumber(AbilityControllerRef.LuckySpins()) end
            if type(AbilityControllerRef.Spins) == "function" then normal = tonumber(AbilityControllerRef.Spins()) end
        end
    end)
    return lucky, normal
end

SpinSection:AddList({ text="Target Abilities", flag="vbl_spin_ab_targets", multi=true, values=abilityDropdownLabels, selected={}, callback=function(val) if type(val)=="table" then AbSpinConfig.Targets=val end end })
SpinSection:AddToggle({ text="Use Lucky (Ability)", flag="vbl_spin_ab_lucky", state=AbSpinConfig.UseLucky, callback=function(bool) AbSpinConfig.UseLucky=bool end })
SpinSection:AddToggle({ text="Use Normal (Ability)", flag="vbl_spin_ab_normal", state=AbSpinConfig.UseNormal, callback=function(bool) AbSpinConfig.UseNormal=bool end })
SpinSection:AddSlider({ text="Ability Spin Delay", flag="vbl_spin_ab_delay", suffix="s", min=0.1, max=1.0, increment=0.05, value=AbSpinConfig.Delay, callback=function(val) AbSpinConfig.Delay=math.clamp(tonumber(val) or 0.25,0.1,1.0) end })

local abSpinUntilToggle = nil
abSpinUntilToggle = SpinSection:AddToggle({
    text="Spin Until Target Ability",
    flag="vbl_spin_ab_active",
    state=false,
    callback=function(bool)
        AbSpinConfig.Active = bool
        abSpinLoopToken = abSpinLoopToken + 1
        local myToken = abSpinLoopToken
        if not bool then return end
        local selected = (library and library.flags and library.flags.vbl_spin_ab_targets) or AbSpinConfig.Targets
        local hasTarget=false
        if type(selected)=="table" then for _,v in ipairs(selected) do if v~="none" and v~="" then hasTarget=true break end end end
        if not hasTarget then library:SendNotification("Ability Spin: Select at least 1 Target Ability!",4,Color3.fromRGB(255,80,80)) task.defer(function() if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end end) return end
        if not AbSpinConfig.UseLucky and not AbSpinConfig.UseNormal then library:SendNotification("Ability Spin: Enable Lucky or Normal!",4,Color3.fromRGB(255,80,80)) task.defer(function() if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end end) return end
        if not (AbilityServiceRF and AbilityServiceRF:FindFirstChild("Roll")) then library:SendNotification("Ability Spin: AbilityService Roll not available!",4,Color3.fromRGB(255,80,80)) task.defer(function() if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end end) return end
        task.spawn(function()
            local rollRF = AbilityServiceRF:FindFirstChild("Roll")
            while AbSpinConfig.Active and abSpinLoopToken==myToken and _G.__YDX_VBL_HitboxToken==scriptRunToken do
                local slotIdx, curId, isLocked = getCurrentAbilityAndSlot()
                local matched, matchedLabel = isAbilityInTargets(curId)
                if matched then lockActiveAbilitySlot(slotIdx) library:SendNotification("Rolled Target Ability: "..tostring(matchedLabel).." [Slot "..tostring(slotIdx).." Locked!]",6,Color3.fromRGB(65,255,130)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                if isLocked then library:SendNotification("Ability slot "..tostring(slotIdx).." is locked! Unlock it to spin.",4,Color3.fromRGB(255,180,50)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                local luckyCount, normalCount = getAvailableAbilitySpinCounts()
                local useLucky=false
                if AbSpinConfig.UseLucky and AbSpinConfig.UseNormal then
                    if luckyCount==nil or luckyCount>0 then useLucky=true elseif normalCount==nil or normalCount>0 then useLucky=false else library:SendNotification("Ability Spin: Out of Lucky & Normal Spins!",5,Color3.fromRGB(255,80,80)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                elseif AbSpinConfig.UseLucky then
                    if luckyCount~=nil and luckyCount<=0 then library:SendNotification("Ability Spin: Out of Lucky Spins!",5,Color3.fromRGB(255,80,80)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                    useLucky=true
                else
                    if normalCount~=nil and normalCount<=0 then library:SendNotification("Ability Spin: Out of Normal Spins!",5,Color3.fromRGB(255,80,80)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                    useLucky=false
                end
                local okCall, rollSuccess, rollArray = pcall(function() return withNormalIdentity(function() return rollRF:InvokeServer(useLucky) end) end)
                if okCall and not rollSuccess and useLucky and AbSpinConfig.UseNormal then
                    okCall, rollSuccess, rollArray = pcall(function() return withNormalIdentity(function() return rollRF:InvokeServer(false) end) end)
                end
                if not okCall or not rollSuccess then library:SendNotification("Ability Spin stopped: "..tostring(rollArray or "No spins remaining"),5,Color3.fromRGB(255,180,50)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break end
                local rolledId = (type(rollArray)=="table" and #rollArray>0 and rollArray[#rollArray]) or nil
                if rolledId then
                    pcall(function() if AbilityControllerRef then if type(AbilityControllerRef.SpinArray)=="function" then AbilityControllerRef.SpinArray(rollArray) end if type(AbilityControllerRef.SpinIndex)=="function" then AbilityControllerRef.SpinIndex(#rollArray) end end end)
                    local hitTarget, hitLabel = isAbilityInTargets(rolledId)
                    if hitTarget then lockActiveAbilitySlot(slotIdx) library:SendNotification("Got Target Ability: "..tostring(hitLabel).." [Slot "..tostring(slotIdx).." Locked!]",6,Color3.fromRGB(65,255,130)) if abSpinUntilToggle and abSpinUntilToggle.state then abSpinUntilToggle:SetState(false) end break
                    else local disp = abilityIdToDisplay[rolledId] or tostring(rolledId) library:SendNotification("Rolled Ability: "..disp,1.5) end
                end
                task.wait(math.clamp(tonumber(AbSpinConfig.Delay) or 0.25,0.1,1.0))
            end
        end)
    end
})

UtilSection:AddButton({
    text = "Load Unlock All",
    confirm = false,
    callback = function()
        task.spawn(function()
            library:SendNotification("Loading Unlock All...", 3)
            local ok, err = pcall(function()
                loadstring(game:HttpGet("https://ydx-script-vault.pages.dev/scripts/volleyball_unlock_all.lua"))()
            end)
            if ok then
                library:SendNotification("Unlock All Loaded!", 4, Color3.fromRGB(65, 255, 130))
            else
                library:SendNotification("Unlock All Error: " .. tostring(err), 5, Color3.fromRGB(255, 80, 80))
            end
        end)
    end
})

PowerSection:AddToggle({
    text = "Inf TSH Bar",
    flag = "vbl_inf_tsh_bar",
    state = Config.InfTSHBarEnabled,
    callback = function(bool)
        Config.InfTSHBarEnabled = bool
        if bool then
            forceMaxTSHChargeState()
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

PowerSection:AddToggle({
    text = "Inf Ronin Katana",
    flag = "vbl_inf_ronin_katana",
    state = Config.InfRoninKatanaEnabled,
    callback = function(bool)
        Config.InfRoninKatanaEnabled = bool
        if bool then
            forceMaxRoninKatanaState()
        end
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

PowerSection:AddToggle({
    text = "Enable Spike Power",
    flag = "vbl_pwr_spike_enabled",
    state = Config.SpikePowerEnabled,
    callback = function(bool)
        Config.SpikePowerEnabled = bool
        applyPlayerPowerMultipliers()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

PowerSection:AddSlider({
    text = "Spike Power",
    flag = "vbl_pwr_spike_val",
    suffix = "%",
    min = 0,
    max = 100,
    increment = 1,
    value = math.clamp(tonumber(Config.SpikePowerValue) or 100, 0, 100),
    callback = function(val)
        Config.SpikePowerValue = math.clamp(tonumber(val) or 100, 0, 100)
        applyPlayerPowerMultipliers()
        if not isInitializingUI then
            saveHitboxConfig()
        end
    end
})

pcall(function()
    SpinSection:UpdateOptions()
    UtilSection:UpdateOptions()
    PowerSection:UpdateOptions()
    MiscTab:UpdateSections()
end)
end)() -- end 6B. Misc Tab block

-- ============================================================================
-- 6C. Visual Tab: Custom Name, Winstreak, Rank & Level Spoofer
-- ============================================================================
local applyVisualProfileSpoof = nil
;(function()
local VisualNameSection = VisualTab:AddSection("Custom Name & Level", 1)
local VisualRankSection = VisualTab:AddSection("Rank & Winstreak", 2)

local RANK_OPTIONS = {
    "Unranked",
    "Bronze I",
    "Bronze II",
    "Bronze III",
    "Silver I",
    "Silver II",
    "Silver III",
    "Gold I",
    "Gold II",
    "Gold III",
    "Diamond I",
    "Diamond II",
    "Diamond III",
    "Pro",
    "Legend",
    "Master",
    "Champion",
    "Grand Champion",
    "Ultimate Champion"
}

local RANK_NAME_TO_ID = {
    ["Unranked"] = -1,
    ["Bronze I"] = 0,
    ["Bronze II"] = 1,
    ["Bronze III"] = 2,
    ["Silver I"] = 3,
    ["Silver II"] = 4,
    ["Silver III"] = 5,
    ["Gold I"] = 6,
    ["Gold II"] = 7,
    ["Gold III"] = 8,
    ["Diamond I"] = 9,
    ["Diamond II"] = 10,
    ["Diamond III"] = 11,
    ["Pro"] = 12,
    ["Legend"] = 13,
    ["Master"] = 14,
    ["Champion"] = 15,
    ["Grand Champion"] = 16,
    ["Ultimate Champion"] = 17,
}

local RANK_ID_TO_ICON = {
    [-1] = "rbxassetid://89698552363553",
    [0]  = "rbxassetid://130669320410389",
    [1]  = "rbxassetid://73405992598016",
    [2]  = "rbxassetid://79761745721511",
    [3]  = "rbxassetid://112572076448761",
    [4]  = "rbxassetid://76902057539735",
    [5]  = "rbxassetid://77322857154488",
    [6]  = "rbxassetid://118586205542281",
    [7]  = "rbxassetid://92605391652769",
    [8]  = "rbxassetid://89673506263381",
    [9]  = "rbxassetid://91608173345600",
    [10] = "rbxassetid://70829728586205",
    [11] = "rbxassetid://118848539595196",
    [12] = "rbxassetid://101534876440932",
    [13] = "rbxassetid://82044360967107",
    [14] = "rbxassetid://82999388208712",
    [15] = "rbxassetid://135860027534210",
    [16] = "rbxassetid://96352688473487",
    [17] = "rbxassetid://114774272779136",
}

local RanksCfgMod = nil
pcall(function()
    local cfg = ReplicatedStorage:FindFirstChild("Configuration")
    if cfg and cfg:FindFirstChild("Ranks") then
        local ranksMod = requireSafe(cfg.Ranks)
        RanksCfgMod = ranksMod
        if type(ranksMod) == "table" and type(ranksMod.Data) == "table" then
            for id, data in pairs(ranksMod.Data) do
                if type(data) == "table" and type(data.Name) == "string" then
                    RANK_NAME_TO_ID[data.Name] = id
                    if type(data.Icon) == "string" and data.Icon ~= "" then
                        RANK_ID_TO_ICON[id] = data.Icon
                    end
                end
            end
        end
    end
end)

local ScoreboardCtrlRef = nil
local PlayerCtrlRef = nil
local SessionStateRef = nil
local LevelToolRef = nil
local PlayerInspectStateRef = nil
local RankedQueueStateRef = nil
local RankedQueueActionsRef = nil
local RankedQueueCtrlRef = nil
local PlayerCardHelperRef = nil
local WinScreenStateRef = nil

pcall(function()
    if KnitMod and type(KnitMod.GetController) == "function" then
        local okSB, sb = pcall(withNormalIdentity, KnitMod.GetController, "ScoreboardController")
        if okSB and sb then ScoreboardCtrlRef = sb end
        local okPC, pc = pcall(withNormalIdentity, KnitMod.GetController, "PlayerController")
        if okPC and pc then PlayerCtrlRef = pc end
        local okRQ, rqc = pcall(withNormalIdentity, KnitMod.GetController, "RankedQueueController")
        if okRQ and rqc then RankedQueueCtrlRef = rqc end
    end
    local uiFolder = ReplicatedFirst:FindFirstChild("UI")
    if uiFolder then
        if uiFolder:FindFirstChild("State") and uiFolder.State:FindFirstChild("Session") then
            SessionStateRef = requireSafe(uiFolder.State.Session)
        end
        local screens = uiFolder:FindFirstChild("Screens")
        if screens then
            local pi = screens:FindFirstChild("PlayerInspect")
            if pi and pi:FindFirstChild("State") then
                PlayerInspectStateRef = requireSafe(pi.State)
            end
            local rq = screens:FindFirstChild("RankedQueue")
            if rq then
                if rq:FindFirstChild("State") then
                    RankedQueueStateRef = requireSafe(rq.State)
                end
                if rq:FindFirstChild("Actions") then
                    RankedQueueActionsRef = requireSafe(rq.Actions)
                end
            end
            local ws = screens:FindFirstChild("WinScreen")
            if ws and ws:FindFirstChild("State") then
                WinScreenStateRef = requireSafe(ws.State)
            end
        end
    end
    local ctrls = ReplicatedFirst:FindFirstChild("Controllers")
    local pcc = ctrls and ctrls:FindFirstChild("PlayerCardController")
    if pcc and pcc:FindFirstChild("PlayerCard") then
        PlayerCardHelperRef = requireSafe(pcc.PlayerCard)
    end
    local toolsFolder = ReplicatedStorage:FindFirstChild("Tools")
    if toolsFolder and toolsFolder:FindFirstChild("Level") then
        LevelToolRef = requireSafe(toolsFolder.Level)
    end
end)

local RankStatsState = nil

local OriginalTrueStats = {
    Name = LocalPlayer.Name,
    DisplayName = LocalPlayer.DisplayName,
    Level = LocalPlayer:GetAttribute("User_Level") or 1,
    Streak = LocalPlayer:GetAttribute("User_Streak") or 0,
    Rank = LocalPlayer:GetAttribute("CurrentRank") or -1,
    Experience = nil,
    RankedElos = nil,
}

-- P2P Visual Peer Registry ([uidStr] = { nOn, n, lOn, l, sOn, s, rOn, r, seq })
local peerVisualStates = {}
local peerOrigStats = {}
local peerVisLastSeq = {}
local myVisSeq = 0
local lastVisBroadcastSig = ""
local lastVisBroadcastAt = 0
local broadcastVisualP2P = nil

_G.__YDX_VBL_VisualPeers = peerVisualStates
_G.__YDX_VBL_RankNameToId = RANK_NAME_TO_ID
_G.__YDX_VBL_RankIdToIcon = RANK_ID_TO_ICON

pcall(function()
    if SessionStateRef and type(SessionStateRef.experience) == "function" then
        OriginalTrueStats.Experience = SessionStateRef.experience()
    end
end)

local isWritingVisualAttributes = false

local function getTargetCustomRankId()
    local rankName = tostring(Config.CustomRankValue or "Ultimate Champion")
    return RANK_NAME_TO_ID[rankName] or 17
end

local function getTargetCustomRankIcon()
    local id = getTargetCustomRankId()
    return RANK_ID_TO_ICON[id] or "rbxassetid://114774272779136"
end

local function ensurePeerOrigStats(plr)
    local uidStr = tostring(plr.UserId)
    if not peerOrigStats[uidStr] then
        peerOrigStats[uidStr] = {
            Name = plr.Name,
            DisplayName = plr.DisplayName,
            Level = plr:GetAttribute("User_Level") or 1,
            Streak = plr:GetAttribute("User_Streak") or 0,
            Rank = plr:GetAttribute("CurrentRank") or -1,
        }
    end
    return peerOrigStats[uidStr]
end

-- Hook PlayerCard.playerDisplayFromPlayer so FlashCard & MVP banners show Custom Names for both self & P2P peers!
if type(PlayerCardHelperRef) == "table" and type(PlayerCardHelperRef.playerDisplayFromPlayer) == "function" then
    PlayerCardHelperRef.__ydxOrigPlayerDisplay = PlayerCardHelperRef.__ydxOrigPlayerDisplay or PlayerCardHelperRef.playerDisplayFromPlayer
    local origPlayerDisplay = PlayerCardHelperRef.__ydxOrigPlayerDisplay
    PlayerCardHelperRef.playerDisplayFromPlayer = function(plr, ...)
        local disp = origPlayerDisplay(plr, ...)
        if type(disp) == "table" and typeof(plr) == "Instance" and plr:IsA("Player") then
            if plr == LocalPlayer and Config.CustomNameEnabled and tostring(Config.CustomNameValue or "") ~= "" then
                disp.Name = tostring(Config.CustomNameValue)
            else
                local pv = peerVisualStates[tostring(plr.UserId)]
                if pv and pv.nOn and type(pv.n) == "string" and pv.n ~= "" then
                    disp.Name = pv.n
                end
            end
        end
        return disp
    end
end

-- ============================================================
-- Custom Name EVERYWHERE: chat, point/aced banners, replays, MVP.
-- Replaces any occurrence of the real name/DisplayName in chat
-- messages and remote payloads with the configured custom name.
-- ============================================================
local function getCustomNameForPlayer(plr)
    if not plr or not plr:IsA("Player") then return nil end
    if plr == LocalPlayer then
        if Config.CustomNameEnabled and tostring(Config.CustomNameValue or "") ~= "" then
            return tostring(Config.CustomNameValue)
        end
        return nil
    end
    local pv = peerVisualStates[tostring(plr.UserId)]
    if pv and pv.nOn and type(pv.n) == "string" and pv.n ~= "" then
        return pv.n
    end
    return nil
end

local function replaceNameInString(s)
    if type(s) ~= "string" or s == "" then return s end
    if not Config.CustomNameEverywhere then return s end
    local out = s
    for _, plr in ipairs(Players:GetPlayers()) do
        local custom = getCustomNameForPlayer(plr)
        if custom then
            local real = plr.Name
            local disp = plr.DisplayName
            if real and real ~= "" and real ~= custom then
                out = string.gsub(out, real, custom)
            end
            if disp and disp ~= "" and disp ~= real and disp ~= custom then
                out = string.gsub(out, disp, custom)
            end
        end
    end
    return out
end

-- Banner texts ("<Name> hit the ball", aces, point feeds, replays) are mounted
-- directly as local GuiObjects and never pass through chat/remotes, so rewrite
-- their Text in place. Originals are cached so the Visual toggle can restore.
local guiOriginalText = {}
local guiTextConn = setmetatable({}, { __mode = "k" })

local function restoreGuiTexts()
    for inst, txt in pairs(guiOriginalText) do
        pcall(function()
            if inst and inst.Parent then inst.Text = txt end
        end)
    end
    table.clear(guiOriginalText)
end

local function buildCustomNameMap()
    local customFor = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        local custom = getCustomNameForPlayer(plr)
        if custom then
            customFor[plr.Name] = custom
            local disp = plr.DisplayName
            if type(disp) == "string" and disp ~= "" and disp ~= plr.Name then
                customFor[disp] = custom
            end
        end
    end
    return customFor
end

local function replaceTextInst(inst, customFor)
    if not (inst and inst.Parent) then return end
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
    local cur = inst.Text
    if type(cur) ~= "string" or cur == "" then return end
    local out = cur
    local changed = false
    for real, custom in pairs(customFor) do
        if real ~= "" and real ~= custom and out:find(real, 1, true) then
            local pattern = real:gsub("[%(%)%.%%%+%-%*%?%[%]%^%$]", "%%%0")
            out = out:gsub(pattern, custom)
            changed = true
        end
    end
    if changed and out ~= cur then
        if guiOriginalText[inst] == nil then guiOriginalText[inst] = cur end
        inst.Text = out
    elseif changed == false and guiOriginalText[inst] == nil then
        -- keep no entry when no replacement needed
    end
end

local function hookGuiTextInst(inst)
    if guiTextConn[inst] then return end
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox")) then return end
    guiTextConn[inst] = true
    local conn
    conn = inst:GetPropertyChangedSignal("Text"):Connect(function()
        if _G.__YDX_VBL_HitboxToken ~= scriptRunToken then
            if conn then conn:Disconnect() end
            return
        end
        if not Config.CustomNameEverywhere then return end
        local customFor = buildCustomNameMap()
        if next(customFor) == nil then return end
        replaceTextInst(inst, customFor)
    end)
    table.insert(Connections, conn)
end

local function replaceNameInGuiTexts()
    if not Config.CustomNameEverywhere then return end
    local customFor = buildCustomNameMap()
    if next(customFor) == nil then return end

    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return end

    local function walk(inst)
        if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
            hookGuiTextInst(inst)
            replaceTextInst(inst, customFor)
        end
        for _, child in ipairs(inst:GetChildren()) do
            if child.Name ~= "YDX_VBL_HitboxGui" and child.Name ~= "yDxHook" then
                walk(child)
            end
        end
    end
    pcall(function() walk(pg) end)
end

-- Fast, event-driven banner/chat-label rewriter (no heavy full scan every frame).
task.spawn(function()
    task.wait(0.2)
    local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local function onDesc(desc)
        if not (desc and desc.Parent) then return end
        if desc.Name == "YDX_VBL_HitboxGui" or desc.Name == "yDxHook" then return end
        if desc:IsA("TextLabel") or desc:IsA("TextButton") or desc:IsA("TextBox") then
            hookGuiTextInst(desc)
            if Config.CustomNameEverywhere then
                local customFor = buildCustomNameMap()
                if next(customFor) ~= nil then replaceTextInst(desc, customFor) end
            end
        end
    end
    if pg then
        for _, d in ipairs(pg:GetDescendants()) do onDesc(d) end
        table.insert(Connections, pg.DescendantAdded:Connect(onDesc))
    end
    LocalPlayer.ChildAdded:Connect(function(ch)
        if ch:IsA("PlayerGui") then
            for _, d in ipairs(ch:GetDescendants()) do onDesc(d) end
            table.insert(Connections, ch.DescendantAdded:Connect(onDesc))
        end
    end)
    replaceNameInGuiTexts()
    while _G.__YDX_VBL_HitboxToken == scriptRunToken do
        task.wait(0.25)
        if _G.__YDX_VBL_HitboxToken == scriptRunToken and Config.CustomNameEverywhere then
            replaceNameInGuiTexts()
        end
    end
end)

local function replaceNamesInTable(t, seen, depth)
    if type(t) ~= "table" or depth > 6 then return end
    seen = seen or {}
    if seen[t] then return end
    seen[t] = true
    for k, v in pairs(t) do
        if type(v) == "string" then
            t[k] = replaceNameInString(v)
        elseif type(v) == "table" then
            replaceNamesInTable(v, seen, depth + 1)
        end
    end
end

-- TextChatService: rewrite display names in chat messages (incoming)
pcall(function()
    local TCS = game:GetService("TextChatService")
    if not TCS then return end
    TCS.OnIncomingMessage = function(message)
        local props = Instance.new("TextChatMessageProperties")
        if not Config.CustomNameEverywhere then return props end
        pcall(function()
            local txt = message and message.Text
            local prefix = message and message.PrefixText
            if type(txt) == "string" and txt ~= "" then
                local nt = replaceNameInString(txt)
                if nt ~= txt then props.Text = nt end
            end
            if type(prefix) == "string" and prefix ~= "" then
                local np = replaceNameInString(prefix)
                if np ~= prefix then props.PrefixText = np end
            end
        end)
        return props
    end
end)

-- Legacy Chat: name rewriting is handled by TextChatService above and by the
-- PlayerCard/MVP hooks. Do NOT connect OnClientEvent + firesignal here: firing
-- the same signal from inside its own listener recurses forever and crashes the
-- client a few seconds in when the game starts emitting point/banner events.

-- Apply overhead nametag, ScoreboardController, PlayerDatas (Party), Inspect, RankedQueue, and Tab Leaderboard for any target player
local function applyPlayerVisualEntry(plr, visCfg, origSt, isSelf, forceUIRebuild)
    if not plr or not plr.Parent then return end
    local char = plr.Character
    local nametag = char and char:FindFirstChild("Nametag")
    local container = nametag and nametag:FindFirstChild("Container")

    -- 1. CUSTOM NAME
    local targetName = (visCfg.nOn and type(visCfg.n) == "string" and visCfg.n ~= "") and visCfg.n or nil
    if targetName then
        if char and char:GetAttribute("NametagName") ~= targetName then
            char:SetAttribute("NametagName", targetName)
        end
        if nametag then
            local pNameLbl = nametag:FindFirstChild("PlayerName")
            if pNameLbl and pNameLbl:IsA("TextLabel") and pNameLbl.Text ~= targetName then
                pNameLbl.Text = targetName
            end
        end
        if ScoreboardCtrlRef and type(ScoreboardCtrlRef._Records) == "table" then
            local rec = ScoreboardCtrlRef._Records[plr]
            if rec and type(rec.Entry) == "table" and rec.Entry.Name ~= targetName then
                rec.Entry.Name = targetName
                if forceUIRebuild and type(ScoreboardCtrlRef.Refresh) == "function" then
                    pcall(withNormalIdentity, ScoreboardCtrlRef.Refresh, ScoreboardCtrlRef)
                end
            end
        end
        if PlayerCtrlRef and PlayerCtrlRef.PlayerDatas and type(PlayerCtrlRef.PlayerDatas.State) == "function" then
            local pMap = PlayerCtrlRef.PlayerDatas.State()
            if type(pMap) == "table" and type(pMap[plr.UserId]) == "table" then
                local pData = pMap[plr.UserId]
                if pData.Name ~= targetName or pData.DisplayName ~= targetName then
                    pData.Name = targetName
                    pData.DisplayName = targetName
                    if forceUIRebuild then
                        pcall(withNormalIdentity, PlayerCtrlRef.PlayerDatas.State, pMap)
                    end
                end
            end
        end
        if PlayerInspectStateRef and type(PlayerInspectStateRef.userId) == "function" and PlayerInspectStateRef.userId() == plr.UserId then
            if type(PlayerInspectStateRef.username) == "function" then
                pcall(withNormalIdentity, PlayerInspectStateRef.username, "@" .. targetName)
            end
        end
    elseif forceUIRebuild then
        if char and char:GetAttribute("NametagName") ~= nil then
            char:SetAttribute("NametagName", nil)
        end
        if nametag then
            local pNameLbl = nametag:FindFirstChild("PlayerName")
            if pNameLbl and pNameLbl:IsA("TextLabel") then
                pNameLbl.Text = origSt.Name
            end
        end
        if ScoreboardCtrlRef and type(ScoreboardCtrlRef._Records) == "table" then
            local rec = ScoreboardCtrlRef._Records[plr]
            if rec and type(rec.Entry) == "table" then
                rec.Entry.Name = origSt.Name
            end
        end
        if PlayerCtrlRef and PlayerCtrlRef.PlayerDatas and type(PlayerCtrlRef.PlayerDatas.State) == "function" then
            local pMap = PlayerCtrlRef.PlayerDatas.State()
            if type(pMap) == "table" and type(pMap[plr.UserId]) == "table" then
                pMap[plr.UserId].Name = origSt.Name
                pMap[plr.UserId].DisplayName = origSt.DisplayName
                pcall(withNormalIdentity, PlayerCtrlRef.PlayerDatas.State, pMap)
            end
        end
    end

    -- 2. CUSTOM WINSTREAK
    local targetStreak = visCfg.sOn and tonumber(visCfg.s) or nil
    if targetStreak ~= nil then
        targetStreak = math.max(0, math.floor(targetStreak))
        if plr:GetAttribute("User_Streak") ~= targetStreak then
            plr:SetAttribute("User_Streak", targetStreak)
        end
        if container then
            local streakImg = container:FindFirstChild("Streak")
            if streakImg and streakImg:IsA("GuiObject") then
                streakImg.Visible = targetStreak > 0
                local lvlStyle = streakImg:FindFirstChild("LvlStyle")
                if lvlStyle and lvlStyle:IsA("TextLabel") then
                    lvlStyle.Text = tostring(targetStreak)
                end
            end
        end
        if PlayerInspectStateRef and type(PlayerInspectStateRef.userId) == "function" and PlayerInspectStateRef.userId() == plr.UserId then
            if type(PlayerInspectStateRef.streak) == "function" then
                pcall(withNormalIdentity, PlayerInspectStateRef.streak, targetStreak)
            end
        end
    elseif forceUIRebuild then
        plr:SetAttribute("User_Streak", origSt.Streak)
    end

    -- 3. CUSTOM RANK
    local rankId = visCfg.rOn and (RANK_NAME_TO_ID[tostring(visCfg.r or "")] or tonumber(visCfg.rId) or 17) or nil
    local rankIcon = (rankId ~= nil) and (RANK_ID_TO_ICON[rankId] or "rbxassetid://114774272779136") or nil
    if visCfg.rOn and rankId ~= nil then
        if plr:GetAttribute("CurrentRank") ~= rankId then
            plr:SetAttribute("CurrentRank", rankId)
        end
        if container then
            local rankImg = container:FindFirstChild("Rank")
            if rankImg and rankImg:IsA("ImageLabel") then
                rankImg.Image = rankIcon
                rankImg.Visible = (rankIcon ~= "")
            end
        end
        if ScoreboardCtrlRef and type(ScoreboardCtrlRef._Records) == "table" then
            local rec = ScoreboardCtrlRef._Records[plr]
            if rec and type(rec.Entry) == "table" and type(rec.Entry.RankIcon) == "function" then
                if rec.Entry.RankIcon() ~= rankIcon then
                    pcall(withNormalIdentity, rec.Entry.RankIcon, rankIcon)
                end
            end
        end
        if PlayerInspectStateRef and type(PlayerInspectStateRef.userId) == "function" and PlayerInspectStateRef.userId() == plr.UserId then
            if type(PlayerInspectStateRef.rank) == "function" then
                pcall(withNormalIdentity, PlayerInspectStateRef.rank, { Type = "Sixes", Rank = rankId })
            end
        end
        if isSelf and SessionStateRef and type(SessionStateRef.seasonal) == "function" and RanksCfgMod and type(RanksCfgMod.getEloFromRank) == "function" then
            -- Ensure RankedQueue.State.hasChampionLayout is ALWAYS true before changing Elo!
            -- In RankedQueue.View, HasChampionLayout=false mounts ONLY `Vide.show(isRegular, regular)` with NO Champion fallback,
            -- which turns the entire Ranked Queue GUI 100% invisible when Elo >= Pro (1200)!
            -- HasChampionLayout=true mounts `Vide.show(IsChampion, champion, regular)`, supporting BOTH layouts dynamically!
            if RankedQueueStateRef and type(RankedQueueStateRef.hasChampionLayout) == "function" then
                if RankedQueueStateRef.hasChampionLayout() ~= true then
                    pcall(withNormalIdentity, RankedQueueStateRef.hasChampionLayout, true)
                end
            end

            local seasonal = SessionStateRef.seasonal()
            if type(seasonal) == "table" then
                seasonal.Ranked = type(seasonal.Ranked) == "table" and seasonal.Ranked or {}
                local RANKED_QUEUE_KEYS = { "Ones", "Twos", "Threes", "Fours", "Sixes", "OnesMini" }
                if OriginalTrueStats.RankedElos == nil then
                    OriginalTrueStats.RankedElos = {}
                    for _, modeKey in ipairs(RANKED_QUEUE_KEYS) do
                        local mTbl = seasonal.Ranked[modeKey]
                        if type(mTbl) == "table" then
                            OriginalTrueStats.RankedElos[modeKey] = {
                                Existed = true,
                                Elo = mTbl.Elo,
                                Games = mTbl.Games,
                                Wins = mTbl.Wins,
                            }
                        else
                            OriginalTrueStats.RankedElos[modeKey] = { Existed = false }
                        end
                    end
                    for modeKey, modeTbl in pairs(seasonal.Ranked) do
                        if OriginalTrueStats.RankedElos[modeKey] == nil and type(modeTbl) == "table" then
                            OriginalTrueStats.RankedElos[modeKey] = {
                                Existed = true,
                                Elo = modeTbl.Elo,
                                Games = modeTbl.Games,
                                Wins = modeTbl.Wins,
                            }
                        end
                    end
                end

                local targetElo = (rankId >= 0) and RanksCfgMod.getEloFromRank(rankId) or 0
                local changedAny = false
                for _, modeKey in ipairs(RANKED_QUEUE_KEYS) do
                    local modeTbl = seasonal.Ranked[modeKey]
                    if type(modeTbl) ~= "table" then
                        modeTbl = { Elo = 0, Games = 0, Wins = 0 }
                        seasonal.Ranked[modeKey] = modeTbl
                        changedAny = true
                    end
                    if rankId < 0 then
                        if modeTbl.Elo ~= 0 or modeTbl.Games ~= 0 then
                            modeTbl.Elo = 0
                            modeTbl.Games = 0
                            modeTbl.Wins = 0
                            changedAny = true
                        end
                    else
                        if modeTbl.Elo ~= targetElo or (modeTbl.Games or 0) < 5 then
                            modeTbl.Elo = targetElo
                            if (modeTbl.Games or 0) < 5 then
                                modeTbl.Games = 5
                                modeTbl.Wins = math.max(modeTbl.Wins or 0, 5)
                            end
                            changedAny = true
                        end
                    end
                end
                -- Custom rank stats: oscillating W 300-500 / L 100-200 (Season banner)
                if Config.CustomRankStatsEnabled and isSelf and rankId >= 0 then
                    local nowStats = os.clock()
                    if not RankStatsState then
                        RankStatsState = {
                            nextAt = 0,
                            wins = math.random(Config.RankWinsMin, Config.RankWinsMax),
                            losses = math.random(Config.RankLossesMin, Config.RankLossesMax),
                        }
                    end
                    if nowStats >= RankStatsState.nextAt then
                        RankStatsState.wins = math.random(Config.RankWinsMin, Config.RankWinsMax)
                        RankStatsState.losses = math.random(Config.RankLossesMin, Config.RankLossesMax)
                        RankStatsState.nextAt = nowStats + (tonumber(Config.RankStatsUpdateEvery) or 3)
                    end
                    for _, modeKey in ipairs(RANKED_QUEUE_KEYS) do
                        local mTbl = seasonal.Ranked[modeKey]
                        if type(mTbl) == "table" then
                            local wantGames = RankStatsState.wins + RankStatsState.losses
                            if mTbl.Wins ~= RankStatsState.wins or mTbl.Games ~= wantGames then
                                mTbl.Wins = RankStatsState.wins
                                mTbl.Games = wantGames
                                changedAny = true
                            end
                            -- losses is derived as Games - Wins; store explicitly too for custom UIs
                            mTbl.Losses = RankStatsState.losses
                        end
                    end
                end

                if changedAny and forceUIRebuild then
                    pcall(withNormalIdentity, SessionStateRef.seasonal, table.clone(seasonal))
                end
            end
        end
    elseif forceUIRebuild then
        plr:SetAttribute("CurrentRank", origSt.Rank)
        local origIcon = RANK_ID_TO_ICON[origSt.Rank] or ""
        if ScoreboardCtrlRef and type(ScoreboardCtrlRef._Records) == "table" then
            local rec = ScoreboardCtrlRef._Records[plr]
            if rec and type(rec.Entry) == "table" and type(rec.Entry.RankIcon) == "function" then
                pcall(withNormalIdentity, rec.Entry.RankIcon, origIcon)
            end
        end
        if isSelf and OriginalTrueStats.RankedElos and SessionStateRef and type(SessionStateRef.seasonal) == "function" then
            local seasonal = SessionStateRef.seasonal()
            if type(seasonal) == "table" and type(seasonal.Ranked) == "table" then
                for modeKey, origData in pairs(OriginalTrueStats.RankedElos) do
                    if origData.Existed then
                        seasonal.Ranked[modeKey] = seasonal.Ranked[modeKey] or {}
                        seasonal.Ranked[modeKey].Elo = origData.Elo
                        seasonal.Ranked[modeKey].Games = origData.Games
                        seasonal.Ranked[modeKey].Wins = origData.Wins
                    else
                        seasonal.Ranked[modeKey] = nil
                    end
                end
                pcall(withNormalIdentity, SessionStateRef.seasonal, table.clone(seasonal))
            end
        end
    end

    -- 4. CUSTOM LEVEL
    local targetLvl = visCfg.lOn and tonumber(visCfg.l) or nil
    if targetLvl ~= nil then
        targetLvl = math.max(1, math.floor(targetLvl))
        if plr:GetAttribute("User_Level") ~= targetLvl then
            plr:SetAttribute("User_Level", targetLvl)
        end
        if container then
            local pLvl = container:FindFirstChild("PlayerLvl")
            if pLvl and pLvl:IsA("TextLabel") then
                local expectedTxt = "Lvl " .. tostring(targetLvl) .. " - "
                if pLvl.Text ~= expectedTxt then
                    pLvl.Text = expectedTxt
                end
            end
        end
        if isSelf and SessionStateRef and type(SessionStateRef.experience) == "function" and LevelToolRef and type(LevelToolRef.toExperience) == "function" then
            if OriginalTrueStats.Experience == nil then
                OriginalTrueStats.Experience = SessionStateRef.experience()
            end
            local okExp, targetExp = pcall(withNormalIdentity, LevelToolRef.toExperience, targetLvl)
            if okExp and type(targetExp) == "number" and SessionStateRef.experience() ~= targetExp then
                pcall(withNormalIdentity, SessionStateRef.experience, targetExp)
            end
        end
        if PlayerInspectStateRef and type(PlayerInspectStateRef.userId) == "function" and PlayerInspectStateRef.userId() == plr.UserId then
            if type(PlayerInspectStateRef.level) == "function" then
                pcall(withNormalIdentity, PlayerInspectStateRef.level, targetLvl)
            end
        end
    elseif forceUIRebuild then
        plr:SetAttribute("User_Level", origSt.Level)
        if isSelf and OriginalTrueStats.Experience ~= nil and SessionStateRef and type(SessionStateRef.experience) == "function" then
            pcall(withNormalIdentity, SessionStateRef.experience, OriginalTrueStats.Experience)
        end
    end
end

applyVisualProfileSpoof = function(forceUIRebuild)
    if isWritingVisualAttributes then return end
    isWritingVisualAttributes = true

    pcall(function()
        local myCfg = {
            nOn = Config.CustomNameEnabled == true,
            n   = tostring(Config.CustomNameValue or ""),
            lOn = Config.CustomLevelEnabled == true,
            l   = tonumber(Config.CustomLevelValue) or 1,
            sOn = Config.CustomStreakEnabled == true,
            s   = tonumber(Config.CustomStreakValue) or 0,
            rOn = Config.CustomRankEnabled == true,
            r   = tostring(Config.CustomRankValue or "Ultimate Champion"),
            rId = getTargetCustomRankId(),
        }
        _G.__YDX_VBL_LocalVisual = myCfg

        -- Apply for LocalPlayer
        applyPlayerVisualEntry(LocalPlayer, myCfg, OriginalTrueStats, true, forceUIRebuild)

        -- Apply for all P2P Visual peers in the server
        local activeMap = { [LocalPlayer] = { cfg = myCfg, orig = OriginalTrueStats, isSelf = true } }
        local anyPeer = false
        for uidStr, pv in pairs(peerVisualStates) do
            local peerPlr = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
            if peerPlr and peerPlr ~= LocalPlayer then
                anyPeer = true
                local orig = ensurePeerOrigStats(peerPlr)
                applyPlayerVisualEntry(peerPlr, pv, orig, false, forceUIRebuild)
                activeMap[peerPlr] = { cfg = pv, orig = orig, isSelf = false }
            end
        end
        hasActiveVisualPeers = anyPeer

        -- Self-heal RankedQueue layout & reactive Vide member sources (never overwrite Vide.source functions!)
        if RankedQueueStateRef then
            if type(RankedQueueStateRef.hasChampionLayout) == "function" and RankedQueueStateRef.hasChampionLayout() ~= true then
                pcall(withNormalIdentity, RankedQueueStateRef.hasChampionLayout, true)
            end

            local curPod = type(RankedQueueStateRef.pod) == "function" and RankedQueueStateRef.pod() or nil
            -- 1. Repair any member entry whose RankIcon Vide.source was overwritten by an older script run
            if curPod ~= nil and type(RankedQueueStateRef.members) == "function" and RankedQueueActionsRef and type(RankedQueueActionsRef.setPod) == "function" then
                local preMembers = RankedQueueStateRef.members()
                local corruptedSource = false
                if type(preMembers) == "table" then
                    for _, mem in ipairs(preMembers) do
                        if type(mem) == "table" and type(mem.RankIcon) ~= "function" then
                            corruptedSource = true
                            break
                        end
                    end
                end
                if corruptedSource then
                    RankedQueueActionsRef._PodId = nil
                    RankedQueueActionsRef._Members = {}
                    pcall(withNormalIdentity, RankedQueueActionsRef.setPod, curPod)
                end
            end

            -- 2. If player is currently inside a Ranked Pod and RankedQueue Frame was previously mounted empty
            --    (with HasChampionLayout=false), pulse pod nil -> curPod so Vide immediately mounts the full RankedQueue window!
            if curPod ~= nil then
                local pgCheck = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                local ifaceCheck = pgCheck and pgCheck:FindFirstChild("Interface")
                local rqFrame = ifaceCheck and ifaceCheck:FindFirstChild("RankedQueue")
                if rqFrame and not rqFrame:FindFirstChild("Regular") and not rqFrame:FindFirstChild("Champion") then
                    pcall(function()
                        withNormalIdentity(function()
                            RankedQueueStateRef.hasChampionLayout(true)
                            RankedQueueStateRef.pod(nil)
                            RankedQueueStateRef.pod(curPod)
                        end)
                    end)
                end
            elseif RankedQueueCtrlRef and RankedQueueCtrlRef.IsVisible == true and type(RankedQueueCtrlRef.SetVisible) == "function" then
                pcall(withNormalIdentity, RankedQueueCtrlRef.SetVisible, RankedQueueCtrlRef, false)
            end

            -- 3. Update reactive Vide.source RankIcon & member Name cleanly in-place
            if type(RankedQueueStateRef.members) == "function" then
                local members = RankedQueueStateRef.members()
                if type(members) == "table" and #members > 0 then
                    for _, mem in ipairs(members) do
                        if type(mem) == "table" and typeof(mem.Player) == "Instance" and activeMap[mem.Player] then
                            local entry = activeMap[mem.Player]
                            local cfg, orig = entry.cfg, entry.orig
                            local wantName = (cfg.nOn and cfg.n ~= "") and cfg.n or orig.Name
                            local rId = cfg.rOn and (RANK_NAME_TO_ID[tostring(cfg.r or "")] or tonumber(cfg.rId) or 17) or orig.Rank
                            local wantIcon = RANK_ID_TO_ICON[rId] or ""
                            mem.Name = wantName
                            if type(mem.RankIcon) == "function" then
                                local okCur, curIcon = pcall(withNormalIdentity, mem.RankIcon)
                                if okCur and type(curIcon) == "string" and curIcon ~= mem.__ydxAppliedIcon then
                                    mem.__ydxTrueIcon = curIcon
                                end
                                if cfg.rOn and wantIcon ~= "" then
                                    if curIcon ~= wantIcon then
                                        mem.__ydxAppliedIcon = wantIcon
                                        pcall(withNormalIdentity, mem.RankIcon, wantIcon)
                                    end
                                elseif forceUIRebuild and type(mem.__ydxTrueIcon) == "string" and mem.__ydxTrueIcon ~= "" then
                                    mem.__ydxAppliedIcon = nil
                                    pcall(withNormalIdentity, mem.RankIcon, mem.__ydxTrueIcon)
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Update WinScreen MVP text if MVP has Custom Name enabled
        if WinScreenStateRef and type(WinScreenStateRef.data) == "function" then
            local wData = WinScreenStateRef.data()
            if type(wData) == "table" and type(wData.MVP) == "string" then
                for plr, entry in pairs(activeMap) do
                    if entry.cfg.nOn and entry.cfg.n ~= "" and (wData.MVP == plr.Name or wData.MVP == entry.orig.Name) then
                        wData.MVP = entry.cfg.n
                        pcall(withNormalIdentity, WinScreenStateRef.data, table.clone(wData))
                        break
                    end
                end
            end
        end

        -- Sync Active PlayerGui Elements Directly (Tab Leaderboard Rows for Self & All P2P Peers + Lobby Level Text)
        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local iface = pg and pg:FindFirstChild("Interface")
        if iface then
            local gameFrame = iface:FindFirstChild("Game")
            local lb = gameFrame and gameFrame:FindFirstChild("Leaderboard")
            local bgFrame = lb and lb:FindFirstChild("BGFrame")
            if bgFrame then
                for _, teamName in ipairs({ "HomeTeam", "AwayTeam" }) do
                    local teamFrame = bgFrame:FindFirstChild(teamName)
                    local listFrame = teamFrame and teamFrame:FindFirstChild("BGFrame") and teamFrame.BGFrame:FindFirstChild("List")
                    if listFrame then
                        for _, row in ipairs(listFrame:GetChildren()) do
                            if row:IsA("GuiObject") and row.Name == "Row" then
                                local uLbl = row:FindFirstChild("Username")
                                local rImg = row:FindFirstChild("Rank")
                                if uLbl and uLbl:IsA("TextLabel") then
                                    local matchedPlr, matchedEntry = nil, nil
                                    local taggedUid = row:GetAttribute("YDX_RowOwnerUid")
                                    if taggedUid then
                                        local p = Players:GetPlayerByUserId(tonumber(taggedUid) or 0)
                                        if p and activeMap[p] then
                                            matchedPlr, matchedEntry = p, activeMap[p]
                                        end
                                    end
                                    if not matchedEntry then
                                        for plr, entry in pairs(activeMap) do
                                            if uLbl.Text == plr.Name
                                                or uLbl.Text == entry.orig.Name
                                                or (entry.cfg.n ~= "" and uLbl.Text == entry.cfg.n) then
                                                matchedPlr, matchedEntry = plr, entry
                                                row:SetAttribute("YDX_RowOwnerUid", plr.UserId)
                                                break
                                            end
                                        end
                                    end
                                    if matchedPlr and matchedEntry then
                                        local cfg, orig = matchedEntry.cfg, matchedEntry.orig
                                        if cfg.nOn and cfg.n ~= "" then
                                            uLbl.Text = cfg.n
                                        elseif forceUIRebuild then
                                            uLbl.Text = orig.Name
                                        end
                                        if rImg and rImg:IsA("ImageLabel") then
                                            if cfg.rOn then
                                                local rId = RANK_NAME_TO_ID[tostring(cfg.r or "")] or tonumber(cfg.rId) or 17
                                                local rIcon = RANK_ID_TO_ICON[rId] or ""
                                                rImg.Image = rIcon
                                                rImg.Visible = (rIcon ~= "")
                                            elseif forceUIRebuild then
                                                local origIcon = RANK_ID_TO_ICON[orig.Rank] or ""
                                                rImg.Image = origIcon
                                                rImg.Visible = (origIcon ~= "")
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            local statsFrame = iface:FindFirstChild("Stats")
            local leftPanel = statsFrame and statsFrame:FindFirstChild("LeftSidePanel")
            local lvlBtn = leftPanel and leftPanel:FindFirstChild("PlayerLevelButton")
            local amtLbl = lvlBtn and lvlBtn:FindFirstChild("Amount")
            if amtLbl and amtLbl:IsA("TextLabel") then
                local targetLvl = Config.CustomLevelEnabled and tonumber(Config.CustomLevelValue) or nil
                if targetLvl then
                    amtLbl.Text = "LVL " .. tostring(math.max(1, math.floor(targetLvl)))
                elseif forceUIRebuild then
                    amtLbl.Text = "LVL " .. tostring(OriginalTrueStats.Level)
                end
            end

            -- Sync DisplayName text inside mounted RankedQueue TeamCard tiles directly (zero Vide list teardown!)
            local rqScreen = iface:FindFirstChild("RankedQueue")
            local rqVariant = rqScreen and (rqScreen:FindFirstChild("Champion") or rqScreen:FindFirstChild("Regular"))
            local rqBg = rqVariant and rqVariant:FindFirstChild("BGFrame")
            local rqQueue = rqBg and rqBg:FindFirstChild("Queue")
            local rqTeam = rqQueue and rqQueue:FindFirstChild("Team")
            local rqPlayers = rqTeam and rqTeam:FindFirstChild("Players")
            if rqPlayers then
                for _, tileFrame in ipairs(rqPlayers:GetChildren()) do
                    if tileFrame:IsA("Frame") then
                        local dnLbl = tileFrame:FindFirstChild("DisplayName")
                        if dnLbl and dnLbl:IsA("TextLabel") then
                            for plr, entry in pairs(activeMap) do
                                if tileFrame.Name == plr.Name
                                    or tileFrame.Name == entry.orig.Name
                                    or dnLbl.Text == plr.Name
                                    or dnLbl.Text == entry.orig.Name
                                    or (entry.cfg.n ~= "" and (tileFrame.Name == entry.cfg.n or dnLbl.Text == entry.cfg.n)) then
                                    local wantTxt = (entry.cfg.nOn and entry.cfg.n ~= "") and entry.cfg.n or entry.orig.Name
                                    if dnLbl.Text ~= wantTxt then
                                        dnLbl.Text = wantTxt
                                    end
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end

        -- Banner/feed Text rewrites run on their own slow timer (see below),
        -- never inside this 4Hz spoof path: walking PlayerGui here was the FPS hit.
    end)

    isWritingVisualAttributes = false
end

-- Real-Time P2P Visual Broadcast & Receiver
broadcastVisualP2P = function(force)
    myVisSeq = myVisSeq + 1
    local visTbl = {
        nOn = Config.CustomNameEnabled == true,
        n   = tostring(Config.CustomNameValue or ""),
        lOn = Config.CustomLevelEnabled == true,
        l   = tonumber(Config.CustomLevelValue) or 1,
        sOn = Config.CustomStreakEnabled == true,
        s   = tonumber(Config.CustomStreakValue) or 0,
        rOn = Config.CustomRankEnabled == true,
        r   = tostring(Config.CustomRankValue or "Ultimate Champion"),
        rId = getTargetCustomRankId(),
    }
    local sig = table.concat({
        tostring(visTbl.nOn), visTbl.n,
        tostring(visTbl.lOn), tostring(visTbl.l),
        tostring(visTbl.sOn), tostring(visTbl.s),
        tostring(visTbl.rOn), visTbl.r
    }, "|")
    local now = os.clock()
    if not force and sig == lastVisBroadcastSig and (now - lastVisBroadcastAt) < 4 then
        return
    end
    lastVisBroadcastSig = sig
    lastVisBroadcastAt = now

    local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, {
        uid = tostring(LocalPlayer.UserId),
        visSeq = myVisSeq,
        vis = visTbl,
    })
    if not okEnc or type(encoded) ~= "string" then
        return
    end
    for _, relayBase in ipairs(P2P_RELAYS) do
        local relayUrl = relayBase .. "/" .. P2P_LEADFEET_TOPIC
        task.spawn(function()
            if type(httpRequest) == "function" then
                pcall(httpRequest, {
                    Url = relayUrl,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "text/plain",
                        ["Title"] = "VBLVIS",
                    },
                    Body = encoded,
                })
            else
                pcall(function()
                    game:HttpGet(relayUrl .. "/publish?message=" .. HttpService:UrlEncode(encoded))
                end)
            end
        end)
    end
end

handleIncomingVisualP2P = function(uidStr, msgData)
    local seq = tonumber(msgData.visSeq) or 0
    if peerVisLastSeq[uidStr] and seq < peerVisLastSeq[uidStr] then
        return
    end
    local isFirstSeen = (peerVisualStates[uidStr] == nil)
    peerVisLastSeq[uidStr] = seq

    local v = msgData.vis
    peerVisualStates[uidStr] = {
        nOn = v.nOn == true,
        n   = tostring(v.n or ""),
        lOn = v.lOn == true,
        l   = tonumber(v.l) or 1,
        sOn = v.sOn == true,
        s   = tonumber(v.s) or 0,
        rOn = v.rOn == true,
        r   = tostring(v.r or "Ultimate Champion"),
        rId = tonumber(v.rId) or RANK_NAME_TO_ID[tostring(v.r or "")] or 17,
    }
    hasActiveVisualPeers = true

    local peerPlr = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
    if peerPlr then
        ensurePeerOrigStats(peerPlr)
    end
    applyVisualProfileSpoof(true)

    -- Handshake reply when discovering a new peer so both players immediately see each other's Visuals!
    if isFirstSeen then
        task.delay(0.4, function()
            if _G.__YDX_VBL_HitboxToken == scriptRunToken then
                broadcastVisualP2P(true)
            end
        end)
    end
end

-- Hook PlayerInspectService promises so inspecting a P2P peer immediately populates their custom @Name, Level, Streak & Rank!
pcall(function()
    if KnitMod and type(KnitMod.GetService) == "function" then
        local okPI, piSvc = pcall(withNormalIdentity, KnitMod.GetService, "PlayerInspectService")
        if okPI and type(piSvc) == "table" then
            local function patchVisualInspectRes(uid, ok, res)
                if not ok or type(res) ~= "table" then return ok, res end
                local idNum = tonumber(uid) or tonumber(res.UserId) or 0
                local cfg = (idNum == LocalPlayer.UserId) and _G.__YDX_VBL_LocalVisual or peerVisualStates[tostring(idNum)]
                if type(cfg) == "table" then
                    if cfg.nOn and type(cfg.n) == "string" and cfg.n ~= "" then
                        res.Username = cfg.n
                    end
                    if cfg.lOn and tonumber(cfg.l) then
                        res.Level = math.max(1, math.floor(tonumber(cfg.l)))
                    end
                    if cfg.sOn and tonumber(cfg.s) then
                        res.Streak = math.max(0, math.floor(tonumber(cfg.s)))
                    end
                    if cfg.rOn then
                        local rId = RANK_NAME_TO_ID[tostring(cfg.r or "")] or tonumber(cfg.rId) or 17
                        res.Rank = { Type = "Sixes", Rank = rId }
                    end
                end
                return ok, res
            end
            for _, fnName in ipairs({ "GetInspectData", "FetchPlayerInspectResults", "FetchPlayerInspectResultsByUserId" }) do
                local origKey = "__ydxVisOrig_" .. fnName
                if type(piSvc[fnName]) == "function" and not piSvc[origKey] then
                    piSvc[origKey] = piSvc[fnName]
                    local origFn = piSvc[origKey]
                    piSvc[fnName] = function(self, targetArg, ...)
                        local uid = (typeof(targetArg) == "Instance" and targetArg:IsA("Player") and targetArg.UserId) or tonumber(targetArg)
                        return origFn(self, targetArg, ...):andThen(function(ok, res)
                            return patchVisualInspectRes(uid, ok, res)
                        end)
                    end
                end
            end
        end
    end
end)

local function bindPeerCharacterVisual(plr)
    if plr == LocalPlayer then return end
    table.insert(Connections, plr.CharacterAdded:Connect(function()
        task.delay(0.25, function()
            if peerVisualStates[tostring(plr.UserId)] then
                applyVisualProfileSpoof(true)
            end
        end)
    end))
end

for _, p in ipairs(Players:GetPlayers()) do
    bindPeerCharacterVisual(p)
end
table.insert(Connections, Players.PlayerAdded:Connect(function(p)
    bindPeerCharacterVisual(p)
    task.delay(1.5, function()
        if _G.__YDX_VBL_HitboxToken == scriptRunToken then
            broadcastVisualP2P(true)
        end
    end)
end))

-- Keep custom name/visual applied instantly (no nick flicker) without heavy scans.
task.spawn(function()
    while _G.__YDX_VBL_HitboxToken == scriptRunToken do
        task.wait(0.35)
        if _G.__YDX_VBL_HitboxToken ~= scriptRunToken then break end
        if Config.CustomNameEnabled or Config.CustomLevelEnabled or Config.CustomStreakEnabled or Config.CustomRankEnabled or Config.CustomNameEverywhere then
            pcall(applyVisualProfileSpoof, false)
        end
    end
end)

task.spawn(function()
    task.wait(0.4)
    if _G.__YDX_VBL_HitboxToken == scriptRunToken then
        broadcastVisualP2P(true)
    end
    while _G.__YDX_VBL_HitboxToken == scriptRunToken do
        task.wait(22)
        if _G.__YDX_VBL_HitboxToken == scriptRunToken then
            broadcastVisualP2P(true)
        end
    end
end)

-- Track true server updates when spoofing is off
table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("User_Level"):Connect(function()
    if isWritingVisualAttributes then return end
    local v = LocalPlayer:GetAttribute("User_Level")
    if not Config.CustomLevelEnabled and type(v) == "number" then
        OriginalTrueStats.Level = v
    elseif Config.CustomLevelEnabled then
        applyVisualProfileSpoof(false)
    end
end))

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("User_Streak"):Connect(function()
    if isWritingVisualAttributes then return end
    local v = LocalPlayer:GetAttribute("User_Streak")
    if not Config.CustomStreakEnabled and type(v) == "number" then
        OriginalTrueStats.Streak = v
    elseif Config.CustomStreakEnabled then
        applyVisualProfileSpoof(false)
    end
end))

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("CurrentRank"):Connect(function()
    if isWritingVisualAttributes then return end
    local v = LocalPlayer:GetAttribute("CurrentRank")
    if not Config.CustomRankEnabled and type(v) == "number" then
        OriginalTrueStats.Rank = v
    elseif Config.CustomRankEnabled then
        applyVisualProfileSpoof(false)
    end
end))

table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
    task.delay(0.25, function()
        applyVisualProfileSpoof(true)
    end)
end))

-- Visual Tab Controls
VisualNameSection:AddToggle({
    text = "Enable Custom Name",
    flag = "vbl_vis_name_enabled",
    state = Config.CustomNameEnabled,
    callback = function(bool)
        Config.CustomNameEnabled = bool
        applyVisualProfileSpoof(true)
        if not bool then
            restoreGuiTexts()
        end
        if not isInitializingUI then
            saveHitboxConfig()
            broadcastVisualP2P(true)
        end
    end
})

VisualNameSection:AddBox({
    text = "Custom Name (Overhead & Tab)",
    flag = "vbl_vis_name_val",
    input = tostring(Config.CustomNameValue or "yDxHook"),
    callback = function(val)
        if type(val) == "string" and val ~= "" then
            Config.CustomNameValue = val
            applyVisualProfileSpoof(true)
            if not isInitializingUI then
                saveHitboxConfig()
                broadcastVisualP2P(true)
            end
        end
    end
})

VisualNameSection:AddToggle({
    text = "Enable Custom Level",
    flag = "vbl_vis_level_enabled",
    state = Config.CustomLevelEnabled,
    callback = function(bool)
        Config.CustomLevelEnabled = bool
        applyVisualProfileSpoof(true)
        if not isInitializingUI then
            saveHitboxConfig()
            broadcastVisualP2P(true)
        end
    end
})

VisualNameSection:AddBox({
    text = "Custom Level (Number)",
    flag = "vbl_vis_level_val",
    input = tostring(Config.CustomLevelValue or "999"),
    callback = function(val)
        local num = tonumber(val)
        if num then
            Config.CustomLevelValue = tostring(math.max(1, math.floor(num)))
            applyVisualProfileSpoof(true)
            if not isInitializingUI then
                saveHitboxConfig()
                broadcastVisualP2P(true)
            end
        end
    end
})

VisualRankSection:AddToggle({
    text = "Enable Custom Winstreak",
    flag = "vbl_vis_streak_enabled",
    state = Config.CustomStreakEnabled,
    callback = function(bool)
        Config.CustomStreakEnabled = bool
        applyVisualProfileSpoof(true)
        if not isInitializingUI then
            saveHitboxConfig()
            broadcastVisualP2P(true)
        end
    end
})

VisualRankSection:AddBox({
    text = "Custom Winstreak (Flame Number)",
    flag = "vbl_vis_streak_val",
    input = tostring(Config.CustomStreakValue or "999"),
    callback = function(val)
        local num = tonumber(val)
        if num then
            Config.CustomStreakValue = tostring(math.max(0, math.floor(num)))
            applyVisualProfileSpoof(true)
            if not isInitializingUI then
                saveHitboxConfig()
                broadcastVisualP2P(true)
            end
        end
    end
})

VisualRankSection:AddToggle({
    text = "Enable Custom Rank",
    flag = "vbl_vis_rank_enabled",
    state = Config.CustomRankEnabled,
    callback = function(bool)
        Config.CustomRankEnabled = bool
        applyVisualProfileSpoof(true)
        if not isInitializingUI then
            saveHitboxConfig()
            broadcastVisualP2P(true)
        end
    end
})

VisualRankSection:AddList({
    text = "Select Rank (Overhead & Tab)",
    flag = "vbl_vis_rank_val",
    multi = false,
    values = RANK_OPTIONS,
    selected = RANK_NAME_TO_ID[Config.CustomRankValue] and Config.CustomRankValue or "Ultimate Champion",
    callback = function(val)
        if type(val) == "string" and RANK_NAME_TO_ID[val] ~= nil then
            Config.CustomRankValue = val
            applyVisualProfileSpoof(true)
            if not isInitializingUI then
                saveHitboxConfig()
                broadcastVisualP2P(true)
            end
        end
    end
})

_G.__YDX_VBL_VisualRestore = function()
    pcall(function()
        isWritingVisualAttributes = true
        if PlayerCardHelperRef and PlayerCardHelperRef.__ydxOrigPlayerDisplay then
            PlayerCardHelperRef.playerDisplayFromPlayer = PlayerCardHelperRef.__ydxOrigPlayerDisplay
        end
        if KnitMod and type(KnitMod.GetService) == "function" then
            local okPI, piSvc = pcall(withNormalIdentity, KnitMod.GetService, "PlayerInspectService")
            if okPI and type(piSvc) == "table" then
                for _, fnName in ipairs({ "GetInspectData", "FetchPlayerInspectResults", "FetchPlayerInspectResultsByUserId" }) do
                    local origKey = "__ydxVisOrig_" .. fnName
                    if piSvc[origKey] then
                        piSvc[fnName] = piSvc[origKey]
                        piSvc[origKey] = nil
                    end
                end
            end
        end
        restoreGuiTexts()
        local offCfg = { nOn = false, lOn = false, sOn = false, rOn = false }
        applyPlayerVisualEntry(LocalPlayer, offCfg, OriginalTrueStats, true, true)
        for uidStr, origSt in pairs(peerOrigStats) do
            local p = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
            if p then
                applyPlayerVisualEntry(p, offCfg, origSt, false, true)
            end
        end
        _G.__YDX_VBL_VisualPeers = nil
        _G.__YDX_VBL_LocalVisual = nil
        hasActiveVisualPeers = false
        isWritingVisualAttributes = false
    end)
end

pcall(function()
    VisualNameSection:UpdateOptions()
    VisualRankSection:UpdateOptions()
    VisualTab:UpdateSections()
end)

applyVisualProfileSpoof(true)
end)() -- end 6C. Visual Tab block

-- Also allow RightShift to toggle the Octohook menu open/closed (in addition to Octohook's Settings bind)
table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
    if gp or UserInputService:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        if library and type(library.SetOpen) == "function" then
            library:SetOpen(not library.open)
            Config.MenuVisible = library.open
            saveHitboxConfig()
        end
    end
end))

isInitializingUI = false
flushCachedHitbox()

-- PERF: only the ball sphere follows every frame (cheap). The 32-step physics
-- solve, head-aim rebuild and the full Visual spoof are heavy: 10Hz / 10Hz /
-- 0.5Hz. The name spoof is static, so 2s refresh is plenty.
local lastVisualSpoofTick = 0
local lastPredTick = 0
local lastAimTick = 0
table.insert(Connections, RunService.RenderStepped:Connect(function()
    for ball, part in pairs(BallExpanderParts) do
        if ball and ball.Parent and part and part.Parent then
            updateBallExpanderPart(ball, part)
        end
    end
    local now = os.clock()
    if Config.BallPredictionEnabled and (now - lastPredTick) > 0.1 then
        lastPredTick = now
        updateBallPredictionVisual()
    end
    if Config.HeadLookDirectionEnabled and (now - lastAimTick) > 0.1 then
        lastAimTick = now
        updatePlayerHeadAimLines()
    end

    if hasActiveVisualPeers or Config.CustomStreakEnabled or Config.CustomRankEnabled or Config.CustomLevelEnabled then
        if (now - lastVisualSpoofTick) > 2.0 then
            lastVisualSpoofTick = now
            applyVisualProfileSpoof(false)
        end
    end
end))

-- HUD overlap is handled by the Drawing ZIndex (10M) in ydxhooklib.lua.
-- Walking CoreGui/PlayerGui at 4Hz here reintroduced the FPS drop, so no
-- per-frame HUD scan is done in this script.

-- Cleanup handler if re-executed
_G.YDX_VBL_HitboxCleanup = function()
    _G.__YDX_VBL_HitboxToken = nil
    if type(_G.__YDX_VBL_VisualRestore) == "function" then
        pcall(_G.__YDX_VBL_VisualRestore)
        _G.__YDX_VBL_VisualRestore = nil
    end
    pcall(function()
        RunService:UnbindFromRenderStep("YDX_VBL_FreeShiftLock")
    end)
    if UserGameSettings and isShiftLockActive() then
        pcall(function()
            UserGameSettings.RotationType = Enum.RotationType.CameraRelative
        end)
    end
    if JumpValidationMod and OriginalEnterJumpState then
        JumpValidationMod.enterJumpState = OriginalEnterJumpState
    end
    if activeLeadFeetConn then
        pcall(function() activeLeadFeetConn:Disconnect() end)
        activeLeadFeetConn = nil
    end
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)

    for _, part in pairs(BallExpanderParts) do
        pcall(function() part:Destroy() end)
    end
    table.clear(BallExpanderParts)

    for _, entry in pairs(headAimPool) do
        if entry and entry.Cylinder then
            pcall(function() entry.Cylinder:Destroy() end)
        end
    end
    if visualsContainer then
        pcall(function() visualsContainer:Destroy() end)
        visualsContainer = nil
        visualsOriginPart = nil
    end
    table.clear(predAttachments)
    table.clear(predBeams)
    table.clear(headAimPool)
    table.clear(ballVelHistory)

    if HitboxMod and OriginalHitboxGet then
        HitboxMod.get = OriginalHitboxGet
    end
    if ClientHitboxMod and OriginalClientHitboxNew then
        ClientHitboxMod.new = OriginalClientHitboxNew
    end
    if StyleSpecialMod and OriginalComputeSpecialHitbox then
        StyleSpecialMod.computeSpecialHitboxParams = OriginalComputeSpecialHitbox
    end
    if PhysicsMod and OriginalCanInteract then
        PhysicsMod.canInteract = OriginalCanInteract
    end
    if StateMod and OrigHooks.StateGet then
        StateMod.get = OrigHooks.StateGet
    end
    if WiringMod and OrigHooks.WiringPower then
        WiringMod.power = OrigHooks.WiringPower
    end
    if RegistryTossMod and OrigHooks.TossGetCharge then
        RegistryTossMod.getSpecialChargeAndReset = OrigHooks.TossGetCharge
    end
    if GameServiceMod and OrigHooks.GameServiceServe then
        GameServiceMod.Serve = OrigHooks.GameServiceServe
    end
    if StyleSpecialMod and OrigHooks.GetSpecialChargeAndReset then
        StyleSpecialMod.getSpecialChargeAndReset = OrigHooks.GetSpecialChargeAndReset
    end
    if StyleSpecialMod and OrigHooks.GetSpecialChargeSpringed then
        StyleSpecialMod.getSpecialChargeSpringed = OrigHooks.GetSpecialChargeSpringed
    end
    if SpecialMoveMod and OrigHooks.SpecialAngleBetween then
        SpecialMoveMod.angleBetween = OrigHooks.SpecialAngleBetween
    end
    if SpecialMoveMod and OrigHooks.SpecialGetDirection then
        SpecialMoveMod.getDirection = OrigHooks.SpecialGetDirection
    end
    if SpecialControllerMod and OrigHooks.SpecialDebounceSprings then
        SpecialControllerMod.DebounceSprings = OrigHooks.SpecialDebounceSprings
    end
    if SamuraiUtilityMod then
        if OrigHooks.SamuraiGetBankedCharge then
            SamuraiUtilityMod.getBankedCharge = OrigHooks.SamuraiGetBankedCharge
        end
        if OrigHooks.SamuraiComputeHeldCharge then
            SamuraiUtilityMod.computeHeldSpecialCharge = OrigHooks.SamuraiComputeHeldCharge
        end
        if OrigHooks.SamuraiEndCharge then
            SamuraiUtilityMod.endCharge = OrigHooks.SamuraiEndCharge
        end
    end
    if SamuraiCustomUXMod and OrigHooks.SamuraiCustomUXGetCharge then
        SamuraiCustomUXMod.getSpecialCharge = OrigHooks.SamuraiCustomUXGetCharge
    end
    if DoMoveGameMod and OrigHooks.GetPowerAndReset then
        DoMoveGameMod.getPowerAndReset = OrigHooks.GetPowerAndReset
    end
    if OrchestratorMod and OrigHooks.OrchestratorPrepare then
        OrchestratorMod.prepare = OrigHooks.OrchestratorPrepare
    end
    if OrchestratorMod and OrigHooks.OrchestratorBuildContext then
        OrchestratorMod.buildContext = OrigHooks.OrchestratorBuildContext
    end
    if BallServiceMod and OrigHooks.BallServiceCreateHitbox then
        BallServiceMod.CreateHitbox = OrigHooks.BallServiceCreateHitbox
    end
    if BallServiceMod and OrigHooks.BallServiceInteract then
        BallServiceMod.Interact = OrigHooks.BallServiceInteract
    end
    if BallClassMod and OrigHooks.BallClassUpdate then
        BallClassMod.Update = OrigHooks.BallClassUpdate
    end
    pcall(function()
        isApplyingPowerMultipliers = true
        for _, key in ipairs(POWER_ATTR_KEYS) do
            if type(BasePlayerMultipliers[key]) == "number" then
                LocalPlayer:SetAttribute("Multiplier_" .. key, BasePlayerMultipliers[key])
            end
        end
        isApplyingPowerMultipliers = false
    end)
    if GameConfig then
        GameConfig._DebugHitboxes = false
    end
    if library and type(library.Unload) == "function" then
        pcall(function() library:Unload() end)
    end
end

print("[yDxHook | Volleyball Legends] Loaded! Reach:", Config.SphereDiameter * 0.5, "studs")
