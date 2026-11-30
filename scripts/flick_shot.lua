-- ============================================================================
-- Universal + Murder Duels Flick Shot 360 (Humanized Smooth Flick + Unlock All)
-- ============================================================================
-- Features:
--   1. Humanized Smooth 360 Flick Shot:
--      - Press your bound key (Default: [C], rebindable to ANY key or mouse
--        button in the draggable HUD).
--      - Smoothly whips your aim to the enemy's Head using a human ease-out
--        curve (configurable in milliseconds, e.g. 65ms), fires the shot at the
--        exact apex, and smoothly returns your camera back to where you were
--        looking!
--      - Native Murder Duels camera + ThirdPerson.PublishEye + ViewportPointToRay
--        compensation + InputMap.tap("Attack") support, plus universal support
--        for any other FPS/TPS Roblox game.
--   2. Murder Duels + Universal Team Check & Wall Check (ON by default):
--      - Automatically detects teammates vs enemies (Players.Team, MatchSide,
--        workspace.Characters bots, Decoy filtering, PredictedHealth, Reflecting
--        parry check, SmokeOcclusion check, and glass/destructible penetration).
--   3. Murder Duels Full Unlock All (100% Real Icons, Emotes & In-Match Skins):
--      - Pulls every official icon, rarity, and display name from
--        Remotes.ItemIndex:InvokeServer("Catalog"), SeasonPassCatalog.Projection,
--        PackCatalog, CaseFillerPools, and HalloweenWheelState!
--      - Unlocks ALL Knives, Revolvers, Finishers, Emotes, and Abilities!
--      - Full Emote Wheel & Inventory Emote Equipping + Playing support!
--      - Enforces your equipped Knife, Revolver, Icon, Rarity, ShotEffect,
--        ThrowEffect, and Finisher inside matches and across rounds!
--
-- Controls:
--   [RightShift] : Show / Hide Menu
--   [C] (Default): Execute Humanized Flick Shot (click Key button to rebind!)
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer

if _G.YDX_UniversalFlickCleanup then
    pcall(_G.YDX_UniversalFlickCleanup)
end

local Config = {
    Enabled = true,
    FlickKey = Enum.KeyCode.C,          -- Default keybind: C (click Bind button in UI to change)
    FlickMouseBtn = nil,                -- Optional Enum.UserInputType (e.g. MouseButton2, MouseButton3)
    TargetPart = "Head",                -- "Head" or "HumanoidRootPart"
    TeamCheck = true,                   -- Ignore teammates (Murder Duels MatchSide/Team + Universal Team)
    WallCheck = true,                   -- Only flick to visible targets (penetrates glass/destructibles)
    MaxDistance = 1500,                 -- Max distance in studs
    PriorityMode = "Crosshair",         -- "Crosshair" (closest angle to look direction) or "Distance"
    FlickTimeMs = 65,                   -- Humanized flick-in duration in milliseconds (0 = instant, 25..180ms = human smooth)
    ReturnTimeMs = 75,                  -- Humanized flick-back duration in milliseconds
    HoldFrames = 2,                     -- Frames to hold on target head at apex while firing
    Cooldown = 0.12,                    -- Minimum seconds between flicks
    UnlockAll = true,                   -- Murder Duels Unlock All (Knives, Revolvers, Finishers, Emotes, Abilities)
}

_G.YDX_UniversalFlickConfig = Config

local Connections = {}
local isBindingKey = false
local isFlicking = false
local lastFlickTime = 0

local function trackConn(c)
    if c then
        table.insert(Connections, c)
    end
    return c
end

-- ============================================================================
-- 1. Murder Duels Detection & Game Module Bridges
-- ============================================================================
local IsMurderDuels = (game.PlaceId == 120851538706364)
    or (game.GameId == 9561553764)
    or (ReplicatedStorage:FindFirstChild("Knives") ~= nil and ReplicatedStorage:FindFirstChild("Revolvers") ~= nil)

local MD_ThirdPerson = nil
local MD_SmokeOcclusion = nil
local MD_Destructibles = nil
local MD_InputMap = nil
local MD_AbilityCatalog = nil
local MD_EmoteCatalog = nil
local MD_EmoteClient = nil
local MD_PackCatalog = nil
local MD_FixedEffects = nil

if IsMurderDuels then
    pcall(function()
        local shared = ReplicatedStorage:FindFirstChild("Shared")
        if shared then
            if shared:FindFirstChild("ThirdPerson") then
                MD_ThirdPerson = require(shared.ThirdPerson)
            end
            if shared:FindFirstChild("SmokeOcclusion") then
                MD_SmokeOcclusion = require(shared.SmokeOcclusion)
            end
            if shared:FindFirstChild("Destructibles") then
                MD_Destructibles = require(shared.Destructibles)
            end
            if shared:FindFirstChild("EmoteCatalog") then
                MD_EmoteCatalog = require(shared.EmoteCatalog)
            end
            if shared:FindFirstChild("EmoteClient") then
                MD_EmoteClient = require(shared.EmoteClient)
            end
            if shared:FindFirstChild("PackCatalog") then
                MD_PackCatalog = require(shared.PackCatalog)
            end
            if shared:FindFirstChild("FixedEffects") then
                MD_FixedEffects = require(shared.FixedEffects)
            end
        end
        local ext = ReplicatedStorage:FindFirstChild("Extensions")
        if ext and ext:FindFirstChild("InputMap") then
            MD_InputMap = require(ext.InputMap)
        end
        local cats = ReplicatedStorage:FindFirstChild("Catalogs")
        if cats and cats:FindFirstChild("AbilityCatalog") then
            MD_AbilityCatalog = require(cats.AbilityCatalog)
        end
    end)
end

-- ============================================================================
-- 2. Target Acquisition (Murder Duels + Universal 360-Degree Support)
-- ============================================================================
local function isModelTeammate(model, player)
    if model == LocalPlayer.Character then
        return true
    end
    if model:GetAttribute("CheckpointOwnerUserId") == LocalPlayer.UserId then
        return true
    end

    if not Config.TeamCheck then
        if model:GetAttribute("Decoy") == true then
            local mySide = LocalPlayer:GetAttribute("MatchSide")
            if typeof(mySide) == "string" and mySide ~= "" and model:GetAttribute("MatchSide") == mySide then
                return true
            end
        end
        return false
    end

    -- 1. Murder Duels MatchSide attribute check ("A" vs "B")
    local mySide = LocalPlayer:GetAttribute("MatchSide")
    if (typeof(mySide) ~= "string" or mySide == "") and LocalPlayer.Character then
        mySide = LocalPlayer.Character:GetAttribute("MatchSide")
    end
    if typeof(mySide) == "string" and mySide ~= "" then
        local targetSide = model:GetAttribute("MatchSide")
        if (typeof(targetSide) ~= "string" or targetSide == "") and player then
            targetSide = player:GetAttribute("MatchSide")
        end
        if typeof(targetSide) == "string" and targetSide ~= "" then
            return targetSide == mySide
        end
    end

    -- 2. Standard Roblox Team / TeamColor check
    if player and player ~= LocalPlayer then
        if player.Team ~= nil and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team and not player.Neutral then
            return true
        end
        if player.TeamColor ~= nil and LocalPlayer.TeamColor ~= nil and not player.Neutral and not LocalPlayer.Neutral and player.TeamColor == LocalPlayer.TeamColor then
            return true
        end
    end

    return false
end

local function isModelValidTarget(model)
    if not model or not model.Parent or model == LocalPlayer.Character then
        return false
    end
    if model:FindFirstChildOfClass("ForceField") then
        return false
    end
    if model:GetAttribute("Decoy") == true then
        return false
    end
    local reflecting = model:GetAttribute("Reflecting")
    if typeof(reflecting) == "number" then
        local ok, srvNow = pcall(function() return workspace:GetServerTimeNow() end)
        if ok and srvNow < reflecting then
            return false
        end
    end

    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        return false
    end
    local predHealth = hum:GetAttribute("PredictedHealth")
    if typeof(predHealth) == "number" and predHealth <= 0 then
        return false
    end

    return true
end

local function getTargetPart(char)
    if not char then return nil end
    local preferred = char:FindFirstChild(Config.TargetPart)
    if preferred and preferred:IsA("BasePart") then
        return preferred
    end
    return char:FindFirstChild("Head")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("HumanoidRootPart")
        or char.PrimaryPart
end

local function getEyeCFrame()
    if IsMurderDuels and MD_ThirdPerson and type(MD_ThirdPerson.GetEye) == "function" then
        local ok, eye = pcall(MD_ThirdPerson.GetEye)
        if ok and typeof(eye) == "CFrame" then
            return eye
        end
    end
    local cam = workspace.CurrentCamera
    return cam and cam.CFrame or CFrame.identity
end

local function hasLineOfSight(originPos, targetPart, targetChar)
    if not Config.WallCheck then
        return true
    end

    if IsMurderDuels and MD_SmokeOcclusion and type(MD_SmokeOcclusion.IsBlocked) == "function" then
        local ok, blocked = pcall(MD_SmokeOcclusion.IsBlocked, originPos, targetPart.Position)
        if ok and blocked == true then
            return false
        end
    end

    local cam = workspace.CurrentCamera
    local exclude = {}
    if LocalPlayer.Character then
        table.insert(exclude, LocalPlayer.Character)
    end
    if cam then
        table.insert(exclude, cam)
    end
    local bin = workspace:FindFirstChild("Bin")
    if bin then
        table.insert(exclude, bin)
    end
    local destFolder = workspace:FindFirstChild("Destructibles")
    if destFolder then
        table.insert(exclude, destFolder)
    end

    local charsFolder = workspace:FindFirstChild("Characters")
    if charsFolder then
        for _, ch in ipairs(charsFolder:GetChildren()) do
            if ch ~= targetChar and ch ~= LocalPlayer.Character then
                local plr = Players:GetPlayerFromCharacter(ch)
                if not isModelValidTarget(ch) or isModelTeammate(ch, plr) then
                    table.insert(exclude, ch)
                end
            end
        end
    end

    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = exclude
    rp.IgnoreWater = true

    local curOrigin = originPos
    local targetPos = targetPart.Position

    for _ = 1, 8 do
        local delta = targetPos - curOrigin
        local dist = delta.Magnitude
        if dist <= 0.05 then
            return true
        end

        local hit = workspace:Raycast(curOrigin, delta, rp)
        if not hit or not hit.Instance then
            return true
        end

        local inst = hit.Instance
        if inst == targetPart or inst:IsDescendantOf(targetChar) then
            return true
        end

        local isPassthrough = false
        if inst.Name == "__Glass" or inst.CanCollide == false or inst.Transparency >= 0.9 then
            isPassthrough = true
        elseif IsMurderDuels and MD_Destructibles and type(MD_Destructibles.IsDestructible) == "function" then
            local ok, isDest = pcall(MD_Destructibles.IsDestructible, inst)
            if ok and isDest then
                isPassthrough = true
            end
        end

        if isPassthrough then
            table.insert(exclude, inst)
            rp.FilterDescendantsInstances = exclude
            curOrigin = hit.Position + delta.Unit * 0.05
        else
            return false
        end
    end

    return false
end

local function collectCandidateCharacters()
    local candidates = {}
    local seen = {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and not seen[p.Character] then
            seen[p.Character] = true
            table.insert(candidates, {
                model = p.Character,
                player = p,
                name = p.DisplayName or p.Name
            })
        end
    end

    local charsFolder = workspace:FindFirstChild("Characters")
    if charsFolder then
        for _, model in ipairs(charsFolder:GetChildren()) do
            if model:IsA("Model") and not seen[model] and model ~= LocalPlayer.Character then
                seen[model] = true
                local p = Players:GetPlayerFromCharacter(model)
                local dispName = (p and (p.DisplayName or p.Name))
                    or model:GetAttribute("BotDisplayName")
                    or model.Name
                table.insert(candidates, {
                    model = model,
                    player = p,
                    name = tostring(dispName)
                })
            end
        end
    end

    return candidates
end

local function findBestFlickTarget()
    local cam = workspace.CurrentCamera
    if not cam then return nil, nil, nil end

    local eyeCF = getEyeCFrame()
    local eyePos = eyeCF.Position
    local camLook = eyeCF.LookVector
    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)
    local refPos = (myRoot and myRoot.Position) or eyePos

    local bestModel = nil
    local bestPart = nil
    local bestName = nil
    local bestScore = math.huge

    for _, cand in ipairs(collectCandidateCharacters()) do
        local model = cand.model
        local plr = cand.player
        if isModelValidTarget(model) and not isModelTeammate(model, plr) then
            local part = getTargetPart(model)
            if part then
                local dist = (part.Position - refPos).Magnitude
                if dist <= Config.MaxDistance and hasLineOfSight(eyePos, part, model) then
                    local score
                    if Config.PriorityMode == "Distance" then
                        score = dist
                    else
                        local dirUnit = (part.Position - eyePos).Unit
                        local dot = math.clamp(camLook:Dot(dirUnit), -1, 1)
                        local angleScore = (1 - dot) * 1000
                        score = angleScore + (dist * 0.15)
                    end

                    if score < bestScore then
                        bestScore = score
                        bestModel = model
                        bestPart = part
                        bestName = cand.name
                    end
                end
            end
        end
    end

    return bestModel, bestPart, bestName
end

-- ============================================================================
-- 3. Universal + Murder Duels Shot Trigger & Camera Alignment
-- ============================================================================
local function computeAimRotation(originPos, targetPos)
    local delta = targetPos - originPos
    if delta.Magnitude < 0.001 then
        return CFrame.identity
    end
    local baseLook = CFrame.lookAt(originPos, targetPos)

    local cam = workspace.CurrentCamera
    if IsMurderDuels and cam then
        local ok, compensated = pcall(function()
            local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local cursorGui = pGui and pGui:FindFirstChild("Cursor")
            if cursorGui and cursorGui:IsA("ScreenGui") then
                local vp = cam.ViewportSize
                local cx = vp.X * 0.5
                local cy = cursorGui.AbsoluteSize.Y * 0.5
                local unitRay = cam:ViewportPointToRay(cx, cy)
                local localDir = cam.CFrame:VectorToObjectSpace(unitRay.Direction).Unit
                local pitchOffset = math.asin(math.clamp(localDir.Y, -0.5, 0.5))
                local yawOffset = math.atan2(localDir.X, -localDir.Z)
                return (baseLook * CFrame.Angles(-pitchOffset, -yawOffset, 0)).Rotation
            end
            return nil
        end)
        if ok and compensated then
            return compensated
        end
    end

    return baseLook.Rotation
end

local function applyAimRotation(rotCFrame, targetPos)
    local cam = workspace.CurrentCamera
    if not cam then return end

    local camPos = cam.CFrame.Position
    local newCamCF = CFrame.new(camPos) * rotCFrame
    cam.CFrame = newCamCF

    if IsMurderDuels and MD_ThirdPerson and type(MD_ThirdPerson.PublishEye) == "function" then
        local eyeOrigin = camPos
        local okEye, curEye = pcall(MD_ThirdPerson.GetEye)
        if okEye and typeof(curEye) == "CFrame" then
            eyeOrigin = curEye.Position
        end
        local eyeRot = targetPos and computeAimRotation(eyeOrigin, targetPos) or rotCFrame
        pcall(MD_ThirdPerson.PublishEye, CFrame.new(eyeOrigin) * eyeRot)
    end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)
    if myRoot and myRoot.Parent then
        local rPos = myRoot.Position
        local lookVec = rotCFrame.LookVector
        local flatLook = Vector3.new(lookVec.X, 0, lookVec.Z)
        if flatLook.Magnitude > 0.05 then
            myRoot.CFrame = CFrame.lookAt(rPos, rPos + flatLook.Unit)
        end
    end
end

local function pressFireInput()
    if IsMurderDuels and MD_InputMap and type(MD_InputMap.tap) == "function" then
        pcall(MD_InputMap.tap, "Attack")
    end

    if type(mouse1press) == "function" then
        pcall(mouse1press)
    elseif type(mouse1click) == "function" then
        pcall(mouse1click)
    elseif VirtualInputManager then
        pcall(function()
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
            local inset = GuiService:GetGuiInset()
            local cx = math.floor(vp.X * 0.5)
            local cy = math.floor(vp.Y * 0.5) + inset.Y
            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
        end)
    end

    if not IsMurderDuels then
        pcall(function()
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool then
                tool:Activate()
            end
        end)
    end
end

local function releaseFireInput()
    if type(mouse1release) == "function" then
        pcall(mouse1release)
    elseif VirtualInputManager then
        pcall(function()
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
            local inset = GuiService:GetGuiInset()
            local cx = math.floor(vp.X * 0.5)
            local cy = math.floor(vp.Y * 0.5) + inset.Y
            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
        end)
    end

    if not IsMurderDuels then
        pcall(function()
            local char = LocalPlayer.Character
            local tool = char and char:FindFirstChildOfClass("Tool")
            if tool then
                tool:Deactivate()
            end
        end)
    end
end

local function humanEaseOut(t)
    t = math.clamp(t, 0, 1)
    return 1 - ((1 - t) ^ 3)
end

-- ============================================================================
-- 4. Humanized Flick Shot Execution (Smooth Whip -> Headshot -> Smooth Return)
-- ============================================================================
local function executeFlickShot()
    if not Config.Enabled or isFlicking then
        return
    end
    local now = os.clock()
    if (now - lastFlickTime) < Config.Cooldown then
        return
    end

    local cam = workspace.CurrentCamera
    if not cam then
        return
    end

    local targetModel, targetPart = findBestFlickTarget()
    if not (targetModel and targetPart and targetPart.Parent) then
        return
    end

    isFlicking = true
    lastFlickTime = now

    local savedCamRot = cam.CFrame.Rotation
    local myChar = LocalPlayer.Character
    local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)
    local savedRootRot = myRoot and myRoot.CFrame.Rotation or nil

    local currentOverrideRot = savedCamRot
    local currentTargetPos = targetPart.Position

    local bindName = "YDX_FlickShotLock"
    pcall(function()
        RunService:UnbindFromRenderStep(bindName)
    end)

    RunService:BindToRenderStep(bindName, Enum.RenderPriority.Last.Value + 10, function()
        applyAimRotation(currentOverrideRot, currentTargetPos)
    end)

    task.spawn(function()
        local flickInSec = math.clamp((tonumber(Config.FlickTimeMs) or 65) / 1000, 0, 0.35)
        local flickBackSec = math.clamp((tonumber(Config.ReturnTimeMs) or 75) / 1000, 0, 0.35)

        -- PHASE 1: Humanized Smooth Whip Toward Enemy Head
        if flickInSec > 0.005 then
            local t0 = os.clock()
            while true do
                RunService.RenderStepped:Wait()
                if not (targetPart and targetPart.Parent) then
                    break
                end
                local elapsed = os.clock() - t0
                local alpha = humanEaseOut(elapsed / flickInSec)
                local camOrigin = (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or Vector3.zero
                local goalRot = computeAimRotation(camOrigin, targetPart.Position)
                currentOverrideRot = savedCamRot:Lerp(goalRot, alpha)
                currentTargetPos = nil
                applyAimRotation(currentOverrideRot, nil)
                if elapsed >= flickInSec then
                    break
                end
            end
        end

        -- PHASE 2: Lock Dead-On Target Head at Apex & Fire
        if targetPart and targetPart.Parent then
            local camOrigin = (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or Vector3.zero
            currentTargetPos = targetPart.Position
            currentOverrideRot = computeAimRotation(camOrigin, currentTargetPos)
            applyAimRotation(currentOverrideRot, currentTargetPos)
        end

        pressFireInput()

        local holdCount = math.clamp(tonumber(Config.HoldFrames) or 2, 1, 8)
        for _ = 1, holdCount do
            RunService.RenderStepped:Wait()
            if targetPart and targetPart.Parent then
                local camOrigin = (workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position) or Vector3.zero
                currentTargetPos = targetPart.Position
                currentOverrideRot = computeAimRotation(camOrigin, currentTargetPos)
                applyAimRotation(currentOverrideRot, currentTargetPos)
            end
        end

        releaseFireInput()

        local apexRot = currentOverrideRot
        currentTargetPos = nil

        -- PHASE 3: Humanized Smooth Whip Back to Original Camera Angle
        if flickBackSec > 0.005 then
            local t1 = os.clock()
            while true do
                RunService.RenderStepped:Wait()
                local elapsed = os.clock() - t1
                local alpha = humanEaseOut(elapsed / flickBackSec)
                currentOverrideRot = apexRot:Lerp(savedCamRot, alpha)
                applyAimRotation(currentOverrideRot, nil)
                if elapsed >= flickBackSec then
                    break
                end
            end
        end

        pcall(function()
            RunService:UnbindFromRenderStep(bindName)
        end)

        if workspace.CurrentCamera then
            workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position) * savedCamRot
        end
        if myRoot and myRoot.Parent and savedRootRot then
            myRoot.CFrame = CFrame.new(myRoot.Position) * savedRootRot
        end

        isFlicking = false
    end)
end

-- ============================================================================
-- 5. Murder Duels Full Unlock All (Real Icons, Emotes, Skins & In-Match Enforcement)
-- ============================================================================
-- Persist UnlockAll state across script reloads AND across server switches via JSON file
local STATE_FILE_NAME = "ydx_murder_duels_state.json"

_G.YDX_MD_UnlockState = _G.YDX_MD_UnlockState or {
    Hooked = false,
    CatalogLoaded = false,
    ApplyingSkin = false,
    LoadedFromDisk = false,
    EquippedKnife = LocalPlayer:GetAttribute("KnifeSkin") or "Default",
    EquippedRevolver = LocalPlayer:GetAttribute("RevolverSkin") or "Default",
    WeaponFinishers = {},
    EmoteLoadout = {},
    ItemMeta = {
        Knife = {},
        Revolver = {},
        Finisher = {},
        Emote = {},
        Crate = {},
    },
    ValidNames = {
        Knife = {},
        Revolver = {},
        Finisher = {},
    }
}
local UnlockAllState = _G.YDX_MD_UnlockState

local function savePersistentState()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        local emoteTable = {}
        for slot, entry in pairs(UnlockAllState.EmoteLoadout or {}) do
            if type(entry) == "table" and type(entry.ItemId) == "string" then
                emoteTable[tostring(slot)] = {
                    InstanceId = entry.InstanceId or ("YDX_UNLOCK_Emote_" .. entry.ItemId),
                    ItemId = entry.ItemId
                }
            end
        end

        local payload = {
            EquippedKnife = UnlockAllState.EquippedKnife or "Default",
            EquippedRevolver = UnlockAllState.EquippedRevolver or "Default",
            WeaponFinishers = UnlockAllState.WeaponFinishers or {},
            EmoteLoadout = emoteTable,
            Config = {
                Enabled = Config.Enabled,
                FlickKeyName = Config.FlickKey and Config.FlickKey.Name or nil,
                FlickMouseBtnName = Config.FlickMouseBtn and Config.FlickMouseBtn.Name or nil,
                TargetPart = Config.TargetPart,
                TeamCheck = Config.TeamCheck,
                WallCheck = Config.WallCheck,
                PriorityMode = Config.PriorityMode,
                FlickTimeMs = Config.FlickTimeMs,
                ReturnTimeMs = Config.ReturnTimeMs,
                UnlockAll = Config.UnlockAll,
            }
        }
        writefile(STATE_FILE_NAME, HttpService:JSONEncode(payload))
    end)
end

local function loadPersistentState()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return false
    end
    local loaded = false
    pcall(function()
        if not isfile(STATE_FILE_NAME) then
            return
        end
        local raw = readfile(STATE_FILE_NAME)
        if type(raw) ~= "string" or raw == "" then
            return
        end
        local data = HttpService:JSONDecode(raw)
        if type(data) ~= "table" then
            return
        end

        if type(data.EquippedKnife) == "string" and data.EquippedKnife ~= "" then
            UnlockAllState.EquippedKnife = data.EquippedKnife
        end
        if type(data.EquippedRevolver) == "string" and data.EquippedRevolver ~= "" then
            UnlockAllState.EquippedRevolver = data.EquippedRevolver
        end
        if type(data.WeaponFinishers) == "table" then
            for k, v in pairs(data.WeaponFinishers) do
                if type(k) == "string" and type(v) == "string" then
                    UnlockAllState.WeaponFinishers[k] = v
                end
            end
        end
        if type(data.EmoteLoadout) == "table" then
            local restoredEmotes = {}
            for slotStr, entry in pairs(data.EmoteLoadout) do
                local slotNum = tonumber(slotStr)
                if slotNum and type(entry) == "table" and type(entry.ItemId) == "string" then
                    restoredEmotes[slotNum] = {
                        InstanceId = entry.InstanceId or ("YDX_UNLOCK_Emote_" .. entry.ItemId),
                        ItemId = entry.ItemId
                    }
                end
            end
            if next(restoredEmotes) ~= nil then
                UnlockAllState.EmoteLoadout = restoredEmotes
            end
        end
        if type(data.Config) == "table" then
            local cfg = data.Config
            if type(cfg.Enabled) == "boolean" then Config.Enabled = cfg.Enabled end
            if type(cfg.TargetPart) == "string" then Config.TargetPart = cfg.TargetPart end
            if type(cfg.TeamCheck) == "boolean" then Config.TeamCheck = cfg.TeamCheck end
            if type(cfg.WallCheck) == "boolean" then Config.WallCheck = cfg.WallCheck end
            if type(cfg.PriorityMode) == "string" then Config.PriorityMode = cfg.PriorityMode end
            if type(cfg.FlickTimeMs) == "number" then Config.FlickTimeMs = cfg.FlickTimeMs end
            if type(cfg.ReturnTimeMs) == "number" then Config.ReturnTimeMs = cfg.ReturnTimeMs end
            if type(cfg.UnlockAll) == "boolean" then Config.UnlockAll = cfg.UnlockAll end
            if type(cfg.FlickKeyName) == "string" and Enum.KeyCode[cfg.FlickKeyName] then
                Config.FlickKey = Enum.KeyCode[cfg.FlickKeyName]
                Config.FlickMouseBtn = nil
            elseif type(cfg.FlickMouseBtnName) == "string" and Enum.UserInputType[cfg.FlickMouseBtnName] then
                Config.FlickKey = nil
                Config.FlickMouseBtn = Enum.UserInputType[cfg.FlickMouseBtnName]
            end
        end
        UnlockAllState.LoadedFromDisk = true
        loaded = true
    end)
    return loaded
end

-- Load saved skins/emotes/settings from disk immediately (overrides server reset on join!)
loadPersistentState()

-- Queue auto-reload on server teleport so switching servers automatically re-equips your skins!
do
    local qtp = (type(queue_on_teleport) == "function" and queue_on_teleport)
        or (type(queueonteleport) == "function" and queueonteleport)
        or (type(syn) == "table" and type(syn.queue_on_teleport) == "function" and syn.queue_on_teleport)
    if qtp and not _G.YDX_FlickTeleportQueued then
        _G.YDX_FlickTeleportQueued = true
        pcall(qtp, [[
            task.spawn(function()
                if not game:IsLoaded() then
                    game.Loaded:Wait()
                end
                local Players = game:GetService("Players")
                while not Players.LocalPlayer do
                    task.wait(0.1)
                end
                task.wait(0.5)
                if type(isfile) == "function" and type(readfile) == "function" and isfile("flick_shot.lua") then
                    loadstring(readfile("flick_shot.lua"))()
                end
            end)
        ]])
    end
end

local DEFAULT_KNIFE_ICON = "rbxassetid://103518456673098"
local DEFAULT_REV_ICON = "rbxassetid://88923165127035"

-- Fallback icons for special unreleased/admin/clan items not in ItemIndex
local SPECIAL_ITEM_FALLBACKS = {
    ["Knife:Default"] = { Name = "Default", Rarity = "Common", Icon = DEFAULT_KNIFE_ICON },
    ["Revolver:Default"] = { Name = "Default", Rarity = "Common", Icon = DEFAULT_REV_ICON },
    ["Knife:Hollow"] = { Name = "Hollow", Rarity = "Secret", Icon = "rbxassetid://137072570598240" },
    ["Knife:Paintbrush"] = { Name = "Paintbrush", Rarity = "Legendary", Icon = "rbxassetid://71088536784631" },
    ["Knife:OG"] = { Name = "OG Knife", Rarity = "Legendary", Icon = "rbxassetid://118790627055947" },
    ["Knife:ChampionKnife"] = { Name = "Champion Knife", Rarity = "Secret", Icon = "rbxassetid://132903002071637" },
    ["Knife:RedStiletto"] = { Name = "Red Stiletto", Rarity = "Legendary", Icon = "rbxassetid://107314489273924" },
    ["Revolver:ChampionSniper"] = { Name = "Champion Sniper", Rarity = "Secret", Icon = "rbxassetid://91541830281504" },
    ["Revolver:RedLuger"] = { Name = "Red Luger", Rarity = "Legendary", Icon = "rbxassetid://106649051731783" },
    ["Revolver:PurpleLuger"] = { Name = "Purple Luger", Rarity = "Legendary", Icon = "rbxassetid://105128254496254" },
    ["Revolver:InfinityRay"] = { Name = "Infinity Ray", Rarity = "Secret", Icon = "rbxassetid://128274569084868" },
    ["Revolver:MoneyGun"] = { Name = "Money Gun", Rarity = "Legendary", Icon = "rbxassetid://98610346948622" },
}

local function prettifyId(id)
    local s = tostring(id):gsub("(%l)(%u)", "%1 %2"):gsub("(%u)(%u%l)", "%1 %2")
    return s
end

local function isNonPlaceholderIcon(icon, kind)
    if type(icon) ~= "string" or icon == "" then
        return false
    end
    if kind == "Knife" and icon == DEFAULT_KNIFE_ICON then
        return false
    end
    if kind == "Revolver" and icon == DEFAULT_REV_ICON then
        return false
    end
    return true
end

local function registerItemMeta(kind, itemId, name, icon, rarity, desc, extra)
    if not UnlockAllState.ItemMeta[kind] or type(itemId) ~= "string" or itemId == "" then
        return
    end
    local entry = UnlockAllState.ItemMeta[kind][itemId] or {}
    if type(name) == "string" and name ~= "" then
        entry.Name = name
    end
    if type(icon) == "string" and icon ~= "" then
        if not entry.Icon or entry.Icon == "" or isNonPlaceholderIcon(icon, kind) or itemId == "Default" then
            entry.Icon = icon
        end
    end
    if type(rarity) == "string" and rarity ~= "" then
        entry.Rarity = rarity
    end
    if type(desc) == "string" and desc ~= "" then
        entry.Description = desc
    end
    if type(extra) == "table" then
        if extra.GlobalCopies then entry.GlobalCopies = extra.GlobalCopies end
        if extra.MaxSupply then entry.MaxSupply = extra.MaxSupply end
    end
    UnlockAllState.ItemMeta[kind][itemId] = entry
end

local function harvestCatalogMetadata()
    if not IsMurderDuels then return end

    -- 0. Load valid weapon/finisher lists from ReplicatedStorage.CmdrLists so we ignore dummy test rigs like "Setup" or "KnifeRoot"
    pcall(function()
        local cmdrLists = ReplicatedStorage:FindFirstChild("CmdrLists")
        if cmdrLists then
            local kVal = cmdrLists:FindFirstChild("KnifeSkins")
            if kVal and kVal:IsA("StringValue") then
                for _, id in ipairs(HttpService:JSONDecode(kVal.Value)) do
                    UnlockAllState.ValidNames.Knife[id] = true
                end
            end
            local rVal = cmdrLists:FindFirstChild("RevolverSkins")
            if rVal and rVal:IsA("StringValue") then
                for _, id in ipairs(HttpService:JSONDecode(rVal.Value)) do
                    UnlockAllState.ValidNames.Revolver[id] = true
                end
            end
            local fVal = cmdrLists:FindFirstChild("Finishers")
            if fVal and fVal:IsA("StringValue") then
                for _, id in ipairs(HttpService:JSONDecode(fVal.Value)) do
                    UnlockAllState.ValidNames.Finisher[id] = true
                end
            end
        end
    end)

    -- 1. Primary Authoritative Source: Remotes.ItemIndex:InvokeServer("Catalog") (251 items with official Icons, Names, Rarity, GlobalCopies)
    if not UnlockAllState.CatalogLoaded then
        pcall(function()
            local rem = ReplicatedStorage:FindFirstChild("Remotes")
            local itemIndex = rem and rem:FindFirstChild("ItemIndex")
            if itemIndex and itemIndex:IsA("RemoteFunction") then
                local ok, catalog = pcall(function()
                    return itemIndex:InvokeServer("Catalog")
                end)
                if ok and type(catalog) == "table" and #catalog > 0 then
                    UnlockAllState.CatalogLoaded = true
                    for _, it in ipairs(catalog) do
                        if type(it) == "table" and type(it.Kind) == "string" and type(it.ItemId) == "string" then
                            registerItemMeta(it.Kind, it.ItemId, it.Name, it.Icon, it.Rarity, it.Description, it)
                        end
                    end
                end
            end
        end)
    end

    -- 2. SeasonPassCatalog.Projection JSON StringValue
    pcall(function()
        local cats = ReplicatedStorage:FindFirstChild("Catalogs")
        local spCat = cats and cats:FindFirstChild("SeasonPassCatalog")
        local proj = spCat and spCat:FindFirstChild("Projection")
        if proj and proj:IsA("StringValue") and proj.Value ~= "" then
            local decoded = HttpService:JSONDecode(proj.Value)
            if type(decoded) == "table" then
                for key, data in pairs(decoded) do
                    local kind, itemId = tostring(key):match("^([^:]+):(.+)$")
                    if kind and itemId and type(data) == "table" then
                        registerItemMeta(kind, itemId, data.Name, data.Icon, data.Rarity, data.Description)
                    end
                end
            end
        end
    end)

    -- 3. PackCatalog PreviewItems & Colors
    pcall(function()
        if MD_PackCatalog and type(MD_PackCatalog.Packs) == "table" then
            for _, pack in pairs(MD_PackCatalog.Packs) do
                if type(pack.PreviewItems) == "table" then
                    for _, pi in ipairs(pack.PreviewItems) do
                        if type(pi) == "table" and pi.Kind and pi.ItemId then
                            registerItemMeta(pi.Kind, pi.ItemId, pi.Name, pi.Icon, pi.Rarity)
                        end
                    end
                end
                if type(pack.Colors) == "table" then
                    for _, col in ipairs(pack.Colors) do
                        if type(col.PreviewItems) == "table" then
                            for _, pi in ipairs(col.PreviewItems) do
                                if type(pi) == "table" and pi.Kind and pi.ItemId then
                                    registerItemMeta(pi.Kind, pi.ItemId, pi.Name, pi.Icon, pi.Rarity)
                                end
                            end
                        end
                    end
                end
            end
        end
    end)

    -- 4. HalloweenWheelState JSON StringValue
    pcall(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        local hwState = rem and rem:FindFirstChild("HalloweenWheelState")
        if hwState and hwState:IsA("StringValue") and hwState.Value ~= "" then
            local decoded = HttpService:JSONDecode(hwState.Value)
            if type(decoded) == "table" then
                for _, listName in ipairs({ "standard", "ultra" }) do
                    for _, slot in ipairs(decoded[listName] or {}) do
                        if type(slot) == "table" and (slot.kind == "Knife" or slot.kind == "Revolver" or slot.kind == "Finisher") and type(slot.name) == "string" then
                            local cleanId = slot.name:gsub("%s+", "")
                            registerItemMeta(slot.kind, cleanId, slot.name, slot.icon, slot.rarity)
                        end
                    end
                end
            end
        end
    end)

    -- 5. EmoteCatalog (All 22 Emotes with exact official Icons, Names, Rarity, Descriptions)
    if MD_EmoteCatalog and type(MD_EmoteCatalog.Defs) == "table" then
        for id, def in pairs(MD_EmoteCatalog.Defs) do
            if type(def) == "table" then
                registerItemMeta("Emote", id, def.Name or prettifyId(id), def.Icon, def.Rarity or "Rare", def.Description)
            end
        end
    end

    -- 6. Apply special item fallbacks for admin/clan/default weapons
    for key, fb in pairs(SPECIAL_ITEM_FALLBACKS) do
        local kind, itemId = key:match("^([^:]+):(.+)$")
        if kind and itemId then
            registerItemMeta(kind, itemId, fb.Name, fb.Icon, fb.Rarity)
        end
    end

    -- 7. Ensure all valid Knives in ReplicatedStorage.Knives & Revolvers in ReplicatedStorage.Revolvers are registered
    local knivesFolder = ReplicatedStorage:FindFirstChild("Knives")
    if knivesFolder then
        for _, child in ipairs(knivesFolder:GetChildren()) do
            local id = child.Name
            if child:IsA("Model") and (next(UnlockAllState.ValidNames.Knife) == nil or UnlockAllState.ValidNames.Knife[id]) then
                local existing = UnlockAllState.ItemMeta.Knife[id]
                registerItemMeta(
                    "Knife",
                    id,
                    (existing and existing.Name) or prettifyId(id),
                    (existing and existing.Icon) or DEFAULT_KNIFE_ICON,
                    (existing and existing.Rarity) or "Legendary"
                )
            end
        end
    end

    local revsFolder = ReplicatedStorage:FindFirstChild("Revolvers")
    if revsFolder then
        for _, child in ipairs(revsFolder:GetChildren()) do
            local id = child.Name
            if child:IsA("Model") and (next(UnlockAllState.ValidNames.Revolver) == nil or UnlockAllState.ValidNames.Revolver[id]) then
                local existing = UnlockAllState.ItemMeta.Revolver[id]
                registerItemMeta(
                    "Revolver",
                    id,
                    (existing and existing.Name) or prettifyId(id),
                    (existing and existing.Icon) or DEFAULT_REV_ICON,
                    (existing and existing.Rarity) or "Legendary"
                )
            end
        end
    end
end

local function applySkinToPlayerAndChar(kind, itemId)
    if not IsMurderDuels or type(itemId) ~= "string" or itemId == "" then
        return
    end
    if UnlockAllState.ApplyingSkin then
        return
    end
    UnlockAllState.ApplyingSkin = true

    pcall(function()
        local meta = (UnlockAllState.ItemMeta[kind] and UnlockAllState.ItemMeta[kind][itemId]) or {
            Name = prettifyId(itemId),
            Rarity = itemId == "Default" and "Common" or "Legendary",
            Icon = kind == "Knife" and DEFAULT_KNIFE_ICON or DEFAULT_REV_ICON
        }
        local finId = UnlockAllState.WeaponFinishers[kind .. ":" .. itemId]
        local finMeta = finId and UnlockAllState.ItemMeta.Finisher[finId] or nil

        local targets = { LocalPlayer }
        if LocalPlayer.Character then
            table.insert(targets, LocalPlayer.Character)
        end

        if kind == "Knife" then
            UnlockAllState.EquippedKnife = itemId
            local throwFx = "Default"
            if MD_FixedEffects and type(MD_FixedEffects.For) == "function" then
                local okFx, fx = pcall(MD_FixedEffects.For, MD_FixedEffects.KNIFE, itemId)
                if okFx and type(fx) == "string" then throwFx = fx end
            end

            for _, t in ipairs(targets) do
                if t:GetAttribute("KnifeSkin") ~= itemId then
                    t:SetAttribute("KnifeSkin", itemId)
                end
                t:SetAttribute("KnifeName", meta.Name or itemId)
                t:SetAttribute("KnifeRarity", meta.Rarity or "Legendary")
                if meta.Icon and meta.Icon ~= "" then
                    t:SetAttribute("KnifeIcon", meta.Icon)
                end
                t:SetAttribute("ThrowEffect", throwFx)
                if finId then
                    t:SetAttribute("KnifeFinisher", finId)
                    t:SetAttribute("KnifeFinisherName", finMeta and finMeta.Name or prettifyId(finId))
                    t:SetAttribute("KnifeFinisherRarity", finMeta and finMeta.Rarity or "Legendary")
                end
            end
        elseif kind == "Revolver" then
            UnlockAllState.EquippedRevolver = itemId
            local shotFx = "Default"
            if MD_FixedEffects and type(MD_FixedEffects.For) == "function" then
                local okFx, fx = pcall(MD_FixedEffects.For, MD_FixedEffects.REVOLVER, itemId)
                if okFx and type(fx) == "string" then shotFx = fx end
            end

            for _, t in ipairs(targets) do
                if t:GetAttribute("RevolverSkin") ~= itemId then
                    t:SetAttribute("RevolverSkin", itemId)
                end
                t:SetAttribute("RevolverName", meta.Name or itemId)
                t:SetAttribute("RevolverRarity", meta.Rarity or "Legendary")
                if meta.Icon and meta.Icon ~= "" then
                    t:SetAttribute("RevolverIcon", meta.Icon)
                end
                t:SetAttribute("ShotEffect", shotFx)
                if finId then
                    t:SetAttribute("RevolverFinisher", finId)
                    t:SetAttribute("RevolverFinisherName", finMeta and finMeta.Name or prettifyId(finId))
                    t:SetAttribute("RevolverFinisherRarity", finMeta and finMeta.Rarity or "Legendary")
                end
            end
        end
    end)

    UnlockAllState.ApplyingSkin = false
end

local function parseUnlockedInstanceId(instId)
    if type(instId) ~= "string" then return nil, nil end
    local kind, itemId = instId:match("^YDX_UNLOCK_(%a+)_(.+)$")
    return kind, itemId
end

local function buildUnlockedInventorySnapshot(baseSnap)
    harvestCatalogMetadata()

    local snap = type(baseSnap) == "table" and baseSnap or {}
    local existingItems = type(snap.Items) == "table" and snap.Items or {}
    local crates = type(snap.Crates) == "table" and snap.Crates or {}

    local seenKeys = {}
    local newItems = {}

    local curKnife = (UnlockAllState.EquippedKnife ~= "Default" and UnlockAllState.EquippedKnife)
        or LocalPlayer:GetAttribute("KnifeSkin")
        or "Default"
    local curRev = (UnlockAllState.EquippedRevolver ~= "Default" and UnlockAllState.EquippedRevolver)
        or LocalPlayer:GetAttribute("RevolverSkin")
        or "Default"

    local equippedEmoteSlots = {}
    for slotNum, entry in pairs(UnlockAllState.EmoteLoadout) do
        if type(entry) == "table" and type(entry.ItemId) == "string" then
            equippedEmoteSlots[entry.ItemId] = tonumber(slotNum)
        end
    end

    for _, item in ipairs(existingItems) do
        if type(item) == "table" and type(item.Kind) == "string" then
            local id = item.ItemId or item.CrateId
            local uKind, _ = parseUnlockedInstanceId(item.InstanceId)

            -- Keep real server items and update their metadata from our authoritative catalog
            if not uKind and id then
                registerItemMeta(item.Kind, id, item.Name, item.Icon, item.Rarity, item.Description, item)
                local meta = UnlockAllState.ItemMeta[item.Kind] and UnlockAllState.ItemMeta[item.Kind][id]
                if meta then
                    if meta.Icon and meta.Icon ~= "" then item.Icon = meta.Icon end
                    if meta.Name and meta.Name ~= "" then item.Name = meta.Name end
                    if meta.Rarity and meta.Rarity ~= "" then item.Rarity = meta.Rarity end
                end

                if item.Kind == "Knife" then
                    item.IsEquipped = (id == curKnife)
                elseif item.Kind == "Revolver" then
                    item.IsEquipped = (id == curRev)
                elseif item.Kind == "Emote" then
                    local eSlot = equippedEmoteSlots[id]
                    item.IsEquipped = (eSlot ~= nil)
                    item.EmoteSlot = eSlot
                end

                seenKeys[item.Kind .. ":" .. tostring(id)] = item
                table.insert(newItems, item)
            end
        end
    end

    for _, kind in ipairs({ "Knife", "Revolver", "Finisher", "Emote" }) do
        local metaMap = UnlockAllState.ItemMeta[kind] or {}
        for itemId, meta in pairs(metaMap) do
            local key = kind .. ":" .. itemId
            local finId = UnlockAllState.WeaponFinishers[key]
            local finMeta = finId and UnlockAllState.ItemMeta.Finisher[finId] or nil
            local eSlot = (kind == "Emote") and equippedEmoteSlots[itemId] or nil

            if not seenKeys[key] then
                local instId = "YDX_UNLOCK_" .. kind .. "_" .. itemId
                local isEq = (kind == "Knife" and itemId == curKnife)
                    or (kind == "Revolver" and itemId == curRev)
                    or (kind == "Emote" and eSlot ~= nil)
                    or false

                local itemEntry = {
                    Kind = kind,
                    ItemId = itemId,
                    InstanceId = instId,
                    InstanceIds = { instId },
                    Name = meta.Name or prettifyId(itemId),
                    Rarity = meta.Rarity or "Legendary",
                    Icon = meta.Icon or (kind == "Knife" and DEFAULT_KNIFE_ICON or (kind == "Revolver" and DEFAULT_REV_ICON or "")),
                    Description = meta.Description or "",
                    GlobalCopies = meta.GlobalCopies,
                    MaxSupply = meta.MaxSupply,
                    Stack = 1,
                    TradableCount = 1,
                    CanTrade = false,
                    IsEquipped = isEq,
                    EmoteSlot = eSlot,
                    Unseen = false,
                    UnseenCount = 0,
                    Finisher = finId,
                    FinisherName = finMeta and finMeta.Name or (finId and prettifyId(finId)) or nil,
                    FinisherIcon = finMeta and finMeta.Icon or nil,
                    FinisherRarity = finMeta and finMeta.Rarity or nil,
                }
                seenKeys[key] = itemEntry
                table.insert(newItems, itemEntry)
            else
                local existing = seenKeys[key]
                if finId then
                    existing.Finisher = finId
                    existing.FinisherName = finMeta and finMeta.Name or prettifyId(finId)
                    existing.FinisherIcon = finMeta and finMeta.Icon or nil
                    existing.FinisherRarity = finMeta and finMeta.Rarity or "Legendary"
                end
                if kind == "Emote" then
                    existing.IsEquipped = (eSlot ~= nil)
                    existing.EmoteSlot = eSlot
                end
            end
        end
    end

    snap.Items = newItems
    snap.Crates = crates
    return snap
end

local function getAllAbilityIds()
    local list = {}
    if MD_AbilityCatalog and type(MD_AbilityCatalog.GetAll) == "function" then
        local ok, all = pcall(MD_AbilityCatalog.GetAll)
        if ok and type(all) == "table" then
            for id, _ in pairs(all) do
                table.insert(list, id)
            end
        end
    end
    if #list == 0 then
        list = {
            "TripleKnife", "ExplosiveKnife", "SmokeKnife", "Reflect", "FlammableKnife", "PortalKnife",
            "BarrageBullet", "RicochetBullet", "RapidReload", "FrostRounds",
            "SpeedBoost", "SuperJump", "Decoy", "XRay", "Checkpoint", "Dash"
        }
    end
    return list
end

local function refreshInventoryUIInPlace()
    if not IsMurderDuels or type(getgc) ~= "function" or type(debug) ~= "table" then return end

    local allAbilities = getAllAbilityIds()
    local allAbilitiesSet = {}
    for _, id in ipairs(allAbilities) do
        allAbilitiesSet[id] = true
    end

    local redrawFn = nil
    local activeTab = "All"

    pcall(function()
        for _, fn in ipairs(getgc(false)) do
            if type(fn) == "function" and (not iscclosure or not iscclosure(fn)) then
                local okInfo, info = pcall(debug.getinfo, fn)
                local src = okInfo and info and tostring(info.source) or ""
                local fnName = okInfo and info and tostring(info.name) or ""

                local ok, ups = pcall(debug.getupvalues, fn)
                if ok and type(ups) == "table" then
                    for _, val in pairs(ups) do
                        if type(val) == "table" then
                            if type(rawget(val, "Items")) == "table" and rawget(val, "Crates") ~= nil then
                                buildUnlockedInventorySnapshot(val)
                            end
                            if type(rawget(val, "Unlocked")) == "table" then
                                rawset(val, "Unlocked", allAbilities)
                            end
                            if rawget(val, "TripleKnife") == true or rawget(val, "BarrageBullet") == true then
                                for k, _ in pairs(allAbilitiesSet) do
                                    rawset(val, k, true)
                                end
                            end
                        end
                    end

                    -- Find InventoryWindowControllerScript's u307(u22) redraw function
                    if src:find("InventoryWindowControllerScript") and (fnName == "optimisticSetEquipped" or fnName == "patchEquippedInCache") then
                        for _, upVal in pairs(ups) do
                            if type(upVal) == "function" then
                                local okI, inf2 = pcall(debug.getinfo, upVal)
                                if okI and inf2 and inf2.numparams == 1 and fnName == "optimisticSetEquipped" then
                                    redrawFn = upVal
                                end
                            elseif type(upVal) == "string" and (upVal == "All" or upVal == "Knives" or upVal == "Revolvers" or upVal == "Finishers" or upVal == "Emotes" or upVal == "Crates") then
                                activeTab = upVal
                            end
                        end
                    end
                end
            end
        end
    end)

    if redrawFn then
        pcall(redrawFn, activeTab)
    else
        pcall(function()
            local pGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local hud = pGui and pGui:FindFirstChild("HUD")
            local invWin = hud and hud:FindFirstChild("InventoryWindow")
            if invWin and invWin.Visible then
                invWin.Visible = false
                task.defer(function()
                    invWin.Visible = true
                end)
            end
        end)
    end
end

local function setupEmoteClientHooks()
    if not IsMurderDuels or not MD_EmoteClient then return end

    -- Extract setLoadout and playOn from EmoteClient closures via GC / upvalues
    local setLoadoutFn = nil
    local playOnFn = nil

    pcall(function()
        if type(debug) == "table" and type(debug.getupvalues) == "function" then
            for _, up in pairs(debug.getupvalues(MD_EmoteClient.Refresh)) do
                if type(up) == "function" then
                    setLoadoutFn = up
                    for _, innerUp in pairs(debug.getupvalues(up)) do
                        if type(innerUp) == "table" and not UnlockAllState.LoadedFromDisk then
                            for slot, entry in pairs(innerUp) do
                                local slotNum = tonumber(slot) or slot
                                if not UnlockAllState.EmoteLoadout[slotNum] then
                                    UnlockAllState.EmoteLoadout[slotNum] = entry
                                end
                            end
                        end
                    end
                end
            end
        end
        if type(getgc) == "function" then
            for _, fn in ipairs(getgc(false)) do
                if type(fn) == "function" and not (iscclosure and iscclosure(fn)) then
                    local okI, info = pcall(debug.getinfo, fn)
                    if okI and info and tostring(info.source):find("EmoteClient") then
                        if info.name == "playOn" then
                            playOnFn = fn
                        elseif info.name == "setLoadout" and not setLoadoutFn then
                            setLoadoutFn = fn
                        end
                    end
                end
            end
        end
    end)

    -- Default slot 1 to Icon emote if loadout is empty, and always sync setLoadoutFn with our saved EmoteLoadout
    if next(UnlockAllState.EmoteLoadout) == nil then
        UnlockAllState.EmoteLoadout[1] = {
            InstanceId = "YDX_UNLOCK_Emote_Icon",
            ItemId = "Icon"
        }
    end
    if setLoadoutFn then
        pcall(setLoadoutFn, UnlockAllState.EmoteLoadout)
    end

    -- Set OwnedEmotes attribute to include all emotes
    pcall(function()
        if MD_EmoteCatalog and type(MD_EmoteCatalog.Order) == "table" then
            LocalPlayer:SetAttribute("OwnedEmotes", table.concat(MD_EmoteCatalog.Order, ","))
        end
    end)

    -- Override EmoteClient.Equip, Unequip, RequestPlay, and Refresh so EmoteWheel & Inventory work 100% locally!
    local origEquip = MD_EmoteClient.Equip
    local origUnequip = MD_EmoteClient.Unequip
    local origRequestPlay = MD_EmoteClient.RequestPlay
    local origRefresh = MD_EmoteClient.Refresh

    MD_EmoteClient.Refresh = function(...)
        if not Config.UnlockAll then
            return origRefresh(...)
        end
        if setLoadoutFn then
            pcall(setLoadoutFn, UnlockAllState.EmoteLoadout)
        end
        return true
    end

    MD_EmoteClient.Equip = function(slotNum, instanceId)
        if not Config.UnlockAll then
            return origEquip(slotNum, instanceId)
        end
        local slot = tonumber(slotNum)
        if not slot then
            return false, "InvalidSlot"
        end

        local uKind, uItemId = parseUnlockedInstanceId(instanceId)
        local itemId = uItemId
        if not itemId then
            -- Find itemId from Inventory cache or EmoteCatalog
            for id, _ in pairs(UnlockAllState.ItemMeta.Emote or {}) do
                if tostring(instanceId):find(id, 1, true) then
                    itemId = id
                    break
                end
            end
            if not itemId then
                itemId = "Icon"
            end
        end

        -- Remove if already equipped in another slot (UNIQUE = true)
        for s, entry in pairs(UnlockAllState.EmoteLoadout) do
            if type(entry) == "table" and (entry.InstanceId == instanceId or entry.ItemId == itemId) then
                UnlockAllState.EmoteLoadout[s] = nil
            end
        end

        UnlockAllState.EmoteLoadout[slot] = {
            InstanceId = instanceId,
            ItemId = itemId
        }

        if setLoadoutFn then
            pcall(setLoadoutFn, UnlockAllState.EmoteLoadout)
        end

        savePersistentState()

        -- If real server emote, also tell server in background
        if not uKind then
            task.spawn(function()
                pcall(origEquip, slot, instanceId)
            end)
        end

        task.defer(refreshInventoryUIInPlace)
        return true, nil
    end

    MD_EmoteClient.Unequip = function(slotNum)
        if not Config.UnlockAll then
            return origUnequip(slotNum)
        end
        local slot = tonumber(slotNum)
        if slot then
            UnlockAllState.EmoteLoadout[slot] = nil
            if setLoadoutFn then
                pcall(setLoadoutFn, UnlockAllState.EmoteLoadout)
            end
            savePersistentState()
            task.spawn(function()
                pcall(origUnequip, slot)
            end)
            task.defer(refreshInventoryUIInPlace)
        end
        return true, nil
    end

    MD_EmoteClient.RequestPlay = function(slotNum)
        if not Config.UnlockAll then
            return origRequestPlay(slotNum)
        end
        local slot = tonumber(slotNum)
        local entry = slot and (MD_EmoteClient.SlotEntry(slot) or UnlockAllState.EmoteLoadout[slot])
        if not entry or type(entry.ItemId) ~= "string" then
            return false, "EmptySlot"
        end

        local uKind, _ = parseUnlockedInstanceId(entry.InstanceId)
        if not uKind then
            local ok, err = origRequestPlay(slot)
            if ok then
                return true, nil
            end
        end

        -- Play emote animation, music, prop, and third-person camera directly on LocalPlayer.Character!
        if playOnFn and LocalPlayer.Character then
            pcall(playOnFn, LocalPlayer.Character, entry.ItemId, 1)
            return true, nil
        end

        return origRequestPlay(slot)
    end
end

local function setupSkinPersistenceWatchers()
    if not IsMurderDuels then return end

    local function enforceEquippedSkins()
        if not Config.UnlockAll or UnlockAllState.ApplyingSkin then
            return
        end
        if UnlockAllState.EquippedKnife and UnlockAllState.EquippedKnife ~= "" then
            applySkinToPlayerAndChar("Knife", UnlockAllState.EquippedKnife)
        end
        if UnlockAllState.EquippedRevolver and UnlockAllState.EquippedRevolver ~= "" then
            applySkinToPlayerAndChar("Revolver", UnlockAllState.EquippedRevolver)
        end
    end

    -- Whenever the server resets KnifeSkin/RevolverSkin/DataReady/InMatch/MatchId/RoundId (e.g. on server join, DataReady, or match start!),
    -- immediately re-apply our saved unlocked skin, icon, rarity, and effects!
    for _, attr in ipairs({ "DataReady", "KnifeSkin", "RevolverSkin", "KnifeIcon", "RevolverIcon", "InMatch", "MatchId", "RoundId" }) do
        trackConn(LocalPlayer:GetAttributeChangedSignal(attr):Connect(function()
            if not Config.UnlockAll or UnlockAllState.ApplyingSkin then
                return
            end
            task.defer(enforceEquippedSkins)
        end))
    end

    trackConn(LocalPlayer.CharacterAdded:Connect(function()
        if not Config.UnlockAll then return end
        for _, delaySec in ipairs({ 0.05, 0.2, 0.6, 1.2, 2.5 }) do
            task.delay(delaySec, function()
                if not Config.UnlockAll then return end
                enforceEquippedSkins()
            end)
        end
    end))

    -- Multi-stage startup enforcement loop so server initialization after join can never wipe saved skins
    for _, delaySec in ipairs({ 0.05, 0.25, 0.75, 1.5, 3.0, 5.0 }) do
        task.delay(delaySec, function()
            if Config.UnlockAll then
                enforceEquippedSkins()
                refreshInventoryUIInPlace()
            end
        end)
    end

    enforceEquippedSkins()
end

local function setupMurderDuelsUnlockAll()
    if not IsMurderDuels then
        return
    end

    harvestCatalogMetadata()
    setupEmoteClientHooks()
    setupSkinPersistenceWatchers()

    if not UnlockAllState.Hooked and type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
        UnlockAllState.Hooked = true
        pcall(function()
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
                local method = getnamecallmethod()
                if Config.UnlockAll and (method == "InvokeServer" or method == "FireServer") and typeof(self) == "Instance" then
                    local name = self.Name

                    -- A. Inventory RemoteFunction Hook
                    if name == "Inventory" and method == "InvokeServer" then
                        local action, payload = ...
                        if action == "GetSnapshot" then
                            local ok, res, err = pcall(oldNamecall, self, ...)
                            if ok and type(res) == "table" then
                                if type(payload) ~= "table" or payload.TargetUserId == nil or payload.TargetUserId == LocalPlayer.UserId then
                                    return buildUnlockedInventorySnapshot(res)
                                end
                            end
                            if ok then return res, err end
                        elseif action == "Equip" and type(payload) == "table" then
                            local instId = payload.InstanceId
                            local uKind, uItemId = parseUnlockedInstanceId(instId)
                            if uKind and uItemId then
                                applySkinToPlayerAndChar(uKind, uItemId)
                                savePersistentState()
                                return true
                            else
                                local ok, res, err = pcall(oldNamecall, self, ...)
                                task.spawn(function()
                                    task.wait(0.05)
                                    if payload.Kind == "Knife" then
                                        UnlockAllState.EquippedKnife = LocalPlayer:GetAttribute("KnifeSkin") or "Default"
                                    elseif payload.Kind == "Revolver" then
                                        UnlockAllState.EquippedRevolver = LocalPlayer:GetAttribute("RevolverSkin") or "Default"
                                    end
                                    savePersistentState()
                                end)
                                if ok then return res, err end
                            end
                        elseif action == "Unequip" and type(payload) == "table" then
                            local kind = payload.Kind
                            if kind == "Knife" or kind == "Revolver" then
                                applySkinToPlayerAndChar(kind, "Default")
                                savePersistentState()
                                return true
                            end
                        elseif action == "ApplyFinisher" and type(payload) == "table" then
                            local _, finId = parseUnlockedInstanceId(payload.FinisherInstanceId)
                            if not finId and type(payload.FinisherInstanceId) == "string" then
                                finId = payload.FinisherInstanceId
                            end
                            local wKind, wItemId = parseUnlockedInstanceId(payload.WeaponInstanceId)
                            local targetKind = wKind or payload.WeaponKind
                            local targetItem = wItemId or (targetKind == "Knife" and UnlockAllState.EquippedKnife or UnlockAllState.EquippedRevolver)
                            if finId and targetKind and targetItem then
                                UnlockAllState.WeaponFinishers[targetKind .. ":" .. targetItem] = finId
                                applySkinToPlayerAndChar(targetKind, targetItem)
                                savePersistentState()
                                return true
                            end
                        elseif action == "RemoveFinisher" and type(payload) == "table" then
                            local wKind, wItemId = parseUnlockedInstanceId(payload.WeaponInstanceId)
                            local targetKind = wKind or payload.WeaponKind
                            local targetItem = wItemId or (targetKind == "Knife" and UnlockAllState.EquippedKnife or UnlockAllState.EquippedRevolver)
                            if targetKind and targetItem then
                                UnlockAllState.WeaponFinishers[targetKind .. ":" .. targetItem] = nil
                                applySkinToPlayerAndChar(targetKind, targetItem)
                                savePersistentState()
                                return true
                            end
                        end

                    -- B. Abilities_Request RemoteFunction Hook
                    elseif name == "Abilities_Request" and method == "InvokeServer" then
                        local action = ...
                        if action == "GetSnapshot" then
                            local ok, res = pcall(oldNamecall, self, ...)
                            if ok and type(res) == "table" then
                                res.Unlocked = getAllAbilityIds()
                                return res
                            end
                        end

                    -- C. Emote RemoteFunction Hook
                    elseif name == "Emote" and method == "InvokeServer" then
                        local action, payload = ...
                        if action == "GetState" then
                            local ok, s1, s2 = pcall(oldNamecall, self, ...)
                            if ok and s1 == true and type(s2) == "table" then
                                s2.Enabled = true
                                if type(s2.Loadout) == "table" then
                                    for slot, entry in pairs(UnlockAllState.EmoteLoadout) do
                                        s2.Loadout[slot] = entry
                                    end
                                else
                                    s2.Loadout = UnlockAllState.EmoteLoadout
                                end
                                return true, s2
                            end
                            return true, { Enabled = true, Loadout = UnlockAllState.EmoteLoadout }
                        elseif action == "Equip" and type(payload) == "table" then
                            local uKind, _ = parseUnlockedInstanceId(payload.InstanceId)
                            if uKind then
                                return true, nil
                            end
                        elseif action == "Unequip" then
                            return true, nil
                        end
                    end
                end

                return oldNamecall(self, ...)
            end)
        end)
    end

    refreshInventoryUIInPlace()
    if UnlockAllState.EquippedKnife then
        applySkinToPlayerAndChar("Knife", UnlockAllState.EquippedKnife)
    end
    if UnlockAllState.EquippedRevolver then
        applySkinToPlayerAndChar("Revolver", UnlockAllState.EquippedRevolver)
    end
end

if IsMurderDuels and Config.UnlockAll then
    task.spawn(setupMurderDuelsUnlockAll)
end

-- ============================================================================
-- 6. Compact Draggable HUD (Pure PlayerGui - Never Touches Other GUIs)
-- ============================================================================
local playerGui = LocalPlayer:WaitForChild("PlayerGui", 5)
local ScreenGui = nil

if playerGui then
    local old = playerGui:FindFirstChild("YDX_UniversalFlickGui")
    if old then
        pcall(function() old:Destroy() end)
    end

    ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "YDX_UniversalFlickGui"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.DisplayOrder = 999998
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.Parent = playerGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Name = "MainFrame"
    MainFrame.Size = UDim2.new(0, 244, 0, 238)
    MainFrame.Position = UDim2.new(1, -264, 0, 110)
    MainFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 24)
    MainFrame.BackgroundTransparency = 0.04
    MainFrame.BorderSizePixel = 0
    MainFrame.Active = true
    MainFrame.Parent = ScreenGui
    Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Color3.fromRGB(145, 95, 255)
    MainStroke.Thickness = 1.5
    MainStroke.Transparency = 0.2
    MainStroke.Parent = MainFrame

    -- Title Bar
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 28)
    TitleBar.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = MainFrame
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Size = UDim2.new(1, -16, 1, 0)
    TitleLabel.Position = UDim2.new(0, 10, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.Text = IsMurderDuels and "FLICK 360 + UNLOCK ALL [RShift]" or "FLICK SHOT 360 [RShift]"
    TitleLabel.TextColor3 = Color3.fromRGB(175, 130, 255)
    TitleLabel.TextSize = 11
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = TitleBar

    -- Dragging
    do
        local dragging, dragInput, dragStart, startPos
        TitleBar.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = MainFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        TitleBar.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)
        trackConn(UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                MainFrame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end))
    end

    -- Row 1: Enable Toggle + Keybind Picker
    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0.55, -12, 0, 26)
    ToggleBtn.Position = UDim2.new(0, 10, 0, 34)
    ToggleBtn.Font = Enum.Font.GothamBold
    ToggleBtn.TextSize = 11
    ToggleBtn.Parent = MainFrame
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 6)

    local BindBtn = Instance.new("TextButton")
    BindBtn.Size = UDim2.new(0.45, -12, 0, 26)
    BindBtn.Position = UDim2.new(0.55, 2, 0, 34)
    BindBtn.Font = Enum.Font.GothamBold
    BindBtn.TextSize = 11
    BindBtn.Parent = MainFrame
    Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 6)

    -- Row 2: Target Part (Head / Torso) + Priority (Crosshair / Distance)
    local PartBtn = Instance.new("TextButton")
    PartBtn.Size = UDim2.new(0.5, -12, 0, 24)
    PartBtn.Position = UDim2.new(0, 10, 0, 66)
    PartBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
    PartBtn.Font = Enum.Font.GothamSemibold
    PartBtn.TextColor3 = Color3.fromRGB(230, 235, 250)
    PartBtn.TextSize = 11
    PartBtn.Parent = MainFrame
    Instance.new("UICorner", PartBtn).CornerRadius = UDim.new(0, 6)

    local PriorityBtn = Instance.new("TextButton")
    PriorityBtn.Size = UDim2.new(0.5, -12, 0, 24)
    PriorityBtn.Position = UDim2.new(0.5, 2, 0, 66)
    PriorityBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 46)
    PriorityBtn.Font = Enum.Font.GothamSemibold
    PriorityBtn.TextColor3 = Color3.fromRGB(230, 235, 250)
    PriorityBtn.TextSize = 11
    PriorityBtn.Parent = MainFrame
    Instance.new("UICorner", PriorityBtn).CornerRadius = UDim.new(0, 6)

    -- Row 3: Team Check + Wall Check
    local TeamBtn = Instance.new("TextButton")
    TeamBtn.Size = UDim2.new(0.5, -12, 0, 24)
    TeamBtn.Position = UDim2.new(0, 10, 0, 96)
    TeamBtn.Font = Enum.Font.GothamSemibold
    TeamBtn.TextSize = 11
    TeamBtn.Parent = MainFrame
    Instance.new("UICorner", TeamBtn).CornerRadius = UDim.new(0, 6)

    local WallBtn = Instance.new("TextButton")
    WallBtn.Size = UDim2.new(0.5, -12, 0, 24)
    WallBtn.Position = UDim2.new(0.5, 2, 0, 96)
    WallBtn.Font = Enum.Font.GothamSemibold
    WallBtn.TextSize = 11
    WallBtn.Parent = MainFrame
    Instance.new("UICorner", WallBtn).CornerRadius = UDim.new(0, 6)

    -- Row 4: Humanized Flick Speed (- / ms / +)
    local MinusBtn = Instance.new("TextButton")
    MinusBtn.Size = UDim2.new(0, 32, 0, 22)
    MinusBtn.Position = UDim2.new(0, 10, 0, 126)
    MinusBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 52)
    MinusBtn.Font = Enum.Font.GothamBold
    MinusBtn.Text = "-"
    MinusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MinusBtn.TextSize = 15
    MinusBtn.Parent = MainFrame
    Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

    local SpeedLabel = Instance.new("TextLabel")
    SpeedLabel.Size = UDim2.new(1, -92, 0, 22)
    SpeedLabel.Position = UDim2.new(0, 46, 0, 126)
    SpeedLabel.BackgroundColor3 = Color3.fromRGB(22, 25, 36)
    SpeedLabel.Font = Enum.Font.GothamBold
    SpeedLabel.TextColor3 = Color3.fromRGB(195, 170, 255)
    SpeedLabel.TextSize = 10
    SpeedLabel.Parent = MainFrame
    Instance.new("UICorner", SpeedLabel).CornerRadius = UDim.new(0, 6)

    local PlusBtn = Instance.new("TextButton")
    PlusBtn.Size = UDim2.new(0, 32, 0, 22)
    PlusBtn.Position = UDim2.new(1, -42, 0, 126)
    PlusBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 52)
    PlusBtn.Font = Enum.Font.GothamBold
    PlusBtn.Text = "+"
    PlusBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    PlusBtn.TextSize = 15
    PlusBtn.Parent = MainFrame
    Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

    -- Row 5: Unlock All Toggle / Refresh Button
    local UnlockBtn = Instance.new("TextButton")
    UnlockBtn.Size = UDim2.new(1, -20, 0, 24)
    UnlockBtn.Position = UDim2.new(0, 10, 0, 154)
    UnlockBtn.Font = Enum.Font.GothamBold
    UnlockBtn.TextSize = 11
    UnlockBtn.Parent = MainFrame
    Instance.new("UICorner", UnlockBtn).CornerRadius = UDim.new(0, 6)

    -- Row 6: Live Target Preview Label
    local TargetStatus = Instance.new("TextLabel")
    TargetStatus.Size = UDim2.new(1, -20, 0, 20)
    TargetStatus.Position = UDim2.new(0, 10, 0, 184)
    TargetStatus.BackgroundColor3 = Color3.fromRGB(20, 23, 34)
    TargetStatus.Font = Enum.Font.GothamBold
    TargetStatus.TextColor3 = Color3.fromRGB(150, 225, 175)
    TargetStatus.TextSize = 10
    TargetStatus.Text = "Target: Searching..."
    TargetStatus.TextTruncate = Enum.TextTruncate.AtEnd
    TargetStatus.Parent = MainFrame
    Instance.new("UICorner", TargetStatus).CornerRadius = UDim.new(0, 5)

    local HintLabel = Instance.new("TextLabel")
    HintLabel.Size = UDim2.new(1, -20, 0, 16)
    HintLabel.Position = UDim2.new(0, 10, 0, 210)
    HintLabel.BackgroundTransparency = 1
    HintLabel.Font = Enum.Font.Gotham
    HintLabel.TextColor3 = Color3.fromRGB(140, 150, 170)
    HintLabel.TextSize = 10
    HintLabel.Text = "Human Smooth Flick -> Headshot -> Return!"
    HintLabel.Parent = MainFrame

    local function getBindText()
        if isBindingKey then
            return "Press Key..."
        end
        if Config.FlickKey then
            return "Key: [" .. tostring(Config.FlickKey.Name) .. "]"
        elseif Config.FlickMouseBtn then
            return "Key: [" .. tostring(Config.FlickMouseBtn.Name) .. "]"
        end
        return "Key: [None]"
    end

    local function refreshUI()
        if Config.Enabled then
            ToggleBtn.Text = "FLICK: ON"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(120, 70, 235)
            ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            ToggleBtn.Text = "FLICK: OFF"
            ToggleBtn.BackgroundColor3 = Color3.fromRGB(45, 48, 64)
            ToggleBtn.TextColor3 = Color3.fromRGB(185, 195, 210)
        end

        BindBtn.Text = getBindText()
        if isBindingKey then
            BindBtn.BackgroundColor3 = Color3.fromRGB(230, 150, 20)
            BindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            BindBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 56)
            BindBtn.TextColor3 = Color3.fromRGB(225, 235, 255)
        end

        PartBtn.Text = "Aim: " .. (Config.TargetPart == "Head" and "Head" or "Torso")
        PriorityBtn.Text = "Prio: " .. Config.PriorityMode

        if Config.TeamCheck then
            TeamBtn.Text = "TeamCheck: ON"
            TeamBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 110)
            TeamBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            TeamBtn.Text = "TeamCheck: OFF"
            TeamBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 54)
            TeamBtn.TextColor3 = Color3.fromRGB(175, 185, 205)
        end

        if Config.WallCheck then
            WallBtn.Text = "WallCheck: ON"
            WallBtn.BackgroundColor3 = Color3.fromRGB(0, 145, 110)
            WallBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            WallBtn.Text = "WallCheck: OFF"
            WallBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 54)
            WallBtn.TextColor3 = Color3.fromRGB(175, 185, 205)
        end

        if Config.FlickTimeMs <= 0 then
            SpeedLabel.Text = "Flick Speed: Instant (0ms)"
        else
            SpeedLabel.Text = string.format("Human Flick: %dms", Config.FlickTimeMs)
        end

        if Config.UnlockAll then
            UnlockBtn.Text = "UNLOCK ALL SKINS/EMOTES: ON"
            UnlockBtn.BackgroundColor3 = Color3.fromRGB(210, 135, 20)
            UnlockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        else
            UnlockBtn.Text = "UNLOCK ALL SKINS/EMOTES: OFF"
            UnlockBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 54)
            UnlockBtn.TextColor3 = Color3.fromRGB(175, 185, 205)
        end
    end

    ToggleBtn.MouseButton1Click:Connect(function()
        Config.Enabled = not Config.Enabled
        refreshUI()
        savePersistentState()
    end)

    BindBtn.MouseButton1Click:Connect(function()
        isBindingKey = not isBindingKey
        refreshUI()
    end)

    PartBtn.MouseButton1Click:Connect(function()
        if Config.TargetPart == "Head" then
            Config.TargetPart = "HumanoidRootPart"
        else
            Config.TargetPart = "Head"
        end
        refreshUI()
        savePersistentState()
    end)

    PriorityBtn.MouseButton1Click:Connect(function()
        if Config.PriorityMode == "Crosshair" then
            Config.PriorityMode = "Distance"
        else
            Config.PriorityMode = "Crosshair"
        end
        refreshUI()
        savePersistentState()
    end)

    TeamBtn.MouseButton1Click:Connect(function()
        Config.TeamCheck = not Config.TeamCheck
        refreshUI()
        savePersistentState()
    end)

    WallBtn.MouseButton1Click:Connect(function()
        Config.WallCheck = not Config.WallCheck
        refreshUI()
        savePersistentState()
    end)

    MinusBtn.MouseButton1Click:Connect(function()
        Config.FlickTimeMs = math.clamp(Config.FlickTimeMs - 10, 0, 200)
        Config.ReturnTimeMs = math.clamp(Config.FlickTimeMs + 10, 0, 220)
        refreshUI()
        savePersistentState()
    end)

    PlusBtn.MouseButton1Click:Connect(function()
        Config.FlickTimeMs = math.clamp(Config.FlickTimeMs + 10, 0, 200)
        Config.ReturnTimeMs = math.clamp(Config.FlickTimeMs + 10, 0, 220)
        refreshUI()
        savePersistentState()
    end)

    UnlockBtn.MouseButton1Click:Connect(function()
        Config.UnlockAll = not Config.UnlockAll
        refreshUI()
        savePersistentState()
        if Config.UnlockAll and IsMurderDuels then
            task.spawn(setupMurderDuelsUnlockAll)
        end
    end)

    trackConn(UserInputService.InputBegan:Connect(function(input, gp)
        if isBindingKey then
            if input.UserInputType == Enum.UserInputType.Keyboard then
                if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
                    isBindingKey = false
                    refreshUI()
                    return
                elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                    Config.FlickKey = input.KeyCode
                    Config.FlickMouseBtn = nil
                    isBindingKey = false
                    refreshUI()
                    savePersistentState()
                    return
                end
            elseif input.UserInputType == Enum.UserInputType.MouseButton2
                or input.UserInputType == Enum.UserInputType.MouseButton3 then
                Config.FlickKey = nil
                Config.FlickMouseBtn = input.UserInputType
                isBindingKey = false
                refreshUI()
                savePersistentState()
                return
            end
        end

        if gp then return end

        if input.KeyCode == Enum.KeyCode.RightShift then
            MainFrame.Visible = not MainFrame.Visible
            return
        end

        if Config.Enabled then
            if Config.FlickKey and input.KeyCode == Config.FlickKey then
                executeFlickShot()
            elseif Config.FlickMouseBtn and input.UserInputType == Config.FlickMouseBtn then
                executeFlickShot()
            end
        end
    end))

    -- Update live target preview every 0.15s
    local lastPreviewUpdate = 0
    trackConn(RunService.Heartbeat:Connect(function()
        local now = os.clock()
        if (now - lastPreviewUpdate) < 0.15 then
            return
        end
        lastPreviewUpdate = now

        local targetModel, targetPart, targetName = findBestFlickTarget()
        if targetModel and targetPart then
            local myChar = LocalPlayer.Character
            local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar.PrimaryPart)
            local refPos = (myRoot and myRoot.Position) or getEyeCFrame().Position
            local dist = math.floor((targetPart.Position - refPos).Magnitude)
            TargetStatus.Text = string.format("Target: %s (%d studs)", tostring(targetName or targetModel.Name), dist)
            TargetStatus.TextColor3 = Color3.fromRGB(110, 255, 165)
        else
            TargetStatus.Text = "Target: None visible in range"
            TargetStatus.TextColor3 = Color3.fromRGB(145, 155, 175)
        end
    end))

    refreshUI()
end

_G.YDX_UniversalFlickCleanup = function()
    isFlicking = false
    pcall(function()
        RunService:UnbindFromRenderStep("YDX_FlickShotLock")
    end)
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    if ScreenGui and ScreenGui.Parent then
        pcall(function() ScreenGui:Destroy() end)
    end
end

print("[YDX Flick Shot + Murder Duels Unlock All v2] Loaded! Press [" .. tostring(Config.FlickKey and Config.FlickKey.Name) .. "] to flick-shoot or [RightShift] to toggle HUD.")
