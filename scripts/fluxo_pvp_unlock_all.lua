-- ============================================================================
-- yDx // Fluxo PVP - Inventory Unlock All (Universe 8856451375)
-- No periodic card rebuild (zero FPS cost after the single initial feed).
-- Equip works: EquipSkinResponse(false, cat, id, "not_owned") is converted into
-- a real local equip by setting PistolSkin / RifleSkin / EffectsKill, whose
-- Changed signals are already wired to InventoryScreenClient + AmmunationClient.
-- Clothes: all 545 customization items unlocked in the UI (Constants +
-- SyncCustomizacaoInventario) and equippable locally through the game's own
-- CustomizacaoAplicador; the chosen outfit is persisted and re-applied on every
-- respawn / map change so the skin stays identical everywhere.
-- Gun previews: Glock templates are stored rotated (~-70 deg pitch) in
-- ReplicatedStorage, so shop cards/previews render pistols pointing down.
-- Templates + already-built shop StaticModels are canonicalized client-side.
-- ============================================================================
local GENV = (getgenv and getgenv()) or _G
if type(GENV.__YDX_FLUXO_CLEANUP) == "function" then pcall(GENV.__YDX_FLUXO_CLEANUP) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local LP = Players.LocalPlayer
while not LP do task.wait(0.1); LP = Players.LocalPlayer end

local CFG = {
    Enabled = true, AutoEquipFix = true,
    PistolSkin = "", RifleSkin = "", EffectsKill = "",
    UnlockClothes = true, Visual = {}, SkinTone = "",
}
local STATE = {
    alive = true, items = 0, equips = 0, status = "idle", Dirty = true,
    applying = false, localEmit = false, outfitApplies = 0,
}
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
            if type(d.UnlockClothes) == "boolean" then CFG.UnlockClothes = d.UnlockClothes end
            if type(d.Visual) == "table" then
                for k, v in pairs(d.Visual) do
                    if type(k) == "string" and type(v) == "string" and v ~= "" then CFG.Visual[k] = v end
                end
            end
            if type(d.SkinTone) == "string" then CFG.SkinTone = d.SkinTone end
        end
    end
end)
local function save()
    if not writefile then return end
    pcall(function()
        writefile(SAVE, game:GetService("HttpService"):JSONEncode({
            Enabled = CFG.Enabled, AutoEquipFix = CFG.AutoEquipFix,
            PistolSkin = CFG.PistolSkin, RifleSkin = CFG.RifleSkin, EffectsKill = CFG.EffectsKill,
            UnlockClothes = CFG.UnlockClothes, Visual = CFG.Visual, SkinTone = CFG.SkinTone,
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

-- ---- Clothes unlock all + persistent outfit --------------------------------
-- CustomizacaoCatalogo.PossuiItem is forced true through the shared Constants
-- table (TodosItensLivres + MostrarApenasPossuidos=false) and the UI inventory
-- signal is fed a full 545-item table via SyncCustomizacaoInventario. The server
-- rejects unowned equips (and requires the menu open), so clicks on the
-- CustomizarBoneco2 buttons are mirrored locally: the chosen visual is saved to
-- ydx_fluxo_config.json and applied with the game's own CustomizacaoAplicador on
-- spawn, respawn, map change and any server overwrite (cheap 0.35s check).
local CLOTH = {
    cats = { "Shirt", "Pant", "Face", "Hat", "Hair", "Glasses", "Mask", "Belt", "Backpack" },
    accCats = { "Hat", "Hair", "Glasses", "Mask", "Belt", "Backpack" },
    required = { Shirt = true, Pant = true, Face = true },
    idToCat = {},
    mods = nil,
    remotes = nil,
    ready = false,
    lastPoll = 0,
    uiHooked = {},
    toneHooked = {},
    newList = nil,
    newToneFrame = nil,
    lastUiHook = 0,
    respHooked = false,
    faceTexCache = {},
    brickCache = {},
    assetCache = {},
    tones = { "escuro", "medio", "moreno", "claro" },
    toneColors = {
        escuro = Color3.fromRGB(105, 64, 40),
        medio = Color3.fromRGB(124, 92, 70),
        moreno = Color3.fromRGB(204, 142, 105),
        claro = Color3.fromRGB(234, 184, 146),
    },
}

local function getClothMods()
    if CLOTH.mods then return CLOTH.mods end
    local mod = RS:FindFirstChild("Modulos")
    if not mod then return nil end
    local okA, Aplicador = pcall(require, mod:FindFirstChild("CustomizacaoAplicador"))
    local okC, Catalogo = pcall(require, mod:FindFirstChild("CustomizacaoCatalogo"))
    local okT, Tons = pcall(require, mod:FindFirstChild("CustomizacaoTonsDePele"))
    if not (okA and okC and type(Aplicador) == "table" and type(Catalogo) == "table") then return nil end
    CLOTH.mods = {
        Aplicador = Aplicador,
        Catalogo = Catalogo,
        Tons = (okT and type(Tons) == "table") and Tons or nil,
    }
    if CLOTH.mods.Tons and type(CLOTH.mods.Tons.ids) == "table" then
        CLOTH.tones = CLOTH.mods.Tons.ids
    end
    for _, c in ipairs(CLOTH.cats) do
        local info = Catalogo.GetCategoriaInfo(c)
        if info and type(info.data) == "table" then
            for id in pairs(info.data) do CLOTH.idToCat[id] = c end
        end
    end
    return CLOTH.mods
end

local function getClothRemotes()
    if CLOTH.remotes and CLOTH.remotes.Parent then return CLOTH.remotes end
    local r = RS:FindFirstChild("CustomizacaoRemotes")
    if r then CLOTH.remotes = r end
    return CLOTH.remotes
end

local function copyVisual(src)
    local t = {}
    if type(src) == "table" then
        for k, v in pairs(src) do
            if type(k) == "string" and type(v) == "string" and v ~= "" then t[k] = v end
        end
    end
    return t
end

local function sanitizeVisual(src)
    local mods = getClothMods()
    if not mods then return copyVisual(src) end
    local out = {}
    if type(src) == "table" then
        for _, c in ipairs(CLOTH.cats) do
            local v = src[c]
            if type(v) == "string" and v ~= "" and mods.Catalogo.GetItem(c, v) then
                out[c] = v
            elseif CLOTH.required[c] then
                local def = mods.Catalogo.GetDefaultId(c)
                if def then out[c] = def end
            end
        end
    end
    return out
end

local function sameVisual(a, b)
    for k, v in pairs(a or {}) do
        if (b or {})[k] ~= v then return false end
    end
    for k, v in pairs(b or {}) do
        if (a or {})[k] ~= v then return false end
    end
    return true
end

local function resolveItemAsset(cat, id, item)
    local cached = CLOTH.assetCache[id]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end
    local found = nil
    local assets = RS:FindFirstChild("CustomizacaoAssets")
    if assets then
        found = assets:FindFirstChild(id, true)
    end
    if not found then
        local legacy = {
            Shirt = "Shirts", Pant = "Pants", Face = "Faces", Hat = "Hat",
            Hair = "Hair", Glasses = "Glasses", Mask = "Mask",
        }
        local folder = legacy[cat]
        if folder then
            local ac = RS:FindFirstChild("AvatarCreator")
            local storage = ac and ac:FindFirstChild("Storage")
            if storage then
                local ref = (item and item.ref) or id
                local genders = (item and item.gender) and { item.gender } or { "unisex", "male", "female" }
                for _, g in ipairs(genders) do
                    local gf = storage:FindFirstChild(g)
                    local cf = gf and gf:FindFirstChild(folder)
                    local f = cf and cf:FindFirstChild(ref)
                    if f then found = f; break end
                end
            end
        end
    end
    CLOTH.assetCache[id] = found or false
    return found
end

local function faceTextureFor(id)
    local cached = CLOTH.faceTexCache[id]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end
    local mods = getClothMods()
    local tex = false
    if mods then
        local item = mods.Catalogo.GetItem("Face", id)
        if item then
            local asset = resolveItemAsset("Face", id, item)
            if asset and asset:IsA("Decal") then tex = asset.Texture end
        end
    end
    CLOTH.faceTexCache[id] = tex
    if tex == false then return nil end
    return tex
end

local function brickForTone(tone)
    local cached = CLOTH.brickCache[tone]
    if cached ~= nil then
        if cached == false then return nil end
        return cached
    end
    local color = CLOTH.toneColors[tone]
    local mods = getClothMods()
    if mods and mods.Tons then
        local tom = mods.Tons.GetTom(tone)
        if tom and tom.color then color = tom.color end
    end
    local brick = false
    if color then
        local ok, b = pcall(BrickColor.new, color)
        if ok and b then brick = b end
    end
    CLOTH.brickCache[tone] = brick
    if brick == false then return nil end
    return brick
end

-- Self-contained mirror of CustomizacaoAplicador so the outfit still applies
-- in places that do not replicate Modulos.CustomizacaoCatalogo (matches/FFA).
local function weldAccessoryLocal(ch, handle, attachment)
    local target, att = nil, nil
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") then
            local a = d:FindFirstChild(attachment.Name)
            if a and a:IsA("Attachment") then target = d; att = a; break end
        end
    end
    if not (target and att) then return false end
    handle.CFrame = target.CFrame * att.CFrame * attachment.CFrame:Inverse()
    local w = Instance.new("Weld")
    w.Name = "AccessoryWeld"
    w.Part0 = target
    w.Part1 = handle
    w.C0 = att.CFrame
    w.C1 = attachment.CFrame
    w.Parent = handle
    return true
end

local function applyItemLocal(ch, cat, id, item)
    local asset = resolveItemAsset(cat, id, item)
    if not asset then return false end
    if cat == "Shirt" or cat == "Pant" then
        local cls = (cat == "Shirt") and "Shirt" or "Pants"
        local prop = (cat == "Shirt") and "ShirtTemplate" or "PantsTemplate"
        local obj = ch:FindFirstChildOfClass(cls)
        if not obj then
            obj = Instance.new(cls)
            obj.Name = cls
            obj.Parent = ch
        end
        local ok = pcall(function() obj[prop] = asset[prop] end)
        if not ok then return false end
        obj:SetAttribute("CustomizacaoCategoria", cat)
        obj:SetAttribute("CustomizacaoItemId", id)
        return true
    elseif cat == "Face" then
        if not asset:IsA("Decal") then return false end
        local tex = asset.Texture
        for _, d in ipairs(ch:GetDescendants()) do
            if d:IsA("BasePart") then
                local f = d:FindFirstChild("face")
                if f and f:IsA("Decal") then f.Texture = tex end
            end
        end
        return true
    else
        local okC, clone = pcall(function() return asset:Clone() end)
        if not (okC and clone) then return false end
        clone:SetAttribute("CustomizacaoCategoria", cat)
        clone:SetAttribute("CustomizacaoItemId", id)
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum:AddAccessory(clone) end) end
        if not clone.Parent then clone.Parent = ch end
        local handle = clone:FindFirstChild("Handle")
        if handle and handle:IsA("BasePart")
            and not (handle:FindFirstChildWhichIsA("Weld") or handle:FindFirstChildWhichIsA("Motor6D")) then
            local att = handle:FindFirstChildWhichIsA("Attachment")
            if att then weldAccessoryLocal(ch, handle, att) end
        end
        return true
    end
end

local function applyOutfitLocal(ch, desired)
    local sg = ch:FindFirstChild("Shirt Graphic")
    if sg then sg:Destroy() end
    for _, c in ipairs(ch:GetChildren()) do
        if c:IsA("Accessory") then c:Destroy() end
    end
    local mods = getClothMods()
    local applied = 0
    for _, cat in ipairs(CLOTH.cats) do
        local id = desired[cat]
        if id then
            local item = nil
            if mods and mods.Catalogo then item = mods.Catalogo.GetItem(cat, id) end
            if applyItemLocal(ch, cat, id, item) then applied = applied + 1 end
        end
    end
    return applied
end

local function applyToneLocal(ch, brick)
    local bc = ch:FindFirstChildOfClass("BodyColors")
    if not bc then
        bc = Instance.new("BodyColors")
        bc.Name = "BodyColors"
        bc.Parent = ch
    end
    bc.HeadColor = brick
    bc.TorsoColor = brick
    bc.LeftArmColor = brick
    bc.RightArmColor = brick
    bc.LeftLegColor = brick
    bc.RightLegColor = brick
    for _, d in ipairs(ch:GetDescendants()) do
        if d:IsA("BasePart") and d:GetAttribute("l") ~= nil then
            d.BrickColor = brick
        end
    end
end

local function effectiveVisual(desired)
    local out = {}
    local mods = getClothMods()
    for _, cat in ipairs(CLOTH.cats) do
        local id = desired[cat]
        if id then
            local item = nil
            if mods and mods.Catalogo then item = mods.Catalogo.GetItem(cat, id) end
            if resolveItemAsset(cat, id, item) then out[cat] = id end
        end
    end
    return out
end

local function outfitMatches(ch, desired, tone)
    local mods = getClothMods()
    if not (ch and ch.Parent and mods) then return true end
    for _, pair in ipairs({ { "Shirt", "Shirt" }, { "Pant", "Pants" } }) do
        local cat, cls = pair[1], pair[2]
        local obj = ch:FindFirstChildOfClass(cls)
        local want = desired[cat]
        if want and (not obj or obj:GetAttribute("CustomizacaoItemId") ~= want) then return false end
    end
    local wantAcc, wantCount = {}, 0
    for _, cat in ipairs(CLOTH.accCats) do
        local id = desired[cat]
        if id then
            wantAcc[cat .. ":" .. id] = true
            wantCount = wantCount + 1
        end
    end
    local curCount = 0
    for _, c in ipairs(ch:GetChildren()) do
        if c:IsA("Accessory") then
            curCount = curCount + 1
            local key = tostring(c:GetAttribute("CustomizacaoCategoria")) .. ":" .. tostring(c:GetAttribute("CustomizacaoItemId"))
            if not wantAcc[key] then return false end
        end
    end
    if curCount ~= wantCount then return false end
    local wantFace = desired.Face
    if wantFace then
        local head = ch:FindFirstChild("Head")
        local face = head and head:FindFirstChild("face")
        if not face then return false end
        local tex = faceTextureFor(wantFace)
        if tex and face.Texture ~= tex then return false end
    end
    if tone and tone ~= "" then
        local wantColor = brickForTone(tone)
        if wantColor then
            local bc = ch:FindFirstChildOfClass("BodyColors")
            if not bc then return false end
            if bc.HeadColor ~= wantColor or bc.TorsoColor ~= wantColor
                or bc.LeftLegColor ~= wantColor or bc.RightLegColor ~= wantColor then
                return false
            end
        end
    end
    return true
end

local function applyOutfit(force)
    if not (CFG.Enabled and CFG.UnlockClothes) then return end
    local ch = LP.Character
    if not (ch and ch.Parent) then return end
    local desired = effectiveVisual(sanitizeVisual(CFG.Visual))
    if next(desired) == nil then return end
    if not force and outfitMatches(ch, desired, CFG.SkinTone) then return end
    if STATE.applying then return end
    STATE.applying = true
    local okA, count = pcall(applyOutfitLocal, ch, desired)
    if CFG.SkinTone ~= "" then
        local brick = brickForTone(CFG.SkinTone)
        if brick then pcall(applyToneLocal, ch, brick) end
    end
    STATE.applying = false
    if okA then
        STATE.outfitApplies = (STATE.outfitApplies or 0) + 1
    end
end

local function setCatalogFree(on)
    pcall(function()
        local cm = RS:FindFirstChild("Constants")
        if not cm then return end
        local ok, Constants = pcall(require, cm)
        if ok and type(Constants) == "table" and type(Constants.Customizacao2) == "table" then
            Constants.Customizacao2.TodosItensLivres = on and true or false
            Constants.Customizacao2.MostrarApenasPossuidos = not on
        end
    end)
end

local function fullClothesInventory()
    local mods = getClothMods()
    if not mods then return nil end
    local inv = {}
    for _, c in ipairs(CLOTH.cats) do
        local info = mods.Catalogo.GetCategoriaInfo(c)
        local t = {}
        if info and type(info.data) == "table" then
            for id in pairs(info.data) do t[id] = true end
        end
        inv[c] = t
    end
    return inv
end

local function fireClientEvent(ev, ...)
    if not ev then return false end
    if type(firesignal) == "function" then
        if pcall(firesignal, ev, ...) then return true end
    end
    local okL, list = false, nil
    if type(getconnections) == "function" then okL, list = pcall(getconnections, ev) end
    if okL and type(list) == "table" then
        local any = false
        for _, c in ipairs(list) do
            local f = connFunction(c)
            if f then
                pcall(f, ...)
                any = true
            end
        end
        return any
    end
    return false
end

local function broadcastClothesInventory()
    local r = getClothRemotes()
    local ev = r and r:FindFirstChild("SyncCustomizacaoInventario")
    local inv = fullClothesInventory()
    if ev and inv then return fireClientEvent(ev.OnClientEvent, inv) end
    return false
end

local function emitClothesResponse(ok, action, payload, err)
    local r = getClothRemotes()
    local ev = r and r:FindFirstChild("CustomizacaoResponse")
    if not ev then return end
    STATE.localEmit = true
    fireClientEvent(ev.OnClientEvent, ok, action, payload, err)
    STATE.localEmit = false
end

local function initClothesFromServer()
    local mods = getClothMods()
    local r = getClothRemotes()
    if not (mods and r) then return false end
    local getter = r:FindFirstChild("GetCustomizacaoData")
    if not getter then return false end
    local ok, data = pcall(function() return getter:InvokeServer() end)
    if not (ok and type(data) == "table") then return false end
    local vis = type(data.visual) == "table" and data.visual or {}
    if next(CFG.Visual) ~= nil then
        local clean = sanitizeVisual(CFG.Visual)
        if next(clean) ~= nil then CFG.Visual = clean end
    end
    if next(CFG.Visual) == nil then
        CFG.Visual = sanitizeVisual(vis.atual)
        if type(vis.skinTone) == "string" and vis.skinTone ~= "" then
            CFG.SkinTone = vis.skinTone
        elseif mods.Tons and mods.Tons.GetDefaultId then
            CFG.SkinTone = mods.Tons.GetDefaultId() or "moreno"
        end
        if CFG.SkinTone == "" then CFG.SkinTone = "moreno" end
        save()
    end
    if CFG.SkinTone == "" and mods.Tons and mods.Tons.GetDefaultId then
        CFG.SkinTone = mods.Tons.GetDefaultId() or "moreno"
    end
    CLOTH.ready = true
    if CFG.Enabled and CFG.UnlockClothes then
        setCatalogFree(true)
        broadcastClothesInventory()
        applyOutfit(true)
    end
    return true
end

local function restoreServerOutfit()
    local mods = getClothMods()
    local r = getClothRemotes()
    if not mods then return end
    local function restoreLocal(vis)
        local ch = LP.Character
        if not (ch and ch.Parent) then return end
        STATE.applying = true
        pcall(applyOutfitLocal, ch, {})
        local atual = type(vis.atual) == "table" and vis.atual or {}
        for _, cat in ipairs(CLOTH.cats) do
            local id = atual[cat]
            if type(id) == "string" and id ~= "" then
                local item = mods.Catalogo and mods.Catalogo.GetItem(cat, id) or nil
                applyItemLocal(ch, cat, id, item)
            end
        end
        if type(vis.skinTone) == "string" and vis.skinTone ~= "" then
            local brick = brickForTone(vis.skinTone)
            if brick then pcall(applyToneLocal, ch, brick) end
        end
        STATE.applying = false
    end
    local getter = r and r:FindFirstChild("GetCustomizacaoData")
    if not getter then
        pcall(restoreLocal, {})
        return
    end
    task.spawn(function()
        local ok, data = pcall(function() return getter:InvokeServer() end)
        if not (ok and type(data) == "table") then return end
        local vis = type(data.visual) == "table" and data.visual or {}
        restoreLocal(vis)
    end)
end

local function onClothesToggle(on)
    if on and CFG.Enabled then
        setCatalogFree(true)
        broadcastClothesInventory()
        if CLOTH.ready or next(CFG.Visual) ~= nil then applyOutfit(true) end
        task.spawn(function()
            if not CLOTH.ready then initClothesFromServer() end
        end)
    else
        setCatalogFree(false)
        restoreServerOutfit()
    end
end

local function hookClothesResponse()
    if CLOTH.respHooked then return end
    local r = getClothRemotes()
    if not r then return end
    local ev = r:FindFirstChild("CustomizacaoResponse")
    if not ev then return end
    CLOTH.respHooked = true
    track(ev.OnClientEvent:Connect(function(ok, action, payload, err)
        if STATE.localEmit then return end
        if not ok or type(payload) ~= "table" then return end
        local mods = getClothMods()
        if not mods then return end
        local changed = false
        -- "equipar" responses are intentionally NOT adopted: every item click is
        -- mirrored locally, and server replies can be delayed/cooldown-rejected
        -- and would overwrite an unowned local pick with the old server outfit.
        if (action == "vestir_slot" or action == "resetar")
            and type(payload.atual) == "table" then
            local v = sanitizeVisual(payload.atual)
            if next(v) ~= nil and not sameVisual(v, CFG.Visual) then
                CFG.Visual = v
                changed = true
            end
            if type(payload.skinTone) == "string" and payload.skinTone ~= ""
                and payload.skinTone ~= CFG.SkinTone then
                CFG.SkinTone = payload.skinTone
                changed = true
            end
        elseif action == "tom_de_pele" and type(payload.skinTone) == "string"
            and payload.skinTone ~= "" then
            if payload.skinTone ~= CFG.SkinTone then
                CFG.SkinTone = payload.skinTone
                changed = true
            end
        end
        if changed then
            save()
            STATE.status = "roupa sincronizada (" .. tostring(action) .. ")"
            STATE.Dirty = true
            if CFG.Enabled and CFG.UnlockClothes then
                task.defer(function() applyOutfit(true) end)
            end
        end
    end))
end

-- Shared pick handler for both clothes UIs (legacy CustomizarBoneco2 and the
-- active Fluxo_Gui.Center.Custom_Outfit "CustomOutfitClient" screen).
local function pickClothItem(cat, id)
    if not (STATE.alive and CFG.Enabled and CFG.UnlockClothes) then return end
    local mods = getClothMods()
    if not cat or not id then return end
    local opt
    if mods and mods.Catalogo then
        opt = mods.Catalogo.PodeFicarVazio(cat)
    else
        opt = not CLOTH.required[cat]
    end
    local cur = CFG.Visual[cat]
    if cur == id and not opt then return end
    local newV = copyVisual(CFG.Visual)
    if cur == id and opt then
        newV[cat] = nil
    else
        newV[cat] = id
    end
    local clean = sanitizeVisual(newV)
    if sameVisual(clean, CFG.Visual) then return end
    CFG.Visual = clean
    save()
    applyOutfit(true)
    STATE.status = string.format("roupa %s/%s", cat, tostring(CFG.Visual[cat] or "off"))
    STATE.Dirty = true
    local snapshot = copyVisual(CFG.Visual)
    local tone = CFG.SkinTone
    task.defer(function()
        emitClothesResponse(true, "equipar", { atual = snapshot, skinTone = tone }, nil)
    end)
end

local function applyTonePick(toneId)
    if not (STATE.alive and CFG.Enabled and CFG.UnlockClothes) then return end
    if type(toneId) ~= "string" or toneId == "" then return end
    if CFG.SkinTone == toneId then return end
    CFG.SkinTone = toneId
    save()
    applyOutfit(true)
    STATE.status = "tom de pele " .. toneId
    STATE.Dirty = true
    task.defer(function()
        emitClothesResponse(true, "tom_de_pele", { skinTone = toneId }, nil)
    end)
end

local function onClothItemClicked(frame)
    local id = string.gsub(frame.Name, "^0_", "")
    local cat = CLOTH.idToCat[id]
    if cat then pickClothItem(cat, id) end
end

local function hookItemFrame(frame)
    if not frame or CLOTH.uiHooked[frame] then return end
    local btn = frame:FindFirstChild("Button")
    if not (btn and btn:IsA("GuiButton")) then return end
    CLOTH.uiHooked[frame] = true
    track(btn.Activated:Connect(function()
        pcall(onClothItemClicked, frame)
    end))
end

local function hookToneButton(child)
    if not (child and child:IsA("GuiButton")) or CLOTH.toneHooked[child] then return end
    CLOTH.toneHooked[child] = true
    track(child.Activated:Connect(function()
        local toneId = CLOTH.tones[child.LayoutOrder]
        if toneId then pcall(applyTonePick, toneId) end
    end))
end

-- Fluxo_Gui.Center.Custom_Outfit (CustomOutfitClient): cards are GuiButtons
-- parented to Canvas.Selection.ListItems with Name = item id and attribute
-- CustomOutfitItem=true; tone buttons are named escuro/medio/moreno/claro under
-- Canvas.Skintone.ScrollingFrame. Its own card handler drops unowned clicks
-- (server rejects) so the local pick hook must live here too.
local function hookNewCard(btn)
    if not (btn and btn:IsA("GuiButton")) or CLOTH.uiHooked[btn] then return end
    local id = btn.Name
    local cat = CLOTH.idToCat[id]
    if not cat then return end
    CLOTH.uiHooked[btn] = true
    track(btn.Activated:Connect(function()
        pcall(pickClothItem, cat, id)
    end))
end

local function hookNewToneButton(child)
    if not (child and child:IsA("GuiButton")) or CLOTH.toneHooked[child] then return end
    local toneId = child.Name
    local known = false
    for _, t in ipairs(CLOTH.tones) do
        if t == toneId then known = true; break end
    end
    if not known then return end
    CLOTH.toneHooked[child] = true
    track(child.Activated:Connect(function()
        pcall(applyTonePick, toneId)
    end))
end

local function hookCustomOutfitUI()
    getClothMods()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    local fg = pg and pg:FindFirstChild("Fluxo_Gui")
    local canvas = fg and getPath(fg, "Center.Custom_Outfit.Canvas")
    if not canvas then return end
    local li = getPath(canvas, "Selection.ListItems")
    if li and (CLOTH.newList ~= li or not li.Parent) then
        CLOTH.newList = li
        for _, c in ipairs(li:GetChildren()) do
            if c:IsA("GuiButton") then hookNewCard(c) end
        end
        track(li.ChildAdded:Connect(function(c)
            if c:IsA("GuiButton") then hookNewCard(c) end
        end))
    end
    local tsf = getPath(canvas, "Skintone.ScrollingFrame")
    if tsf and (CLOTH.newToneFrame ~= tsf or not tsf.Parent) then
        CLOTH.newToneFrame = tsf
        for _, c in ipairs(tsf:GetChildren()) do hookNewToneButton(c) end
        track(tsf.ChildAdded:Connect(function(c)
            task.defer(function() hookNewToneButton(c) end)
        end))
    end
end

local function hookCustomizeUI(gui)
    if not gui or CLOTH.gui == gui then return end
    CLOTH.gui = gui
    local sf = getPath(gui, "Items.ScrollingFrame")
    if sf then
        for _, child in ipairs(sf:GetChildren()) do
            if child:IsA("Frame") then task.defer(function() hookItemFrame(child) end) end
        end
        track(sf.ChildAdded:Connect(function(child)
            if not child:IsA("Frame") then return end
            if child:FindFirstChild("Button") then
                hookItemFrame(child)
            else
                task.defer(function()
                    local btn = child:WaitForChild("Button", 1)
                    if btn then hookItemFrame(child) end
                end)
            end
        end))
    end
    local content = getPath(gui, "CorDaPele.Content")
    if content then
        for _, child in ipairs(content:GetChildren()) do hookToneButton(child) end
        track(content.ChildAdded:Connect(function(child)
            task.defer(function() hookToneButton(child) end)
        end))
    end
end

local function watchCustomizeUI()
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    if not pg then return end
    local gui = pg:FindFirstChild("CustomizarBoneco2")
    if gui then hookCustomizeUI(gui) end
    hookCustomOutfitUI()
    track(pg.ChildAdded:Connect(function(c)
        if c.Name == "CustomizarBoneco2" then
            hookCustomizeUI(c)
        elseif c.Name == "Fluxo_Gui" then
            task.defer(function()
                for _ = 1, 6 do
                    if not STATE.alive then return end
                    hookCustomOutfitUI()
                    if CLOTH.newList and CLOTH.newToneFrame then break end
                    task.wait(0.25)
                end
            end)
        end
    end))
end

local function startClothes()
    if CFG.Enabled and CFG.UnlockClothes then pcall(applyOutfit, true) end
    watchCustomizeUI()
    local mods = getClothMods()
    if not mods then return end
    hookClothesResponse()
    local okInit = initClothesFromServer()
    for _ = 1, 6 do
        if CLOTH.ready and okInit then break end
        task.wait(0.8)
        if not CLOTH.ready then okInit = initClothesFromServer() end
    end
    if CFG.Enabled and CFG.UnlockClothes then
        setCatalogFree(true)
        broadcastClothesInventory()
        if CLOTH.ready then applyOutfit(true) end
    end
end

-- ---- Gun shop/preview orientation fix --------------------------------------
-- Glock templates in ZexisShared.GunModels.Glock are stored rotated about
-- (-70 deg pitch) while Fuzil templates are canonical (barrel -Z, up +Y).
-- ArmasShopClient clones Model parts verbatim into the shop cards and the
-- sidebar preview, so every pistol card renders pointing down. Canonicalize the
-- rotated templates locally (rigid rotation of every part: relative transforms
-- inside the template stay identical, so held-tool swap works unchanged) and
-- rotate the already-built shop StaticModels / preview model the same way.
-- Reversible: original CFrames are restored by __YDX_FLUXO_CLEANUP.
local GUNFIX = {
    orig = {},
    origModels = {},
    corrections = {},
    templateSigs = {},
    shopDone = {},
    templatesDone = false,
    attempts = 0,
    lastTry = 0,
    count = 0,
}

local function getGunDataToolName(id)
    local gdMod = getPath(RS, "ZexisShared.Catalogs.GunData")
    if not gdMod then return nil end
    local ok, GD = pcall(require, gdMod)
    if not (ok and type(GD) == "table") then return nil end
    for _, cat in ipairs({ "Pistola", "Fuzil" }) do
        local def = type(GD[cat]) == "table" and GD[cat][id]
        if type(def) == "table" and type(def.ToolName) == "string" then return def.ToolName end
    end
    return nil
end

local function findTemplateNameForCard(cardName)
    local gs = getPath(RS, "ZexisShared.GunModels")
    if gs then
        for _, folder in ipairs(gs:GetChildren()) do
            if folder:FindFirstChild(cardName) then return cardName end
        end
    end
    return getGunDataToolName(cardName)
end

local function previewNeedsFix(model, toolName)
    local sig = GUNFIX.templateSigs[toolName]
    if not sig then return false end
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            for _, entry in ipairs(sig) do
                if entry.name == p.Name and entry.size == p.Size and entry.cf == p.CFrame then
                    return true
                end
            end
        end
    end
    return false
end

local function matchPreviewModelTool(model)
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            for toolName, sig in pairs(GUNFIX.templateSigs) do
                for _, entry in ipairs(sig) do
                    if entry.name == p.Name and entry.size == p.Size and entry.cf == p.CFrame then
                        return toolName
                    end
                end
            end
        end
    end
    return nil
end

local function canonicalizeGunTemplates()
    if GUNFIX.templatesDone then return end
    local gs = getPath(RS, "ZexisShared.GunModels")
    if not gs then return end
    for _, folder in ipairs(gs:GetChildren()) do
        for _, tool in ipairs(folder:GetChildren()) do
            if tool:IsA("Tool") or tool:IsA("Model") then
                local model = tool:FindFirstChild("Model")
                local hc = model and (model:FindFirstChild("HandleClone") or model:FindFirstChild("Handle"))
                if model and hc and hc:IsA("BasePart") then
                    local cur = hc.CFrame
                    local rx, _, rz = cur:ToOrientation()
                    local rotated = math.abs(rx) > 0.052 or math.abs(rz) > 0.052
                    if rotated then
                        local sig = {}
                        for _, d in ipairs(model:GetDescendants()) do
                            if d:IsA("BasePart") and d.Transparency < 1 then
                                table.insert(sig, { name = d.Name, size = d.Size, cf = d.CFrame })
                            end
                        end
                        GUNFIX.templateSigs[tool.Name] = sig
                        local pos = cur.Position
                        local rotOnly = cur - pos
                        local R = rotOnly:Inverse()
                        local delta = CFrame.new(pos) * R * CFrame.new(-pos)
                        GUNFIX.corrections[tool.Name] = { R = R, folder = folder.Name }
                        local function rotPart(p)
                            if p:IsA("BasePart") then
                                if GUNFIX.orig[p] == nil then GUNFIX.orig[p] = p.CFrame end
                                p.CFrame = delta * p.CFrame
                            end
                        end
                        for _, c in ipairs(tool:GetChildren()) do
                            if c:IsA("BasePart") then rotPart(c) end
                        end
                        for _, d in ipairs(model:GetDescendants()) do
                            if d:IsA("BasePart") then rotPart(d) end
                        end
                    end
                end
            end
        end
    end
    GUNFIX.templatesDone = true
    if next(GUNFIX.corrections) ~= nil then
        STATE.status = "armas: previews corrigidos"
        STATE.Dirty = true
    end
end

local function rotatePreviewModel(model, corr)
    if not (model and corr and corr.R) then return end
    local center = model:GetPivot().Position
    local okBB, bb = pcall(function() return model:GetBoundingBox() end)
    if okBB and bb then center = bb.Position end
    local M = CFrame.new(center) * corr.R * CFrame.new(-center)
    local saved = {}
    for _, p in ipairs(model:GetDescendants()) do
        if p:IsA("BasePart") then
            saved[p] = p.CFrame
            p.CFrame = M * p.CFrame
        end
    end
    if next(saved) ~= nil then
        GUNFIX.origModels[model] = saved
        GUNFIX.count = GUNFIX.count + 1
    end
end

local function fixShopGunPreviews()
    canonicalizeGunTemplates()
    if next(GUNFIX.corrections) == nil then return end
    local pg = LP:FindFirstChildOfClass("PlayerGui")
    local shop = pg and getPath(pg, "UI.FramesCentral.Shop")
    if not shop then return end
    for _, d in ipairs(shop:GetDescendants()) do
        if d.Name == "StaticModel" and d:IsA("Model") and not GUNFIX.shopDone[d] then
            GUNFIX.shopDone[d] = true
            local card = d.Parent and d.Parent.Parent and d.Parent.Parent.Parent
            local cardName = card and card.Name or ""
            local toolName = findTemplateNameForCard(cardName)
            local corr = toolName and GUNFIX.corrections[toolName] or nil
            if corr and previewNeedsFix(d, toolName) then
                rotatePreviewModel(d, corr)
            end
        end
    end
    local sbVp = getPath(shop, "Sidebar.Features.ViewportFrame")
    if sbVp then
        for _, c in ipairs(sbVp:GetChildren()) do
            if c:IsA("Model") and not GUNFIX.shopDone[c] then
                GUNFIX.shopDone[c] = true
                local toolName = matchPreviewModelTool(c)
                local corr = toolName and GUNFIX.corrections[toolName] or nil
                if corr then rotatePreviewModel(c, corr) end
            end
        end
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
main.Size = UDim2.fromOffset(320, 190)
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
        if key == "Enabled" then
            if CFG.Enabled then
                applyOnce()
                if CFG.UnlockClothes then onClothesToggle(true) end
            else
                onClothesToggle(false)
            end
        elseif key == "UnlockClothes" then
            onClothesToggle(CFG.UnlockClothes)
        end
    end)
end
makeToggle("UNLOCK ALL", "Enabled", 56)
makeToggle("EQUIP FIX", "AutoEquipFix", 98)
makeToggle("UNLOCK ROUPAS", "UnlockClothes", 140)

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
    local now = os.clock()
    if CFG.Enabled and CFG.UnlockClothes and next(CFG.Visual) ~= nil
        and now - CLOTH.lastPoll >= 0.35 then
        CLOTH.lastPoll = now
        pcall(applyOutfit, false)
    end
    if CFG.Enabled and CFG.UnlockClothes
        and (not (CLOTH.newList and CLOTH.newList.Parent)
            or not (CLOTH.newToneFrame and CLOTH.newToneFrame.Parent))
        and now - CLOTH.lastUiHook >= 0.5 then
        CLOTH.lastUiHook = now
        pcall(hookCustomOutfitUI)
    end
    if GUNFIX.attempts < 10 and (not GUNFIX.templatesDone or GUNFIX.count == 0)
        and now - GUNFIX.lastTry >= 0.8 then
        GUNFIX.lastTry = now
        GUNFIX.attempts = GUNFIX.attempts + 1
        pcall(fixShopGunPreviews)
    end
end))

GENV.__YDX_FLUXO_CLEANUP = function()
    STATE.alive = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    pcall(function() sg:Destroy() end)
    for p, cf in pairs(GUNFIX.orig) do
        pcall(function() p.CFrame = cf end)
    end
    table.clear(GUNFIX.orig)
    for model, saved in pairs(GUNFIX.origModels) do
        for p, cf in pairs(saved) do
            pcall(function() p.CFrame = cf end)
        end
    end
    table.clear(GUNFIX.origModels)
    pcall(setCatalogFree, false)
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
    if STATE.alive and CFG.Enabled and CFG.UnlockClothes then
        pcall(applyOutfit, true)
    end
    task.wait(0.6)
    if STATE.alive and CFG.Enabled and CFG.UnlockClothes
        and LP.Character == ch then
        pcall(applyOutfit, false)
    end
end))

installEquipFix()
installKillEffectFix()
task.defer(applyOnce)
task.defer(applySavedPreset)
task.spawn(function()
    if STATE.alive then pcall(startClothes) end
end)
task.spawn(function()
    if STATE.alive then pcall(fixShopGunPreviews) end
    task.wait(1.0)
    if STATE.alive then pcall(fixShopGunPreviews) end
end)
print("[yDx | Fluxo PVP] unlock + equip + visual/sound/tracer/killfx + roupas + armas armed.")
