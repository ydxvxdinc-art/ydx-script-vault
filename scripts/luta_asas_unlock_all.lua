-- Luta de Asas: Unlock All Aircraft + Fly Any Plane
-- Unlocks all 44 aircraft in the Hangar UI and lets you spawn & fly ANY locked/special/admin plane
-- with its real 3D model, flight physics, stats, propellers, camo, and weapons.

if _G.YDX_LA_CLEANUP then
    pcall(_G.YDX_LA_CLEANUP)
end

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
local Moduli = ReplicatedStorage:WaitForChild("Moduli", 15)
local Dogadjaji = ReplicatedStorage:WaitForChild("Dogadjaji", 15)

local AvioniPodaci = require(Moduli:WaitForChild("AvioniPodaci"))
local Balans = require(Moduli:WaitForChild("Balans"))
local Oruzje = require(Moduli:WaitForChild("Oruzje"))
local Progres = require(Moduli:WaitForChild("Progres"))
local Kamuflaze = require(Moduli:WaitForChild("Kamuflaze"))
local NivoiAviona = require(Moduli:WaitForChild("NivoiAviona"))
local Statusi = require(Moduli:WaitForChild("Statusi"))

local LetiRemote = Dogadjaji:WaitForChild("Leti")
local AvionSpremanRemote = Dogadjaji:WaitForChild("AvionSpreman")
local PregledRemote = Dogadjaji:WaitForChild("Pregled")
local IspaliRemote = Dogadjaji:WaitForChild("Ispali")
local PogodakRemote = Dogadjaji:WaitForChild("Pogodak")

local Elise = nil
local MeniMod = nil
local HudMod = nil
local PaljbaMod = nil
local KontroleMod = nil
pcall(function()
    local klijent = LocalPlayer:WaitForChild("PlayerScripts", 10):WaitForChild("Klijent", 10)
    Elise = require(klijent:WaitForChild("Elise", 5))
    MeniMod = require(klijent:WaitForChild("Meni", 5))
    HudMod = require(klijent:WaitForChild("HUD", 5))
    PaljbaMod = require(klijent:WaitForChild("Paljba", 5))
    KontroleMod = require(klijent:WaitForChild("Kontrole", 5))
end)

-- ============================================================
-- 1. CATALOG, REAL OWNERSHIP & CAMO STATE
-- ============================================================
local Connections = {}
local Config = {
    UnlockAllEnabled = true,
    UseMorphFallback = true,
    NoOverheat = true,
    InfiniteAmmo = true,
    AimAssistEnabled = false,
    AimSmooth = 10, -- 0 = hard lock, 1..95 = smooth tracking %
    AimKey = Enum.KeyCode.Q,
    AimKeyType = Enum.UserInputType.Keyboard,
}

local AllPlaneIds = {}
for id, data in pairs(AvioniPodaci) do
    if type(data) == "table" then
        table.insert(AllPlaneIds, id)
    end
end
table.sort(AllPlaneIds, function(a, b)
    local da, db = AvioniPodaci[a], AvioniPodaci[b]
    local ra = (da and da.Redosled) or 9999
    local rb = (db and db.Redosled) or 9999
    if ra ~= rb then
        return ra < rb
    end
    return tostring(a) < tostring(b)
end)

local RealOwnedMap = {}
local function RefreshRealOwnedMap()
    table.clear(RealOwnedMap)
    local raw = LocalPlayer:GetAttribute("Avioni")
    if type(raw) == "string" then
        for token in string.gmatch(raw, "[^,]+") do
            if AvioniPodaci[token] then
                RealOwnedMap[token] = true
            end
        end
    end
end
RefreshRealOwnedMap()

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("Avioni"):Connect(RefreshRealOwnedMap))

local function IsServerOwnedPlane(planeId)
    if type(planeId) ~= "string" then return false end
    if RealOwnedMap[planeId] then return true end
    local proba = LocalPlayer:GetAttribute("Proba")
    local probaSek = LocalPlayer:GetAttribute("ProbaSek") or 0
    if type(proba) == "string" and proba == planeId and probaSek > 0 then
        return true
    end
    return false
end

local function PickBestOwnedFallbackPlane(wantedPlaneId)
    local tgtHasBomb, tgtPrimaryType, tgtPrimaryRate = false, nil, 10
    if type(wantedPlaneId) == "string" and Oruzje and type(Oruzje.Naoruzanje) == "function" then
        local okT, tgtSlots = pcall(Oruzje.Naoruzanje, wantedPlaneId)
        if okT and type(tgtSlots) == "table" then
            local p1 = tgtSlots[1] and tgtSlots[1][1]
            if p1 and p1.def then
                tgtPrimaryType = p1.def.vrsta
                tgtPrimaryRate = tonumber(p1.def.kadenca) or 10
            end
            for sIdx = 2, 3 do
                for _, w in ipairs(tgtSlots[sIdx] or {}) do
                    if w.def and w.def.vrsta == "bomba" then
                        tgtHasBomb = true
                        break
                    end
                end
            end
        end
    end

    local equipped = LocalPlayer:GetAttribute("Izabran")
    local bestId = nil
    local bestScore = -math.huge
    for id in pairs(RealOwnedMap) do
        local info = AvioniPodaci[id]
        local score = (info and ((info.Specijal or 0) > 0 and 45 or (info.Nivo or 1))) or 1
        if Oruzje and type(Oruzje.Naoruzanje) == "function" then
            local okS, srvSlots = pcall(Oruzje.Naoruzanje, id)
            if okS and type(srvSlots) == "table" then
                local p1 = srvSlots[1] and srvSlots[1][1]
                if p1 and p1.def then
                    if tgtPrimaryType and p1.def.vrsta == tgtPrimaryType then
                        score = score + 80
                    end
                    local sRate = tonumber(p1.def.kadenca) or 10
                    score = score - math.abs(sRate - tgtPrimaryRate) * 0.6
                end
                local srvHasBomb = false
                for sIdx = 2, 3 do
                    for _, w in ipairs(srvSlots[sIdx] or {}) do
                        if w.def and w.def.vrsta == "bomba" then
                            srvHasBomb = true
                            break
                        end
                    end
                end
                if tgtHasBomb and srvHasBomb then
                    score = score + 120
                elseif tgtHasBomb and not srvHasBomb then
                    score = score - 40
                end
            end
        end
        if equipped == id then
            score = score + 5
        end
        if score > bestScore then
            bestScore = score
            bestId = id
        end
    end
    return bestId or equipped or "Lvl01_Vrabac"
end

local function GetSelectedCamoForPlane(planeId)
    local raw = LocalPlayer:GetAttribute("KamoIzbor")
    if type(raw) == "string" and #raw > 2 then
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if ok and type(decoded) == "table" and type(decoded[planeId]) == "string" then
            return decoded[planeId]
        end
    end
    return nil
end

-- ============================================================
-- 2. CLIENT HANGAR UNLOCK (StudioSve + Attribute Guard)
-- ============================================================
local SyncingStudio = false
local function SyncHangarUnlock()
    if SyncingStudio then return end
    SyncingStudio = true
    pcall(function()
        local desired = Config.UnlockAllEnabled and true or nil
        if LocalPlayer:GetAttribute("StudioSve") ~= desired then
            LocalPlayer:SetAttribute("StudioSve", desired)
        end
    end)
    SyncingStudio = false
end

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("StudioSve"):Connect(function()
    if SyncingStudio or not Config.UnlockAllEnabled then return end
    if LocalPlayer:GetAttribute("StudioSve") ~= true then
        task.defer(SyncHangarUnlock)
    end
end))
SyncHangarUnlock()

-- ============================================================
-- 3. MODEL CACHE (Dogadjaji.Pregled) & LIVE PLANE MORPH
-- ============================================================
local PreviewFetchPending = {}
local function EnsurePlanePreviewModel(planeId, timeoutSec)
    if type(planeId) ~= "string" or not AvioniPodaci[planeId] then return nil end
    local pregledi = PlayerGui and PlayerGui:FindFirstChild("Pregledi")
    local existing = pregledi and pregledi:FindFirstChild(planeId)
    if existing then return existing end

    if not PreviewFetchPending[planeId] then
        PreviewFetchPending[planeId] = true
        pcall(function()
            PregledRemote:FireServer(planeId)
        end)
        task.delay(3, function()
            PreviewFetchPending[planeId] = nil
        end)
    end

    local waitMax = tonumber(timeoutSec) or 0
    if waitMax <= 0 then return nil end
    local deadline = os.clock() + waitMax
    while os.clock() < deadline do
        pregledi = PlayerGui and PlayerGui:FindFirstChild("Pregledi")
        local found = pregledi and pregledi:FindFirstChild(planeId)
        if found then
            PreviewFetchPending[planeId] = nil
            return found
        end
        task.wait(0.05)
    end
    return nil
end

local function HideOriginalVisuals(planeModel, koren)
    for _, desc in ipairs(planeModel:GetDescendants()) do
        if desc:GetAttribute("YDX_MorphVisual") ~= true then
            if desc:IsA("BasePart") then
                if desc ~= koren then
                    pcall(function()
                        desc.Transparency = 1
                        desc.LocalTransparencyModifier = 1
                        desc.CastShadow = false
                    end)
                end
            elseif desc:IsA("Decal") or desc:IsA("Texture") then
                pcall(function()
                    desc.Transparency = 1
                end)
            end
        end
    end
end

local function BuildWeaponGroupFallback(serverPlaneId, targetPlaneId)
    local srvData = AvioniPodaci[serverPlaneId]
    local srvWeapons = (srvData and srvData.Oruzje) or {}
    local srvBySlot = { {}, {}, {} }
    local srvByKind = {}

    local okS, srvSlots = pcall(Oruzje.Naoruzanje, serverPlaneId)
    if okS and type(srvSlots) == "table" then
        for sIdx = 1, 3 do
            for _, wEntry in ipairs(srvSlots[sIdx] or {}) do
                table.insert(srvBySlot[sIdx], wEntry.grupa)
                local kind = wEntry.def and wEntry.def.vrsta
                if kind then
                    srvByKind[kind] = srvByKind[kind] or {}
                    table.insert(srvByKind[kind], wEntry.grupa)
                end
            end
        end
    end

    local map = {}
    local okT, tgtSlots = pcall(Oruzje.Naoruzanje, targetPlaneId)
    if okT and type(tgtSlots) == "table" then
        for sIdx = 1, 3 do
            local slotPool = (#srvBySlot[sIdx] > 0) and srvBySlot[sIdx] or srvBySlot[1]
            for j, wEntry in ipairs(tgtSlots[sIdx] or {}) do
                if srvWeapons[wEntry.grupa] then
                    map[wEntry.grupa] = wEntry.grupa
                else
                    local kind = wEntry.def and wEntry.def.vrsta
                    local kindPool = kind and srvByKind[kind]
                    if kindPool and #kindPool > 0 then
                        map[wEntry.grupa] = kindPool[((j - 1) % #kindPool) + 1]
                    elseif #slotPool > 0 then
                        map[wEntry.grupa] = slotPool[((j - 1) % #slotPool) + 1]
                    end
                end
            end
        end
    end
    return map
end

local function MorphPlaneModel(planeModel, serverPlaneId, targetPlaneId)
    local koren = planeModel.PrimaryPart or planeModel:WaitForChild("Koren", 5)
    if not koren or not AvioniPodaci[targetPlaneId] then return false end

    local template = EnsurePlanePreviewModel(targetPlaneId, 1.5)
    if not template then
        -- Still override model attribute so stats, physics & HUD use unlocked plane even if 3D template timed out
        planeModel:SetAttribute("Model", targetPlaneId)
        return true
    end

    for _, oldChild in ipairs(planeModel:GetChildren()) do
        if oldChild:GetAttribute("YDX_MorphRoot") == true then
            pcall(function() oldChild:Destroy() end)
        end
    end

    HideOriginalVisuals(planeModel, koren)

    local clone = template:Clone()
    clone.Name = "YDX_MorphModel"
    clone:SetAttribute("YDX_MorphRoot", true)

    -- Strip scripts or physics constraints from preview clone
    for _, desc in ipairs(clone:GetDescendants()) do
        desc:SetAttribute("YDX_MorphVisual", true)
        if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript")
            or desc:IsA("LinearVelocity") or desc:IsA("AlignOrientation")
            or desc:IsA("BodyMover") or desc:IsA("VectorForce") or desc:IsA("Humanoid") then
            pcall(function() desc:Destroy() end)
        end
    end

    local camoId = GetSelectedCamoForPlane(targetPlaneId)
    if camoId and Kamuflaze and type(Kamuflaze.Primeni) == "function" then
        pcall(Kamuflaze.Primeni, clone, camoId)
    end

    -- Align clone root accurately to server Koren
    local srcPivot = (clone.PrimaryPart and clone.PrimaryPart.CFrame) or clone:GetPivot()
    local curPivot = clone:GetPivot()
    clone:PivotTo(koren.CFrame * srcPivot:ToObjectSpace(curPivot))

    -- Preserve Motor6D propeller parts (Part1 of ElisaMotor) so propellers keep spinning!
    local motorDriven = {}
    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("Motor6D") and desc.Part1 then
            motorDriven[desc.Part1] = true
        end
    end

    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("BasePart") then
            desc.Anchored = false
            desc.CanCollide = false
            desc.CanQuery = false
            desc.CanTouch = false
            desc.Massless = true
            if desc.Name == "Koren" or desc == clone.PrimaryPart then
                desc.Transparency = 1
            end
            if not motorDriven[desc] then
                local wc = Instance.new("WeldConstraint")
                wc.Part0 = koren
                wc.Part1 = desc
                wc.Parent = desc
            end
        end
    end

    clone.Parent = planeModel
    planeModel:SetAttribute("Model", targetPlaneId)
    if Elise and type(Elise.Osvezi) == "function" then
        pcall(Elise.Osvezi, planeModel)
    end
    return true
end

-- ============================================================
-- 4. SPAWN & REMOTE INTERCEPTORS (Leti + AvionSpreman + Weapon Map)
-- ============================================================
local PendingWantedPlane = nil
local CurrentServerPlane = nil
local CurrentActivePlane = nil
local CurrentPlaneModel = nil
local CurrentWeaponGroupMap = nil
local CurrentSpawnToken = 0
local ReceivedSpawnByToken = {}
local StatusUpdateFn = nil

local function InitExistingFlightState()
    local avioniFolder = workspace:FindFirstChild("Avioni")
    if not avioniFolder then return end
    for _, child in ipairs(avioniFolder:GetChildren()) do
        if child:IsA("Model") and child:GetAttribute("Vlasnik") == LocalPlayer.UserId then
            CurrentPlaneModel = child
            local mName = child:GetAttribute("Model")
            if type(mName) == "string" and AvioniPodaci[mName] then
                CurrentServerPlane = mName
                CurrentActivePlane = mName
            end
            break
        end
    end
end
InitExistingFlightState()

local function RequestSpawnPlane(planeId)
    if type(planeId) ~= "string" or not AvioniPodaci[planeId] then return end
    PendingWantedPlane = planeId
    if Config.UnlockAllEnabled and not IsServerOwnedPlane(planeId) then
        task.spawn(EnsurePlanePreviewModel, planeId, 2.0)
    end
    LetiRemote:FireServer(planeId)
end

-- Hook AvionSpreman.OnClientEvent cleanly via getconnections and restore on cleanup
_G.YDX_LA_SPREMAN_STATE = _G.YDX_LA_SPREMAN_STATE or { disabled = {}, added = {}, wrapped = setmetatable({}, { __mode = "k" }) }
local SpremanState = _G.YDX_LA_SPREMAN_STATE

local function HookAvionSpreman()
    if type(getconnections) ~= "function" then return end
    for _, conn in ipairs(getconnections(AvionSpremanRemote.OnClientEvent)) do
        local fn = conn.Function
        if fn and not SpremanState.wrapped[fn] and conn.Enabled ~= false then
            SpremanState.wrapped[fn] = true
            local disabledOk = pcall(function() conn:Disable() end)
            if disabledOk then
                table.insert(SpremanState.disabled, conn)
            end
            local wrapper = function(planeModel, serverPlaneId, ...)
                ReceivedSpawnByToken[CurrentSpawnToken] = true
                CurrentServerPlane = serverPlaneId
                CurrentPlaneModel = planeModel

                local effectivePlane = serverPlaneId
                if Config.UnlockAllEnabled and Config.UseMorphFallback
                    and PendingWantedPlane and AvioniPodaci[PendingWantedPlane]
                    and PendingWantedPlane ~= serverPlaneId
                    and not IsServerOwnedPlane(PendingWantedPlane) then
                    effectivePlane = PendingWantedPlane
                    CurrentWeaponGroupMap = BuildWeaponGroupFallback(serverPlaneId, effectivePlane)
                    pcall(MorphPlaneModel, planeModel, serverPlaneId, effectivePlane)
                else
                    CurrentWeaponGroupMap = nil
                    PendingWantedPlane = serverPlaneId
                end
                CurrentActivePlane = effectivePlane
                if StatusUpdateFn then task.defer(StatusUpdateFn) end
                return fn(planeModel, effectivePlane, ...)
            end
            SpremanState.wrapped[wrapper] = true
            local okC, newConn = pcall(function()
                return AvionSpremanRemote.OnClientEvent:Connect(wrapper)
            end)
            if okC and newConn then
                table.insert(SpremanState.added, newConn)
            end
        end
    end
end
HookAvionSpreman()

-- Guard Leti fallback & morphed weapon remotes without breaking normal planes
local UnhookNamecall = nil
_G.YDX_LA_ORIG = _G.YDX_LA_ORIG or {}
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
    local oldNamecall = _G.YDX_LA_ORIG.Namecall
    local bypassing = false
    local newHook = function(self, ...)
        if bypassing then
            return oldNamecall(self, ...)
        end
        local method = getnamecallmethod()
        if method == "FireServer" then
            if self == LetiRemote then
                local wanted = ...
                if type(wanted) == "string" and AvioniPodaci[wanted] then
                    PendingWantedPlane = wanted
                    CurrentSpawnToken = CurrentSpawnToken + 1
                    local tok = CurrentSpawnToken
                    ReceivedSpawnByToken[tok] = nil

                    if Config.UnlockAllEnabled and Config.UseMorphFallback and not IsServerOwnedPlane(wanted) then
                        task.spawn(EnsurePlanePreviewModel, wanted, 2.0)
                        local fallback = PickBestOwnedFallbackPlane(wanted)
                        task.delay(0.45, function()
                            if CurrentSpawnToken == tok and not ReceivedSpawnByToken[tok] and Config.UnlockAllEnabled then
                                bypassing = true
                                pcall(function()
                                    LetiRemote:FireServer(fallback)
                                end)
                                bypassing = false
                            end
                        end)
                    end
                end
            elseif CurrentWeaponGroupMap and CurrentActivePlane and CurrentServerPlane and CurrentActivePlane ~= CurrentServerPlane then
                if self == IspaliRemote then
                    local grupa, a2, a3, a4, a5 = ...
                    local mapped = CurrentWeaponGroupMap[grupa]
                    if mapped and mapped ~= grupa then
                        return oldNamecall(self, mapped, a2, a3, a4, a5)
                    end
                elseif self == PogodakRemote then
                    local target, part, hitPos, grupa = ...
                    local mapped = CurrentWeaponGroupMap[grupa]
                    if mapped and mapped ~= grupa then
                        return oldNamecall(self, target, part, hitPos, mapped)
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end
    local prev = hookmetamethod(game, "__namecall", newHook)
    if not oldNamecall then
        oldNamecall = prev
        _G.YDX_LA_ORIG.Namecall = prev
    else
        oldNamecall = _G.YDX_LA_ORIG.Namecall
    end
    UnhookNamecall = function()
        if _G.YDX_LA_ORIG.Namecall then
            pcall(hookmetamethod, game, "__namecall", _G.YDX_LA_ORIG.Namecall)
        end
    end
end

-- ============================================================
-- 4B. SERVER-SAFE NO OVERHEAT & INFINITE AMMO PATCHES
-- ============================================================
local LastDopuniAt = 0

local function RevealSecondaryPods()
    if CurrentPlaneModel and CurrentPlaneModel.Parent then
        local oruzjeFolder = CurrentPlaneModel:FindFirstChild("Oruzje")
        if oruzjeFolder then
            for _, d in ipairs(oruzjeFolder:GetDescendants()) do
                if d:IsA("BasePart") and d.LocalTransparencyModifier > 0 then
                    d.LocalTransparencyModifier = 0
                end
            end
        end
    end
end

local function CoolPrimaryOnly()
    if not PaljbaMod or not Config.NoOverheat then return end
    if (PaljbaMod.toplota or 0) > 0.15 then
        PaljbaMod.toplota = 0.15
    end
    PaljbaMod.zaglavljen = false
end

local function ThrottledRefillAmmo()
    if not PaljbaMod or not Config.InfiniteAmmo then return end
    local now = os.clock()
    if (now - LastDopuniAt) >= 0.45 then
        LastDopuniAt = now
        if type(PaljbaMod.Dopuni) == "function" then
            pcall(PaljbaMod.Dopuni)
        end
        RevealSecondaryPods()
    end
end

local function InstallWeaponPatches()
    if NivoiAviona and _G.YDX_LA_ORIG.NivoiDef then
        NivoiAviona.Def = _G.YDX_LA_ORIG.NivoiDef
    end

    if PaljbaMod then
        if type(PaljbaMod.Azuriraj) == "function" then
            local origAzuriraj = _G.YDX_LA_ORIG.PaljbaAzuriraj or PaljbaMod.Azuriraj
            _G.YDX_LA_ORIG.PaljbaAzuriraj = origAzuriraj
            PaljbaMod.Azuriraj = function(dt, puca, cilj, ...)
                CoolPrimaryOnly()
                local r1, r2 = origAzuriraj(dt, puca, cilj, ...)
                CoolPrimaryOnly()
                return r1, r2
            end
        end
        if type(PaljbaMod.Sekundarno) == "function" then
            local origSek = _G.YDX_LA_ORIG.PaljbaSekundarno or PaljbaMod.Sekundarno
            _G.YDX_LA_ORIG.PaljbaSekundarno = origSek
            PaljbaMod.Sekundarno = function(...)
                local res = origSek(...)
                if res then
                    ThrottledRefillAmmo()
                end
                return res
            end
        end
        if type(PaljbaMod.Info) == "function" then
            local origInfo = _G.YDX_LA_ORIG.PaljbaInfo or PaljbaMod.Info
            _G.YDX_LA_ORIG.PaljbaInfo = origInfo
            PaljbaMod.Info = function(...)
                CoolPrimaryOnly()
                return origInfo(...)
            end
        end
    end
end
InstallWeaponPatches()

-- ============================================================
-- 4B. LEAD-PREDICTION AIM ASSIST (KEYBIND + SMOOTHNESS)
-- ============================================================
local AimCtrl = {
    LockedTarget = nil,
    CurrentLeadPos = nil,
    TargetDist = 0,
    TargetName = "",
}

do
    local function GetKeyDisplayName(keyOrType)
        if typeof(keyOrType) == "EnumItem" then
            if keyOrType.EnumType == Enum.KeyCode then
                return keyOrType.Name
            elseif keyOrType == Enum.UserInputType.MouseButton3 then
                return "MB3"
            elseif keyOrType == Enum.UserInputType.MouseButton4 then
                return "MB4"
            elseif keyOrType == Enum.UserInputType.MouseButton5 then
                return "MB5"
            end
            return keyOrType.Name
        end
        return tostring(keyOrType or "Q")
    end
    AimCtrl.GetKeyName = GetKeyDisplayName

    local function GetMyActivePlaneModel()
        if CurrentPlaneModel and CurrentPlaneModel.Parent then
            return CurrentPlaneModel
        end
        local folder = workspace:FindFirstChild("Avioni")
        if not folder then return nil end
        for _, child in ipairs(folder:GetChildren()) do
            if child:IsA("Model") and child:GetAttribute("Vlasnik") == LocalPlayer.UserId then
                return child
            end
        end
        return nil
    end

    local function GetPrimaryProjSpeed(myModel)
        local planeId = CurrentActivePlane or (myModel and myModel:GetAttribute("Model")) or LocalPlayer:GetAttribute("Izabran")
        if planeId and Oruzje and type(Oruzje.Naoruzanje) == "function" then
            local ok, slots = pcall(Oruzje.Naoruzanje, planeId)
            if ok and type(slots) == "table" and type(slots[1]) == "table" then
                local bestDps, bestDef = -1, nil
                for _, w in ipairs(slots[1]) do
                    if type(w) == "table" and type(w.def) == "table" then
                        local d = w.def
                        local dps = (tonumber(d.dps) or ((tonumber(d.steta) or 0) * (tonumber(d.kadenca) or 1))) * (w.zad and 0.25 or 1)
                        if dps > bestDps then
                            bestDps = dps
                            bestDef = d
                        end
                    end
                end
                if bestDef then
                    if bestDef.vrsta == "zrak" or bestDef.vrsta == "kontinualni" then
                        return 1000000
                    end
                    if tonumber(bestDef.brzina) and tonumber(bestDef.brzina) > 0 then
                        return tonumber(bestDef.brzina)
                    end
                end
            end
        end
        return 1200
    end

    local function IsEnemyPlaneValid(model, myModel, myPos)
        if not model or not model.Parent or model == myModel then return false end
        if not model:IsA("Model") or not model.PrimaryPart then return false end
        if model:GetAttribute("Vlasnik") == LocalPlayer.UserId then return false end
        if model:GetAttribute("Uklanja") == true or model:GetAttribute("PilotMrtav") == true then return false end
        if Statusi and type(Statusi.Duh) == "function" and Statusi.Duh(model) then return false end
        local dist = (model.PrimaryPart.Position - myPos).Magnitude
        if dist > 3500 or dist < 5 then return false end
        return true
    end

    local function PickBestEnemy(myModel, myPos, aimDir)
        if PaljbaMod and type(PaljbaMod.cilj) == "table" and IsEnemyPlaneValid(PaljbaMod.cilj.model, myModel, myPos) then
            return PaljbaMod.cilj.model
        end
        local folder = workspace:FindFirstChild("Avioni")
        if not folder then return nil end
        local bestInCone, bestConeScore = nil, math.huge
        local bestAny, bestAnyScore = nil, math.huge
        for _, child in ipairs(folder:GetChildren()) do
            if IsEnemyPlaneValid(child, myModel, myPos) then
                local delta = child.PrimaryPart.Position - myPos
                local dist = delta.Magnitude
                local ang = math.acos(math.clamp(aimDir:Dot(delta.Unit), -1, 1))
                local score = ang + (dist * 0.00012)
                if ang <= 0.85 and score < bestConeScore then
                    bestInCone = child
                    bestConeScore = score
                end
                if score < bestAnyScore then
                    bestAny = child
                    bestAnyScore = score
                end
            end
        end
        return bestInCone or bestAny
    end

    local function ComputeLeadPosition(myPos, myVel, enemyRoot, projSpeed)
        local enemyPos = enemyRoot.Position
        local enemyVel = enemyRoot.AssemblyLinearVelocity
        if projSpeed >= 500000 then
            return enemyPos
        end
        local relVel = enemyVel - myVel
        local t = (enemyPos - myPos).Magnitude / projSpeed
        for _ = 1, 3 do
            local pred = enemyPos + (relVel * t)
            t = (pred - myPos).Magnitude / projSpeed
        end
        return enemyPos + (relVel * t) + Vector3.new(0, (t * t) * 15, 0)
    end

    function AimCtrl.ResetState()
        AimCtrl.LockedTarget = nil
        AimCtrl.CurrentLeadPos = nil
        AimCtrl.TargetDist = 0
        AimCtrl.TargetName = ""
        if PaljbaMod then
            PaljbaMod.magnet = 0
            PaljbaMod.asistMnozilac = 1
        end
    end

    function AimCtrl.Step(dt, currentDir)
        if not Config.AimAssistEnabled or not KontroleMod or not KontroleMod.aktivno then
            AimCtrl.ResetState()
            return nil
        end

        local myModel = GetMyActivePlaneModel()
        local myRoot = myModel and myModel.PrimaryPart
        if not myRoot then
            AimCtrl.ResetState()
            return nil
        end

        local myPos = myRoot.Position
        local myVel = myRoot.AssemblyLinearVelocity
        local target = AimCtrl.LockedTarget
        if not IsEnemyPlaneValid(target, myModel, myPos) then
            target = PickBestEnemy(myModel, myPos, currentDir)
        end

        if not target or not target.PrimaryPart then
            AimCtrl.ResetState()
            return nil
        end

        AimCtrl.LockedTarget = target
        AimCtrl.TargetName = target:GetAttribute("Pilot") or target:GetAttribute("Naziv") or target.Name
        AimCtrl.TargetDist = math.floor((target.PrimaryPart.Position - myPos).Magnitude + 0.5)

        local projSpeed = GetPrimaryProjSpeed(myModel)
        local leadPos
        if PaljbaMod and type(PaljbaMod.cilj) == "table" and PaljbaMod.cilj.model == target and typeof(PaljbaMod.cilj.tacka) == "Vector3" then
            leadPos = PaljbaMod.cilj.tacka
        else
            leadPos = ComputeLeadPosition(myPos, myVel, target.PrimaryPart, projSpeed)
        end
        AimCtrl.CurrentLeadPos = leadPos

        local toLead = leadPos - myPos
        if toLead.Magnitude < 1e-3 then
            return nil
        end
        local aimDirToLead = toLead.Unit
        local desiredDir = aimDirToLead

        -- Feedforward to pull the aircraft's physical gun nose (LookVector) onto leadPos without lag
        local myLook = myRoot.CFrame.LookVector
        local noseDot = math.clamp(myLook:Dot(aimDirToLead), -1, 1)
        if noseDot > 0.85 and noseDot < 0.9995 then
            local comp = aimDirToLead + (aimDirToLead - myLook) * 0.45
            if comp.Magnitude > 1e-4 then
                desiredDir = comp.Unit
            end
        end

        if PaljbaMod then
            PaljbaMod.magnet = 1
            PaljbaMod.asistMnozilac = 1.65
        end

        local smooth = math.clamp(tonumber(Config.AimSmooth) or 0, 0, 95)
        if smooth <= 1 then
            return desiredDir
        end

        local norm = (100 - smooth) / 100
        local rate = math.max(1.2, (norm ^ 1.6) * 45)
        local alpha = math.clamp(1 - math.exp(-(math.max(dt or 0.016, 0.001)) * rate), 0, 1)
        local blended = currentDir:Lerp(desiredDir, alpha)
        if blended.Magnitude > 1e-4 then
            return blended.Unit
        end
        return desiredDir
    end
end

local function InstallAimHooks()
    if KontroleMod and type(KontroleMod.Azuriraj) == "function" then
        local origAzuriraj = _G.YDX_LA_ORIG.KontroleAzuriraj or KontroleMod.Azuriraj
        _G.YDX_LA_ORIG.KontroleAzuriraj = origAzuriraj
        KontroleMod.Azuriraj = function(dt, camRig, lmCf, ...)
            local res = origAzuriraj(dt, camRig, lmCf, ...)
            if type(res) == "table" and res.cilj then
                local ok, steered = pcall(AimCtrl.Step, dt, res.cilj.Unit)
                if ok and steered then
                    res.cilj = steered
                    KontroleMod.cilj = steered
                end
            elseif not Config.AimAssistEnabled then
                AimCtrl.ResetState()
            end
            return res
        end
    end
end
InstallAimHooks()

-- ============================================================
-- 5. MODERN PLANE UNLOCKER HUB UI ([RightShift] Open/Close)
-- ============================================================
local HudGui = nil
local MenuVisible = false
local WaitingForAimBind = false
local SelectedPlaneId = CurrentActivePlane or PendingWantedPlane or LocalPlayer:GetAttribute("Izabran") or AllPlaneIds[1]
local ActiveFilter = "ALL"

local function InitPlaneUnlockerHud()
    if not PlayerGui then return end
    local old = PlayerGui:FindFirstChild("YDX_LutaAsas_Hub")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "YDX_LutaAsas_Hub"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 998
    sg.Parent = PlayerGui
    HudGui = sg

    -- Top Status Pill
    local pill = Instance.new("TextButton")
    pill.Name = "StatusPill"
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 10)
    pill.Size = UDim2.fromOffset(660, 26)
    pill.BackgroundColor3 = Color3.fromRGB(10, 15, 25)
    pill.BackgroundTransparency = 0.12
    pill.BorderSizePixel = 0
    pill.AutoButtonColor = false
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.TextColor3 = Color3.fromRGB(226, 232, 240)
    pill.Parent = sg
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
    local ps = Instance.new("UIStroke", pill)
    ps.Thickness = 1.1
    ps.Color = Color3.fromRGB(56, 189, 248)

    -- On-screen Lead Lock Reticle
    local reticle = Instance.new("Frame")
    reticle.Name = "AimLeadReticle"
    reticle.AnchorPoint = Vector2.new(0.5, 0.5)
    reticle.Size = UDim2.fromOffset(22, 22)
    reticle.BackgroundTransparency = 1
    reticle.Visible = false
    reticle.Parent = sg
    Instance.new("UICorner", reticle).CornerRadius = UDim.new(1, 0)
    local rStroke = Instance.new("UIStroke", reticle)
    rStroke.Thickness = 1.8
    rStroke.Color = Color3.fromRGB(250, 204, 21)

    local rDot = Instance.new("Frame")
    rDot.AnchorPoint = Vector2.new(0.5, 0.5)
    rDot.Position = UDim2.fromScale(0.5, 0.5)
    rDot.Size = UDim2.fromOffset(5, 5)
    rDot.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
    rDot.BorderSizePixel = 0
    rDot.Parent = reticle
    Instance.new("UICorner", rDot).CornerRadius = UDim.new(1, 0)

    local rTag = Instance.new("TextLabel")
    rTag.AnchorPoint = Vector2.new(0.5, 0)
    rTag.Position = UDim2.new(0.5, 0, 1, 4)
    rTag.Size = UDim2.fromOffset(180, 14)
    rTag.BackgroundTransparency = 1
    rTag.Font = Enum.Font.GothamBold
    rTag.TextSize = 10
    rTag.TextColor3 = Color3.fromRGB(250, 204, 21)
    rTag.TextStrokeTransparency = 0.35
    rTag.Text = ""
    rTag.Parent = reticle

    -- Main Window
    local win = Instance.new("Frame")
    win.Name = "MainWindow"
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.Position = UDim2.new(0.5, 0, 0.5, 0)
    win.Size = UDim2.fromOffset(600, 480)
    win.BackgroundColor3 = Color3.fromRGB(9, 13, 22)
    win.BackgroundTransparency = 0.04
    win.BorderSizePixel = 0
    win.Active = true
    win.ClipsDescendants = true
    win.Visible = MenuVisible
    win.Parent = sg
    Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)
    local ws = Instance.new("UIStroke", win)
    ws.Thickness = 1.4
    ws.Color = Color3.fromRGB(56, 189, 248)

    local modalBtn = Instance.new("TextButton")
    modalBtn.Size = UDim2.fromScale(1, 1)
    modalBtn.BackgroundTransparency = 1
    modalBtn.Text = ""
    modalBtn.AutoButtonColor = false
    modalBtn.Modal = true
    modalBtn.ZIndex = 0
    modalBtn.Parent = win

    -- Draggable Header
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 48)
    header.BackgroundColor3 = Color3.fromRGB(13, 19, 32)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = win

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(16, 7)
    title.Size = UDim2.fromOffset(300, 18)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(248, 250, 252)
    title.Text = "LUTA DE ASAS · PLANE UNLOCKER"
    title.Parent = header

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.fromOffset(16, 26)
    sub.Size = UDim2.fromOffset(360, 14)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.TextColor3 = Color3.fromRGB(148, 163, 184)
    sub.Text = "All 44 aircraft unlocked in Hangar · Server Fallback + 3D/Stats Morph"
    sub.Parent = header

    local closeBtn = Instance.new("TextButton")
    closeBtn.AnchorPoint = Vector2.new(1, 0.5)
    closeBtn.Position = UDim2.new(1, -14, 0.5, 0)
    closeBtn.Size = UDim2.fromOffset(24, 24)
    closeBtn.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
    closeBtn.BorderSizePixel = 0
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 13
    closeBtn.TextColor3 = Color3.fromRGB(226, 232, 240)
    closeBtn.Text = "×"
    closeBtn.Parent = header
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)
    closeBtn.MouseButton1Click:Connect(function()
        MenuVisible = false
        win.Visible = false
    end)

    local dragging, dragMouse, dragPos = false, nil, nil
    header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragMouse = inp.Position
            dragPos = win.Position
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement and dragMouse and dragPos then
            local d = inp.Position - dragMouse
            win.Position = UDim2.new(dragPos.X.Scale, dragPos.X.Offset + d.X, dragPos.Y.Scale, dragPos.Y.Offset + d.Y)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end))

    -- Top Control Bar (Unlock Toggle + Filter Chips)
    local ctrlBar = Instance.new("Frame")
    ctrlBar.Position = UDim2.fromOffset(14, 56)
    ctrlBar.Size = UDim2.new(1, -28, 0, 32)
    ctrlBar.BackgroundTransparency = 1
    ctrlBar.Parent = win

    local btnUnlock = Instance.new("TextButton")
    btnUnlock.Size = UDim2.fromOffset(136, 30)
    btnUnlock.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    btnUnlock.BorderSizePixel = 0
    btnUnlock.Font = Enum.Font.GothamBold
    btnUnlock.TextSize = 10
    btnUnlock.TextColor3 = Color3.fromRGB(9, 13, 22)
    btnUnlock.Parent = ctrlBar
    Instance.new("UICorner", btnUnlock).CornerRadius = UDim.new(0, 7)

    local btnInfWeps = Instance.new("TextButton")
    btnInfWeps.Position = UDim2.fromOffset(142, 0)
    btnInfWeps.Size = UDim2.fromOffset(178, 30)
    btnInfWeps.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    btnInfWeps.BorderSizePixel = 0
    btnInfWeps.Font = Enum.Font.GothamBold
    btnInfWeps.TextSize = 10
    btnInfWeps.TextColor3 = Color3.fromRGB(9, 13, 22)
    btnInfWeps.Parent = ctrlBar
    Instance.new("UICorner", btnInfWeps).CornerRadius = UDim.new(0, 7)

    local filterBtns = {}
    local filters = {
        { id = "ALL", label = "ALL (" .. #AllPlaneIds .. ")", x = 326, w = 78 },
        { id = "LVL", label = "LEVELS", x = 410, w = 78 },
        { id = "SPEC", label = "SPECIAL", x = 494, w = 78 },
    }
    local listFrame -- forward declare
    local planeRows = {}

    local function RebuildListVisibility()
        for _, item in ipairs(planeRows) do
            local show = (ActiveFilter == "ALL")
                or (ActiveFilter == "LVL" and not item.isSpec)
                or (ActiveFilter == "SPEC" and item.isSpec)
            item.row.Visible = show
        end
        for _, f in ipairs(filters) do
            local b = filterBtns[f.id]
            local active = (ActiveFilter == f.id)
            b.BackgroundColor3 = active and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(22, 30, 46)
            b.TextColor3 = active and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(148, 163, 184)
        end
    end

    for _, f in ipairs(filters) do
        local fb = Instance.new("TextButton")
        fb.Position = UDim2.fromOffset(f.x, 0)
        fb.Size = UDim2.fromOffset(f.w, 30)
        fb.BorderSizePixel = 0
        fb.Font = Enum.Font.GothamBold
        fb.TextSize = 10
        fb.Text = f.label
        fb.Parent = ctrlBar
        Instance.new("UICorner", fb).CornerRadius = UDim.new(0, 7)
        filterBtns[f.id] = fb
        fb.MouseButton1Click:Connect(function()
            ActiveFilter = f.id
            RebuildListVisibility()
        end)
    end

    -- Aim Assist Strip (Toggle + Rebindable Hotkey + Smoothness Slider)
    local aimStrip = Instance.new("Frame")
    aimStrip.Position = UDim2.fromOffset(14, 94)
    aimStrip.Size = UDim2.new(1, -28, 0, 46)
    aimStrip.BackgroundColor3 = Color3.fromRGB(13, 19, 32)
    aimStrip.BorderSizePixel = 0
    aimStrip.Parent = win
    Instance.new("UICorner", aimStrip).CornerRadius = UDim.new(0, 8)
    local aimStroke = Instance.new("UIStroke", aimStrip)
    aimStroke.Thickness = 1
    aimStroke.Color = Color3.fromRGB(30, 41, 59)

    local btnAimToggle = Instance.new("TextButton")
    btnAimToggle.Position = UDim2.fromOffset(8, 7)
    btnAimToggle.Size = UDim2.fromOffset(148, 32)
    btnAimToggle.BorderSizePixel = 0
    btnAimToggle.Font = Enum.Font.GothamBold
    btnAimToggle.TextSize = 10
    btnAimToggle.Parent = aimStrip
    Instance.new("UICorner", btnAimToggle).CornerRadius = UDim.new(0, 7)

    local btnAimBind = Instance.new("TextButton")
    btnAimBind.Position = UDim2.fromOffset(162, 7)
    btnAimBind.Size = UDim2.fromOffset(108, 32)
    btnAimBind.BackgroundColor3 = Color3.fromRGB(22, 30, 46)
    btnAimBind.BorderSizePixel = 0
    btnAimBind.Font = Enum.Font.GothamBold
    btnAimBind.TextSize = 10
    btnAimBind.TextColor3 = Color3.fromRGB(226, 232, 240)
    btnAimBind.Parent = aimStrip
    Instance.new("UICorner", btnAimBind).CornerRadius = UDim.new(0, 7)

    local smoothBox = Instance.new("Frame")
    smoothBox.Position = UDim2.fromOffset(280, 5)
    smoothBox.Size = UDim2.new(1, -290, 0, 36)
    smoothBox.BackgroundTransparency = 1
    smoothBox.Parent = aimStrip

    local lblSmooth = Instance.new("TextLabel")
    lblSmooth.Size = UDim2.new(1, 0, 0, 14)
    lblSmooth.BackgroundTransparency = 1
    lblSmooth.Font = Enum.Font.GothamBold
    lblSmooth.TextSize = 10
    lblSmooth.TextXAlignment = Enum.TextXAlignment.Left
    lblSmooth.TextColor3 = Color3.fromRGB(203, 213, 225)
    lblSmooth.Parent = smoothBox

    local sliderTrack = Instance.new("TextButton")
    sliderTrack.Position = UDim2.fromOffset(0, 19)
    sliderTrack.Size = UDim2.new(1, 0, 0, 10)
    sliderTrack.BackgroundColor3 = Color3.fromRGB(22, 30, 46)
    sliderTrack.BorderSizePixel = 0
    sliderTrack.AutoButtonColor = false
    sliderTrack.Text = ""
    sliderTrack.Parent = smoothBox
    Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

    local sliderFill = Instance.new("Frame")
    sliderFill.Size = UDim2.fromScale(0.1, 1)
    sliderFill.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
    sliderFill.BorderSizePixel = 0
    sliderFill.Parent = sliderTrack
    Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

    local sliderKnob = Instance.new("Frame")
    sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    sliderKnob.Position = UDim2.fromScale(0.1, 0.5)
    sliderKnob.Size = UDim2.fromOffset(14, 14)
    sliderKnob.BackgroundColor3 = Color3.fromRGB(248, 250, 252)
    sliderKnob.BorderSizePixel = 0
    sliderKnob.Parent = sliderTrack
    Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)

    -- Plane Scroll List
    listFrame = Instance.new("ScrollingFrame")
    listFrame.Position = UDim2.fromOffset(14, 148)
    listFrame.Size = UDim2.new(1, -28, 1, -212)
    listFrame.BackgroundColor3 = Color3.fromRGB(12, 17, 29)
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 4
    listFrame.ScrollBarImageColor3 = Color3.fromRGB(56, 189, 248)
    listFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
    listFrame.CanvasSize = UDim2.fromOffset(0, 0)
    listFrame.Parent = win
    Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 9)
    local lPad = Instance.new("UIPadding", listFrame)
    lPad.PaddingTop = UDim.new(0, 8)
    lPad.PaddingBottom = UDim.new(0, 8)
    lPad.PaddingLeft = UDim.new(0, 8)
    lPad.PaddingRight = UDim.new(0, 8)
    local lLayout = Instance.new("UIListLayout", listFrame)
    lLayout.Padding = UDim.new(0, 6)
    lLayout.SortOrder = Enum.SortOrder.LayoutOrder

    for idx, planeId in ipairs(AllPlaneIds) do
        local info = AvioniPodaci[planeId]
        local bInfo = Balans[planeId]
        local isSpec = (info and info.Specijal or 0) > 0
        local dispName = Progres and type(Progres.Naziv) == "function" and Progres.Naziv(planeId) or (info and info.Ime or planeId)
        local tierTag = isSpec and ("SPEC " .. tostring(info.Specijal)) or ("LVL " .. tostring(info and info.Nivo or 1))
        local spdKmh = bInfo and bInfo.vMax and math.floor(bInfo.vMax * 3.6 + 0.5) or 0
        local owned = IsServerOwnedPlane(planeId)

        local row = Instance.new("TextButton")
        row.LayoutOrder = idx
        row.Size = UDim2.new(1, -6, 0, 38)
        row.BackgroundColor3 = Color3.fromRGB(18, 25, 40)
        row.BorderSizePixel = 0
        row.AutoButtonColor = false
        row.Text = ""
        row.Parent = listFrame
        Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
        local rs = Instance.new("UIStroke", row)
        rs.Thickness = 1
        rs.Color = Color3.fromRGB(30, 41, 59)

        local rTitle = Instance.new("TextLabel")
        rTitle.Position = UDim2.fromOffset(10, 4)
        rTitle.Size = UDim2.fromOffset(270, 16)
        rTitle.BackgroundTransparency = 1
        rTitle.Font = Enum.Font.GothamBold
        rTitle.TextSize = 12
        rTitle.TextXAlignment = Enum.TextXAlignment.Left
        rTitle.TextColor3 = isSpec and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(241, 245, 249)
        rTitle.Text = string.format("[%s] %s", tierTag, string.upper(tostring(dispName)))
        rTitle.Parent = row

        local rMeta = Instance.new("TextLabel")
        rMeta.Position = UDim2.fromOffset(10, 20)
        rMeta.Size = UDim2.fromOffset(290, 14)
        rMeta.BackgroundTransparency = 1
        rMeta.Font = Enum.Font.Gotham
        rMeta.TextSize = 10
        rMeta.TextXAlignment = Enum.TextXAlignment.Left
        rMeta.TextColor3 = Color3.fromRGB(148, 163, 184)
        rMeta.Text = string.format("%s · %d km/h · %s", planeId, spdKmh, owned and "Owned" or "Unlocked via Morph")
        rMeta.Parent = row

        local flyBtn = Instance.new("TextButton")
        flyBtn.AnchorPoint = Vector2.new(1, 0.5)
        flyBtn.Position = UDim2.new(1, -8, 0.5, 0)
        flyBtn.Size = UDim2.fromOffset(74, 24)
        flyBtn.BackgroundColor3 = Color3.fromRGB(225, 29, 72)
        flyBtn.BorderSizePixel = 0
        flyBtn.Font = Enum.Font.GothamBold
        flyBtn.TextSize = 10
        flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        flyBtn.Text = "FLY"
        flyBtn.Parent = row
        Instance.new("UICorner", flyBtn).CornerRadius = UDim.new(0, 6)

        row.MouseButton1Click:Connect(function()
            SelectedPlaneId = planeId
            task.spawn(EnsurePlanePreviewModel, planeId, 1.5)
            if StatusUpdateFn then StatusUpdateFn() end
        end)

        flyBtn.MouseButton1Click:Connect(function()
            SelectedPlaneId = planeId
            RequestSpawnPlane(planeId)
            if StatusUpdateFn then StatusUpdateFn() end
        end)

        table.insert(planeRows, { id = planeId, isSpec = isSpec, row = row, stroke = rs, meta = rMeta })
    end

    -- Bottom Action Bar
    local bottomBar = Instance.new("Frame")
    bottomBar.Position = UDim2.new(0, 14, 1, -54)
    bottomBar.Size = UDim2.new(1, -28, 0, 42)
    bottomBar.BackgroundColor3 = Color3.fromRGB(13, 19, 32)
    bottomBar.BorderSizePixel = 0
    bottomBar.Parent = win
    Instance.new("UICorner", bottomBar).CornerRadius = UDim.new(0, 8)

    local lblSel = Instance.new("TextLabel")
    lblSel.Position = UDim2.fromOffset(12, 4)
    lblSel.Size = UDim2.new(1, -170, 0, 34)
    lblSel.BackgroundTransparency = 1
    lblSel.Font = Enum.Font.GothamBold
    lblSel.TextSize = 11
    lblSel.TextXAlignment = Enum.TextXAlignment.Left
    lblSel.TextColor3 = Color3.fromRGB(226, 232, 240)
    lblSel.Parent = bottomBar

    local btnLaunch = Instance.new("TextButton")
    btnLaunch.AnchorPoint = Vector2.new(1, 0.5)
    btnLaunch.Position = UDim2.new(1, -8, 0.5, 0)
    btnLaunch.Size = UDim2.fromOffset(145, 28)
    btnLaunch.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    btnLaunch.BorderSizePixel = 0
    btnLaunch.Font = Enum.Font.GothamBlack
    btnLaunch.TextSize = 11
    btnLaunch.TextColor3 = Color3.fromRGB(9, 13, 22)
    btnLaunch.Text = "FLY SELECTED"
    btnLaunch.Parent = bottomBar
    Instance.new("UICorner", btnLaunch).CornerRadius = UDim.new(0, 7)

    btnUnlock.MouseButton1Click:Connect(function()
        Config.UnlockAllEnabled = not Config.UnlockAllEnabled
        SyncHangarUnlock()
        if StatusUpdateFn then StatusUpdateFn() end
    end)

    btnInfWeps.MouseButton1Click:Connect(function()
        local nxt = not (Config.NoOverheat and Config.InfiniteAmmo)
        Config.NoOverheat = nxt
        Config.InfiniteAmmo = nxt
        if nxt then
            CoolPrimaryOnly()
            ThrottledRefillAmmo()
        end
        if StatusUpdateFn then StatusUpdateFn() end
    end)

    btnAimToggle.MouseButton1Click:Connect(function()
        Config.AimAssistEnabled = not Config.AimAssistEnabled
        if not Config.AimAssistEnabled then
            AimCtrl.ResetState()
        end
        if StatusUpdateFn then StatusUpdateFn() end
    end)

    btnAimBind.MouseButton1Click:Connect(function()
        WaitingForAimBind = not WaitingForAimBind
        if StatusUpdateFn then StatusUpdateFn() end
    end)

    local slidingSmooth = false
    local function ApplySliderFromX(mouseX)
        local absPos = sliderTrack.AbsolutePosition.X
        local absWidth = math.max(sliderTrack.AbsoluteSize.X, 1)
        local pct = math.clamp((mouseX - absPos) / absWidth, 0, 1)
        Config.AimSmooth = math.floor(pct * 95 + 0.5)
        if StatusUpdateFn then StatusUpdateFn() end
    end
    sliderTrack.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            slidingSmooth = true
            ApplySliderFromX(inp.Position.X)
        end
    end)
    table.insert(Connections, UserInputService.InputChanged:Connect(function(inp)
        if slidingSmooth and inp.UserInputType == Enum.UserInputType.MouseMovement then
            ApplySliderFromX(inp.Position.X)
        end
    end))
    table.insert(Connections, UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            slidingSmooth = false
        end
    end))

    btnLaunch.MouseButton1Click:Connect(function()
        if SelectedPlaneId then
            RequestSpawnPlane(SelectedPlaneId)
            if StatusUpdateFn then StatusUpdateFn() end
        end
    end)

    StatusUpdateFn = function()
        btnUnlock.Text = "UNLOCK ALL: " .. (Config.UnlockAllEnabled and "ON" or "OFF")
        btnUnlock.BackgroundColor3 = Config.UnlockAllEnabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(51, 65, 85)
        btnUnlock.TextColor3 = Config.UnlockAllEnabled and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(226, 232, 240)

        local wepCheatOn = Config.NoOverheat and Config.InfiniteAmmo
        btnInfWeps.Text = "NO HEAT + INF AMMO: " .. (wepCheatOn and "ON" or "OFF")
        btnInfWeps.BackgroundColor3 = wepCheatOn and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(51, 65, 85)
        btnInfWeps.TextColor3 = wepCheatOn and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(226, 232, 240)

        btnAimToggle.Text = "AIM ASSIST: " .. (Config.AimAssistEnabled and "ON" or "OFF")
        btnAimToggle.BackgroundColor3 = Config.AimAssistEnabled and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(51, 65, 85)
        btnAimToggle.TextColor3 = Config.AimAssistEnabled and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(226, 232, 240)

        local keyName = AimCtrl.GetKeyName(Config.AimKey)
        btnAimBind.Text = WaitingForAimBind and "PRESS KEY..." or ("BIND: [" .. keyName .. "]")
        btnAimBind.BackgroundColor3 = WaitingForAimBind and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(22, 30, 46)
        btnAimBind.TextColor3 = WaitingForAimBind and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(226, 232, 240)

        local smoothVal = math.clamp(tonumber(Config.AimSmooth) or 0, 0, 95)
        local smoothTag = (smoothVal <= 1 and "HARD LOCK") or (smoothVal <= 25 and "SNAP") or "SMOOTH"
        lblSmooth.Text = string.format("SMOOTH: %d%% (%s)", smoothVal, smoothTag)
        local frac = smoothVal / 95
        sliderFill.Size = UDim2.fromScale(frac, 1)
        sliderKnob.Position = UDim2.fromScale(frac, 0.5)

        local activeDisp = CurrentActivePlane or SelectedPlaneId or "None"
        pill.Text = string.format("LUTA DE ASAS · AIM[%s]:%s(%d%%) · UNLOCK:%s · INF-WEP:%s · [R-SHIFT]",
            keyName,
            Config.AimAssistEnabled and "ON" or "OFF",
            smoothVal,
            Config.UnlockAllEnabled and "ON" or "OFF",
            wepCheatOn and "ON" or "OFF")
        lblSel.Text = string.format("Selected: %s   |   Flying: %s", tostring(SelectedPlaneId or "-"), tostring(CurrentActivePlane or activeDisp))

        for _, item in ipairs(planeRows) do
            local sel = (item.id == SelectedPlaneId)
            item.stroke.Color = sel and Color3.fromRGB(56, 189, 248) or Color3.fromRGB(30, 41, 59)
            item.stroke.Thickness = sel and 1.6 or 1
        end
    end

    table.insert(Connections, RunService.RenderStepped:Connect(function()
        if not Config.AimAssistEnabled or not AimCtrl.CurrentLeadPos or not AimCtrl.LockedTarget then
            reticle.Visible = false
            return
        end
        local cam = workspace.CurrentCamera
        if not cam then
            reticle.Visible = false
            return
        end
        local vp, onScreen = cam:WorldToViewportPoint(AimCtrl.CurrentLeadPos)
        if onScreen and vp.Z > 0 then
            reticle.Position = UDim2.fromOffset(vp.X, vp.Y)
            rTag.Text = string.format("%s · %dm", tostring(AimCtrl.TargetName or "TARGET"), AimCtrl.TargetDist or 0)
            reticle.Visible = true
        else
            reticle.Visible = false
        end
    end))

    pill.MouseButton1Click:Connect(function()
        MenuVisible = not MenuVisible
        win.Visible = MenuVisible
    end)

    RebuildListVisibility()
    StatusUpdateFn()
end

InitPlaneUnlockerHud()

table.insert(Connections, UserInputService.InputBegan:Connect(function(input)
    if UserInputService:GetFocusedTextBox() then return end

    if WaitingForAimBind then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                WaitingForAimBind = false
                if StatusUpdateFn then StatusUpdateFn() end
                return
            elseif input.KeyCode ~= Enum.KeyCode.Unknown and input.KeyCode ~= Enum.KeyCode.RightShift then
                Config.AimKey = input.KeyCode
                Config.AimKeyType = Enum.UserInputType.Keyboard
                WaitingForAimBind = false
                if StatusUpdateFn then StatusUpdateFn() end
                return
            end
        elseif input.UserInputType == Enum.UserInputType.MouseButton3
            or input.UserInputType == Enum.UserInputType.MouseButton4
            or input.UserInputType == Enum.UserInputType.MouseButton5 then
            Config.AimKey = input.UserInputType
            Config.AimKeyType = input.UserInputType
            WaitingForAimBind = false
            if StatusUpdateFn then StatusUpdateFn() end
            return
        end
    end

    if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Enum.KeyCode.RightShift then
        MenuVisible = not MenuVisible
        if HudGui then
            local win = HudGui:FindFirstChild("MainWindow")
            if win then win.Visible = MenuVisible end
        end
        return
    end

    local aimMatched = false
    if Config.AimKeyType == Enum.UserInputType.Keyboard then
        aimMatched = (input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Config.AimKey)
    else
        aimMatched = (input.UserInputType == Config.AimKey)
    end
    if aimMatched then
        Config.AimAssistEnabled = not Config.AimAssistEnabled
        if not Config.AimAssistEnabled then
            AimCtrl.ResetState()
        end
        if StatusUpdateFn then StatusUpdateFn() end
    end
end))

-- Keep AvionSpreman hooks attached
local WatchThread = task.spawn(function()
    while true do
        task.wait(2.0)
        HookAvionSpreman()
        if Config.UnlockAllEnabled then
            SyncHangarUnlock()
        end
    end
end)

_G.YDX_LA_CLEANUP = function()
    pcall(task.cancel, WatchThread)
    if UnhookNamecall then
        UnhookNamecall()
    end
    if _G.YDX_LA_SPREMAN_STATE then
        for _, c in ipairs(_G.YDX_LA_SPREMAN_STATE.added) do
            pcall(function() c:Disconnect() end)
        end
        for _, c in ipairs(_G.YDX_LA_SPREMAN_STATE.disabled) do
            pcall(function() c:Enable() end)
        end
        table.clear(_G.YDX_LA_SPREMAN_STATE.added)
        table.clear(_G.YDX_LA_SPREMAN_STATE.disabled)
        _G.YDX_LA_SPREMAN_STATE.wrapped = setmetatable({}, { __mode = "k" })
    end
    if _G.YDX_LA_ORIG then
        if NivoiAviona and _G.YDX_LA_ORIG.NivoiDef then NivoiAviona.Def = _G.YDX_LA_ORIG.NivoiDef end
        if PaljbaMod then
            if _G.YDX_LA_ORIG.PaljbaAzuriraj then PaljbaMod.Azuriraj = _G.YDX_LA_ORIG.PaljbaAzuriraj end
            if _G.YDX_LA_ORIG.PaljbaSekundarno then PaljbaMod.Sekundarno = _G.YDX_LA_ORIG.PaljbaSekundarno end
            if _G.YDX_LA_ORIG.PaljbaInfo then PaljbaMod.Info = _G.YDX_LA_ORIG.PaljbaInfo end
            PaljbaMod.magnet = 0
            PaljbaMod.asistMnozilac = 1
        end
        if KontroleMod and _G.YDX_LA_ORIG.KontroleAzuriraj then
            KontroleMod.Azuriraj = _G.YDX_LA_ORIG.KontroleAzuriraj
        end
    end
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
    if HudGui then
        pcall(function() HudGui:Destroy() end)
        HudGui = nil
    end
end

print("[LUTA DE ASAS] Unlock All 44 Aircraft + Flight Morph Loaded! Press [RightShift] for Plane Hub.")
