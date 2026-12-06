-- BMX LIFE (PlaceId 74239662143166) - Unlock All BMX / MTB / E-Bikes / Scooters / Skateboards
-- Unlocks all vehicles in Shop/Depot UI + Passes/Wraps + swaps live 3D visual model & real physics/stats.

local env = (type(getgenv) == "function" and getgenv()) or {}
if env.__YDX_BMX_CLEANUP then
    pcall(env.__YDX_BMX_CLEANUP)
end

local cloneRef = (type(cloneref) == "function" and cloneref) or function(inst) return inst end
local wrapClosure = (type(newcclosure) == "function" and newcclosure) or function(fn) return fn end

local Players = cloneRef(game:GetService("Players"))
local ReplicatedStorage = cloneRef(game:GetService("ReplicatedStorage"))
local UserInputService = cloneRef(game:GetService("UserInputService"))
local RunService = cloneRef(game:GetService("RunService"))
local CoreGui = cloneRef(game:GetService("CoreGui"))

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Shared = ReplicatedStorage:WaitForChild("Shared", 15)
if not Shared or not Shared:FindFirstChild("BikeCatalog") then
    warn("[BMX UNLOCK] Shared.BikeCatalog nao encontrado neste PlaceId (" .. tostring(game.PlaceId) .. ").")
    return
end

local BikeCatalog = require(Shared:WaitForChild("BikeCatalog"))
local BikePreviews = ReplicatedStorage:WaitForChild("BikePreviews", 15)
local ShopRemotes = ReplicatedStorage:WaitForChild("ShopRemotes", 15)
local EquipRemote = ShopRemotes and ShopRemotes:WaitForChild("Equip", 10)
local BikeRemotes = ReplicatedStorage:WaitForChild("BikeRemotes", 15)
local RequestBikeRemote = BikeRemotes and BikeRemotes:WaitForChild("RequestBike", 10)

local BikesFolder = workspace:WaitForChild("Bikes", 15)
local BikeStateMod = nil
pcall(function()
    local client = LocalPlayer:WaitForChild("PlayerScripts", 10):WaitForChild("Client", 10)
    local bs = client:FindFirstChild("BikeState")
    if bs then BikeStateMod = require(bs) end
end)

-- ============================================================
-- 1. CATALOG, REAL OWNERSHIP & PASSES
-- ============================================================
local Connections = {}
local Config = {
    UnlockAllEnabled = true,
}

local AllVehicles = {}
local VehicleMap = {}
do
    local ok, listed = pcall(BikeCatalog.list)
    if ok and type(listed) == "table" then
        for _, item in ipairs(listed) do
            local d = BikeCatalog.get(item.Id)
            if type(d) == "table" then
                local cat = "BMX"
                if d.RideType == "scooter" then
                    if type(item.Id) == "string" and string.sub(item.Id, 1, 5) == "Skate" then
                        cat = "SKATE"
                    else
                        cat = "SCOOTER"
                    end
                elseif d.MTBPhysics == true or type(d.EBike) == "table" then
                    cat = "MTB/EBIKE"
                end
                local cfgOk, cfg = pcall(BikeCatalog.config, item.Id)
                local entry = {
                    id = item.Id,
                    name = item.Name or item.Id,
                    modelName = d.Model or item.Id,
                    order = item.Order or 999,
                    cat = cat,
                    role = d.Role or "ALLROUND",
                    multCap = BikeCatalog.multiplierCap(item.Id),
                    topSpeed = (cfgOk and type(cfg) == "table" and tonumber(cfg.MaxPedalSpeed)) or 48,
                    price = d.Price,
                    unlock = d.Unlock,
                    data = d,
                }
                table.insert(AllVehicles, entry)
                VehicleMap[item.Id] = entry
            end
        end
    end
end

local RealOwnedMap = {}
local RealPassesStr = LocalPlayer:GetAttribute("Passes") or ""
local RealEquippedServer = LocalPlayer:GetAttribute("EquippedBike") or BikeCatalog.Default
local ActiveOverrideBike = nil
local SyncingAttrs = false
local StatusUpdateFn = nil

local function ParseCsvSet(str, mapOut)
    table.clear(mapOut)
    if type(str) ~= "string" then return end
    for token in string.gmatch(str, "[^,]+") do
        local clean = string.match(token, "^%s*(.-)%s*$")
        if clean and clean ~= "" then
            mapOut[clean] = true
        end
    end
end

if type(env.__YDX_BMX_REAL_OWNED) == "table" then
    for k, v in pairs(env.__YDX_BMX_REAL_OWNED) do
        RealOwnedMap[k] = v
    end
    RealPassesStr = env.__YDX_BMX_REAL_PASSES or RealPassesStr
    RealEquippedServer = env.__YDX_BMX_REAL_EQUIPPED or RealEquippedServer
else
    ParseCsvSet(LocalPlayer:GetAttribute("OwnedBikes") or "", RealOwnedMap)
    env.__YDX_BMX_REAL_OWNED = table.clone(RealOwnedMap)
    env.__YDX_BMX_REAL_PASSES = RealPassesStr
    env.__YDX_BMX_REAL_EQUIPPED = RealEquippedServer
end

local AllBikesCsv = nil
local AllPassesCsv = nil
do
    local bList = {}
    for _, v in ipairs(AllVehicles) do
        table.insert(bList, v.id)
    end
    AllBikesCsv = table.concat(bList, ",")

    local pSet = {}
    if type(BikeCatalog.GamePasses) == "table" then
        for passName in pairs(BikeCatalog.GamePasses) do
            pSet[passName] = true
        end
    end
    for _, v in ipairs(AllVehicles) do
        if v.unlock and v.unlock.kind == "gamepass" and type(v.unlock.pass) == "string" then
            pSet[v.unlock.pass] = true
        end
    end
    local pList = {}
    for pName in pairs(pSet) do
        table.insert(pList, pName)
    end
    table.sort(pList)
    AllPassesCsv = table.concat(pList, ",")
end

local function IsServerOwnedVehicle(bikeId)
    return RealOwnedMap[bikeId] == true
end

local function SyncClientUnlocks()
    if SyncingAttrs then return end
    SyncingAttrs = true
    pcall(function()
        if Config.UnlockAllEnabled then
            if LocalPlayer:GetAttribute("OwnedBikes") ~= AllBikesCsv then
                LocalPlayer:SetAttribute("OwnedBikes", AllBikesCsv)
            end
            if LocalPlayer:GetAttribute("Passes") ~= AllPassesCsv then
                LocalPlayer:SetAttribute("Passes", AllPassesCsv)
            end
            if ActiveOverrideBike and LocalPlayer:GetAttribute("EquippedBike") ~= ActiveOverrideBike then
                LocalPlayer:SetAttribute("EquippedBike", ActiveOverrideBike)
            end
        else
            local ownedList = {}
            for k in pairs(RealOwnedMap) do
                table.insert(ownedList, k)
            end
            table.sort(ownedList)
            LocalPlayer:SetAttribute("OwnedBikes", table.concat(ownedList, ","))
            LocalPlayer:SetAttribute("Passes", RealPassesStr)
            LocalPlayer:SetAttribute("EquippedBike", RealEquippedServer)
        end
    end)
    SyncingAttrs = false
end

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("OwnedBikes"):Connect(function()
    if SyncingAttrs or not Config.UnlockAllEnabled then return end
    local cur = LocalPlayer:GetAttribute("OwnedBikes") or ""
    if cur ~= AllBikesCsv then
        -- Real server purchase update: merge any newly earned bikes
        for token in string.gmatch(cur, "[^,]+") do
            RealOwnedMap[token] = true
            env.__YDX_BMX_REAL_OWNED[token] = true
        end
        task.defer(SyncClientUnlocks)
    end
end))

table.insert(Connections, LocalPlayer:GetAttributeChangedSignal("Passes"):Connect(function()
    if SyncingAttrs or not Config.UnlockAllEnabled then return end
    if LocalPlayer:GetAttribute("Passes") ~= AllPassesCsv then
        task.defer(SyncClientUnlocks)
    end
end))

-- Ensure unreleased/event-gated vehicles show up cleanly in Shop UI
if type(BikeCatalog.released) == "function" then
    env.__YDX_BMX_ORIG_RELEASED = env.__YDX_BMX_ORIG_RELEASED or BikeCatalog.released
    BikeCatalog.released = function(id, nowTs)
        if Config.UnlockAllEnabled and VehicleMap[id] then
            return true
        end
        return env.__YDX_BMX_ORIG_RELEASED(id, nowTs)
    end
end

SyncClientUnlocks()

-- ============================================================
-- 2. PHYSICS APPLY & 3D VISUAL MORPH (BMX / MTB / EBIKE / SCOOTER / SKATE)
-- ============================================================
local CachedApplyBikeFn = nil
local function TriggerBikeControllerApply(bikeModel)
    if not bikeModel or not bikeModel.Parent then return end
    if not CachedApplyBikeFn and type(getconnections) == "function" then
        for _, conn in ipairs(getconnections(LocalPlayer:GetAttributeChangedSignal("RaceStats"))) do
            if conn.Function and debug and type(debug.getupvalues) == "function" then
                local ok, uvs = pcall(debug.getupvalues, conn.Function)
                if ok and type(uvs) == "table" then
                    for _, uv in pairs(uvs) do
                        if type(uv) == "table" and type(uv.applyBike) == "function" then
                            CachedApplyBikeFn = uv.applyBike
                            break
                        end
                    end
                end
            end
            if CachedApplyBikeFn then break end
        end
    end
    if CachedApplyBikeFn then
        pcall(CachedApplyBikeFn, bikeModel)
    else
        -- Fallback: pulse MountSeq so BikeController re-adopts BikeId
        local curSeq = tonumber(bikeModel:GetAttribute("MountSeq")) or 0
        bikeModel:SetAttribute("MountSeq", curSeq + 1)
    end
end

local function RestoreBikeOriginalVisuals(bikeModel)
    if not bikeModel then return end
    for _, old in ipairs(bikeModel:GetChildren()) do
        if old:GetAttribute("YDX_MorphRoot") == true then
            pcall(function() old:Destroy() end)
        end
    end
    for _, d in ipairs(bikeModel:GetDescendants()) do
        if d:GetAttribute("YDX_OrigTrans") ~= nil and d:IsA("BasePart") then
            d.Transparency = d:GetAttribute("YDX_OrigTrans")
            d:SetAttribute("YDX_OrigTrans", nil)
        elseif d:GetAttribute("YDX_OrigDecalTrans") ~= nil and (d:IsA("Decal") or d:IsA("Texture")) then
            d.Transparency = d:GetAttribute("YDX_OrigDecalTrans")
            d:SetAttribute("YDX_OrigDecalTrans", nil)
        elseif d:GetAttribute("YDX_OrigEnabled") ~= nil and (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light")) then
            d.Enabled = d:GetAttribute("YDX_OrigEnabled")
            d:SetAttribute("YDX_OrigEnabled", nil)
        end
    end
end

local function ResolveTargetBone(partName, liveBones, isScootOrSkate)
    if isScootOrSkate then
        if partName:find("FrontWheel") then return liveBones.FrontWheel or liveBones.Frame end
        if partName:find("RearWheel") then return liveBones.RearWheel or liveBones.Frame end
        if partName:find("Fork") or partName:find("Bar") or partName:find("Grip") or partName:find("Clamp") then
            return liveBones.Bars or liveBones.Fork or liveBones.Frame
        end
        return liveBones.Frame or liveBones.Root
    end
    if partName == "Pedal_L" or partName:sub(1, 7) == "Pedal_L" then return liveBones.Pedal_L or liveBones.Cranks end
    if partName == "Pedal_R" or partName:sub(1, 7) == "Pedal_R" then return liveBones.Pedal_R or liveBones.Cranks end
    if partName == "Cranks" or partName == "Sprocket" then return liveBones.Cranks or liveBones.Frame end
    if partName:sub(1, 10) == "FrontWheel" then return liveBones.FrontWheel or liveBones.Fork end
    if partName:sub(1, 9) == "RearWheel" then return liveBones.RearWheel or liveBones.Frame end
    if partName:sub(1, 4) == "Bars" or partName:sub(1, 5) == "Grips" or partName:sub(1, 4) == "Stem" or partName:sub(1, 5) == "Plate" or partName == "Pad_Bar" then
        return liveBones.Bars or liveBones.Fork
    end
    if partName:sub(1, 4) == "Fork" or partName == "Peg_FL" or partName == "Peg_FR" then
        return liveBones.Fork or liveBones.Frame
    end
    if partName == "Seat" or partName:sub(1, 8) == "SeatPost" then
        return liveBones.Seat or liveBones.Frame
    end
    return liveBones.Frame or liveBones.Root
end

local function ApplyLivePaintToClone(cloneRoot, bikeData)
    if type(bikeData) ~= "table" or type(bikeData.Paint) ~= "table" then return end
    for _, desc in ipairs(cloneRoot:GetDescendants()) do
        if desc:IsA("BasePart") and not desc:FindFirstChildOfClass("SurfaceAppearance") then
            local pName = desc.Name
            if bikeData.PartPaint and bikeData.PartPaint[pName] then
                local pp = bikeData.PartPaint[pName]
                if typeof(pp[1]) == "Color3" then desc.Color = pp[1] end
                if typeof(pp[2]) == "EnumItem" then desc.Material = pp[2] end
            elseif pName == "Frame" and bikeData.Paint.Frame then
                desc.Color = bikeData.Paint.Frame[1]
                desc.Material = bikeData.Paint.Frame[2]
            elseif (pName == "FrontWheel_Tire" or pName == "RearWheel_Tire") and bikeData.Paint.Rubber then
                desc.Color = bikeData.Paint.Rubber[1]
                desc.Material = bikeData.Paint.Rubber[2]
            end
        end
    end
end

local function MorphBikeVisuals(bikeModel, targetId)
    if not bikeModel or not bikeModel.Parent then return end
    local entry = VehicleMap[targetId]
    local modelName = (entry and entry.modelName) or targetId
    local template = BikePreviews and BikePreviews:FindFirstChild(modelName)
    if not template then return end

    RestoreBikeOriginalVisuals(bikeModel)

    local liveRoot = bikeModel:FindFirstChild("Root")
    local liveFrame = bikeModel:FindFirstChild("Frame")
    if not liveRoot and not liveFrame then return end

    local liveBones = {
        Root = liveRoot,
        Frame = liveFrame or liveRoot,
        Fork = bikeModel:FindFirstChild("Fork"),
        Bars = bikeModel:FindFirstChild("Bars"),
        Seat = bikeModel:FindFirstChild("Seat"),
        Cranks = bikeModel:FindFirstChild("Cranks"),
        FrontWheel = bikeModel:FindFirstChild("FrontWheel"),
        RearWheel = bikeModel:FindFirstChild("RearWheel"),
        Pedal_L = bikeModel:FindFirstChild("Pedal_L"),
        Pedal_R = bikeModel:FindFirstChild("Pedal_R"),
    }

    -- Hide original meshes & sub-effects while keeping Root intact for physics/collision
    for _, d in ipairs(bikeModel:GetDescendants()) do
        if d:IsA("BasePart") and d ~= liveRoot then
            d:SetAttribute("YDX_OrigTrans", d.Transparency)
            d.Transparency = 1
        elseif d:IsA("Decal") or d:IsA("Texture") then
            d:SetAttribute("YDX_OrigDecalTrans", d.Transparency)
            d.Transparency = 1
        elseif (d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam") or d:IsA("Light")) and d.Parent ~= liveRoot then
            d:SetAttribute("YDX_OrigEnabled", d.Enabled)
            d.Enabled = false
        end
    end

    local morphFolder = Instance.new("Folder")
    morphFolder.Name = "YDX_MorphVisuals"
    morphFolder:SetAttribute("YDX_MorphRoot", true)

    local clone = template:Clone()
    ApplyLivePaintToClone(clone, entry and entry.data)

    -- Determine template base CFrame vs live Frame/Root
    local isScootOrSkate = (entry and (entry.cat == "SCOOTER" or entry.cat == "SKATE")) or false
    local prevRef = clone:FindFirstChild("Frame")
        or (clone:FindFirstChild("Deck") and clone.Deck:FindFirstChild("Frame"))
        or clone:FindFirstChild("Deck")
        or clone.PrimaryPart
    local refCF = (prevRef and prevRef:IsA("BasePart") and prevRef.CFrame)
        or (prevRef and prevRef:IsA("Model") and prevRef:GetPivot())
        or clone:GetPivot()
    local targetBaseCF = (liveBones.Frame and liveBones.Frame.CFrame) or liveRoot.CFrame

    -- Align each part directly relative to its closest bone anchor (preserves steering/wheels!)
    local prevAnchors = {
        Frame = prevRef,
        Fork = clone:FindFirstChild("Fork"),
        Bars = clone:FindFirstChild("Bars"),
        Seat = clone:FindFirstChild("Seat"),
        Cranks = clone:FindFirstChild("Cranks"),
        FrontWheel = clone:FindFirstChild("FrontWheel"),
        RearWheel = clone:FindFirstChild("RearWheel"),
        Pedal_L = clone:FindFirstChild("Pedal_L"),
        Pedal_R = clone:FindFirstChild("Pedal_R"),
    }

    local function getAnchorCF(inst)
        if not inst then return nil end
        if inst:IsA("BasePart") then return inst.CFrame end
        if inst:IsA("Model") then
            if inst.PrimaryPart then return inst.PrimaryPart.CFrame end
            local bp = inst:FindFirstChildWhichIsA("BasePart")
            if bp then return bp.CFrame end
            return inst:GetPivot()
        end
        return nil
    end

    -- First move entire clone cleanly into live frame coordinate frame
    clone:PivotTo(targetBaseCF * refCF:ToObjectSpace(clone:GetPivot()))

    local toWeld = {}
    for _, desc in ipairs(clone:GetDescendants()) do
        if desc:IsA("Script") or desc:IsA("LocalScript") or desc:IsA("ModuleScript") then
            desc:Destroy()
        elseif desc:IsA("JointInstance") or desc:IsA("Motor6D") or desc:IsA("Weld") or desc:IsA("WeldConstraint") then
            desc:Destroy()
        elseif desc:IsA("BasePart") then
            desc.Anchored = false
            desc.CanCollide = false
            desc.CanQuery = false
            desc.CanTouch = false
            desc.Massless = true

            local lookupName = desc.Name
            if desc.Parent and desc.Parent ~= clone and desc.Parent:IsA("Model") then
                lookupName = desc.Parent.Name
            end
            local liveBone = ResolveTargetBone(lookupName, liveBones, isScootOrSkate)
            local matchedPrevAnchor = ResolveTargetBone(lookupName, prevAnchors, isScootOrSkate)
            local pAncCF = getAnchorCF(matchedPrevAnchor)
            if liveBone and pAncCF and not isScootOrSkate then
                desc.CFrame = liveBone.CFrame * pAncCF:ToObjectSpace(desc.CFrame)
            end
            table.insert(toWeld, { part = desc, bone = liveBone or liveBones.Frame })
        end
    end

    clone.Parent = morphFolder
    morphFolder.Parent = bikeModel

    for _, item in ipairs(toWeld) do
        local wc = Instance.new("WeldConstraint")
        wc.Part0 = item.bone
        wc.Part1 = item.part
        wc.Parent = item.part
    end
end

local function ApplyOverrideToLiveBike(bikeModel, targetId)
    if not bikeModel or not bikeModel.Parent then return end
    if bikeModel:GetAttribute("OwnerUserId") ~= LocalPlayer.UserId then return end

    local realId = bikeModel:GetAttribute("YDX_ServerBikeId")
    if not realId then
        realId = bikeModel:GetAttribute("BikeId") or RealEquippedServer
        bikeModel:SetAttribute("YDX_ServerBikeId", realId)
    end

    if targetId and VehicleMap[targetId] and targetId ~= realId and Config.UnlockAllEnabled then
        bikeModel:SetAttribute("BikeId", targetId)
        pcall(MorphBikeVisuals, bikeModel, targetId)
    else
        bikeModel:SetAttribute("BikeId", realId)
        pcall(RestoreBikeOriginalVisuals, bikeModel)
    end
    TriggerBikeControllerApply(bikeModel)
end

local function GetMyLiveBikeModel()
    if not BikesFolder then return nil end
    for _, b in ipairs(BikesFolder:GetChildren()) do
        if b:IsA("Model") and b:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
            return b
        end
    end
    return nil
end

local function WatchBikeModel(bikeModel)
    if not bikeModel or not bikeModel:IsA("Model") then return end
    if bikeModel:GetAttribute("OwnerUserId") ~= LocalPlayer.UserId then return end
    local function onCheck()
        if Config.UnlockAllEnabled and ActiveOverrideBike then
            ApplyOverrideToLiveBike(bikeModel, ActiveOverrideBike)
        end
    end
    table.insert(Connections, bikeModel:GetAttributeChangedSignal("Mounted"):Connect(function()
        if bikeModel:GetAttribute("Mounted") == true then
            task.defer(onCheck)
        end
    end))
    task.defer(onCheck)
end

if BikesFolder then
    for _, ch in ipairs(BikesFolder:GetChildren()) do
        WatchBikeModel(ch)
    end
    table.insert(Connections, BikesFolder.ChildAdded:Connect(WatchBikeModel))
end

local function SelectAndRideVehicle(bikeId)
    if not VehicleMap[bikeId] then return end
    if IsServerOwnedVehicle(bikeId) then
        ActiveOverrideBike = nil
        RealEquippedServer = bikeId
        env.__YDX_BMX_REAL_EQUIPPED = bikeId
        if EquipRemote then
            task.spawn(function()
                pcall(function() EquipRemote:InvokeServer(bikeId) end)
            end)
        end
    else
        ActiveOverrideBike = bikeId
    end
    SyncClientUnlocks()

    local liveBike = GetMyLiveBikeModel()
    if liveBike then
        ApplyOverrideToLiveBike(liveBike, ActiveOverrideBike)
    elseif RequestBikeRemote and Config.UnlockAllEnabled then
        pcall(function() RequestBikeRemote:FireServer() end)
    end
    if StatusUpdateFn then StatusUpdateFn() end
end

-- Hook ShopRemotes.Equip so clicking EQUIP inside the in-game BMX Depot also unlocks & applies!
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" and EquipRemote then
    local bypassing = false
    local newHook = function(self, ...)
        if bypassing then
            return env.__YDX_BMX_ORIG_NAMECALL(self, ...)
        end
        local method = getnamecallmethod()
        if self == EquipRemote and method == "InvokeServer" and Config.UnlockAllEnabled then
            local wantedId = ...
            if type(wantedId) == "string" and VehicleMap[wantedId] then
                if IsServerOwnedVehicle(wantedId) then
                    ActiveOverrideBike = nil
                    RealEquippedServer = wantedId
                    env.__YDX_BMX_REAL_EQUIPPED = wantedId
                    local liveBike = GetMyLiveBikeModel()
                    if liveBike then
                        task.defer(ApplyOverrideToLiveBike, liveBike, nil)
                    end
                    return env.__YDX_BMX_ORIG_NAMECALL(self, wantedId)
                else
                    ActiveOverrideBike = wantedId
                    task.defer(SyncClientUnlocks)
                    local liveBike = GetMyLiveBikeModel()
                    if liveBike then
                        task.defer(ApplyOverrideToLiveBike, liveBike, wantedId)
                    end
                    if StatusUpdateFn then task.defer(StatusUpdateFn) end
                    return true
                end
            end
        end
        return env.__YDX_BMX_ORIG_NAMECALL(self, ...)
    end
    local prev = hookmetamethod(game, "__namecall", wrapClosure(newHook))
    if not env.__YDX_BMX_ORIG_NAMECALL then
        env.__YDX_BMX_ORIG_NAMECALL = prev
    end
end

-- ============================================================
-- 3. VEHICLE UNLOCKER HUB UI ([RightShift] Open/Close)
-- ============================================================
local HudGui = nil
local MenuVisible = true
local ActiveFilter = "ALL"
local SelectedId = ActiveOverrideBike or LocalPlayer:GetAttribute("EquippedBike") or (AllVehicles[1] and AllVehicles[1].id)

local function GetSafeGuiParent()
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    return CoreGui or LocalPlayer:FindFirstChildOfClass("PlayerGui")
end

local function InitHubUI()
    local parent = GetSafeGuiParent()
    if not parent then return end
    local old = parent:FindFirstChild("YDX_BMXLife_Hub")
    if old then old:Destroy() end

    local sg = Instance.new("ScreenGui")
    sg.Name = "YDX_BMXLife_Hub"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 999
    sg.Parent = parent
    HudGui = sg

    local pill = Instance.new("TextButton")
    pill.Name = "StatusPill"
    pill.AnchorPoint = Vector2.new(0.5, 0)
    pill.Position = UDim2.new(0.5, 0, 0, 10)
    pill.Size = UDim2.fromOffset(540, 26)
    pill.BackgroundColor3 = Color3.fromRGB(12, 16, 28)
    pill.BackgroundTransparency = 0.1
    pill.BorderSizePixel = 0
    pill.AutoButtonColor = false
    pill.Font = Enum.Font.GothamBold
    pill.TextSize = 11
    pill.TextColor3 = Color3.fromRGB(226, 232, 240)
    pill.Parent = sg
    Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 8)
    local ps = Instance.new("UIStroke", pill)
    ps.Thickness = 1.1
    ps.Color = Color3.fromRGB(250, 204, 21)

    local win = Instance.new("Frame")
    win.Name = "MainWindow"
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.Position = UDim2.new(0.5, 0, 0.5, 0)
    win.Size = UDim2.fromOffset(620, 450)
    win.BackgroundColor3 = Color3.fromRGB(10, 14, 24)
    win.BackgroundTransparency = 0.04
    win.BorderSizePixel = 0
    win.Active = true
    win.ClipsDescendants = true
    win.Visible = MenuVisible
    win.Parent = sg
    Instance.new("UICorner", win).CornerRadius = UDim.new(0, 12)
    local ws = Instance.new("UIStroke", win)
    ws.Thickness = 1.4
    ws.Color = Color3.fromRGB(250, 204, 21)

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 48)
    header.BackgroundColor3 = Color3.fromRGB(14, 19, 34)
    header.BorderSizePixel = 0
    header.Active = true
    header.Parent = win

    local title = Instance.new("TextLabel")
    title.Position = UDim2.fromOffset(16, 7)
    title.Size = UDim2.fromOffset(420, 18)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 14
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextColor3 = Color3.fromRGB(250, 204, 21)
    title.Text = "BMX LIFE · UNLOCK ALL VEHICLES"
    title.Parent = header

    local sub = Instance.new("TextLabel")
    sub.Position = UDim2.fromOffset(16, 26)
    sub.Size = UDim2.fromOffset(480, 14)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.TextColor3 = Color3.fromRGB(148, 163, 184)
    sub.Text = "BMX · MTB · E-Bikes · Scooters · Skateboards (Shop Unlock + Live Model & Physics)"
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
    closeBtn.Text = "x"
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

    -- Top Control Bar
    local ctrlBar = Instance.new("Frame")
    ctrlBar.Position = UDim2.fromOffset(14, 56)
    ctrlBar.Size = UDim2.new(1, -28, 0, 32)
    ctrlBar.BackgroundTransparency = 1
    ctrlBar.Parent = win

    local btnUnlock = Instance.new("TextButton")
    btnUnlock.Size = UDim2.fromOffset(132, 30)
    btnUnlock.BorderSizePixel = 0
    btnUnlock.Font = Enum.Font.GothamBold
    btnUnlock.TextSize = 10
    btnUnlock.Parent = ctrlBar
    Instance.new("UICorner", btnUnlock).CornerRadius = UDim.new(0, 7)

    local filters = {
        { id = "ALL", label = "ALL (" .. #AllVehicles .. ")", x = 140, w = 82 },
        { id = "BMX", label = "BMX", x = 228, w = 74 },
        { id = "MTB/EBIKE", label = "MTB/E-BIKE", x = 308, w = 96 },
        { id = "SCOOTER", label = "SCOOTERS", x = 410, w = 90 },
        { id = "SKATE", label = "SKATES", x = 506, w = 84 },
    }
    local filterBtns = {}
    local rows = {}

    local function RebuildFilter()
        for _, item in ipairs(rows) do
            item.row.Visible = (ActiveFilter == "ALL") or (item.cat == ActiveFilter)
        end
        for _, f in ipairs(filters) do
            local b = filterBtns[f.id]
            local active = (ActiveFilter == f.id)
            b.BackgroundColor3 = active and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(22, 30, 46)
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
            RebuildFilter()
        end)
    end

    -- List Frame
    local listFrame = Instance.new("ScrollingFrame")
    listFrame.Position = UDim2.fromOffset(14, 96)
    listFrame.Size = UDim2.new(1, -28, 1, -158)
    listFrame.BackgroundColor3 = Color3.fromRGB(14, 19, 34)
    listFrame.BorderSizePixel = 0
    listFrame.ScrollBarThickness = 4
    listFrame.ScrollBarImageColor3 = Color3.fromRGB(250, 204, 21)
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

    for idx, v in ipairs(AllVehicles) do
        local owned = IsServerOwnedVehicle(v.id)
        local row = Instance.new("TextButton")
        row.LayoutOrder = idx
        row.Size = UDim2.new(1, -6, 0, 40)
        row.BackgroundColor3 = Color3.fromRGB(20, 27, 45)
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
        rTitle.Size = UDim2.fromOffset(380, 16)
        rTitle.BackgroundTransparency = 1
        rTitle.Font = Enum.Font.GothamBold
        rTitle.TextSize = 12
        rTitle.TextXAlignment = Enum.TextXAlignment.Left
        rTitle.TextColor3 = (v.cat == "BMX" and Color3.fromRGB(248, 250, 252)) or Color3.fromRGB(250, 204, 21)
        rTitle.Text = string.format("[%s] %s", v.cat, string.upper(tostring(v.name)))
        rTitle.Parent = row

        local rMeta = Instance.new("TextLabel")
        rMeta.Position = UDim2.fromOffset(10, 21)
        rMeta.Size = UDim2.fromOffset(410, 14)
        rMeta.BackgroundTransparency = 1
        rMeta.Font = Enum.Font.Gotham
        rMeta.TextSize = 10
        rMeta.TextXAlignment = Enum.TextXAlignment.Left
        rMeta.TextColor3 = Color3.fromRGB(148, 163, 184)
        rMeta.Text = string.format("%s · %dx Mult · Speed %d · %s", v.id, math.floor(v.multCap or 5), math.floor(v.topSpeed or 48), owned and "Owned" or "Unlocked")
        rMeta.Parent = row

        local rideBtn = Instance.new("TextButton")
        rideBtn.AnchorPoint = Vector2.new(1, 0.5)
        rideBtn.Position = UDim2.new(1, -8, 0.5, 0)
        rideBtn.Size = UDim2.fromOffset(96, 26)
        rideBtn.BackgroundColor3 = Color3.fromRGB(250, 204, 21)
        rideBtn.BorderSizePixel = 0
        rideBtn.Font = Enum.Font.GothamBold
        rideBtn.TextSize = 10
        rideBtn.TextColor3 = Color3.fromRGB(9, 13, 22)
        rideBtn.Text = "EQUIP & RIDE"
        rideBtn.Parent = row
        Instance.new("UICorner", rideBtn).CornerRadius = UDim.new(0, 6)

        row.MouseButton1Click:Connect(function()
            SelectedId = v.id
            if StatusUpdateFn then StatusUpdateFn() end
        end)

        rideBtn.MouseButton1Click:Connect(function()
            SelectedId = v.id
            SelectAndRideVehicle(v.id)
        end)

        table.insert(rows, { id = v.id, cat = v.cat, row = row, stroke = rs, meta = rMeta })
    end

    -- Bottom Action Bar
    local bottomBar = Instance.new("Frame")
    bottomBar.Position = UDim2.new(0, 14, 1, -54)
    bottomBar.Size = UDim2.new(1, -28, 0, 42)
    bottomBar.BackgroundColor3 = Color3.fromRGB(14, 19, 34)
    bottomBar.BorderSizePixel = 0
    bottomBar.Parent = win
    Instance.new("UICorner", bottomBar).CornerRadius = UDim.new(0, 8)

    local lblSel = Instance.new("TextLabel")
    lblSel.Position = UDim2.fromOffset(12, 4)
    lblSel.Size = UDim2.new(1, -280, 0, 34)
    lblSel.BackgroundTransparency = 1
    lblSel.Font = Enum.Font.GothamBold
    lblSel.TextSize = 11
    lblSel.TextXAlignment = Enum.TextXAlignment.Left
    lblSel.TextColor3 = Color3.fromRGB(226, 232, 240)
    lblSel.Parent = bottomBar

    local btnSpawn = Instance.new("TextButton")
    btnSpawn.AnchorPoint = Vector2.new(1, 0.5)
    btnSpawn.Position = UDim2.new(1, -138, 0.5, 0)
    btnSpawn.Size = UDim2.fromOffset(122, 28)
    btnSpawn.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
    btnSpawn.BorderSizePixel = 0
    btnSpawn.Font = Enum.Font.GothamBlack
    btnSpawn.TextSize = 10
    btnSpawn.TextColor3 = Color3.fromRGB(9, 13, 22)
    btnSpawn.Text = "SPAWN BIKE [B]"
    btnSpawn.Parent = bottomBar
    Instance.new("UICorner", btnSpawn).CornerRadius = UDim.new(0, 7)

    local btnEquipSel = Instance.new("TextButton")
    btnEquipSel.AnchorPoint = Vector2.new(1, 0.5)
    btnEquipSel.Position = UDim2.new(1, -8, 0.5, 0)
    btnEquipSel.Size = UDim2.fromOffset(122, 28)
    btnEquipSel.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
    btnEquipSel.BorderSizePixel = 0
    btnEquipSel.Font = Enum.Font.GothamBlack
    btnEquipSel.TextSize = 10
    btnEquipSel.TextColor3 = Color3.fromRGB(9, 13, 22)
    btnEquipSel.Text = "EQUIP SELECTED"
    btnEquipSel.Parent = bottomBar
    Instance.new("UICorner", btnEquipSel).CornerRadius = UDim.new(0, 7)

    btnUnlock.MouseButton1Click:Connect(function()
        Config.UnlockAllEnabled = not Config.UnlockAllEnabled
        if not Config.UnlockAllEnabled then
            ActiveOverrideBike = nil
            local liveBike = GetMyLiveBikeModel()
            if liveBike then ApplyOverrideToLiveBike(liveBike, nil) end
        end
        SyncClientUnlocks()
        if StatusUpdateFn then StatusUpdateFn() end
    end)

    btnSpawn.MouseButton1Click:Connect(function()
        if RequestBikeRemote then
            pcall(function() RequestBikeRemote:FireServer() end)
        elseif BikeStateMod and type(BikeStateMod.toggleBike) == "function" then
            pcall(BikeStateMod.toggleBike)
        end
    end)

    btnEquipSel.MouseButton1Click:Connect(function()
        if SelectedId then
            SelectAndRideVehicle(SelectedId)
        end
    end)

    pill.MouseButton1Click:Connect(function()
        MenuVisible = not MenuVisible
        win.Visible = MenuVisible
    end)

    StatusUpdateFn = function()
        btnUnlock.Text = "UNLOCK ALL: " .. (Config.UnlockAllEnabled and "ON" or "OFF")
        btnUnlock.BackgroundColor3 = Config.UnlockAllEnabled and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(51, 65, 85)
        btnUnlock.TextColor3 = Config.UnlockAllEnabled and Color3.fromRGB(9, 13, 22) or Color3.fromRGB(226, 232, 240)

        local curActive = ActiveOverrideBike or LocalPlayer:GetAttribute("EquippedBike") or BikeCatalog.Default
        pill.Text = string.format("BMX LIFE · UNLOCK:%s · ACTIVE:%s · [R-SHIFT]",
            Config.UnlockAllEnabled and "ON" or "OFF",
            tostring(curActive))
        lblSel.Text = string.format("Selected: %s  |  Active: %s", tostring(SelectedId or "-"), tostring(curActive))

        for _, item in ipairs(rows) do
            local sel = (item.id == SelectedId)
            item.stroke.Color = sel and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(30, 41, 59)
            item.stroke.Thickness = sel and 1.6 or 1
        end
    end

    RebuildFilter()
    StatusUpdateFn()
end

InitHubUI()

table.insert(Connections, UserInputService.InputBegan:Connect(function(inp)
    if UserInputService:GetFocusedTextBox() then return end
    if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == Enum.KeyCode.RightShift then
        MenuVisible = not MenuVisible
        if HudGui then
            local win = HudGui:FindFirstChild("MainWindow")
            if win then win.Visible = MenuVisible end
        end
    end
end))

env.__YDX_BMX_CLEANUP = function()
    Config.UnlockAllEnabled = false
    ActiveOverrideBike = nil
    pcall(SyncClientUnlocks)
    local liveBike = GetMyLiveBikeModel()
    if liveBike then pcall(ApplyOverrideToLiveBike, liveBike, nil) end
    if env.__YDX_BMX_ORIG_RELEASED then
        BikeCatalog.released = env.__YDX_BMX_ORIG_RELEASED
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

print(string.format("[BMX UNLOCK] Loaded %d vehicles (BMX/MTB/E-Bike/Scooter/Skate)! Press [RightShift] or use Shop UI.", #AllVehicles))
