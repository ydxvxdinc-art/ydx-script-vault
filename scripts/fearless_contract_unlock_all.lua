-- ============================================================
-- [AGENTS!] FEARLESS CONTRACT - COMPLETE UNLOCK ALL & CHANGER
-- GameId: 10768266283 | PlaceId: 126053292546368
-- Unlocks & Equips:
--   1. All Weapon Skins (All 21 Weapons + Bundles + Daily + Exclusives/Solarstride)
--   2. All Gun Buddies (All 14 Buddies including Radiant & Riot Buddy, 99 Equip Limit)
--   3. All 10 Agents (Permanent Unlock in Agents Tab, Store & Match Agent Select)
--   4. All Agent Mastery Rewards (Lvl 30, All 6 Stages, Poses, Lore BGs, Lv4 Borders, Trackers)
--   5. All Player Cards & Level 500 Border (All 46+ Cards)
--   6. All Sprays (All 38 Sprays including Admin-Only HSR Sprays + Mid-Round Cast)
--   7. All Titles (All 42+ Titles including VCT Madrid Winner & Champion 2021)
--   8. In-Match First-Person Viewmodel, Animations, SFX, Kill Banners, Finishers & Persistence
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Fecha TODOS os scripts Fearless anteriores antes de iniciar este.
-- Garante que so a instancia mais nova esteja ativa.
local function xForceCleanupPrevious()
    if _G.YDX_FC_UNLOCK_CLEANUP then
        pcall(_G.YDX_FC_UNLOCK_CLEANUP)
    end
    -- Destroi qualquer GUI de ESP remanescente
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            local name = gui.Name or ""
            if name == "YDX_FC_ESP_Gui" or name == "YDX_FC_CombatHud" or name == "FC_GuiV2" then
                pcall(function() gui:Destroy() end)
            end
        end
    end
    -- Desliga render steps conhecidos de execucoes antigas
    for _, bindName in ipairs({
        "YDX_FC_Aimbot",
        "YDX_FC_CombatFovCircle",
        "YDX_FC_ThirdPerson",
    }) do
        pcall(function() RunService:UnbindFromRenderStep(bindName) end)
    end
    -- Restaura hooks de armas que versoes antigas podem ter deixado
    if type(ClientWeaponState) == "table" and _G.YDX_FC_PERF_ORIG then
        local PerfOrig = _G.YDX_FC_PERF_ORIG
        if PerfOrig.wantsShot then ClientWeaponState.wantsShot = PerfOrig.wantsShot end
        if PerfOrig.canFire then ClientWeaponState.canFire = PerfOrig.canFire end
        if PerfOrig.predictShot then ClientWeaponState.predictShot = PerfOrig.predictShot end
    end
end

xForceCleanupPrevious()

-- ============================================================
-- 1. PERSISTENT STATE (SAVED ACROSS SERVERS & MATCHES)
-- ============================================================
local SAVE_FILE = "ydx_fearless_contract_unlock.json"

local PersistentState = {
    EquippedSkins = {},
    EquippedVariantsBySkin = {},
    EquippedVariantsByWeapon = {},
    EquippedBuddies = {},
    SprayWheel = nil,
    EquippedCardId = nil,
    EquippedTitleId = "champion_2021",
    AgentPrefs = {},
    SelectedAgent = nil,
    Combat = {
        SilentAimEnabled = true,
        RageMode = false,
        FovRadius = 140,
        ShowFov = true,
        WallCheck = true,
        NoSpreadRecoil = true,
        AimBone = "Smart",
        EspEnabled = true,
        EspBoxes = true,
        EspHealth = true,
        EspNames = true,
        EspChams = true,
        BhopEnabled = false,
        RapidFire = true,
        SkinKillFx = true,
        SkinFinisher = true,
        Aimbot = true,
        TriggerBot = true,
        AimbotSmoothing = 0.25,
        TriggerRange = 250,
        TargetLead = true
    }
}

local function LoadPersistentState()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            local raw = readfile(SAVE_FILE)
            if type(raw) == "string" and #raw > 2 then
                local decoded = HttpService:JSONDecode(raw)
                if type(decoded) == "table" then
                    if type(decoded.EquippedSkins) == "table" then
                        for k, v in pairs(decoded.EquippedSkins) do
                            PersistentState.EquippedSkins[tostring(k)] = tostring(v)
                        end
                    end
                    if type(decoded.EquippedVariantsBySkin) == "table" then
                        for k, v in pairs(decoded.EquippedVariantsBySkin) do
                            if type(v) == "string" or type(v) == "number" then
                                PersistentState.EquippedVariantsBySkin[tostring(k)] = v
                            end
                        end
                    end
                    if type(decoded.EquippedVariantsByWeapon) == "table" then
                        for k, v in pairs(decoded.EquippedVariantsByWeapon) do
                            if type(v) == "string" or type(v) == "number" then
                                PersistentState.EquippedVariantsByWeapon[tostring(k)] = v
                            end
                        end
                    end
                    if type(decoded.EquippedBuddies) == "table" then
                        for k, v in pairs(decoded.EquippedBuddies) do
                            PersistentState.EquippedBuddies[tostring(k)] = tostring(v)
                        end
                    end
                    if type(decoded.SprayWheel) == "table" and #decoded.SprayWheel >= 4 then
                        PersistentState.SprayWheel = {
                            tostring(decoded.SprayWheel[1]),
                            tostring(decoded.SprayWheel[2]),
                            tostring(decoded.SprayWheel[3]),
                            tostring(decoded.SprayWheel[4])
                        }
                    end
                    if type(decoded.EquippedCardId) == "string" and decoded.EquippedCardId ~= "" then
                        PersistentState.EquippedCardId = decoded.EquippedCardId
                    end
                    if type(decoded.EquippedTitleId) == "string" then
                        PersistentState.EquippedTitleId = decoded.EquippedTitleId
                    end
                    if type(decoded.AgentPrefs) == "table" then
                        PersistentState.AgentPrefs = decoded.AgentPrefs
                    end
                    if type(decoded.SelectedAgent) == "string" and decoded.SelectedAgent ~= "" then
                        PersistentState.SelectedAgent = decoded.SelectedAgent
                    end
                    if type(decoded.Combat) == "table" then
                        if type(decoded.Combat.SilentAimEnabled) == "boolean" then
                            PersistentState.Combat.SilentAimEnabled = decoded.Combat.SilentAimEnabled
                        end
                        if tonumber(decoded.Combat.FovRadius) then
                            PersistentState.Combat.FovRadius = math.clamp(math.floor(tonumber(decoded.Combat.FovRadius)), 40, 450)
                        end
                        if tonumber(decoded.Combat.AimbotSmoothing) then
                            PersistentState.Combat.AimbotSmoothing = math.clamp(tonumber(decoded.Combat.AimbotSmoothing), 0.02, 1)
                        end
                        if tonumber(decoded.Combat.TriggerRange) then
                            PersistentState.Combat.TriggerRange = math.clamp(math.floor(tonumber(decoded.Combat.TriggerRange)), 20, 500)
                        end
                        if type(decoded.Combat.ShowFov) == "boolean" then
                            PersistentState.Combat.ShowFov = decoded.Combat.ShowFov
                        end
                        if type(decoded.Combat.WallCheck) == "boolean" then
                            PersistentState.Combat.WallCheck = decoded.Combat.WallCheck
                        end
                        if decoded.Combat.AimBone == "Smart" or decoded.Combat.AimBone == "Head" or decoded.Combat.AimBone == "Body" then
                            PersistentState.Combat.AimBone = decoded.Combat.AimBone
                        end
                        for _, bk in ipairs({ "RageMode", "NoSpreadRecoil", "EspEnabled", "EspBoxes", "EspHealth", "EspNames", "EspChams", "BhopEnabled", "RapidFire", "SkinKillFx", "SkinFinisher", "Aimbot", "TriggerBot", "TargetLead" }) do
                            if type(decoded.Combat[bk]) == "boolean" then
                                PersistentState.Combat[bk] = decoded.Combat[bk]
                            end
                        end
                    end
                end
            end
        end
    end)
end

local function SavePersistentState()
    pcall(function()
        if type(writefile) == "function" then
            writefile(SAVE_FILE, HttpService:JSONEncode(PersistentState))
        end
    end)
end

LoadPersistentState()

-- Setup queue_on_teleport so match teleports / router teleports auto-reload Unlock All
if not _G.YDX_FC_TELEPORT_QUEUED then
    _G.YDX_FC_TELEPORT_QUEUED = true
    pcall(function()
        local qot = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
        if type(qot) == "function" then
            LocalPlayer.OnTeleport:Connect(function()
                pcall(function()
                    qot([[
                        task.spawn(function()
                            if not game:IsLoaded() then game.Loaded:Wait() end
                            task.wait(1.2)
                            if type(isfile) == "function" and type(readfile) == "function" then
                                if isfile("fearless_contract_unlock_all.lua") then
                                    loadstring(readfile("fearless_contract_unlock_all.lua"))()
                                elseif isfile("flick_shot.lua") then
                                    loadstring(readfile("flick_shot.lua"))()
                                end
                            end
                        end)
                    ]])
                end)
            end)
        end
    end)
end

-- ============================================================
-- 2. SAFE TABLE UNFREEZE & THREAD IDENTITY HELPERS
-- ============================================================
local function Unfreeze(tbl)
    if type(tbl) ~= "table" then return tbl end
    pcall(function()
        if type(setreadonly) == "function" then
            setreadonly(tbl, false)
        elseif type(make_writeable) == "function" then
            make_writeable(tbl)
        end
    end)
    return tbl
end

local getIdFn = (type(getthreadidentity) == "function" and getthreadidentity)
    or (type(getidentity) == "function" and getidentity)
    or (type(syn) == "table" and type(syn.get_thread_identity) == "function" and syn.get_thread_identity)
local setIdFn = (type(setthreadidentity) == "function" and setthreadidentity)
    or (type(setidentity) == "function" and setidentity)
    or (type(syn) == "table" and type(syn.set_thread_identity) == "function" and syn.set_thread_identity)

local function RunAsGame(fn, ...)
    local prev = nil
    if getIdFn and setIdFn then
        local ok, cur = pcall(getIdFn)
        if ok and type(cur) == "number" and cur > 2 then
            prev = cur
            pcall(setIdFn, 2)
        end
    end
    local res = table.pack(pcall(fn, ...))
    if prev and setIdFn then
        pcall(setIdFn, prev)
    end
    if not res[1] then
        return false, res[2]
    end
    return true, table.unpack(res, 2, res.n)
end

_G.YDX_FC_ORIG_FUNCS = _G.YDX_FC_ORIG_FUNCS or setmetatable({}, { __mode = "k" })
local function GetOrigFn(obj, key)
    if type(obj) ~= "table" then return nil end
    local byObj = _G.YDX_FC_ORIG_FUNCS[obj]
    if not byObj then
        byObj = {}
        _G.YDX_FC_ORIG_FUNCS[obj] = byObj
    end
    if byObj[key] == nil and type(obj[key]) == "function" then
        byObj[key] = obj[key]
    end
    return byObj[key]
end

-- ============================================================
-- 3. RESOLVE GAME MODULES (SHARED & CLIENT CONTROLLERS)
-- ============================================================
local Shared = ReplicatedStorage:WaitForChild("Shared", 15)
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 15)
if not Shared or not Remotes then
    warn("[FC Unlock All] Shared or Remotes folder not found!")
    return
end

local Config = Shared:WaitForChild("Config", 10)
local Logic = Shared:WaitForChild("Logic", 10)

local function SafeRequire(inst)
    if not inst then return nil end
    local ok, mod = pcall(require, inst)
    if ok then return mod end
    return nil
end

local Net = SafeRequire(Shared:FindFirstChild("Net"))
local SkinCatalog = SafeRequire(Config and Config:FindFirstChild("SkinCatalog"))
local SkinModels = SafeRequire(Config and Config:FindFirstChild("SkinModels"))
local ShopCatalog = SafeRequire(Config and Config:FindFirstChild("ShopCatalog"))
local AgentRegistry = SafeRequire(Config and Config:FindFirstChild("AgentRegistry"))
local GunBuddies = SafeRequire(Config and Config:FindFirstChild("GunBuddies"))
local PlayerCards = SafeRequire(Config and Config:FindFirstChild("PlayerCards"))
local Sprays = SafeRequire(Config and Config:FindFirstChild("Sprays"))
local Titles = SafeRequire(Config and Config:FindFirstChild("Titles"))
local WeaponConfig = SafeRequire(Config and Config:FindFirstChild("WeaponConfig"))
local AgentMasteryConfig = SafeRequire(Config and Config:FindFirstChild("AgentMasteryConfig"))
local SkinsData = SafeRequire(Config and Config:FindFirstChild("SkinsData"))

local SkinRules = SafeRequire(Logic and Logic:FindFirstChild("SkinRules"))
local BuddyRules = SafeRequire(Logic and Logic:FindFirstChild("BuddyRules"))
local SprayRules = SafeRequire(Logic and Logic:FindFirstChild("SprayRules"))
local ClientWeaponState = SafeRequire(Logic and Logic:FindFirstChild("ClientWeaponState"))
local Hitbox = SafeRequire(Logic and Logic:FindFirstChild("Hitbox"))
local HitboxConfig = SafeRequire(Logic and Logic:FindFirstChild("HitboxConfig"))
local Spread = SafeRequire(Logic and Logic:FindFirstChild("Spread"))
local Recoil = SafeRequire(Logic and Logic:FindFirstChild("Recoil"))
local ShotDirection = SafeRequire(Logic and Logic:FindFirstChild("ShotDirection"))
local CameraRecoil = SafeRequire(Logic and Logic:FindFirstChild("CameraRecoil"))
local AbilityStatus = SafeRequire(Logic and Logic:FindFirstChild("AbilityStatus"))
local WeaponModifiers = SafeRequire(Logic and Logic:FindFirstChild("WeaponModifiers"))

local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 10)
local ClientFolder = PlayerScripts and PlayerScripts:FindFirstChild("Client")
local ControllersFolder = ClientFolder and ClientFolder:FindFirstChild("Controllers")
local HudFolder = ClientFolder and ClientFolder:FindFirstChild("Hud")
local TacticalUIFolder = PlayerScripts and PlayerScripts:FindFirstChild("TacticalUI")

local SkinState = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("SkinState"))
local BuddyView = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("BuddyView"))
local SprayController = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("SprayController"))
local WeaponController = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("Weapon"))
local WeaponViewmodel = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("WeaponViewmodel"))
local CrosshairController = SafeRequire(HudFolder and HudFolder:FindFirstChild("Crosshair"))
local CameraController = nil
if ClientFolder then
    for _, child in ipairs(ClientFolder:GetDescendants()) do
        if child:IsA("ModuleScript") then
            local mod = SafeRequire(child)
            if type(mod) == "table" then
                if not CameraController and type(mod.addRecoil) == "function" and type(mod.aimCFrame) == "function" then
                    CameraController = mod
                end
                if not CrosshairController and child.Name == "Crosshair" and type(mod.setError) == "function" then
                    CrosshairController = mod
                end
            end
        end
    end
end
local OrigShotDirectionCompute = ShotDirection and GetOrigFn(ShotDirection, "compute") or nil
local OrigSpreadTotalError = Spread and GetOrigFn(Spread, "totalError") or nil
local OrigRecoilOffset = Recoil and GetOrigFn(Recoil, "offset") or nil
local Bridge = SafeRequire(TacticalUIFolder and TacticalUIFolder:FindFirstChild("bridge"))
local CardsModule = SafeRequire(TacticalUIFolder and TacticalUIFolder:FindFirstChild("cards"))
local TitlesUIModule = SafeRequire(TacticalUIFolder and TacticalUIFolder:FindFirstChild("titles"))

-- ============================================================
-- 4. COLLECT ALL CATALOG IDs & INITIALIZE DEFAULTS
-- ============================================================
local AllSkinIds = {}
local AllSkinById = {}
local StandardSkinByWeapon = {}
local PremiumSkinByWeapon = {}
local AllVariantIdsBySkin = {}
local AllVariantsOwnedList = {}
local AllVariantsOwnedMap = {}
local VariantParentById = {}

local function RecordVariantEntry(skinId, weaponId, vEntry, fallbackIdx)
    local vId = nil
    if type(vEntry) == "table" then
        vId = vEntry.id or vEntry.variantId or vEntry.chromaId or vEntry.colorId or vEntry.key or vEntry.name or fallbackIdx
    elseif type(vEntry) == "string" or type(vEntry) == "number" then
        vId = vEntry
    end
    if vId == nil then return end
    local vList = AllVariantIdsBySkin[skinId]
    if not vList then
        vList = {}
        AllVariantIdsBySkin[skinId] = vList
    end
    if not table.find(vList, vId) then
        table.insert(vList, vId)
    end
    if not AllVariantsOwnedMap[vId] then
        AllVariantsOwnedMap[vId] = true
        table.insert(AllVariantsOwnedList, vId)
    end
    VariantParentById[vId] = { skinId = skinId, weaponId = weaponId }
end

if SkinCatalog and type(SkinCatalog.all) == "table" then
    for _, skin in ipairs(SkinCatalog.all) do
        if type(skin) == "table" and type(skin.id) == "string" then
            table.insert(AllSkinIds, skin.id)
            AllSkinById[skin.id] = skin
            if skin.skinline == "Standard" then
                StandardSkinByWeapon[skin.weaponId] = skin.id
            else
                -- Keep track of a cool non-standard skin per weapon if user hasn't picked one yet
                if not PremiumSkinByWeapon[skin.weaponId] then
                    PremiumSkinByWeapon[skin.weaponId] = skin.id
                end
            end
            for _, fieldName in ipairs({ "variants", "chromas", "colors", "colorVariants", "styles" }) do
                local vTbl = skin[fieldName]
                if type(vTbl) == "table" then
                    for idx, vEntry in pairs(vTbl) do
                        RecordVariantEntry(skin.id, skin.weaponId, vEntry, idx)
                    end
                end
            end
        end
    end
end

if SkinCatalog and type(SkinCatalog) == "table" then
    for _, mapKey in ipairs({ "variantsBySkin", "chromasBySkin", "colorsBySkin" }) do
        local mapTbl = SkinCatalog[mapKey]
        if type(mapTbl) == "table" then
            for skinId, vList in pairs(mapTbl) do
                if type(vList) == "table" then
                    local skinDef = AllSkinById[skinId]
                    local wId = skinDef and skinDef.weaponId
                    for idx, vEntry in pairs(vList) do
                        RecordVariantEntry(skinId, wId, vEntry, idx)
                    end
                end
            end
        end
    end
end

-- Populate default EquippedSkins with current or standard skins if missing
if SkinCatalog and type(SkinCatalog.standardByWeapon) == "table" then
    for weaponId, stdSkinId in pairs(SkinCatalog.standardByWeapon) do
        if not StandardSkinByWeapon[weaponId] then
            StandardSkinByWeapon[weaponId] = stdSkinId
        end
        if not PersistentState.EquippedSkins[weaponId] or not AllSkinById[PersistentState.EquippedSkins[weaponId]] then
            PersistentState.EquippedSkins[weaponId] = stdSkinId
        end
    end
end

local AllAgentIds = { "Vane", "Ruina", "Mudie", "Naima", "Nihong", "Heimeng", "Yelu", "Weisi", "Xiasi", "Guinaifen" }
if AgentRegistry and type(AgentRegistry.ids) == "function" then
    local ok, ids = pcall(AgentRegistry.ids)
    if ok and type(ids) == "table" and #ids > 0 then
        AllAgentIds = ids
    end
end

local AllBundleIds = { "champions_2021_bundle", "guinaifen_solarstride_bundle", "forsaken_bundle" }
if ShopCatalog and type(ShopCatalog.BUNDLES) == "table" then
    AllBundleIds = {}
    for _, b in ipairs(ShopCatalog.BUNDLES) do
        if type(b) == "table" and type(b.id) == "string" then
            table.insert(AllBundleIds, b.id)
        end
    end
end

local AllCardIds = {}
if PlayerCards and type(PlayerCards) == "table" then
    for _, c in ipairs(PlayerCards) do
        if type(c) == "table" and type(c.id) == "string" then
            table.insert(AllCardIds, c.id)
        end
    end
end
if not PersistentState.EquippedCardId then
    local attrCard = LocalPlayer:GetAttribute("PlayerCardId")
    if type(attrCard) == "string" and attrCard ~= "" then
        PersistentState.EquippedCardId = attrCard
    elseif AllCardIds[1] then
        PersistentState.EquippedCardId = AllCardIds[1]
    end
end

local AllBuddyIds = {}
local AllBuddiesOwnedMap = {}
if GunBuddies and type(GunBuddies.list) == "function" then
    local ok, list = pcall(GunBuddies.list)
    if ok and type(list) == "table" then
        for _, b in ipairs(list) do
            if type(b) == "table" and type(b.id) == "string" then
                table.insert(AllBuddyIds, b.id)
                AllBuddiesOwnedMap[b.id] = true
            end
        end
    end
end

local AllSprayIds = {}
local AllSpraysOwnedMap = {}
if Sprays and type(Sprays.list) == "function" then
    local ok, list = pcall(Sprays.list)
    if ok and type(list) == "table" then
        for _, s in ipairs(list) do
            if type(s) == "table" and type(s.id) == "string" then
                table.insert(AllSprayIds, s.id)
                AllSpraysOwnedMap[s.id] = true
            end
        end
    end
end
if not PersistentState.SprayWheel then
    if Sprays and type(Sprays.DEFAULT_WHEEL) == "table" then
        PersistentState.SprayWheel = table.clone(Sprays.DEFAULT_WHEEL)
    else
        PersistentState.SprayWheel = {
            AllSprayIds[1] or "spray_nice_try",
            AllSprayIds[2] or "spray_gg_wp",
            AllSprayIds[3] or "spray_ez",
            AllSprayIds[4] or "spray_question"
        }
    end
end

local AllTitleIds = {}
local AllTitlesMap = {}
if Titles and type(Titles) == "table" then
    for _, t in ipairs(Titles) do
        if type(t) == "table" and type(t.id) == "string" then
            table.insert(AllTitleIds, t.id)
            AllTitlesMap[t.id] = true
        end
    end
end

local OrigSkinSnapshot = nil
if SkinState then
    local origGet = GetOrigFn(SkinState, "get")
    if type(origGet) == "function" then
        local okSnap, snap = pcall(origGet)
        if okSnap and type(snap) == "table" then
            OrigSkinSnapshot = snap
        end
    end
end
local LatestRealSkinState = OrigSkinSnapshot
local LatestRealShopState = nil
local LastPredictInfo = nil

local function ApplyCustomSkinToSlot(slotEntry)
    if type(slotEntry) ~= "table" or type(slotEntry.id) ~= "string" then return end
    local customSkin = PersistentState.EquippedSkins[slotEntry.id]
    if type(customSkin) ~= "string" or customSkin == "" or customSkin == StandardSkinByWeapon[slotEntry.id] then
        return
    end
    pcall(function()
        Unfreeze(slotEntry)
        slotEntry.skinId = customSkin
        local customVar = PersistentState.EquippedVariantsBySkin[customSkin] or PersistentState.EquippedVariantsByWeapon[slotEntry.id]
        if customVar ~= nil then
            for _, vKey in ipairs({ "variantId", "variant", "chromaId", "chroma", "colorId", "color", "skinVariant" }) do
                if slotEntry[vKey] ~= nil then
                    slotEntry[vKey] = customVar
                end
            end
        end
    end)
end

-- ============================================================
-- 5. PATCH SHARED CATALOGS & LOGIC RULES IN-PLACE
-- ============================================================
local function PatchCatalogsAndRules()
    -- A. Patch ShopCatalog so every skin, card, and agent checks as unlocked
    if ShopCatalog then
        Unfreeze(ShopCatalog)
        if type(ShopCatalog.AGENTS) == "table" then
            Unfreeze(ShopCatalog.AGENTS)
            if type(ShopCatalog.AGENTS.STARTER_IDS) == "table" then
                Unfreeze(ShopCatalog.AGENTS.STARTER_IDS)
                for _, agentId in ipairs(AllAgentIds) do
                    if not table.find(ShopCatalog.AGENTS.STARTER_IDS, agentId) then
                        table.insert(ShopCatalog.AGENTS.STARTER_IDS, agentId)
                    end
                end
            end
        end
        ShopCatalog.isExclusiveSkin = function()
            return false
        end
        ShopCatalog.canAccessExclusiveSkin = function()
            return true
        end
        ShopCatalog.isSkinLockedByDefault = function()
            return false
        end
        ShopCatalog.isDailySkin = function()
            return false
        end
        ShopCatalog.isDefaultCard = function()
            return true
        end
        ShopCatalog.isStarterAgent = function()
            return true
        end
        ShopCatalog.agentUnlockCost = function()
            return 0
        end
        ShopCatalog.agentRentalCost = function()
            return 0
        end
        for k, v in pairs(ShopCatalog) do
            if type(k) == "string" and type(v) == "function" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if string.find(kl, "lock") and not string.find(kl, "unlock") then
                        ShopCatalog[k] = function() return false end
                    elseif string.find(kl, "unlock") or string.find(kl, "canaccess") or string.find(kl, "canequip") or string.find(kl, "canuse") or string.find(kl, "canselect") or string.find(kl, "owned") then
                        ShopCatalog[k] = function() return true end
                    end
                end
            end
        end
    end

    -- B. Patch GunBuddies & BuddyRules (Unlock all + 99 equip limit)
    if GunBuddies then
        Unfreeze(GunBuddies)
        GunBuddies.MAX_EQUIPS_PER_BUDDY = 99
        if type(GunBuddies.LIST) == "table" then
            Unfreeze(GunBuddies.LIST)
            for _, b in ipairs(GunBuddies.LIST) do
                if type(b) == "table" then
                    Unfreeze(b)
                    b.unlockKind = "free"
                end
            end
        end
    end
    if BuddyRules then
        Unfreeze(BuddyRules)
        BuddyRules.MAX_EQUIPS_PER_BUDDY = 99
        BuddyRules.isUnlocked = function()
            return true
        end
        BuddyRules.ownedMap = function()
            return table.clone(AllBuddiesOwnedMap)
        end
        BuddyRules.canEquip = function(buddyId, weaponId)
            if GunBuddies and GunBuddies.EXCLUDED_WEAPONS and GunBuddies.EXCLUDED_WEAPONS[weaponId] then
                return false, "Melee weapons cannot equip gun buddies"
            end
            return true, nil
        end
        BuddyRules.sanitizeEquipped = function(eq)
            if type(eq) ~= "table" then return {} end
            local out = {}
            for k, v in pairs(eq) do
                if type(k) == "string" and type(v) == "string" then
                    out[k] = v
                end
            end
            return out
        end
    end

    -- C. Patch Sprays & SprayRules (Unlock all 38 sprays including Admin-Only & Mid-Round)
    if Sprays then
        Unfreeze(Sprays)
        if type(Sprays.LIST) == "table" then
            Unfreeze(Sprays.LIST)
            for _, s in ipairs(Sprays.LIST) do
                if type(s) == "table" then
                    Unfreeze(s)
                    s.free = true
                    s.allowMidRound = true
                end
            end
        end
    end
    if SprayRules then
        Unfreeze(SprayRules)
        SprayRules.isAllowedInPhase = function()
            return true
        end
        SprayRules.canCast = function()
            return true, nil
        end
    end

    -- D. Patch Titles & TacticalUI.titles so every title is unlocked at level 1
    if Titles and type(Titles) == "table" then
        Unfreeze(Titles)
        for _, t in ipairs(Titles) do
            if type(t) == "table" then
                Unfreeze(t)
                t.unlockLevel = 1
                t.bundleId = nil
                t.masteryAgent = nil
                t.allowedUsers = nil
            end
        end
    end
    if TitlesUIModule and type(TitlesUIModule) == "table" then
        Unfreeze(TitlesUIModule)
        TitlesUIModule.isTitleUnlocked = function()
            return true
        end
        if type(TitlesUIModule.Titles) == "table" then
            Unfreeze(TitlesUIModule.Titles)
            for _, t in ipairs(TitlesUIModule.Titles) do
                if type(t) == "table" then
                    Unfreeze(t)
                    t.unlockLevel = 1
                    t.bundleId = nil
                    t.masteryAgent = nil
                    t.allowedUsers = nil
                end
            end
        end
    end

    -- E. Patch PlayerCards & TacticalUI.cards so every card is unlocked
    if PlayerCards and type(PlayerCards) == "table" then
        Unfreeze(PlayerCards)
        for _, c in ipairs(PlayerCards) do
            if type(c) == "table" then
                Unfreeze(c)
                c.gemPrice = nil
                c.bundleId = nil
                c.masteryAgent = nil
            end
        end
    end
    if CardsModule and type(CardsModule) == "table" and type(CardsModule.Cards) == "table" then
        Unfreeze(CardsModule.Cards)
        for _, c in ipairs(CardsModule.Cards) do
            if type(c) == "table" then
                Unfreeze(c)
                c.gemPrice = nil
                c.bundleId = nil
                c.masteryAgent = nil
            end
        end
    end

    -- F. Patch SkinRules cleanly while preserving custom variant behavior
    if SkinRules then
        Unfreeze(SkinRules)
        local origSelectedSkin = GetOrigFn(SkinRules, "selectedSkin")
        SkinRules.selectedSkin = function(weaponId, equippedMap, standardMap, ...)
            local custom = PersistentState.EquippedSkins[weaponId]
            if type(custom) == "string" and custom ~= StandardSkinByWeapon[weaponId] and (SkinRules.isValidPair(weaponId, custom) or VariantParentById[custom]) then
                return custom
            end
            if type(equippedMap) == "table" and type(equippedMap[weaponId]) == "string" and (SkinRules.isValidPair(weaponId, equippedMap[weaponId]) or VariantParentById[equippedMap[weaponId]]) then
                return equippedMap[weaponId]
            end
            return origSelectedSkin(weaponId, equippedMap, standardMap, ...)
        end

        local origIsEquipped = GetOrigFn(SkinRules, "isEquipped")
        SkinRules.isEquipped = function(weaponId, skinId, equippedMap, ...)
            local effectiveMap = equippedMap
            local custom = PersistentState.EquippedSkins[weaponId]
            if type(custom) == "string" and custom ~= "" then
                effectiveMap = type(equippedMap) == "table" and table.clone(equippedMap) or {}
                effectiveMap[weaponId] = custom
            end
            if type(origIsEquipped) == "function" then
                local ok, res = pcall(origIsEquipped, weaponId, skinId, effectiveMap, ...)
                if ok and type(res) == "boolean" then
                    if select("#", ...) >= 1 then
                        return res
                    end
                    if res then return true end
                end
            end
            local active = PersistentState.EquippedSkins[weaponId] or (type(equippedMap) == "table" and equippedMap[weaponId])
            return active == skinId and SkinRules.isValidPair(weaponId, skinId)
        end

        for k, v in pairs(SkinRules) do
            if type(k) == "string" and type(v) == "function" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if string.find(kl, "unlock") or string.find(kl, "canaccess") or string.find(kl, "canequip") or string.find(kl, "canuse") or string.find(kl, "canselect") then
                        SkinRules[k] = function() return true end
                    elseif string.find(kl, "lock") then
                        SkinRules[k] = function() return false end
                    elseif string.find(kl, "selected") or kl == "variantfor" or kl == "chromafor" or kl == "equippedvariant" or kl == "equippedchroma" then
                        local origVarFn = GetOrigFn(SkinRules, k)
                        SkinRules[k] = function(a1, a2, ...)
                            local wId = (SkinCatalog and SkinCatalog.byWeapon and SkinCatalog.byWeapon[a1] and a1) or (AllSkinById[a1] and AllSkinById[a1].weaponId)
                            local sId = (AllSkinById[a1] and a1) or (AllSkinById[a2] and a2) or (wId and PersistentState.EquippedSkins[wId])
                            local chosen = (sId and PersistentState.EquippedVariantsBySkin[sId]) or (wId and PersistentState.EquippedVariantsByWeapon[wId])
                            if chosen ~= nil then
                                return chosen
                            end
                            return origVarFn(a1, a2, ...)
                        end
                    elseif string.find(kl, "equipped") then
                        local origVarEqFn = GetOrigFn(SkinRules, k)
                        SkinRules[k] = function(a1, a2, a3, ...)
                            local ok, res = pcall(origVarEqFn, a1, a2, a3, ...)
                            if ok and type(res) == "boolean" then
                                return res
                            end
                            return false
                        end
                    end
                end
            end
        end
    end

    -- G. Patch ClientWeaponState.equipped & applyServerState safely (ONLY rewrite custom non-standard skins; never break slot refs or freeze states)
    if ClientWeaponState then
        Unfreeze(ClientWeaponState)
        local origEquipped = GetOrigFn(ClientWeaponState, "equipped")
        if type(origEquipped) == "function" then
            ClientWeaponState.equipped = function(stateTbl, ...)
                local slotData = origEquipped(stateTbl, ...)
                if type(slotData) == "table" and type(slotData.id) == "string" then
                    local customSkin = PersistentState.EquippedSkins[slotData.id]
                    if type(customSkin) == "string" and customSkin ~= "" and customSkin ~= StandardSkinByWeapon[slotData.id] and slotData.skinId ~= customSkin then
                        ApplyCustomSkinToSlot(slotData)
                    end
                end
                return slotData
            end
        end
        local origApplyServerState = GetOrigFn(ClientWeaponState, "applyServerState")
        if type(origApplyServerState) == "function" then
            ClientWeaponState.applyServerState = function(stateTbl, snapshot, ...)
                if type(snapshot) == "table" and type(snapshot.slots) == "table" then
                    for _, slotEntry in pairs(snapshot.slots) do
                        ApplyCustomSkinToSlot(slotEntry)
                    end
                end
                local res = origApplyServerState(stateTbl, snapshot, ...)
                if type(stateTbl) == "table" and type(stateTbl.slots) == "table" then
                    for _, slotEntry in pairs(stateTbl.slots) do
                        ApplyCustomSkinToSlot(slotEntry)
                    end
                end
                return res
            end
        end
        local origPredictShot = GetOrigFn(ClientWeaponState, "predictShot")
        if type(origPredictShot) == "function" then
            ClientWeaponState.predictShot = function(stateTbl, serverTime, isAlt, weaponDef, isAiming, ...)
                local res = origPredictShot(stateTbl, serverTime, isAlt, weaponDef, isAiming, ...)
                if type(res) == "table" then
                    LastPredictInfo = {
                        seed = type(stateTbl) == "table" and stateTbl.seed or 0,
                        res = res,
                        isAlt = isAlt == true,
                        weaponDef = weaponDef,
                        isAiming = isAiming == true,
                        at = os.clock()
                    }
                end
                return res
            end
        end
    end

    -- H. Patch CameraRecoil / CameraController / Crosshair / ShotDirection for clean No-Recoil & No-Spread (controlled by CombatConfig.NoSpreadRecoil)
    if CameraRecoil and type(CameraRecoil.kick) == "function" then
        Unfreeze(CameraRecoil)
        local origKick = GetOrigFn(CameraRecoil, "kick")
        CameraRecoil.kick = function(...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return nil
            end
            return origKick(...)
        end
    end
    if CameraController and type(CameraController.addRecoil) == "function" then
        Unfreeze(CameraController)
        local origAddRecoil = GetOrigFn(CameraController, "addRecoil")
        CameraController.addRecoil = function(...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return nil
            end
            return origAddRecoil(...)
        end
    end
    if CrosshairController and type(CrosshairController.setError) == "function" then
        Unfreeze(CrosshairController)
        local origSetError = GetOrigFn(CrosshairController, "setError")
        CrosshairController.setError = function(moveErr, bloomErr, ...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return origSetError(0, 0, ...)
            end
            return origSetError(moveErr, bloomErr, ...)
        end
    end
    if ShotDirection and type(ShotDirection.compute) == "function" then
        Unfreeze(ShotDirection)
        local origCompute = OrigShotDirectionCompute or GetOrigFn(ShotDirection, "compute")
        OrigShotDirectionCompute = origCompute
        ShotDirection.compute = function(lookVec, rPitch, rYaw, sx, sy, pellets, seed, shotIdx, ...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return origCompute(lookVec, 0, 0, 0, 0, pellets, seed, shotIdx, ...)
            end
            return origCompute(lookVec, rPitch, rYaw, sx, sy, pellets, seed, shotIdx, ...)
        end
    end
    if Spread and type(Spread.totalError) == "function" then
        Unfreeze(Spread)
        local origTotErr = OrigSpreadTotalError or GetOrigFn(Spread, "totalError")
        OrigSpreadTotalError = origTotErr
        Spread.totalError = function(...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return 0, 0
            end
            return origTotErr(...)
        end
    end
    if Recoil and type(Recoil.offset) == "function" then
        Unfreeze(Recoil)
        local origRecOff = OrigRecoilOffset or GetOrigFn(Recoil, "offset")
        OrigRecoilOffset = origRecOff
        Recoil.offset = function(...)
            if PersistentState and PersistentState.Combat and PersistentState.Combat.NoSpreadRecoil then
                return 0, 0
            end
            return origRecOff(...)
        end
    end
end

PatchCatalogsAndRules()

-- ============================================================
-- 6. STATE PAYLOAD BUILDERS (FOR REACT UI & CONTROLLERS)
-- ============================================================
local function BuildUnlockedShopState(baseState)
    if type(baseState) == "table" then
        LatestRealShopState = baseState
    end
    local ref = (type(baseState) == "table" and baseState) or LatestRealShopState
    local dailyOffers = (type(ref) == "table" and type(ref.dailyOffers) == "table") and ref.dailyOffers or {}
    local dailyResetAt = (type(ref) == "table" and type(ref.dailyResetAt) == "number") and ref.dailyResetAt or (os.time() + 86400)

    local out = {
        loaded = true,
        busy = false,
        error = nil,
        notice = nil,
        gems = 999999,
        dailyEarned = 1140,
        dailyCap = 1140,
        groupGranted = true,
        allAgentsPass = true,
        weeklyAgent = (type(ref) == "table" and ref.weeklyAgent) or "Vane",
        ownedAgents = table.clone(AllAgentIds),
        ownedBundles = table.clone(AllBundleIds),
        ownedSkins = table.clone(AllSkinIds),
        ownedCards = table.clone(AllCardIds),
        agentRentals = {},
        dailyOffers = dailyOffers,
        dailyResetAt = dailyResetAt
    }

    if type(ref) == "table" then
        for k, v in pairs(ref) do
            if out[k] == nil and type(k) == "string" and type(v) == "table" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if v[1] ~= nil then
                        out[k] = table.clone(AllVariantsOwnedList)
                    else
                        out[k] = table.clone(AllVariantsOwnedMap)
                    end
                end
            end
        end
    end

    return out
end

local function GetAgentPref(agentId)
    if type(PersistentState.AgentPrefs[agentId]) ~= "table" then
        PersistentState.AgentPrefs[agentId] = {
            background = "lore",
            pose = "mastery1",
            border = 4,
            title = "mastery_" .. string.lower(agentId) .. "_3",
            trackers = { "kills", "acs", "hsRate" }
        }
    end
    return PersistentState.AgentPrefs[agentId]
end

local function BuildUnlockedMasteryState(baseState)
    local agentsMap = {}
    local baseAgents = (type(baseState) == "table" and type(baseState.agents) == "table") and baseState.agents or {}

    local allCardsMap = {}
    for _, id in ipairs(AllCardIds) do allCardsMap[id] = true end
    local allTitlesMap = table.clone(AllTitlesMap)
    local allSpraysMap = table.clone(AllSpraysOwnedMap)
    local allBuddiesMap = table.clone(AllBuddiesOwnedMap)

    for _, agentId in ipairs(AllAgentIds) do
        local origEntry = baseAgents[agentId]
        local pref = GetAgentPref(agentId)
        local trackersData = (type(origEntry) == "table" and type(origEntry.trackers) == "table") and origEntry.trackers or {
            kills = 1337,
            wins = 420,
            firstBloods = 250,
            aces = 75,
            headshots = 920,
            totalHits = 1150,
            totalCombatScore = 365000,
            totalRounds = 1000
        }

        agentsMap[agentId] = {
            actLevel = 10,
            prevActLevel = 10,
            lifetimeLevel = 30,
            flourishTier = 3,
            mpIntoLevel = 5000,
            mpForNext = 5000,
            purchasedStages = {
                ["1"] = true,
                ["2"] = true,
                ["3"] = true,
                ["4"] = true,
                ["5"] = true,
                ["6"] = true
            },
            unlockedCards = allCardsMap,
            unlockedTitles = allTitlesMap,
            unlockedSprays = allSpraysMap,
            unlockedBuddies = allBuddiesMap,
            equippedBackground = pref.background or "lore",
            equippedPose = pref.pose or "mastery1",
            equippedBorder = tonumber(pref.border) or 4,
            equippedTitle = pref.title or "",
            equippedTrackers = type(pref.trackers) == "table" and table.clone(pref.trackers) or { "kills", "acs", "hsRate" },
            trackers = trackersData,
            unread = {
                actLevel = 0,
                lifetimeLevel = 0
            }
        }
    end

    return {
        loaded = true,
        error = nil,
        notice = nil,
        boost = {
            act = { multiplier = 3, expiresAt = os.time() + 86400 * 30 },
            lifetime = { multiplier = 3 }
        },
        agents = agentsMap
    }
end

local function BuildVariantMergedMap(existingTbl, keyHint)
    local out = type(existingTbl) == "table" and table.clone(existingTbl) or {}
    local detectedSkinKeyed = false
    local detectedWeaponKeyed = false
    if type(existingTbl) == "table" then
        for k in pairs(existingTbl) do
            if AllSkinById[k] then
                detectedSkinKeyed = true
            elseif StandardSkinByWeapon[k] ~= nil or (SkinCatalog and SkinCatalog.byWeapon and SkinCatalog.byWeapon[k] ~= nil) then
                detectedWeaponKeyed = true
            end
        end
    end
    local hint = type(keyHint) == "string" and string.lower(keyHint) or ""
    if not detectedSkinKeyed and not detectedWeaponKeyed then
        if string.find(hint, "skin") then
            detectedSkinKeyed = true
        elseif string.find(hint, "weapon") then
            detectedWeaponKeyed = true
        end
    end
    if detectedSkinKeyed or (not detectedWeaponKeyed) then
        for skinId, varId in pairs(PersistentState.EquippedVariantsBySkin) do
            out[skinId] = varId
        end
    end
    if detectedWeaponKeyed or (not detectedSkinKeyed) then
        for wId, varId in pairs(PersistentState.EquippedVariantsByWeapon) do
            out[wId] = varId
        end
    end
    return out
end

local function BuildUnlockedSkinState(baseState)
    if type(baseState) == "table" then
        LatestRealSkinState = baseState
    end
    local ref = (type(baseState) == "table" and baseState) or LatestRealSkinState or OrigSkinSnapshot
    local out = {
        loaded = true,
        saving = false,
        error = nil,
        equipped = table.clone(PersistentState.EquippedSkins)
    }
    local hasAnyVariant = next(PersistentState.EquippedVariantsBySkin) ~= nil or next(PersistentState.EquippedVariantsByWeapon) ~= nil

    if type(ref) == "table" then
        for k, v in pairs(ref) do
            if out[k] == nil then
                if type(v) == "table" and type(k) == "string" then
                    local kl = string.lower(k)
                    if string.find(kl, "owned") or string.find(kl, "unlock") then
                        out[k] = v[1] ~= nil and table.clone(AllVariantsOwnedList) or table.clone(AllVariantsOwnedMap)
                    elseif string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") or string.find(kl, "style") then
                        out[k] = BuildVariantMergedMap(v, k)
                    else
                        out[k] = table.clone(v)
                    end
                else
                    out[k] = v
                end
            end
        end
    end

    if hasAnyVariant then
        if out.variants == nil and out.equippedVariants == nil and out.chromas == nil then
            out.variants = BuildVariantMergedMap(nil, "")
        end
        if out.variants == nil and type(ref) == "table" and ref.variants ~= nil then
            out.variants = BuildVariantMergedMap(ref.variants, "variants")
        end
    end

    return out
end

local function BuildUnlockedBuddyState()
    return {
        loaded = true,
        saving = false,
        error = nil,
        equipped = table.clone(PersistentState.EquippedBuddies),
        owned = table.clone(AllBuddiesOwnedMap)
    }
end

local function BuildUnlockedSprayState()
    return {
        loaded = true,
        saving = false,
        error = nil,
        wheel = table.clone(PersistentState.SprayWheel),
        owned = table.clone(AllSpraysOwnedMap)
    }
end

local function BuildUnlockedCardState()
    return {
        loaded = true,
        saving = false,
        error = nil,
        equippedId = PersistentState.EquippedCardId or AllCardIds[1]
    }
end

local function BuildUnlockedProgressionState(baseState)
    return {
        loaded = true,
        level = 500,
        ap = 5000,
        apToNext = 5000,
        unreadLevel = 0,
        titleId = PersistentState.EquippedTitleId or "champion_2021",
        error = nil
    }
end

local LatestRosterPayloads = {}

local function CloneAndPatchLocalProfile(val, isMatchedKey, seen)
    if type(val) ~= "table" then
        return val
    end
    seen = seen or {}
    if seen[val] then
        return seen[val]
    end

    local out = {}
    seen[val] = out

    local myId = LocalPlayer and LocalPlayer.UserId
    local myIdStr = myId and tostring(myId) or nil
    local myName = LocalPlayer and LocalPlayer.Name or nil

    local isSelfEntry = isMatchedKey == true
        or (myId ~= nil and (tonumber(val.userId) == myId or tonumber(val.playerId) == myId))
        or (myId ~= nil and ((type(val.id) == "number" and val.id == myId) or (myIdStr ~= nil and val.id == myIdStr)))
        or (myName ~= nil and ((val.name ~= nil and val.name == myName) or (val.username ~= nil and val.username == myName)))

    for k, v in pairs(val) do
        local keyMatchesSelf = (myId ~= nil and (k == myId or k == myIdStr or (myName ~= nil and k == myName)))
        out[k] = CloneAndPatchLocalProfile(v, keyMatchesSelf, seen)
    end

    if isSelfEntry then
        local cardId = PersistentState.EquippedCardId or AllCardIds[1]
        local titleId = PersistentState.EquippedTitleId or "champion_2021"
        if cardId then
            out.cardId = cardId
            out.playerCardId = cardId
            if out.bannerId ~= nil then
                out.bannerId = cardId
            end
        end
        if titleId then
            out.titleId = titleId
        end
        out.level = 500
        out.accountLevel = 500
        out.masteryLevel = 30
        out.masteryActLevel = 10
        out.masteryFlourish = 3
        out.flourishTier = 3
        out.masteryBorder = 4
    end

    return out
end

local function BuildPatchedRosterState(remoteName, baseState)
    if type(baseState) == "table" then
        LatestRosterPayloads[remoteName] = baseState
    end
    local src = (type(baseState) == "table" and baseState) or LatestRosterPayloads[remoteName]
    if type(src) ~= "table" then
        return baseState
    end
    return CloneAndPatchLocalProfile(src, false, {})
end

local function MakeRosterTransformer(remoteName)
    return function(baseState)
        return BuildPatchedRosterState(remoteName, baseState)
    end
end

-- ============================================================
-- 7. SYNC ATTRIBUTES, CONTROLLERS & FIRST-PERSON VIEWMODEL
-- ============================================================
local ThirdPersonEnabled = false
local DestroyActiveFirstPersonBuddy, StepFirstPersonBuddy
do
local ActiveFirstPersonBuddy = nil
local ActiveFirstPersonBuddyModel = nil
local ActiveFirstPersonBuddyKey = nil
local LastBuddyStepAt = os.clock()

DestroyActiveFirstPersonBuddy = function()
    if ActiveFirstPersonBuddy then
        if type(ActiveFirstPersonBuddy.destroy) == "function" then
            pcall(ActiveFirstPersonBuddy.destroy)
        elseif typeof(ActiveFirstPersonBuddy.model) == "Instance" then
            pcall(function() ActiveFirstPersonBuddy.model:Destroy() end)
        end
    end
    ActiveFirstPersonBuddy = nil
    ActiveFirstPersonBuddyModel = nil
    ActiveFirstPersonBuddyKey = nil
end

local function IsArmOrExcludedPart(inst)
    local cur = inst
    while cur and cur ~= workspace and cur ~= workspace.CurrentCamera do
        local nl = string.lower(cur.Name)
        if string.find(nl, "arm") or string.find(nl, "hand") or string.find(nl, "glove")
            or string.find(nl, "sleeve") or string.find(nl, "charm") or string.find(nl, "buddy") then
            return true
        end
        if cur:GetAttribute("YDX_FC_Buddy") == true or AllBuddiesOwnedMap[cur.Name] then
            return true
        end
        cur = cur.Parent
    end
    return false
end

local function CollectVisibleGunInfo(vmObj, camPos)
    local visibleParts = {}
    local gunSub = nil
    for _, child in ipairs(vmObj:GetChildren()) do
        if child:IsA("Model") and child:GetAttribute("YDX_FC_Buddy") ~= true then
            local nl = string.lower(child.Name)
            if not string.find(nl, "arm") and not string.find(nl, "hand") and not string.find(nl, "glove")
                and not string.find(nl, "sleeve") and not string.find(nl, "charm") and not string.find(nl, "buddy")
                and not string.find(nl, "ability") and not string.find(nl, "spike")
                and not AllBuddiesOwnedMap[child.Name] then
                gunSub = child
                break
            end
        end
    end

    local scanRoot = gunSub or vmObj
    for _, desc in ipairs(scanRoot:GetDescendants()) do
        if desc:IsA("BasePart") and (gunSub or not IsArmOrExcludedPart(desc)) then
            if desc.Transparency < 0.85 and desc.LocalTransparencyModifier < 0.85 then
                local dist = (desc.Position - camPos).Magnitude
                if dist > 0.05 and dist < 8 then
                    table.insert(visibleParts, desc)
                end
            end
        end
    end
    if #visibleParts == 0 and vmObj:IsA("BasePart") and vmObj.Transparency < 0.85 and vmObj.LocalTransparencyModifier < 0.85 then
        local dist = (vmObj.Position - camPos).Magnitude
        if dist > 0.05 and dist < 8 then
            table.insert(visibleParts, vmObj)
        end
    end
    return gunSub, visibleParts
end

local function FindActiveViewmodelInCamera(cam)
    if not cam then return nil end
    local camPos = cam.CFrame.Position
    for _, child in ipairs(cam:GetChildren()) do
        if child:GetAttribute("YDX_FC_Buddy") ~= true then
            local n = string.lower(child.Name)
            if child:IsA("Model") then
                if not string.find(n, "charm") and not string.find(n, "buddy")
                    and not string.find(n, "ability") and not string.find(n, "spike")
                    and not string.find(n, "knife") and not string.find(n, "bladestorm")
                    and not string.find(n, "overdrive") then
                    local _, visibleParts = CollectVisibleGunInfo(child, camPos)
                    if #visibleParts > 0 then
                        return child
                    end
                end
            elseif child:IsA("BasePart") and child.Name == "HeldWeapon" then
                if child.Transparency < 0.85 and child.LocalTransparencyModifier < 0.85 and (child.Position - camPos).Magnitude < 8 then
                    return child
                end
            end
        end
    end
    return nil
end

local function HasNativeBuddyModel(vmObj)
    if not vmObj then return false end
    for _, desc in ipairs(vmObj:GetDescendants()) do
        if desc:IsA("Model") and desc:GetAttribute("YDX_FC_Buddy") ~= true then
            local n = desc.Name
            if AllBuddiesOwnedMap[n] or string.sub(n, 1, 6) == "Charm_" then
                return true
            end
        end
    end
    return false
end

local function ResolveGunPivotForBuddy(vmObj, cam, wepId)
    local camCF = cam.CFrame
    local camPos = camCF.Position
    if vmObj:IsA("BasePart") then
        if vmObj.Transparency >= 0.85 or vmObj.LocalTransparencyModifier >= 0.85 then
            return nil
        end
        return vmObj.CFrame
    end

    local gunSub, visibleParts = CollectVisibleGunInfo(vmObj, camPos)
    if #visibleParts == 0 then
        return nil
    end

    -- Collect barrel direction from bones inside gunSub (or fallback cam LookVector)
    local muzzlePos, rearPos = nil, nil
    local boneRoot = gunSub or vmObj
    for _, desc in ipairs(boneRoot:GetDescendants()) do
        if desc:IsA("Bone") then
            local bl = string.lower(desc.Name)
            local bPos = desc.TransformedWorldCFrame.Position
            if (bPos - camPos).Magnitude > 0.1 and (bPos - camPos).Magnitude < 8 then
                if string.find(bl, "muzzle") or string.find(bl, "frontsight") or string.find(bl, "silencer") or string.find(bl, "crystal") then
                    muzzlePos = muzzlePos or bPos
                elseif string.find(bl, "receiver") or string.find(bl, "body") or string.find(bl, "main") or string.find(bl, "rear") or string.find(bl, "stock") or string.find(bl, "grip") or string.find(bl, "handle") then
                    rearPos = rearPos or bPos
                end
            end
        end
    end

    local forward = camCF.LookVector
    if muzzlePos and rearPos and (muzzlePos - rearPos).Magnitude > 0.12 then
        local dir = (muzzlePos - rearPos).Unit
        if dir:Dot(camCF.LookVector) > -0.2 then
            forward = dir
        end
    end
    local right = forward:Cross(camCF.UpVector)
    if right.Magnitude < 1e-4 then
        right = camCF.RightVector
    else
        right = right.Unit
    end
    local up = right:Cross(forward).Unit
    -- Gun pivot convention in BuddyView/WeaponViewmodel: -Z is forward, +X is right, +Y is up
    local gunRot = CFrame.fromMatrix(Vector3.zero, right, up, -forward)

    -- Compute center and horizontal left extent of visible gun geometry
    local anchorPos = nil
    local halfWidthRight = 0.14
    if gunSub then
        local bbCF, bbSize = gunSub:GetBoundingBox()
        if (bbCF.Position - camPos).Magnitude > 0.1 and (bbCF.Position - camPos).Magnitude < 8 then
            anchorPos = rearPos and rearPos:Lerp(bbCF.Position, 0.55) or bbCF.Position
            halfWidthRight = math.abs(right:Dot(bbCF.RightVector)) * (bbSize.X * 0.5)
                + math.abs(right:Dot(bbCF.UpVector)) * (bbSize.Y * 0.5)
                + math.abs(right:Dot(bbCF.LookVector)) * (bbSize.Z * 0.5)
        end
    else
        -- Standard WeaponModels clone (only if no arms rig inside vmObj): pivot is already aligned with -Z forward
        local hasArmsRig = false
        for _, d in ipairs(vmObj:GetDescendants()) do
            if (d:IsA("BasePart") or d:IsA("Bone")) and IsArmOrExcludedPart(d) then
                hasArmsRig = true
                break
            end
        end
        if not hasArmsRig then
            local vmPivot = vmObj:GetPivot()
            if (vmPivot.Position - camPos).Magnitude > 0.15 and (vmPivot.Position - camPos).Magnitude < 8 and vmPivot.LookVector:Dot(camCF.LookVector) > 0.2 then
                return vmPivot
            end
        end
    end

    if not anchorPos then
        local minX, maxX = math.huge, -math.huge
        local sum = Vector3.zero
        for _, p in ipairs(visibleParts) do
            sum = sum + p.Position
            local proj = (p.Position - camPos):Dot(right)
            local rExt = math.abs(right:Dot(p.CFrame.RightVector)) * (p.Size.X * 0.5)
                + math.abs(right:Dot(p.CFrame.UpVector)) * (p.Size.Y * 0.5)
                + math.abs(right:Dot(p.CFrame.LookVector)) * (p.Size.Z * 0.5)
            minX = math.min(minX, proj - rExt)
            maxX = math.max(maxX, proj + rExt)
        end
        local geomCenter = sum / #visibleParts
        anchorPos = rearPos and rearPos:Lerp(geomCenter, 0.5) or geomCenter
        if maxX > minX then
            halfWidthRight = (maxX - minX) * 0.5
        end
    end

    -- Push pivot outward slightly only if a thick custom gun skin extends past BuddyView's default left offset
    local offX = -0.19
    if GunBuddies and GunBuddies.CATEGORY_OFFSETS and WeaponConfig and type(WeaponConfig.get) == "function" then
        local wDef = wepId and WeaponConfig.get(wepId) or nil
        local cat = (wDef and wDef.category) or "Rifle"
        local catEntry = GunBuddies.CATEGORY_OFFSETS[cat] or GunBuddies.CATEGORY_OFFSETS.Rifle
        if catEntry and catEntry.offset then
            offX = (typeof(catEntry.offset) == "Vector3" and catEntry.offset.X) or tonumber(catEntry.offset[1]) or -0.19
        end
    end
    local extraLeft = math.clamp(-(math.clamp(halfWidthRight, 0.08, 0.42) + 0.04) - offX, -0.28, 0)
    local finalPos = anchorPos + right * extraLeft + up * 0.02

    return CFrame.new(finalPos) * gunRot
end

local GetCurrentWieldedWeaponId

StepFirstPersonBuddy = function(cam, myChar)
    local nowClock = os.clock()
    local dt = math.clamp(nowClock - LastBuddyStepAt, 0.004, 0.05)
    LastBuddyStepAt = nowClock

    if ThirdPersonEnabled or not cam or not myChar or not BuddyView or type(BuddyView.attach) ~= "function" then
        if ActiveFirstPersonBuddy then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local hum = myChar:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0
        or myChar:GetAttribute("OnRope") ~= nil
        or myChar:GetAttribute("FinisherPoseAt") ~= nil
        or myChar:GetAttribute("BedwarsHeld") ~= nil then
        if ActiveFirstPersonBuddy then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    if AbilityStatus and type(AbilityStatus.fromCharacter) == "function" and type(AbilityStatus.gunHidden) == "function" then
        local okH, hidden = pcall(function()
            return AbilityStatus.gunHidden(AbilityStatus.fromCharacter(myChar), workspace:GetServerTimeNow(), false)
        end)
        if okH and hidden == true then
            if ActiveFirstPersonBuddy then
                DestroyActiveFirstPersonBuddy()
            end
            return
        end
    end

    local vmObj = FindActiveViewmodelInCamera(cam)
    local wepId = GetCurrentWieldedWeaponId()
    local buddyId = PersistentState.EquippedBuddies[wepId]
    local isExcluded = GunBuddies and GunBuddies.EXCLUDED_WEAPONS and GunBuddies.EXCLUDED_WEAPONS[wepId]

    if not vmObj or type(buddyId) ~= "string" or buddyId == "" or isExcluded or HasNativeBuddyModel(vmObj) then
        if ActiveFirstPersonBuddy then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local gunPivot = ResolveGunPivotForBuddy(vmObj, cam, wepId)
    if not gunPivot then
        if ActiveFirstPersonBuddy then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local desiredKey = tostring(vmObj) .. "|" .. tostring(wepId) .. "|" .. tostring(buddyId)
    if desiredKey ~= ActiveFirstPersonBuddyKey or not ActiveFirstPersonBuddy or not ActiveFirstPersonBuddy.model or not ActiveFirstPersonBuddy.model.Parent then
        DestroyActiveFirstPersonBuddy()
        for _, child in ipairs(vmObj:GetChildren()) do
            if child:GetAttribute("YDX_FC_Buddy") == true then
                pcall(function() child:Destroy() end)
            end
        end
        local ok, attached = pcall(BuddyView.attach, vmObj, wepId, buddyId, true)
        if ok and type(attached) == "table" and typeof(attached.model) == "Instance" then
            pcall(function()
                attached.model:SetAttribute("YDX_FC_Buddy", true)
                for _, d in ipairs(attached.model:GetDescendants()) do
                    if d:IsA("BasePart") then
                        d.LocalTransparencyModifier = 0
                    end
                end
            end)
            ActiveFirstPersonBuddy = attached
            ActiveFirstPersonBuddyModel = vmObj
            ActiveFirstPersonBuddyKey = desiredKey
        end
    end

    if ActiveFirstPersonBuddy and type(ActiveFirstPersonBuddy.step) == "function" then
        local hrp = myChar:FindFirstChild("HumanoidRootPart")
        local vel = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
        pcall(ActiveFirstPersonBuddy.step, dt, gunPivot, vel)
    end
end
end

GetCurrentWieldedWeaponId = function()
    if WeaponController and type(WeaponController.state) == "function" then
        local ok, st = pcall(WeaponController.state)
        if ok and type(st) == "table" then
            if st.equippedSlot == (WeaponConfig and WeaponConfig.KNIFE_SLOT or 3) then
                return (WeaponConfig and WeaponConfig.KNIFE) or "Knife"
            end
            if ClientWeaponState and type(ClientWeaponState.equipped) == "function" then
                local eq = ClientWeaponState.equipped(st)
                if type(eq) == "table" and type(eq.id) == "string" then
                    return eq.id
                end
            end
            if type(st.slots) == "table" and st.equippedSlot and type(st.slots[st.equippedSlot]) == "table" then
                return st.slots[st.equippedSlot].id
            end
        end
    end
    local char = LocalPlayer.Character
    if char then
        local attrWep = char:GetAttribute("EquippedWeaponId")
        if type(attrWep) == "string" and attrWep ~= "" then
            return attrWep
        end
    end
    return "Knife"
end

local PreloadAllEquippedSkins
do
local PreloadedSkinsCache = {}

local function PreloadSkinAnimations(weaponId, skinId)
    if not SkinModels or type(SkinModels.forWeapon) ~= "function" then return end
    if type(weaponId) ~= "string" or type(skinId) ~= "string" or PreloadedSkinsCache[skinId] then return end
    PreloadedSkinsCache[skinId] = true
    task.spawn(function()
        pcall(function()
            local ok, entry = pcall(SkinModels.forWeapon, weaponId, skinId)
            if not ok or type(entry) ~= "table" then return end
            local anims = {}
            local function collectClipTable(tbl)
                if type(tbl) ~= "table" then return end
                for _, clip in pairs(tbl) do
                    if type(clip) == "table" and tonumber(clip.id) then
                        local a = Instance.new("Animation")
                        a.AnimationId = "rbxassetid://" .. tostring(clip.id)
                        table.insert(anims, a)
                    end
                end
            end
            collectClipTable(entry.arms)
            collectClipTable(entry.gun)
            if type(entry.offhand) == "table" then
                collectClipTable(entry.offhand.arms)
                collectClipTable(entry.offhand.gun)
            end
            if #anims > 0 then
                pcall(function()
                    ContentProvider:PreloadAsync(anims)
                end)
                for _, a in ipairs(anims) do
                    pcall(function() a:Destroy() end)
                end
            end
        end)
    end)
end

PreloadAllEquippedSkins = function()
    for wId, sId in pairs(PersistentState.EquippedSkins) do
        if type(sId) == "string" and sId ~= "" and sId ~= StandardSkinByWeapon[wId] then
            PreloadSkinAnimations(wId, sId)
        end
    end
end
end

local PROFILE_ATTR_DEFAULTS = {
    AccountLevel = 500,
    Level = 500,
    MasteryLevel = 30,
    MasteryActLevel = 10,
    MasteryFlourish = 3,
    MasteryBorder = 4,
    FearlessGems = 999999,
}

local SyncingProfileAttrs = false

local function GetDesiredProfileAttributeValue(attrName)
    if attrName == "PlayerCardId" then
        return PersistentState.EquippedCardId
    elseif attrName == "TitleId" then
        return PersistentState.EquippedTitleId or "champion_2021"
    end
    return PROFILE_ATTR_DEFAULTS[attrName]
end

local function SyncLocalProfileAttributesOnly()
    if SyncingProfileAttrs or not LocalPlayer then return end
    SyncingProfileAttrs = true
    pcall(function()
        local cardId = GetDesiredProfileAttributeValue("PlayerCardId")
        if cardId and LocalPlayer:GetAttribute("PlayerCardId") ~= cardId then
            LocalPlayer:SetAttribute("PlayerCardId", cardId)
        end
        local titleId = GetDesiredProfileAttributeValue("TitleId")
        if titleId and LocalPlayer:GetAttribute("TitleId") ~= titleId then
            LocalPlayer:SetAttribute("TitleId", titleId)
        end
        for attrName, desiredVal in pairs(PROFILE_ATTR_DEFAULTS) do
            if LocalPlayer:GetAttribute(attrName) ~= desiredVal then
                LocalPlayer:SetAttribute(attrName, desiredVal)
            end
        end
    end)
    SyncingProfileAttrs = false
end

local function SyncPlayerAndCharacterAttributes()
    SyncLocalProfileAttributesOnly()
    pcall(function()
        if PersistentState.SelectedAgent then
            LocalPlayer:SetAttribute("Agent", PersistentState.SelectedAgent)
        end

        local char = LocalPlayer.Character
        if char then
            local wepId = GetCurrentWieldedWeaponId()
            local skinId = PersistentState.EquippedSkins[wepId]
            local buddyId = PersistentState.EquippedBuddies[wepId]
            if type(skinId) == "string" and skinId ~= "" then
                char:SetAttribute("EquippedSkinId", skinId)
                local varId = PersistentState.EquippedVariantsBySkin[skinId] or PersistentState.EquippedVariantsByWeapon[wepId]
                if varId ~= nil and skinId ~= StandardSkinByWeapon[wepId] then
                    for _, attrName in ipairs({ "EquippedVariantId", "EquippedSkinVariant", "EquippedChromaId" }) do
                        if char:GetAttribute(attrName) ~= nil then
                            char:SetAttribute(attrName, tostring(varId))
                        end
                    end
                end
            end
            char:SetAttribute("EquippedBuddyId", type(buddyId) == "string" and buddyId or "")
            char:SetAttribute("TeamChampion", true)
        end
    end)
end

local function ForceRefreshInMatchWeapons()
    pcall(function()
        SyncPlayerAndCharacterAttributes()
        if WeaponController and type(WeaponController.state) == "function" then
            local ok, st = pcall(WeaponController.state)
            if ok and type(st) == "table" and type(st.slots) == "table" then
                for _, slotData in pairs(st.slots) do
                    ApplyCustomSkinToSlot(slotData)
                end
            end
        end
        if SkinState and SkinState.changed and type(SkinState.changed.Fire) == "function" then
            SkinState.changed:Fire(BuildUnlockedSkinState())
        end
    end)
end

-- Patch Controllers directly so .get() always returns our unlocked state
local function PatchClientControllers()
    if SkinState then
        Unfreeze(SkinState)
        SkinState.get = function()
            return BuildUnlockedSkinState()
        end
    end

    if BuddyView then
        Unfreeze(BuddyView)
        BuddyView.get = function()
            return BuildUnlockedBuddyState()
        end
        BuddyView.equip = function(weaponId, buddyId)
            if type(weaponId) == "string" and type(buddyId) == "string" then
                PersistentState.EquippedBuddies[weaponId] = buddyId
                SavePersistentState()
                DestroyActiveFirstPersonBuddy()
                SyncPlayerAndCharacterAttributes()
                if BuddyView.Changed and type(BuddyView.Changed.Fire) == "function" then
                    BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                end
            end
        end
        BuddyView.unequip = function(weaponId)
            if type(weaponId) == "string" then
                PersistentState.EquippedBuddies[weaponId] = nil
                SavePersistentState()
                DestroyActiveFirstPersonBuddy()
                SyncPlayerAndCharacterAttributes()
                if BuddyView.Changed and type(BuddyView.Changed.Fire) == "function" then
                    BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                end
            end
        end
    end

    if SprayController then
        Unfreeze(SprayController)
        SprayController.get = function()
            return BuildUnlockedSprayState()
        end
        local origWheelState = SprayController.wheelState
        if type(origWheelState) == "function" then
            SprayController.wheelState = function()
                local ws = origWheelState()
                if type(ws) == "table" then
                    ws.wheel = table.clone(PersistentState.SprayWheel)
                    ws.owned = table.clone(AllSpraysOwnedMap)
                end
                return ws
            end
        end
        SprayController.equip = function(slot, sprayId)
            local s = tonumber(slot)
            if s and s >= 1 and s <= 4 and type(sprayId) == "string" then
                PersistentState.SprayWheel[s] = sprayId
                SavePersistentState()
                if SprayController.Changed and type(SprayController.Changed.Fire) == "function" then
                    SprayController.Changed:Fire(BuildUnlockedSprayState())
                end
            end
        end
    end
end

PatchClientControllers()

-- ============================================================
-- 8. PUSH UNLOCKED STATES TO ALL REMOTE LISTENERS (REACT UI)
-- ============================================================
local function FireRemoteClientListeners(remoteName, payload)
    pcall(function()
        local rem = Remotes:FindFirstChild(remoteName)
        if not rem or not rem:IsA("RemoteEvent") then return end

        _G.YDX_FC_IS_SYNTHETIC = true
        if type(getconnections) == "function" then
            for _, conn in ipairs(getconnections(rem.OnClientEvent)) do
                if conn.Enabled ~= false then
                    if conn.Function then
                        pcall(conn.Function, payload)
                    elseif type(conn.Fire) == "function" then
                        task.spawn(pcall, conn.Fire, conn, payload)
                    end
                end
            end
        elseif type(firesignal) == "function" then
            pcall(firesignal, rem.OnClientEvent, payload)
        end
        _G.YDX_FC_IS_SYNTHETIC = false
    end)
end

local RosterRemoteNames = {
    "LobbyStateChanged",
    "ScoreboardChanged",
    "MatchStateChanged",
    "RankMatchSummary",
}

local function BroadcastPatchedRosterStates()
    for _, remName in ipairs(RosterRemoteNames) do
        if LatestRosterPayloads[remName] ~= nil then
            FireRemoteClientListeners(remName, BuildPatchedRosterState(remName, nil))
        end
    end
end

local function BroadcastAllUnlockedStates()
    SyncLocalProfileAttributesOnly()
    FireRemoteClientListeners("ShopState", BuildUnlockedShopState())
    FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
    FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
    FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
    FireRemoteClientListeners("SprayState", BuildUnlockedSprayState())
    FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
    FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())
    BroadcastPatchedRosterStates()

    if SkinState and SkinState.changed then
        pcall(function() SkinState.changed:Fire(BuildUnlockedSkinState()) end)
    end
    if BuddyView and BuddyView.Changed then
        pcall(function() BuddyView.Changed:Fire(BuildUnlockedBuddyState()) end)
    end
    if SprayController and SprayController.Changed then
        pcall(function() SprayController.Changed:Fire(BuildUnlockedSprayState()) end)
    end
    ForceRefreshInMatchWeapons()
end

-- Local 3D Spray Renderer (when casting an unlocked spray that the server thinks is locked)
local ActiveLocalSprayPart = nil
local function CastLocal3DSpray(slotIndex)
    pcall(function()
        if not Sprays or type(Sprays.get) ~= "function" then return end
        local slot = math.clamp(tonumber(slotIndex) or 1, 1, 4)
        local sprayId = PersistentState.SprayWheel[slot]
        if type(sprayId) ~= "string" then return end
        local sprayDef = Sprays.get(sprayId)
        if not sprayDef then return end

        local cam = workspace.CurrentCamera
        local char = LocalPlayer.Character
        if not cam or not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local head = char:FindFirstChild("Head")
        local origin = (head and head.Position) or (hrp and hrp.Position) or cam.CFrame.Position

        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { char, cam }
        rp.RespectCanCollide = true

        local maxRange = (SprayRules and SprayRules.MAX_RANGE_STUDS) or 22
        local hit = workspace:Raycast(origin, cam.CFrame.LookVector * maxRange, rp)
        if not hit then
            hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * maxRange, rp)
        end
        if not hit then return end

        -- Play spray paint via SprayPlaced remote listeners so the game's native renderer handles it!
        local placedPayload = {
            ownerId = LocalPlayer.UserId,
            sprayId = sprayId,
            position = hit.Position,
            normal = hit.Normal,
            size = Sprays.DECAL_SIZE or 4.2,
            lifetime = Sprays.LIFETIME or 25
        }
        FireRemoteClientListeners("SprayPlaced", placedPayload)
    end)
end

-- ============================================================
-- 9. HOOK INCOMING COSMETIC UI STATES & INTERCEPT COSMETIC REMOTES ONLY
--    (ZERO __namecall overhead, ZERO PlayerStateChanged interference!)
-- ============================================================
_G.YDX_FC_REMOTE_TRANSFORMERS = {
    ShopState = BuildUnlockedShopState,
    AgentMasteryState = BuildUnlockedMasteryState,
    SkinState = BuildUnlockedSkinState,
    BuddyState = function() return BuildUnlockedBuddyState() end,
    SprayState = function() return BuildUnlockedSprayState() end,
    PlayerCardState = function() return BuildUnlockedCardState() end,
    ProgressionState = BuildUnlockedProgressionState,
    LobbyStateChanged = MakeRosterTransformer("LobbyStateChanged"),
    ScoreboardChanged = MakeRosterTransformer("ScoreboardChanged"),
    MatchStateChanged = MakeRosterTransformer("MatchStateChanged"),
    RankMatchSummary = MakeRosterTransformer("RankMatchSummary"),
}
local RemoteTransformMap = _G.YDX_FC_REMOTE_TRANSFORMERS

for _, rem in ipairs(Remotes:GetChildren()) do
    if rem:IsA("RemoteEvent") then
        local rn = string.lower(rem.Name)
        if (string.find(rn, "variant") or string.find(rn, "chroma")) and string.find(rn, "state") and RemoteTransformMap[rem.Name] == nil then
            RemoteTransformMap[rem.Name] = BuildUnlockedSkinState
        end
    end
end

-- Wrap existing OnClientEvent connections ONLY on the 7 cosmetic UI remotes (NEVER touch PlayerStateChanged / gameplay remotes!)
_G.YDX_FC_WRAPPED_CONNS = _G.YDX_FC_WRAPPED_CONNS or setmetatable({}, { __mode = "k" })
local WrappedConnections = _G.YDX_FC_WRAPPED_CONNS

local function HookRemoteConnections(remoteName)
    pcall(function()
        local rem = Remotes:FindFirstChild(remoteName)
        if not rem or not rem:IsA("RemoteEvent") then return end
        if type(getconnections) ~= "function" then return end

        for _, conn in ipairs(getconnections(rem.OnClientEvent)) do
            local fn = conn.Function
            if fn and not WrappedConnections[fn] and conn.Enabled ~= false then
                WrappedConnections[fn] = true
                pcall(function()
                    conn:Disable()
                    local wrapperFn = function(payload, ...)
                        if _G.YDX_FC_IS_SYNTHETIC then
                            return fn(payload, ...)
                        end
                        local tFn = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                        local transformed = tFn and tFn(payload, ...) or payload
                        return fn(transformed, ...)
                    end
                    WrappedConnections[wrapperFn] = true
                    local newConn = rem.OnClientEvent:Connect(wrapperFn)
                    if newConn and type(getconnections) == "function" then
                        for _, c2 in ipairs(getconnections(rem.OnClientEvent)) do
                            if c2.Function and c2.Enabled ~= false then
                                WrappedConnections[c2.Function] = true
                            end
                        end
                    end
                end)
            end
        end
    end)
end

for remName in pairs(RemoteTransformMap) do
    HookRemoteConnections(remName)
end

-- Also patch TacticalUI.bridge.onRemote cleanly (using true original) so any newly mounted React UI gets unlocked states
if Bridge and type(Bridge.onRemote) == "function" then
    Unfreeze(Bridge)
    local origOnRemote = GetOrigFn(Bridge, "onRemote")
    Bridge.onRemote = function(remoteName, callback)
        local transformFn = RemoteTransformMap[remoteName]
        if transformFn and type(callback) == "function" then
            local wrapped = function(payload, ...)
                if not _G.YDX_FC_IS_SYNTHETIC then
                    local tFn = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                    if tFn then
                        payload = tFn(payload, ...)
                    end
                end
                return callback(payload, ...)
            end
            WrappedConnections[wrapped] = true
            local conn = origOnRemote(remoteName, wrapped)
            task.defer(function()
                local tFn = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                local initial = tFn and tFn(nil) or transformFn(nil)
                if initial ~= nil then
                    pcall(callback, initial)
                end
            end)
            return conn
        end
        return origOnRemote(remoteName, callback)
    end
end

-- Helper to bind RemoteEvent handlers via lightweight Lua accessor proxies (Net.event / TacticalUI.bridge.remote)
-- ZERO __namecall metamethod hook on game, ZERO RemoteEvent.FireServer C-hook, ZERO PlayerStateChanged interference!
if _G.YDX_FC_REMOTE_HANDLERS then
    table.clear(_G.YDX_FC_REMOTE_HANDLERS)
end
_G.YDX_FC_REMOTE_HANDLERS_BY_NAME = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME or {}
table.clear(_G.YDX_FC_REMOTE_HANDLERS_BY_NAME)
local RemoteHandlersByName = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME

local function RegisterCosmeticHandler(remoteName, fn)
    RemoteHandlersByName[remoteName] = fn
end

local function IsKnownWeaponId(id)
    if type(id) ~= "string" then return false end
    if StandardSkinByWeapon[id] ~= nil then return true end
    if SkinCatalog and type(SkinCatalog.byWeapon) == "table" and SkinCatalog.byWeapon[id] ~= nil then return true end
    return PersistentState.EquippedSkins[id] ~= nil
end

local function CommitSkinAndVariantSelection(weaponId, skinId, variantId, hasExplicitVariant)
    if type(skinId) == "string" and VariantParentById[skinId] and not AllSkinById[skinId] then
        local info = VariantParentById[skinId]
        variantId = skinId
        hasExplicitVariant = true
        skinId = info.skinId
        weaponId = weaponId or info.weaponId
    end
    if type(skinId) == "string" and AllSkinById[skinId] and not weaponId then
        weaponId = AllSkinById[skinId].weaponId
    end
    if type(weaponId) == "string" and (not skinId or skinId == "") then
        skinId = PersistentState.EquippedSkins[weaponId]
    end

    if type(weaponId) == "string" and type(skinId) == "string" and skinId ~= "" then
        PersistentState.EquippedSkins[weaponId] = skinId
    end

    if hasExplicitVariant then
        if type(skinId) == "string" and skinId ~= "" then
            PersistentState.EquippedVariantsBySkin[skinId] = variantId
        end
        if type(weaponId) == "string" and weaponId ~= "" then
            PersistentState.EquippedVariantsByWeapon[weaponId] = variantId
        end
    elseif type(skinId) == "string" and skinId ~= "" and type(weaponId) == "string" then
        -- Switching skin with no explicit variant arg: sync weapon variant to that skin's saved variant (or nil)
        PersistentState.EquippedVariantsByWeapon[weaponId] = PersistentState.EquippedVariantsBySkin[skinId]
    end

    SavePersistentState()
    if type(weaponId) == "string" and type(skinId) == "string" then
        PreloadSkinAnimations(weaponId, skinId)
    end
    task.defer(function()
        FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
        ForceRefreshInMatchWeapons()
    end)
end

local function HandleSkinAction(...)
    local argc = select("#", ...)
    local a1, a2, a3, a4 = ...

    if type(a1) == "table" then
        local op = string.lower(tostring(a1.op or a1.action or a1.type or ""))
        if op == "sync" then
            task.defer(function()
                FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
                ForceRefreshInMatchWeapons()
            end)
            return false
        end
        local wId = a1.weaponId or a1.weapon
        local sId = a1.skinId or a1.skin
        local vId = a1.variantId or a1.variant or a1.chromaId or a1.chroma or a1.colorId or a1.color or a1.styleId or a1.style
        local hasVar = (a1.variantId ~= nil or a1.variant ~= nil or a1.chromaId ~= nil or a1.chroma ~= nil or a1.colorId ~= nil or a1.color ~= nil or a1.styleId ~= nil or a1.style ~= nil)
        CommitSkinAndVariantSelection(wId, sId, vId, hasVar)
        return true
    end

    if type(a1) == "string" then
        local act = string.lower(a1)
        if act == "sync" then
            task.defer(function()
                FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
                ForceRefreshInMatchWeapons()
            end)
            return false
        elseif act == "equip" or act == "retry" then
            if type(a2) == "string" and type(a3) == "string" then
                CommitSkinAndVariantSelection(a2, a3, a4, argc >= 4)
                return true
            end
        elseif string.find(act, "variant") or string.find(act, "chroma") or string.find(act, "color") or string.find(act, "style") then
            local wId, sId, vId = nil, nil, nil
            for idx = 2, argc do
                local val = select(idx, ...)
                if type(val) == "string" and AllSkinById[val] and not sId then
                    sId = val
                    wId = wId or AllSkinById[val].weaponId
                elseif type(val) == "string" and IsKnownWeaponId(val) and not wId then
                    wId = val
                elseif val ~= nil and vId == nil then
                    vId = val
                end
            end
            CommitSkinAndVariantSelection(wId, sId, vId, true)
            return true
        end
    end

    return false
end

RegisterCosmeticHandler("SkinAction", HandleSkinAction)
for _, rem in ipairs(Remotes:GetChildren()) do
    if rem:IsA("RemoteEvent") then
        local rn = string.lower(rem.Name)
        if (string.find(rn, "variant") or string.find(rn, "chroma")) and string.find(rn, "action") then
            RemoteHandlersByName[rem.Name] = HandleSkinAction
        end
    end
end

RegisterCosmeticHandler("BuddyAction", function(data)
    if type(data) == "table" then
        if data.op == "equip" and type(data.weaponId) == "string" and type(data.buddyId) == "string" then
            PersistentState.EquippedBuddies[data.weaponId] = data.buddyId
            SavePersistentState()
            DestroyActiveFirstPersonBuddy()
            task.defer(function()
                SyncPlayerAndCharacterAttributes()
                FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
                if BuddyView and BuddyView.Changed then
                    BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                end
            end)
            return true
        elseif data.op == "unequip" and type(data.weaponId) == "string" then
            PersistentState.EquippedBuddies[data.weaponId] = nil
            SavePersistentState()
            DestroyActiveFirstPersonBuddy()
            task.defer(function()
                SyncPlayerAndCharacterAttributes()
                FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
                if BuddyView and BuddyView.Changed then
                    BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                end
            end)
            return true
        end
    end
    return false
end)

RegisterCosmeticHandler("SprayAction", function(data)
    if type(data) == "table" then
        if data.op == "equip" and tonumber(data.slot) and type(data.sprayId) == "string" then
            local s = math.clamp(math.floor(tonumber(data.slot)), 1, 4)
            PersistentState.SprayWheel[s] = data.sprayId
            SavePersistentState()
            task.defer(function()
                FireRemoteClientListeners("SprayState", BuildUnlockedSprayState())
                if SprayController and SprayController.Changed then
                    SprayController.Changed:Fire(BuildUnlockedSprayState())
                end
            end)
            return true
        elseif data.op == "cast" then
            task.defer(CastLocal3DSpray, data.slot)
        end
    end
    return false
end)

RegisterCosmeticHandler("PlayerCardAction", function(action, cardId)
    if (action == "Equip" or action == "Retry") and type(cardId) == "string" then
        PersistentState.EquippedCardId = cardId
        SavePersistentState()
        task.defer(function()
            SyncLocalProfileAttributesOnly()
            FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
            BroadcastPatchedRosterStates()
        end)
        return true
    elseif action == "Sync" then
        task.defer(function()
            SyncLocalProfileAttributesOnly()
            FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
            BroadcastPatchedRosterStates()
        end)
    end
    return false
end)

RegisterCosmeticHandler("TitleAction", function(action, titleId)
    if action == "Equip" and type(titleId) == "string" then
        PersistentState.EquippedTitleId = titleId
        SavePersistentState()
        task.defer(function()
            SyncLocalProfileAttributesOnly()
            FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())
            BroadcastPatchedRosterStates()
        end)
        return true
    end
    return false
end)

RegisterCosmeticHandler("AgentMasteryAction", function(data)
    if type(data) == "table" then
        if data.op == "equipId" and type(data.agentId) == "string" and type(data.kind) == "string" then
            local pref = GetAgentPref(data.agentId)
            if data.kind == "background" then
                pref.background = tostring(data.value or "lore")
            elseif data.kind == "pose" then
                pref.pose = tostring(data.value or "mastery1")
            elseif data.kind == "border" then
                pref.border = tonumber(data.value) or 4
            elseif data.kind == "title" then
                pref.title = tostring(data.value or "")
                if pref.title ~= "" then
                    PersistentState.EquippedTitleId = pref.title
                    LocalPlayer:SetAttribute("TitleId", pref.title)
                end
            elseif data.kind == "tracker" then
                local slot = tonumber(data.slot) or 1
                if type(pref.trackers) ~= "table" then
                    pref.trackers = { "kills", "acs", "hsRate" }
                end
                pref.trackers[slot] = tostring(data.value or "")
            end
            SavePersistentState()
            task.defer(function()
                SyncLocalProfileAttributesOnly()
                FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
                FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())
                BroadcastPatchedRosterStates()
            end)
            return true
        elseif data.op == "sync" or data.op == "buyStage" or data.op == "buyContractTier" or data.op == "markRead" then
            task.defer(function()
                SyncLocalProfileAttributesOnly()
                FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
                BroadcastPatchedRosterStates()
            end)
            if data.op ~= "sync" then
                return true
            end
        end
    end
    return false
end)

RegisterCosmeticHandler("ShopAction", function(action, targetId)
    if action == "EquipBundle" and type(targetId) == "string" then
        if ShopCatalog and type(ShopCatalog.bundleById) == "function" then
            local bundle = ShopCatalog.bundleById(targetId)
            if type(bundle) == "table" then
                if type(bundle.skinIds) == "table" then
                    for _, sId in ipairs(bundle.skinIds) do
                        local skinDef = AllSkinById[sId]
                        if skinDef and type(skinDef.weaponId) == "string" then
                            PersistentState.EquippedSkins[skinDef.weaponId] = sId
                        end
                    end
                end
                if type(bundle.cardId) == "string" then
                    PersistentState.EquippedCardId = bundle.cardId
                    LocalPlayer:SetAttribute("PlayerCardId", bundle.cardId)
                end
                if type(bundle.titleId) == "string" then
                    PersistentState.EquippedTitleId = bundle.titleId
                    LocalPlayer:SetAttribute("TitleId", bundle.titleId)
                end
                SavePersistentState()
            end
        end
        task.defer(BroadcastAllUnlockedStates)
        return true
    elseif action == "Sync" or action == "Retry" then
        task.defer(BroadcastAllUnlockedStates)
    elseif action == "UnlockAgent" or action == "RentAgent" or action == "BuyBundleGems" or action == "BuyDailySkin" or action == "BuyDailyCard" then
        task.defer(BroadcastAllUnlockedStates)
        return true
    end
    return false
end)

-- ============================================================
-- 10. COMBAT: SILENT AIM (FOV + WALL CHECK), THIRD PERSON [V] & HUD
-- ============================================================
local Connections = {}

local function AttachLocalProfileAttrGuards()
    if not LocalPlayer then return end
    local watchedAttrs = { "PlayerCardId", "TitleId" }
    for attrName in pairs(PROFILE_ATTR_DEFAULTS) do
        table.insert(watchedAttrs, attrName)
    end
    for _, attrName in ipairs(watchedAttrs) do
        table.insert(Connections, LocalPlayer:GetAttributeChangedSignal(attrName):Connect(function()
            if SyncingProfileAttrs then return end
            local desired = GetDesiredProfileAttributeValue(attrName)
            if desired ~= nil and LocalPlayer:GetAttribute(attrName) ~= desired then
                task.defer(SyncLocalProfileAttributesOnly)
            end
        end))
    end
end
AttachLocalProfileAttrGuards()
SyncLocalProfileAttributesOnly()

-- Sync skins/attributes cleanly ONLY on spawn (never spam RenderStepped or block weapon switching!)
table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.25)
    SyncPlayerAndCharacterAttributes()
    ForceRefreshInMatchWeapons()
end))

local ThirdPersonBindName = "YDX_FC_ThirdPersonCam"
local CombatConfig = PersistentState.Combat
local SetThirdPerson
local CollectTargetPoints, IsTargetVisible, GetEnemyModels, GetBestSilentAimTarget, SolveNoSpreadRecoilDir, GetCrosshairTargetPoint
do
local rpCombat = RaycastParams.new()
rpCombat.FilterType = Enum.RaycastFilterType.Exclude
rpCombat.RespectCanCollide = true

local function GetEnemyTeamName()
    return LocalPlayer.Team and LocalPlayer.Team.Name or nil
end

local function ExtractBoxCenter(box)
    if type(box) == "table" then
        if typeof(box.cframe) == "CFrame" then return box.cframe.Position end
        if typeof(box.CFrame) == "CFrame" then return box.CFrame.Position end
        if typeof(box.cf) == "CFrame" then return box.cf.Position end
        if typeof(box.position) == "Vector3" then return box.position end
        if typeof(box.Position) == "Vector3" then return box.Position end
        if typeof(box.center) == "Vector3" then return box.center end
    end
    return nil
end

CollectTargetPoints = function(model, hrp, wantBone)
    local headPos, chestPos, bodyPos = nil, nil, hrp.Position
    if Hitbox and type(Hitbox.boxes) == "function" and HitboxConfig then
        local ok, boxes = pcall(function()
            local rig = (workspace:GetAttribute("HitboxRig") == "Vane") and HitboxConfig or (HitboxConfig.Slim or HitboxConfig)
            return Hitbox.boxes(hrp.CFrame, model:GetAttribute("Crouching") == true, rig)
        end)
        if ok and type(boxes) == "table" then
            for k, box in pairs(boxes) do
                local zName = ""
                if type(k) == "string" then
                    zName = string.lower(k)
                elseif type(box) == "table" then
                    zName = string.lower(tostring(box.zone or box.name or box.part or ""))
                end
                local pos = ExtractBoxCenter(box)
                if pos then
                    if string.find(zName, "head") then
                        headPos = headPos or pos
                    elseif string.find(zName, "upper") or string.find(zName, "chest") or string.find(zName, "torso") or string.find(zName, "body") then
                        chestPos = chestPos or pos
                    end
                end
            end
        end
    end

    if not headPos then
        local h = model:FindFirstChild("Head")
        headPos = (h and h:IsA("BasePart") and h.Position) or (hrp.Position + Vector3.new(0, 1.5, 0))
    end
    if not chestPos then
        local ut = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
        chestPos = (ut and ut:IsA("BasePart") and ut.Position) or (hrp.Position + Vector3.new(0, 0.35, 0))
    end

    if wantBone == "Head" then
        return { headPos }
    elseif wantBone == "Body" then
        return { chestPos, bodyPos }
    end
    return { headPos, chestPos, bodyPos }
end

local function IsRayClear(originPos, targetPos, targetModel, ignoreList)
    local delta = targetPos - originPos
    if delta.Magnitude < 0.1 then return true end
    local skip = table.clone(ignoreList)
    for _ = 1, 4 do
        rpCombat.FilterDescendantsInstances = skip
        local hit = workspace:Raycast(originPos, delta, rpCombat)
        if not hit then return true end
        local inst = hit.Instance
        if not inst then return true end
        if targetModel and inst:IsDescendantOf(targetModel) then return true end
        if inst.Transparency >= 0.85 or inst.CanCollide == false then
            table.insert(skip, inst)
        else
            return false
        end
    end
    return false
end

IsTargetVisible = function(originPos, targetPos, targetModel, ignoreList)
    if not CombatConfig.WallCheck and not (CombatConfig.SilentAimEnabled and CombatConfig.RageMode) then
        return IsRayClear(originPos, targetPos, targetModel, ignoreList)
    end
    return IsRayClear(originPos, targetPos, targetModel, ignoreList)
end

GetEnemyModels = function()
    local myChar = LocalPlayer.Character
    local myTeam = LocalPlayer.Team
    local myTeamName = GetEnemyTeamName()
    local candidates = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character ~= myChar and (myTeam == nil or plr.Team ~= myTeam) then
            table.insert(candidates, { model = plr.Character, name = plr.DisplayName or plr.Name })
        end
    end
    local dummies = workspace:FindFirstChild("Dummies")
    if dummies then
        for _, d in ipairs(dummies:GetChildren()) do
            if d:IsA("Model") and d:GetAttribute("Side") ~= myTeamName then
                table.insert(candidates, { model = d, name = d.Name })
            end
        end
    end
    return candidates
end

local function LeadPosition(hrp, pos)
    if not CombatConfig.TargetLead then return pos end
    local lead = 0.1
    pcall(function()
        local ping = LocalPlayer:GetNetworkPing()
        if type(ping) == "number" and ping > 0 then
            lead = math.clamp(ping * 0.5, 0.015, 0.25)
        end
    end)
    local vel = hrp.AssemblyLinearVelocity
    local speed = vel.Magnitude
    if speed > 1 then
        if speed > 80 then vel = vel.Unit * 80 end
        return pos + vel * lead
    end
    return pos
end

GetBestSilentAimTarget = function(originPos, preferBody)
    local cam = workspace.CurrentCamera
    if not cam then return nil, nil, false end
    local vp = cam.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local myChar = LocalPlayer.Character
    local ignoreList = { cam }
    if myChar then table.insert(ignoreList, myChar) end

    local bestVisDist = CombatConfig.FovRadius
    local bestVisPos, bestVisModel = nil, nil

    local rageActive = CombatConfig.SilentAimEnabled and CombatConfig.RageMode == true
    local allowHidden = rageActive or (not CombatConfig.WallCheck)
    local bestHiddenDist = CombatConfig.FovRadius
    local bestHiddenPos, bestHiddenModel = nil, nil

    local visOrigin = originPos or cam.CFrame.Position

    for _, entry in ipairs(GetEnemyModels()) do
        local model = entry.model
        local hum = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and hrp then
            local points = CollectTargetPoints(model, hrp, CombatConfig.AimBone)
            if preferBody and CombatConfig.AimBone == "Smart" and #points > 1 then
                local chest = table.remove(points, 2)
                table.insert(points, 1, chest)
            end
            for _, rawPos in ipairs(points) do
                local aimPos = LeadPosition(hrp, rawPos)
                local sp = cam:WorldToViewportPoint(aimPos)
                if sp.Z > 0.1 then
                    local screenDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if screenDist <= CombatConfig.FovRadius then
                        if IsRayClear(visOrigin, aimPos, model, ignoreList) then
                            if screenDist < bestVisDist then
                                bestVisDist = screenDist
                                bestVisPos = aimPos
                                bestVisModel = model
                            end
                            break
                        elseif allowHidden and screenDist < bestHiddenDist then
                            bestHiddenDist = screenDist
                            bestHiddenPos = aimPos
                            bestHiddenModel = model
                            break
                        end
                    end
                end
            end
        end
    end
    if bestVisPos then
        return bestVisPos, bestVisModel, true
    end
    if bestHiddenPos then
        return bestHiddenPos, bestHiddenModel, false
    end
    return nil, nil, false
end

local function RotateVectorToward(vec, fromDir, toDir)
    local axis = fromDir:Cross(toDir)
    local sinA = axis.Magnitude
    local cosA = math.clamp(fromDir:Dot(toDir), -1, 1)
    if sinA < 1e-6 then
        if cosA < 0 then
            local ortho = math.abs(fromDir.Y) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)
            return CFrame.fromAxisAngle(fromDir:Cross(ortho).Unit, math.pi):VectorToWorldSpace(vec)
        end
        return vec
    end
    local angle = math.atan2(sinA, cosA)
    return CFrame.fromAxisAngle(axis / sinA, angle):VectorToWorldSpace(vec)
end

SolveNoSpreadRecoilDir = function(desiredDir, payload)
    if not CombatConfig.NoSpreadRecoil then return desiredDir end
    if not (Spread and Recoil and ShotDirection and LastPredictInfo and (os.clock() - LastPredictInfo.at) < 0.2) then
        return desiredDir
    end
    local pred = LastPredictInfo
    local char = LocalPlayer.Character
    if not char or type(pred.res) ~= "table" then return desiredDir end

    local ok, solved = pcall(function()
        local wDef = pred.weaponDef
        if not wDef and WeaponConfig and type(WeaponConfig.get) == "function" and type(payload.weaponId) == "string" then
            wDef = WeaponConfig.get(payload.weaponId)
            if wDef and WeaponModifiers and type(WeaponModifiers.forCharacter) == "function" then
                wDef = WeaponModifiers.forCharacter(wDef, char)
            end
        end
        if type(wDef) ~= "table" then return desiredDir end

        local isAlt = pred.isAlt == true or payload.alt == true
        local isAiming = pred.isAiming == true or payload.aiming == true
        local altDef = isAlt and wDef.altFire or nil
        local moveSpeed = tonumber(payload.moveSpeed) or 0
        local grounded = payload.grounded ~= false
        local walking = (moveSpeed > 0.05) and (char:GetAttribute("Walking") == true) or false
        local crouching = char:GetAttribute("Crouching") == true
        local sliding = false
        if moveSpeed > 0.05 and AbilityStatus and type(AbilityStatus.fromCharacter) == "function" and type(AbilityStatus.sliding) == "function" then
            local okS, sRes = pcall(function()
                return AbilityStatus.sliding(AbilityStatus.fromCharacter(char), workspace:GetServerTimeNow())
            end)
            if okS then sliding = sRes == true end
        end
        local ropeSpeed = (moveSpeed > 0.05 and char:GetAttribute("OnRope") ~= nil) and moveSpeed or nil

        local bandName = "Still"
        if not isAlt and moveSpeed > 0.05 and type(Spread.band) == "function" then
            bandName = Spread.band(moveSpeed, grounded, walking, sliding, ropeSpeed)
        elseif not grounded and type(Spread.band) == "function" then
            bandName = Spread.band(moveSpeed, grounded, walking, sliding, ropeSpeed)
        end
        local stats = Spread.statsFor(wDef, altDef, isAiming)
        local totalErrFn = OrigSpreadTotalError or Spread.totalError
        local recOffFn = OrigRecoilOffset or Recoil.offset
        local sx, sy = totalErrFn(stats, bandName, crouching, pred.res.bloom or 0)
        local rPitch, rYaw = recOffFn(wDef.recoil, pred.res.stability or 0, pred.seed or 0, pred.res.burstStart or 0)
        local pellets = (altDef and altDef.pellets) or wDef.pellets or 1
        local shotIdx = pred.res.shotIndex or 0
        local computeFn = OrigShotDirectionCompute or ShotDirection.compute

        local cand = desiredDir.Unit
        for _ = 1, 3 do
            local dirs = computeFn(cand, rPitch, rYaw, sx, sy, pellets, pred.seed or 0, shotIdx)
            local out = type(dirs) == "table" and dirs[1]
            if typeof(out) ~= "Vector3" then break end
            out = out.Unit
            if out:Dot(desiredDir) >= 0.999999 then
                break
            end
            cand = RotateVectorToward(cand, out, desiredDir).Unit
        end
        return cand
    end)
    if ok and typeof(solved) == "Vector3" and solved.Magnitude > 0.5 then
        return solved.Unit
    end
    return desiredDir
end

GetCrosshairTargetPoint = function(cam, char, headPos)
    local camPos = cam.CFrame.Position
    local camLook = cam.CFrame.LookVector
    local forwardStart = math.max(0, (headPos - camPos):Dot(camLook) + 0.5)
    local rayStart = camPos + camLook * forwardStart
    rpCombat.FilterDescendantsInstances = { char, cam }
    local hit = workspace:Raycast(rayStart, camLook * 1000, rpCombat)
    if hit then
        return hit.Position
    end
    return camPos + camLook * 500
end
end

local RageCtrl = {}
do
    local RageActive = false
    local RageReturnCFrame = nil
    local RageTargetModel = nil
    local RageTargetHrp = nil
    local RageTargetHum = nil
    local RageLastFireAt = 0
    local RageLastStepAt = os.clock()
    local rpRage = RaycastParams.new()
    rpRage.FilterType = Enum.RaycastFilterType.Exclude
    rpRage.RespectCanCollide = true

    local function ComputeBehindEnemyCFrame(targetModel, targetHrp, myChar, myHum, cam)
        local enemyPos = targetHrp.Position
        local rawLook = targetHrp.CFrame.LookVector
        local flatLook = Vector3.new(rawLook.X, 0, rawLook.Z)
        if flatLook.Magnitude < 1e-4 then
            flatLook = Vector3.new(0, 0, -1)
        else
            flatLook = flatLook.Unit
        end

        local desiredDist = 3.6
        rpRage.FilterDescendantsInstances = { myChar, targetModel, cam }

        -- Try direct behind first, then slight shoulder-arc angles if wall is immediately behind target
        local angleOffsets = { 0, 0.55, -0.55, 1.1, -1.1 }
        local chosenPos = nil
        for _, ang in ipairs(angleOffsets) do
            local dir = (CFrame.Angles(0, ang, 0):VectorToWorldSpace(-flatLook)).Unit
            local wallHit = workspace:Raycast(enemyPos, dir * (desiredDist + 0.9), rpRage)
            if not wallHit or wallHit.Distance >= 2.1 then
                local dist = wallHit and math.max(1.8, wallHit.Distance - 0.85) or desiredDist
                chosenPos = enemyPos + dir * dist
                break
            end
        end

        local isGroundedPos = false
        if not chosenPos then
            -- Boxed tightly against walls on all back arcs: hover cleanly just above & behind shoulders
            local backDir = -flatLook
            chosenPos = enemyPos + backDir * 1.45 + Vector3.new(0, 2.2, 0)
        else
            -- Snap cleanly onto real floor below target when within normal height so FloorMaterial stays grounded
            local floorHit = workspace:Raycast(chosenPos + Vector3.new(0, 1.5, 0), Vector3.new(0, -6.5, 0), rpRage)
            if floorHit and floorHit.Normal.Y > 0.5 then
                local standHeight = math.clamp((myHum and myHum.HipHeight or 2.0) + 1.0, 2.2, 3.6)
                local headClear = workspace:Raycast(floorHit.Position + Vector3.new(0, 0.4, 0), Vector3.new(0, 4.6, 0), rpRage)
                if not headClear or headClear.Distance >= 4.2 then
                    chosenPos = Vector3.new(chosenPos.X, floorHit.Position.Y + standHeight, chosenPos.Z)
                    isGroundedPos = true
                end
            end
            if not isGroundedPos then
                chosenPos = chosenPos + Vector3.new(0, 0.35, 0)
            end
        end

        local lookAtPt = Vector3.new(enemyPos.X, chosenPos.Y, enemyPos.Z)
        return CFrame.lookAt(chosenPos, lookAtPt), isGroundedPos
    end

    local function ApplyRageHoverBehind(dt)
        if not RageActive or not RageTargetModel or not RageTargetHrp or not RageTargetHrp.Parent then return false end
        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local cam = workspace.CurrentCamera
        if not myChar or not myHrp or not myHum or myHum.Health <= 0 or not cam then return false end

        local behindCF, isGroundedPos = ComputeBehindEnemyCFrame(RageTargetModel, RageTargetHrp, myChar, myHum, cam)
        local curPos = myHrp.Position
        local targetPos = behindCF.Position
        local deltaVec = targetPos - curPos
        local deltaDist = deltaVec.Magnitude

        -- Smooth orbital curve when tracking close-range enemy turns without clipping through enemy torso
        local finalCF = behindCF
        if dt and deltaDist > 0.15 and deltaDist <= 10.5 then
            local enemyPos = RageTargetHrp.Position
            local alpha = 1 - math.exp(-dt * 28)
            local lerpedPos = curPos:Lerp(targetPos, alpha)
            local toEnemy = Vector3.new(lerpedPos.X - enemyPos.X, 0, lerpedPos.Z - enemyPos.Z)
            if toEnemy.Magnitude < 2.2 and toEnemy.Magnitude > 1e-3 then
                local pushOut = toEnemy.Unit * 2.4
                lerpedPos = Vector3.new(enemyPos.X + pushOut.X, lerpedPos.Y, enemyPos.Z + pushOut.Z)
            end
            rpRage.FilterDescendantsInstances = { myChar, RageTargetModel, cam }
            local clipCheck = workspace:Raycast(curPos, lerpedPos - curPos, rpRage)
            if not clipCheck then
                finalCF = CFrame.lookAt(lerpedPos, Vector3.new(enemyPos.X, lerpedPos.Y, enemyPos.Z))
            end
        end

        -- Match target horizontal momentum and avoid suspicious frozen (0,0,0) air velocity
        local tVel = RageTargetHrp.AssemblyLinearVelocity
        local matchHoriz = Vector3.new(tVel.X, 0, tVel.Z)
        local maxMatch = math.max(16, myHum.WalkSpeed * 1.15)
        if matchHoriz.Magnitude > maxMatch then
            matchHoriz = matchHoriz.Unit * maxMatch
        end
        local velY = isGroundedPos and math.clamp(tVel.Y, -2, 2) or (-1.6 - math.abs(math.sin(os.clock() * 8)) * 1.6)

        myHrp.AssemblyLinearVelocity = Vector3.new(matchHoriz.X, velY, matchHoriz.Z)
        myHrp.AssemblyAngularVelocity = Vector3.zero
        myChar:PivotTo(finalCF)
        return true
    end

    function RageCtrl.End(shouldTeleportBack)
        local retCF = RageReturnCFrame
        RageActive = false
        RageTargetModel = nil
        RageTargetHrp = nil
        RageTargetHum = nil
        RageReturnCFrame = nil

        if shouldTeleportBack and retCF then
            local myChar = LocalPlayer.Character
            local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
            local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
            if myChar and myHrp and myHum and myHum.Health > 0 then
                pcall(function()
                    myHum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    myHum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                end)
                myHrp.AssemblyLinearVelocity = Vector3.new(0, -0.5, 0)
                myHrp.AssemblyAngularVelocity = Vector3.zero
                myChar:PivotTo(retCF)
                pcall(function()
                    if myHum:GetState() == Enum.HumanoidStateType.Freefall then
                        myHum:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end
        end
    end

    function RageCtrl.BeginOrKeep(targetModel)
        if not (CombatConfig.SilentAimEnabled and CombatConfig.RageMode) then return false end
        if not targetModel or not targetModel.Parent then return false end
        local myChar = LocalPlayer.Character
        local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        local tHrp = targetModel:FindFirstChild("HumanoidRootPart")
        local tHum = targetModel:FindFirstChildOfClass("Humanoid")
        if not myChar or not myHrp or not myHum or myHum.Health <= 0 or not tHrp or not tHum or tHum.Health <= 0 then
            return false
        end

        if not RageActive then
            RageReturnCFrame = myHrp.CFrame
        end
        RageActive = true
        RageTargetModel = targetModel
        RageTargetHrp = tHrp
        RageTargetHum = tHum
        RageLastFireAt = os.clock()
        RageLastStepAt = os.clock()
        ApplyRageHoverBehind(nil)
        return true
    end

    function RageCtrl.GetLockedTarget()
        if RageActive and RageTargetModel and RageTargetModel.Parent
            and RageTargetHum and RageTargetHum.Health > 0 and RageTargetHrp and RageTargetHrp.Parent then
            return RageTargetModel, RageTargetHrp
        end
        return nil, nil
    end

    function RageCtrl.Step(dt)
        if not RageActive then return end
        local nowT = os.clock()
        local stepDt = math.clamp(dt or (nowT - RageLastStepAt), 0.004, 0.05)
        RageLastStepAt = nowT

        if not (CombatConfig.SilentAimEnabled and CombatConfig.RageMode) then
            RageCtrl.End(true)
            return
        end
        local myChar = LocalPlayer.Character
        local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
        if not myChar or not myHum or myHum.Health <= 0 then
            RageCtrl.End(false)
            return
        end
        if not RageTargetModel or not RageTargetModel.Parent
            or not RageTargetHrp or not RageTargetHrp.Parent
            or not RageTargetHum or RageTargetHum.Health <= 0 then
            RageCtrl.End(true)
            return
        end

        local mouseHeld = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        local tapGrace = (nowT - RageLastFireAt) < 0.16
        if not mouseHeld and not tapGrace then
            RageCtrl.End(true)
            return
        end

        ApplyRageHoverBehind(stepDt)
    end
end

RemoteHandlersByName["Fire"] = function(payload, ...)
    if type(payload) ~= "table" then return false end
    if not CombatConfig.SilentAimEnabled and not CombatConfig.NoSpreadRecoil and not ThirdPersonEnabled then
        return false
    end

    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not cam or not char then return false end

    local head = char:FindFirstChild("Head")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local headPos = (head and head.Position) or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0)))

    local shotOrigin = ThirdPersonEnabled and headPos or (typeof(payload.origin) == "Vector3" and payload.origin or headPos)
    if not shotOrigin then return false end
    if ThirdPersonEnabled and headPos then
        payload.origin = headPos
    end

    local rageActiveCfg = CombatConfig.SilentAimEnabled and CombatConfig.RageMode == true
    if CombatConfig.NoSpreadRecoil or rageActiveCfg then
        payload.moveSpeed = 0
        payload.grounded = true
    end

    if CombatConfig.SilentAimEnabled then
        local aimPos, aimModel = nil, nil
        local lockedModel, lockedHrp = nil, nil
        if rageActiveCfg then
            lockedModel, lockedHrp = RageCtrl.GetLockedTarget()
        end
        if lockedModel and lockedHrp then
            aimModel = lockedModel
            local pts = CollectTargetPoints(lockedModel, lockedHrp, CombatConfig.AimBone)
            aimPos = pts[1] or lockedHrp.Position
        else
            local preferBody = false
            if WeaponConfig and type(WeaponConfig.get) == "function" and type(payload.weaponId) == "string" then
                local wDefNow = WeaponConfig.get(payload.weaponId)
                if wDefNow then
                    local altDefNow = payload.alt and wDefNow.altFire or nil
                    preferBody = ((altDefNow and altDefNow.pellets) or wDefNow.pellets or 1) > 1
                end
            end
            aimPos, aimModel = GetBestSilentAimTarget(shotOrigin, preferBody)
        end

        if aimPos then
            local activeOrigin = shotOrigin
            if rageActiveCfg and aimModel and RageCtrl.BeginOrKeep(aimModel) then
                local newHead = char:FindFirstChild("Head")
                local newHrp = char:FindFirstChild("HumanoidRootPart")
                local warpedHead = (newHead and newHead.Position) or (newHrp and (newHrp.Position + Vector3.new(0, 1.5, 0)))
                if warpedHead then
                    local pts = CollectTargetPoints(aimModel, aimModel:FindFirstChild("HumanoidRootPart") or hrp, CombatConfig.AimBone)
                    aimPos = pts[1] or aimPos
                    activeOrigin = warpedHead
                    payload.origin = warpedHead
                end
            end
            if (aimPos - activeOrigin).Magnitude > 0.05 then
                local desiredDir = (aimPos - activeOrigin).Unit
                -- Silent aim aponta direto para o alvo (com lead). Nao aplica
                -- SolveNoSpreadRecoilDir aqui porque LastPredictInfo expira em 0.2s
                -- e pode distorcer a direcao, fazendo o tiro errar o alvo.
                payload.aimDir = desiredDir
                return false
            end
        end
    end

    if ThirdPersonEnabled and headPos then
        local targetPt = GetCrosshairTargetPoint(cam, char, headPos)
        if (targetPt - headPos).Magnitude > 0.05 then
            payload.aimDir = SolveNoSpreadRecoilDir((targetPt - headPos).Unit, payload)
            return false
        end
    end

    if CombatConfig.NoSpreadRecoil and typeof(payload.aimDir) == "Vector3" and payload.aimDir.Magnitude > 0.05 then
        payload.aimDir = SolveNoSpreadRecoilDir(payload.aimDir.Unit, payload)
    end
    return false
end

RemoteHandlersByName["Melee"] = function(payload, ...)
    if type(payload) ~= "table" then return false end
    if not CombatConfig.SilentAimEnabled and not ThirdPersonEnabled then
        return false
    end

    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not cam or not char then return false end
    local head = char:FindFirstChild("Head")
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local headPos = (head and head.Position) or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0)))
    if not headPos then return false end

    if CombatConfig.SilentAimEnabled then
        local aimPos = GetBestSilentAimTarget(headPos)
        if aimPos and (aimPos - headPos).Magnitude <= 16 and (aimPos - headPos).Magnitude > 0.05 then
            payload.aimDir = (aimPos - headPos).Unit
            return false
        end
    end

    if ThirdPersonEnabled then
        local targetPt = GetCrosshairTargetPoint(cam, char, headPos)
        if (targetPt - headPos).Magnitude > 0.05 then
            payload.aimDir = (targetPt - headPos).Unit
        end
    end
    return false
end

-- Install lightweight Lua proxy wrappers on Net.event / Bridge.remote / Bridge.optionalRemote (ZERO __namecall!)
_G.YDX_FC_PROXY_CACHE = _G.YDX_FC_PROXY_CACHE or setmetatable({}, { __mode = "k" })
local RemoteProxyCache = _G.YDX_FC_PROXY_CACHE

local function WrapRemoteReturn(remName, realRem)
    if typeof(realRem) ~= "Instance" or not realRem:IsA("RemoteEvent") then
        return realRem
    end
    local handlers = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME
    if not handlers or not handlers[remName] then
        return realRem
    end
    local cached = RemoteProxyCache[realRem]
    if cached then
        return cached
    end
    local proxy = {}
    function proxy:FireServer(...)
        local h = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME
        local fn = h and h[remName]
        if fn then
            local okConsume, consumed = pcall(fn, ...)
            if okConsume and consumed == true then
                return nil
            end
        end
        return realRem:FireServer(...)
    end
    setmetatable(proxy, {
        __index = function(_, k)
            local v = realRem[k]
            if type(v) == "function" then
                return function(_, ...)
                    return v(realRem, ...)
                end
            end
            return v
        end,
        __newindex = function(_, k, v)
            realRem[k] = v
        end
    })
    RemoteProxyCache[realRem] = proxy
    return proxy
end

_G.YDX_FC_WRAP_REMOTE_RETURN = WrapRemoteReturn
_G.YDX_FC_LUA_ACC_ORIG = _G.YDX_FC_LUA_ACC_ORIG or {}
local function HookRemoteAccessor(tbl, key, accId)
    if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then return end
    Unfreeze(tbl)
    if not _G.YDX_FC_LUA_ACC_ORIG[accId] then
        local orig = tbl[key]
        if type(hookfunction) == "function" and type(newcclosure) == "function" then
            local trueOrig = nil
            trueOrig = hookfunction(orig, newcclosure(function(remName, ...)
                local real = trueOrig(remName, ...)
                local wrapFn = _G.YDX_FC_WRAP_REMOTE_RETURN
                if wrapFn and type(remName) == "string" then
                    return wrapFn(remName, real)
                end
                return real
            end))
            _G.YDX_FC_LUA_ACC_ORIG[accId] = trueOrig
        else
            _G.YDX_FC_LUA_ACC_ORIG[accId] = orig
            tbl[key] = function(remName, ...)
                local real = orig(remName, ...)
                local wrapFn = _G.YDX_FC_WRAP_REMOTE_RETURN
                if wrapFn and type(remName) == "string" then
                    return wrapFn(remName, real)
                end
                return real
            end
        end
    end
end

HookRemoteAccessor(Net, "event", "Net.event")
HookRemoteAccessor(Bridge, "remote", "Bridge.remote")
HookRemoteAccessor(Bridge, "optionalRemote", "Bridge.optionalRemote")
local TpCtrl = {}
do
    local HiddenViewmodelParts = setmetatable({}, { __mode = "k" })
    local SavedCharParts = setmetatable({}, { __mode = "k" })
    local rpTP = RaycastParams.new()
    rpTP.FilterType = Enum.RaycastFilterType.Exclude
    rpTP.RespectCanCollide = true

    function TpCtrl.Restore()
        for part, origTrans in pairs(HiddenViewmodelParts) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = origTrans
                end)
            end
            HiddenViewmodelParts[part] = nil
        end
        for part, origTrans in pairs(SavedCharParts) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = origTrans
                end)
            end
            SavedCharParts[part] = nil
        end
    end

    local function SetCharacterVisibleForTP(char, show)
        if not char then return end
        for _, inst in ipairs(char:GetDescendants()) do
            if inst:IsA("BasePart") then
                pcall(function()
                    if show then
                        if SavedCharParts[inst] == nil then
                            SavedCharParts[inst] = inst.LocalTransparencyModifier
                        end
                        inst.LocalTransparencyModifier = 0
                    end
                end)
            end
        end
    end

    function TpCtrl.Toast(state)
        pcall(function()
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if not pg then return end
            local old = pg:FindFirstChild("YDX_FC_TP_Indicator")
            if old then old:Destroy() end

            local sg = Instance.new("ScreenGui")
            sg.Name = "YDX_FC_TP_Indicator"
            sg.ResetOnSpawn = false
            sg.IgnoreGuiInset = true
            sg.DisplayOrder = 999
            sg.Parent = pg

            local lbl = Instance.new("TextLabel")
            lbl.AnchorPoint = Vector2.new(0.5, 0)
            lbl.Position = UDim2.new(0.5, 0, 0, 16)
            lbl.Size = UDim2.fromOffset(230, 32)
            lbl.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
            lbl.BackgroundTransparency = 0.15
            lbl.BorderSizePixel = 0
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 13
            lbl.TextColor3 = state and Color3.fromRGB(110, 245, 165) or Color3.fromRGB(235, 240, 250)
            lbl.Text = state and "THIRD PERSON [V]: ON" or "THIRD PERSON [V]: OFF"
            lbl.Parent = sg
            Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", lbl)
            st.Thickness = 1.4
            st.Color = state and Color3.fromRGB(70, 225, 140) or Color3.fromRGB(110, 120, 145)
            task.delay(1.8, function()
                if sg and sg.Parent then sg:Destroy() end
            end)
        end)
    end

    local function IsLocalAliveForTP(char, cam)
        if not char or not char.Parent then return false end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then
            return false
        end
        if LocalPlayer:GetAttribute("Alive") == false
            or LocalPlayer:GetAttribute("IsAlive") == false
            or LocalPlayer:GetAttribute("Dead") == true
            or LocalPlayer:GetAttribute("IsDead") == true
            or LocalPlayer:GetAttribute("Spectating") == true
            or LocalPlayer:GetAttribute("IsSpectating") == true
            or LocalPlayer:GetAttribute("SpectatingUserId") ~= nil
            or LocalPlayer:GetAttribute("SpectateTarget") ~= nil then
            return false
        end
        if char:GetAttribute("Alive") == false
            or char:GetAttribute("IsAlive") == false
            or char:GetAttribute("Dead") == true
            or char:GetAttribute("IsDead") == true then
            return false
        end
        local subj = cam and cam.CameraSubject
        if subj and typeof(subj) == "Instance" and not subj:IsDescendantOf(char) then
            return false
        end
        return true
    end

    function TpCtrl.Apply()
        local cam = workspace.CurrentCamera
        if not ThirdPersonEnabled or not cam then return end
        local char = LocalPlayer.Character
        if not IsLocalAliveForTP(char, cam) then
            if next(HiddenViewmodelParts) ~= nil or next(SavedCharParts) ~= nil then
                TpCtrl.Restore()
            end
            return
        end

        SetCharacterVisibleForTP(char, true)

        for _, child in ipairs(cam:GetChildren()) do
            if child:IsA("Model") then
                for _, d in ipairs(child:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if HiddenViewmodelParts[d] == nil then
                            HiddenViewmodelParts[d] = d.LocalTransparencyModifier
                        end
                        d.LocalTransparencyModifier = 1
                    end
                end
            end
        end

        local head = char:FindFirstChild("Head")
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local pivotPos = (head and head.Position) or (hrp and (hrp.Position + Vector3.new(0, 1.5, 0))) or cam.CFrame.Position
        local rot = cam.CFrame.Rotation
        local look = rot.LookVector
        local right = rot.RightVector
        local up = rot.UpVector

        local desiredOffset = (-look * 6.0) + (right * 1.25) + (up * 0.95)
        rpTP.FilterDescendantsInstances = { char, cam }
        local hit = workspace:Raycast(pivotPos, desiredOffset, rpTP)
        local finalPos
        if hit then
            local safeDist = math.max(0.8, hit.Distance - 0.5)
            finalPos = pivotPos + desiredOffset.Unit * safeDist
        else
            finalPos = pivotPos + desiredOffset
        end
        cam.CFrame = CFrame.new(finalPos) * rot
    end
end

-- FOV Circle + Modern Tactical Glass Hub ([R-SHIFT] Open/Close)
local FovDrawing = nil
local FovGuiCircle = nil
local FovGuiStroke = nil
local CombatHudGui = nil
local CombatHudPillLabel = nil
local CombatHudRefreshFn = nil
local MenuExpanded = false
local ActiveMenuTab = "Combat"

local function InitCombatVisuals()
-- ============================================================
-- FEARLESS CONTRACT - GUI v2 (real controls, no race win)
-- ============================================================
local T = {
    window = Color3.fromRGB(11, 14, 22),
    sidebar = Color3.fromRGB(15, 19, 30),
    row = Color3.fromRGB(20, 25, 40),
    rowHover = Color3.fromRGB(26, 33, 52),
    off = Color3.fromRGB(38, 46, 68),
    stroke = Color3.fromRGB(34, 42, 62),
    text = Color3.fromRGB(238, 242, 250),
    muted = Color3.fromRGB(135, 147, 172),
    dark = Color3.fromRGB(10, 13, 20),
    accent = Color3.fromRGB(80, 160, 255),
    violet = Color3.fromRGB(150, 110, 255),
    mint = Color3.fromRGB(40, 200, 140),
    rose = Color3.fromRGB(255, 90, 120),
    amber = Color3.fromRGB(250, 190, 50),
}
local WIN_W, WIN_H = 640, 420
local SIDE_W, TOP_H = 168, 60
local uiCons = {}
local function bind(s, f) local c = s:Connect(f) table.insert(uiCons, c) return c end
local function create(c, p, par) local o = Instance.new(c) for k, v in pairs(p) do o[k] = v end o.Parent = par return o end
local function round(p, r) return create("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function pill(p) return create("UICorner", { CornerRadius = UDim.new(1, 0) }, p) end
local function stroke(p, col, th, tr)
    return create("UIStroke", { Color = col or T.stroke, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end
local function makeText(p, props)
    local base = { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd }
    for k, v in pairs(props) do base[k] = v end
    return create("TextLabel", base, p)
end
local function tween(o, p, d, s, dir)
    local t = TweenService:Create(o, TweenInfo.new(d or 0.15, s or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p)
    t:Play() return t
end
local function isStart(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function safe(fn, ...) if type(fn) == "function" then local ok, e = pcall(fn, ...) if not ok then warn("[FC GUI] " .. tostring(e)) end end end

local Cfg = PersistentState.Combat
local menuOpen, toggleKey, listening, activeDrag = true, Enum.KeyCode.RightShift, false, nil
local stateMap = {}
local function getv(k, d) local v = Cfg[k] if v == nil then v = d end return v end

local screen = create("ScreenGui", { Name = "FC_GuiV2", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 998, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, LocalPlayer:WaitForChild("PlayerGui"))
local window = create("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIN_W, WIN_H), BackgroundColor3 = T.window, BorderSizePixel = 0, Active = true }, screen)
round(window, 14) stroke(window, T.stroke, 1)
local uiScale = create("UIScale", { Scale = 1 }, window)
create("TextButton", { Name = "ModalCatcher", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, AutoButtonColor = false, ZIndex = 0 }, window)
local openValue = create("NumberValue", { Name = "OpenValue", Value = 0.92 }, screen)
local baseScale, userScale = 1, 1
local function applyScale() uiScale.Scale = baseScale * userScale * openValue.Value end
local function updateBase()
    local cam = workspace.CurrentCamera if not cam then return end
    local vp = cam.ViewportSize
    baseScale = math.clamp(math.min(vp.X / (WIN_W + 60), vp.Y / (WIN_H + 100)), 0.5, 1)
    applyScale()
end
bind(openValue.Changed, applyScale) updateBase()
do local cam = workspace.CurrentCamera if cam then bind(cam:GetPropertyChangedSignal("ViewportSize"), updateBase) end end

local sidebar = create("Frame", { Name = "Sidebar", Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, window)
round(sidebar, 14)
create("Frame", { Name = "SquareEdge", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, sidebar)
create("Frame", { Name = "SideDivider", Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, window)
local logo = create("Frame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, sidebar)
round(logo, 10)
create("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.accent, T.violet) }, logo)
makeText(logo, { Size = UDim2.fromScale(1, 1), Text = "F", Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.text })
makeText(sidebar, { Position = UDim2.fromOffset(58, 15), Size = UDim2.new(1, -66, 0, 20), Text = "Fearless", Font = Enum.Font.GothamBold, TextSize = 14 })
makeText(sidebar, { Position = UDim2.fromOffset(58, 32), Size = UDim2.new(1, -66, 0, 16), Text = "Contract | live", TextSize = 10, TextColor3 = T.muted })
local tabList = create("Frame", { Position = UDim2.fromOffset(12, 72), Size = UDim2.new(1, -24, 1, -130), BackgroundTransparency = 1 }, sidebar)
create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, tabList)
local footerText = makeText(sidebar, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -14), Size = UDim2.new(1, -32, 0, 16), Text = "", TextSize = 10, TextColor3 = T.muted })
local content = create("Frame", { Name = "Content", Position = UDim2.fromOffset(SIDE_W + 1, 0), Size = UDim2.new(1, -(SIDE_W + 1), 1, 0), BackgroundTransparency = 1 }, window)
local topbar = create("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, TOP_H), BackgroundTransparency = 1, Active = true }, content)
local pageTitle = makeText(topbar, { Position = UDim2.fromOffset(18, 10), Size = UDim2.new(1, -80, 0, 22), Font = Enum.Font.GothamBold, TextSize = 16 })
local pageSub = makeText(topbar, { Position = UDim2.fromOffset(18, 32), Size = UDim2.new(1, -80, 0, 16), TextSize = 11, TextColor3 = T.muted })
create("Frame", { Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, content)
local closeBtn = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.muted, Text = "x" }, topbar)
round(closeBtn, 9)
bind(closeBtn.MouseEnter, function() tween(closeBtn, { BackgroundColor3 = T.rose, TextColor3 = T.text }, 0.12) end)
bind(closeBtn.MouseLeave, function() tween(closeBtn, { BackgroundColor3 = T.row, TextColor3 = T.muted }, 0.12) end)
local pageHolder = create("Frame", { Position = UDim2.fromOffset(0, TOP_H + 1), Size = UDim2.new(1, 0, 1, -(TOP_H + 1)), BackgroundTransparency = 1 }, content)
bind(topbar.InputBegan, function(i) if not isStart(i) then return end local sp, st = i.Position, window.Position activeDrag = function(m) local d = m.Position - sp window.Position = UDim2.new(st.X.Scale, st.X.Offset + d.X, st.Y.Scale, st.Y.Offset + d.Y) end end)
bind(UserInputService.InputChanged, function(i) if activeDrag and isMove(i) then activeDrag(i) end end)
bind(UserInputService.InputEnded, function(i) if activeDrag and isStart(i) then activeDrag = nil end end)

local statusPill = create("TextButton", { Name = "StatusPill", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(300, 28), BackgroundColor3 = T.sidebar, BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, screen)
pill(statusPill) stroke(statusPill, T.stroke, 1)
local statusDot = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = T.mint, BorderSizePixel = 0 }, statusPill)
pill(statusDot)
local statusText = makeText(statusPill, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -40, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.text })
local function updateStatus()
    local n = 0 for _, v in next, stateMap do if v == true then n += 1 end end
    statusText.Text = string.format("Fearless Contract | %d on | %s", n, toggleKey.Name)
    footerText.Text = toggleKey.Name .. " opens/closes"
    statusDot.BackgroundColor3 = menuOpen and T.mint or T.muted
end

local toastHolder = create("Frame", { Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(280, 300), BackgroundTransparency = 1 }, screen)
create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, toastHolder)
local toastN = 0
local function notify(title, message)
    toastN += 1
    local t = create("CanvasGroup", { LayoutOrder = toastN, Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = T.row, BorderSizePixel = 0, GroupTransparency = 1 }, toastHolder)
    round(t, 12) stroke(t, T.stroke, 1)
    local bar = create("Frame", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(0, 3, 1, -24), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, t)
    pill(bar)
    makeText(t, { Position = UDim2.fromOffset(22, 9), Size = UDim2.new(1, -34, 0, 18), Text = title, Font = Enum.Font.GothamBold, TextSize = 12 })
    makeText(t, { Position = UDim2.fromOffset(22, 28), Size = UDim2.new(1, -34, 0, 18), Text = message or "", TextSize = 11, TextColor3 = T.muted })
    tween(t, { GroupTransparency = 0 }, 0.2)
    task.delay(2.8, function()
        if not t.Parent then return end
        local tw = tween(t, { GroupTransparency = 1 }, 0.25)
        tw.Completed:Connect(function() if t.Parent then t:Destroy() end end)
    end)
end

local orderC = {}
local function nextOrder(p) orderC[p] = (orderC[p] or 0) + 1 return orderC[p] end
local function addSection(p, text)
    local h = create("Frame", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, p)
    makeText(h, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.muted })
end
local function addNote(p, text)
    local b = create("Frame", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, p)
    round(b, 10) stroke(b, T.stroke, 1)
    create("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, b)
    makeText(b, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = T.muted, TextSize = 12 })
end
local function addToggle(p, o)
    local accent, key, st = o.accent or T.accent, o.key or o.title, o.default == true
    local row = create("TextButton", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, p)
    round(row, 10) local rs = stroke(row, T.stroke, 1)
    makeText(row, { Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -90, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    makeText(row, { Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -90, 0, 16), Text = o.desc or "", TextSize = 11, TextColor3 = T.muted })
    if o.keyTag and o.keyTag ~= "" then
        local chip = makeText(row, { Position = UDim2.new(1, -60, 0.5, -9), Size = UDim2.fromOffset(30, 18), Text = o.keyTag, TextColor3 = T.muted, TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center })
        chip.BackgroundTransparency = 0 chip.BackgroundColor3 = Color3.fromRGB(26, 35, 54) chip.BorderSizePixel = 0 round(chip, 6)
    end
    local track = create("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 24), BackgroundColor3 = T.off, BorderSizePixel = 0 }, row)
    pill(track)
    local knob = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = T.text, BorderSizePixel = 0 }, track)
    pill(knob)
    local function render(a) local d = a and 0.18 or 0 tween(track, { BackgroundColor3 = st and accent or T.off }, d) tween(knob, { Position = st and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, d) tween(rs, { Color = st and accent or T.stroke, Transparency = st and 0.35 or 0 }, d) end
    local ctrl = {}
    function ctrl.Set(v, silent) st = v == true stateMap[key] = st render(true) updateStatus() if not silent then safe(o.callback, st) end end
    function ctrl.Get() return st end
    stateMap[key] = st render(false)
    bind(row.MouseButton1Click, function() ctrl.Set(not st) end)
    bind(row.MouseEnter, function() tween(row, { BackgroundColor3 = T.rowHover }, 0.12) end)
    bind(row.MouseLeave, function() tween(row, { BackgroundColor3 = T.row }, 0.12) end)
    return ctrl
end
local function addSlider(p, o)
    local accent, minV, maxV, step = o.accent or T.accent, o.min or 0, o.max or 100, o.step or 1
    local value = math.clamp(o.default or minV, minV, maxV)
    local b = create("Frame", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    round(b, 10) stroke(b, T.stroke, 1)
    makeText(b, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -120, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local vl = makeText(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(90, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = accent, TextXAlignment = Enum.TextXAlignment.Right })
    local hit = create("TextButton", { Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, b)
    local rail = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = T.off, BorderSizePixel = 0 }, hit)
    pill(rail)
    local fill = create("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = accent, BorderSizePixel = 0 }, rail)
    pill(fill)
    local knob = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = T.text, BorderSizePixel = 0 }, rail)
    pill(knob) stroke(knob, accent, 2)
    local function render() local r = maxV - minV local pct = r > 0 and (value - minV) / r or 0 fill.Size = UDim2.fromScale(pct, 1) knob.Position = UDim2.fromScale(pct, 0.5) vl.Text = string.format("%g", value) .. (o.suffix or "") end
    local function setValue(v, silent)
        v = math.clamp(math.floor(v / step + 0.5) * step, minV, maxV)
        if v == value and not silent then return end
        value = v stateMap[o.key or o.title] = value render() if not silent then safe(o.callback, value) end
    end
    local function fromX(x) local w = math.max(rail.AbsoluteSize.X, 1) local pct = math.clamp((x - rail.AbsolutePosition.X) / w, 0, 1) setValue(minV + pct * (maxV - minV)) end
    bind(hit.InputBegan, function(i) if not isStart(i) then return end fromX(i.Position.X) activeDrag = function(m) fromX(m.Position.X) end end)
    stateMap[o.key or o.title] = value render()
end
local function addSegment(p, o)
    local accent, options, count = o.accent or T.accent, o.options, #o.options
    local current = o.default or options[1]
    local b = create("Frame", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    round(b, 10) stroke(b, T.stroke, 1)
    makeText(b, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local seg = create("Frame", { Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 28), BackgroundColor3 = T.dark, BorderSizePixel = 0 }, b)
    round(seg, 8)
    local thumb = create("Frame", { Size = UDim2.new(1 / count, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 1 }, seg)
    round(thumb, 6)
    local btns = {}
    local function render(a) for idx, opt in ipairs(options) do local act = opt == current if act then tween(thumb, { Position = UDim2.new((idx - 1) / count, 2, 0, 2) }, a and 0.18 or 0) end tween(btns[opt], { TextColor3 = act and T.dark or T.muted }, a and 0.18 or 0) end end
    for idx, opt in ipairs(options) do
        local bb = create("TextButton", { Position = UDim2.new((idx - 1) / count, 0, 0, 0), Size = UDim2.new(1 / count, 0, 1, 0), BackgroundTransparency = 1, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 11, Text = opt, TextColor3 = T.muted, ZIndex = 2 }, seg)
        btns[opt] = bb
        bind(bb.MouseButton1Click, function() if current == opt then return end current = opt stateMap[o.key or o.title] = current render(true) safe(o.callback, current) end)
    end
    stateMap[o.key or o.title] = current render(false)
end
local function addButton(p, o)
    local accent = o.accent or T.accent
    local row = create("Frame", { LayoutOrder = nextOrder(p), Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    round(row, 10) stroke(row, T.stroke, 1)
    makeText(row, { Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -140, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local desc = makeText(row, { Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -140, 0, 16), Text = o.desc or "", TextSize = 11, TextColor3 = T.muted })
    local btn = create("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(104, 30), BackgroundColor3 = accent, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.dark, Text = o.text or "Run" }, row)
    round(btn, 8)
    bind(btn.MouseEnter, function() tween(btn, { BackgroundTransparency = 0.15 }, 0.12) end)
    bind(btn.MouseLeave, function() tween(btn, { BackgroundTransparency = 0 }, 0.12) end)
    bind(btn.MouseButton1Click, function() safe(o.callback) end)
    return { SetDesc = function(x) desc.Text = x end, SetText = function(x) btn.Text = x end }
end
local tabs, activeTab, tabOrder = {}, nil, 0
local function createPage(id)
    local p = create("ScrollingFrame", { Name = id .. "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.accent, ScrollBarImageTransparency = 0.3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false }, pageHolder)
    create("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 18) }, p)
    create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, p)
    return p
end
local function switchTab(id)
    activeTab = id
    for tid, tab in next, tabs do
        local act = tid == id
        tab.page.Visible = act
        tween(tab.button, { BackgroundTransparency = act and 0 or 1 }, 0.15)
        tween(tab.label, { TextColor3 = act and T.text or T.muted }, 0.15)
        tween(tab.bar, { BackgroundTransparency = act and 0 or 1 }, 0.15)
        if act then pageTitle.Text = tab.title pageSub.Text = tab.sub end
    end
end
local function addTab(id, name, title, sub)
    tabOrder += 1
    local button = create("TextButton", { LayoutOrder = tabOrder, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.row, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, tabList)
    round(button, 10)
    local bar = create("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = T.accent, BackgroundTransparency = 1, BorderSizePixel = 0 }, button)
    pill(bar)
    local lbl = makeText(button, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -20, 1, 0), Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.muted })
    local page = createPage(id)
    tabs[id] = { button = button, label = lbl, bar = bar, page = page, title = title, sub = sub }
    bind(button.MouseButton1Click, function() switchTab(id) end)
    bind(button.MouseEnter, function() if activeTab ~= id then tween(lbl, { TextColor3 = T.text }, 0.12) end end)
    bind(button.MouseLeave, function() if activeTab ~= id then tween(lbl, { TextColor3 = T.muted }, 0.12) end end)
    return page
end
local function setOpen(s)
    menuOpen = s updateStatus()
    if s then window.Visible = true tween(openValue, { Value = 1 }, 0.22, Enum.EasingStyle.Back)
    else local t = tween(openValue, { Value = 0.92 }, 0.14) t.Completed:Connect(function() if not menuOpen then window.Visible = false end end) end
end
bind(closeBtn.MouseButton1Click, function() setOpen(false) end)
bind(statusPill.MouseButton1Click, function() setOpen(not menuOpen) end)

-- Mouse customizado: visivel apenas quando o menu esta aberto.
local customMouse = create("Frame", { Name = "CustomMouse", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Visible = false, ZIndex = 99999 }, screen)
local mouseDot = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 100000 }, customMouse)
round(mouseDot, 3)
local mouseRing = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)
stroke(mouseRing, T.accent, 2)
local mouseLineV = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 2, 0, 10), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)
local mouseLineH = create("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0, 10, 0, 2), BackgroundColor3 = T.accent, BorderSizePixel = 0, ZIndex = 99999 }, customMouse)

bind(RunService.RenderStepped, function()
    if menuOpen then
        customMouse.Visible = true
        UserInputService.MouseIconEnabled = false
        local ml = UserInputService:GetMouseLocation()
        customMouse.Position = UDim2.fromOffset(ml.X, ml.Y)
    else
        customMouse.Visible = false
        UserInputService.MouseIconEnabled = true
    end
end)

local pageG = addTab("general", "GENERAL", "GENERAL", "Unlock All, combat & aim")
local pageV = addTab("visuals", "VISUALS", "VISUALS", "ESP, chams, third person")
local pageK = addTab("keys", "KEYS", "KEYS", "Keybind & info")

-- GENERAL: real state writes via PersistentState.Combat
addSection(pageG, "COMBAT")
addToggle(pageG, { key = "silent", title = "Silent Aim", desc = "Redirect shots to FOV target", default = getv("SilentAimEnabled", true), accent = T.violet, callback = function(v) Cfg.SilentAimEnabled = v SavePersistentState() notify("Silent Aim", v and "On" or "Off") end })
addToggle(pageG, { key = "rage", title = "Rage Mode", desc = "Warp behind target while firing", default = getv("RageMode", false), accent = T.rose, callback = function(v) Cfg.RageMode = v if v then Cfg.SilentAimEnabled = true end SavePersistentState() end })
addToggle(pageG, { key = "aimbot", title = "Aimbot", desc = "Smooth camera lock onto target", default = getv("Aimbot", true), accent = T.accent, callback = function(v) Cfg.Aimbot = v SavePersistentState() end })
addToggle(pageG, { key = "trigger", title = "Triggerbot", desc = "Fire when crosshair is on living enemy", default = getv("TriggerBot", true), accent = T.amber, callback = function(v) Cfg.TriggerBot = v SavePersistentState() end })
addToggle(pageG, { key = "rapid", title = "Rapid Fire", desc = "Auto trigger + faster fire rate", default = getv("RapidFire", true), accent = T.amber, callback = function(v) Cfg.RapidFire = v SavePersistentState() end })
addToggle(pageG, { key = "norecoil", title = "No Recoil / Spread", desc = "Perfect shot accuracy", default = getv("NoSpreadRecoil", true), accent = T.accent, callback = function(v) Cfg.NoSpreadRecoil = v SavePersistentState() end })
addToggle(pageG, { key = "wall", title = "Wall Check", desc = "Skip enemies behind walls", default = getv("WallCheck", true), accent = T.accent, callback = function(v) Cfg.WallCheck = v SavePersistentState() end })
addSegment(pageG, { key = "bone", title = "Aim Bone", options = { "Smart", "Head", "Body" }, default = getv("AimBone", "Smart"), callback = function(v) Cfg.AimBone = v SavePersistentState() notify("Aim Bone", v) end })
addSlider(pageG, { key = "fov", title = "FOV Radius", min = 40, max = 450, step = 5, default = getv("FovRadius", 140), suffix = "px", accent = T.accent, callback = function(v) Cfg.FovRadius = v SavePersistentState() end })
addSlider(pageG, { key = "smooth", title = "Aimbot Smoothing", min = 0.02, max = 0.6, step = 0.02, default = getv("AimbotSmoothing", 0.25), accent = T.violet, callback = function(v) Cfg.AimbotSmoothing = v SavePersistentState() end })

addSection(pageV, "ESP")
addToggle(pageV, { key = "esp", title = "Enemy ESP", desc = "Name, HP and distance", default = getv("EspEnabled", true), accent = T.mint, callback = function(v) Cfg.EspEnabled = v SavePersistentState() end })
addToggle(pageV, { key = "boxes", title = "Corner Boxes", desc = "Sharp corner brackets", default = getv("EspBoxes", true), accent = T.accent, callback = function(v) Cfg.EspBoxes = v SavePersistentState() end })
addToggle(pageV, { key = "hp", title = "Health Bar", desc = "Slim HP bar", default = getv("EspHealth", true), accent = T.accent, callback = function(v) Cfg.EspHealth = v SavePersistentState() end })
addToggle(pageV, { key = "names", title = "Names & Distance", desc = "Nameplate + meters", default = getv("EspNames", true), accent = T.accent, callback = function(v) Cfg.EspNames = v SavePersistentState() end })
addToggle(pageV, { key = "chams", title = "Chams Highlight", desc = "Outline-only behind walls", default = getv("EspChams", true), accent = T.violet, callback = function(v) Cfg.EspChams = v SavePersistentState() end })
addToggle(pageV, { key = "minimap", title = "Minimap ESP", desc = "Red enemy dots on minimap", default = getv("MinimapEsp", true), accent = T.rose, callback = function(v) Cfg.MinimapEsp = v SavePersistentState() end })
addToggle(pageV, { key = "skinFx", title = "Skin Kill FX", desc = "Skin kill banner + sound", default = getv("SkinKillFx", true), accent = T.rose, callback = function(v) Cfg.SkinKillFx = v SavePersistentState() end })
addToggle(pageV, { key = "finisher", title = "Skin Finisher", desc = "Equipped skin finisher", default = getv("SkinFinisher", true), accent = T.violet, callback = function(v) Cfg.SkinFinisher = v SavePersistentState() end })
addToggle(pageV, { key = "tp", title = "Third Person", desc = "Over-the-shoulder view", default = false, accent = T.accent, keyTag = "V", callback = function(v) if SetThirdPerson then SetThirdPerson(v) end end })

addSection(pageK, "KEYBIND")
local keyRow = addButton(pageK, { title = "Open / Close", desc = "Key: " .. toggleKey.Name, text = "Change", accent = T.accent, callback = function() listening = true keyRow.SetDesc("Press a key (Esc cancels)") notify("Keybind", "Press new key") end })
addSection(pageK, "INFO")
addNote(pageK, "Fearless Contract Unlock All. Toggles write to PersistentState.Combat and are saved to " .. SAVE_FILE .. ". Unlock All (skins, buddies, agents, sprays, cards) runs automatically at boot.")

bind(UserInputService.InputBegan, function(i, processed)
    if listening then
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        listening = false
        if i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= Enum.KeyCode.Unknown then toggleKey = i.KeyCode notify("Keybind changed", toggleKey.Name) end
        keyRow.SetDesc("Key: " .. toggleKey.Name)
        updateStatus()
        return
    end
    if processed then return end
    if i.KeyCode == toggleKey then setOpen(not menuOpen) end
end)

switchTab("general") updateStatus() setOpen(true)
_G.YDX_FC_GUI_V2_CLEANUP = function()
    for _, c in ipairs(uiCons) do pcall(function() c:Disconnect() end) end
    table.clear(uiCons) activeDrag = nil
    if screen then screen:Destroy() end
    _G.YDX_FC_GUI_V2_CLEANUP = nil
end
print("[FC GUI v2] loaded (real controls)")
end
InitCombatVisuals()


-- ============================================================
-- 10B. RAPID FIRE, SKIN KILL FX & SKIN FINISHER
-- ============================================================
local SkinDataById = {}
if type(SkinsData) == "table" then
    local source = type(SkinsData.byId) == "table" and SkinsData.byId or SkinsData.all
    if type(source) == "table" then
        for entryId, entry in pairs(source) do
            if type(entry) == "table" then
                SkinDataById[entry.id or entryId] = entry
            end
        end
    end
end

local function LocalEquippedSkinFor(weaponId)
    local skinId = type(weaponId) == "string" and PersistentState.EquippedSkins[weaponId] or nil
    if type(skinId) ~= "string" or skinId == "" then return nil end
    local parent = VariantParentById[skinId]
    if parent and not SkinDataById[skinId] then
        skinId = parent.skinId
    end
    return skinId
end

-- KillCelebration payload -> swap in the locally equipped skin banner/sound.
RemoteTransformMap.KillCelebration = function(payload, userId)
    if not CombatConfig.SkinKillFx or type(payload) ~= "table" or userId ~= LocalPlayer.UserId then
        return payload
    end
    local skinId = LocalEquippedSkinFor(payload.weaponId)
    local info = skinId and SkinDataById[skinId]
    if not info then return payload end
    local out = table.clone(payload)
    out.skinId = skinId
    if type(info.killBannerAssetId) == "string" then
        out.bannerAssetId = info.killBannerAssetId
    end
    if type(info.killSounds) == "table" and #info.killSounds > 0 then
        out.soundAssetId = info.killSounds[math.random(#info.killSounds)]
    end
    return out
end

-- KillFeed payload -> swap skinId so FinisherFx plays our skin finisher.
RemoteTransformMap.KillFeed = function(payload)
    if not CombatConfig.SkinFinisher or type(payload) ~= "table" then return payload end
    if payload.killerUserId ~= LocalPlayer.UserId or payload.finisher ~= true then return payload end
    local skinId = LocalEquippedSkinFor(payload.weaponId)
    if not skinId then return payload end
    local out = table.clone(payload)
    out.skinId = skinId
    return out
end

HookRemoteConnections("KillFeed")
HookRemoteConnections("KillCelebration")

-- Aimbot (camera lock) + triggerbot (crosshair raycast).
local AIMBOT = {
    rp = RaycastParams.new(),
    bind = "YDX_FC_Aimbot"
}
AIMBOT.rp.FilterType = Enum.RaycastFilterType.Exclude
AIMBOT.rp.RespectCanCollide = false

-- Target lock para o aimbot nao pular de alvo entre frames,
-- o que quebra o smooth. Uma vez travado, mantem o mesmo alvo
-- enquanto ele for valido e estiver no FOV.
local aimbotLockedModel = nil
local aimbotLockedPos = nil
local aimbotLockTime = 0

local function ReleaseAimbotLock()
    aimbotLockedModel = nil
    aimbotLockedPos = nil
    aimbotLockTime = 0
end

local function TriggerOnTarget()
    if not CombatConfig.TriggerBot then return false end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not cam or not char then return false end
    local myHum = char:FindFirstChildOfClass("Humanoid")
    if not myHum or myHum.Health <= 0 then return false end
    AIMBOT.rp.FilterDescendantsInstances = { cam, char }
    local hit = workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * (CombatConfig.TriggerRange or 250), AIMBOT.rp)
    if not hit then return false end
    local inst = hit.Instance
    for _, entry in ipairs(GetEnemyModels()) do
        local model = entry.model
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        if type(hum.GetState) == "function" and hum:GetState() == Enum.HumanoidStateType.Dead then continue end
        if inst:IsDescendantOf(model) then return true end
    end
    return false
end

local function StepAimbot(dt)
    if not CombatConfig.Aimbot then
        ReleaseAimbotLock()
        return end
    if LocalPlayer:GetAttribute("TacticalMenuOpen") == true then
        ReleaseAimbotLock()
        return end
    local cam = workspace.CurrentCamera
    local char = LocalPlayer.Character
    if not cam or not char then
        ReleaseAimbotLock()
        return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then
        ReleaseAimbotLock()
        return end

    local camPos = cam.CFrame.Position
    local targetPos, targetModel = nil, nil

    -- Tenta manter o alvo travado (lock) para o smooth funcionar de verdade.
    if aimbotLockedModel and aimbotLockedPos then
        local lockedHum = aimbotLockedModel:FindFirstChildOfClass("Humanoid")
        local lockedHrp = aimbotLockedModel:FindFirstChild("HumanoidRootPart")
        if lockedHum and lockedHum.Health > 0 and lockedHrp and aimbotLockedModel.Parent then
            local now = os.clock()
            if now - aimbotLockTime < 5 then
                local pts = CollectTargetPoints(aimbotLockedModel, lockedHrp, CombatConfig.AimBone)
                local anchor = (aimbotLockedModel:FindFirstChild("Head") and aimbotLockedModel.Head.CFrame.Position) or lockedHrp.Position
                local dist = (anchor - camPos).Magnitude
                if dist <= CombatConfig.FovRadius then
                    targetPos = aimbotLockedPos
                    targetModel = aimbotLockedModel
                else
                    ReleaseAimbotLock()
                end
            else
                ReleaseAimbotLock()
            end
        else
            ReleaseAimbotLock()
        end
    end

    if not targetPos then
        local aimPos, aimModel = GetBestSilentAimTarget(camPos)
        if aimPos then
            targetPos = aimPos
            targetModel = aimModel
            aimbotLockedModel = targetModel
            aimbotLockedPos = targetPos
            aimbotLockTime = os.clock()
        end
    end

    if not targetPos then return end

    local desired = CFrame.lookAt(cam.CFrame.Position, targetPos)
    local smooth = math.clamp(tonumber(CombatConfig.AimbotSmoothing) or 0.25, 0.02, 1)
    -- Suavizacao independente da taxa de quadros
    local alpha = 1 - math.pow(1 - smooth, dt * 60)
    cam.CFrame = cam.CFrame:Lerp(desired, alpha)
end

RunService:BindToRenderStep(AIMBOT.bind, Enum.RenderPriority.Camera.Value + 60, function(dt)
    StepAimbot(dt)
end)

-- Rapid fire: force auto trigger for every fire mode and shorten the local shot gate.
local RapidState = { last = 0, minInterval = 0.045 }
if type(ClientWeaponState) == "table" then
    Unfreeze(ClientWeaponState)
    _G.YDX_FC_PERF_ORIG = _G.YDX_FC_PERF_ORIG or {}
    local PerfOrig = _G.YDX_FC_PERF_ORIG
    PerfOrig.wantsShot = PerfOrig.wantsShot or ClientWeaponState.wantsShot
    PerfOrig.canFire = PerfOrig.canFire or ClientWeaponState.canFire
    PerfOrig.predictShot = PerfOrig.predictShot or ClientWeaponState.predictShot

    ClientWeaponState.wantsShot = function(mode, holding, pressed)
        if TriggerOnTarget() then
            return true
        end
        if CombatConfig.RapidFire then
            return (holding or pressed) and true or false
        end
        return PerfOrig.wantsShot(mode, holding, pressed)
    end

    ClientWeaponState.canFire = function(state, atTime, phase, ammo)
        if CombatConfig.RapidFire and state then
            local slot = state.equippedSlot and state.slots and state.slots[state.equippedSlot]
            if slot and (tonumber(slot.magazine) or 0) >= (ammo or 1)
                and (tonumber(state.reloadingUntil) or 0) <= atTime
                and (os.clock() - RapidState.last) >= RapidState.minInterval then
                return true
            end
        end
        return PerfOrig.canFire(state, atTime, phase, ammo)
    end

    ClientWeaponState.predictShot = function(...)
        local res = PerfOrig.predictShot(...)
        RapidState.last = os.clock()
        return res
    end
end

-- Sleek, minimal Corner-Box + Slim HP + Name/Distance ESP (zero visual pollution!)
local EspCtrl = { Pool = {} }
do
local EspPool = EspCtrl.Pool
local CanDraw = true
local EspGui = nil

local function EnsureEspGui()
    if EspGui and EspGui.Parent then return EspGui end
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local old = pg:FindFirstChild("YDX_FC_ESP_Gui")
    if old then pcall(function() old:Destroy() end) end
    local sg = Instance.new("ScreenGui")
    sg.Name = "YDX_FC_ESP_Gui"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 9998
    sg.Parent = pg
    EspGui = sg
    return sg
end

local function NewGuiLine(parent, zIndex, col)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = col
    f.ZIndex = zIndex
    f.Visible = false
    f.Parent = parent
    return f
end

local function SizeHolderToViewport(holder)
    local cam = workspace.CurrentCamera
    if not cam or not holder then return end
    local vp = cam.ViewportSize
    holder.Size = UDim2.fromOffset(vp.X, vp.Y)
    holder.Position = UDim2.fromOffset(0, 0)
end

local function GetOrCreateEspEntry(model)
    local entry = EspPool[model]
    if entry then
        -- Se o PlayerGui foi limpo (ex.: abriu/fechou a loja), o holder e
        -- os outlines foram destruidos. Recria a entrada do zero.
        if not entry.holder or not entry.holder.Parent then
            DestroyEspEntry(model)
            entry = nil
        else
            return entry
        end
    end
    if not entry then
        entry = { outlines = {}, corners = {} }
        local sg = EnsureEspGui()
        if sg then
            local holder = Instance.new("Frame")
            holder.BackgroundTransparency = 1
            holder.Size = UDim2.fromScale(1, 1)
            holder.Parent = sg
            SizeHolderToViewport(holder)
            entry.holder = holder
            for i = 1, 8 do
                entry.outlines[i] = NewGuiLine(holder, 1, Color3.fromRGB(8, 10, 14))
                entry.corners[i] = NewGuiLine(holder, 2, Color3.fromRGB(255, 76, 94))
            end
            entry.hpBg = NewGuiLine(holder, 1, Color3.fromRGB(10, 12, 16))
            entry.hpFill = NewGuiLine(holder, 2, Color3.fromRGB(92, 242, 168))
            local txt = Instance.new("TextLabel")
            txt.BackgroundTransparency = 1
            txt.Font = Enum.Font.GothamBold
            txt.TextSize = 12
            txt.TextColor3 = Color3.fromRGB(245, 248, 255)
            txt.TextStrokeTransparency = 0.25
            txt.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
            txt.Size = UDim2.fromOffset(180, 16)
            txt.AnchorPoint = Vector2.new(0.5, 0)
            txt.ZIndex = 3
            txt.Visible = false
            txt.Parent = holder
            entry.label = txt
        end
    end
    EspPool[model] = entry
    return entry
end

local function HideEspEntry(entry)
    for i = 1, 8 do
        if entry.outlines[i] then entry.outlines[i].Visible = false end
        if entry.corners[i] then entry.corners[i].Visible = false end
    end
    if entry.hpBg then entry.hpBg.Visible = false end
    if entry.hpFill then entry.hpFill.Visible = false end
    if entry.label then entry.label.Visible = false end
    if entry.highlight then entry.highlight.Enabled = false end
end

local function DestroyEspEntry(model)
    local entry = EspPool[model]
    if not entry then return end
    if entry.holder then pcall(function() entry.holder:Destroy() end) end
    if entry.highlight then pcall(function() entry.highlight:Destroy() end) end
    EspPool[model] = nil
end

local function PlaceGuiSegment(f, x1, y1, x2, y2, thickness, col)
    if not f then return end
    local minX = math.min(x1, x2)
    local minY = math.min(y1, y2)
    local w = math.max(thickness, math.abs(x2 - x1))
    local h = math.max(thickness, math.abs(y2 - y1))
    f.Position = UDim2.fromOffset(minX - thickness * 0.5, minY - thickness * 0.5)
    f.Size = UDim2.fromOffset(w, h)
    if col then f.BackgroundColor3 = col end
    f.Visible = true
end

local function SetCornerPair(entry, idx, x1, y1, x2, y2, col)
    PlaceGuiSegment(entry.outlines[idx], x1, y1, x2, y2, 3, nil)
    PlaceGuiSegment(entry.corners[idx], x1, y1, x2, y2, 1.5, col)
end

local function UpdateModelChams(model, entry, vis)
    if CombatConfig.EspEnabled and CombatConfig.EspChams then
        local hl = entry.highlight
        if not hl or not hl.Parent then
            local old = model:FindFirstChild("YDX_FC_Chams")
            if old and old:IsA("Highlight") then
                hl = old
            else
                hl = Instance.new("Highlight")
                hl.Name = "YDX_FC_Chams"
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = model
                hl.Parent = model
            end
            entry.highlight = hl
        end
        hl.FillColor = vis and Color3.fromRGB(92, 242, 168) or Color3.fromRGB(255, 76, 94)
        hl.OutlineColor = vis and Color3.fromRGB(220, 255, 242) or Color3.fromRGB(255, 168, 178)
        hl.FillTransparency = vis and 0.78 or 0.72
        hl.OutlineTransparency = 0.15
        hl.Enabled = true
    elseif entry.highlight then
        entry.highlight.Enabled = false
    end
end

local LastEspViewport = Vector2.new(0, 0)
local function StepEspVisuals(cam, myChar)
    if not cam then return end
    local vp = cam.ViewportSize
    if vp.X ~= LastEspViewport.X or vp.Y ~= LastEspViewport.Y then
        LastEspViewport = vp
        for model, entry in pairs(EspPool) do
            SizeHolderToViewport(entry.holder)
        end
    end
    if not CombatConfig.EspEnabled then
        for model, entry in pairs(EspPool) do
            if not model.Parent then
                DestroyEspEntry(model)
            else
                HideEspEntry(entry)
            end
        end
        return
    end

    local seen = {}
    local camPos = cam.CFrame.Position
    local ignoreList = { cam }
    if myChar then table.insert(ignoreList, myChar) end

    for _, info in ipairs(GetEnemyModels()) do
        local model = info.model
        local hum = model:FindFirstChildOfClass("Humanoid")
        local hrp = model:FindFirstChild("HumanoidRootPart")
        if hum and hum.Health > 0 and hrp and model.Parent then
            seen[model] = true
            local entry = GetOrCreateEspEntry(model)

            local head = model:FindFirstChild("Head")
            local checkTarget = (head and head.CFrame.Position) or hrp.CFrame.Position
            local vis = IsTargetVisible(camPos, checkTarget, model, ignoreList)
            local mainCol = vis and Color3.fromRGB(92, 242, 168) or Color3.fromRGB(255, 76, 94)

            UpdateModelChams(model, entry, vis)

            if CanDraw then
                -- Anchor the box to the head only. During buy/dead phases the game
                -- moves HumanoidRootPart to a fake position, so using it skews the box.
                local anchor = (head and head.CFrame.Position) or hrp.CFrame.Position
                local dist = (anchor - camPos).Magnitude
                local boxH = math.clamp(9000 / math.max(dist, 1), 22, 220)
                local boxW = boxH * 0.56
                local topScreen = cam:WorldToViewportPoint(anchor + Vector3.new(0, boxH * 0.1, 0))
                local botScreen = cam:WorldToViewportPoint(anchor - Vector3.new(0, boxH * 0.9, 0))

                if topScreen.Z > 0.2 and botScreen.Z > 0.2 then
                    boxH = math.max(18, math.abs(botScreen.Y - topScreen.Y))
                    boxW = boxH * 0.56
                    local cx = (topScreen.X + botScreen.X) * 0.5
                    local left = cx - boxW * 0.5
                    local right = cx + boxW * 0.5
                    local topY = math.min(topScreen.Y, botScreen.Y)
                    local botY = topY + boxH

                    if CombatConfig.EspBoxes then
                        local lenX = math.clamp(boxW * 0.28, 5, 16)
                        local lenY = math.clamp(boxH * 0.22, 5, 18)
                        -- Top-Left
                        SetCornerPair(entry, 1, left, topY, left + lenX, topY, mainCol)
                        SetCornerPair(entry, 2, left, topY, left, topY + lenY, mainCol)
                        -- Top-Right
                        SetCornerPair(entry, 3, right, topY, right - lenX, topY, mainCol)
                        SetCornerPair(entry, 4, right, topY, right, topY + lenY, mainCol)
                        -- Bottom-Left
                        SetCornerPair(entry, 5, left, botY, left + lenX, botY, mainCol)
                        SetCornerPair(entry, 6, left, botY, left, botY - lenY, mainCol)
                        -- Bottom-Right
                        SetCornerPair(entry, 7, right, botY, right - lenX, botY, mainCol)
                        SetCornerPair(entry, 8, right, botY, right, botY - lenY, mainCol)
                    else
                        for i = 1, 8 do
                            if entry.outlines[i] then entry.outlines[i].Visible = false end
                            if entry.corners[i] then entry.corners[i].Visible = false end
                        end
                    end

                    if CombatConfig.EspHealth and entry.hpBg and entry.hpFill then
                        local frac = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                        local barX = left - 5
                        PlaceGuiSegment(entry.hpBg, barX, topY - 1, barX, botY + 1, 3, nil)
                        local fillTop = botY - (boxH * frac)
                        PlaceGuiSegment(entry.hpFill, barX, fillTop, barX, botY, 1.5, Color3.fromHSV(frac * 0.34, 0.78, 0.96))
                    else
                        if entry.hpBg then entry.hpBg.Visible = false end
                        if entry.hpFill then entry.hpFill.Visible = false end
                    end

                    if CombatConfig.EspNames and entry.label then
                        local distMeters = math.floor((hrp.Position - camPos).Magnitude * 0.28 + 0.5)
                        entry.label.Text = string.format("%s | %dm", info.name, distMeters)
                        entry.label.Position = UDim2.fromOffset(cx, topY - 18)
                        entry.label.TextColor3 = vis and Color3.fromRGB(245, 248, 255) or Color3.fromRGB(205, 212, 224)
                        entry.label.Visible = true
                    elseif entry.label then
                        entry.label.Visible = false
                    end
                else
                    for i = 1, 8 do
                        if entry.outlines[i] then entry.outlines[i].Visible = false end
                        if entry.corners[i] then entry.corners[i].Visible = false end
                    end
                    if entry.hpBg then entry.hpBg.Visible = false end
                    if entry.hpFill then entry.hpFill.Visible = false end
                    if entry.label then entry.label.Visible = false end
                end
            end
        end
    end

    for model, entry in pairs(EspPool) do
        if not model.Parent then
            DestroyEspEntry(model)
        elseif not seen[model] then
            HideEspEntry(entry)
        end
    end
end
EspCtrl.Destroy = DestroyEspEntry
EspCtrl.Step = StepEspVisuals
end

local BhopCtrl = {}
do
local LastBhopStepAt = os.clock()
local LastBhopJumpAt = 0
local PendingJumpAssistAt = 0
local ObservedJumpVelY = nil
local rpBhop = RaycastParams.new()
rpBhop.FilterType = Enum.RaycastFilterType.Exclude
rpBhop.RespectCanCollide = true

local function StepSmoothBhop()
    local nowBhop = os.clock()
    local dt = math.clamp(nowBhop - LastBhopStepAt, 0.001, 0.05)
    LastBhopStepAt = nowBhop

    if not CombatConfig.BhopEnabled then
        PendingJumpAssistAt = 0
        return
    end
    local cam = workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    if not cam or not myChar then return end
    if UserInputService:GetFocusedTextBox() or LocalPlayer:GetAttribute("TacticalMenuOpen") == true then return end

    local hum = myChar:FindFirstChildOfClass("Humanoid")
    local hrp = myChar:FindFirstChild("HumanoidRootPart")
    if not hum or not hrp or hum.Health <= 0 then return end

    local vel = hrp.AssemblyLinearVelocity
    local inAirMat = hum.FloorMaterial == Enum.Material.Air
    if inAirMat and vel.Y > 12 and vel.Y < 58 then
        if not ObservedJumpVelY or vel.Y > ObservedJumpVelY then
            ObservedJumpVelY = math.clamp(vel.Y, 18, 46)
        end
    end

    if not UserInputService:IsKeyDown(Enum.KeyCode.Space) then
        PendingJumpAssistAt = 0
        return
    end

    local maxNormal = hum.WalkSpeed
    if maxNormal < 2 then return end

    local onGround = not inAirMat
    if not onGround and vel.Y <= 2.5 and (nowBhop - LastBhopJumpAt) > 0.14 then
        rpBhop.FilterDescendantsInstances = { myChar, cam }
        local floorHit = workspace:Raycast(hrp.Position, Vector3.new(0, -(hum.HipHeight + 2.35), 0), rpBhop)
        if floorHit and floorHit.Normal.Y > 0.5 then
            onGround = true
        end
    end

    -- Fallback only if game jump fatigue swallowed Jump/ChangeState on takeoff frame (keeps exact normal jump height)
    if PendingJumpAssistAt > 0 and (nowBhop - PendingJumpAssistAt) >= 0.015 then
        if vel.Y < 4 and (nowBhop - PendingJumpAssistAt) <= 0.08 then
            local fallbackY = ObservedJumpVelY
            if not fallbackY then
                if hum.UseJumpPower and hum.JumpPower > 8 then
                    fallbackY = hum.JumpPower
                elseif (not hum.UseJumpPower) and hum.JumpHeight > 0.5 then
                    fallbackY = math.sqrt(2 * workspace.Gravity * hum.JumpHeight)
                else
                    fallbackY = math.sqrt(2 * workspace.Gravity * 4.5)
                end
            end
            vel = Vector3.new(vel.X, fallbackY, vel.Z)
            hrp.AssemblyLinearVelocity = vel
        end
        PendingJumpAssistAt = 0
    end

    -- Trigger repeated normal-height jump on landing
    if onGround and (nowBhop - LastBhopJumpAt) > 0.14 then
        pcall(function()
            if not hum:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
                hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            end
        end)
        hum.Jump = false
        hum.Jump = true
        if hum:GetState() ~= Enum.HumanoidStateType.Jumping then
            pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
        LastBhopJumpAt = nowBhop
        PendingJumpAssistAt = nowBhop
    elseif not onGround then
        hum.Jump = false
    end

    -- Smooth camera-aligned WASD & strafe control while jumping / landing at strictly normal WalkSpeed
    local horiz = Vector3.new(vel.X, 0, vel.Z)
    local curSpeed = horiz.Magnitude
    if curSpeed > maxNormal * 1.45 or myChar:GetAttribute("OnRope") ~= nil then
        return
    end

    local isAirOrTakeoff = (not onGround) or (nowBhop - LastBhopJumpAt) < 0.07
    if not isAirOrTakeoff then return end

    local camLookFlat = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
    local camRightFlat = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
    if camLookFlat.Magnitude < 1e-4 or camRightFlat.Magnitude < 1e-4 then return end
    camLookFlat = camLookFlat.Unit
    camRightFlat = camRightFlat.Unit

    local fwd = (UserInputService:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
    local str = (UserInputService:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (UserInputService:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local rawWish = (camLookFlat * fwd) + (camRightFlat * str)
    local hasWasd = rawWish.Magnitude > 0.05

    local targetHoriz = nil
    if hasWasd then
        targetHoriz = rawWish.Unit * maxNormal
    elseif curSpeed > 1.0 then
        -- Camera mouse-turning strafe when only holding Space midair
        targetHoriz = camLookFlat * math.min(curSpeed, maxNormal)
    else
        return
    end

    local rate = hasWasd and 14 or 7.5
    local alpha = 1 - math.exp(-dt * rate)
    local newHoriz = horiz:Lerp(targetHoriz, alpha)
    if newHoriz.Magnitude > maxNormal then
        newHoriz = newHoriz.Unit * maxNormal
    end
    hrp.AssemblyLinearVelocity = Vector3.new(newHoriz.X, hrp.AssemblyLinearVelocity.Y, newHoriz.Z)
end
BhopCtrl.Step = StepSmoothBhop
end

local function StepCombatFovCircle()
    local cam = workspace.CurrentCamera
    local myChar = LocalPlayer.Character
    local show = CombatConfig.SilentAimEnabled and CombatConfig.ShowFov and cam ~= nil
    if show then
        local myHead = myChar and myChar:FindFirstChild("Head")
        local fovOrigin = (ThirdPersonEnabled and myHead and myHead.Position) or cam.CFrame.Position
        local aimPos = GetBestSilentAimTarget(fovOrigin)
        local hasTarget = aimPos ~= nil
        local col = hasTarget and Color3.fromRGB(110, 245, 165)
            or (CombatConfig.RageMode and Color3.fromRGB(255, 110, 215) or Color3.fromRGB(255, 85, 110))
        if FovDrawing then
            local vp = cam.ViewportSize
            FovDrawing.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
            FovDrawing.Radius = CombatConfig.FovRadius
            FovDrawing.Color = col
            FovDrawing.Visible = true
        elseif FovGuiCircle then
            local vp = cam.ViewportSize
            local d = CombatConfig.FovRadius * 2
            FovGuiCircle.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
            FovGuiCircle.Size = UDim2.fromOffset(d, d)
            if FovGuiStroke then FovGuiStroke.Color = col end
            FovGuiCircle.Visible = true
        end
    else
        if FovDrawing then FovDrawing.Visible = false end
        if FovGuiCircle then FovGuiCircle.Visible = false end
    end
    EspCtrl.Step(cam, LocalPlayer.Character)
    StepFirstPersonBuddy(cam, LocalPlayer.Character)
end

table.insert(Connections, RunService.RenderStepped:Connect(StepCombatFovCircle))
table.insert(Connections, RunService.Heartbeat:Connect(function(dt)
    RageCtrl.Step(dt)
    BhopCtrl.Step()
end))

SetThirdPerson = function(on)
    ThirdPersonEnabled = on == true
    pcall(function() RunService:UnbindFromRenderStep(ThirdPersonBindName) end)
    if ThirdPersonEnabled then
        RunService:BindToRenderStep(ThirdPersonBindName, Enum.RenderPriority.Camera.Value + 50, TpCtrl.Apply)
    else
        TpCtrl.Restore()
    end
    TpCtrl.Toast(ThirdPersonEnabled)
    if CombatHudRefreshFn then CombatHudRefreshFn() end
end

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if UserInputService:GetFocusedTextBox() then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed and not MenuExpanded then
        if CombatConfig.SilentAimEnabled and CombatConfig.RageMode then
            local cam = workspace.CurrentCamera
            local char = LocalPlayer.Character
            local head = char and char:FindFirstChild("Head")
            local origin = (head and head.Position) or (cam and cam.CFrame.Position)
            if origin then
                local _, aimModel = GetBestSilentAimTarget(origin)
                if aimModel then
                    RageCtrl.BeginOrKeep(aimModel)
                end
            end
        end
    elseif input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.RightShift then
            MenuExpanded = not MenuExpanded
            if CombatHudGui then
                local c = CombatHudGui:FindFirstChild("ConfigCard")
                if c then c.Visible = MenuExpanded end
            end
        elseif not gameProcessed then
            if input.KeyCode == Enum.KeyCode.V then
                SetThirdPerson(not ThirdPersonEnabled)
            elseif input.KeyCode == Enum.KeyCode.K then
                CombatConfig.SilentAimEnabled = not CombatConfig.SilentAimEnabled
                SavePersistentState()
                if CombatHudRefreshFn then CombatHudRefreshFn() end
            elseif input.KeyCode == Enum.KeyCode.P then
                CombatConfig.RageMode = not CombatConfig.RageMode
                if CombatConfig.RageMode then
                    CombatConfig.SilentAimEnabled = true
                end
                SavePersistentState()
                if CombatHudRefreshFn then CombatHudRefreshFn() end
            elseif input.KeyCode == Enum.KeyCode.L then
                CombatConfig.EspEnabled = not CombatConfig.EspEnabled
                SavePersistentState()
                if CombatHudRefreshFn then CombatHudRefreshFn() end
            elseif input.KeyCode == Enum.KeyCode.N then
                CombatConfig.NoSpreadRecoil = not CombatConfig.NoSpreadRecoil
                SavePersistentState()
                if CombatHudRefreshFn then CombatHudRefreshFn() end
            elseif input.KeyCode == Enum.KeyCode.J then
                CombatConfig.BhopEnabled = not CombatConfig.BhopEnabled
                SavePersistentState()
                if CombatHudRefreshFn then CombatHudRefreshFn() end
            end
        end
    end
end))

-- Periodically refresh React cosmetic UI stores cleanly (NO PlayerStateChanged or combat hooks!)
local SyncThread = task.spawn(function()
    task.wait(0.3)
    for remName in pairs(RemoteTransformMap) do
        HookRemoteConnections(remName)
    end
    BroadcastAllUnlockedStates()
    while true do
        task.wait(3.5)
        for remName in pairs(RemoteTransformMap) do
            HookRemoteConnections(remName)
        end
        SyncPlayerAndCharacterAttributes()
    end
end)

_G.YDX_FC_UNLOCK_CLEANUP = function()
    RageCtrl.End(false)
    pcall(task.cancel, SyncThread)
    DestroyActiveFirstPersonBuddy()
    SetThirdPerson(false)
    pcall(function() RunService:UnbindFromRenderStep(ThirdPersonBindName) end)
    TpCtrl.Restore()
    if FovDrawing then
        pcall(function() FovDrawing:Remove() end)
        FovDrawing = nil
    end
    for model in pairs(EspCtrl.Pool) do
        EspCtrl.Destroy(model)
    end
    if CombatHudGui then
        pcall(function() CombatHudGui:Destroy() end)
        CombatHudGui = nil
    end
    if _G.YDX_FC_REMOTE_HANDLERS then
        table.clear(_G.YDX_FC_REMOTE_HANDLERS)
    end
    if _G.YDX_FC_REMOTE_HANDLERS_BY_NAME then
        table.clear(_G.YDX_FC_REMOTE_HANDLERS_BY_NAME)
    end
    if type(ClientWeaponState) == "table" and _G.YDX_FC_PERF_ORIG then
        local PerfOrig = _G.YDX_FC_PERF_ORIG
        if PerfOrig.wantsShot then ClientWeaponState.wantsShot = PerfOrig.wantsShot end
        if PerfOrig.canFire then ClientWeaponState.canFire = PerfOrig.canFire end
        if PerfOrig.predictShot then ClientWeaponState.predictShot = PerfOrig.predictShot end
    end
    if RemoteTransformMap then
        RemoteTransformMap.KillCelebration = nil
        RemoteTransformMap.KillFeed = nil
    end
    pcall(function() RunService:UnbindFromRenderStep("YDX_FC_Aimbot") end)
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
end

-- Initial broadcast
PreloadAllEquippedSkins()
BroadcastAllUnlockedStates()
print("[FEARLESS CONTRACT] Unlock All + Silent Aim [K] + Rage [P] + Menu [RightShift] Loaded!")
