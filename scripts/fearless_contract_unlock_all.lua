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

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

if _G.YDX_FC_UNLOCK_CLEANUP then
    pcall(_G.YDX_FC_UNLOCK_CLEANUP)
end

-- ============================================================
-- 1. PERSISTENT STATE (SAVED ACROSS SERVERS & MATCHES)
-- ============================================================
local SAVE_FILE = "ydx_fearless_contract_unlock.json"

local PersistentState = {
    EquippedSkins = {},
    EquippedBuddies = {},
    SprayWheel = nil,
    EquippedCardId = nil,
    EquippedTitleId = "champion_2021",
    AgentPrefs = {},
    SelectedAgent = nil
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
-- 2. SAFE TABLE UNFREEZE HELPER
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
local ShopCatalog = SafeRequire(Config and Config:FindFirstChild("ShopCatalog"))
local AgentRegistry = SafeRequire(Config and Config:FindFirstChild("AgentRegistry"))
local GunBuddies = SafeRequire(Config and Config:FindFirstChild("GunBuddies"))
local PlayerCards = SafeRequire(Config and Config:FindFirstChild("PlayerCards"))
local Sprays = SafeRequire(Config and Config:FindFirstChild("Sprays"))
local Titles = SafeRequire(Config and Config:FindFirstChild("Titles"))
local WeaponConfig = SafeRequire(Config and Config:FindFirstChild("WeaponConfig"))
local AgentMasteryConfig = SafeRequire(Config and Config:FindFirstChild("AgentMasteryConfig"))

local SkinRules = SafeRequire(Logic and Logic:FindFirstChild("SkinRules"))
local BuddyRules = SafeRequire(Logic and Logic:FindFirstChild("BuddyRules"))
local SprayRules = SafeRequire(Logic and Logic:FindFirstChild("SprayRules"))
local ClientWeaponState = SafeRequire(Logic and Logic:FindFirstChild("ClientWeaponState"))

local PlayerScripts = LocalPlayer:WaitForChild("PlayerScripts", 10)
local ClientFolder = PlayerScripts and PlayerScripts:FindFirstChild("Client")
local ControllersFolder = ClientFolder and ClientFolder:FindFirstChild("Controllers")
local TacticalUIFolder = PlayerScripts and PlayerScripts:FindFirstChild("TacticalUI")

local SkinState = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("SkinState"))
local BuddyView = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("BuddyView"))
local SprayController = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("SprayController"))
local WeaponController = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("Weapon"))
local WeaponViewmodel = SafeRequire(ControllersFolder and ControllersFolder:FindFirstChild("WeaponViewmodel"))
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
        end
    end
end

-- Populate default EquippedSkins with current or standard skins if missing
if SkinCatalog and type(SkinCatalog.standardByWeapon) == "table" then
    for weaponId, stdSkinId in pairs(SkinCatalog.standardByWeapon) do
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

    -- F. Patch SkinRules.selectedSkin so any fallback query uses our PersistentState.EquippedSkins
    if SkinRules then
        Unfreeze(SkinRules)
        local origSelectedSkin = SkinRules.selectedSkin
        SkinRules.selectedSkin = function(weaponId, equippedMap, standardMap)
            local custom = PersistentState.EquippedSkins[weaponId]
            if type(custom) == "string" and SkinRules.isValidPair(weaponId, custom) then
                return custom
            end
            if type(equippedMap) == "table" and type(equippedMap[weaponId]) == "string" and SkinRules.isValidPair(weaponId, equippedMap[weaponId]) then
                return equippedMap[weaponId]
            end
            return origSelectedSkin(weaponId, equippedMap, standardMap)
        end
        SkinRules.isEquipped = function(weaponId, skinId, equippedMap)
            local active = PersistentState.EquippedSkins[weaponId] or (type(equippedMap) == "table" and equippedMap[weaponId])
            return active == skinId and SkinRules.isValidPair(weaponId, skinId)
        end
    end

    -- G. Patch ClientWeaponState.equipped & applyServerState so in-match guns always have our equipped skinId!
    if ClientWeaponState then
        Unfreeze(ClientWeaponState)
        local origEquipped = ClientWeaponState.equipped
        if type(origEquipped) == "function" then
            ClientWeaponState.equipped = function(stateTbl, ...)
                local slotData = origEquipped(stateTbl, ...)
                if type(slotData) == "table" and type(slotData.id) == "string" then
                    local customSkin = PersistentState.EquippedSkins[slotData.id]
                    if type(customSkin) == "string" and customSkin ~= "" then
                        Unfreeze(slotData)
                        slotData.skinId = customSkin
                    end
                end
                return slotData
            end
        end
        local origApplyServerState = ClientWeaponState.applyServerState
        if type(origApplyServerState) == "function" then
            ClientWeaponState.applyServerState = function(stateTbl, snapshot, ...)
                if type(snapshot) == "table" and type(snapshot.slots) == "table" then
                    for _, slotEntry in pairs(snapshot.slots) do
                        if type(slotEntry) == "table" and type(slotEntry.id) == "string" then
                            local customSkin = PersistentState.EquippedSkins[slotEntry.id]
                            if type(customSkin) == "string" and customSkin ~= "" then
                                Unfreeze(slotEntry)
                                slotEntry.skinId = customSkin
                            end
                        end
                    end
                end
                local res = origApplyServerState(stateTbl, snapshot, ...)
                if type(stateTbl) == "table" and type(stateTbl.slots) == "table" then
                    for _, slotEntry in pairs(stateTbl.slots) do
                        if type(slotEntry) == "table" and type(slotEntry.id) == "string" then
                            local customSkin = PersistentState.EquippedSkins[slotEntry.id]
                            if type(customSkin) == "string" and customSkin ~= "" then
                                Unfreeze(slotEntry)
                                slotEntry.skinId = customSkin
                            end
                        end
                    end
                end
                return res
            end
        end
    end
end

PatchCatalogsAndRules()

-- ============================================================
-- 6. STATE PAYLOAD BUILDERS (FOR REACT UI & CONTROLLERS)
-- ============================================================
local function BuildUnlockedShopState(baseState)
    local dailyOffers = (type(baseState) == "table" and type(baseState.dailyOffers) == "table") and baseState.dailyOffers or {}
    local dailyResetAt = (type(baseState) == "table" and type(baseState.dailyResetAt) == "number") and baseState.dailyResetAt or (os.time() + 86400)

    return {
        loaded = true,
        busy = false,
        error = nil,
        notice = nil,
        gems = 999999,
        dailyEarned = 1140,
        dailyCap = 1140,
        groupGranted = true,
        allAgentsPass = true,
        weeklyAgent = (type(baseState) == "table" and baseState.weeklyAgent) or "Vane",
        ownedAgents = table.clone(AllAgentIds),
        ownedBundles = table.clone(AllBundleIds),
        ownedSkins = table.clone(AllSkinIds),
        ownedCards = table.clone(AllCardIds),
        agentRentals = {},
        dailyOffers = dailyOffers,
        dailyResetAt = dailyResetAt
    }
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

local function BuildUnlockedSkinState()
    return {
        loaded = true,
        saving = false,
        error = nil,
        equipped = table.clone(PersistentState.EquippedSkins)
    }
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

-- ============================================================
-- 7. SYNC ATTRIBUTES, CONTROLLERS & FIRST-PERSON VIEWMODEL
-- ============================================================
local ActiveFirstPersonBuddy = nil
local ActiveFirstPersonBuddyModel = nil
local ActiveFirstPersonBuddyKey = nil
local LastBuddyStepAt = os.clock()

local function GetCurrentWieldedWeaponId()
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

local function SyncPlayerAndCharacterAttributes()
    pcall(function()
        if PersistentState.EquippedCardId then
            LocalPlayer:SetAttribute("PlayerCardId", PersistentState.EquippedCardId)
        end
        if PersistentState.EquippedTitleId then
            LocalPlayer:SetAttribute("TitleId", PersistentState.EquippedTitleId)
        end
        LocalPlayer:SetAttribute("AccountLevel", 500)
        LocalPlayer:SetAttribute("Level", 500)
        LocalPlayer:SetAttribute("MasteryFlourish", 3)
        LocalPlayer:SetAttribute("MasteryActLevel", 10)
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
                    if type(slotData) == "table" and type(slotData.id) == "string" then
                        local customSkin = PersistentState.EquippedSkins[slotData.id]
                        if type(customSkin) == "string" and customSkin ~= "" then
                            Unfreeze(slotData)
                            slotData.skinId = customSkin
                        end
                    end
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
local IsFiringSynthetic = false

local function FireRemoteClientListeners(remoteName, payload)
    pcall(function()
        local rem = Remotes:FindFirstChild(remoteName)
        if not rem or not rem:IsA("RemoteEvent") then return end

        IsFiringSynthetic = true
        if type(firesignal) == "function" then
            pcall(firesignal, rem.OnClientEvent, payload)
        elseif type(getconnections) == "function" then
            for _, conn in ipairs(getconnections(rem.OnClientEvent)) do
                if conn.Function then
                    task.spawn(pcall, conn.Function, payload)
                elseif type(conn.Fire) == "function" then
                    task.spawn(pcall, conn.Fire, conn, payload)
                end
            end
        end
        IsFiringSynthetic = false
    end)
end

local function BroadcastAllUnlockedStates()
    FireRemoteClientListeners("ShopState", BuildUnlockedShopState())
    FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
    FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
    FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
    FireRemoteClientListeners("SprayState", BuildUnlockedSprayState())
    FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
    FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())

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
-- 9. HOOK INCOMING SERVER EVENTS & OUTGOING ACTIONS (__namecall)
-- ============================================================
local RemoteTransformMap = {
    ShopState = BuildUnlockedShopState,
    AgentMasteryState = BuildUnlockedMasteryState,
    SkinState = function() return BuildUnlockedSkinState() end,
    BuddyState = function() return BuildUnlockedBuddyState() end,
    SprayState = function() return BuildUnlockedSprayState() end,
    PlayerCardState = function() return BuildUnlockedCardState() end,
    ProgressionState = BuildUnlockedProgressionState,
    PlayerStateChanged = function(snapshot)
        if type(snapshot) == "table" and type(snapshot.slots) == "table" then
            for _, slotData in pairs(snapshot.slots) do
                if type(slotData) == "table" and type(slotData.id) == "string" then
                    local customSkin = PersistentState.EquippedSkins[slotData.id]
                    if type(customSkin) == "string" and customSkin ~= "" then
                        Unfreeze(slotData)
                        slotData.skinId = customSkin
                    end
                end
            end
        end
        return snapshot
    end
}

-- Wrap existing OnClientEvent connections on our target remotes
local WrappedConnections = setmetatable({}, { __mode = "k" })
local function HookRemoteConnections(remoteName, transformFn)
    pcall(function()
        local rem = Remotes:FindFirstChild(remoteName)
        if not rem or not rem:IsA("RemoteEvent") then return end
        if type(getconnections) ~= "function" then return end

        for _, conn in ipairs(getconnections(rem.OnClientEvent)) do
            local fn = conn.Function
            if fn and not WrappedConnections[fn] then
                WrappedConnections[fn] = true
                -- Rebind connection with transformed payload
                pcall(function()
                    conn:Disable()
                    local newConn = rem.OnClientEvent:Connect(function(payload, ...)
                        if IsFiringSynthetic then
                            return fn(payload, ...)
                        end
                        local transformed = transformFn(payload)
                        return fn(transformed, ...)
                    end)
                    if newConn and type(getconnections) == "function" then
                        for _, c2 in ipairs(getconnections(rem.OnClientEvent)) do
                            if c2.Function then
                                WrappedConnections[c2.Function] = true
                            end
                        end
                    end
                end)
            end
        end
    end)
end

for remName, transformFn in pairs(RemoteTransformMap) do
    HookRemoteConnections(remName, transformFn)
end

-- Also patch TacticalUI.bridge.onRemote so any newly mounted React screen gets transformed states
if Bridge and type(Bridge.onRemote) == "function" then
    Unfreeze(Bridge)
    local origOnRemote = Bridge.onRemote
    Bridge.onRemote = function(remoteName, callback)
        local transformFn = RemoteTransformMap[remoteName]
        if transformFn and type(callback) == "function" then
            local wrapped = function(payload, ...)
                if not IsFiringSynthetic then
                    payload = transformFn(payload)
                end
                return callback(payload, ...)
            end
            WrappedConnections[wrapped] = true
            local conn = origOnRemote(remoteName, wrapped)
            -- Immediately emit unlocked state on mount
            task.defer(function()
                pcall(callback, transformFn(nil))
            end)
            return conn
        end
        return origOnRemote(remoteName, callback)
    end
end

-- Hook __namecall to intercept FireServer on SkinAction, BuddyAction, SprayAction, PlayerCardAction, TitleAction, AgentMasteryAction, ShopAction, AgentSelect
if not _G.YDX_FC_NAMECALL_HOOKED and type(hookmetamethod) == "function" then
    _G.YDX_FC_NAMECALL_HOOKED = true
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()

        if method == "FireServer" and typeof(self) == "Instance" and self:IsA("RemoteEvent") then
            local name = self.Name
            local args = { ... }

            -- 1. SkinAction: ("Equip" | "Retry" | "Sync", weaponId, skinId)
            if name == "SkinAction" then
                local action = args[1]
                local weaponId = args[2]
                local skinId = args[3]
                if (action == "Equip" or action == "Retry") and type(weaponId) == "string" and type(skinId) == "string" then
                    PersistentState.EquippedSkins[weaponId] = skinId
                    SavePersistentState()
                    task.defer(function()
                        FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
                        ForceRefreshInMatchWeapons()
                    end)
                    -- Still allow standard skins to sync if server owns them, or swallow if locked to prevent error toast
                    return nil
                elseif action == "Sync" then
                    task.defer(function()
                        FireRemoteClientListeners("SkinState", BuildUnlockedSkinState())
                        ForceRefreshInMatchWeapons()
                    end)
                end

            -- 2. BuddyAction: ({ op = "equip" | "unequip", weaponId = ..., buddyId = ... })
            elseif name == "BuddyAction" then
                local data = args[1]
                if type(data) == "table" then
                    if data.op == "equip" and type(data.weaponId) == "string" and type(data.buddyId) == "string" then
                        PersistentState.EquippedBuddies[data.weaponId] = data.buddyId
                        SavePersistentState()
                        task.defer(function()
                            SyncPlayerAndCharacterAttributes()
                            FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
                            if BuddyView and BuddyView.Changed then
                                BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                            end
                        end)
                        return nil
                    elseif data.op == "unequip" and type(data.weaponId) == "string" then
                        PersistentState.EquippedBuddies[data.weaponId] = nil
                        SavePersistentState()
                        task.defer(function()
                            SyncPlayerAndCharacterAttributes()
                            FireRemoteClientListeners("BuddyState", BuildUnlockedBuddyState())
                            if BuddyView and BuddyView.Changed then
                                BuddyView.Changed:Fire(BuildUnlockedBuddyState())
                            end
                        end)
                        return nil
                    end
                end

            -- 3. SprayAction: ({ op = "equip" | "cast", slot = ..., sprayId = ..., aim = ... })
            elseif name == "SprayAction" then
                local data = args[1]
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
                        return nil
                    elseif data.op == "cast" then
                        task.defer(CastLocal3DSpray, data.slot)
                        -- Also pass through to server in case it's a starter spray
                    end
                end

            -- 4. PlayerCardAction: ("Equip" | "Retry" | "Sync", cardId)
            elseif name == "PlayerCardAction" then
                local action = args[1]
                local cardId = args[2]
                if (action == "Equip" or action == "Retry") and type(cardId) == "string" then
                    PersistentState.EquippedCardId = cardId
                    SavePersistentState()
                    task.defer(function()
                        LocalPlayer:SetAttribute("PlayerCardId", cardId)
                        FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
                    end)
                    return nil
                elseif action == "Sync" then
                    task.defer(function()
                        FireRemoteClientListeners("PlayerCardState", BuildUnlockedCardState())
                    end)
                end

            -- 5. TitleAction: ("Equip", titleId)
            elseif name == "TitleAction" then
                local action = args[1]
                local titleId = args[2]
                if action == "Equip" and type(titleId) == "string" then
                    PersistentState.EquippedTitleId = titleId
                    SavePersistentState()
                    task.defer(function()
                        LocalPlayer:SetAttribute("TitleId", titleId)
                        FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())
                    end)
                    return nil
                end

            -- 6. AgentMasteryAction: ({ op = "equipId" | "sync" | "buyStage" | "buyContractTier", agentId = ..., kind = ..., value = ..., slot = ... })
            elseif name == "AgentMasteryAction" then
                local data = args[1]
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
                            FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
                            FireRemoteClientListeners("ProgressionState", BuildUnlockedProgressionState())
                        end)
                        return nil
                    elseif data.op == "sync" or data.op == "buyStage" or data.op == "buyContractTier" or data.op == "markRead" then
                        task.defer(function()
                            FireRemoteClientListeners("AgentMasteryState", BuildUnlockedMasteryState())
                        end)
                        if data.op ~= "sync" then
                            return nil
                        end
                    end
                end

            -- 7. ShopAction: ("EquipBundle" | "Sync" | "Retry" | "BuyBundleGems" | "UnlockAgent" | "RentAgent" | "BuyDailySkin" | "BuyDailyCard", id)
            elseif name == "ShopAction" then
                local action = args[1]
                local targetId = args[2]
                if action == "EquipBundle" and type(targetId) == "string" then
                    -- Equip all skins, card, and title in that bundle!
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
                    return nil
                elseif action == "Sync" or action == "Retry" then
                    task.defer(BroadcastAllUnlockedStates)
                elseif action == "UnlockAgent" or action == "RentAgent" or action == "BuyBundleGems" or action == "BuyDailySkin" or action == "BuyDailyCard" then
                    task.defer(BroadcastAllUnlockedStates)
                    return nil
                end

            -- 8. AgentSelect: ({ action = "Hover" | "Lock", agent = agentId })
            elseif name == "AgentSelect" then
                local data = args[1]
                if type(data) == "table" and type(data.agent) == "string" then
                    PersistentState.SelectedAgent = data.agent
                    SavePersistentState()
                    task.defer(function()
                        LocalPlayer:SetAttribute("Agent", data.agent)
                        if data.action == "Lock" then
                            LocalPlayer:SetAttribute("AgentLocked", true)
                        end
                    end)
                end
            end
        end

        return oldNamecall(self, ...)
    end)
end

-- ============================================================
-- 10. CONTINUOUS IN-MATCH VIEWMODEL & CHARM ENFORCEMENT LOOP
-- ============================================================
local Connections = {}

-- Maintain First-Person Gun Buddy attachment on the active viewmodel in workspace.CurrentCamera
local function StepFirstPersonViewmodelAndBuddy()
    local char = LocalPlayer.Character
    local wepId = GetCurrentWieldedWeaponId()
    local desiredSkinId = PersistentState.EquippedSkins[wepId]
    local desiredBuddyId = PersistentState.EquippedBuddies[wepId]

    if char then
        if type(desiredSkinId) == "string" and desiredSkinId ~= "" and char:GetAttribute("EquippedSkinId") ~= desiredSkinId then
            char:SetAttribute("EquippedSkinId", desiredSkinId)
        end
        local bAttr = type(desiredBuddyId) == "string" and desiredBuddyId or ""
        if char:GetAttribute("EquippedBuddyId") ~= bAttr then
            char:SetAttribute("EquippedBuddyId", bAttr)
        end
        if char:GetAttribute("TeamChampion") ~= true then
            char:SetAttribute("TeamChampion", true)
        end
    end

    -- Enforce slots skinId in WeaponController.state()
    if WeaponController and type(WeaponController.state) == "function" then
        local ok, st = pcall(WeaponController.state)
        if ok and type(st) == "table" and type(st.slots) == "table" then
            local changedSlotSkin = false
            for _, slotData in pairs(st.slots) do
                if type(slotData) == "table" and type(slotData.id) == "string" then
                    local customSkin = PersistentState.EquippedSkins[slotData.id]
                    if type(customSkin) == "string" and customSkin ~= "" and slotData.skinId ~= customSkin then
                        Unfreeze(slotData)
                        slotData.skinId = customSkin
                        changedSlotSkin = true
                    end
                end
            end
            if changedSlotSkin and SkinState and SkinState.changed then
                pcall(function()
                    SkinState.changed:Fire(BuildUnlockedSkinState())
                end)
            end
        end
    end
end

table.insert(Connections, RunService.RenderStepped:Connect(StepFirstPersonViewmodelAndBuddy))

table.insert(Connections, LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.2)
    SyncPlayerAndCharacterAttributes()
    ForceRefreshInMatchWeapons()
end))

-- Periodically ensure newly created React listeners are hooked & synced
local SyncThread = task.spawn(function()
    task.wait(0.3)
    BroadcastAllUnlockedStates()
    while true do
        task.wait(2.5)
        for remName, transformFn in pairs(RemoteTransformMap) do
            HookRemoteConnections(remName, transformFn)
        end
        SyncPlayerAndCharacterAttributes()
    end
end)

_G.YDX_FC_UNLOCK_CLEANUP = function()
    pcall(task.cancel, SyncThread)
    for _, c in ipairs(Connections) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(Connections)
end

-- Initial broadcast
BroadcastAllUnlockedStates()
print("[FEARLESS CONTRACT UNLOCK ALL] Loaded! All Skins, Gun Buddies, Agents, Mastery Stages, Cards, Sprays & Titles Unlocked!")
