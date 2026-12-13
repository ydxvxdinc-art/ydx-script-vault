-- ============================================================================
-- Ragdoll Fight - Infinite Stamina + No Skill Cooldowns + Rapid Punch
-- ============================================================================
-- PlaceId 84192882401159 / GameId 10770911355 (PredictedRagdollStorage game)
--
-- 1. Infinite stamina: keeps the game state's `Stamina` pinned to `MaxStamina`
--    every frame, sets the `x2Stamina` gamepass attribute and disables drain.
-- 2. No cooldowns on Slam / Shove / Takedown (Heavy): zeroes the live
--    FIGHT_STYLES_CONFIG.Cooldowns and fires no SkillCooldownStarted event.
-- 3. Rapid punch: multiplies AttackSpeed so M1 combos come out much faster.
-- ============================================================================

local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

if _G.YDX_RAGDOLL_INF_STAMINA_CLEANUP then
    pcall(_G.YDX_RAGDOLL_INF_STAMINA_CLEANUP)
end

local alive = true
local Connections = {}
local function track(c)
    if c then table.insert(Connections, c) end
    return c
end

local CONFIG_KEYS = { "STAMINA", "FIGHT_STYLES_CONFIG", "GAMEPASS_PERKS", "PRODUCT_IDS", "SLAM", "KNOCKDOWN", "SHOVE_PUSH" }
local master, state = nil, nil

local function findModules()
    if type(getgc) ~= "function" then return end
    for _, v in ipairs(getgc(true)) do
        if type(v) == "table" then
            local okCfg, cfg = pcall(rawget, v, CONFIG_KEYS[1])
            local okFsc, fsc = pcall(rawget, v, CONFIG_KEYS[2])
            if okCfg and type(cfg) == "table" and okFsc and type(fsc) == "table" and not master then
                master = v
            end
            local okS, s = pcall(rawget, v, "Stamina")
            local okM, m = pcall(rawget, v, "MaxStamina")
            local okC, c = pcall(rawget, v, "SkillOnCooldownCallbacks")
            if okS and type(s) == "number" and okM and type(m) == "number"
                and okC and type(c) == "table" and not state then
                state = v
            end
        end
    end
end

findModules()

-- Retry discovery for a few seconds in case the game module loads late.
local discoveredAt = os.clock()
local function ensureModules()
    if not master or not state then
        findModules()
    end
    return master ~= nil and state ~= nil
end

----------------------------------------------------------------------
-- 1. INFINITE STAMINA
----------------------------------------------------------------------
local function setStaminaFull()
    if not ensureModules() then return end
    pcall(function()
        if type(state) == "table" then
            state.Stamina = state.MaxStamina or 100
            local stc = rawget(state, "StaminaChangedCallbacks")
            if type(stc) == "table" then
                for _, fn in pairs(stc) do
                    if type(fn) == "function" then pcall(fn, state.Stamina) end
                end
            end
        end
        if type(master) == "table" then
            local st = rawget(master, "STAMINA")
            if type(st) == "table" then
                st.DrainTime = math.huge
                st.RegenTime = 0
                st.Max = 100
            end
        end
    end)
end

local function grantStaminaPerks()
    pcall(function()
        if LocalPlayer:GetAttribute("x2Stamina") ~= true then
            LocalPlayer:SetAttribute("x2Stamina", true)
        end
        if master and type(rawget(master, "GAMEPASS_PERKS")) == "table" then
            local perks = rawget(master, "GAMEPASS_PERKS")
            perks.x2Stamina = 1
            perks.FasterSkills = 0
            perks.FasterAttacks = 0
        end
    end)
end

----------------------------------------------------------------------
-- 2. NO COOLDOWNS (Slam / Shove / Takedown / Heavy) + RAPID PUNCH
----------------------------------------------------------------------
local function zeroCooldowns()
    if not ensureModules() then return end
    pcall(function()
        if master and type(rawget(master, "FIGHT_STYLES_CONFIG")) == "table" then
            local fsc = rawget(master, "FIGHT_STYLES_CONFIG")
            for _, cfg in pairs(fsc) do
                if type(cfg) == "table" then
                    if type(rawget(cfg, "Cooldowns")) == "table" then
                        for k in pairs(rawget(cfg, "Cooldowns")) do
                            rawget(cfg, "Cooldowns")[k] = 0
                        end
                    end
                    cfg.AttackSpeed = 40
                end
            end
        end
        if master and type(rawget(master, "SLAM")) == "table" then
            local slam = rawget(master, "SLAM")
            slam.CooldownTolerance = 0
            slam.Timeout = 0
        end
        if state then
            local scb = rawget(state, "SkillOnCooldownCallbacks")
            if type(scb) == "table" then
                for k in pairs(scb) do scb[k] = nil end
            end
        end
    end)
end

local function applyAll()
    grantStaminaPerks()
    setStaminaFull()
    zeroCooldowns()
end

applyAll()

-- Keep stamina full every frame and re-apply config after respawns / style swaps.
track(RunService.Heartbeat:Connect(function()
    if not alive then return end
    setStaminaFull()
end))

-- Re-apply on character spawn and attribute changes.
track(LocalPlayer.CharacterAdded:Connect(function()
    task.delay(1, applyAll)
end))

track(LocalPlayer:GetAttributeChangedSignal("Sprinting"):Connect(function()
    if LocalPlayer:GetAttribute("Sprinting") then setStaminaFull() end
end))

_G.YDX_RAGDOLL_INF_STAMINA_CLEANUP = function()
    alive = false
    for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
    table.clear(Connections)
    _G.YDX_RAGDOLL_INF_STAMINA_CLEANUP = nil
end

local statusText = "ON | Infinite Stamina + No Cooldown + Rapid Pung"
print("[YDX " .. statusText .. "] Loaded!")
