local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players.PlayerAdded:Wait()
    LocalPlayer = Players.LocalPlayer
end

local SAVE_FILE = "fc_stealth_state.json"

local xState = {
    EquippedSkins = {},
    EquippedBuddies = {},
    EquippedCardId = nil,
    EquippedTitleId = "champion_2021",
    SelectedAgent = nil,
    AccountLevel = 500,
    MasteryLevel = 30,
    MasteryActLevel = 10,
    MasteryFlourish = 3,
    FlourishTier = 3,
    MasteryBorder = 4,
}

local xMods = {}
local function xGetMod(name)
    if xMods[name] ~= nil then return xMods[name] end
    local inst = ReplicatedStorage:FindFirstChild(name, true)
    if not inst then inst = game:FindFirstChild(name, true) end
    if inst and inst:IsA("ModuleScript") then
        local ok, mod = pcall(require, inst)
        if ok then xMods[name] = mod; return mod end
    end
    xMods[name] = false
    return false
end

local function xLoad()
    pcall(function()
        if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVE_FILE) then
            local raw = readfile(SAVE_FILE)
            if type(raw) == "string" and #raw > 2 then
                local ok, dec = pcall(HttpService.JSONDecode, HttpService, raw)
                if ok and type(dec) == "table" then
                    for k, v in pairs(dec) do xState[k] = v end
                end
            end
        end
    end)
end

local function xSave()
    pcall(function()
        if type(writefile) == "function" then
            writefile(SAVE_FILE, HttpService:JSONEncode(xState))
        end
    end)
end

local function xUnfreeze(tbl)
    if type(tbl) ~= "table" then return end
    pcall(function()
        local mt = getmetatable(tbl)
        if mt then
            setmetatable(tbl, { __index = mt.__index, __newindex = nil })
        end
    end)
end

local function xPatchCatalog(modName)
    local mod = xGetMod(modName)
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    local kl = string.lower
    for k, v in pairs(mod) do
        if type(k) == "string" and type(v) == "function" then
            local lk = kl(k)
            if string.find(lk, "lock") and not string.find(lk, "unlock") then
                pcall(function() mod[k] = function() return false end end)
            elseif string.find(lk, "unlock") or string.find(lk, "canaccess") or string.find(lk, "canequip") or string.find(lk, "canuse") or string.find(lk, "canselect") or string.find(lk, "owned") then
                pcall(function() mod[k] = function() return true end end)
            end
        end
    end
end

local function xPatchAgents()
    local mod = xGetMod("ShopCatalog")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.AGENTS) == "table" then
            xUnfreeze(mod.AGENTS)
            if type(mod.AGENTS.STARTER_IDS) == "table" then
                xUnfreeze(mod.AGENTS.STARTER_IDS)
                local ids = mod.AGENTS.STARTER_IDS
                local agentMod = xGetMod("Agents")
                if agentMod and type(agentMod) == "table" then
                    for k, v in pairs(agentMod) do
                        if type(k) == "string" and not table.find(ids, k) then
                            table.insert(ids, k)
                        end
                    end
                end
            end
        end
        mod.isExclusiveSkin = function() return false end
        mod.canAccessExclusiveSkin = function() return true end
        mod.isSkinLockedByDefault = function() return false end
        mod.isDailySkin = function() return false end
        mod.isDefaultCard = function() return true end
        mod.isStarterAgent = function() return true end
        mod.agentUnlockCost = function() return 0 end
        mod.agentRentalCost = function() return 0 end
    end)
end

local function xPatchBuddies()
    local mod = xGetMod("GunBuddies")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    mod.MAX_EQUIPS_PER_BUDDY = 99
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, b in ipairs(mod.LIST) do
                if type(b) == "table" then
                    xUnfreeze(b)
                    b.unlockKind = "free"
                end
            end
        end
    end)
    local rules = xGetMod("BuddyRules")
    if rules and type(rules) == "table" then
        xUnfreeze(rules)
        rules.MAX_EQUIPS_PER_BUDDY = 99
        pcall(function()
            rules.isUnlocked = function() return true end
            rules.canEquip = function() return true, nil end
        end)
    end
end

local function xPatchSprays()
    local mod = xGetMod("Sprays")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, s in ipairs(mod.LIST) do
                if type(s) == "table" then
                    xUnfreeze(s)
                    s.free = true
                    s.allowMidRound = true
                end
            end
        end
    end)
    local rules = xGetMod("SprayRules")
    if rules and type(rules) == "table" then
        xUnfreeze(rules)
        pcall(function()
            rules.isAllowedInPhase = function() return true end
            rules.canCast = function() return true, nil end
        end)
    end
end

local function xPatchTitles()
    local mod = xGetMod("Titles")
    if not mod or type(mod) ~= "table" then return end
    xUnfreeze(mod)
    pcall(function()
        if type(mod.LIST) == "table" then
            xUnfreeze(mod.LIST)
            for _, t in ipairs(mod.LIST) do
                if type(t) == "table" then
                    xUnfreeze(t)
                    t.locked = false
                    t.owned = true
                end
            end
        end
    end)
end

local function xCloneProfile(val, seen)
    if type(val) ~= "table" then return val end
    seen = seen or {}
    if seen[val] then return seen[val] end
    local out = {}
    seen[val] = out
    for k, v in pairs(val) do
        out[k] = xCloneProfile(v, seen)
    end
    local myId = LocalPlayer and LocalPlayer.UserId
    local myName = LocalPlayer and LocalPlayer.Name
    local isSelf = (myId ~= nil and (val.userId == myId or val.playerId == myId or val.id == myId))
        or (myName ~= nil and (val.name == myName or val.username == myName))
    if isSelf then
        out.level = xState.AccountLevel
        out.accountLevel = xState.AccountLevel
        out.masteryLevel = xState.MasteryLevel
        out.masteryActLevel = xState.MasteryActLevel
        out.masteryFlourish = xState.MasteryFlourish
        out.flourishTier = xState.FlourishTier
        out.masteryBorder = xState.MasteryBorder
        if xState.EquippedCardId then
            out.cardId = xState.EquippedCardId
            out.playerCardId = xState.EquippedCardId
            out.bannerId = xState.EquippedCardId
        end
        if xState.EquippedTitleId then out.titleId = xState.EquippedTitleId end
    end
    return out
end

local function xSyncAttributes()
    if not LocalPlayer then return end
    pcall(function()
        if xState.EquippedCardId and LocalPlayer:GetAttribute("PlayerCardId") ~= xState.EquippedCardId then
            LocalPlayer:SetAttribute("PlayerCardId", xState.EquippedCardId)
        end
        if xState.EquippedTitleId and LocalPlayer:GetAttribute("TitleId") ~= xState.EquippedTitleId then
            LocalPlayer:SetAttribute("TitleId", xState.EquippedTitleId)
        end
        if xState.SelectedAgent and LocalPlayer:GetAttribute("Agent") ~= xState.SelectedAgent then
            LocalPlayer:SetAttribute("Agent", xState.SelectedAgent)
        end
        if LocalPlayer:GetAttribute("AccountLevel") ~= xState.AccountLevel then
            LocalPlayer:SetAttribute("AccountLevel", xState.AccountLevel)
        end
        local char = LocalPlayer.Character
        if char then
            if xState.EquippedSkins then
                char:SetAttribute("EquippedSkinId", tostring(next(xState.EquippedSkins) or ""))
            end
            if xState.EquippedBuddies then
                char:SetAttribute("EquippedBuddyId", tostring(next(xState.EquippedBuddies) or ""))
            end
        end
    end)
end

local function xApply()
    xLoad()
    xPatchCatalog("ShopCatalog")
    xPatchAgents()
    xPatchBuddies()
    xPatchSprays()
    xPatchTitles()
    xSyncAttributes()
    xSave()
end

RunService.Heartbeat:Connect(function()
    pcall(xApply)
    task.wait(2)
end)

pcall(xApply)
