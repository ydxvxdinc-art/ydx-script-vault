-- ============================================================================
-- yDx // Fluxo PVP - Inventory Unlock All (Universe 8856451375)
-- No periodic card rebuild (zero FPS cost after the single initial feed).
-- Equip works: EquipSkinResponse(false, cat, id, "not_owned") is converted into
-- a real local equip by setting PistolSkin / RifleSkin / EffectsKill, whose
-- Changed signals are already wired to InventoryScreenClient + AmmunationClient.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_FLUXO_CLEANUP) == "function" then pcall(GENV.__YDX_FLUXO_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local CFG = { Enabled = true, AutoEquipFix = true, PistolSkin = "", RifleSkin = "", EffectsKill = "" }
local STATE = { alive = true, items = 0, equips = 0, status = "idle", Dirty = true }
local conns = {}
local function track(c) table.insert(conns, c); return c end

local SAVE = "ydx_fluxo_config.json"
pcall(function()
    if isfile and isfile(SAVE) and readfile then
        local d = game:GetService("HttpService"):JSONDecode(readfile(SAVE))
        if type(d) == "table" then
            if type(d.Enabled) == "boolean" then CFG.Enabled = d.Enabled end
            if type(d.AutoEquipFix) == "boolean" then CFG.AutoEquipFix = d.AutoEquipFix end
            if type(d.PistolSkin) == "string" then CFG.PistolSkin = d.PistolSkin end
            if type(d.RifleSkin) == "string" then CFG.RifleSkin = d.RifleSkin end
            if type(d.EffectsKill) == "string" then CFG.EffectsKill = d.EffectsKill end
        end
    end
end)
local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, game:GetService("HttpService"):JSONEncode({
            Enabled = CFG.Enabled, AutoEquipFix = CFG.AutoEquipFix,
            PistolSkin = CFG.PistolSkin, RifleSkin = CFG.RifleSkin, EffectsKill = CFG.EffectsKill,
        }))
    end)
end

local function getPath(root, path)
    local o = root
    for part in string.gmatch(path, "[^.]+") do
        o = o and o:FindFirstChild(part)
        if not o then return nil end
    end
    return o
end

local VALUE_OF = {
    Pistola = "PistolSkin",
    Fuzil   = "RifleSkin",
    Efeitos = "EffectsKill",
}
local MODEL_FOLDER = {
    Pistola = "Glock",
    Fuzil   = "Fuzil",
}

local function getSkinToolName(cat, id)
    local gdMod = getPath(RS, "ZexisShared.Catalogs.GunData")
    if not gdMod then return id end
    local okG, GunData = pcall(require, gdMod)
    if okG and type(GunData[cat]) == "table" and type(GunData[cat][id]) == "table" then
        return GunData[cat][id].ToolName or id
    end
    return id
end

local function detectToolCategory(toolName)
    local cfgMod = getPath(RS, "ZexisShared.Configuration." .. toolName)
    if cfgMod and cfgMod:IsA("ModuleScript") then
        local okC, cfg = pcall(require, cfgMod)
        if okC and type(cfg) == "table" then
            if cfg.GunType == "Pistol" or cfg.GunType == "Pistola" or cfg.Slot == "Secondary" then
                return "Pistola"
            elseif cfg.GunType == "Rifle" or cfg.GunType == "Fuzil" or cfg.Slot == "Primary" then
                return "Fuzil"
            end
        end
    end
    local lower = string.lower(toolName)
    if lower:find("glock") or lower:find("revolver") or lower:find("deagle") or lower:find("pistol") then
        return "Pistola"
    end
    return "Fuzil"
end

local function patchTracerConfig(realToolName, skinToolName)
    local realMod = getPath(RS, "ZexisShared.Configuration." .. realToolName)
    local skinMod = getPath(RS, "ZexisShared.Configuration." .. skinToolName)
    if not (realMod and skinMod and realMod:IsA("ModuleScript") and skinMod:IsA("ModuleScript")) then
        return
    end
    local okR, realCfg = pcall(require, realMod)
    local okS, skinCfg = pcall(require, skinMod)
    if okR and okS and type(realCfg) == "table" and type(skinCfg) == "table" then
        realCfg.TracerColor = skinCfg.TracerColor
        realCfg.TracerColoridoMode = skinCfg.TracerColoridoMode
        realCfg.TracerName = skinCfg.TracerName
    end
end

-- The server builds the real Tool's Handle with Sound children (Fire/Empty/Reload)
-- from Configuration[realToolName].Sounds. A local visual swap keeps the real
-- Tool name, so the shot would still use the default sound. Copy the skin's
-- sound config (SoundId + Volume) onto the existing Sound objects in the Handle.
local function syncToolSounds(tool, skinToolName)
    local cfgMod = getPath(RS, "ZexisShared.Configuration." .. skinToolName)
    if not (cfgMod and cfgMod:IsA("ModuleScript")) then return end
    local okC, cfg = pcall(require, cfgMod)
    if not (okC and type(cfg) == "table" and type(cfg.Sounds) == "table") then return end

    local parents = {}
    local handle = tool:FindFirstChild("Handle")
    if handle then table.insert(parents, handle) end
    local model = tool:FindFirstChild("Model")
    local mh = model and model:FindFirstChild("Handle")
    if mh and mh ~= handle then table.insert(parents, mh) end
    if #parents == 0 then return end

    for soundName, spec in pairs(cfg.Sounds) do
        if type(spec) == "table" and type(spec.Id) == "string" and spec.Id ~= "" then
            for _, parent in ipairs(parents) do
                local s = parent:FindFirstChild(soundName)
                if not (s and s:IsA("Sound")) then
                    s = Instance.new("Sound")
                    s.Name = soundName
                    if type(spec.RollOffMaxDistance) == "number" then s.RollOffMaxDistance = spec.RollOffMaxDistance end
                    if type(spec.RollOffMinDistance) == "number" then s.RollOffMinDistance = spec.RollOffMinDistance end
                    s.Parent = parent
                end
                s.SoundId = spec.Id
                if type(spec.Volume) == "number" then s.Volume = spec.Volume end
                if type(spec.PlaybackSpeed) == "number" then s.PlaybackSpeed = spec.PlaybackSpeed end
            end
        end
    end
end

-- Skin-swap a real Tool non-destructively (keeps original Handle, Muzzle, Chamber
-- and welds intact so shooting & animations never break).
local function skinSwapTool(tool, cat, skinId)
    if not (tool and tool:IsA("Tool") and cat ~= "Efeitos") then return end
    if type(skinId) ~= "string" or skinId == "" then return end
    local folderName = MODEL_FOLDER[cat]
    local models = folderName and getPath(RS, "ZexisShared.GunModels." .. folderName)
    if not models then return end

    local skinToolName = getSkinToolName(cat, skinId)
    local skinTool = models:FindFirstChild(skinToolName)
    if not skinTool then return end

    -- Always sync sounds before the early-return so tools swapped by an older
    -- version of this script also get the custom shot sound.
    if tool:GetAttribute("YDX_AppliedSound") ~= skinToolName then
        pcall(syncToolSounds, tool, skinToolName)
        tool:SetAttribute("YDX_AppliedSound", skinToolName)
    end
    if tool:GetAttribute("YDX_AppliedSkin") == skinToolName then return end

    local realHandle = tool:FindFirstChild("Handle") or (tool:FindFirstChild("Model") and tool.Model:FindFirstChild("Handle"))
    local srcModel = skinTool:FindFirstChild("Model")
    local srcHandle = skinTool:FindFirstChild("Handle") or (srcModel and srcModel:FindFirstChild("Handle"))
    if not (realHandle and realHandle:IsA("BasePart") and srcModel and srcHandle and srcHandle:IsA("BasePart")) then
        return
    end

    -- Remove previous overlay if swapping skins
    local oldOverlay = tool:FindFirstChild("YDX_SkinModel")
    if oldOverlay then pcall(function() oldOverlay:Destroy() end) end

    -- Hide original visual parts without destroying Handle/Muzzle/Chamber
    local origModel = tool:FindFirstChild("Model")
    if origModel then
        for _, d in ipairs(origModel:GetDescendants()) do
            if d:IsA("BasePart") and d ~= realHandle then
                d.Transparency = 1
            elseif d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail") then
                d.Enabled = false
            end
        end
    end

    -- Clone skin Model as YDX_SkinModel and weld to realHandle
    local overlay = Instance.new("Model")
    overlay.Name = "YDX_SkinModel"
    local baseCF = realHandle.CFrame
    local invSrc = srcHandle.CFrame:Inverse()
    for _, c in ipairs(srcModel:GetChildren()) do
        if c ~= srcHandle and (c:IsA("BasePart") or c:IsA("Model")) then
            local okC, clone = pcall(function() return c:Clone() end)
            if okC and clone then
                if clone:IsA("BasePart") then
                    clone.Anchored = false
                    clone.CanCollide = false
                    clone.Massless = true
                    clone.CFrame = baseCF * (invSrc * c.CFrame)
                    local w = Instance.new("WeldConstraint")
                    w.Part0 = realHandle
                    w.Part1 = clone
                    w.Parent = clone
                elseif clone:IsA("Model") then
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("BasePart") then
                            d.Anchored = false
                            d.CanCollide = false
                            d.Massless = true
                            d.CFrame = baseCF * (invSrc * d.CFrame)
                            local w = Instance.new("WeldConstraint")
                            w.Part0 = realHandle
                            w.Part1 = d
                            w.Parent = d
                        end
                    end
                end
                clone.Parent = overlay
            end
        end
    end
    overlay.Parent = tool

    if skinTool:IsA("Tool") and skinTool.TextureId ~= "" then
        tool.TextureId = skinTool.TextureId
    end
    tool:SetAttribute("YDX_AppliedSkin", skinToolName)
    patchTracerConfig(tool.Name, skinToolName)
end

local function swapLobbyFlexModel(cat, skinId)
    if cat == "Efeitos" or type(skinId) ~= "string" or skinId == "" then return end
    local flexName = (cat == "Pistola") and "LobbyFlexModel" or "LobbyFlexRifleModel"
    local ch = LP.Character
    local flex = ch and ch:FindFirstChild(flexName)
    if not flex then return end
    local handleClone = flex:FindFirstChild("HandleClone")
    if not (handleClone and handleClone:IsA("BasePart")) then return end

    local folderName = MODEL_FOLDER[cat]
    local models = folderName and getPath(RS, "ZexisShared.GunModels." .. folderName)
    if not models then return end
    local skinToolName = getSkinToolName(cat, skinId)
    local skinTool = models:FindFirstChild(skinToolName)
    local srcModel = skinTool and skinTool:FindFirstChild("Model")
    local srcHandle = (skinTool and skinTool:FindFirstChild("Handle")) or (srcModel and srcModel:FindFirstChild("Handle"))
    if not (srcModel and srcHandle and srcHandle:IsA("BasePart")) then return end
    if flex:GetAttribute("YDX_AppliedSkin") == skinToolName then return end

    for _, c in ipairs(flex:GetChildren()) do
        if c ~= handleClone then
            pcall(function() c:Destroy() end)
        end
    end

    local baseCF = handleClone.CFrame
    local invSrc = srcHandle.CFrame:Inverse()
    for _, c in ipairs(srcModel:GetChildren()) do
        if c ~= srcHandle and (c:IsA("BasePart") or c:IsA("Model")) then
            local okC, clone = pcall(function() return c:Clone() end)
            if okC and clone then
                if clone:IsA("BasePart") then
                    clone.Anchored = false
                    clone.CanCollide = false
                    clone.Massless = true
                    clone.CFrame = baseCF * (invSrc * c.CFrame)
                    local w = Instance.new("WeldConstraint")
                    w.Part0 = handleClone
                    w.Part1 = clone
                    w.Parent = clone
                elseif clone:IsA("Model") then
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("BasePart") then
                            d.Anchored = false
                            d.CanCollide = false
                            d.Massless = true
                            d.CFrame = baseCF * (invSrc * d.CFrame)
                            local w = Instance.new("WeldConstraint")
                            w.Part0 = handleClone
                            w.Part1 = d
                            w.Parent = d
                        end
                    end
                end
                clone.Parent = flex
            end
        end
    end
    flex:SetAttribute("YDX_AppliedSkin", skinToolName)
end

local function applyWeaponVisual(cat, id)
    if cat == "Efeitos" then return end
    pcall(swapLobbyFlexModel, cat, id)
    for _, cont in ipairs({ LP.Character, LP:FindFirstChildOfClass("Backpack") }) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if t:IsA("Tool") and detectToolCategory(t.Name) == cat then
                    pcall(skinSwapTool, t, cat, id)
                end
            end
        end
    end
end

local function buildCatalog()
    local gdMod = getPath(RS, "ZexisShared.Catalogs.GunData")
    local edMod = getPath(RS, "ZexisShared.Catalogs.EffectsData")
    if not (gdMod and edMod) then return nil, 0 end
    local okG, GunData = pcall(require, gdMod)
    local okE, EffectsData = pcall(require, edMod)
    if not (okG and okE and type(GunData) == "table" and type(EffectsData) == "table") then
        return nil, 0
    end
    local fake = { Fuzil = {}, Pistola = {}, Efeitos = {} }
    local n = 0
    for cat, src in pairs({
        Fuzil = GunData.Fuzil, Pistola = GunData.Pistola, Efeitos = EffectsData.Efeitos,
    }) do
        if type(src) == "table" then
            for id, def in pairs(src) do
                if type(def) == "table" then
                    fake[cat][id] = true
                    n = n + 1
                end
            end
        end
    end
    return fake, n
end

-- ---- Connection helpers (executor-agnostic) --------------------------------
-- Some executors return connection objects without a readable `.Script` field.
-- Fall back to debug.info on the callback and, as a last resort, feed every
-- listener once or use firesignal.
local function connFunction(c)
    local ok, fn = pcall(function() return c.Function end)
    if ok and type(fn) == "function" then return fn end
    return nil
end

local function connScript(c)
    local ok, s = pcall(function() return c.Script end)
    if ok and typeof(s) == "Instance" then return s end
    return nil
end

local function connSource(c)
    local fn = connFunction(c)
    if not fn then return "" end
    local ok, s = pcall(function() return debug.info(fn, "s") end)
    if ok and type(s) == "string" then return s end
    ok, s = pcall(function() return debug.info(fn, "l") end)
    if ok and type(s) == "string" then return s end
    return ""
end

local function disconnectConn(c)
    local ok, err = pcall(function() c:Disconnect() end)
    if ok then return true end
    ok = pcall(function() c.Disconnect(c) end)
    return ok
end

local fallbackFeedFns = nil

-- ---- One-shot local inventory feed (no timer, no rebuild loop) -------------
local function applyOnce()
    if not CFG.Enabled then return end
    local fake, n = buildCatalog()
    if not fake then
        STATE.status = "catalog not loaded"
        STATE.Dirty = true
        return
    end
    local ev = RS:FindFirstChild("SyncShopInventory")
    if not ev then
        STATE.status = "no SyncShopInventory"
        STATE.Dirty = true
        return
    end
    local sent = 0
    local okList, list = false, nil
    if type(getconnections) == "function" then
        okList, list = pcall(getconnections, ev.OnClientEvent)
    end
    if okList and type(list) == "table" then
        -- Preferred: only InventoryScreenClient renders the inventory cards;
        -- feeding all four listeners rebuilds every 3D shop viewport.
        local targets = {}
        for _, c in ipairs(list) do
            local sc = connScript(c)
            local src = connSource(c)
            local isInventory = (sc and sc.Name == "InventoryScreenClient")
                or (src ~= "" and string.find(src, "InventoryScreenClient", 1, true) ~= nil)
            if isInventory then
                local fn = connFunction(c)
                if fn then table.insert(targets, fn) end
            end
        end
        for _, fn in ipairs(targets) do
            if pcall(fn, fake) then sent = sent + 1 end
        end
        -- Fallback 1: executor hides Script/source -> feed all listeners once
        -- and remember the senders that worked.
        if sent == 0 then
            if not fallbackFeedFns then fallbackFeedFns = {} end
            if #fallbackFeedFns == 0 then
                for _, c in ipairs(list) do
                    local fn = connFunction(c)
                    if fn then table.insert(fallbackFeedFns, fn) end
                end
            end
            for _, fn in ipairs(fallbackFeedFns) do
                if pcall(fn, fake) then sent = sent + 1 end
            end
        end
    end
    -- Fallback 2: no getconnections -> firesignal fires all listeners once.
    if sent == 0 and type(firesignal) == "function" then
        if pcall(firesignal, ev.OnClientEvent, fake) then
            sent = 1
        end
    end
    STATE.items = n
    STATE.feed = sent
    if sent > 0 then
        STATE.status = string.format("unlocked %d items", n)
    else
        STATE.status = string.format("%d items (feed blocked by executor)", n)
    end
    STATE.Dirty = true
end

-- Re-apply only when the inventory actually opens (not on a timer).
local InventoryGui = getPath(LP:FindFirstChildOfClass("PlayerGui"), "Fluxo_Gui.Center.Inventory")
if InventoryGui then
    track(InventoryGui:GetAttributeChangedSignal("PopupClosing"):Connect(function()
        if InventoryGui:GetAttribute("PopupClosing") == false then
            task.defer(applyOnce)
        end
    end))
end

-- ---- Equip fix: convert server "not_owned" into a real local equip --------
local function installEquipFix()
    local resp = RS:FindFirstChild("EquipSkinResponse")
    if not resp then return end

    if type(GENV.__YDX_FLUXO_ORIG_HANDLERS) ~= "table" then
        GENV.__YDX_FLUXO_ORIG_HANDLERS = {}
    end
    local origList = GENV.__YDX_FLUXO_ORIG_HANDLERS

    if #origList == 0 and type(getconnections) == "function" then
        local okList, list = pcall(getconnections, resp.OnClientEvent)
        if okList and type(list) == "table" then
            local candidates = {}
            local sawScript = false
            for _, c in ipairs(list) do
                local sc = connScript(c)
                local src = connSource(c)
                local fn = connFunction(c)
                if sc then sawScript = true end
                if fn then
                    table.insert(candidates, { conn = c, script = sc, src = src, fn = fn })
                end
            end
            for _, item in ipairs(candidates) do
                -- Prefer game-owned handlers; if the executor exposes no Script
                -- field, take every existing handler (ours are added after this).
                local owned = item.script and item.script:IsDescendantOf(LP.PlayerScripts)
                if not sawScript then
                    owned = true
                end
                if owned then
                    disconnectConn(item.conn)
                    table.insert(origList, { script = item.script, fn = item.fn })
                end
            end
        end
    end

    for _, entry in ipairs(origList) do
        local fn = entry.fn
        track(resp.OnClientEvent:Connect(function(ok, cat, id, extra, ...)
            if CFG.Enabled and CFG.AutoEquipFix and ok == false
                and type(extra) == "string" and extra == "not_owned"
                and VALUE_OF[cat] then
                local val = LP:FindFirstChild(VALUE_OF[cat])
                if val then
                    val.Value = id
                    CFG[VALUE_OF[cat]] = id
                    save()
                    pcall(applyWeaponVisual, cat, id)
                    STATE.equips = STATE.equips + 1
                    STATE.status = string.format("equipped %s / %s", cat, id)
                    STATE.Dirty = true
                end
                pcall(fn, true, cat, id, extra, ...)
                return
            end
            pcall(fn, ok, cat, id, extra, ...)
        end))
    end
end

-- ---- Kill effect fix ---------------------------------------------------------
-- EffectsKill is a local StringValue; the server never sees it, so it never sets
-- GhostKillEffect / CrystalKillEffect on the victim Humanoid and never spawns
-- the other FXOld death particles. Hook own kills via ShowKillInfo/UpdateFeed
-- and trigger the same visuals locally.
local function getEffectFolder(effectId)
    local fx = RS:FindFirstChild("FXOld")
    if not fx then return nil end
    local toolName = effectId
    local edMod = getPath(RS, "ZexisShared.Catalogs.EffectsData")
    if edMod then
        local ok, ed = pcall(require, edMod)
        local def = ok and type(ed) == "table" and ed.Efeitos and ed.Efeitos[effectId]
        if type(def) == "table" and type(def.ToolName) == "string" then toolName = def.ToolName end
    end
    local folder = fx:FindFirstChild(toolName) or fx:FindFirstChild(effectId)
    if not folder then
        local lower = string.lower(toolName)
        for _, c in ipairs(fx:GetChildren()) do
            if string.lower(c.Name) == lower then folder = c; break end
        end
    end
    return folder
end

local function findVictimCharacter(victimUserId, victimName)
    local uid = tonumber(victimUserId)
    if uid and uid > 0 then
        local p = Players:GetPlayerByUserId(uid)
        if p and p.Character then return p.Character end
    end
    if type(victimName) == "string" and victimName ~= "" then
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Name == victimName or p.DisplayName == victimName then
                if p.Character then return p.Character end
            end
        end
        local direct = workspace:FindFirstChild(victimName)
        if direct and direct:FindFirstChildOfClass("Humanoid") then return direct end
        for _, d in ipairs(workspace:GetChildren()) do
            if d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") and d.Name == victimName then
                return d
            end
        end
    end
    return nil
end

local function emitKillEffect(char, effectId)
    if not (char and char.Parent) then return "no-char" end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return "no-humanoid" end
    if effectId == "Ghost" or effectId == "Crystal" then
        local attr = effectId == "Ghost" and "GhostKillEffect" or "CrystalKillEffect"
        hum:SetAttribute(attr, true)
        return "attr:" .. attr
    end
    local folder = getEffectFolder(effectId)
    if not folder then return "no-fx" end
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
    local pos = root and root.Position or char:GetPivot().Position
    local holder = Instance.new("Part")
    holder.Name = "YDX_KillFX"
    holder.Anchored = true
    holder.CanCollide = false
    holder.CanTouch = false
    holder.CanQuery = false
    holder.Transparency = 1
    holder.Size = Vector3.new(0.1, 0.1, 0.1)
    holder.Position = pos
    holder.Parent = workspace
    local n = 0
    for _, em in ipairs(folder:GetChildren()) do
        if em:IsA("ParticleEmitter") then
            local clone = em:Clone()
            clone.Enabled = true
            clone.Parent = holder
            clone:Emit(clone:GetAttribute("EmitCount") or 10)
            n = n + 1
        end
    end
    if n == 0 then
        holder:Destroy()
        return "no-emitters"
    end
    task.delay(4, function() if holder.Parent then holder:Destroy() end end)
    return "emit:" .. tostring(n)
end

local function installKillEffectFix()
    local recent = {}
    local function debugLog(line)
        if not GENV.__YDX_FLUXO_DEBUG then return end
        pcall(function()
            local old = (isfile and isfile("gtl_killfx_log.txt") and readfile("gtl_killfx_log.txt")) or ""
            writefile("gtl_killfx_log.txt", string.sub(old .. "\n" .. line, -4000))
        end)
    end
    local function handleKill(victimUserId, victimName, src, extra)
        local effectId = LP:FindFirstChild("EffectsKill") and LP.EffectsKill.Value or ""
        if effectId == "" or effectId == "Sem efeitos" then return end
        local char = findVictimCharacter(victimUserId, victimName)
        if not char then
            debugLog(string.format("[%s] no-char name=%s uid=%s fx=%s", src, tostring(victimName), tostring(victimUserId), effectId))
            return
        end
        local key = tostring(char) .. "|" .. tostring(victimName or "")
        local now = os.clock()
        if recent[key] and now - recent[key] < 1.5 then return end
        recent[key] = now
        local res = emitKillEffect(char, effectId)
        debugLog(string.format("[%s] victim=%s uid=%s fx=%s res=%s dead=%s extra=%s", src, tostring(char.Name), tostring(victimUserId), effectId, tostring(res), tostring(char:FindFirstChildOfClass("Humanoid") and char:FindFirstChildOfClass("Humanoid"):GetAttribute("Dead")), tostring(extra)))
    end
    local showKill = RS:FindFirstChild("ShowKillInfo")
    if showKill then
        track(showKill.OnClientEvent:Connect(function(payload)
            if type(payload) ~= "table" then return end
            handleKill(payload.VictimUserId, payload.VictimName, "ShowKillInfo", payload.KillType)
        end))
    end
    local feed = RS:FindFirstChild("UpdateFeed")
    if feed then
        track(feed.OnClientEvent:Connect(function(killer, victim, gunType, killType)
            if type(killer) ~= "string" or type(victim) ~= "string" then return end
            if killer == LP.Name or killer == LP.DisplayName then
                handleKill(nil, victim, "UpdateFeed", killType)
            end
        end))
    end
end

-- ---- Native GUI -----------------------------------------------------------
local C = {
    Ink=Color3.fromRGB(10,14,22), Panel=Color3.fromRGB(18,25,38),
    Line=Color3.fromRGB(48,64,88), Chalk=Color3.fromRGB(238,244,255),
    Mute=Color3.fromRGB(155,173,198), Amber=Color3.fromRGB(245,176,58),
    Cyan=Color3.fromRGB(79,227,255), Lime=Color3.fromRGB(91,229,154),
}
local guiParent = nil
pcall(function() if gethui then guiParent = gethui() end end)
if not guiParent then guiParent = game:GetService("CoreGui") end
if not guiParent then guiParent = LP:WaitForChild("PlayerGui", 5) end
local sg = Instance.new("ScreenGui")
sg.Name = "YDX_Fluxo_Unlock"
sg.IgnoreGuiInset = true
sg.ResetOnSpawn = false
sg.DisplayOrder = 999999
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() if syn and syn.protect_gui then syn.protect_gui(sg) end end)
for _, p in ipairs({ guiParent, game:GetService("CoreGui") }) do
    pcall(function() local o = p:FindFirstChild("YDX_Fluxo_Unlock"); if o then o:Destroy() end end)
end
sg.Parent = guiParent

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 148)
main.AnchorPoint = Vector2.new(0, 0.5)
main.Position = UDim2.new(0, 20, 0.5, 0)
main.BackgroundColor3 = C.Ink
main.BorderSizePixel = 0
main.Parent = sg
local mc = Instance.new("UICorner", main); mc.CornerRadius = UDim.new(0, 10)
local ms = Instance.new("UIStroke", main); ms.Color = C.Line; ms.Thickness = 1

local title = Instance.new("TextLabel")
title.Text = "Fluxo PVP Unlock ALL"
title.Size = UDim2.new(1, -24, 0, 22)
title.Position = UDim2.fromOffset(12, 10)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Oswald
title.TextSize = 16
title.TextColor3 = C.Amber
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 14)
status.Position = UDim2.fromOffset(12, 34)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.TextSize = 10
status.TextColor3 = C.Cyan
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Parent = main

local function makeToggle(text, key, y)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -24, 0, 34)
    btn.Position = UDim2.fromOffset(12, y)
    btn.BackgroundColor3 = C.Panel
    btn.AutoButtonColor = false
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.TextColor3 = C.Chalk
    btn.Parent = main
    local c = Instance.new("UICorner", btn); c.CornerRadius = UDim.new(0, 6)
    local s = Instance.new("UIStroke", btn); s.Color = C.Line; s.Thickness = 1
    local function paint()
        btn.Text = text .. (CFG[key] and "   ON" or "   OFF")
        btn.BackgroundColor3 = CFG[key] and C.Lime or C.Panel
        btn.TextColor3 = CFG[key] and C.Ink or C.Chalk
    end
    paint()
    btn.Activated:Connect(function()
        CFG[key] = not CFG[key]
        paint(); save()
        if key == "Enabled" and CFG.Enabled then applyOnce() end
    end)
end
makeToggle("UNLOCK ALL", "Enabled", 56)
makeToggle("EQUIP FIX", "AutoEquipFix", 98)

local dragging, ds, ps = false, nil, nil
title.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true; ds = UIS:GetMouseLocation(); ps = main.Position
    end
end)
title.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
track(RunService.RenderStepped:Connect(function()
    if dragging and ds and ps then
        local d = UIS:GetMouseLocation() - ds
        main.Position = ps + UDim2.new(0, d.X, 0, d.Y)
    end
    if STATE.Dirty then
        STATE.Dirty = false
        status.Text = string.upper(STATE.status)
    end
end))

GENV.__YDX_FLUXO_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() sg:Destroy() end)
end

local function watchContainerTools(cont)
    if not cont then return end
    track(cont.ChildAdded:Connect(function(child)
        if not (STATE.alive and CFG.Enabled and CFG.AutoEquipFix) then return end
        if child:IsA("Tool") then
            local cat = detectToolCategory(child.Name)
            local skinId = CFG[VALUE_OF[cat]]
            if type(skinId) == "string" and skinId ~= "" then
                task.defer(skinSwapTool, child, cat, skinId)
            end
        elseif child.Name == "LobbyFlexModel" and type(CFG.PistolSkin) == "string" and CFG.PistolSkin ~= "" then
            task.defer(swapLobbyFlexModel, "Pistola", CFG.PistolSkin)
        elseif child.Name == "LobbyFlexRifleModel" and type(CFG.RifleSkin) == "string" and CFG.RifleSkin ~= "" then
            task.defer(swapLobbyFlexModel, "Fuzil", CFG.RifleSkin)
        end
    end))
end

local function applySavedPreset()
    if not (CFG.Enabled and CFG.AutoEquipFix) then return end
    for cat, valName in pairs(VALUE_OF) do
        local skinId = CFG[valName]
        if type(skinId) == "string" and skinId ~= "" then
            local val = LP:FindFirstChild(valName)
            if val then val.Value = skinId end
            pcall(applyWeaponVisual, cat, skinId)
        end
    end
end

watchContainerTools(LP:FindFirstChildOfClass("Backpack"))
watchContainerTools(LP.Character)
track(LP.CharacterAdded:Connect(function(ch)
    task.wait(0.25)
    watchContainerTools(LP:FindFirstChildOfClass("Backpack"))
    watchContainerTools(ch)
    applySavedPreset()
end))

installEquipFix()
installKillEffectFix()
task.defer(applyOnce)
task.defer(applySavedPreset)
print("[yDx | Fluxo PVP] unlock + equip + visual/sound/tracer/killfx armed.")
