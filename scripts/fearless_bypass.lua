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

local xxi26 = game:GetService("Players")
local xgo45 = game:GetService("ReplicatedStorage")
local xzx99 = game:GetService("RunService")
local xej75 = game:GetService("HttpService")
local xko60 = game:GetService("UserInputService")
local xii75 = game:GetService("TweenService")
local xgj73 = game:GetService("Debris")
local xkx12 = game:GetService("ContentProvider")

local LocalPlayer = xxi26.LocalPlayer
while not LocalPlayer do
    xxi26.PlayerAdded:Wait()
    LocalPlayer = xxi26.LocalPlayer
end

if _G.YDX_FC_UNLOCK_CLEANUP then
    pcall(_G.YDX_FC_UNLOCK_CLEANUP)
end

-- ============================================================
-- 1. PERSISTENT STATE (SAVED ACROSS SERVERS & MATCHES)
-- ============================================================
local xqs39 = "ydx_fearless_contract_unlock.json"

local xnf87 = {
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

local function xyh98()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(xqs39) then
            local xkv22 = readfile(xqs39)
            if type(xkv22) == "string" and #xkv22 > 2 then
                local xtw74 = xej75:JSONDecode(xkv22)
                if type(xtw74) == "table" then
                    if type(xtw74.EquippedSkins) == "table" then
                        for k, v in pairs(xtw74.EquippedSkins) do
                            xnf87.EquippedSkins[tostring(k)] = tostring(v)
                        end
                    end
                    if type(xtw74.EquippedVariantsBySkin) == "table" then
                        for k, v in pairs(xtw74.EquippedVariantsBySkin) do
                            if type(v) == "string" or type(v) == "number" then
                                xnf87.EquippedVariantsBySkin[tostring(k)] = v
                            end
                        end
                    end
                    if type(xtw74.EquippedVariantsByWeapon) == "table" then
                        for k, v in pairs(xtw74.EquippedVariantsByWeapon) do
                            if type(v) == "string" or type(v) == "number" then
                                xnf87.EquippedVariantsByWeapon[tostring(k)] = v
                            end
                        end
                    end
                    if type(xtw74.EquippedBuddies) == "table" then
                        for k, v in pairs(xtw74.EquippedBuddies) do
                            xnf87.EquippedBuddies[tostring(k)] = tostring(v)
                        end
                    end
                    if type(xtw74.SprayWheel) == "table" and #xtw74.SprayWheel >= 4 then
                        xnf87.SprayWheel = {
                            tostring(xtw74.SprayWheel[1]),
                            tostring(xtw74.SprayWheel[2]),
                            tostring(xtw74.SprayWheel[3]),
                            tostring(xtw74.SprayWheel[4])
                        }
                    end
                    if type(xtw74.EquippedCardId) == "string" and xtw74.EquippedCardId ~= "" then
                        xnf87.EquippedCardId = xtw74.EquippedCardId
                    end
                    if type(xtw74.EquippedTitleId) == "string" then
                        xnf87.EquippedTitleId = xtw74.EquippedTitleId
                    end
                    if type(xtw74.AgentPrefs) == "table" then
                        xnf87.AgentPrefs = xtw74.AgentPrefs
                    end
                    if type(xtw74.SelectedAgent) == "string" and xtw74.SelectedAgent ~= "" then
                        xnf87.SelectedAgent = xtw74.SelectedAgent
                    end
                    if type(xtw74.Combat) == "table" then
                        if type(xtw74.Combat.SilentAimEnabled) == "boolean" then
                            xnf87.Combat.SilentAimEnabled = xtw74.Combat.SilentAimEnabled
                        end
                        if tonumber(xtw74.Combat.FovRadius) then
                            xnf87.Combat.FovRadius = math.clamp(math.floor(tonumber(xtw74.Combat.FovRadius)), 40, 450)
                        end
                        if tonumber(xtw74.Combat.AimbotSmoothing) then
                            xnf87.Combat.AimbotSmoothing = math.clamp(tonumber(xtw74.Combat.AimbotSmoothing), 0.02, 1)
                        end
                        if tonumber(xtw74.Combat.TriggerRange) then
                            xnf87.Combat.TriggerRange = math.clamp(math.floor(tonumber(xtw74.Combat.TriggerRange)), 20, 500)
                        end
                        if type(xtw74.Combat.ShowFov) == "boolean" then
                            xnf87.Combat.ShowFov = xtw74.Combat.ShowFov
                        end
                        if type(xtw74.Combat.WallCheck) == "boolean" then
                            xnf87.Combat.WallCheck = xtw74.Combat.WallCheck
                        end
                        if xtw74.Combat.AimBone == "Smart" or xtw74.Combat.AimBone == "Head" or xtw74.Combat.AimBone == "Body" then
                            xnf87.Combat.AimBone = xtw74.Combat.AimBone
                        end
                        for _, bk in ipairs({ "RageMode", "NoSpreadRecoil", "EspEnabled", "EspBoxes", "EspHealth", "EspNames", "EspChams", "BhopEnabled", "RapidFire", "SkinKillFx", "SkinFinisher", "Aimbot", "TriggerBot", "TargetLead" }) do
                            if type(xtw74.Combat[bk]) == "boolean" then
                                xnf87.Combat[bk] = xtw74.Combat[bk]
                            end
                        end
                    end
                end
            end
        end
    end)
end

local function xao76()
    pcall(function()
        if type(writefile) == "function" then
            writefile(xqs39, xej75:JSONEncode(xnf87))
        end
    end)
end

xyh98()

-- Setup queue_on_teleport so match teleports / router teleports auto-reload Unlock All
if not _G.YDX_FC_TELEPORT_QUEUED then
    _G.YDX_FC_TELEPORT_QUEUED = true
    pcall(function()
        local xle16 = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
        if type(xle16) == "function" then
            LocalPlayer.OnTeleport:Connect(function()
                pcall(function()
                    xle16([[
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
local function xus57(tbl)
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

local xuh83 = (type(getthreadidentity) == "function" and getthreadidentity)
    or (type(getidentity) == "function" and getidentity)
    or (type(syn) == "table" and type(syn.get_thread_identity) == "function" and syn.get_thread_identity)
local xlq21 = (type(setthreadidentity) == "function" and setthreadidentity)
    or (type(setidentity) == "function" and setidentity)
    or (type(syn) == "table" and type(syn.set_thread_identity) == "function" and syn.set_thread_identity)

local function xem36(fn, ...)
    local xhp35 = nil
    if xuh83 and xlq21 then
        local ok, xyu30 = pcall(xuh83)
        if ok and type(xyu30) == "number" and xyu30 > 2 then
            xhp35 = xyu30
            pcall(xlq21, 2)
        end
    end
    local res = table.pack(pcall(fn, ...))
    if xhp35 and xlq21 then
        pcall(xlq21, xhp35)
    end
    if not res[1] then
        return false, res[2]
    end
    return true, table.unpack(res, 2, res.n)
end

_G.YDX_FC_ORIG_FUNCS = _G.YDX_FC_ORIG_FUNCS or setmetatable({}, { __mode = "k" })
local function xrz34(obj, key)
    if type(obj) ~= "table" then return nil end
    local xod85 = _G.YDX_FC_ORIG_FUNCS[obj]
    if not xod85 then
        xod85 = {}
        _G.YDX_FC_ORIG_FUNCS[obj] = xod85
    end
    if xod85[key] == nil and type(obj[key]) == "function" then
        xod85[key] = obj[key]
    end
    return xod85[key]
end

-- ============================================================
-- 3. RESOLVE GAME MODULES (SHARED & CLIENT CONTROLLERS)
-- ============================================================
local xvm46 = xgo45:WaitForChild("Shared", 15)
local xla66 = xgo45:WaitForChild("Remotes", 15)
if not xvm46 or not xla66 then
    warn("[FC Unlock All] Shared or Remotes folder not found!")
    return
end

local xvz65 = xvm46:WaitForChild("Config", 10)
local xme61 = xvm46:WaitForChild("Logic", 10)

local function xbq56(xsc63)
    if not xsc63 then return nil end
    local ok, xns44 = pcall(require, xsc63)
    if ok then return xns44 end
    return nil
end

local xaf49 = xbq56(xvm46:FindFirstChild("Net"))
local xtg61 = xbq56(xvz65 and xvz65:FindFirstChild("SkinCatalog"))
local xmg59 = xbq56(xvz65 and xvz65:FindFirstChild("SkinModels"))
local xpa58 = xbq56(xvz65 and xvz65:FindFirstChild("ShopCatalog"))
local xqb44 = xbq56(xvz65 and xvz65:FindFirstChild("AgentRegistry"))
local xdo21 = xbq56(xvz65 and xvz65:FindFirstChild("GunBuddies"))
local xdz22 = xbq56(xvz65 and xvz65:FindFirstChild("PlayerCards"))
local xru15 = xbq56(xvz65 and xvz65:FindFirstChild("Sprays"))
local Titles = xbq56(xvz65 and xvz65:FindFirstChild("Titles"))
local xql47 = xbq56(xvz65 and xvz65:FindFirstChild("WeaponConfig"))
local xyg54 = xbq56(xvz65 and xvz65:FindFirstChild("AgentMasteryConfig"))
local xgv17 = xbq56(xvz65 and xvz65:FindFirstChild("SkinsData"))

local xay93 = xbq56(xme61 and xme61:FindFirstChild("SkinRules"))
local xtv56 = xbq56(xme61 and xme61:FindFirstChild("BuddyRules"))
local xst17 = xbq56(xme61 and xme61:FindFirstChild("SprayRules"))
local xnh74 = xbq56(xme61 and xme61:FindFirstChild("ClientWeaponState"))
local xhm11 = xbq56(xme61 and xme61:FindFirstChild("Hitbox"))
local xoc54 = xbq56(xme61 and xme61:FindFirstChild("HitboxConfig"))
local xun49 = xbq56(xme61 and xme61:FindFirstChild("Spread"))
local xxa35 = xbq56(xme61 and xme61:FindFirstChild("Recoil"))
local xoh37 = xbq56(xme61 and xme61:FindFirstChild("ShotDirection"))
local xdw67 = xbq56(xme61 and xme61:FindFirstChild("CameraRecoil"))
local xqp85 = xbq56(xme61 and xme61:FindFirstChild("AbilityStatus"))
local xem84 = xbq56(xme61 and xme61:FindFirstChild("WeaponModifiers"))

local xvi22 = LocalPlayer:WaitForChild("PlayerScripts", 10)
local xyr96 = xvi22 and xvi22:FindFirstChild("Client")
local xvr17 = xyr96 and xyr96:FindFirstChild("Controllers")
local xyc21 = xyr96 and xyr96:FindFirstChild("Hud")
local xbz56 = xvi22 and xvi22:FindFirstChild("TacticalUI")

local xsa68 = xbq56(xvr17 and xvr17:FindFirstChild("SkinState"))
local xtz43 = xbq56(xvr17 and xvr17:FindFirstChild("BuddyView"))
local xfc94 = xbq56(xvr17 and xvr17:FindFirstChild("SprayController"))
local xit62 = xbq56(xvr17 and xvr17:FindFirstChild("Weapon"))
local xcj54 = xbq56(xvr17 and xvr17:FindFirstChild("WeaponViewmodel"))
local xkt29 = xbq56(xyc21 and xyc21:FindFirstChild("Crosshair"))
local xcu99 = nil
if xyr96 then
    for _, child in ipairs(xyr96:GetDescendants()) do
        if child:IsA("ModuleScript") then
            local xns44 = xbq56(child)
            if type(xns44) == "table" then
                if not xcu99 and type(xns44.addRecoil) == "function" and type(xns44.aimCFrame) == "function" then
                    xcu99 = xns44
                end
                if not xkt29 and child.Name == "Crosshair" and type(xns44.setError) == "function" then
                    xkt29 = xns44
                end
            end
        end
    end
end
local xrj31 = xoh37 and xrz34(xoh37, "compute") or nil
local xqn72 = xun49 and xrz34(xun49, "totalError") or nil
local xde30 = xxa35 and xrz34(xxa35, "offset") or nil
local xnv85 = xbq56(xbz56 and xbz56:FindFirstChild("bridge"))
local xqa98 = xbq56(xbz56 and xbz56:FindFirstChild("cards"))
local xrv22 = xbq56(xbz56 and xbz56:FindFirstChild("titles"))

-- ============================================================
-- 4. COLLECT ALL CATALOG IDs & INITIALIZE DEFAULTS
-- ============================================================
local xgr24 = {}
local xxg63 = {}
local xjl82 = {}
local xoa58 = {}
local xsf10 = {}
local xda73 = {}
local xck21 = {}
local xii43 = {}

local function xlo34(skinId, weaponId, vEntry, fallbackIdx)
    local xle46 = nil
    if type(vEntry) == "table" then
        xle46 = vEntry.id or vEntry.variantId or vEntry.chromaId or vEntry.colorId or vEntry.key or vEntry.name or fallbackIdx
    elseif type(vEntry) == "string" or type(vEntry) == "number" then
        xle46 = vEntry
    end
    if xle46 == nil then return end
    local xtc98 = xsf10[skinId]
    if not xtc98 then
        xtc98 = {}
        xsf10[skinId] = xtc98
    end
    if not table.find(xtc98, xle46) then
        table.insert(xtc98, xle46)
    end
    if not xck21[xle46] then
        xck21[xle46] = true
        table.insert(xda73, xle46)
    end
    xii43[xle46] = { skinId = skinId, weaponId = weaponId }
end

if xtg61 and type(xtg61.all) == "table" then
    for _, skin in ipairs(xtg61.all) do
        if type(skin) == "table" and type(skin.id) == "string" then
            table.insert(xgr24, skin.id)
            xxg63[skin.id] = skin
            if skin.skinline == "Standard" then
                xjl82[skin.weaponId] = skin.id
            else
                -- Keep track of a cool non-standard skin per weapon if user hasn't picked one yet
                if not xoa58[skin.weaponId] then
                    xoa58[skin.weaponId] = skin.id
                end
            end
            for _, fieldName in ipairs({ "variants", "chromas", "colors", "colorVariants", "styles" }) do
                local xsj72 = skin[fieldName]
                if type(xsj72) == "table" then
                    for idx, vEntry in pairs(xsj72) do
                        xlo34(skin.id, skin.weaponId, vEntry, idx)
                    end
                end
            end
        end
    end
end

if xtg61 and type(xtg61) == "table" then
    for _, mapKey in ipairs({ "variantsBySkin", "chromasBySkin", "colorsBySkin" }) do
        local xxa47 = xtg61[mapKey]
        if type(xxa47) == "table" then
            for skinId, xtc98 in pairs(xxa47) do
                if type(xtc98) == "table" then
                    local xon97 = xxg63[skinId]
                    local xgy16 = xon97 and xon97.weaponId
                    for idx, vEntry in pairs(xtc98) do
                        xlo34(skinId, xgy16, vEntry, idx)
                    end
                end
            end
        end
    end
end

-- Populate default EquippedSkins with current or standard skins if missing
if xtg61 and type(xtg61.standardByWeapon) == "table" then
    for weaponId, stdSkinId in pairs(xtg61.standardByWeapon) do
        if not xjl82[weaponId] then
            xjl82[weaponId] = stdSkinId
        end
        if not xnf87.EquippedSkins[weaponId] or not xxg63[xnf87.EquippedSkins[weaponId]] then
            xnf87.EquippedSkins[weaponId] = stdSkinId
        end
    end
end

local xyt18 = { "Vane", "Ruina", "Mudie", "Naima", "Nihong", "Heimeng", "Yelu", "Weisi", "Xiasi", "Guinaifen" }
if xqb44 and type(xqb44.ids) == "function" then
    local ok, ids = pcall(xqb44.ids)
    if ok and type(ids) == "table" and #ids > 0 then
        xyt18 = ids
    end
end

local xck24 = { "champions_2021_bundle", "guinaifen_solarstride_bundle", "forsaken_bundle" }
if xpa58 and type(xpa58.BUNDLES) == "table" then
    xck24 = {}
    for _, b in ipairs(xpa58.BUNDLES) do
        if type(b) == "table" and type(b.id) == "string" then
            table.insert(xck24, b.id)
        end
    end
end

local xhd11 = {}
if xdz22 and type(xdz22) == "table" then
    for _, c in ipairs(xdz22) do
        if type(c) == "table" and type(c.id) == "string" then
            table.insert(xhd11, c.id)
        end
    end
end
if not xnf87.EquippedCardId then
    local xlz60 = LocalPlayer:GetAttribute("PlayerCardId")
    if type(xlz60) == "string" and xlz60 ~= "" then
        xnf87.EquippedCardId = xlz60
    elseif xhd11[1] then
        xnf87.EquippedCardId = xhd11[1]
    end
end

local xsz63 = {}
local xea80 = {}
if xdo21 and type(xdo21.list) == "function" then
    local ok, list = pcall(xdo21.list)
    if ok and type(list) == "table" then
        for _, b in ipairs(list) do
            if type(b) == "table" and type(b.id) == "string" then
                table.insert(xsz63, b.id)
                xea80[b.id] = true
            end
        end
    end
end

local xvq12 = {}
local xzb60 = {}
if xru15 and type(xru15.list) == "function" then
    local ok, list = pcall(xru15.list)
    if ok and type(list) == "table" then
        for _, s in ipairs(list) do
            if type(s) == "table" and type(s.id) == "string" then
                table.insert(xvq12, s.id)
                xzb60[s.id] = true
            end
        end
    end
end
if not xnf87.SprayWheel then
    if xru15 and type(xru15.DEFAULT_WHEEL) == "table" then
        xnf87.SprayWheel = table.clone(xru15.DEFAULT_WHEEL)
    else
        xnf87.SprayWheel = {
            xvq12[1] or "spray_nice_try",
            xvq12[2] or "spray_gg_wp",
            xvq12[3] or "spray_ez",
            xvq12[4] or "spray_question"
        }
    end
end

local xjy53 = {}
local xyi81 = {}
if Titles and type(Titles) == "table" then
    for _, t in ipairs(Titles) do
        if type(t) == "table" and type(t.id) == "string" then
            table.insert(xjy53, t.id)
            xyi81[t.id] = true
        end
    end
end

local xwm53 = nil
if xsa68 then
    local xwf50 = xrz34(xsa68, "get")
    if type(xwf50) == "function" then
        local okSnap, snap = pcall(xwf50)
        if okSnap and type(snap) == "table" then
            xwm53 = snap
        end
    end
end
local xqt74 = xwm53
local xce17 = nil
local xgi28 = nil

local function xmx20(slotEntry)
    if type(slotEntry) ~= "table" or type(slotEntry.id) ~= "string" then return end
    local xop74 = xnf87.EquippedSkins[slotEntry.id]
    if type(xop74) ~= "string" or xop74 == "" or xop74 == xjl82[slotEntry.id] then
        return
    end
    pcall(function()
        xus57(slotEntry)
        slotEntry.skinId = xop74
        local xvt10 = xnf87.EquippedVariantsBySkin[xop74] or xnf87.EquippedVariantsByWeapon[slotEntry.id]
        if xvt10 ~= nil then
            for _, vKey in ipairs({ "variantId", "variant", "chromaId", "chroma", "colorId", "color", "skinVariant" }) do
                if slotEntry[vKey] ~= nil then
                    slotEntry[vKey] = xvt10
                end
            end
        end
    end)
end

-- ============================================================
-- 5. PATCH SHARED CATALOGS & LOGIC RULES IN-PLACE
-- ============================================================
local function xfi95()
    -- A. Patch ShopCatalog so every skin, card, and agent checks as unlocked
    if xpa58 then
        xus57(xpa58)
        if type(xpa58.AGENTS) == "table" then
            xus57(xpa58.AGENTS)
            if type(xpa58.AGENTS.STARTER_IDS) == "table" then
                xus57(xpa58.AGENTS.STARTER_IDS)
                for _, agentId in ipairs(xyt18) do
                    if not table.find(xpa58.AGENTS.STARTER_IDS, agentId) then
                        table.insert(xpa58.AGENTS.STARTER_IDS, agentId)
                    end
                end
            end
        end
        xpa58.isExclusiveSkin = function()
            return false
        end
        xpa58.canAccessExclusiveSkin = function()
            return true
        end
        xpa58.isSkinLockedByDefault = function()
            return false
        end
        xpa58.isDailySkin = function()
            return false
        end
        xpa58.isDefaultCard = function()
            return true
        end
        xpa58.isStarterAgent = function()
            return true
        end
        xpa58.agentUnlockCost = function()
            return 0
        end
        xpa58.agentRentalCost = function()
            return 0
        end
        for k, v in pairs(xpa58) do
            if type(k) == "string" and type(v) == "function" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if string.find(kl, "lock") and not string.find(kl, "unlock") then
                        xpa58[k] = function() return false end
                    elseif string.find(kl, "unlock") or string.find(kl, "canaccess") or string.find(kl, "canequip") or string.find(kl, "canuse") or string.find(kl, "canselect") or string.find(kl, "owned") then
                        xpa58[k] = function() return true end
                    end
                end
            end
        end
    end

    -- B. Patch GunBuddies & BuddyRules (Unlock all + 99 equip limit)
    if xdo21 then
        xus57(xdo21)
        xdo21.MAX_EQUIPS_PER_BUDDY = 99
        if type(xdo21.LIST) == "table" then
            xus57(xdo21.LIST)
            for _, b in ipairs(xdo21.LIST) do
                if type(b) == "table" then
                    xus57(b)
                    b.unlockKind = "free"
                end
            end
        end
    end
    if xtv56 then
        xus57(xtv56)
        xtv56.MAX_EQUIPS_PER_BUDDY = 99
        xtv56.isUnlocked = function()
            return true
        end
        xtv56.ownedMap = function()
            return table.clone(xea80)
        end
        xtv56.canEquip = function(buddyId, weaponId)
            if xdo21 and xdo21.EXCLUDED_WEAPONS and xdo21.EXCLUDED_WEAPONS[weaponId] then
                return false, "Melee weapons cannot equip gun buddies"
            end
            return true, nil
        end
        xtv56.sanitizeEquipped = function(eq)
            if type(eq) ~= "table" then return {} end
            local xtb83 = {}
            for k, v in pairs(eq) do
                if type(k) == "string" and type(v) == "string" then
                    xtb83[k] = v
                end
            end
            return xtb83
        end
    end

    -- C. Patch Sprays & SprayRules (Unlock all 38 sprays including Admin-Only & Mid-Round)
    if xru15 then
        xus57(xru15)
        if type(xru15.LIST) == "table" then
            xus57(xru15.LIST)
            for _, s in ipairs(xru15.LIST) do
                if type(s) == "table" then
                    xus57(s)
                    s.free = true
                    s.allowMidRound = true
                end
            end
        end
    end
    if xst17 then
        xus57(xst17)
        xst17.isAllowedInPhase = function()
            return true
        end
        xst17.canCast = function()
            return true, nil
        end
    end

    -- D. Patch Titles & TacticalUI.titles so every title is unlocked at level 1
    if Titles and type(Titles) == "table" then
        xus57(Titles)
        for _, t in ipairs(Titles) do
            if type(t) == "table" then
                xus57(t)
                t.unlockLevel = 1
                t.bundleId = nil
                t.masteryAgent = nil
                t.allowedUsers = nil
            end
        end
    end
    if xrv22 and type(xrv22) == "table" then
        xus57(xrv22)
        xrv22.isTitleUnlocked = function()
            return true
        end
        if type(xrv22.Titles) == "table" then
            xus57(xrv22.Titles)
            for _, t in ipairs(xrv22.Titles) do
                if type(t) == "table" then
                    xus57(t)
                    t.unlockLevel = 1
                    t.bundleId = nil
                    t.masteryAgent = nil
                    t.allowedUsers = nil
                end
            end
        end
    end

    -- E. Patch PlayerCards & TacticalUI.cards so every card is unlocked
    if xdz22 and type(xdz22) == "table" then
        xus57(xdz22)
        for _, c in ipairs(xdz22) do
            if type(c) == "table" then
                xus57(c)
                c.gemPrice = nil
                c.bundleId = nil
                c.masteryAgent = nil
            end
        end
    end
    if xqa98 and type(xqa98) == "table" and type(xqa98.Cards) == "table" then
        xus57(xqa98.Cards)
        for _, c in ipairs(xqa98.Cards) do
            if type(c) == "table" then
                xus57(c)
                c.gemPrice = nil
                c.bundleId = nil
                c.masteryAgent = nil
            end
        end
    end

    -- F. Patch SkinRules cleanly while preserving custom variant behavior
    if xay93 then
        xus57(xay93)
        local xnq90 = xrz34(xay93, "selectedSkin")
        xay93.selectedSkin = function(weaponId, equippedMap, standardMap, ...)
            local xwq42 = xnf87.EquippedSkins[weaponId]
            if type(xwq42) == "string" and xwq42 ~= xjl82[weaponId] and (xay93.isValidPair(weaponId, xwq42) or xii43[xwq42]) then
                return xwq42
            end
            if type(equippedMap) == "table" and type(equippedMap[weaponId]) == "string" and (xay93.isValidPair(weaponId, equippedMap[weaponId]) or xii43[equippedMap[weaponId]]) then
                return equippedMap[weaponId]
            end
            return xnq90(weaponId, equippedMap, standardMap, ...)
        end

        local xij78 = xrz34(xay93, "isEquipped")
        xay93.isEquipped = function(weaponId, skinId, equippedMap, ...)
            local xva35 = equippedMap
            local xwq42 = xnf87.EquippedSkins[weaponId]
            if type(xwq42) == "string" and xwq42 ~= "" then
                xva35 = type(equippedMap) == "table" and table.clone(equippedMap) or {}
                xva35[weaponId] = xwq42
            end
            if type(xij78) == "function" then
                local ok, res = pcall(xij78, weaponId, skinId, xva35, ...)
                if ok and type(res) == "boolean" then
                    if select("#", ...) >= 1 then
                        return res
                    end
                    if res then return true end
                end
            end
            local xlw51 = xnf87.EquippedSkins[weaponId] or (type(equippedMap) == "table" and equippedMap[weaponId])
            return xlw51 == skinId and xay93.isValidPair(weaponId, skinId)
        end

        for k, v in pairs(xay93) do
            if type(k) == "string" and type(v) == "function" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if string.find(kl, "unlock") or string.find(kl, "canaccess") or string.find(kl, "canequip") or string.find(kl, "canuse") or string.find(kl, "canselect") then
                        xay93[k] = function() return true end
                    elseif string.find(kl, "lock") then
                        xay93[k] = function() return false end
                    elseif string.find(kl, "selected") or kl == "variantfor" or kl == "chromafor" or kl == "equippedvariant" or kl == "equippedchroma" then
                        local xfk67 = xrz34(xay93, k)
                        xay93[k] = function(a1, a2, ...)
                            local xgy16 = (xtg61 and xtg61.byWeapon and xtg61.byWeapon[a1] and a1) or (xxg63[a1] and xxg63[a1].weaponId)
                            local xfj60 = (xxg63[a1] and a1) or (xxg63[a2] and a2) or (xgy16 and xnf87.EquippedSkins[xgy16])
                            local xes32 = (xfj60 and xnf87.EquippedVariantsBySkin[xfj60]) or (xgy16 and xnf87.EquippedVariantsByWeapon[xgy16])
                            if xes32 ~= nil then
                                return xes32
                            end
                            return xfk67(a1, a2, ...)
                        end
                    elseif string.find(kl, "equipped") then
                        local xad89 = xrz34(xay93, k)
                        xay93[k] = function(a1, a2, a3, ...)
                            local ok, res = pcall(xad89, a1, a2, a3, ...)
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
    if xnh74 then
        xus57(xnh74)
        local xzr58 = xrz34(xnh74, "equipped")
        if type(xzr58) == "function" then
            xnh74.equipped = function(stateTbl, ...)
                local xde58 = xzr58(stateTbl, ...)
                if type(xde58) == "table" and type(xde58.id) == "string" then
                    local xop74 = xnf87.EquippedSkins[xde58.id]
                    if type(xop74) == "string" and xop74 ~= "" and xop74 ~= xjl82[xde58.id] and xde58.skinId ~= xop74 then
                        xmx20(xde58)
                    end
                end
                return xde58
            end
        end
        local xcu52 = xrz34(xnh74, "applyServerState")
        if type(xcu52) == "function" then
            xnh74.applyServerState = function(stateTbl, snapshot, ...)
                if type(snapshot) == "table" and type(snapshot.slots) == "table" then
                    for _, slotEntry in pairs(snapshot.slots) do
                        xmx20(slotEntry)
                    end
                end
                local res = xcu52(stateTbl, snapshot, ...)
                if type(stateTbl) == "table" and type(stateTbl.slots) == "table" then
                    for _, slotEntry in pairs(stateTbl.slots) do
                        xmx20(slotEntry)
                    end
                end
                return res
            end
        end
        local xvy44 = xrz34(xnh74, "predictShot")
        if type(xvy44) == "function" then
            xnh74.predictShot = function(stateTbl, serverTime, isAlt, weaponDef, isAiming, ...)
                local res = xvy44(stateTbl, serverTime, isAlt, weaponDef, isAiming, ...)
                if type(res) == "table" then
                    xgi28 = {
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
    if xdw67 and type(xdw67.kick) == "function" then
        xus57(xdw67)
        local xcc60 = xrz34(xdw67, "kick")
        xdw67.kick = function(...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return nil
            end
            return xcc60(...)
        end
    end
    if xcu99 and type(xcu99.addRecoil) == "function" then
        xus57(xcu99)
        local xyl31 = xrz34(xcu99, "addRecoil")
        xcu99.addRecoil = function(...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return nil
            end
            return xyl31(...)
        end
    end
    if xkt29 and type(xkt29.setError) == "function" then
        xus57(xkt29)
        local xro77 = xrz34(xkt29, "setError")
        xkt29.setError = function(moveErr, bloomErr, ...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return xro77(0, 0, ...)
            end
            return xro77(moveErr, bloomErr, ...)
        end
    end
    if xoh37 and type(xoh37.compute) == "function" then
        xus57(xoh37)
        local xtu33 = xrj31 or xrz34(xoh37, "compute")
        xrj31 = xtu33
        xoh37.compute = function(lookVec, rPitch, rYaw, sx, sy, pellets, seed, xam86, ...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return xtu33(lookVec, 0, 0, 0, 0, pellets, seed, xam86, ...)
            end
            return xtu33(lookVec, rPitch, rYaw, sx, sy, pellets, seed, xam86, ...)
        end
    end
    if xun49 and type(xun49.totalError) == "function" then
        xus57(xun49)
        local xoa79 = xqn72 or xrz34(xun49, "totalError")
        xqn72 = xoa79
        xun49.totalError = function(...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return 0, 0
            end
            return xoa79(...)
        end
    end
    if xxa35 and type(xxa35.offset) == "function" then
        xus57(xxa35)
        local xas67 = xde30 or xrz34(xxa35, "offset")
        xde30 = xas67
        xxa35.offset = function(...)
            if xnf87 and xnf87.Combat and xnf87.Combat.NoSpreadRecoil then
                return 0, 0
            end
            return xas67(...)
        end
    end
end

xfi95()

-- ============================================================
-- 6. STATE PAYLOAD BUILDERS (FOR REACT UI & CONTROLLERS)
-- ============================================================
local function xvc20(baseState)
    if type(baseState) == "table" then
        xce17 = baseState
    end
    local xxw98 = (type(baseState) == "table" and baseState) or xce17
    local dailyOffers = (type(xxw98) == "table" and type(xxw98.dailyOffers) == "table") and xxw98.dailyOffers or {}
    local dailyResetAt = (type(xxw98) == "table" and type(xxw98.dailyResetAt) == "number") and xxw98.dailyResetAt or (os.time() + 86400)

    local xtb83 = {
        loaded = true,
        busy = false,
        error = nil,
        notice = nil,
        gems = 999999,
        dailyEarned = 1140,
        dailyCap = 1140,
        groupGranted = true,
        allAgentsPass = true,
        weeklyAgent = (type(xxw98) == "table" and xxw98.weeklyAgent) or "Vane",
        ownedAgents = table.clone(xyt18),
        ownedBundles = table.clone(xck24),
        ownedSkins = table.clone(xgr24),
        ownedCards = table.clone(xhd11),
        agentRentals = {},
        dailyOffers = dailyOffers,
        dailyResetAt = dailyResetAt
    }

    if type(xxw98) == "table" then
        for k, v in pairs(xxw98) do
            if xtb83[k] == nil and type(k) == "string" and type(v) == "table" then
                local kl = string.lower(k)
                if string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") then
                    if v[1] ~= nil then
                        xtb83[k] = table.clone(xda73)
                    else
                        xtb83[k] = table.clone(xck21)
                    end
                end
            end
        end
    end

    return xtb83
end

local function xke39(agentId)
    if type(xnf87.AgentPrefs[agentId]) ~= "table" then
        xnf87.AgentPrefs[agentId] = {
            background = "lore",
            pose = "mastery1",
            border = 4,
            title = "mastery_" .. string.lower(agentId) .. "_3",
            trackers = { "kills", "acs", "hsRate" }
        }
    end
    return xnf87.AgentPrefs[agentId]
end

local function xro33(baseState)
    local xxi65 = {}
    local xxz26 = (type(baseState) == "table" and type(baseState.agents) == "table") and baseState.agents or {}

    local xds89 = {}
    for _, id in ipairs(xhd11) do xds89[id] = true end
    local xni99 = table.clone(xyi81)
    local xpj19 = table.clone(xzb60)
    local xsp24 = table.clone(xea80)

    for _, agentId in ipairs(xyt18) do
        local xfj17 = xxz26[agentId]
        local xrq49 = xke39(agentId)
        local xnp72 = (type(xfj17) == "table" and type(xfj17.trackers) == "table") and xfj17.trackers or {
            kills = 1337,
            wins = 420,
            firstBloods = 250,
            aces = 75,
            headshots = 920,
            totalHits = 1150,
            totalCombatScore = 365000,
            totalRounds = 1000
        }

        xxi65[agentId] = {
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
            unlockedCards = xds89,
            unlockedTitles = xni99,
            unlockedSprays = xpj19,
            unlockedBuddies = xsp24,
            equippedBackground = xrq49.background or "lore",
            equippedPose = xrq49.pose or "mastery1",
            equippedBorder = tonumber(xrq49.border) or 4,
            equippedTitle = xrq49.title or "",
            equippedTrackers = type(xrq49.trackers) == "table" and table.clone(xrq49.trackers) or { "kills", "acs", "hsRate" },
            trackers = xnp72,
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
            xhq55 = { multiplier = 3, expiresAt = os.time() + 86400 * 30 },
            lifetime = { multiplier = 3 }
        },
        agents = xxi65
    }
end

local function xdt99(existingTbl, keyHint)
    local xtb83 = type(existingTbl) == "table" and table.clone(existingTbl) or {}
    local xze26 = false
    local xcn42 = false
    if type(existingTbl) == "table" then
        for k in pairs(existingTbl) do
            if xxg63[k] then
                xze26 = true
            elseif xjl82[k] ~= nil or (xtg61 and xtg61.byWeapon and xtg61.byWeapon[k] ~= nil) then
                xcn42 = true
            end
        end
    end
    local xvj80 = type(keyHint) == "string" and string.lower(keyHint) or ""
    if not xze26 and not xcn42 then
        if string.find(xvj80, "skin") then
            xze26 = true
        elseif string.find(xvj80, "weapon") then
            xcn42 = true
        end
    end
    if xze26 or (not xcn42) then
        for skinId, xgt92 in pairs(xnf87.EquippedVariantsBySkin) do
            xtb83[skinId] = xgt92
        end
    end
    if xcn42 or (not xze26) then
        for xgy16, xgt92 in pairs(xnf87.EquippedVariantsByWeapon) do
            xtb83[xgy16] = xgt92
        end
    end
    return xtb83
end

local function xjc28(baseState)
    if type(baseState) == "table" then
        xqt74 = baseState
    end
    local xxw98 = (type(baseState) == "table" and baseState) or xqt74 or xwm53
    local xtb83 = {
        loaded = true,
        saving = false,
        error = nil,
        equipped = table.clone(xnf87.EquippedSkins)
    }
    local xyv13 = next(xnf87.EquippedVariantsBySkin) ~= nil or next(xnf87.EquippedVariantsByWeapon) ~= nil

    if type(xxw98) == "table" then
        for k, v in pairs(xxw98) do
            if xtb83[k] == nil then
                if type(v) == "table" and type(k) == "string" then
                    local kl = string.lower(k)
                    if string.find(kl, "owned") or string.find(kl, "unlock") then
                        xtb83[k] = v[1] ~= nil and table.clone(xda73) or table.clone(xck21)
                    elseif string.find(kl, "variant") or string.find(kl, "chroma") or string.find(kl, "color") or string.find(kl, "style") then
                        xtb83[k] = xdt99(v, k)
                    else
                        xtb83[k] = table.clone(v)
                    end
                else
                    xtb83[k] = v
                end
            end
        end
    end

    if xyv13 then
        if xtb83.variants == nil and xtb83.equippedVariants == nil and xtb83.chromas == nil then
            xtb83.variants = xdt99(nil, "")
        end
        if xtb83.variants == nil and type(xxw98) == "table" and xxw98.variants ~= nil then
            xtb83.variants = xdt99(xxw98.variants, "variants")
        end
    end

    return xtb83
end

local function xpy55()
    return {
        loaded = true,
        saving = false,
        error = nil,
        equipped = table.clone(xnf87.EquippedBuddies),
        owned = table.clone(xea80)
    }
end

local function xfg53()
    return {
        loaded = true,
        saving = false,
        error = nil,
        wheel = table.clone(xnf87.SprayWheel),
        owned = table.clone(xzb60)
    }
end

local function xcc23()
    return {
        loaded = true,
        saving = false,
        error = nil,
        equippedId = xnf87.EquippedCardId or xhd11[1]
    }
end

local function xxo39(baseState)
    return {
        loaded = true,
        level = 500,
        ap = 5000,
        apToNext = 5000,
        unreadLevel = 0,
        titleId = xnf87.EquippedTitleId or "champion_2021",
        error = nil
    }
end

local xpc65 = {}

local function xcz32(xeg80, isMatchedKey, xqa64)
    if type(xeg80) ~= "table" then
        return xeg80
    end
    xqa64 = xqa64 or {}
    if xqa64[xeg80] then
        return xqa64[xeg80]
    end

    local xtb83 = {}
    xqa64[xeg80] = xtb83

    local xng11 = LocalPlayer and LocalPlayer.UserId
    local xky47 = xng11 and tostring(xng11) or nil
    local xxl98 = LocalPlayer and LocalPlayer.Name or nil

    local xuc87 = isMatchedKey == true
        or (xng11 ~= nil and (tonumber(xeg80.userId) == xng11 or tonumber(xeg80.playerId) == xng11))
        or (xng11 ~= nil and ((type(xeg80.id) == "number" and xeg80.id == xng11) or (xky47 ~= nil and xeg80.id == xky47)))
        or (xxl98 ~= nil and ((xeg80.name ~= nil and xeg80.name == xxl98) or (xeg80.username ~= nil and xeg80.username == xxl98)))

    for k, v in pairs(xeg80) do
        local xfi92 = (xng11 ~= nil and (k == xng11 or k == xky47 or (xxl98 ~= nil and k == xxl98)))
        xtb83[k] = xcz32(v, xfi92, xqa64)
    end

    if xuc87 then
        local cardId = xnf87.EquippedCardId or xhd11[1]
        local titleId = xnf87.EquippedTitleId or "champion_2021"
        if cardId then
            xtb83.cardId = cardId
            xtb83.playerCardId = cardId
            if xtb83.bannerId ~= nil then
                xtb83.bannerId = cardId
            end
        end
        if titleId then
            xtb83.titleId = titleId
        end
        xtb83.level = 500
        xtb83.accountLevel = 500
        xtb83.masteryLevel = 30
        xtb83.masteryActLevel = 10
        xtb83.masteryFlourish = 3
        xtb83.flourishTier = 3
        xtb83.masteryBorder = 4
    end

    return xtb83
end

local function xtp57(remoteName, baseState)
    if type(baseState) == "table" then
        xpc65[remoteName] = baseState
    end
    local xsw26 = (type(baseState) == "table" and baseState) or xpc65[remoteName]
    if type(xsw26) ~= "table" then
        return baseState
    end
    return xcz32(xsw26, false, {})
end

local function xse51(remoteName)
    return function(baseState)
        return xtp57(remoteName, baseState)
    end
end

-- ============================================================
-- 7. SYNC ATTRIBUTES, CONTROLLERS & FIRST-PERSON VIEWMODEL
-- ============================================================
local xis32 = false
local DestroyActiveFirstPersonBuddy, StepFirstPersonBuddy
do
local xyo85 = nil
local xgk85 = nil
local xda54 = nil
local xpr95 = os.clock()

DestroyActiveFirstPersonBuddy = function()
    if xyo85 then
        if type(xyo85.destroy) == "function" then
            pcall(xyo85.destroy)
        elseif typeof(xyo85.model) == "Instance" then
            pcall(function() xyo85.model:Destroy() end)
        end
    end
    xyo85 = nil
    xgk85 = nil
    xda54 = nil
end

local function xvi99(xsc63)
    local xyu30 = xsc63
    while xyu30 and xyu30 ~= workspace and xyu30 ~= workspace.CurrentCamera do
        local nl = string.lower(xyu30.Name)
        if string.find(nl, "arm") or string.find(nl, "hand") or string.find(nl, "glove")
            or string.find(nl, "sleeve") or string.find(nl, "charm") or string.find(nl, "buddy") then
            return true
        end
        if xyu30:GetAttribute("YDX_FC_Buddy") == true or xea80[xyu30.Name] then
            return true
        end
        xyu30 = xyu30.Parent
    end
    return false
end

local function xxx27(xlt78, xka77)
    local xjh49 = {}
    local xdz36 = nil
    for _, child in ipairs(xlt78:GetChildren()) do
        if child:IsA("Model") and child:GetAttribute("YDX_FC_Buddy") ~= true then
            local nl = string.lower(child.Name)
            if not string.find(nl, "arm") and not string.find(nl, "hand") and not string.find(nl, "glove")
                and not string.find(nl, "sleeve") and not string.find(nl, "charm") and not string.find(nl, "buddy")
                and not string.find(nl, "ability") and not string.find(nl, "spike")
                and not xea80[child.Name] then
                xdz36 = child
                break
            end
        end
    end

    local xgx41 = xdz36 or xlt78
    for _, desc in ipairs(xgx41:GetDescendants()) do
        if desc:IsA("BasePart") and (xdz36 or not xvi99(desc)) then
            if desc.Transparency < 0.85 and desc.LocalTransparencyModifier < 0.85 then
                local xnr95 = (desc.Position - xka77).Magnitude
                if xnr95 > 0.05 and xnr95 < 8 then
                    table.insert(xjh49, desc)
                end
            end
        end
    end
    if #xjh49 == 0 and xlt78:IsA("BasePart") and xlt78.Transparency < 0.85 and xlt78.LocalTransparencyModifier < 0.85 then
        local xnr95 = (xlt78.Position - xka77).Magnitude
        if xnr95 > 0.05 and xnr95 < 8 then
            table.insert(xjh49, xlt78)
        end
    end
    return xdz36, xjh49
end

local function xvi84(xzs23)
    if not xzs23 then return nil end
    local xka77 = xzs23.CFrame.Position
    for _, child in ipairs(xzs23:GetChildren()) do
        if child:GetAttribute("YDX_FC_Buddy") ~= true then
            local n = string.lower(child.Name)
            if child:IsA("Model") then
                if not string.find(n, "charm") and not string.find(n, "buddy")
                    and not string.find(n, "ability") and not string.find(n, "spike")
                    and not string.find(n, "knife") and not string.find(n, "bladestorm")
                    and not string.find(n, "overdrive") then
                    local _, xjh49 = xxx27(child, xka77)
                    if #xjh49 > 0 then
                        return child
                    end
                end
            elseif child:IsA("BasePart") and child.Name == "HeldWeapon" then
                if child.Transparency < 0.85 and child.LocalTransparencyModifier < 0.85 and (child.Position - xka77).Magnitude < 8 then
                    return child
                end
            end
        end
    end
    return nil
end

local function xlg71(xlt78)
    if not xlt78 then return false end
    for _, desc in ipairs(xlt78:GetDescendants()) do
        if desc:IsA("Model") and desc:GetAttribute("YDX_FC_Buddy") ~= true then
            local n = desc.Name
            if xea80[n] or string.sub(n, 1, 6) == "Charm_" then
                return true
            end
        end
    end
    return false
end

local function xnm75(xlt78, xzs23, xvu65)
    local xuc20 = xzs23.CFrame
    local xka77 = xuc20.Position
    if xlt78:IsA("BasePart") then
        if xlt78.Transparency >= 0.85 or xlt78.LocalTransparencyModifier >= 0.85 then
            return nil
        end
        return xlt78.CFrame
    end

    local xdz36, xjh49 = xxx27(xlt78, xka77)
    if #xjh49 == 0 then
        return nil
    end

    -- Collect barrel direction from bones inside gunSub (or fallback cam LookVector)
    local muzzlePos, rearPos = nil, nil
    local xrr76 = xdz36 or xlt78
    for _, desc in ipairs(xrr76:GetDescendants()) do
        if desc:IsA("Bone") then
            local bl = string.lower(desc.Name)
            local xdb52 = desc.TransformedWorldCFrame.Position
            if (xdb52 - xka77).Magnitude > 0.1 and (xdb52 - xka77).Magnitude < 8 then
                if string.find(bl, "muzzle") or string.find(bl, "frontsight") or string.find(bl, "silencer") or string.find(bl, "crystal") then
                    muzzlePos = muzzlePos or xdb52
                elseif string.find(bl, "receiver") or string.find(bl, "body") or string.find(bl, "main") or string.find(bl, "rear") or string.find(bl, "stock") or string.find(bl, "grip") or string.find(bl, "handle") then
                    rearPos = rearPos or xdb52
                end
            end
        end
    end

    local xei28 = xuc20.LookVector
    if muzzlePos and rearPos and (muzzlePos - rearPos).Magnitude > 0.12 then
        local xrn58 = (muzzlePos - rearPos).Unit
        if xrn58:Dot(xuc20.LookVector) > -0.2 then
            xei28 = xrn58
        end
    end
    local xrx40 = xei28:Cross(xuc20.UpVector)
    if xrx40.Magnitude < 1e-4 then
        xrx40 = xuc20.RightVector
    else
        xrx40 = xrx40.Unit
    end
    local up = xrx40:Cross(xei28).Unit
    -- Gun pivot convention in BuddyView/WeaponViewmodel: -Z is forward, +X is right, +Y is up
    local xqp90 = CFrame.fromMatrix(Vector3.zero, xrx40, up, -xei28)

    -- Compute center and horizontal left extent of visible gun geometry
    local xcs89 = nil
    local xpl11 = 0.14
    if xdz36 then
        local bbCF, bbSize = xdz36:GetBoundingBox()
        if (bbCF.Position - xka77).Magnitude > 0.1 and (bbCF.Position - xka77).Magnitude < 8 then
            xcs89 = rearPos and rearPos:Lerp(bbCF.Position, 0.55) or bbCF.Position
            xpl11 = math.abs(xrx40:Dot(bbCF.RightVector)) * (bbSize.X * 0.5)
                + math.abs(xrx40:Dot(bbCF.UpVector)) * (bbSize.Y * 0.5)
                + math.abs(xrx40:Dot(bbCF.LookVector)) * (bbSize.Z * 0.5)
        end
    else
        -- Standard WeaponModels clone (only if no arms rig inside vmObj): pivot is already aligned with -Z forward
        local xep90 = false
        for _, d in ipairs(xlt78:GetDescendants()) do
            if (d:IsA("BasePart") or d:IsA("Bone")) and xvi99(d) then
                xep90 = true
                break
            end
        end
        if not xep90 then
            local xbl53 = xlt78:GetPivot()
            if (xbl53.Position - xka77).Magnitude > 0.15 and (xbl53.Position - xka77).Magnitude < 8 and xbl53.LookVector:Dot(xuc20.LookVector) > 0.2 then
                return xbl53
            end
        end
    end

    if not xcs89 then
        local xod81, maxX = math.huge, -math.huge
        local xiz23 = Vector3.zero
        for _, p in ipairs(xjh49) do
            xiz23 = xiz23 + p.Position
            local xqq24 = (p.Position - xka77):Dot(xrx40)
            local xat78 = math.abs(xrx40:Dot(p.CFrame.RightVector)) * (p.Size.X * 0.5)
                + math.abs(xrx40:Dot(p.CFrame.UpVector)) * (p.Size.Y * 0.5)
                + math.abs(xrx40:Dot(p.CFrame.LookVector)) * (p.Size.Z * 0.5)
            xod81 = math.min(xod81, xqq24 - xat78)
            maxX = math.max(maxX, xqq24 + xat78)
        end
        local xme70 = xiz23 / #xjh49
        xcs89 = rearPos and rearPos:Lerp(xme70, 0.5) or xme70
        if maxX > xod81 then
            xpl11 = (maxX - xod81) * 0.5
        end
    end

    -- Push pivot outward slightly only if a thick custom gun skin extends past BuddyView's default left offset
    local xnu51 = -0.19
    if xdo21 and xdo21.CATEGORY_OFFSETS and xql47 and type(xql47.get) == "function" then
        local xrp48 = xvu65 and xql47.get(xvu65) or nil
        local xax29 = (xrp48 and xrp48.category) or "Rifle"
        local xgf69 = xdo21.CATEGORY_OFFSETS[xax29] or xdo21.CATEGORY_OFFSETS.Rifle
        if xgf69 and xgf69.offset then
            xnu51 = (typeof(xgf69.offset) == "Vector3" and xgf69.offset.X) or tonumber(xgf69.offset[1]) or -0.19
        end
    end
    local xgz57 = math.clamp(-(math.clamp(xpl11, 0.08, 0.42) + 0.04) - xnu51, -0.28, 0)
    local xcj22 = xcs89 + xrx40 * xgz57 + up * 0.02

    return CFrame.new(xcj22) * xqp90
end

local GetCurrentWieldedWeaponId

StepFirstPersonBuddy = function(xzs23, xva76)
    local xzk57 = os.clock()
    local dt = math.clamp(xzk57 - xpr95, 0.004, 0.05)
    xpr95 = xzk57

    if xis32 or not xzs23 or not xva76 or not xtz43 or type(xtz43.attach) ~= "function" then
        if xyo85 then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local xfo94 = xva76:FindFirstChildOfClass("Humanoid")
    if not xfo94 or xfo94.Health <= 0
        or xva76:GetAttribute("OnRope") ~= nil
        or xva76:GetAttribute("FinisherPoseAt") ~= nil
        or xva76:GetAttribute("BedwarsHeld") ~= nil then
        if xyo85 then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    if xqp85 and type(xqp85.fromCharacter) == "function" and type(xqp85.gunHidden) == "function" then
        local okH, hidden = pcall(function()
            return xqp85.gunHidden(xqp85.fromCharacter(xva76), workspace:GetServerTimeNow(), false)
        end)
        if okH and hidden == true then
            if xyo85 then
                DestroyActiveFirstPersonBuddy()
            end
            return
        end
    end

    local xlt78 = xvi84(xzs23)
    local xvu65 = GetCurrentWieldedWeaponId()
    local buddyId = xnf87.EquippedBuddies[xvu65]
    local xpu24 = xdo21 and xdo21.EXCLUDED_WEAPONS and xdo21.EXCLUDED_WEAPONS[xvu65]

    if not xlt78 or type(buddyId) ~= "string" or buddyId == "" or xpu24 or xlg71(xlt78) then
        if xyo85 then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local xqj93 = xnm75(xlt78, xzs23, xvu65)
    if not xqj93 then
        if xyo85 then
            DestroyActiveFirstPersonBuddy()
        end
        return
    end

    local xgp42 = tostring(xlt78) .. "|" .. tostring(xvu65) .. "|" .. tostring(buddyId)
    if xgp42 ~= xda54 or not xyo85 or not xyo85.model or not xyo85.model.Parent then
        DestroyActiveFirstPersonBuddy()
        for _, child in ipairs(xlt78:GetChildren()) do
            if child:GetAttribute("YDX_FC_Buddy") == true then
                pcall(function() child:Destroy() end)
            end
        end
        local ok, attached = pcall(xtz43.attach, xlt78, xvu65, buddyId, true)
        if ok and type(attached) == "table" and typeof(attached.model) == "Instance" then
            pcall(function()
                attached.model:SetAttribute("YDX_FC_Buddy", true)
                for _, d in ipairs(attached.model:GetDescendants()) do
                    if d:IsA("BasePart") then
                        d.LocalTransparencyModifier = 0
                    end
                end
            end)
            xyo85 = attached
            xgk85 = xlt78
            xda54 = xgp42
        end
    end

    if xyo85 and type(xyo85.step) == "function" then
        local xek42 = xva76:FindFirstChild("HumanoidRootPart")
        local xjk48 = xek42 and xek42.AssemblyLinearVelocity or Vector3.zero
        pcall(xyo85.step, dt, xqj93, xjk48)
    end
end
end

GetCurrentWieldedWeaponId = function()
    if xit62 and type(xit62.state) == "function" then
        local ok, st = pcall(xit62.state)
        if ok and type(st) == "table" then
            if st.equippedSlot == (xql47 and xql47.KNIFE_SLOT or 3) then
                return (xql47 and xql47.KNIFE) or "Knife"
            end
            if xnh74 and type(xnh74.equipped) == "function" then
                local eq = xnh74.equipped(st)
                if type(eq) == "table" and type(eq.id) == "string" then
                    return eq.id
                end
            end
            if type(st.slots) == "table" and st.equippedSlot and type(st.slots[st.equippedSlot]) == "table" then
                return st.slots[st.equippedSlot].id
            end
        end
    end
    local xeh55 = LocalPlayer.Character
    if xeh55 then
        local xsj63 = xeh55:GetAttribute("EquippedWeaponId")
        if type(xsj63) == "string" and xsj63 ~= "" then
            return xsj63
        end
    end
    return "Knife"
end

local PreloadAllEquippedSkins
do
local xqo58 = {}

local function xpr49(weaponId, skinId)
    if not xmg59 or type(xmg59.forWeapon) ~= "function" then return end
    if type(weaponId) ~= "string" or type(skinId) ~= "string" or xqo58[skinId] then return end
    xqo58[skinId] = true
    task.spawn(function()
        pcall(function()
            local ok, xvr24 = pcall(xmg59.forWeapon, weaponId, skinId)
            if not ok or type(xvr24) ~= "table" then return end
            local xkh10 = {}
            local function xdd13(tbl)
                if type(tbl) ~= "table" then return end
                for _, clip in pairs(tbl) do
                    if type(clip) == "table" and tonumber(clip.id) then
                        local a = Instance.new("Animation")
                        a.AnimationId = "rbxassetid://" .. tostring(clip.id)
                        table.insert(xkh10, a)
                    end
                end
            end
            xdd13(xvr24.arms)
            xdd13(xvr24.gun)
            if type(xvr24.offhand) == "table" then
                xdd13(xvr24.offhand.arms)
                xdd13(xvr24.offhand.gun)
            end
            if #xkh10 > 0 then
                pcall(function()
                    xkx12:PreloadAsync(xkh10)
                end)
                for _, a in ipairs(xkh10) do
                    pcall(function() a:Destroy() end)
                end
            end
        end)
    end)
end

PreloadAllEquippedSkins = function()
    for xgy16, xfj60 in pairs(xnf87.EquippedSkins) do
        if type(xfj60) == "string" and xfj60 ~= "" and xfj60 ~= xjl82[xgy16] then
            xpr49(xgy16, xfj60)
        end
    end
end
end

local xqb97 = {
    AccountLevel = 500,
    Level = 500,
    MasteryLevel = 30,
    MasteryActLevel = 10,
    MasteryFlourish = 3,
    MasteryBorder = 4,
    FearlessGems = 999999,
}

local xld13 = false

local function xck65(attrName)
    if attrName == "PlayerCardId" then
        return xnf87.EquippedCardId
    elseif attrName == "TitleId" then
        return xnf87.EquippedTitleId or "champion_2021"
    end
    return xqb97[attrName]
end

local function xxi78()
    if xld13 or not LocalPlayer then return end
    xld13 = true
    pcall(function()
        local cardId = xck65("PlayerCardId")
        if cardId and LocalPlayer:GetAttribute("PlayerCardId") ~= cardId then
            LocalPlayer:SetAttribute("PlayerCardId", cardId)
        end
        local titleId = xck65("TitleId")
        if titleId and LocalPlayer:GetAttribute("TitleId") ~= titleId then
            LocalPlayer:SetAttribute("TitleId", titleId)
        end
        for attrName, desiredVal in pairs(xqb97) do
            if LocalPlayer:GetAttribute(attrName) ~= desiredVal then
                LocalPlayer:SetAttribute(attrName, desiredVal)
            end
        end
    end)
    xld13 = false
end

local function xiw23()
    xxi78()
    pcall(function()
        if xnf87.SelectedAgent then
            LocalPlayer:SetAttribute("Agent", xnf87.SelectedAgent)
        end

        local xeh55 = LocalPlayer.Character
        if xeh55 then
            local xvu65 = GetCurrentWieldedWeaponId()
            local skinId = xnf87.EquippedSkins[xvu65]
            local buddyId = xnf87.EquippedBuddies[xvu65]
            if type(skinId) == "string" and skinId ~= "" then
                xeh55:SetAttribute("EquippedSkinId", skinId)
                local xgt92 = xnf87.EquippedVariantsBySkin[skinId] or xnf87.EquippedVariantsByWeapon[xvu65]
                if xgt92 ~= nil and skinId ~= xjl82[xvu65] then
                    for _, attrName in ipairs({ "EquippedVariantId", "EquippedSkinVariant", "EquippedChromaId" }) do
                        if xeh55:GetAttribute(attrName) ~= nil then
                            xeh55:SetAttribute(attrName, tostring(xgt92))
                        end
                    end
                end
            end
            xeh55:SetAttribute("EquippedBuddyId", type(buddyId) == "string" and buddyId or "")
            xeh55:SetAttribute("TeamChampion", true)
        end
    end)
end

local function xcp87()
    pcall(function()
        xiw23()
        if xit62 and type(xit62.state) == "function" then
            local ok, st = pcall(xit62.state)
            if ok and type(st) == "table" and type(st.slots) == "table" then
                for _, xde58 in pairs(st.slots) do
                    xmx20(xde58)
                end
            end
        end
        if xsa68 and xsa68.changed and type(xsa68.changed.Fire) == "function" then
            xsa68.changed:Fire(xjc28())
        end
    end)
end

-- Patch Controllers directly so .get() always returns our unlocked state
local function xrd23()
    if xsa68 then
        xus57(xsa68)
        xsa68.get = function()
            return xjc28()
        end
    end

    if xtz43 then
        xus57(xtz43)
        xtz43.get = function()
            return xpy55()
        end
        xtz43.equip = function(weaponId, buddyId)
            if type(weaponId) == "string" and type(buddyId) == "string" then
                xnf87.EquippedBuddies[weaponId] = buddyId
                xao76()
                DestroyActiveFirstPersonBuddy()
                xiw23()
                if xtz43.Changed and type(xtz43.Changed.Fire) == "function" then
                    xtz43.Changed:Fire(xpy55())
                end
            end
        end
        xtz43.unequip = function(weaponId)
            if type(weaponId) == "string" then
                xnf87.EquippedBuddies[weaponId] = nil
                xao76()
                DestroyActiveFirstPersonBuddy()
                xiw23()
                if xtz43.Changed and type(xtz43.Changed.Fire) == "function" then
                    xtz43.Changed:Fire(xpy55())
                end
            end
        end
    end

    if xfc94 then
        xus57(xfc94)
        xfc94.get = function()
            return xfg53()
        end
        local xyg99 = xfc94.wheelState
        if type(xyg99) == "function" then
            xfc94.wheelState = function()
                local ws = xyg99()
                if type(ws) == "table" then
                    ws.wheel = table.clone(xnf87.SprayWheel)
                    ws.owned = table.clone(xzb60)
                end
                return ws
            end
        end
        xfc94.equip = function(slot, sprayId)
            local s = tonumber(slot)
            if s and s >= 1 and s <= 4 and type(sprayId) == "string" then
                xnf87.SprayWheel[s] = sprayId
                xao76()
                if xfc94.Changed and type(xfc94.Changed.Fire) == "function" then
                    xfc94.Changed:Fire(xfg53())
                end
            end
        end
    end
end

xrd23()

-- ============================================================
-- 8. PUSH UNLOCKED STATES TO ALL REMOTE LISTENERS (REACT UI)
-- ============================================================
local function xzg20(remoteName, payload)
    pcall(function()
        local xgh62 = xla66:FindFirstChild(remoteName)
        if not xgh62 or not xgh62:IsA("RemoteEvent") then return end

        _G.YDX_FC_IS_SYNTHETIC = true
        if type(getconnections) == "function" then
            for _, xsq42 in ipairs(getconnections(xgh62.OnClientEvent)) do
                if xsq42.Enabled ~= false then
                    if xsq42.Function then
                        pcall(xsq42.Function, payload)
                    elseif type(xsq42.Fire) == "function" then
                        task.spawn(pcall, xsq42.Fire, xsq42, payload)
                    end
                end
            end
        elseif type(firesignal) == "function" then
            pcall(firesignal, xgh62.OnClientEvent, payload)
        end
        _G.YDX_FC_IS_SYNTHETIC = false
    end)
end

local xmr84 = {
    "LobbyStateChanged",
    "ScoreboardChanged",
    "MatchStateChanged",
    "RankMatchSummary",
}

local function xmq82()
    for _, remName in ipairs(xmr84) do
        if xpc65[remName] ~= nil then
            xzg20(remName, xtp57(remName, nil))
        end
    end
end

local function xhn99()
    xxi78()
    xzg20("ShopState", xvc20())
    xzg20("AgentMasteryState", xro33())
    xzg20("SkinState", xjc28())
    xzg20("BuddyState", xpy55())
    xzg20("SprayState", xfg53())
    xzg20("PlayerCardState", xcc23())
    xzg20("ProgressionState", xxo39())
    xmq82()

    if xsa68 and xsa68.changed then
        pcall(function() xsa68.changed:Fire(xjc28()) end)
    end
    if xtz43 and xtz43.Changed then
        pcall(function() xtz43.Changed:Fire(xpy55()) end)
    end
    if xfc94 and xfc94.Changed then
        pcall(function() xfc94.Changed:Fire(xfg53()) end)
    end
    xcp87()
end

-- Local 3D Spray Renderer (when casting an unlocked spray that the server thinks is locked)
local xdb11 = nil
local function xtm91(slotIndex)
    pcall(function()
        if not xru15 or type(xru15.get) ~= "function" then return end
        local slot = math.clamp(tonumber(slotIndex) or 1, 1, 4)
        local sprayId = xnf87.SprayWheel[slot]
        if type(sprayId) ~= "string" then return end
        local xdm93 = xru15.get(sprayId)
        if not xdm93 then return end

        local xzs23 = workspace.CurrentCamera
        local xeh55 = LocalPlayer.Character
        if not xzs23 or not xeh55 then return end
        local xek42 = xeh55:FindFirstChild("HumanoidRootPart")
        local xnc32 = xeh55:FindFirstChild("Head")
        local origin = (xnc32 and xnc32.Position) or (xek42 and xek42.Position) or xzs23.CFrame.Position

        local rp = RaycastParams.new()
        rp.FilterType = Enum.RaycastFilterType.Exclude
        rp.FilterDescendantsInstances = { xeh55, xzs23 }
        rp.RespectCanCollide = true

        local xjc11 = (xst17 and xst17.MAX_RANGE_STUDS) or 22
        local xti35 = workspace:Raycast(origin, xzs23.CFrame.LookVector * xjc11, rp)
        if not xti35 then
            xti35 = workspace:Raycast(xzs23.CFrame.Position, xzs23.CFrame.LookVector * xjc11, rp)
        end
        if not xti35 then return end

        -- Play spray paint via SprayPlaced remote listeners so the game's native renderer handles it!
        local xbq50 = {
            ownerId = LocalPlayer.UserId,
            sprayId = sprayId,
            position = xti35.Position,
            normal = xti35.Normal,
            size = xru15.DECAL_SIZE or 4.2,
            lifetime = xru15.LIFETIME or 25
        }
        xzg20("SprayPlaced", xbq50)
    end)
end

-- ============================================================
-- 9. HOOK INCOMING COSMETIC UI STATES & INTERCEPT COSMETIC REMOTES ONLY
--    (ZERO __namecall overhead, ZERO PlayerStateChanged interference!)
-- ============================================================
_G.YDX_FC_REMOTE_TRANSFORMERS = {
    ShopState = xvc20,
    AgentMasteryState = xro33,
    xsa68 = xjc28,
    BuddyState = function() return xpy55() end,
    SprayState = function() return xfg53() end,
    PlayerCardState = function() return xcc23() end,
    ProgressionState = xxo39,
    LobbyStateChanged = xse51("LobbyStateChanged"),
    ScoreboardChanged = xse51("ScoreboardChanged"),
    MatchStateChanged = xse51("MatchStateChanged"),
    RankMatchSummary = xse51("RankMatchSummary"),
}
local xed34 = _G.YDX_FC_REMOTE_TRANSFORMERS

for _, xgh62 in ipairs(xla66:GetChildren()) do
    if xgh62:IsA("RemoteEvent") then
        local rn = string.lower(xgh62.Name)
        if (string.find(rn, "variant") or string.find(rn, "chroma")) and string.find(rn, "state") and xed34[xgh62.Name] == nil then
            xed34[xgh62.Name] = xjc28
        end
    end
end

-- Wrap existing OnClientEvent connections ONLY on the 7 cosmetic UI remotes (NEVER touch PlayerStateChanged / gameplay remotes!)
_G.YDX_FC_WRAPPED_CONNS = _G.YDX_FC_WRAPPED_CONNS or setmetatable({}, { __mode = "k" })
local xuz13 = _G.YDX_FC_WRAPPED_CONNS

local function xch87(remoteName)
    pcall(function()
        local xgh62 = xla66:FindFirstChild(remoteName)
        if not xgh62 or not xgh62:IsA("RemoteEvent") then return end
        if type(getconnections) ~= "function" then return end

        for _, xsq42 in ipairs(getconnections(xgh62.OnClientEvent)) do
            local fn = xsq42.Function
            if fn and not xuz13[fn] and xsq42.Enabled ~= false then
                xuz13[fn] = true
                pcall(function()
                    xsq42:Disable()
                    local xda99 = function(payload, ...)
                        if _G.YDX_FC_IS_SYNTHETIC then
                            return fn(payload, ...)
                        end
                        local xhy36 = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                        local xuv35 = xhy36 and xhy36(payload, ...) or payload
                        return fn(xuv35, ...)
                    end
                    xuz13[xda99] = true
                    local xnv24 = xgh62.OnClientEvent:Connect(xda99)
                    if xnv24 and type(getconnections) == "function" then
                        for _, c2 in ipairs(getconnections(xgh62.OnClientEvent)) do
                            if c2.Function and c2.Enabled ~= false then
                                xuz13[c2.Function] = true
                            end
                        end
                    end
                end)
            end
        end
    end)
end

for remName in pairs(xed34) do
    xch87(remName)
end

-- Also patch TacticalUI.bridge.onRemote cleanly (using true original) so any newly mounted React UI gets unlocked states
if xnv85 and type(xnv85.onRemote) == "function" then
    xus57(xnv85)
    local xph61 = xrz34(xnv85, "onRemote")
    xnv85.onRemote = function(remoteName, callback)
        local xdm24 = xed34[remoteName]
        if xdm24 and type(callback) == "function" then
            local xeb38 = function(payload, ...)
                if not _G.YDX_FC_IS_SYNTHETIC then
                    local xhy36 = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                    if xhy36 then
                        payload = xhy36(payload, ...)
                    end
                end
                return callback(payload, ...)
            end
            xuz13[xeb38] = true
            local xsq42 = xph61(remoteName, xeb38)
            task.defer(function()
                local xhy36 = _G.YDX_FC_REMOTE_TRANSFORMERS and _G.YDX_FC_REMOTE_TRANSFORMERS[remoteName]
                local xkb23 = xhy36 and xhy36(nil) or xdm24(nil)
                if xkb23 ~= nil then
                    pcall(callback, xkb23)
                end
            end)
            return xsq42
        end
        return xph61(remoteName, callback)
    end
end

-- Helper to bind RemoteEvent handlers via lightweight Lua accessor proxies (Net.event / TacticalUI.bridge.remote)
-- ZERO __namecall metamethod hook on game, ZERO RemoteEvent.FireServer C-hook, ZERO PlayerStateChanged interference!
if _G.YDX_FC_REMOTE_HANDLERS then
    table.clear(_G.YDX_FC_REMOTE_HANDLERS)
end
_G.YDX_FC_REMOTE_HANDLERS_BY_NAME = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME or {}
table.clear(_G.YDX_FC_REMOTE_HANDLERS_BY_NAME)
local xaz13 = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME

local function xuh73(remoteName, fn)
    xaz13[remoteName] = fn
end

local function xgo90(id)
    if type(id) ~= "string" then return false end
    if xjl82[id] ~= nil then return true end
    if xtg61 and type(xtg61.byWeapon) == "table" and xtg61.byWeapon[id] ~= nil then return true end
    return xnf87.EquippedSkins[id] ~= nil
end

local function xnx25(weaponId, skinId, variantId, hasExplicitVariant)
    if type(skinId) == "string" and xii43[skinId] and not xxg63[skinId] then
        local xyx51 = xii43[skinId]
        variantId = skinId
        hasExplicitVariant = true
        skinId = xyx51.skinId
        weaponId = weaponId or xyx51.weaponId
    end
    if type(skinId) == "string" and xxg63[skinId] and not weaponId then
        weaponId = xxg63[skinId].weaponId
    end
    if type(weaponId) == "string" and (not skinId or skinId == "") then
        skinId = xnf87.EquippedSkins[weaponId]
    end

    if type(weaponId) == "string" and type(skinId) == "string" and skinId ~= "" then
        xnf87.EquippedSkins[weaponId] = skinId
    end

    if hasExplicitVariant then
        if type(skinId) == "string" and skinId ~= "" then
            xnf87.EquippedVariantsBySkin[skinId] = variantId
        end
        if type(weaponId) == "string" and weaponId ~= "" then
            xnf87.EquippedVariantsByWeapon[weaponId] = variantId
        end
    elseif type(skinId) == "string" and skinId ~= "" and type(weaponId) == "string" then
        -- Switching skin with no explicit variant arg: sync weapon variant to that skin's saved variant (or nil)
        xnf87.EquippedVariantsByWeapon[weaponId] = xnf87.EquippedVariantsBySkin[skinId]
    end

    xao76()
    if type(weaponId) == "string" and type(skinId) == "string" then
        xpr49(weaponId, skinId)
    end
    task.defer(function()
        xzg20("SkinState", xjc28())
        xcp87()
    end)
end

local function xiz62(...)
    local xiz82 = select("#", ...)
    local a1, a2, a3, a4 = ...

    if type(a1) == "table" then
        local op = string.lower(tostring(a1.op or a1.action or a1.type or ""))
        if op == "sync" then
            task.defer(function()
                xzg20("SkinState", xjc28())
                xcp87()
            end)
            return false
        end
        local xgy16 = a1.weaponId or a1.weapon
        local xfj60 = a1.skinId or a1.skin
        local xle46 = a1.variantId or a1.variant or a1.chromaId or a1.chroma or a1.colorId or a1.color or a1.styleId or a1.style
        local xpe20 = (a1.variantId ~= nil or a1.variant ~= nil or a1.chromaId ~= nil or a1.chroma ~= nil or a1.colorId ~= nil or a1.color ~= nil or a1.styleId ~= nil or a1.style ~= nil)
        xnx25(xgy16, xfj60, xle46, xpe20)
        return true
    end

    if type(a1) == "string" then
        local xhq55 = string.lower(a1)
        if xhq55 == "sync" then
            task.defer(function()
                xzg20("SkinState", xjc28())
                xcp87()
            end)
            return false
        elseif xhq55 == "equip" or xhq55 == "retry" then
            if type(a2) == "string" and type(a3) == "string" then
                xnx25(a2, a3, a4, xiz82 >= 4)
                return true
            end
        elseif string.find(xhq55, "variant") or string.find(xhq55, "chroma") or string.find(xhq55, "color") or string.find(xhq55, "style") then
            local xgy16, xfj60, xle46 = nil, nil, nil
            for idx = 2, xiz82 do
                local xeg80 = select(idx, ...)
                if type(xeg80) == "string" and xxg63[xeg80] and not xfj60 then
                    xfj60 = xeg80
                    xgy16 = xgy16 or xxg63[xeg80].weaponId
                elseif type(xeg80) == "string" and xgo90(xeg80) and not xgy16 then
                    xgy16 = xeg80
                elseif xeg80 ~= nil and xle46 == nil then
                    xle46 = xeg80
                end
            end
            xnx25(xgy16, xfj60, xle46, true)
            return true
        end
    end

    return false
end

xuh73("SkinAction", xiz62)
for _, xgh62 in ipairs(xla66:GetChildren()) do
    if xgh62:IsA("RemoteEvent") then
        local rn = string.lower(xgh62.Name)
        if (string.find(rn, "variant") or string.find(rn, "chroma")) and string.find(rn, "action") then
            xaz13[xgh62.Name] = xiz62
        end
    end
end

xuh73("BuddyAction", function(data)
    if type(data) == "table" then
        if data.op == "equip" and type(data.weaponId) == "string" and type(data.buddyId) == "string" then
            xnf87.EquippedBuddies[data.weaponId] = data.buddyId
            xao76()
            DestroyActiveFirstPersonBuddy()
            task.defer(function()
                xiw23()
                xzg20("BuddyState", xpy55())
                if xtz43 and xtz43.Changed then
                    xtz43.Changed:Fire(xpy55())
                end
            end)
            return true
        elseif data.op == "unequip" and type(data.weaponId) == "string" then
            xnf87.EquippedBuddies[data.weaponId] = nil
            xao76()
            DestroyActiveFirstPersonBuddy()
            task.defer(function()
                xiw23()
                xzg20("BuddyState", xpy55())
                if xtz43 and xtz43.Changed then
                    xtz43.Changed:Fire(xpy55())
                end
            end)
            return true
        end
    end
    return false
end)

xuh73("SprayAction", function(data)
    if type(data) == "table" then
        if data.op == "equip" and tonumber(data.slot) and type(data.sprayId) == "string" then
            local s = math.clamp(math.floor(tonumber(data.slot)), 1, 4)
            xnf87.SprayWheel[s] = data.sprayId
            xao76()
            task.defer(function()
                xzg20("SprayState", xfg53())
                if xfc94 and xfc94.Changed then
                    xfc94.Changed:Fire(xfg53())
                end
            end)
            return true
        elseif data.op == "cast" then
            task.defer(xtm91, data.slot)
        end
    end
    return false
end)

xuh73("PlayerCardAction", function(action, cardId)
    if (action == "Equip" or action == "Retry") and type(cardId) == "string" then
        xnf87.EquippedCardId = cardId
        xao76()
        task.defer(function()
            xxi78()
            xzg20("PlayerCardState", xcc23())
            xmq82()
        end)
        return true
    elseif action == "Sync" then
        task.defer(function()
            xxi78()
            xzg20("PlayerCardState", xcc23())
            xmq82()
        end)
    end
    return false
end)

xuh73("TitleAction", function(action, titleId)
    if action == "Equip" and type(titleId) == "string" then
        xnf87.EquippedTitleId = titleId
        xao76()
        task.defer(function()
            xxi78()
            xzg20("ProgressionState", xxo39())
            xmq82()
        end)
        return true
    end
    return false
end)

xuh73("AgentMasteryAction", function(data)
    if type(data) == "table" then
        if data.op == "equipId" and type(data.agentId) == "string" and type(data.kind) == "string" then
            local xrq49 = xke39(data.agentId)
            if data.kind == "background" then
                xrq49.background = tostring(data.value or "lore")
            elseif data.kind == "pose" then
                xrq49.pose = tostring(data.value or "mastery1")
            elseif data.kind == "border" then
                xrq49.border = tonumber(data.value) or 4
            elseif data.kind == "title" then
                xrq49.title = tostring(data.value or "")
                if xrq49.title ~= "" then
                    xnf87.EquippedTitleId = xrq49.title
                    LocalPlayer:SetAttribute("TitleId", xrq49.title)
                end
            elseif data.kind == "tracker" then
                local slot = tonumber(data.slot) or 1
                if type(xrq49.trackers) ~= "table" then
                    xrq49.trackers = { "kills", "acs", "hsRate" }
                end
                xrq49.trackers[slot] = tostring(data.value or "")
            end
            xao76()
            task.defer(function()
                xxi78()
                xzg20("AgentMasteryState", xro33())
                xzg20("ProgressionState", xxo39())
                xmq82()
            end)
            return true
        elseif data.op == "sync" or data.op == "buyStage" or data.op == "buyContractTier" or data.op == "markRead" then
            task.defer(function()
                xxi78()
                xzg20("AgentMasteryState", xro33())
                xmq82()
            end)
            if data.op ~= "sync" then
                return true
            end
        end
    end
    return false
end)

xuh73("ShopAction", function(action, targetId)
    if action == "EquipBundle" and type(targetId) == "string" then
        if xpa58 and type(xpa58.bundleById) == "function" then
            local xnm26 = xpa58.bundleById(targetId)
            if type(xnm26) == "table" then
                if type(xnm26.skinIds) == "table" then
                    for _, xfj60 in ipairs(xnm26.skinIds) do
                        local xon97 = xxg63[xfj60]
                        if xon97 and type(xon97.weaponId) == "string" then
                            xnf87.EquippedSkins[xon97.weaponId] = xfj60
                        end
                    end
                end
                if type(xnm26.cardId) == "string" then
                    xnf87.EquippedCardId = xnm26.cardId
                    LocalPlayer:SetAttribute("PlayerCardId", xnm26.cardId)
                end
                if type(xnm26.titleId) == "string" then
                    xnf87.EquippedTitleId = xnm26.titleId
                    LocalPlayer:SetAttribute("TitleId", xnm26.titleId)
                end
                xao76()
            end
        end
        task.defer(xhn99)
        return true
    elseif action == "Sync" or action == "Retry" then
        task.defer(xhn99)
    elseif action == "UnlockAgent" or action == "RentAgent" or action == "BuyBundleGems" or action == "BuyDailySkin" or action == "BuyDailyCard" then
        task.defer(xhn99)
        return true
    end
    return false
end)

-- ============================================================
-- 10. COMBAT: SILENT AIM (FOV + WALL CHECK), THIRD PERSON [V] & HUD
-- ============================================================
local xhx25 = {}

local function xer65()
    if not LocalPlayer then return end
    local xtj74 = { "PlayerCardId", "TitleId" }
    for attrName in pairs(xqb97) do
        table.insert(xtj74, attrName)
    end
    for _, attrName in ipairs(xtj74) do
        table.insert(xhx25, LocalPlayer:GetAttributeChangedSignal(attrName):Connect(function()
            if xld13 then return end
            local xah29 = xck65(attrName)
            if xah29 ~= nil and LocalPlayer:GetAttribute(attrName) ~= xah29 then
                task.defer(xxi78)
            end
        end))
    end
end
xer65()
xxi78()

-- Sync skins/attributes cleanly ONLY on spawn (never spam RenderStepped or block weapon switching!)
table.insert(xhx25, LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.25)
    xiw23()
    xcp87()
end))

local xgk15 = "YDX_FC_ThirdPersonCam"
local xhu22 = xnf87.Combat
local SetThirdPerson
local CollectTargetPoints, IsTargetVisible, GetEnemyModels, GetBestSilentAimTarget, SolveNoSpreadRecoilDir, GetCrosshairTargetPoint
do
local xfl30 = RaycastParams.new()
xfl30.FilterType = Enum.RaycastFilterType.Exclude
xfl30.RespectCanCollide = true

local function xdf90()
    return LocalPlayer.Team and LocalPlayer.Team.Name or nil
end

local function xww56(box)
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

CollectTargetPoints = function(model, xek42, wantBone)
    local xsx16, chestPos, bodyPos = nil, nil, xek42.Position
    if xhm11 and type(xhm11.boxes) == "function" and xoc54 then
        local ok, boxes = pcall(function()
            local xrq60 = (workspace:GetAttribute("HitboxRig") == "Vane") and xoc54 or (xoc54.Slim or xoc54)
            return xhm11.boxes(xek42.CFrame, model:GetAttribute("Crouching") == true, xrq60)
        end)
        if ok and type(boxes) == "table" then
            for k, box in pairs(boxes) do
                local xto35 = ""
                if type(k) == "string" then
                    xto35 = string.lower(k)
                elseif type(box) == "table" then
                    xto35 = string.lower(tostring(box.zone or box.name or box.part or ""))
                end
                local xvd93 = xww56(box)
                if xvd93 then
                    if string.find(xto35, "head") then
                        xsx16 = xsx16 or xvd93
                    elseif string.find(xto35, "upper") or string.find(xto35, "chest") or string.find(xto35, "torso") or string.find(xto35, "body") then
                        chestPos = chestPos or xvd93
                    end
                end
            end
        end
    end

    if not xsx16 then
        local h = model:FindFirstChild("Head")
        xsx16 = (h and h:IsA("BasePart") and h.Position) or (xek42.Position + Vector3.new(0, 1.5, 0))
    end
    if not chestPos then
        local ut = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
        chestPos = (ut and ut:IsA("BasePart") and ut.Position) or (xek42.Position + Vector3.new(0, 0.35, 0))
    end

    if wantBone == "Head" then
        return { xsx16 }
    elseif wantBone == "Body" then
        return { chestPos, bodyPos }
    end
    return { xsx16, chestPos, bodyPos }
end

local function xas24(originPos, xwo73, targetModel, xws16)
    local xjh68 = xwo73 - originPos
    if xjh68.Magnitude < 0.1 then return true end
    local xfk25 = table.clone(xws16)
    for _ = 1, 4 do
        xfl30.FilterDescendantsInstances = xfk25
        local xti35 = workspace:Raycast(originPos, xjh68, xfl30)
        if not xti35 then return true end
        local xsc63 = xti35.Instance
        if not xsc63 then return true end
        if targetModel and xsc63:IsDescendantOf(targetModel) then return true end
        if xsc63.Transparency >= 0.85 or xsc63.CanCollide == false then
            table.insert(xfk25, xsc63)
        else
            return false
        end
    end
    return false
end

IsTargetVisible = function(originPos, xwo73, targetModel, xws16)
    if not xhu22.WallCheck and not (xhu22.SilentAimEnabled and xhu22.RageMode) then
        return xas24(originPos, xwo73, targetModel, xws16)
    end
    return xas24(originPos, xwo73, targetModel, xws16)
end

GetEnemyModels = function()
    local xva76 = LocalPlayer.Character
    local xya90 = LocalPlayer.Team
    local xoh98 = xdf90()
    local xen18 = {}
    for _, plr in ipairs(xxi26:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character ~= xva76 and (xya90 == nil or plr.Team ~= xya90) then
            table.insert(xen18, { model = plr.Character, name = plr.DisplayName or plr.Name })
        end
    end
    local xrw35 = workspace:FindFirstChild("Dummies")
    if xrw35 then
        for _, d in ipairs(xrw35:GetChildren()) do
            if d:IsA("Model") and d:GetAttribute("Side") ~= xoh98 then
                table.insert(xen18, { model = d, name = d.Name })
            end
        end
    end
    return xen18
end

local function xhd91(xek42, xvd93)
    if not xhu22.TargetLead then return xvd93 end
    local xrt97 = 0.1
    pcall(function()
        local xnp31 = LocalPlayer:GetNetworkPing()
        if type(xnp31) == "number" and xnp31 > 0 then
            xrt97 = math.clamp(xnp31 * 0.5, 0.015, 0.25)
        end
    end)
    local xjk48 = xek42.AssemblyLinearVelocity
    local xro75 = xjk48.Magnitude
    if xro75 > 1 then
        if xro75 > 80 then xjk48 = xjk48.Unit * 80 end
        return xvd93 + xjk48 * xrt97
    end
    return xvd93
end

GetBestSilentAimTarget = function(originPos, xcx97)
    local xzs23 = workspace.CurrentCamera
    if not xzs23 then return nil, nil, false end
    local vp = xzs23.ViewportSize
    local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
    local xva76 = LocalPlayer.Character
    local xws16 = { xzs23 }
    if xva76 then table.insert(xws16, xva76) end

    local xei39 = xhu22.FovRadius
    local bestVisPos, bestVisModel = nil, nil

    local xmo76 = xhu22.SilentAimEnabled and xhu22.RageMode == true
    local xol16 = xmo76 or (not xhu22.WallCheck)
    local xqu52 = xhu22.FovRadius
    local bestHiddenPos, bestHiddenModel = nil, nil

    local xqh59 = originPos or xzs23.CFrame.Position

    for _, xvr24 in ipairs(GetEnemyModels()) do
        local model = xvr24.model
        local xfo94 = model:FindFirstChildOfClass("Humanoid")
        local xek42 = model:FindFirstChild("HumanoidRootPart")
        if xfo94 and xfo94.Health > 0 and xek42 then
            local xab96 = CollectTargetPoints(model, xek42, xhu22.AimBone)
            if xcx97 and xhu22.AimBone == "Smart" and #xab96 > 1 then
                local xxu45 = table.remove(xab96, 2)
                table.insert(xab96, 1, xxu45)
            end
            for _, rawPos in ipairs(xab96) do
                local xym11 = xhd91(xek42, rawPos)
                local sp = xzs23:WorldToViewportPoint(xym11)
                if sp.Z > 0.1 then
                    local xjx53 = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if xjx53 <= xhu22.FovRadius then
                        if xas24(xqh59, xym11, model, xws16) then
                            if xjx53 < xei39 then
                                xei39 = xjx53
                                bestVisPos = xym11
                                bestVisModel = model
                            end
                            break
                        elseif xol16 and xjx53 < xqu52 then
                            xqu52 = xjx53
                            bestHiddenPos = xym11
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

local function xnr31(vec, fromDir, toDir)
    local xtx85 = fromDir:Cross(toDir)
    local xey54 = xtx85.Magnitude
    local xym68 = math.clamp(fromDir:Dot(toDir), -1, 1)
    if xey54 < 1e-6 then
        if xym68 < 0 then
            local xhf87 = math.abs(fromDir.Y) < 0.9 and Vector3.new(0, 1, 0) or Vector3.new(1, 0, 0)
            return CFrame.fromAxisAngle(fromDir:Cross(xhf87).Unit, math.pi):VectorToWorldSpace(vec)
        end
        return vec
    end
    local xrm69 = math.atan2(xey54, xym68)
    return CFrame.fromAxisAngle(xtx85 / xey54, xrm69):VectorToWorldSpace(vec)
end

SolveNoSpreadRecoilDir = function(xav95, payload)
    if not xhu22.NoSpreadRecoil then return xav95 end
    if not (xun49 and xxa35 and xoh37 and xgi28 and (os.clock() - xgi28.at) < 0.2) then
        return xav95
    end
    local xvx99 = xgi28
    local xeh55 = LocalPlayer.Character
    if not xeh55 or type(xvx99.res) ~= "table" then return xav95 end

    local ok, solved = pcall(function()
        local xrp48 = xvx99.weaponDef
        if not xrp48 and xql47 and type(xql47.get) == "function" and type(payload.weaponId) == "string" then
            xrp48 = xql47.get(payload.weaponId)
            if xrp48 and xem84 and type(xem84.forCharacter) == "function" then
                xrp48 = xem84.forCharacter(xrp48, xeh55)
            end
        end
        if type(xrp48) ~= "table" then return xav95 end

        local isAlt = xvx99.isAlt == true or payload.alt == true
        local isAiming = xvx99.isAiming == true or payload.aiming == true
        local xhs72 = isAlt and xrp48.altFire or nil
        local moveSpeed = tonumber(payload.moveSpeed) or 0
        local grounded = payload.grounded ~= false
        local xre40 = (moveSpeed > 0.05) and (xeh55:GetAttribute("Walking") == true) or false
        local xbi33 = xeh55:GetAttribute("Crouching") == true
        local sliding = false
        if moveSpeed > 0.05 and xqp85 and type(xqp85.fromCharacter) == "function" and type(xqp85.sliding) == "function" then
            local okS, sRes = pcall(function()
                return xqp85.sliding(xqp85.fromCharacter(xeh55), workspace:GetServerTimeNow())
            end)
            if okS then sliding = sRes == true end
        end
        local xte20 = (moveSpeed > 0.05 and xeh55:GetAttribute("OnRope") ~= nil) and moveSpeed or nil

        local xjo98 = "Still"
        if not isAlt and moveSpeed > 0.05 and type(xun49.band) == "function" then
            xjo98 = xun49.band(moveSpeed, grounded, xre40, sliding, xte20)
        elseif not grounded and type(xun49.band) == "function" then
            xjo98 = xun49.band(moveSpeed, grounded, xre40, sliding, xte20)
        end
        local xmv31 = xun49.statsFor(xrp48, xhs72, isAiming)
        local xfe78 = xqn72 or xun49.totalError
        local xsp25 = xde30 or xxa35.offset
        local sx, sy = xfe78(xmv31, xjo98, xbi33, xvx99.res.bloom or 0)
        local rPitch, rYaw = xsp25(xrp48.recoil, xvx99.res.stability or 0, xvx99.seed or 0, xvx99.res.burstStart or 0)
        local pellets = (xhs72 and xhs72.pellets) or xrp48.pellets or 1
        local xam86 = xvx99.res.shotIndex or 0
        local xdn77 = xrj31 or xoh37.compute

        local xyc18 = xav95.Unit
        for _ = 1, 3 do
            local xen44 = xdn77(xyc18, rPitch, rYaw, sx, sy, pellets, xvx99.seed or 0, xam86)
            local xtb83 = type(xen44) == "table" and xen44[1]
            if typeof(xtb83) ~= "Vector3" then break end
            xtb83 = xtb83.Unit
            if xtb83:Dot(xav95) >= 0.999999 then
                break
            end
            xyc18 = xnr31(xyc18, xtb83, xav95).Unit
        end
        return xyc18
    end)
    if ok and typeof(solved) == "Vector3" and solved.Magnitude > 0.5 then
        return solved.Unit
    end
    return xav95
end

GetCrosshairTargetPoint = function(xzs23, xeh55, xsx16)
    local xka77 = xzs23.CFrame.Position
    local xrd21 = xzs23.CFrame.LookVector
    local xsr43 = math.max(0, (xsx16 - xka77):Dot(xrd21) + 0.5)
    local xxa32 = xka77 + xrd21 * xsr43
    xfl30.FilterDescendantsInstances = { xeh55, xzs23 }
    local xti35 = workspace:Raycast(xxa32, xrd21 * 1000, xfl30)
    if xti35 then
        return xti35.Position
    end
    return xka77 + xrd21 * 500
end
end

local xhi13 = {}
do
    local xvr38 = false
    local xvb29 = nil
    local xbs73 = nil
    local xru65 = nil
    local xfs19 = nil
    local xru54 = 0
    local xgw58 = os.clock()
    local xpp29 = RaycastParams.new()
    xpp29.FilterType = Enum.RaycastFilterType.Exclude
    xpp29.RespectCanCollide = true

    local function xnd56(targetModel, targetHrp, xva76, xyw28, xzs23)
        local xoa70 = targetHrp.Position
        local xzl56 = targetHrp.CFrame.LookVector
        local xgz83 = Vector3.new(xzl56.X, 0, xzl56.Z)
        if xgz83.Magnitude < 1e-4 then
            xgz83 = Vector3.new(0, 0, -1)
        else
            xgz83 = xgz83.Unit
        end

        local xzs21 = 3.6
        xpp29.FilterDescendantsInstances = { xva76, targetModel, xzs23 }

        -- Try direct behind first, then slight shoulder-arc angles if wall is immediately behind target
        local xao67 = { 0, 0.55, -0.55, 1.1, -1.1 }
        local xuu73 = nil
        for _, ang in ipairs(xao67) do
            local xrn58 = (CFrame.Angles(0, ang, 0):VectorToWorldSpace(-xgz83)).Unit
            local xbh19 = workspace:Raycast(xoa70, xrn58 * (xzs21 + 0.9), xpp29)
            if not xbh19 or xbh19.Distance >= 2.1 then
                local xnr95 = xbh19 and math.max(1.8, xbh19.Distance - 0.85) or xzs21
                xuu73 = xoa70 + xrn58 * xnr95
                break
            end
        end

        local xqi36 = false
        if not xuu73 then
            -- Boxed tightly against walls on all back arcs: hover cleanly just above & behind shoulders
            local xsl58 = -xgz83
            xuu73 = xoa70 + xsl58 * 1.45 + Vector3.new(0, 2.2, 0)
        else
            -- Snap cleanly onto real floor below target when within normal height so FloorMaterial stays grounded
            local xgq15 = workspace:Raycast(xuu73 + Vector3.new(0, 1.5, 0), Vector3.new(0, -6.5, 0), xpp29)
            if xgq15 and xgq15.Normal.Y > 0.5 then
                local xqt34 = math.clamp((xyw28 and xyw28.HipHeight or 2.0) + 1.0, 2.2, 3.6)
                local xnm15 = workspace:Raycast(xgq15.Position + Vector3.new(0, 0.4, 0), Vector3.new(0, 4.6, 0), xpp29)
                if not xnm15 or xnm15.Distance >= 4.2 then
                    xuu73 = Vector3.new(xuu73.X, xgq15.Position.Y + xqt34, xuu73.Z)
                    xqi36 = true
                end
            end
            if not xqi36 then
                xuu73 = xuu73 + Vector3.new(0, 0.35, 0)
            end
        end

        local xnp82 = Vector3.new(xoa70.X, xuu73.Y, xoa70.Z)
        return CFrame.lookAt(xuu73, xnp82), xqi36
    end

    local function xnz35(dt)
        if not xvr38 or not xbs73 or not xru65 or not xru65.Parent then return false end
        local xva76 = LocalPlayer.Character
        local xhv79 = xva76 and xva76:FindFirstChild("HumanoidRootPart")
        local xyw28 = xva76 and xva76:FindFirstChildOfClass("Humanoid")
        local xzs23 = workspace.CurrentCamera
        if not xva76 or not xhv79 or not xyw28 or xyw28.Health <= 0 or not xzs23 then return false end

        local behindCF, xqi36 = xnd56(xbs73, xru65, xva76, xyw28, xzs23)
        local xhm54 = xhv79.Position
        local xwo73 = behindCF.Position
        local xer72 = xwo73 - xhm54
        local xms62 = xer72.Magnitude

        -- Smooth orbital curve when tracking close-range enemy turns without clipping through enemy torso
        local xkx34 = behindCF
        if dt and xms62 > 0.15 and xms62 <= 10.5 then
            local xoa70 = xru65.Position
            local xxh30 = 1 - math.exp(-dt * 28)
            local xrr49 = xhm54:Lerp(xwo73, xxh30)
            local xgb18 = Vector3.new(xrr49.X - xoa70.X, 0, xrr49.Z - xoa70.Z)
            if xgb18.Magnitude < 2.2 and xgb18.Magnitude > 1e-3 then
                local xre15 = xgb18.Unit * 2.4
                xrr49 = Vector3.new(xoa70.X + xre15.X, xrr49.Y, xoa70.Z + xre15.Z)
            end
            xpp29.FilterDescendantsInstances = { xva76, xbs73, xzs23 }
            local xky46 = workspace:Raycast(xhm54, xrr49 - xhm54, xpp29)
            if not xky46 then
                xkx34 = CFrame.lookAt(xrr49, Vector3.new(xoa70.X, xrr49.Y, xoa70.Z))
            end
        end

        -- Match target horizontal momentum and avoid suspicious frozen (0,0,0) air velocity
        local xhw32 = xru65.AssemblyLinearVelocity
        local xbk45 = Vector3.new(xhw32.X, 0, xhw32.Z)
        local xdq46 = math.max(16, xyw28.WalkSpeed * 1.15)
        if xbk45.Magnitude > xdq46 then
            xbk45 = xbk45.Unit * xdq46
        end
        local xfy12 = xqi36 and math.clamp(xhw32.Y, -2, 2) or (-1.6 - math.abs(math.sin(os.clock() * 8)) * 1.6)

        xhv79.AssemblyLinearVelocity = Vector3.new(xbk45.X, xfy12, xbk45.Z)
        xhv79.AssemblyAngularVelocity = Vector3.zero
        xva76:PivotTo(xkx34)
        return true
    end

    function xhi13.End(shouldTeleportBack)
        local xdv43 = xvb29
        xvr38 = false
        xbs73 = nil
        xru65 = nil
        xfs19 = nil
        xvb29 = nil

        if shouldTeleportBack and xdv43 then
            local xva76 = LocalPlayer.Character
            local xhv79 = xva76 and xva76:FindFirstChild("HumanoidRootPart")
            local xyw28 = xva76 and xva76:FindFirstChildOfClass("Humanoid")
            if xva76 and xhv79 and xyw28 and xyw28.Health > 0 then
                pcall(function()
                    xyw28:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                    xyw28:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                end)
                xhv79.AssemblyLinearVelocity = Vector3.new(0, -0.5, 0)
                xhv79.AssemblyAngularVelocity = Vector3.zero
                xva76:PivotTo(xdv43)
                pcall(function()
                    if xyw28:GetState() == Enum.HumanoidStateType.Freefall then
                        xyw28:ChangeState(Enum.HumanoidStateType.Running)
                    end
                end)
            end
        end
    end

    function xhi13.BeginOrKeep(targetModel)
        if not (xhu22.SilentAimEnabled and xhu22.RageMode) then return false end
        if not targetModel or not targetModel.Parent then return false end
        local xva76 = LocalPlayer.Character
        local xhv79 = xva76 and xva76:FindFirstChild("HumanoidRootPart")
        local xyw28 = xva76 and xva76:FindFirstChildOfClass("Humanoid")
        local xru41 = targetModel:FindFirstChild("HumanoidRootPart")
        local xkt41 = targetModel:FindFirstChildOfClass("Humanoid")
        if not xva76 or not xhv79 or not xyw28 or xyw28.Health <= 0 or not xru41 or not xkt41 or xkt41.Health <= 0 then
            return false
        end

        if not xvr38 then
            xvb29 = xhv79.CFrame
        end
        xvr38 = true
        xbs73 = targetModel
        xru65 = xru41
        xfs19 = xkt41
        xru54 = os.clock()
        xgw58 = os.clock()
        xnz35(nil)
        return true
    end

    function xhi13.GetLockedTarget()
        if xvr38 and xbs73 and xbs73.Parent
            and xfs19 and xfs19.Health > 0 and xru65 and xru65.Parent then
            return xbs73, xru65
        end
        return nil, nil
    end

    function xhi13.Step(dt)
        if not xvr38 then return end
        local xvi52 = os.clock()
        local xmq97 = math.clamp(dt or (xvi52 - xgw58), 0.004, 0.05)
        xgw58 = xvi52

        if not (xhu22.SilentAimEnabled and xhu22.RageMode) then
            xhi13.End(true)
            return
        end
        local xva76 = LocalPlayer.Character
        local xyw28 = xva76 and xva76:FindFirstChildOfClass("Humanoid")
        if not xva76 or not xyw28 or xyw28.Health <= 0 then
            xhi13.End(false)
            return
        end
        if not xbs73 or not xbs73.Parent
            or not xru65 or not xru65.Parent
            or not xfs19 or xfs19.Health <= 0 then
            xhi13.End(true)
            return
        end

        local xrn44 = xko60:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        local xcp54 = (xvi52 - xru54) < 0.16
        if not xrn44 and not xcp54 then
            xhi13.End(true)
            return
        end

        xnz35(xmq97)
    end
end

xaz13["Fire"] = function(payload, ...)
    if type(payload) ~= "table" then return false end
    if not xhu22.SilentAimEnabled and not xhu22.NoSpreadRecoil and not xis32 then
        return false
    end

    local xzs23 = workspace.CurrentCamera
    local xeh55 = LocalPlayer.Character
    if not xzs23 or not xeh55 then return false end

    local xnc32 = xeh55:FindFirstChild("Head")
    local xek42 = xeh55:FindFirstChild("HumanoidRootPart")
    local xsx16 = (xnc32 and xnc32.Position) or (xek42 and (xek42.Position + Vector3.new(0, 1.5, 0)))

    local xeu83 = xis32 and xsx16 or (typeof(payload.origin) == "Vector3" and payload.origin or xsx16)
    if not xeu83 then return false end
    if xis32 and xsx16 then
        payload.origin = xsx16
    end

    local xwx18 = xhu22.SilentAimEnabled and xhu22.RageMode == true
    if xhu22.NoSpreadRecoil or xwx18 then
        payload.moveSpeed = 0
        payload.grounded = true
    end

    if xhu22.SilentAimEnabled then
        local xym11, aimModel = nil, nil
        local lockedModel, lockedHrp = nil, nil
        if xwx18 then
            lockedModel, lockedHrp = xhi13.GetLockedTarget()
        end
        if lockedModel and lockedHrp then
            aimModel = lockedModel
            local xog59 = CollectTargetPoints(lockedModel, lockedHrp, xhu22.AimBone)
            xym11 = xog59[1] or lockedHrp.Position
        else
            local xcx97 = false
            if xql47 and type(xql47.get) == "function" and type(payload.weaponId) == "string" then
                local xec36 = xql47.get(payload.weaponId)
                if xec36 then
                    local xmi41 = payload.alt and xec36.altFire or nil
                    xcx97 = ((xmi41 and xmi41.pellets) or xec36.pellets or 1) > 1
                end
            end
            xym11, aimModel = GetBestSilentAimTarget(xeu83, xcx97)
        end

        if xym11 then
            local xiu24 = xeu83
            if xwx18 and aimModel and xhi13.BeginOrKeep(aimModel) then
                local xgh61 = xeh55:FindFirstChild("Head")
                local xsf86 = xeh55:FindFirstChild("HumanoidRootPart")
                local xkj99 = (xgh61 and xgh61.Position) or (xsf86 and (xsf86.Position + Vector3.new(0, 1.5, 0)))
                if xkj99 then
                    local xog59 = CollectTargetPoints(aimModel, aimModel:FindFirstChild("HumanoidRootPart") or xek42, xhu22.AimBone)
                    xym11 = xog59[1] or xym11
                    xiu24 = xkj99
                    payload.origin = xkj99
                end
            end
            if (xym11 - xiu24).Magnitude > 0.05 then
                local xav95 = (xym11 - xiu24).Unit
                payload.aimDir = SolveNoSpreadRecoilDir(xav95, payload)
                return false
            end
        end
    end

    if xis32 and xsx16 then
        local xvo85 = GetCrosshairTargetPoint(xzs23, xeh55, xsx16)
        if (xvo85 - xsx16).Magnitude > 0.05 then
            payload.aimDir = SolveNoSpreadRecoilDir((xvo85 - xsx16).Unit, payload)
            return false
        end
    end

    if xhu22.NoSpreadRecoil and typeof(payload.aimDir) == "Vector3" and payload.aimDir.Magnitude > 0.05 then
        payload.aimDir = SolveNoSpreadRecoilDir(payload.aimDir.Unit, payload)
    end
    return false
end

xaz13["Melee"] = function(payload, ...)
    if type(payload) ~= "table" then return false end
    if not xhu22.SilentAimEnabled and not xis32 then
        return false
    end

    local xzs23 = workspace.CurrentCamera
    local xeh55 = LocalPlayer.Character
    if not xzs23 or not xeh55 then return false end
    local xnc32 = xeh55:FindFirstChild("Head")
    local xek42 = xeh55:FindFirstChild("HumanoidRootPart")
    local xsx16 = (xnc32 and xnc32.Position) or (xek42 and (xek42.Position + Vector3.new(0, 1.5, 0)))
    if not xsx16 then return false end

    if xhu22.SilentAimEnabled then
        local xym11 = GetBestSilentAimTarget(xsx16)
        if xym11 and (xym11 - xsx16).Magnitude <= 16 and (xym11 - xsx16).Magnitude > 0.05 then
            payload.aimDir = (xym11 - xsx16).Unit
            return false
        end
    end

    if xis32 then
        local xvo85 = GetCrosshairTargetPoint(xzs23, xeh55, xsx16)
        if (xvo85 - xsx16).Magnitude > 0.05 then
            payload.aimDir = (xvo85 - xsx16).Unit
        end
    end
    return false
end

-- Install lightweight Lua proxy wrappers on Net.event / Bridge.remote / Bridge.optionalRemote (ZERO __namecall!)
_G.YDX_FC_PROXY_CACHE = _G.YDX_FC_PROXY_CACHE or setmetatable({}, { __mode = "k" })
local xes12 = _G.YDX_FC_PROXY_CACHE

local function xlj46(remName, realRem)
    if typeof(realRem) ~= "Instance" or not realRem:IsA("RemoteEvent") then
        return realRem
    end
    local xhd35 = _G.YDX_FC_REMOTE_HANDLERS_BY_NAME
    if not xhd35 or not xhd35[remName] then
        return realRem
    end
    local xuo92 = xes12[realRem]
    if xuo92 then
        return xuo92
    end
    local xfu52 = {}
    function xfu52:FireServer(...)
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
    setmetatable(xfu52, {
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
    xes12[realRem] = xfu52
    return xfu52
end

_G.YDX_FC_WRAP_REMOTE_RETURN = xlj46
_G.YDX_FC_LUA_ACC_ORIG = _G.YDX_FC_LUA_ACC_ORIG or {}
local function xuj32(tbl, key, accId)
    if type(tbl) ~= "table" or type(tbl[key]) ~= "function" then return end
    xus57(tbl)
    if not _G.YDX_FC_LUA_ACC_ORIG[accId] then
        local xqi43 = tbl[key]
        if type(hookfunction) == "function" and type(newcclosure) == "function" then
            local xmj97 = nil
            xmj97 = hookfunction(xqi43, newcclosure(function(remName, ...)
                local xxr55 = xmj97(remName, ...)
                local xdt28 = _G.YDX_FC_WRAP_REMOTE_RETURN
                if xdt28 and type(remName) == "string" then
                    return xdt28(remName, xxr55)
                end
                return xxr55
            end))
            _G.YDX_FC_LUA_ACC_ORIG[accId] = xmj97
        else
            _G.YDX_FC_LUA_ACC_ORIG[accId] = xqi43
            tbl[key] = function(remName, ...)
                local xxr55 = xqi43(remName, ...)
                local xdt28 = _G.YDX_FC_WRAP_REMOTE_RETURN
                if xdt28 and type(remName) == "string" then
                    return xdt28(remName, xxr55)
                end
                return xxr55
            end
        end
    end
end

xuj32(xaf49, "event", "Net.event")
xuj32(xnv85, "remote", "Bridge.remote")
xuj32(xnv85, "optionalRemote", "Bridge.optionalRemote")
local xlb96 = {}
do
    local xxq15 = setmetatable({}, { __mode = "k" })
    local xgq87 = setmetatable({}, { __mode = "k" })
    local xaq51 = RaycastParams.new()
    xaq51.FilterType = Enum.RaycastFilterType.Exclude
    xaq51.RespectCanCollide = true

    function xlb96.Restore()
        for part, origTrans in pairs(xxq15) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = origTrans
                end)
            end
            xxq15[part] = nil
        end
        for part, origTrans in pairs(xgq87) do
            if typeof(part) == "Instance" and part.Parent then
                pcall(function()
                    part.LocalTransparencyModifier = origTrans
                end)
            end
            xgq87[part] = nil
        end
    end

    local function xcn46(xeh55, xly69)
        if not xeh55 then return end
        for _, xsc63 in ipairs(xeh55:GetDescendants()) do
            if xsc63:IsA("BasePart") then
                pcall(function()
                    if xly69 then
                        if xgq87[xsc63] == nil then
                            xgq87[xsc63] = xsc63.LocalTransparencyModifier
                        end
                        xsc63.LocalTransparencyModifier = 0
                    end
                end)
            end
        end
    end

    function xlb96.Toast(state)
        pcall(function()
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if not pg then return end
            local xdq74 = pg:FindFirstChild("YDX_FC_TP_Indicator")
            if xdq74 then xdq74:Destroy() end

            local sg = Instance.new("ScreenGui")
            sg.Name = "YDX_FC_TP_Indicator"
            sg.ResetOnSpawn = false
            sg.IgnoreGuiInset = true
            sg.DisplayOrder = 999
            sg.Parent = pg

            local xjw28 = Instance.new("TextLabel")
            xjw28.AnchorPoint = Vector2.new(0.5, 0)
            xjw28.Position = UDim2.new(0.5, 0, 0, 16)
            xjw28.Size = UDim2.fromOffset(230, 32)
            xjw28.BackgroundColor3 = Color3.fromRGB(16, 18, 26)
            xjw28.BackgroundTransparency = 0.15
            xjw28.BorderSizePixel = 0
            xjw28.Font = Enum.Font.GothamBold
            xjw28.TextSize = 13
            xjw28.TextColor3 = state and Color3.fromRGB(110, 245, 165) or Color3.fromRGB(235, 240, 250)
            xjw28.Text = state and "THIRD PERSON [V]: ON" or "THIRD PERSON [V]: OFF"
            xjw28.Parent = sg
            Instance.new("UICorner", xjw28).CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", xjw28)
            st.Thickness = 1.4
            st.Color = state and Color3.fromRGB(70, 225, 140) or Color3.fromRGB(110, 120, 145)
            task.delay(1.8, function()
                if sg and sg.Parent then sg:Destroy() end
            end)
        end)
    end

    local function xbl75(xeh55, xzs23)
        if not xeh55 or not xeh55.Parent then return false end
        local xfo94 = xeh55:FindFirstChildOfClass("Humanoid")
        if not xfo94 or xfo94.Health <= 0 or xfo94:GetState() == Enum.HumanoidStateType.Dead then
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
        if xeh55:GetAttribute("Alive") == false
            or xeh55:GetAttribute("IsAlive") == false
            or xeh55:GetAttribute("Dead") == true
            or xeh55:GetAttribute("IsDead") == true then
            return false
        end
        local xjm30 = xzs23 and xzs23.CameraSubject
        if xjm30 and typeof(xjm30) == "Instance" and not xjm30:IsDescendantOf(xeh55) then
            return false
        end
        return true
    end

    function xlb96.Apply()
        local xzs23 = workspace.CurrentCamera
        if not xis32 or not xzs23 then return end
        local xeh55 = LocalPlayer.Character
        if not xbl75(xeh55, xzs23) then
            if next(xxq15) ~= nil or next(xgq87) ~= nil then
                xlb96.Restore()
            end
            return
        end

        xcn46(xeh55, true)

        for _, child in ipairs(xzs23:GetChildren()) do
            if child:IsA("Model") then
                for _, d in ipairs(child:GetDescendants()) do
                    if d:IsA("BasePart") then
                        if xxq15[d] == nil then
                            xxq15[d] = d.LocalTransparencyModifier
                        end
                        d.LocalTransparencyModifier = 1
                    end
                end
            end
        end

        local xnc32 = xeh55:FindFirstChild("Head")
        local xek42 = xeh55:FindFirstChild("HumanoidRootPart")
        local xmx59 = (xnc32 and xnc32.Position) or (xek42 and (xek42.Position + Vector3.new(0, 1.5, 0))) or xzs23.CFrame.Position
        local xqq95 = xzs23.CFrame.Rotation
        local xnl37 = xqq95.LookVector
        local xrx40 = xqq95.RightVector
        local up = xqq95.UpVector

        local xkn47 = (-xnl37 * 6.0) + (xrx40 * 1.25) + (up * 0.95)
        xaq51.FilterDescendantsInstances = { xeh55, xzs23 }
        local xti35 = workspace:Raycast(xmx59, xkn47, xaq51)
        local xcj22
        if xti35 then
            local xpm85 = math.max(0.8, xti35.Distance - 0.5)
            xcj22 = xmx59 + xkn47.Unit * xpm85
        else
            xcj22 = xmx59 + xkn47
        end
        xzs23.CFrame = CFrame.new(xcj22) * xqq95
    end
end

-- FOV Circle + Modern Tactical Glass Hub ([R-SHIFT] Open/Close)
local xmd24 = nil
local xfl43 = nil
local xrz91 = nil
local xtt65 = nil
local xxo98 = nil
local xax48 = nil
local xbf89 = false
local xbd98 = "Combat"

local function xce23()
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
local xqo69 = {}
local function bind(s, f) local c = s:Connect(f) table.insert(xqo69, c) return c end
local function xfh23(c, p, par) local o = Instance.new(c) for k, v in pairs(p) do o[k] = v end o.Parent = par return o end
local function xcp97(p, r) return xfh23("UICorner", { CornerRadius = UDim.new(0, r) }, p) end
local function xda24(p) return xfh23("UICorner", { CornerRadius = UDim.new(1, 0) }, p) end
local function stroke(p, xzr11, th, tr)
    return xfh23("UIStroke", { Color = xzr11 or T.stroke, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, p)
end
local function xix76(p, props)
    local xyu95 = { BackgroundTransparency = 1, Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = T.text, Text = "", TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd }
    for k, v in pairs(props) do xyu95[k] = v end
    return xfh23("TextLabel", xyu95, p)
end
local function xoo12(o, p, d, s, xrn58)
    local t = xii75:Create(o, TweenInfo.new(d or 0.15, s or Enum.EasingStyle.Quad, xrn58 or Enum.EasingDirection.Out), p)
    t:Play() return t
end
local function xyh56(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function xmx22(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end
local function xhs16(fn, ...) if type(fn) == "function" then local ok, e = pcall(fn, ...) if not ok then warn("[FC GUI] " .. tostring(e)) end end end

local xzz25 = xnf87.Combat
local menuOpen, toggleKey, listening, activeDrag = true, Enum.KeyCode.RightShift, false, nil
local xlr25 = {}
local function xjn36(k, d) local v = xzz25[k] if v == nil then v = d end return v end

local xym42 = xfh23("ScreenGui", { Name = "FC_GuiV2", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 998, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, LocalPlayer:WaitForChild("PlayerGui"))
local window = xfh23("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WIN_W, WIN_H), BackgroundColor3 = T.window, BorderSizePixel = 0, Active = true }, xym42)
xcp97(window, 14) stroke(window, T.stroke, 1)
local xbb78 = xfh23("UIScale", { Scale = 1 }, window)
xfh23("TextButton", { Name = "ModalCatcher", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true, AutoButtonColor = false, ZIndex = 0 }, window)
local xtn28 = xfh23("NumberValue", { Name = "OpenValue", Value = 0.92 }, xym42)
local baseScale, userScale = 1, 1
local function xjj99() xbb78.Scale = baseScale * userScale * xtn28.Value end
local function xjo22()
    local xzs23 = workspace.CurrentCamera if not xzs23 then return end
    local vp = xzs23.ViewportSize
    baseScale = math.clamp(math.min(vp.X / (WIN_W + 60), vp.Y / (WIN_H + 100)), 0.5, 1)
    xjj99()
end
bind(xtn28.Changed, xjj99) xjo22()
do local xzs23 = workspace.CurrentCamera if xzs23 then bind(xzs23:GetPropertyChangedSignal("ViewportSize"), xjo22) end end

local sidebar = xfh23("Frame", { Name = "Sidebar", Size = UDim2.new(0, SIDE_W, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, window)
xcp97(sidebar, 14)
xfh23("Frame", { Name = "SquareEdge", AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0, 14, 1, 0), BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, sidebar)
xfh23("Frame", { Name = "SideDivider", Position = UDim2.fromOffset(SIDE_W, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, window)
local xem81 = xfh23("Frame", { Position = UDim2.fromOffset(16, 16), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, sidebar)
xcp97(xem81, 10)
xfh23("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.accent, T.violet) }, xem81)
xix76(xem81, { Size = UDim2.fromScale(1, 1), Text = "F", Font = Enum.Font.GothamBlack, TextSize = 18, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = T.text })
xix76(sidebar, { Position = UDim2.fromOffset(58, 15), Size = UDim2.new(1, -66, 0, 20), Text = "Fearless", Font = Enum.Font.GothamBold, TextSize = 14 })
xix76(sidebar, { Position = UDim2.fromOffset(58, 32), Size = UDim2.new(1, -66, 0, 16), Text = "Contract | live", TextSize = 10, TextColor3 = T.muted })
local xrc22 = xfh23("Frame", { Position = UDim2.fromOffset(12, 72), Size = UDim2.new(1, -24, 1, -130), BackgroundTransparency = 1 }, sidebar)
xfh23("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, xrc22)
local xwz10 = xix76(sidebar, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -14), Size = UDim2.new(1, -32, 0, 16), Text = "", TextSize = 10, TextColor3 = T.muted })
local xmf50 = xfh23("Frame", { Name = "Content", Position = UDim2.fromOffset(SIDE_W + 1, 0), Size = UDim2.new(1, -(SIDE_W + 1), 1, 0), BackgroundTransparency = 1 }, window)
local xqf17 = xfh23("Frame", { Name = "Topbar", Size = UDim2.new(1, 0, 0, TOP_H), BackgroundTransparency = 1, Active = true }, xmf50)
local xxw79 = xix76(xqf17, { Position = UDim2.fromOffset(18, 10), Size = UDim2.new(1, -80, 0, 22), Font = Enum.Font.GothamBold, TextSize = 16 })
local xod72 = xix76(xqf17, { Position = UDim2.fromOffset(18, 32), Size = UDim2.new(1, -80, 0, 16), TextSize = 11, TextColor3 = T.muted })
xfh23("Frame", { Position = UDim2.fromOffset(0, TOP_H), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = T.stroke, BorderSizePixel = 0 }, xmf50)
local xhn35 = xfh23("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = T.muted, Text = "x" }, xqf17)
xcp97(xhn35, 9)
bind(xhn35.MouseEnter, function() xoo12(xhn35, { BackgroundColor3 = T.rose, TextColor3 = T.text }, 0.12) end)
bind(xhn35.MouseLeave, function() xoo12(xhn35, { BackgroundColor3 = T.row, TextColor3 = T.muted }, 0.12) end)
local xlo41 = xfh23("Frame", { Position = UDim2.fromOffset(0, TOP_H + 1), Size = UDim2.new(1, 0, 1, -(TOP_H + 1)), BackgroundTransparency = 1 }, xmf50)
bind(xqf17.InputBegan, function(i) if not xyh56(i) then return end local sp, st = i.Position, window.Position activeDrag = function(m) local d = m.Position - sp window.Position = UDim2.new(st.X.Scale, st.X.Offset + d.X, st.Y.Scale, st.Y.Offset + d.Y) end end)
bind(xko60.InputChanged, function(i) if activeDrag and xmx22(i) then activeDrag(i) end end)
bind(xko60.InputEnded, function(i) if activeDrag and xyh56(i) then activeDrag = nil end end)

local xim43 = xfh23("TextButton", { Name = "StatusPill", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 46), Size = UDim2.fromOffset(300, 28), BackgroundColor3 = T.sidebar, BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, xym42)
xda24(xim43) stroke(xim43, T.stroke, 1)
local xsp96 = xfh23("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = T.mint, BorderSizePixel = 0 }, xim43)
xda24(xsp96)
local xdh41 = xix76(xim43, { Position = UDim2.fromOffset(28, 0), Size = UDim2.new(1, -40, 1, 0), Font = Enum.Font.GothamMedium, TextSize = 11, TextColor3 = T.text })
local function xvd26()
    local n = 0 for _, v in next, xlr25 do if v == true then n += 1 end end
    xdh41.Text = string.format("Fearless Contract | %d on | %s", n, toggleKey.Name)
    xwz10.Text = toggleKey.Name .. " opens/closes"
    xsp96.BackgroundColor3 = menuOpen and T.mint or T.muted
end

local xhh48 = xfh23("Frame", { Name = "Toasts", AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -20, 1, -20), Size = UDim2.fromOffset(280, 300), BackgroundTransparency = 1 }, xym42)
xfh23("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right }, xhh48)
local xfw45 = 0
local function xou14(title, message)
    xfw45 += 1
    local t = xfh23("CanvasGroup", { LayoutOrder = xfw45, Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = T.row, BorderSizePixel = 0, GroupTransparency = 1 }, xhh48)
    xcp97(t, 12) stroke(t, T.stroke, 1)
    local bar = xfh23("Frame", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(0, 3, 1, -24), BackgroundColor3 = T.accent, BorderSizePixel = 0 }, t)
    xda24(bar)
    xix76(t, { Position = UDim2.fromOffset(22, 9), Size = UDim2.new(1, -34, 0, 18), Text = title, Font = Enum.Font.GothamBold, TextSize = 12 })
    xix76(t, { Position = UDim2.fromOffset(22, 28), Size = UDim2.new(1, -34, 0, 18), Text = message or "", TextSize = 11, TextColor3 = T.muted })
    xoo12(t, { GroupTransparency = 0 }, 0.2)
    task.delay(2.8, function()
        if not t.Parent then return end
        local tw = xoo12(t, { GroupTransparency = 1 }, 0.25)
        tw.Completed:Connect(function() if t.Parent then t:Destroy() end end)
    end)
end

local xap11 = {}
local function xwc98(p) xap11[p] = (xap11[p] or 0) + 1 return xap11[p] end
local function xvo14(p, text)
    local h = xfh23("Frame", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1 }, p)
    xix76(h, { Position = UDim2.fromOffset(2, 0), Size = UDim2.new(1, -4, 1, 0), Text = text, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.muted })
end
local function xji14(p, text)
    local b = xfh23("Frame", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = T.sidebar, BorderSizePixel = 0 }, p)
    xcp97(b, 10) stroke(b, T.stroke, 1)
    xfh23("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, b)
    xix76(b, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Text = text, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = T.muted, TextSize = 12 })
end
local function xux15(p, o)
    local accent, key, st = o.accent or T.accent, o.key or o.title, o.default == true
    local row = xfh23("TextButton", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = T.row, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, p)
    xcp97(row, 10) local rs = stroke(row, T.stroke, 1)
    xix76(row, { Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -90, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    xix76(row, { Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -90, 0, 16), Text = o.desc or "", TextSize = 11, TextColor3 = T.muted })
    if o.keyTag and o.keyTag ~= "" then
        local xad19 = xix76(row, { Position = UDim2.new(1, -60, 0.5, -9), Size = UDim2.fromOffset(30, 18), Text = o.keyTag, TextColor3 = T.muted, TextSize = 9, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center })
        xad19.BackgroundTransparency = 0 xad19.BackgroundColor3 = Color3.fromRGB(26, 35, 54) xad19.BorderSizePixel = 0 xcp97(xad19, 6)
    end
    local xmz52 = xfh23("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 24), BackgroundColor3 = T.off, BorderSizePixel = 0 }, row)
    xda24(xmz52)
    local xfn83 = xfh23("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = T.text, BorderSizePixel = 0 }, xmz52)
    xda24(xfn83)
    local function xds55(a) local d = a and 0.18 or 0 xoo12(xmz52, { BackgroundColor3 = st and accent or T.off }, d) xoo12(xfn83, { Position = st and UDim2.new(0, 21, 0.5, 0) or UDim2.new(0, 3, 0.5, 0) }, d) xoo12(rs, { Color = st and accent or T.stroke, Transparency = st and 0.35 or 0 }, d) end
    local xbu93 = {}
    function xbu93.Set(v, silent) st = v == true xlr25[key] = st xds55(true) xvd26() if not silent then xhs16(o.callback, st) end end
    function xbu93.Get() return st end
    xlr25[key] = st xds55(false)
    bind(row.MouseButton1Click, function() xbu93.Set(not st) end)
    bind(row.MouseEnter, function() xoo12(row, { BackgroundColor3 = T.rowHover }, 0.12) end)
    bind(row.MouseLeave, function() xoo12(row, { BackgroundColor3 = T.row }, 0.12) end)
    return xbu93
end
local function xmg25(p, o)
    local accent, minV, maxV, step = o.accent or T.accent, o.min or 0, o.max or 100, o.step or 1
    local value = math.clamp(o.default or minV, minV, maxV)
    local b = xfh23("Frame", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    xcp97(b, 10) stroke(b, T.stroke, 1)
    xix76(b, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -120, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local vl = xix76(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 8), Size = UDim2.fromOffset(90, 18), Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = accent, TextXAlignment = Enum.TextXAlignment.Right })
    local xti35 = xfh23("TextButton", { Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, b)
    local xvo78 = xfh23("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 6), BackgroundColor3 = T.off, BorderSizePixel = 0 }, xti35)
    xda24(xvo78)
    local xfe80 = xfh23("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = accent, BorderSizePixel = 0 }, xvo78)
    xda24(xfe80)
    local xfn83 = xfh23("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = T.text, BorderSizePixel = 0 }, xvo78)
    xda24(xfn83) stroke(xfn83, accent, 2)
    local function xds55() local r = maxV - minV local xqj21 = r > 0 and (value - minV) / r or 0 xfe80.Size = UDim2.fromScale(xqj21, 1) xfn83.Position = UDim2.fromScale(xqj21, 0.5) vl.Text = string.format("%g", value) .. (o.suffix or "") end
    local function xnf37(v, silent)
        v = math.clamp(math.floor(v / step + 0.5) * step, minV, maxV)
        if v == value and not silent then return end
        value = v xlr25[o.key or o.title] = value xds55() if not silent then xhs16(o.callback, value) end
    end
    local function xdl71(x) local w = math.max(xvo78.AbsoluteSize.X, 1) local xqj21 = math.clamp((x - xvo78.AbsolutePosition.X) / w, 0, 1) xnf37(minV + xqj21 * (maxV - minV)) end
    bind(xti35.InputBegan, function(i) if not xyh56(i) then return end xdl71(i.Position.X) activeDrag = function(m) xdl71(m.Position.X) end end)
    xlr25[o.key or o.title] = value xds55()
end
local function xpc88(p, o)
    local accent, options, count = o.accent or T.accent, o.options, #o.options
    local xyb78 = o.default or options[1]
    local b = xfh23("Frame", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 68), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    xcp97(b, 10) stroke(b, T.stroke, 1)
    xix76(b, { Position = UDim2.fromOffset(14, 8), Size = UDim2.new(1, -28, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local xtl50 = xfh23("Frame", { Position = UDim2.fromOffset(14, 32), Size = UDim2.new(1, -28, 0, 28), BackgroundColor3 = T.dark, BorderSizePixel = 0 }, b)
    xcp97(xtl50, 8)
    local xpd65 = xfh23("Frame", { Size = UDim2.new(1 / count, -4, 1, -4), Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = accent, BorderSizePixel = 0, ZIndex = 1 }, xtl50)
    xcp97(xpd65, 6)
    local xgt27 = {}
    local function xds55(a) for idx, opt in ipairs(options) do local xhq55 = opt == xyb78 if xhq55 then xoo12(xpd65, { Position = UDim2.new((idx - 1) / count, 2, 0, 2) }, a and 0.18 or 0) end xoo12(xgt27[opt], { TextColor3 = xhq55 and T.dark or T.muted }, a and 0.18 or 0) end end
    for idx, opt in ipairs(options) do
        local bb = xfh23("TextButton", { Position = UDim2.new((idx - 1) / count, 0, 0, 0), Size = UDim2.new(1 / count, 0, 1, 0), BackgroundTransparency = 1, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 11, Text = opt, TextColor3 = T.muted, ZIndex = 2 }, xtl50)
        xgt27[opt] = bb
        bind(bb.MouseButton1Click, function() if xyb78 == opt then return end xyb78 = opt xlr25[o.key or o.title] = xyb78 xds55(true) xhs16(o.callback, xyb78) end)
    end
    xlr25[o.key or o.title] = xyb78 xds55(false)
end
local function xwy76(p, o)
    local accent = o.accent or T.accent
    local row = xfh23("Frame", { LayoutOrder = xwc98(p), Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = T.row, BorderSizePixel = 0 }, p)
    xcp97(row, 10) stroke(row, T.stroke, 1)
    xix76(row, { Position = UDim2.fromOffset(14, 9), Size = UDim2.new(1, -140, 0, 18), Text = o.title, Font = Enum.Font.GothamBold, TextSize = 12 })
    local desc = xix76(row, { Position = UDim2.fromOffset(14, 28), Size = UDim2.new(1, -140, 0, 16), Text = o.desc or "", TextSize = 11, TextColor3 = T.muted })
    local xji74 = xfh23("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(104, 30), BackgroundColor3 = accent, BorderSizePixel = 0, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 11, TextColor3 = T.dark, Text = o.text or "Run" }, row)
    xcp97(xji74, 8)
    bind(xji74.MouseEnter, function() xoo12(xji74, { BackgroundTransparency = 0.15 }, 0.12) end)
    bind(xji74.MouseLeave, function() xoo12(xji74, { BackgroundTransparency = 0 }, 0.12) end)
    bind(xji74.MouseButton1Click, function() xhs16(o.callback) end)
    return { SetDesc = function(x) desc.Text = x end, SetText = function(x) xji74.Text = x end }
end
local tabs, activeTab, tabOrder = {}, nil, 0
local function xwm61(id)
    local p = xfh23("ScrollingFrame", { Name = id .. "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = T.accent, ScrollBarImageTransparency = 0.3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false }, xlo41)
    xfh23("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 16), PaddingRight = UDim.new(0, 18) }, p)
    xfh23("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, p)
    return p
end
local function xbv14(id)
    activeTab = id
    for tid, tab in next, tabs do
        local xhq55 = tid == id
        tab.page.Visible = xhq55
        xoo12(tab.button, { BackgroundTransparency = xhq55 and 0 or 1 }, 0.15)
        xoo12(tab.label, { TextColor3 = xhq55 and T.text or T.muted }, 0.15)
        xoo12(tab.bar, { BackgroundTransparency = xhq55 and 0 or 1 }, 0.15)
        if xhq55 then xxw79.Text = tab.title xod72.Text = tab.sub end
    end
end
local function xbb67(id, name, title, sub)
    tabOrder += 1
    local button = xfh23("TextButton", { LayoutOrder = tabOrder, Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = T.row, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "" }, xrc22)
    xcp97(button, 10)
    local bar = xfh23("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = T.accent, BackgroundTransparency = 1, BorderSizePixel = 0 }, button)
    xda24(bar)
    local xjw28 = xix76(button, { Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -20, 1, 0), Text = name, Font = Enum.Font.GothamMedium, TextSize = 12, TextColor3 = T.muted })
    local page = xwm61(id)
    tabs[id] = { button = button, label = xjw28, bar = bar, page = page, title = title, sub = sub }
    bind(button.MouseButton1Click, function() xbv14(id) end)
    bind(button.MouseEnter, function() if activeTab ~= id then xoo12(xjw28, { TextColor3 = T.text }, 0.12) end end)
    bind(button.MouseLeave, function() if activeTab ~= id then xoo12(xjw28, { TextColor3 = T.muted }, 0.12) end end)
    return page
end
local function xmf81(s)
    menuOpen = s xvd26()
    if s then window.Visible = true xoo12(xtn28, { Value = 1 }, 0.22, Enum.EasingStyle.Back)
    else local t = xoo12(xtn28, { Value = 0.92 }, 0.14) t.Completed:Connect(function() if not menuOpen then window.Visible = false end end) end
end
bind(xhn35.MouseButton1Click, function() xmf81(false) end)
bind(xim43.MouseButton1Click, function() xmf81(not menuOpen) end)

local xzi66 = xbb67("general", "GENERAL", "GENERAL", "Unlock All, combat & aim")
local xoy79 = xbb67("visuals", "VISUALS", "VISUALS", "ESP, chams, third person")
local xos91 = xbb67("keys", "KEYS", "KEYS", "Keybind & info")

-- GENERAL: real state writes via PersistentState.Combat
xvo14(xzi66, "COMBAT")
xux15(xzi66, { key = "silent", title = "Silent Aim", desc = "Redirect shots to FOV target", default = xjn36("SilentAimEnabled", true), accent = T.violet, callback = function(v) xzz25.SilentAimEnabled = v xao76() xou14("Silent Aim", v and "On" or "Off") end })
xux15(xzi66, { key = "rage", title = "Rage Mode", desc = "Warp behind target while firing", default = xjn36("RageMode", false), accent = T.rose, callback = function(v) xzz25.RageMode = v if v then xzz25.SilentAimEnabled = true end xao76() end })
xux15(xzi66, { key = "aimbot", title = "Aimbot", desc = "Smooth camera lock onto target", default = xjn36("Aimbot", true), accent = T.accent, callback = function(v) xzz25.Aimbot = v xao76() end })
xux15(xzi66, { key = "trigger", title = "Triggerbot", desc = "Fire when crosshair is on living enemy", default = xjn36("TriggerBot", true), accent = T.amber, callback = function(v) xzz25.TriggerBot = v xao76() end })
xux15(xzi66, { key = "rapid", title = "Rapid Fire", desc = "Auto trigger + faster fire rate", default = xjn36("RapidFire", true), accent = T.amber, callback = function(v) xzz25.RapidFire = v xao76() end })
xux15(xzi66, { key = "norecoil", title = "No Recoil / Spread", desc = "Perfect shot accuracy", default = xjn36("NoSpreadRecoil", true), accent = T.accent, callback = function(v) xzz25.NoSpreadRecoil = v xao76() end })
xux15(xzi66, { key = "wall", title = "Wall Check", desc = "Skip enemies behind walls", default = xjn36("WallCheck", true), accent = T.accent, callback = function(v) xzz25.WallCheck = v xao76() end })
xpc88(xzi66, { key = "bone", title = "Aim Bone", options = { "Smart", "Head", "Body" }, default = xjn36("AimBone", "Smart"), callback = function(v) xzz25.AimBone = v xao76() xou14("Aim Bone", v) end })
xmg25(xzi66, { key = "fov", title = "FOV Radius", min = 40, max = 450, step = 5, default = xjn36("FovRadius", 140), suffix = "px", accent = T.accent, callback = function(v) xzz25.FovRadius = v xao76() end })
xmg25(xzi66, { key = "smooth", title = "Aimbot Smoothing", min = 0.02, max = 0.6, step = 0.02, default = xjn36("AimbotSmoothing", 0.25), accent = T.violet, callback = function(v) xzz25.AimbotSmoothing = v xao76() end })

xvo14(xoy79, "ESP")
xux15(xoy79, { key = "esp", title = "Enemy ESP", desc = "Name, HP and distance", default = xjn36("EspEnabled", true), accent = T.mint, callback = function(v) xzz25.EspEnabled = v xao76() end })
xux15(xoy79, { key = "boxes", title = "Corner Boxes", desc = "Sharp corner brackets", default = xjn36("EspBoxes", true), accent = T.accent, callback = function(v) xzz25.EspBoxes = v xao76() end })
xux15(xoy79, { key = "hp", title = "Health Bar", desc = "Slim HP bar", default = xjn36("EspHealth", true), accent = T.accent, callback = function(v) xzz25.EspHealth = v xao76() end })
xux15(xoy79, { key = "names", title = "Names & Distance", desc = "Nameplate + meters", default = xjn36("EspNames", true), accent = T.accent, callback = function(v) xzz25.EspNames = v xao76() end })
xux15(xoy79, { key = "chams", title = "Chams Highlight", desc = "Outline-only behind walls", default = xjn36("EspChams", true), accent = T.violet, callback = function(v) xzz25.EspChams = v xao76() end })
xux15(xoy79, { key = "minimap", title = "Minimap ESP", desc = "Red enemy dots on minimap", default = xjn36("MinimapEsp", true), accent = T.rose, callback = function(v) xzz25.MinimapEsp = v xao76() end })
xux15(xoy79, { key = "skinFx", title = "Skin Kill FX", desc = "Skin kill banner + sound", default = xjn36("SkinKillFx", true), accent = T.rose, callback = function(v) xzz25.SkinKillFx = v xao76() end })
xux15(xoy79, { key = "finisher", title = "Skin Finisher", desc = "Equipped skin finisher", default = xjn36("SkinFinisher", true), accent = T.violet, callback = function(v) xzz25.SkinFinisher = v xao76() end })
xux15(xoy79, { key = "tp", title = "Third Person", desc = "Over-the-shoulder view", default = false, accent = T.accent, keyTag = "V", callback = function(v) if SetThirdPerson then SetThirdPerson(v) end end })

xvo14(xos91, "KEYBIND")
local xaj16 = xwy76(xos91, { title = "Open / Close", desc = "Key: " .. toggleKey.Name, text = "Change", accent = T.accent, callback = function() listening = true xaj16.SetDesc("Press a key (Esc cancels)") xou14("Keybind", "Press new key") end })
xvo14(xos91, "INFO")
xji14(xos91, "Fearless Contract Unlock All. Toggles write to PersistentState.Combat and are saved to " .. xqs39 .. ". Unlock All (skins, buddies, agents, sprays, cards) runs automatically at boot.")

bind(xko60.InputBegan, function(i, processed)
    if listening then
        if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
        listening = false
        if i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= Enum.KeyCode.Unknown then toggleKey = i.KeyCode xou14("Keybind changed", toggleKey.Name) end
        xaj16.SetDesc("Key: " .. toggleKey.Name)
        xvd26()
        return
    end
    if processed then return end
    if i.KeyCode == toggleKey then xmf81(not menuOpen) end
end)

xbv14("general") xvd26() xmf81(true)
_G.YDX_FC_GUI_V2_CLEANUP = function()
    for _, c in ipairs(xqo69) do pcall(function() c:Disconnect() end) end
    table.clear(xqo69) activeDrag = nil
    if xym42 then xym42:Destroy() end
    _G.YDX_FC_GUI_V2_CLEANUP = nil
end
print("[FC GUI v2] loaded (real controls)")
end
xce23()


-- ============================================================
-- 10B. RAPID FIRE, SKIN KILL FX & SKIN FINISHER
-- ============================================================
local xzb62 = {}
if type(xgv17) == "table" then
    local xmm43 = type(xgv17.byId) == "table" and xgv17.byId or xgv17.all
    if type(xmm43) == "table" then
        for entryId, xvr24 in pairs(xmm43) do
            if type(xvr24) == "table" then
                xzb62[xvr24.id or entryId] = xvr24
            end
        end
    end
end

local function xrc98(weaponId)
    local skinId = type(weaponId) == "string" and xnf87.EquippedSkins[weaponId] or nil
    if type(skinId) ~= "string" or skinId == "" then return nil end
    local xdn98 = xii43[skinId]
    if xdn98 and not xzb62[skinId] then
        skinId = xdn98.skinId
    end
    return skinId
end

-- KillCelebration payload -> swap in the locally equipped skin banner/sound.
xed34.KillCelebration = function(payload, userId)
    if not xhu22.SkinKillFx or type(payload) ~= "table" or userId ~= LocalPlayer.UserId then
        return payload
    end
    local skinId = xrc98(payload.weaponId)
    local xyx51 = skinId and xzb62[skinId]
    if not xyx51 then return payload end
    local xtb83 = table.clone(payload)
    xtb83.skinId = skinId
    if type(xyx51.killBannerAssetId) == "string" then
        xtb83.bannerAssetId = xyx51.killBannerAssetId
    end
    if type(xyx51.killSounds) == "table" and #xyx51.killSounds > 0 then
        xtb83.soundAssetId = xyx51.killSounds[math.random(#xyx51.killSounds)]
    end
    return xtb83
end

-- KillFeed payload -> swap skinId so FinisherFx plays our skin finisher.
xed34.KillFeed = function(payload)
    if not xhu22.SkinFinisher or type(payload) ~= "table" then return payload end
    if payload.killerUserId ~= LocalPlayer.UserId or payload.finisher ~= true then return payload end
    local skinId = xrc98(payload.weaponId)
    if not skinId then return payload end
    local xtb83 = table.clone(payload)
    xtb83.skinId = skinId
    return xtb83
end

xch87("KillFeed")
xch87("KillCelebration")

-- Aimbot (camera lock) + triggerbot (crosshair raycast).
local xjl46 = {
    rp = RaycastParams.new(),
    bind = "YDX_FC_Aimbot"
}
xjl46.rp.FilterType = Enum.RaycastFilterType.Exclude
xjl46.rp.RespectCanCollide = false

local function xcy57()
    if not xhu22.TriggerBot then return false end
    local xzs23 = workspace.CurrentCamera
    local xeh55 = LocalPlayer.Character
    if not xzs23 or not xeh55 then return false end
    local xyw28 = xeh55:FindFirstChildOfClass("Humanoid")
    if not xyw28 or xyw28.Health <= 0 then return false end
    xjl46.rp.FilterDescendantsInstances = { xzs23, xeh55 }
    local xti35 = workspace:Raycast(xzs23.CFrame.Position, xzs23.CFrame.LookVector * (xhu22.TriggerRange or 250), xjl46.rp)
    if not xti35 then return false end
    local xsc63 = xti35.Instance
    for _, xvr24 in ipairs(GetEnemyModels()) do
        local model = xvr24.model
        local xfo94 = model:FindFirstChildOfClass("Humanoid")
        if not xfo94 or xfo94.Health <= 0 then continue end
        if type(xfo94.GetState) == "function" and xfo94:GetState() == Enum.HumanoidStateType.Dead then continue end
        if xsc63:IsDescendantOf(model) then return true end
    end
    return false
end

local function xhl60()
    if not xhu22.Aimbot then return end
    if LocalPlayer:GetAttribute("TacticalMenuOpen") == true then return end
    local xzs23 = workspace.CurrentCamera
    local xeh55 = LocalPlayer.Character
    if not xzs23 or not xeh55 then return end
    local xfo94 = xeh55:FindFirstChildOfClass("Humanoid")
    if not xfo94 or xfo94.Health <= 0 then return end
    local xwo73 = GetBestSilentAimTarget(xzs23.CFrame.Position)
    if not xwo73 then return end
    local xah29 = CFrame.lookAt(xzs23.CFrame.Position, xwo73)
    local xjn50 = math.clamp(tonumber(xhu22.AimbotSmoothing) or 0.25, 0.02, 1)
    xzs23.CFrame = xzs23.CFrame:Lerp(xah29, xjn50)
end
xzx99:BindToRenderStep(xjl46.bind, Enum.RenderPriority.Camera.Value + 60, xhl60)

-- Rapid fire: force auto trigger for every fire mode and shorten the local shot gate.
local xug26 = { last = 0, minInterval = 0.045 }
if type(xnh74) == "table" then
    xus57(xnh74)
    _G.YDX_FC_PERF_ORIG = _G.YDX_FC_PERF_ORIG or {}
    local xys60 = _G.YDX_FC_PERF_ORIG
    xys60.wantsShot = xys60.wantsShot or xnh74.wantsShot
    xys60.canFire = xys60.canFire or xnh74.canFire
    xys60.predictShot = xys60.predictShot or xnh74.predictShot

    xnh74.wantsShot = function(mode, holding, pressed)
        if xcy57() then
            return true
        end
        if xhu22.RapidFire then
            return (holding or pressed) and true or false
        end
        return xys60.wantsShot(mode, holding, pressed)
    end

    xnh74.canFire = function(state, atTime, phase, ammo)
        if xhu22.RapidFire and state then
            local slot = state.equippedSlot and state.slots and state.slots[state.equippedSlot]
            if slot and (tonumber(slot.magazine) or 0) >= (ammo or 1)
                and (tonumber(state.reloadingUntil) or 0) <= atTime
                and (os.clock() - xug26.last) >= xug26.minInterval then
                return true
            end
        end
        return xys60.canFire(state, atTime, phase, ammo)
    end

    xnh74.predictShot = function(...)
        local res = xys60.predictShot(...)
        xug26.last = os.clock()
        return res
    end
end

-- Sleek, minimal Corner-Box + Slim HP + Name/Distance ESP (zero visual pollution!)
local xqq65 = { Pool = {} }
do
local xxg45 = xqq65.Pool
local xns21 = true
local xtd57 = nil

local function xbk76()
    if xtd57 and xtd57.Parent then return xtd57 end
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local xdq74 = pg:FindFirstChild("YDX_FC_ESP_Gui")
    if xdq74 then pcall(function() xdq74:Destroy() end) end
    local sg = Instance.new("ScreenGui")
    sg.Name = "YDX_FC_ESP_Gui"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.DisplayOrder = 9998
    sg.Parent = pg
    xtd57 = sg
    return sg
end

local function xtk65(xdn98, zIndex, xzr11)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    f.BackgroundColor3 = xzr11
    f.ZIndex = zIndex
    f.Visible = false
    f.Parent = xdn98
    return f
end

local function xqy45(holder)
    local xzs23 = workspace.CurrentCamera
    if not xzs23 or not holder then return end
    local vp = xzs23.ViewportSize
    holder.Size = UDim2.fromOffset(vp.X, vp.Y)
    holder.Position = UDim2.fromOffset(0, 0)
end

local function xqa70(model)
    local xvr24 = xxg45[model]
    if xvr24 then return xvr24 end
    xvr24 = { outlines = {}, corners = {} }
    local sg = xbk76()
    if sg then
        local holder = Instance.new("Frame")
        holder.BackgroundTransparency = 1
        holder.Size = UDim2.fromScale(1, 1)
        holder.Parent = sg
        xqy45(holder)
        xvr24.holder = holder
        for i = 1, 8 do
            xvr24.outlines[i] = xtk65(holder, 1, Color3.fromRGB(8, 10, 14))
            xvr24.corners[i] = xtk65(holder, 2, Color3.fromRGB(255, 76, 94))
        end
        xvr24.hpBg = xtk65(holder, 1, Color3.fromRGB(10, 12, 16))
        xvr24.hpFill = xtk65(holder, 2, Color3.fromRGB(92, 242, 168))
        local xvu33 = Instance.new("TextLabel")
        xvu33.BackgroundTransparency = 1
        xvu33.Font = Enum.Font.GothamBold
        xvu33.TextSize = 12
        xvu33.TextColor3 = Color3.fromRGB(245, 248, 255)
        xvu33.TextStrokeTransparency = 0.25
        xvu33.TextStrokeColor3 = Color3.fromRGB(8, 10, 14)
        xvu33.Size = UDim2.fromOffset(180, 16)
        xvu33.AnchorPoint = Vector2.new(0.5, 0)
        xvu33.ZIndex = 3
        xvu33.Visible = false
        xvu33.Parent = holder
        xvr24.label = xvu33
    end
    xxg45[model] = xvr24
    return xvr24
end

local function xae72(xvr24)
    for i = 1, 8 do
        if xvr24.outlines[i] then xvr24.outlines[i].Visible = false end
        if xvr24.corners[i] then xvr24.corners[i].Visible = false end
    end
    if xvr24.hpBg then xvr24.hpBg.Visible = false end
    if xvr24.hpFill then xvr24.hpFill.Visible = false end
    if xvr24.label then xvr24.label.Visible = false end
    if xvr24.highlight then xvr24.highlight.Enabled = false end
end

local function xlg12(model)
    local xvr24 = xxg45[model]
    if not xvr24 then return end
    if xvr24.holder then pcall(function() xvr24.holder:Destroy() end) end
    if xvr24.highlight then pcall(function() xvr24.highlight:Destroy() end) end
    xxg45[model] = nil
end

local function xzm24(f, x1, y1, x2, y2, thickness, xzr11)
    if not f then return end
    local xod81 = math.min(x1, x2)
    local xxn18 = math.min(y1, y2)
    local w = math.max(thickness, math.abs(x2 - x1))
    local h = math.max(thickness, math.abs(y2 - y1))
    f.Position = UDim2.fromOffset(xod81 - thickness * 0.5, xxn18 - thickness * 0.5)
    f.Size = UDim2.fromOffset(w, h)
    if xzr11 then f.BackgroundColor3 = xzr11 end
    f.Visible = true
end

local function xng84(xvr24, idx, x1, y1, x2, y2, xzr11)
    xzm24(xvr24.outlines[idx], x1, y1, x2, y2, 3, nil)
    xzm24(xvr24.corners[idx], x1, y1, x2, y2, 1.5, xzr11)
end

local function xkc95(model, xvr24, xrf72)
    if xhu22.EspEnabled and xhu22.EspChams then
        local hl = xvr24.highlight
        if not hl or not hl.Parent then
            local xdq74 = model:FindFirstChild("YDX_FC_Chams")
            if xdq74 and xdq74:IsA("Highlight") then
                hl = xdq74
            else
                hl = Instance.new("Highlight")
                hl.Name = "YDX_FC_Chams"
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Adornee = model
                hl.Parent = model
            end
            xvr24.highlight = hl
        end
        hl.FillColor = xrf72 and Color3.fromRGB(92, 242, 168) or Color3.fromRGB(255, 76, 94)
        hl.OutlineColor = xrf72 and Color3.fromRGB(220, 255, 242) or Color3.fromRGB(255, 168, 178)
        hl.FillTransparency = xrf72 and 0.78 or 0.72
        hl.OutlineTransparency = 0.15
        hl.Enabled = true
    elseif xvr24.highlight then
        xvr24.highlight.Enabled = false
    end
end

local xzc62 = Vector2.new(0, 0)
local function xpv57(xzs23, xva76)
    if not xzs23 then return end
    local vp = xzs23.ViewportSize
    if vp.X ~= xzc62.X or vp.Y ~= xzc62.Y then
        xzc62 = vp
        for model, xvr24 in pairs(xxg45) do
            xqy45(xvr24.holder)
        end
    end
    if not xhu22.EspEnabled then
        for model, xvr24 in pairs(xxg45) do
            if not model.Parent then
                xlg12(model)
            else
                xae72(xvr24)
            end
        end
        return
    end

    local xqa64 = {}
    local xka77 = xzs23.CFrame.Position
    local xws16 = { xzs23 }
    if xva76 then table.insert(xws16, xva76) end

    for _, xyx51 in ipairs(GetEnemyModels()) do
        local model = xyx51.model
        local xfo94 = model:FindFirstChildOfClass("Humanoid")
        local xek42 = model:FindFirstChild("HumanoidRootPart")
        if xfo94 and xfo94.Health > 0 and xek42 and model.Parent then
            xqa64[model] = true
            local xvr24 = xqa70(model)

            local xnc32 = model:FindFirstChild("Head")
            local xbo79 = (xnc32 and xnc32.CFrame.Position) or xek42.CFrame.Position
            local xrf72 = IsTargetVisible(xka77, xbo79, model, xws16)
            local xwe82 = xrf72 and Color3.fromRGB(92, 242, 168) or Color3.fromRGB(255, 76, 94)

            xkc95(model, xvr24, xrf72)

            if xns21 then
                -- Anchor the box to the head only. During buy/dead phases the game
                -- moves HumanoidRootPart to a fake position, so using it skews the box.
                local xjo39 = (xnc32 and xnc32.CFrame.Position) or xek42.CFrame.Position
                local xnr95 = (xjo39 - xka77).Magnitude
                local xoe47 = math.clamp(9000 / math.max(xnr95, 1), 22, 220)
                local xhe11 = xoe47 * 0.56
                local xsc79 = xzs23:WorldToViewportPoint(xjo39 + Vector3.new(0, xoe47 * 0.1, 0))
                local xhv36 = xzs23:WorldToViewportPoint(xjo39 - Vector3.new(0, xoe47 * 0.9, 0))

                if xsc79.Z > 0.2 and xhv36.Z > 0.2 then
                    xoe47 = math.max(18, math.abs(xhv36.Y - xsc79.Y))
                    xhe11 = xoe47 * 0.56
                    local cx = (xsc79.X + xhv36.X) * 0.5
                    local xad94 = cx - xhe11 * 0.5
                    local xrx40 = cx + xhe11 * 0.5
                    local xea35 = math.min(xsc79.Y, xhv36.Y)
                    local xlq76 = xea35 + xoe47

                    if xhu22.EspBoxes then
                        local xza12 = math.clamp(xhe11 * 0.28, 5, 16)
                        local xdb56 = math.clamp(xoe47 * 0.22, 5, 18)
                        -- Top-Left
                        xng84(xvr24, 1, xad94, xea35, xad94 + xza12, xea35, xwe82)
                        xng84(xvr24, 2, xad94, xea35, xad94, xea35 + xdb56, xwe82)
                        -- Top-Right
                        xng84(xvr24, 3, xrx40, xea35, xrx40 - xza12, xea35, xwe82)
                        xng84(xvr24, 4, xrx40, xea35, xrx40, xea35 + xdb56, xwe82)
                        -- Bottom-Left
                        xng84(xvr24, 5, xad94, xlq76, xad94 + xza12, xlq76, xwe82)
                        xng84(xvr24, 6, xad94, xlq76, xad94, xlq76 - xdb56, xwe82)
                        -- Bottom-Right
                        xng84(xvr24, 7, xrx40, xlq76, xrx40 - xza12, xlq76, xwe82)
                        xng84(xvr24, 8, xrx40, xlq76, xrx40, xlq76 - xdb56, xwe82)
                    else
                        for i = 1, 8 do
                            if xvr24.outlines[i] then xvr24.outlines[i].Visible = false end
                            if xvr24.corners[i] then xvr24.corners[i].Visible = false end
                        end
                    end

                    if xhu22.EspHealth and xvr24.hpBg and xvr24.hpFill then
                        local xpc70 = math.clamp(xfo94.Health / math.max(1, xfo94.MaxHealth), 0, 1)
                        local xon47 = xad94 - 5
                        xzm24(xvr24.hpBg, xon47, xea35 - 1, xon47, xlq76 + 1, 3, nil)
                        local xxf74 = xlq76 - (xoe47 * xpc70)
                        xzm24(xvr24.hpFill, xon47, xxf74, xon47, xlq76, 1.5, Color3.fromHSV(xpc70 * 0.34, 0.78, 0.96))
                    else
                        if xvr24.hpBg then xvr24.hpBg.Visible = false end
                        if xvr24.hpFill then xvr24.hpFill.Visible = false end
                    end

                    if xhu22.EspNames and xvr24.label then
                        local xwn90 = math.floor((xek42.Position - xka77).Magnitude * 0.28 + 0.5)
                        xvr24.label.Text = string.format("%s | %dm", xyx51.name, xwn90)
                        xvr24.label.Position = UDim2.fromOffset(cx, xea35 - 18)
                        xvr24.label.TextColor3 = xrf72 and Color3.fromRGB(245, 248, 255) or Color3.fromRGB(205, 212, 224)
                        xvr24.label.Visible = true
                    elseif xvr24.label then
                        xvr24.label.Visible = false
                    end
                else
                    for i = 1, 8 do
                        if xvr24.outlines[i] then xvr24.outlines[i].Visible = false end
                        if xvr24.corners[i] then xvr24.corners[i].Visible = false end
                    end
                    if xvr24.hpBg then xvr24.hpBg.Visible = false end
                    if xvr24.hpFill then xvr24.hpFill.Visible = false end
                    if xvr24.label then xvr24.label.Visible = false end
                end
            end
        end
    end

    for model, xvr24 in pairs(xxg45) do
        if not model.Parent then
            xlg12(model)
        elseif not xqa64[model] then
            xae72(xvr24)
        end
    end
end
xqq65.Destroy = xlg12
xqq65.Step = xpv57
end

local xbi68 = {}
do
local xef85 = os.clock()
local xdh48 = 0
local xzi96 = 0
local xbu46 = nil
local xyh34 = RaycastParams.new()
xyh34.FilterType = Enum.RaycastFilterType.Exclude
xyh34.RespectCanCollide = true

local function xep23()
    local xmk60 = os.clock()
    local dt = math.clamp(xmk60 - xef85, 0.001, 0.05)
    xef85 = xmk60

    if not xhu22.BhopEnabled then
        xzi96 = 0
        return
    end
    local xzs23 = workspace.CurrentCamera
    local xva76 = LocalPlayer.Character
    if not xzs23 or not xva76 then return end
    if xko60:GetFocusedTextBox() or LocalPlayer:GetAttribute("TacticalMenuOpen") == true then return end

    local xfo94 = xva76:FindFirstChildOfClass("Humanoid")
    local xek42 = xva76:FindFirstChild("HumanoidRootPart")
    if not xfo94 or not xek42 or xfo94.Health <= 0 then return end

    local xjk48 = xek42.AssemblyLinearVelocity
    local xbz59 = xfo94.FloorMaterial == Enum.Material.Air
    if xbz59 and xjk48.Y > 12 and xjk48.Y < 58 then
        if not xbu46 or xjk48.Y > xbu46 then
            xbu46 = math.clamp(xjk48.Y, 18, 46)
        end
    end

    if not xko60:IsKeyDown(Enum.KeyCode.Space) then
        xzi96 = 0
        return
    end

    local xol31 = xfo94.WalkSpeed
    if xol31 < 2 then return end

    local xar19 = not xbz59
    if not xar19 and xjk48.Y <= 2.5 and (xmk60 - xdh48) > 0.14 then
        xyh34.FilterDescendantsInstances = { xva76, xzs23 }
        local xgq15 = workspace:Raycast(xek42.Position, Vector3.new(0, -(xfo94.HipHeight + 2.35), 0), xyh34)
        if xgq15 and xgq15.Normal.Y > 0.5 then
            xar19 = true
        end
    end

    -- Fallback only if game jump fatigue swallowed Jump/ChangeState on takeoff frame (keeps exact normal jump height)
    if xzi96 > 0 and (xmk60 - xzi96) >= 0.015 then
        if xjk48.Y < 4 and (xmk60 - xzi96) <= 0.08 then
            local xom90 = xbu46
            if not xom90 then
                if xfo94.UseJumpPower and xfo94.JumpPower > 8 then
                    xom90 = xfo94.JumpPower
                elseif (not xfo94.UseJumpPower) and xfo94.JumpHeight > 0.5 then
                    xom90 = math.sqrt(2 * workspace.Gravity * xfo94.JumpHeight)
                else
                    xom90 = math.sqrt(2 * workspace.Gravity * 4.5)
                end
            end
            xjk48 = Vector3.new(xjk48.X, xom90, xjk48.Z)
            xek42.AssemblyLinearVelocity = xjk48
        end
        xzi96 = 0
    end

    -- Trigger repeated normal-height jump on landing
    if xar19 and (xmk60 - xdh48) > 0.14 then
        pcall(function()
            if not xfo94:GetStateEnabled(Enum.HumanoidStateType.Jumping) then
                xfo94:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
            end
        end)
        xfo94.Jump = false
        xfo94.Jump = true
        if xfo94:GetState() ~= Enum.HumanoidStateType.Jumping then
            pcall(function() xfo94:ChangeState(Enum.HumanoidStateType.Jumping) end)
        end
        xdh48 = xmk60
        xzi96 = xmk60
    elseif not xar19 then
        xfo94.Jump = false
    end

    -- Smooth camera-aligned WASD & strafe control while jumping / landing at strictly normal WalkSpeed
    local xnq45 = Vector3.new(xjk48.X, 0, xjk48.Z)
    local xyx41 = xnq45.Magnitude
    if xyx41 > xol31 * 1.45 or xva76:GetAttribute("OnRope") ~= nil then
        return
    end

    local xbg69 = (not xar19) or (xmk60 - xdh48) < 0.07
    if not xbg69 then return end

    local xpg18 = Vector3.new(xzs23.CFrame.LookVector.X, 0, xzs23.CFrame.LookVector.Z)
    local xsx44 = Vector3.new(xzs23.CFrame.RightVector.X, 0, xzs23.CFrame.RightVector.Z)
    if xpg18.Magnitude < 1e-4 or xsx44.Magnitude < 1e-4 then return end
    xpg18 = xpg18.Unit
    xsx44 = xsx44.Unit

    local xjx48 = (xko60:IsKeyDown(Enum.KeyCode.W) and 1 or 0) - (xko60:IsKeyDown(Enum.KeyCode.S) and 1 or 0)
    local xya48 = (xko60:IsKeyDown(Enum.KeyCode.D) and 1 or 0) - (xko60:IsKeyDown(Enum.KeyCode.A) and 1 or 0)
    local xgv40 = (xpg18 * xjx48) + (xsx44 * xya48)
    local xhb60 = xgv40.Magnitude > 0.05

    local xmg62 = nil
    if xhb60 then
        xmg62 = xgv40.Unit * xol31
    elseif xyx41 > 1.0 then
        -- Camera mouse-turning strafe when only holding Space midair
        xmg62 = xpg18 * math.min(xyx41, xol31)
    else
        return
    end

    local xwd54 = xhb60 and 14 or 7.5
    local xxh30 = 1 - math.exp(-dt * xwd54)
    local xhv87 = xnq45:Lerp(xmg62, xxh30)
    if xhv87.Magnitude > xol31 then
        xhv87 = xhv87.Unit * xol31
    end
    xek42.AssemblyLinearVelocity = Vector3.new(xhv87.X, xek42.AssemblyLinearVelocity.Y, xhv87.Z)
end
xbi68.Step = xep23
end

local function xdz69()
    local xzs23 = workspace.CurrentCamera
    local xva76 = LocalPlayer.Character
    local xly69 = xhu22.SilentAimEnabled and xhu22.ShowFov and xzs23 ~= nil
    if xly69 then
        local xmz16 = xva76 and xva76:FindFirstChild("Head")
        local xvj56 = (xis32 and xmz16 and xmz16.Position) or xzs23.CFrame.Position
        local xym11 = GetBestSilentAimTarget(xvj56)
        local xwn43 = xym11 ~= nil
        local xzr11 = xwn43 and Color3.fromRGB(110, 245, 165)
            or (xhu22.RageMode and Color3.fromRGB(255, 110, 215) or Color3.fromRGB(255, 85, 110))
        if xmd24 then
            local vp = xzs23.ViewportSize
            xmd24.Position = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
            xmd24.Radius = xhu22.FovRadius
            xmd24.Color = xzr11
            xmd24.Visible = true
        elseif xfl43 then
            local vp = xzs23.ViewportSize
            local d = xhu22.FovRadius * 2
            xfl43.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
            xfl43.Size = UDim2.fromOffset(d, d)
            if xrz91 then xrz91.Color = xzr11 end
            xfl43.Visible = true
        end
    else
        if xmd24 then xmd24.Visible = false end
        if xfl43 then xfl43.Visible = false end
    end
    xqq65.Step(xzs23, LocalPlayer.Character)
    StepFirstPersonBuddy(xzs23, LocalPlayer.Character)
end

table.insert(xhx25, xzx99.RenderStepped:Connect(xdz69))
table.insert(xhx25, xzx99.Heartbeat:Connect(function(dt)
    xhi13.Step(dt)
    xbi68.Step()
end))

SetThirdPerson = function(on)
    xis32 = on == true
    pcall(function() xzx99:UnbindFromRenderStep(xgk15) end)
    if xis32 then
        xzx99:BindToRenderStep(xgk15, Enum.RenderPriority.Camera.Value + 50, xlb96.Apply)
    else
        xlb96.Restore()
    end
    xlb96.Toast(xis32)
    if xax48 then xax48() end
end

table.insert(xhx25, xko60.InputBegan:Connect(function(input, gameProcessed)
    if xko60:GetFocusedTextBox() then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and not gameProcessed and not xbf89 then
        if xhu22.SilentAimEnabled and xhu22.RageMode then
            local xzs23 = workspace.CurrentCamera
            local xeh55 = LocalPlayer.Character
            local xnc32 = xeh55 and xeh55:FindFirstChild("Head")
            local origin = (xnc32 and xnc32.Position) or (xzs23 and xzs23.CFrame.Position)
            if origin then
                local _, aimModel = GetBestSilentAimTarget(origin)
                if aimModel then
                    xhi13.BeginOrKeep(aimModel)
                end
            end
        end
    elseif input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.RightShift then
            xbf89 = not xbf89
            if xtt65 then
                local c = xtt65:FindFirstChild("ConfigCard")
                if c then c.Visible = xbf89 end
            end
        elseif not gameProcessed then
            if input.KeyCode == Enum.KeyCode.V then
                SetThirdPerson(not xis32)
            elseif input.KeyCode == Enum.KeyCode.K then
                xhu22.SilentAimEnabled = not xhu22.SilentAimEnabled
                xao76()
                if xax48 then xax48() end
            elseif input.KeyCode == Enum.KeyCode.P then
                xhu22.RageMode = not xhu22.RageMode
                if xhu22.RageMode then
                    xhu22.SilentAimEnabled = true
                end
                xao76()
                if xax48 then xax48() end
            elseif input.KeyCode == Enum.KeyCode.L then
                xhu22.EspEnabled = not xhu22.EspEnabled
                xao76()
                if xax48 then xax48() end
            elseif input.KeyCode == Enum.KeyCode.N then
                xhu22.NoSpreadRecoil = not xhu22.NoSpreadRecoil
                xao76()
                if xax48 then xax48() end
            elseif input.KeyCode == Enum.KeyCode.J then
                xhu22.BhopEnabled = not xhu22.BhopEnabled
                xao76()
                if xax48 then xax48() end
            end
        end
    end
end))

-- Periodically refresh React cosmetic UI stores cleanly (NO PlayerStateChanged or combat hooks!)
local xzk65 = task.spawn(function()
    task.wait(0.3)
    for remName in pairs(xed34) do
        xch87(remName)
    end
    xhn99()
    while true do
        task.wait(3.5)
        for remName in pairs(xed34) do
            xch87(remName)
        end
        xiw23()
    end
end)

_G.YDX_FC_UNLOCK_CLEANUP = function()
    xhi13.End(false)
    pcall(task.cancel, xzk65)
    DestroyActiveFirstPersonBuddy()
    SetThirdPerson(false)
    pcall(function() xzx99:UnbindFromRenderStep(xgk15) end)
    xlb96.Restore()
    if xmd24 then
        pcall(function() xmd24:Remove() end)
        xmd24 = nil
    end
    for model in pairs(xqq65.Pool) do
        xqq65.Destroy(model)
    end
    if xtt65 then
        pcall(function() xtt65:Destroy() end)
        xtt65 = nil
    end
    if _G.YDX_FC_REMOTE_HANDLERS then
        table.clear(_G.YDX_FC_REMOTE_HANDLERS)
    end
    if _G.YDX_FC_REMOTE_HANDLERS_BY_NAME then
        table.clear(_G.YDX_FC_REMOTE_HANDLERS_BY_NAME)
    end
    if type(xnh74) == "table" and _G.YDX_FC_PERF_ORIG then
        local xys60 = _G.YDX_FC_PERF_ORIG
        if xys60.wantsShot then xnh74.wantsShot = xys60.wantsShot end
        if xys60.canFire then xnh74.canFire = xys60.canFire end
        if xys60.predictShot then xnh74.predictShot = xys60.predictShot end
    end
    if xed34 then
        xed34.KillCelebration = nil
        xed34.KillFeed = nil
    end
    pcall(function() xzx99:UnbindFromRenderStep("YDX_FC_Aimbot") end)
    for _, c in ipairs(xhx25) do
        pcall(function() c:Disconnect() end)
    end
    table.clear(xhx25)
end

-- Initial broadcast
PreloadAllEquippedSkins()
xhn99()
print("[FEARLESS CONTRACT] Unlock All + Silent Aim [K] + Rage [P] + Menu [RightShift] Loaded!")
