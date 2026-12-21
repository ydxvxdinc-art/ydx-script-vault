-- Basketball Duels - Precision Auto Green, Smart Auto Play Bot & Cosmetics/Passes Unlock All
-- PlaceId: 134954408729617 | GameId: 10773229738

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
while not LP do
	Players.PlayerAdded:Wait()
	LP = Players.LocalPlayer
end
local PlayerGui = LP:WaitForChild("PlayerGui", 10)
local Iso = ReplicatedStorage:WaitForChild("Iso", 15)

local Profile = require(Iso:WaitForChild("Profile"))
local Cosmetics = require(Iso:WaitForChild("Cosmetics"))
local Config = require(Iso:WaitForChild("Config"))
local Court = require(Iso:WaitForChild("Court"))
local Abilities = require(Iso:WaitForChild("Abilities"))
local Input = require(Iso:WaitForChild("Input"))
local FX = require(Iso:WaitForChild("FX"))
local Sim = require(Iso:WaitForChild("Sim"))
local Bot = require(Iso:WaitForChild("Bot"))
pcall(function() FX.shown = nil end)

local C_Data
pcall(function()
	local Core = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Core"))
	C_Data = Core.GetController("C_Data")
end)

local GENV = (getgenv and getgenv()) or _G
if GENV.__YDX_BBALL_CLEANUP then
	pcall(GENV.__YDX_BBALL_CLEANUP)
end

local HttpService = game:GetService("HttpService")
local PRESET_FILE = "ydx_bball_preset.json"

local CFG = {
	AutoGreen = true,
	GreenPct = 80, -- 80% = exact Config.FE (0.8)
	AutoPlay = false,
	BotStyle = "SMART PRO", -- "SMART PRO", "3PT HUNTER", "SLASHER"
	BotSmartPass = true,
	BotAbilities = true,
	RageMode = false,
	UnlockCosmetics = true,
	UnlockPasses = true,
	AutoSkipSpin = true,
	GuiVisible = true,
	Minimized = false,
}

local STATE = {
	Running = true,
	LastShotStatus = "Ready",
	ChargeRatio = 0,
	GreensHit = 0,
	ShotsTaken = 0,
	BotAction = "Standby",
	OpeningBag = false,
	Dirty = true,
}

-- Preserve original module table functions across reloads
local ORIG = GENV.__YDX_BBALL_ORIG or {}
GENV.__YDX_BBALL_ORIG = ORIG
if not ORIG.ProfileCall then ORIG.ProfileCall = Profile.call end
if not ORIG.FXMeter then ORIG.FXMeter = FX.meter end
if not ORIG.FXFlash then ORIG.FXFlash = FX.flash end
if not ORIG.FXCourt then ORIG.FXCourt = FX.court end
if not ORIG.SimPredictOwn then ORIG.SimPredictOwn = Sim.predictOwn end
if not ORIG.InputPoll then ORIG.InputPoll = Input.poll end
if not ORIG.CosmeticsResolve then ORIG.CosmeticsResolve = Cosmetics.resolve end

-- Preserve real server backup across reloads
local BACKUP = GENV.__YDX_BBALL_BACKUP
if not BACKUP then
	BACKUP = {
		Owned = nil,
		Passes = nil,
		Gamepasses = nil,
	}
	GENV.__YDX_BBALL_BACKUP = BACKUP
end

local LocalEquipped = {
	ball = nil,
	scorefx = nil,
	anim = nil,
}
local PatchingData = false
local Connections = {}

local function trackConn(c)
	table.insert(Connections, c)
	return c
end

local function savePreset()
	if not writefile then return end
	pcall(function()
		local payload = {
			cosmetics = {
				ball = LocalEquipped.ball,
				scorefx = LocalEquipped.scorefx,
				anim = LocalEquipped.anim,
			},
			cfg = {
				AutoGreen = CFG.AutoGreen,
				GreenPct = CFG.GreenPct,
				AutoPlay = CFG.AutoPlay,
				BotStyle = CFG.BotStyle,
				BotSmartPass = CFG.BotSmartPass,
				BotAbilities = CFG.BotAbilities,
				RageMode = CFG.RageMode,
				UnlockCosmetics = CFG.UnlockCosmetics,
				UnlockPasses = CFG.UnlockPasses,
				AutoSkipSpin = CFG.AutoSkipSpin,
			},
		}
		writefile(PRESET_FILE, HttpService:JSONEncode(payload))
	end)
end

local function loadPreset()
	if not (isfile and readfile) then return end
	local okEx, exists = pcall(isfile, PRESET_FILE)
	if not okEx or not exists then return end
	pcall(function()
		local raw = readfile(PRESET_FILE)
		local decoded = HttpService:JSONDecode(raw)
		if type(decoded) == "table" then
			if type(decoded.cfg) == "table" then
				for k, v in pairs(decoded.cfg) do
					if CFG[k] ~= nil and type(v) == type(CFG[k]) then
						CFG[k] = v
					end
				end
			end
			if type(decoded.cosmetics) == "table" then
				for _, k in ipairs({ "ball", "scorefx", "anim" }) do
					if type(decoded.cosmetics[k]) == "string" then
						LocalEquipped[k] = decoded.cosmetics[k]
					end
				end
			end
		end
	end)
end
loadPreset()

-- =========================================================================
-- UNLOCK ALL (COSMETICS & GAMEPASSES ONLY)
-- =========================================================================
local function safeFireProfileChanged()
	if Profile and Profile.changed and Profile.data then
		PatchingData = true
		pcall(function()
			Profile.changed:Fire(Profile.data)
		end)
		PatchingData = false
	end
end

local function buildRandomPool(kind)
	local ids = {}
	local list = Cosmetics.BY_KIND and Cosmetics.BY_KIND[kind]
	if type(list) == "table" then
		for _, item in ipairs(list) do
			if item and item.id then
				table.insert(ids, item.id)
			end
		end
	else
		for id, item in pairs(Cosmetics.BY_ID or {}) do
			if item and item.kind == kind then
				table.insert(ids, id)
			end
		end
	end
	table.sort(ids)
	return table.concat(ids, ",")
end

local function applyCosmeticAttribute(kind, id)
	if not (Cosmetics.EQUIP_ATTR and Cosmetics.EQUIP_ATTR[kind]) then return end
	local attrName = Cosmetics.EQUIP_ATTR[kind]
	local actualVal = id
	if id == "@random" or id == Cosmetics.RANDOM then
		actualVal = Cosmetics.RANDOM
		local poolAttr = Cosmetics.POOL_ATTR and Cosmetics.POOL_ATTR[kind]
		if poolAttr then
			LP:SetAttribute(poolAttr, buildRandomPool(kind))
		end
	elseif id == "@default" then
		actualVal = (Cosmetics.DEFAULT and Cosmetics.DEFAULT[kind]) or ""
	end
	if actualVal ~= nil then
		LP:SetAttribute(attrName, actualVal)
	end
end

local function syncReplicaData(data)
	if type(data) ~= "table" then return end

	if type(data.cosmetics) ~= "table" then
		data.cosmetics = { owned = {}, equipped = {}, migrated = {} }
	end
	if type(data.cosmetics.owned) ~= "table" then
		data.cosmetics.owned = {}
	end
	if type(data.cosmetics.equipped) ~= "table" then
		data.cosmetics.equipped = {}
	end

	if not BACKUP.Owned then
		BACKUP.Owned = {}
		for k, v in pairs(data.cosmetics.owned) do
			BACKUP.Owned[k] = v
		end
	end

	if CFG.UnlockCosmetics then
		for id, item in pairs(Cosmetics.BY_ID or {}) do
			if type(item) == "table" and (item.kind == "ball" or item.kind == "scorefx" or item.kind == "anim") then
				local cur = tonumber(data.cosmetics.owned[id]) or 0
				if cur < 1 then
					data.cosmetics.owned[id] = 1
				end
			end
		end
		for kind, eqId in pairs(LocalEquipped) do
			if eqId then
				data.cosmetics.equipped[kind] = eqId
				applyCosmeticAttribute(kind, eqId)
			end
		end
	else
		for id, _ in pairs(Cosmetics.BY_ID or {}) do
			data.cosmetics.owned[id] = BACKUP.Owned[id]
		end
	end

	if type(data.passes) ~= "table" then
		data.passes = {}
	end
	if type(data.Gamepasses) ~= "table" then
		data.Gamepasses = {}
	end
	if not BACKUP.Passes then
		BACKUP.Passes = {
			openAll = data.passes.openAll,
			instantSpin = data.passes.instantSpin,
		}
		BACKUP.Gamepasses = {
			OpenAll = data.Gamepasses.OpenAll,
			InstantSpin = data.Gamepasses.InstantSpin,
		}
	end

	if CFG.UnlockPasses then
		data.passes.openAll = true
		data.passes.instantSpin = true
		data.Gamepasses.OpenAll = true
		data.Gamepasses.InstantSpin = true
	else
		data.passes.openAll = BACKUP.Passes.openAll or false
		data.passes.instantSpin = BACKUP.Passes.instantSpin or false
		data.Gamepasses.OpenAll = BACKUP.Gamepasses.OpenAll
		data.Gamepasses.InstantSpin = BACKUP.Gamepasses.InstantSpin
	end
end

local function refreshLockerInstantFlag()
	if not getgc then return end
	pcall(function()
		for _, fn in ipairs(getgc(false)) do
			if type(fn) == "function" then
				local okN, name = pcall(debug.info, fn, "n")
				if okN and name == "checkInstant" then
					task.spawn(fn)
				end
			end
		end
	end)
end

local function patchLiveTablesOnly()
	PatchingData = true
	if C_Data then
		pcall(function()
			local rep = C_Data:GetReplica()
			if rep and type(rep.Data) == "table" then
				syncReplicaData(rep.Data)
			end
		end)
	end
	if type(Profile.data) == "table" then
		syncReplicaData(Profile.data)
	end
	PatchingData = false
end

local function applyAllUnlocks()
	patchLiveTablesOnly()
	safeFireProfileChanged()
	if CFG.UnlockPasses then
		refreshLockerInstantFlag()
	end
end

local function openAllBagPacksClient()
	if STATE.OpeningBag then
		return { ok = false, msg = "Already opening packs..." }
	end
	local data = Profile.data
	local bag = data and data.bag
	if type(bag) ~= "table" then
		return { ok = false, msg = "No packs in your bag!" }
	end
	local queue = {}
	for packId, count in pairs(bag) do
		local n = tonumber(count) or 0
		if n > 0 and Cosmetics.PACKS and Cosmetics.PACKS[packId] then
			for _ = 1, n do
				table.insert(queue, packId)
			end
		end
	end
	if #queue == 0 then
		return { ok = false, msg = "No packs in your bag!" }
	end

	STATE.OpeningBag = true
	local results = {}
	local lastErr = nil
	for _, packId in ipairs(queue) do
		if not STATE.Running then break end
		local okC, res = pcall(ORIG.ProfileCall, "openPack", packId)
		if okC and type(res) == "table" and res.ok then
			table.insert(results, {
				pack = packId,
				item = res.item,
				new = res.new == true,
			})
		elseif okC and type(res) == "table" then
			lastErr = res.msg or "Pack open failed"
		end
		task.wait(0.06)
	end
	STATE.OpeningBag = false

	if #results > 0 then
		return { ok = true, results = results }
	end
	return { ok = false, msg = lastErr or "Couldn't open packs" }
end

Profile.call = function(method, ...)
	local args = table.pack(...)

	if CFG.UnlockPasses and method == "hasInstantSpin" then
		return { ok = true, owned = true }
	end

	if CFG.UnlockPasses and method == "openAll" then
		local okR, realRes = pcall(ORIG.ProfileCall, method, table.unpack(args, 1, args.n))
		if okR and type(realRes) == "table" and realRes.ok then
			return realRes
		end
		return openAllBagPacksClient()
	end

	if CFG.UnlockCosmetics and method == "equipCosmetic" then
		local kind = args[1]
		local rawId = args[2]
		local resolvedStored = rawId
		if rawId == "@random" then
			resolvedStored = Cosmetics.RANDOM
		elseif rawId == "@default" and kind == "scorefx" then
			resolvedStored = ""
		end
		if type(kind) == "string" and (kind == "ball" or kind == "scorefx" or kind == "anim") then
			LocalEquipped[kind] = resolvedStored
			savePreset()
			STATE.Dirty = true
		end
		local okR, realRes = pcall(ORIG.ProfileCall, method, table.unpack(args, 1, args.n))
		if okR and type(realRes) == "table" and realRes.ok then
			applyCosmeticAttribute(kind, rawId)
			if type(realRes.profile) == "table" then
				syncReplicaData(realRes.profile)
			end
			patchLiveTablesOnly()
			safeFireProfileChanged()
			return realRes
		end
		if type(kind) == "string" and (kind == "ball" or kind == "scorefx" or kind == "anim") then
			patchLiveTablesOnly()
			if type(Profile.data) == "table" and type(Profile.data.cosmetics) == "table" then
				Profile.data.cosmetics.equipped[kind] = resolvedStored
			end
			applyCosmeticAttribute(kind, rawId)
			safeFireProfileChanged()
			return { ok = true, profile = Profile.data }
		end
	end

	local res = ORIG.ProfileCall(method, table.unpack(args, 1, args.n))
	if type(res) == "table" and res.profile then
		syncReplicaData(res.profile)
		patchLiveTablesOnly()
		safeFireProfileChanged()
	end
	return res
end

Cosmetics.resolve = function(plr, kind, round)
	local isLocalPlr = (plr == LP) or (typeof(plr) == "Instance" and plr:IsA("Player") and plr.UserId == LP.UserId)
	if CFG.UnlockCosmetics and isLocalPlr and LocalEquipped[kind] ~= nil then
		local eq = LocalEquipped[kind]
		if eq == "" then
			return Cosmetics.DEFAULT and Cosmetics.DEFAULT[kind] or ""
		elseif eq == Cosmetics.RANDOM then
			local list = Cosmetics.BY_KIND and Cosmetics.BY_KIND[kind]
			if type(list) == "table" and #list > 0 then
				if round and round > 0 then
					local idx = ((round * 7919 + #list) % #list) + 1
					return list[idx].id
				end
				return list[math.random(1, #list)].id
			end
		else
			return eq
		end
	end
	return ORIG.CosmeticsResolve(plr, kind, round)
end

local function enforceSavedCosmetics(pulseAnim)
	if not (STATE.Running and CFG.UnlockCosmetics) then return end
	for kind, eqId in pairs(LocalEquipped) do
		if eqId ~= nil then
			applyCosmeticAttribute(kind, eqId == Cosmetics.RANDOM and "@random" or (eqId == "" and "@default" or eqId))
		end
	end
	if pulseAnim and LocalEquipped.anim ~= nil then
		local curPool = LP:GetAttribute("AnimPool") or ""
		LP:SetAttribute("AnimPool", curPool .. " ")
		task.defer(function()
			if STATE.Running then
				LP:SetAttribute("AnimPool", curPool)
			end
		end)
	end
end

for kind, attrName in pairs(Cosmetics.EQUIP_ATTR or {}) do
	trackConn(LP:GetAttributeChangedSignal(attrName):Connect(function()
		if not STATE.Running or not CFG.UnlockCosmetics then return end
		local eq = LocalEquipped[kind]
		if eq ~= nil then
			local cur = LP:GetAttribute(attrName)
			local targetAttr = (eq == "" and (Cosmetics.DEFAULT and Cosmetics.DEFAULT[kind] or "")) or eq
			if cur ~= targetAttr then
				task.defer(function()
					if STATE.Running and CFG.UnlockCosmetics and LocalEquipped[kind] == eq then
						applyCosmeticAttribute(kind, eq == Cosmetics.RANDOM and "@random" or (eq == "" and "@default" or eq))
					end
				end)
			end
		end
	end))
end

for _, matchAttr in ipairs({ "InMatch", "MatchId" }) do
	trackConn(LP:GetAttributeChangedSignal(matchAttr):Connect(function()
		if not (STATE.Running and CFG.UnlockCosmetics) then return end
		enforceSavedCosmetics(true)
		task.delay(0.15, function() enforceSavedCosmetics(true) end)
		task.delay(0.65, function() enforceSavedCosmetics(true) end)
	end))
end

trackConn(Profile.changed.Event:Connect(function(newData)
	if PatchingData or not STATE.Running then return end
	if CFG.UnlockCosmetics or CFG.UnlockPasses then
		PatchingData = true
		if type(newData) == "table" then
			syncReplicaData(newData)
		end
		PatchingData = false
		patchLiveTablesOnly()
	end
end))

local IsoLocker = PlayerGui and PlayerGui:FindFirstChild("IsoLocker")
if IsoLocker then
	trackConn(IsoLocker:GetAttributeChangedSignal("Rolling"):Connect(function()
		if not (STATE.Running and CFG.UnlockPasses and CFG.AutoSkipSpin) then return end
		if IsoLocker:GetAttribute("Rolling") == true then
			task.delay(0.05, function()
				if not (STATE.Running and CFG.UnlockPasses and CFG.AutoSkipSpin) then return end
				local root = IsoLocker:FindFirstChild("Root")
				local skipBtn = root and root:FindFirstChild("Skip")
				if skipBtn and skipBtn.Visible and firesignal then
					pcall(firesignal, skipBtn.Activated)
				end
			end)
		end
	end))
end

-- =========================================================================
-- LIVE MATCH STATE TRACKING + PRECISION AUTO GREEN + SMART BOT ENGINE
-- =========================================================================
local LiveSim = nil
local LiveSimAt = 0
local LiveOwn = nil
local LiveOwnAt = 0
local MyIdx = 1
local MyTeam = 1

-- Auto Green tracking (100% deduplicated + true OwnGather fill)
local ShotAutoReleased = false
local LastAutoReleaseAt = 0
local LastM = 0
local PendingExactHeld = nil
local PendingExactAt = 0
local BotQueuedHoldEnd = false
local LastFlashCountAt = 0
-- Input.touchUp stamps holdEnd with the real wall-clock hold, which lands ~6ms
-- after the green window. Compensate the injected held value, not the UI label.
local RELEASE_COMP = 0.004

-- Smart Bot memory
local BotMem = {
	lastMoveAt = 0,
	lastCrossAt = 0,
	lastStepAt = 0,
	lastDriveAt = 0,
	lastSpinAt = 0,
	lastFakeAt = 0,
	lastSlideAt = 0,
	lastJumpAt = 0,
	lastTapAt = 0,
	lastPassAt = 0,
	lastCheckPassAt = 0,
	lastShootAt = 0,
	lastAbilityAt = 0,
	spotAt = 0,
	spot = nil,
	cutUntil = 0,
	crossSide = 1,
	bagStep = 1,
	bagNextAt = 0,
	bagNext = nil,
	lungeUntil = 0,
	lungeX = 0,
	lungeY = 0,
	hadBall = false,
	caughtAt = 0,
	holdFor = 1.05,
	gotFrom = nil,
	botHolding = false,
	holdStartAt = 0,
}

-- Rage Mode: super-block closeout driven only by simulated player input.
-- Config/table values are backed up and restored; no remote or packet is touched.
local RAGE = {
	lastJumpAt = 0, blockUntil = 0, targetIdx = nil, lastAnkle = 0,
	fakeUntil = 0, sawGather = false, sawFake = false, jumpQueued = false,
}
local RAGE_CFG_BACKUP = nil
local RAGE_PLAY_KEYS = {
	"bRad", "bFull", "dReach", "blockMax",
	"blockReact", "blockLate", "blockLate2", "handBlockLead",
	"speed", "accel", "ankleTime", "jGround", "jAir", "jHeight", "dHang", "dJump",
}
local RAGE_PLAY_VALUES = {
	bRad = 22, bFull = 18, dReach = 40,
	blockMax = 1, blockReact = 0, blockLate = 1, blockLate2 = 4,
	handBlockLead = 4, speed = 4.2, accel = 48, ankleTime = 0,
	jGround = 0.02, jAir = 0.02, jHeight = 9, dHang = 1.4, dJump = 12,
}
local function setRageHitbox(on)
	if on then
		if not RAGE_CFG_BACKUP and type(Config.play) == "table" then
			RAGE_CFG_BACKUP = {}
			for _, k in ipairs(RAGE_PLAY_KEYS) do RAGE_CFG_BACKUP[k] = Config.play[k] end
			for _, k in ipairs(RAGE_PLAY_KEYS) do Config.play[k] = RAGE_PLAY_VALUES[k] end
		end
	elseif RAGE_CFG_BACKUP then
		for _, k in ipairs(RAGE_PLAY_KEYS) do Config.play[k] = RAGE_CFG_BACKUP[k] end
		RAGE_CFG_BACKUP = nil
	end
end

-- Inject max defensive modifiers into the local sim player. blockQuality in
-- Sim.lua reads mods.blocks / mods.block / mods.defense / mods.chase directly.
local function applyRageMods(me)
	if type(me) ~= "table" then return end
	if type(me.mods) ~= "table" then me.mods = {} end
	me.mods.blocks = 1
	me.mods.block = 1
	me.mods.defense = 1
	me.mods.chase = 1
	me.mods.reach = 1
	me.mods.assist = 1
	me.mods.stagger = 0
	me.mods.ankle = 0
	me.mods.speed = 2
	me.stumble = 0
	me.ankleT = nil
	me.fall = false
	if type(me.buff) == "table" then me.buff.ankle = nil end
end

local OFFBALL_SPOTS = {
	{ 25, 31 },
	{ 7.5, 25.5 },
	{ 42.5, 25.5 },
	{ 14.5, 29.0 },
	{ 35.5, 29.0 },
	{ 2.0, 11.5 },
	{ 48.0, 11.5 },
}

local function len2(dx, dy)
	return math.sqrt(dx * dx + dy * dy)
end

local function findMyPlayer(s)
	if LiveOwn and (os.clock() - LiveOwnAt) < 0.25 then
		if type(s) == "table" and type(s.players) == "table" and LiveOwn.idx and s.players[LiveOwn.idx] then
			return s.players[LiveOwn.idx]
		end
		return LiveOwn
	end
	if type(s) ~= "table" or type(s.players) ~= "table" then return nil end
	if MyIdx then
		if s.players[MyIdx] and s.players[MyIdx].idx == MyIdx then
			return s.players[MyIdx]
		end
		for _, p in ipairs(s.players) do
			if p.idx == MyIdx then return p end
		end
	end
	return s.players[MyIdx] or s.players[MyTeam] or s.players[1]
end

local function getTeamRosters(s, me)
	local mates, opps = {}, {}
	if not (s and s.players and me) then return mates, opps end
	for _, p in ipairs(s.players) do
		if p and not p.out and p ~= me then
			if p.team == me.team then
				table.insert(mates, p)
			else
				table.insert(opps, p)
			end
		end
	end
	return mates, opps
end

local function pointToSegDist(px, py, ax, ay, bx, by)
	local abx, aby = bx - ax, by - ay
	local ab2 = abx * abx + aby * aby
	if ab2 < 1e-6 then
		return len2(px - ax, py - ay), 0
	end
	local t = math.clamp(((px - ax) * abx + (py - ay) * aby) / ab2, 0, 1)
	local cx, cy = ax + abx * t, ay + aby * t
	return len2(px - cx, py - cy), t
end

local function nearestOpponent(s, me, opps)
	if not (s and me) then return nil, 999 end
	local list = opps
	if not list then
		if not s.players then return nil, 999 end
		list = {}
		for _, p in ipairs(s.players) do
			if p ~= me and not p.out and p.team ~= me.team then
				table.insert(list, p)
			end
		end
	end
	local best, bestD = nil, 999
	for _, p in ipairs(list) do
		if p ~= me and not p.out and p.team ~= me.team then
			local d = len2((p.x or 0) - (me.x or 0), (p.y or 0) - (me.y or 0))
			if d < bestD then
				best = p
				bestD = d
			end
		end
	end
	return best, bestD
end

local function isOppBetweenHoop(me, opp)
	if not (me and opp) then return false end
	local hx, hy = Config.HOOP.x - me.x, Config.HOOP.y - me.y
	local ux, uy = Court.unit(hx, hy)
	local ox, oy = opp.x - me.x, opp.y - me.y
	local dot = ox * ux + oy * uy
	local perp = math.abs(ox * (-uy) + oy * ux)
	return dot > 0.5 and dot < len2(hx, hy) + 1.5 and perp < 3.6
end

-- Evaluates shot contest from ALL active opponents using Sim.greenWindow cone math
local function evalShotContest(s, shooter, opps)
	local HOOP = Config.HOOP
	local contestFt = (Config.play and Config.play.contestFt) or 8
	local uxH, uyH = Court.unit(HOOP.x - shooter.x, HOOP.y - shooter.y)
	local maxContest = 0
	local minDist = 999
	local frontOpp, frontDist = nil, 999
	local nearCount = 0
	local totalThreat = 0

	for _, opp in ipairs(opps) do
		if opp and not opp.out then
			local dx, dy = (opp.x or 0) - shooter.x, (opp.y or 0) - shooter.y
			local d = len2(dx, dy)
			if d < minDist then minDist = d end
			if d < 6.8 and not opp.fall then nearCount = nearCount + 1 end

			local raw = math.clamp((contestFt - d) / 5, 0, 1)
			local uxO, uyO = Court.unit(dx, dy)
			local dot = uxH * uxO + uyH * uyO
			local align = math.clamp(0.35 + 0.65 * dot, 0, 1)
			local c = raw * align
			if (opp.z or 0) > 0.45 then
				c = c + 0.25
			end
			if opp.fall or (opp.stumble or 0) > 0.12 then
				c = c * 0.25
			end
			if c > maxContest then maxContest = c end
			totalThreat = totalThreat + c * 0.35
			if dot > 0.05 and d < frontDist and not opp.fall then
				frontDist = d
				frontOpp = opp
			end
		end
	end
	return maxContest, nearCount, minDist, frontOpp, frontDist, totalThreat
end

-- Checks driving lane obstruction and rim-protecting help defenders across ALL enemies
local function checkDriveLane(me, opps)
	local HOOP = Config.HOOP
	local dHoop = Court.distHoop(me.x, me.y)
	local ux, uy = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
	local laneMinDist = 999
	local rimCampers = 0
	local blocker = nil

	for _, opp in ipairs(opps) do
		if opp and not opp.out and not opp.fall and (opp.stumble or 0) <= 0.12 then
			local dSeg, t = pointToSegDist(opp.x, opp.y, me.x, me.y, HOOP.x, HOOP.y)
			if t > 0.05 and t < 0.98 and dSeg < laneMinDist then
				laneMinDist = dSeg
				if dSeg < 3.6 then blocker = opp end
			end
			local dOppHoop = Court.distHoop(opp.x, opp.y)
			if dOppHoop < 8.5 and dOppHoop <= dHoop + 1.0 then
				rimCampers = rimCampers + 1
			end
		end
	end
	return laneMinDist, rimCampers, blocker
end

-- Checks pass-lane interception risk from ALL active opponents between passer and receiver
local function getPassLaneSafety(passer, receiver, opps)
	local minLaneDist = 999
	for _, opp in ipairs(opps) do
		if opp and not opp.out and not opp.fall then
			local dSeg, t = pointToSegDist(opp.x, opp.y, passer.x, passer.y, receiver.x, receiver.y)
			if t > 0.08 and t < 0.95 and dSeg < minLaneDist then
				minLaneDist = dSeg
			end
		end
	end
	return minLaneDist
end

local function pickOpenTeammate(s, me, mates, opps, holdElapsed)
	if not (s and s.players and me) then return nil, -999, false end
	if not mates then
		mates, opps = getTeamRosters(s, me)
	end
	if #mates == 0 then return nil, -999, false end

	local heldTime = holdElapsed or 2.0
	local myContest, myNear, myDefD = evalShotContest(s, me, opps)
	local _, rimCampers = checkDriveLane(me, opps)
	local maxRange = ((Config.play and Config.play.range) or 30) - 1.8
	local oopCfg = (Config.play and Config.play.oop) or Config.oop
	local oopMinDist = (type(oopCfg) == "table" and oopCfg.minDist) or 8
	local best, bestScore, bestIsOop = nil, -999, false

	for _, p in ipairs(mates) do
		if not p.fall and (p.stumble or 0) <= 0.15 then
			local mContest, _, mDefD = evalShotContest(s, p, opps)
			local laneDist = getPassLaneSafety(me, p, opps)
			local dHoop = Court.distHoop(p.x or 25, p.y or 25)
			local dPass = len2((p.x or 0) - me.x, (p.y or 0) - me.y)
			local mIs3 = Court.isThree(p.x, p.y)

			local canOop = (oopCfg ~= nil)
				and (not s.needClear)
				and (p.y or 0) >= Config.HOOP.y - 1.25
				and dHoop <= 7.0
				and math.abs((p.x or 25) - Config.HOOP.x) <= 8.0
				and dPass >= oopMinDist
				and mContest < 0.45

			-- Reject risky pass lanes unless high-arc alley-oop
			if (laneDist >= 3.0 and dPass >= 4.0) or canOop then
				local justFromMate = (BotMem.gotFrom ~= nil and p.idx == BotMem.gotFrom and heldTime < 1.55)
				local sc = mDefD * 1.15 - mContest * 14.0 + math.min(laneDist, 8) * 0.55
				if mIs3 and dHoop <= maxRange and mContest < 0.28 then
					sc = sc + 5.5
				elseif dHoop <= 8.5 and mContest < 0.35 then
					sc = sc + 4.5
				elseif dHoop > maxRange then
					sc = sc - 6.0
				end
				if s.needClear and (not mIs3 or dHoop < 24.5) then
					sc = sc - 8.0
				end
				if canOop then
					sc = sc + 8.5
				end
				if justFromMate then
					sc = sc - 12.0
				end

				local heldEnough = heldTime >= (BotMem.holdFor or 1.05)
				local shouldPass = canOop
					or (myNear >= 2 and mContest < myContest - 0.12 and laneDist >= 2.9)
					or (myContest >= 0.58 and mContest < 0.30 and laneDist >= 3.0)
					or (heldEnough and not justFromMate and rimCampers > 0 and mIs3 and mContest < 0.24 and laneDist >= 3.1)
					or (heldEnough and not justFromMate and mContest < 0.20 and mDefD > 6.8 and mDefD > myDefD + 3.2 and dHoop <= maxRange and laneDist >= 3.1)

				if shouldPass and sc > bestScore then
					bestScore = sc
					best = p
					bestIsOop = canOop
				end
			end
		end
	end
	return best, bestScore, bestIsOop
end

-- Evaluates 8 court escape directions against ALL opponents, teammates & bounds
local function bestIsoDir(me, opps, mates, wantToHoopWeight)
	local HOOP = Config.HOOP
	local hx, hy = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
	local rx, ry = -hy, hx
	local dirs = {
		{ hx, hy },
		{ -hx, -hy },
		{ rx, ry },
		{ -rx, -ry },
		{ Court.unit(hx * 0.78 + rx * 0.62, hy * 0.78 + ry * 0.62) },
		{ Court.unit(hx * 0.78 - rx * 0.62, hy * 0.78 - ry * 0.62) },
		{ Court.unit(-hx * 0.70 + rx * 0.70, -hy * 0.70 + ry * 0.70) },
		{ Court.unit(-hx * 0.70 - rx * 0.70, -hy * 0.70 - ry * 0.70) },
	}
	local bestUx, bestUy = rx, ry
	local bestScore = -999
	for _, d in ipairs(dirs) do
		local ux, uy = d[1], d[2]
		local nx, ny = me.x + ux * 3.8, me.y + uy * 3.8
		local sc = (ux * hx + uy * hy) * (wantToHoopWeight or 1.0)
		-- Keep cleanly inside court boundaries
		if nx < 4.5 or nx > 45.5 or ny < 3.5 or ny > 46.0 then
			sc = sc - 18
		end
		-- Maximize distance from nearest standing enemy after step
		local minOppD = 999
		for _, opp in ipairs(opps) do
			if opp and not opp.out and not opp.fall then
				local od = len2(opp.x - nx, opp.y - ny)
				if od < minOppD then minOppD = od end
				if od < 4.5 then sc = sc - (4.5 - od) * 2.2 end
			end
		end
		sc = sc + math.min(minOppD, 11) * 1.4
		-- Avoid running into teammate spacing
		for _, mate in ipairs(mates or {}) do
			if len2(mate.x - nx, mate.y - ny) < 5.5 then
				sc = sc - 4.0
			end
		end
		if sc > bestScore then
			bestScore = sc
			bestUx, bestUy = ux, uy
		end
	end
	local sideDot = bestUx * rx + bestUy * ry
	return bestUx, bestUy, (sideDot >= 0 and 1 or -1)
end

local function triggerBotAbility(s, me, opp, role, ctx, actions)
	if not (CFG.BotAbilities and me and me.abil) then return end
	local now = os.clock()
	if now - BotMem.lastAbilityAt < 0.75 then return end
	local dOpp = opp and len2((opp.x or 0) - (me.x or 0), (opp.y or 0) - (me.y or 0)) or 99
	local dHoop = Court.distHoop(me.x or 25, me.y or 25)
	for slot, ab in ipairs(me.abil) do
		if type(ab) == "table" and (ab.cd or 1) <= 0 and ab.id then
			local id = ab.id
			local info = Abilities.BY_ID and Abilities.BY_ID[id]
			if info then
				local okUse = false
				if role == "offense" and (info.kind == "offense" or info.kind == "any") then
					if id == "deadeye" or id == "the_zone" or id == "hot_hand" or id == "steady_hands" then
						okUse = (ctx == "preShot")
					elseif id == "box_out" then
						okUse = (ctx == "preShot" and s and s.players and #s.players > 2)
					elseif id == "phase_step" or id == "sky_walk" then
						okUse = (ctx == "drive" and dHoop < 18)
					elseif id == "ankle_taker" then
						okUse = (dOpp < 5.6 and ctx ~= "preShot")
					elseif id == "glitch_step" or id == "quick_feet" or id == "afterburner" then
						okUse = (ctx == "create" or (ctx == "drive" and dOpp < 7.5))
					end
				elseif role == "defense" and (info.kind == "defense" or info.kind == "any") then
					if id == "rim_protector" then
						okUse = (ctx == "contest" or dHoop < 14.5)
					elseif id == "lock_on" then
						okUse = (dOpp < 9.5)
					elseif id == "glitch_step" or id == "quick_feet" or id == "afterburner" then
						okUse = (ctx == "closeout" or ctx == "loose" or dOpp > 5.8)
					end
				end
				if okUse then
					table.insert(actions, { t = "ability", slot = slot })
					BotMem.lastAbilityAt = now
					return
				end
			end
		end
	end
end

local function computeBotFrame(s)
	local out = { mx = 0, my = 0, actions = {} }
	if type(s) ~= "table" then
		STATE.BotAction = "No Match"
		return out
	end

	local me = findMyPlayer(s)
	if not me then
		STATE.BotAction = "Waiting..."
		return out
	end

	local now = os.clock()

	if CFG.RageMode then
		applyRageMods(me)
		-- Edge-detect the shooter's gather and fake like the game's own Bot does.
		local shooterNow = nil
		local fakeNow = false
		if type(s.players) == "table" then
			for _, op in ipairs(s.players) do
				if op and op ~= me and op.team ~= me.team then
					if op.gather then shooterNow = op end
					if (tonumber(op.fake) or 0) > 0 or (op.move and op.move.v == "hesi") then fakeNow = true end
				end
			end
		end
		if fakeNow and not RAGE.sawFake then
			RAGE.fakeUntil = now + 0.55
			RAGE.sawGather = false
			RAGE.jumpQueued = false
		end
		RAGE.sawFake = fakeNow
		RAGE.sawGather = shooterNow ~= nil
	end

	local ball = s.ball
	local HOOP = Config.HOOP
	local holder = nil
	if Sim.holder then
		local okH, h = pcall(Sim.holder, s)
		if okH then holder = h end
	elseif ball and ball.state == "held" and ball.owner and s.players then
		holder = s.players[ball.owner]
	end

	local isMyBall = (holder == me) or (holder and me.idx and holder.idx == me.idx)
		or (ball and ball.state == "held" and ((MyIdx and ball.owner == MyIdx) or (me.idx and ball.owner == me.idx)))

	-- RAGE ANTI-ANKLE: clear break state before the normal fall/stumble early-return,
	-- then counter-slide into the breaking opponent so the defender stays upright.
	if CFG.RageMode then
		local broke = (tonumber(me.stumble) or 0) > 0 or me.fall == true
		if broke then
			me.stumble = 0
			me.fall = false
			if type(me.move) == "table" then me.move = nil end
			if type(me.pend) == "table" then me.pend = nil end
			local _, oppsNow = getTeamRosters(s, me)
			for _, op in ipairs(oppsNow) do
				if not op.out and len2((op.x or 0) - me.x, (op.y or 0) - me.y) <= 7 then
					local ux, uy = Court.unit((op.x or 25) - me.x, (op.y or 25) - me.y)
					table.insert(out.actions, { t = "slide", dx = ux, dy = uy })
					break
				end
			end
			STATE.BotAction = "RAGE: ANTI-ANKLE"
			return out
		end
		local _, oppsNow = getTeamRosters(s, me)
		for _, op in ipairs(oppsNow) do
			local breaking = (op.move and (op.move.m == "cross" or op.move.m == "spin")) or (op.bag and op.bag.v)
			if not op.out and breaking and len2((op.x or 0) - me.x, (op.y or 0) - me.y) <= 6
				and (now - (RAGE.lastAnkle or 0)) > 0.45 then
				local ux, uy = Court.unit((op.x or 25) - me.x, (op.y or 25) - me.y)
				table.insert(out.actions, { t = "slide", dx = ux, dy = uy })
				RAGE.lastAnkle = now
				STATE.BotAction = "RAGE: ANTI-ANKLE HOLD"
				break
			end
		end
	end

	if isMyBall then
		if not BotMem.hadBall then
			BotMem.hadBall = true
			BotMem.caughtAt = now
			BotMem.holdFor = 1.05 + math.random() * 0.45
			BotMem.gotFrom = (type(s.assist) == "table" and s.assist.from) or nil
		end
	else
		BotMem.hadBall = false
		BotMem.bagNext = nil
	end

	-- 0. CHECK BALL: pre-queue open pass, position off-ball, or set lockdown defense before live frame 1
	if s.phase ~= "live" then
		BotMem.botHolding = false
		BotMem.lungeUntil = 0
		if s.phase == "check" then
			local mates, opps = getTeamRosters(s, me)
			if holder == me then
				if CFG.BotSmartPass and #mates > 0 and now - BotMem.lastCheckPassAt > 0.75 then
					local openMate = pickOpenTeammate(s, me, mates, opps)
					if openMate then
						table.insert(out.actions, { t = "pass", to = openMate.idx })
						BotMem.lastCheckPassAt = now
						STATE.BotAction = "CHECK: Pre-Queue Pass"
						return out
					end
				end
			elseif holder and holder.team == me.team and #mates > 0 then
				-- Move smoothly toward best 3PT wing/corner spot during check
				local sp = OFFBALL_SPOTS[1]
				for _, cand in ipairs(OFFBALL_SPOTS) do
					if len2(cand[1] - holder.x, cand[2] - holder.y) >= 12 then
						sp = cand
						break
					end
				end
				local dx, dy = sp[1] - me.x, sp[2] - me.y
				if len2(dx, dy) > 1.0 then
					local ux, uy = Court.unit(dx, dy)
					out.mx, out.my = ux, uy
				end
			elseif holder and holder.team ~= me.team then
				local target = (Sim.manOf and Sim.manOf(s, me)) or holder
				if target and not target.out then
					local uxH, uyH = Court.unit(HOOP.x - target.x, HOOP.y - target.y)
					local gx, gy = target.x + uxH * 2.0, target.y + uyH * 2.0
					local dx, dy = gx - me.x, gy - me.y
					if len2(dx, dy) > 0.4 then
						out.mx, out.my = Court.unit(dx, dy)
					end
				end
			end
			STATE.BotAction = "Check Ball (Ready)"
		elseif s.phase == "dead" then
			STATE.BotAction = "Dead Ball"
		else
			STATE.BotAction = "Lobby / Wait"
		end
		return out
	end

	if me.fall or (me.stumble or 0) > 0.2 then
		STATE.BotAction = "Recovering..."
		return out
	end

	-- 1. Pass in air (Alley-Oop catch jump!), Shot Chase-Down Block, and Loose Ball Recovery
	local looseBlocked = false
	if ball and ball.state == "loose" then
		local resv = ball.reserved or 0
		if (resv ~= 0 and resv ~= me.team) or (ball.defl and (ball.defl.lock or 0) > 0 and me.team == ball.defl.from) then
			looseBlocked = true
		end
	end

	if not holder and ball and not looseBlocked and (ball.state == "loose" or ball.state == "shot" or ball.state == "pass") then
		-- Catch Alley-Oop lob cleanly via jump inside Sim.oopJump window
		if ball.state == "pass" and ball.pass and ball.pass.to == (me.idx or MyIdx) then
			local p = ball.pass
			local tx = p.x1 or HOOP.x
			local ty = p.y1 or (HOOP.y + 2.5)
			local dx, dy = tx - me.x, ty - me.y
			if len2(dx, dy) > 0.4 then
				out.mx, out.my = Court.unit(dx, dy)
			end
			if p.lob and (p.dur or 0) > 0 then
				local rem = p.dur - (p.t or 0)
				if rem <= 0.16 or (p.t or 0) / p.dur >= 0.72 then
					if now - BotMem.lastJumpAt > 0.55 then
						table.insert(out.actions, { t = "jump" })
						BotMem.lastJumpAt = now
					end
					STATE.BotAction = "OOP: Catch & Slam!"
					return out
				end
				STATE.BotAction = "OOP: Tracking Lob"
				return out
			end
			STATE.BotAction = "Receiving Pass"
			return out
		end

		-- Closeout & vertical contest on just-released opponent shot (never fly sideways!)
		if ball.state == "shot" and ball.shot and (ball.shot.t or 1) < 0.28 and not ball.shot.oop then
			local shooter = s.players and s.players[ball.shot.pi or ball.shot.shooter]
			if shooter and shooter.team ~= me.team and not shooter.out then
				local distSh = len2(shooter.x - me.x, shooter.y - me.y)
				if distSh <= 7.8 then
					local uxS, uyS = Court.unit(HOOP.x - shooter.x, HOOP.y - shooter.y)
					local bx, by = shooter.x + uxS * 0.80, shooter.y + uyS * 0.80
					local distB = len2(bx - me.x, by - me.y)
					local meAir = (me.jumpT or -1) >= 0 or (me.z or 0) > 0.25 or (now - BotMem.lastJumpAt) < 0.48
					if meAir then
						-- While airborne on block attempt: brake horizontal inertia so we don't fly past shooter
						if distB > 2.6 then
							local ux, uy = Court.unit(bx - me.x, by - me.y)
							out.mx, out.my = ux * 0.35, uy * 0.35
						else
							out.mx, out.my = 0, 0
						end
					elseif distB > 0.45 and distSh > 2.5 then
						local ux, uy = Court.unit(bx - me.x, by - me.y)
						out.mx, out.my = ux, uy
					else
						out.mx, out.my = 0, 0
					end
					triggerBotAbility(s, me, shooter, "defense", "contest", out.actions)
					if (me.jumpT or -1) < 0 and (me.z or 0) <= 0.25 and (me.stumble or 0) <= 0.1 and now - BotMem.lastJumpAt > 0.55 then
						out.mx, out.my = 0, 0
						table.insert(out.actions, { t = "jump" })
						BotMem.lastJumpAt = now
					end
					STATE.BotAction = "DEF: Shot Contest!"
					return out
				end
			end
		end

		local tx = (ball.x or HOOP.x) + (ball.vx or 0) * 0.14
		local ty = (ball.y or HOOP.y + 8) + (ball.vy or 0) * 0.14
		local dx, dy = tx - me.x, ty - me.y
		local d = len2(dx, dy)
		if d > 0.25 then
			local ux, uy = Court.unit(dx, dy)
			out.mx, out.my = ux, uy
		end
		if ball.state == "loose" and (ball.z or 0) < 5.0 then
			local _, opps = getTeamRosters(s, me)
			local enemyNearBall = 999
			for _, op in ipairs(opps) do
				local ed = len2(op.x - (ball.x or tx), op.y - (ball.y or ty))
				if ed < enemyNearBall then enemyNearBall = ed end
			end
			if d > 5.5 then
				triggerBotAbility(s, me, opps[1], "defense", "loose", out.actions)
			end
			if d <= 5.6 and enemyNearBall < 7.5 and (now - BotMem.lastTapAt) > 0.72 then
				table.insert(out.actions, { t = "tap" })
				BotMem.lastTapAt = now
				BotMem.lungeUntil = now + 0.16
				BotMem.lungeX, BotMem.lungeY = ball.x or tx, ball.y or ty
			end
			if d <= 3.8 then
				table.insert(out.actions, { t = "grab" })
			end
			STATE.BotAction = "Loose Ball: Steal/Grab [J]"
		else
			STATE.BotAction = "Chasing Rebound"
		end
		if (now - BotMem.holdStartAt) > 0.35 then
			BotMem.botHolding = false
		end
		return out
	end

	-- 2. OFFENSE: We have the ball
	if isMyBall then
		local holdElapsed = now - (BotMem.caughtAt or now)
		if BotMem.botHolding and not me.gather and (now - BotMem.holdStartAt) > 0.26 then
			BotMem.botHolding = false
		end
		-- Hold completely still while gathering or finishing an airborne shot release
		if me.gather or BotMem.botHolding or (me.air ~= nil and (now - LastAutoReleaseAt) < 0.45) then
			out.mx, out.my = 0, 0
			if BotMem.botHolding and not CFG.AutoGreen and me.gather then
				local g = me.gather
				if tonumber(g.fill) and tonumber(g.t) and g.t >= g.fill * 0.80 then
					BotMem.botHolding = false
					BotQueuedHoldEnd = true
					PendingExactHeld = g.t
					PendingExactAt = now
				end
			end
			STATE.BotAction = me.gather and "OFF: Shooting (Auto Green)" or "OFF: Releasing Shot"
			return out
		end

		local mates, opps = getTeamRosters(s, me)

		-- Need to clear past 3-point arc cleanly (with margin past R3, dodging ALL nearby enemies)
		if s.needClear and (not Court.isThree(me.x, me.y) or Court.distHoop(me.x, me.y) < 24.8) then
			if CFG.BotSmartPass and #mates > 0 and now - BotMem.lastPassAt > 1.0 then
				local clearMate = pickOpenTeammate(s, me, mates, opps, holdElapsed)
				if clearMate and Court.isThree(clearMate.x, clearMate.y) and Court.distHoop(clearMate.x, clearMate.y) >= 24.8 then
					local ux, uy = Court.unit(clearMate.x - me.x, clearMate.y - me.y)
					out.mx, out.my = ux, uy
					table.insert(out.actions, { t = "pass", to = clearMate.idx })
					BotMem.lastPassAt = now
					STATE.BotAction = "OFF: Clear Pass"
					return out
				end
			end
			local ux, uy = bestIsoDir(me, opps, mates, -1.6)
			out.mx, out.my = ux, uy
			STATE.BotAction = "OFF: Clearing Arc"
			return out
		end

		local def, dDef = nearestOpponent(s, me, opps)
		local myContest, nearOpps, _, frontDef = evalShotContest(s, me, opps)
		local laneMinDist, rimCampers, laneBlocker = checkDriveLane(me, opps)
		local dHoop = Court.distHoop(me.x, me.y)
		local is3 = Court.isThree(me.x, me.y)
		local maxRange = ((Config.play and Config.play.range) or 30) - 1.8
		local inRange = dHoop <= maxRange
		local defBetween = (frontDef ~= nil and isOppBetweenHoop(me, frontDef)) or (def ~= nil and isOppBetweenHoop(me, def))
		local defBeat = (#opps == 0)
			or (myContest < 0.24)
			or (def and (def.fall or (def.stumble or 0) > 0.10 or (def.z or 0) > 0.35) and myContest < 0.45)

		-- Avoid 0.8s post-check cold-shot 3PT penalty (Sim.lua:gather cold=true)
		local clk = (s.cfg and s.cfg.clock) or Config.CLOCK or 10
		local coldPenalty = s.fromCheck and ((clk - (s.shotClock or clk)) < 0.88)

		-- Wait until dribble/move animation completes so client & server gather start in exact lockstep
		local moveBusy = me.move ~= nil or me.pend ~= nil or me.air ~= nil or (me.z or 0) > 0.3

		local function startShot(reason, finType)
			if moveBusy or BotMem.botHolding then return false end
			if (now - BotMem.lastShootAt) > 1.05 and (now - LastAutoReleaseAt) > 0.78 then
				triggerBotAbility(s, me, frontDef or def, "offense", (finType == "dunk" or finType == "euro") and "drive" or "preShot", out.actions)
				out.mx, out.my = 0, 0
				local act = { t = "holdStart", pre = 0, at = now }
				if finType then act.fin = finType end
				table.insert(out.actions, act)
				BotMem.botHolding = true
				BotMem.holdStartAt = now
				BotMem.lastShootAt = now
				BotMem.bagNext = nil
				ShotAutoReleased = false
				LastM = 0
				STATE.BotAction = reason
				return true
			end
			return false
		end

		-- Shot clock emergency
		if (s.shotClock or 10) < 2.2 then
			if inRange then
				if startShot("OFF: Buzzer Shot") then return out end
			else
				local ux, uy = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
				out.mx, out.my = ux, uy
				STATE.BotAction = "OFF: Rush Range"
				return out
			end
		end

		-- Solo practice / no active defender
		if #opps == 0 then
			if CFG.BotStyle == "SLASHER" then
				if dHoop < 8.5 then
					if startShot("OFF: Solo Dunk", "dunk") then return out end
				else
					local ux, uy = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
					out.mx, out.my = ux, uy
					STATE.BotAction = "OFF: Driving Solo"
					return out
				end
			else
				if (is3 and not coldPenalty and inRange) or dHoop < 9 then
					if startShot("OFF: Open Pull-Up") then return out end
				else
					local ux, uy = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
					out.mx, out.my = ux, uy
					STATE.BotAction = "OFF: Reposition"
					return out
				end
			end
		end

		-- Immediate Alley-Oop lob priority ONLY when clear
		if CFG.BotSmartPass and #mates > 0 and now - BotMem.lastPassAt > 1.1 then
			local openMate, _, isOop = pickOpenTeammate(s, me, mates, opps, holdElapsed)
			if openMate and isOop then
				local ux, uy = Court.unit(openMate.x - me.x, openMate.y - me.y)
				out.mx, out.my = ux * 0.2, uy * 0.2
				table.insert(out.actions, { t = "pass", to = openMate.idx })
				BotMem.lastPassAt = now
				STATE.BotAction = "OFF: Alley-Oop Pass!"
				return out
			end
		end

		-- Shoot-First Multi-Enemy Contest-Gated Selection (matches real Sim.greenWindow Auto-Green tolerances)
		local hx0, hy0 = Court.unit(HOOP.x - me.x, HOOP.y - me.y)
		local toward = (me.vx or 0) * hx0 + (me.vy or 0) * hy0
		local hasShotBuff = me.buff and (me.buff.dead or me.buff.hot or me.buff.steady or me.buff.zone)

		if (me.euroT or 0) > 0 and dHoop < 15.0 and myContest < 0.52 then
			if startShot("OFF: Euro Finish", "euro") then return out end
		end
		if dHoop >= 6.5 and dHoop <= 16.5 and rimCampers > 0 and myContest < 0.46 and (toward > 3.2 or laneMinDist > 2.0) then
			if startShot("OFF: Rim Floater", "float") then return out end
		end
		if dHoop < 13.5 and laneMinDist > 2.1 and rimCampers == 0 and ((me.buff and me.buff.sky and toward > 6.5) or (dHoop < 9.5 and toward > 10.5)) then
			if startShot("OFF: Power Dunk", "dunk") then return out end
		end
		if dHoop < 7.8 and (laneMinDist > 2.2 or myContest < 0.48 or defBeat) then
			if startShot("OFF: Rim Finish") then return out end
		end
		if is3 and inRange and not coldPenalty and ((myContest < 0.44 and nearOpps <= 1) or (hasShotBuff and myContest < 0.62) or defBeat) then
			if startShot("OFF: Open Green 3", "jumper") then return out end
		end
		if CFG.BotStyle ~= "SLASHER" and inRange and dHoop < 21.0 and not coldPenalty and ((myContest < 0.38 and nearOpps <= 1) or (hasShotBuff and myContest < 0.52)) then
			if startShot("OFF: Open Midrange", "jumper") then return out end
		end

		-- Secondary Pass Check (ONLY when trapped/double-teamed or held past holdFor without shooting look)
		if CFG.BotSmartPass and #mates > 0 and now - BotMem.lastPassAt > 1.25 then
			local openMate = pickOpenTeammate(s, me, mates, opps, holdElapsed)
			if openMate and (nearOpps >= 2 or myContest >= 0.54 or holdElapsed >= (BotMem.holdFor or 1.15)) then
				local ux, uy = Court.unit(openMate.x - me.x, openMate.y - me.y)
				out.mx, out.my = ux * 0.2, uy * 0.2
				table.insert(out.actions, { t = "pass", to = openMate.idx })
				BotMem.lastPassAt = now
				BotMem.bagNext = nil
				STATE.BotAction = "OFF: Kickout Pass"
				return out
			end
		end

		-- Multi-Enemy Creation & Active Bag Combo Dribbling
		local hx, hy = hx0, hy0
		local spaceWeight = (CFG.BotStyle == "3PT HUNTER") and -0.85 or (CFG.BotStyle == "SLASHER" and (rimCampers > 0 and 0.1 or 1.45) or 0.70)
		local isoX, isoY, openSide = bestIsoDir(me, opps, mates, spaceWeight)
		local threatOpp = frontDef or def

		-- Continue queued 2nd/3rd bag combo move cleanly (legs / btb / dbl / hesi)
		if BotMem.bagNext and now >= (BotMem.bagNextAt or 0) and not moveBusy then
			local nb = BotMem.bagNext
			BotMem.bagNext = nil
			local cSide = -openSide
			table.insert(out.actions, { t = "cross", b = nb, dx = (-hy) * cSide, dy = hx * cSide })
			BotMem.lastCrossAt = now
			out.mx, out.my = isoX, isoY
			STATE.BotAction = "OFF: Bag Chain!"
			return out
		end

		-- React immediately to opponent reaching or diving on a slide: Ankle-Breaker Cross!
		if threatOpp and not threatOpp.fall and len2(threatOpp.x - me.x, threatOpp.y - me.y) <= 7.2 and (now - BotMem.lastCrossAt) > 0.48 then
			local oppReaching = (threatOpp.reach or 0) > 0 or (threatOpp.reachCd or 0) > 0.45
			local oppSliding = threatOpp.move and threatOpp.move.m == "slide"
			if oppReaching or oppSliding then
				local bIdx = (me.bag and not me.bag.closed and me.bag.b and #me.bag.b == 1) and ((BotMem.bagStep % 2 == 0) and 2 or 3) or 1
				BotMem.bagStep = BotMem.bagStep + 1
				triggerBotAbility(s, me, threatOpp, "offense", "create", out.actions)
				table.insert(out.actions, { t = "cross", b = bIdx, dx = (-hy) * openSide, dy = hx * openSide })
				BotMem.lastCrossAt = now
				BotMem.bagNext = (bIdx == 1) and ((BotMem.bagStep % 2 == 0) and 2 or 3) or nil
				BotMem.bagNextAt = now + 0.24
				out.mx, out.my = isoX, isoY
				STATE.BotAction = "OFF: Ankle Punish!"
				return out
			end
		end

		-- Spin-Stun or Euro-Step when actively driving past a front defender inside 13 studs!
		if me.move and me.move.m == "drive" and (me.move.t or 1) < 0.16 and threatOpp and not threatOpp.fall and len2(threatOpp.x - me.x, threatOpp.y - me.y) <= 6.4 and (now - BotMem.lastSpinAt) > 1.0 then
			table.insert(out.actions, { t = "cross", b = 1, dx = (-hy) * openSide, dy = hx * openSide })
			BotMem.lastSpinAt = now
			STATE.BotAction = dHoop < 13 and "OFF: Euro Move!" or "OFF: Spin Stun!"
			return out
		end

		-- Explode on Hesi boost (33 speed drive) or chain open bag move!
		if me.bag and me.bag.v == "hesi" and (now - BotMem.lastDriveAt) > 0.55 and not me.move then
			triggerBotAbility(s, me, threatOpp, "offense", "drive", out.actions)
			table.insert(out.actions, { t = "drive" })
			BotMem.lastDriveAt = now
			out.mx, out.my = Court.unit(hx * 0.86 + (-hy) * openSide * 0.45, hy * 0.86 + hx * openSide * 0.45)
			STATE.BotAction = "OFF: Hesi Blow-By!"
			return out
		end

		-- Pump Fake to bait tight grounded defenders into jumping out of contest
		if not moveBusy and myContest >= 0.46 and dDef <= 4.8 and threatOpp and (threatOpp.z or 0) < 0.25 and not threatOpp.fall and (now - BotMem.lastFakeAt) > 2.4 and (CFG.BotStyle ~= "SLASHER") then
			table.insert(out.actions, { t = "fake" })
			BotMem.lastFakeAt = now
			STATE.BotAction = "OFF: Pump Fake Bait"
			return out
		end

		if CFG.BotStyle == "3PT HUNTER" then
			if not is3 or dHoop < 24.1 then
				if now - BotMem.lastStepAt > 1.15 and (myContest > 0.36 or dDef < 6.5) then
					table.insert(out.actions, { t = "step" })
					BotMem.lastStepAt = now
					STATE.BotAction = "OFF: Stepback 3PT"
					return out
				elseif now - BotMem.lastCrossAt > 0.65 and dDef < 6.8 then
					triggerBotAbility(s, me, threatOpp, "offense", "create", out.actions)
					local bIdx = (BotMem.bagStep % 3) + 1
					BotMem.bagStep = BotMem.bagStep + 1
					table.insert(out.actions, { t = "cross", b = bIdx, dx = (-hy) * openSide, dy = hx * openSide })
					BotMem.lastCrossAt = now
					out.mx, out.my = isoX, isoY
					STATE.BotAction = "OFF: Bag Create"
					return out
				end
				out.mx, out.my = isoX, isoY
				STATE.BotAction = "OFF: Hunting 3PT"
				return out
			elseif myContest >= 0.36 or dDef < 6.5 then
				if now - BotMem.lastCrossAt > 0.62 then
					triggerBotAbility(s, me, threatOpp, "offense", "create", out.actions)
					local bIdx = (me.bag and not me.bag.closed and me.bag.b and #me.bag.b == 1) and 2 or ((BotMem.bagStep % 2 == 0) and 1 or 3)
					BotMem.bagStep = BotMem.bagStep + 1
					BotMem.crossSide = openSide
					table.insert(out.actions, { t = "cross", b = bIdx, dx = (-hy) * openSide, dy = hx * openSide })
					BotMem.lastCrossAt = now
					BotMem.bagNext = (bIdx == 1) and 2 or 3
					BotMem.bagNextAt = now + 0.25
					out.mx, out.my = isoX, isoY
					STATE.BotAction = "OFF: Cross Create"
					return out
				elseif now - BotMem.lastStepAt > 1.25 then
					table.insert(out.actions, { t = "step" })
					BotMem.lastStepAt = now
					STATE.BotAction = "OFF: Stepback Space"
					return out
				end
				out.mx, out.my = isoX, isoY
				STATE.BotAction = "OFF: Perimeter Iso"
				return out
			end
		elseif CFG.BotStyle == "SLASHER" then
			triggerBotAbility(s, me, threatOpp, "offense", "drive", out.actions)
			if (laneBlocker or (defBetween and dDef < 6.2)) and now - BotMem.lastCrossAt > 0.68 then
				local bIdx = (BotMem.bagStep % 2 == 0) and 2 or 1
				BotMem.bagStep = BotMem.bagStep + 1
				table.insert(out.actions, { t = "cross", b = bIdx, dx = (-hy) * openSide, dy = hx * openSide })
				BotMem.lastCrossAt = now
				STATE.BotAction = "OFF: Ankle Cross"
			elseif laneMinDist > 2.3 and rimCampers == 0 and now - BotMem.lastDriveAt > 1.05 and dHoop > 6.5 then
				table.insert(out.actions, { t = "drive" })
				BotMem.lastDriveAt = now
				STATE.BotAction = "OFF: Rim Drive"
			else
				STATE.BotAction = rimCampers > 0 and "OFF: Angle Drive" or "OFF: Attacking Lane"
			end
			out.mx, out.my = isoX, isoY
			return out
		else
			-- SMART PRO: Dynamic bag combos (legs/btb/dbl/hesi), stepbacks, and blow-by drives so we never stall!
			if (laneBlocker or dDef < 7.2 or myContest >= 0.34) and now - BotMem.lastCrossAt > 0.62 and not moveBusy then
				triggerBotAbility(s, me, threatOpp, "offense", "create", out.actions)
				local bIdx = (me.bag and not me.bag.closed and me.bag.b and #me.bag.b == 1) and ((BotMem.bagStep % 2 == 0) and 2 or 3) or 1
				BotMem.bagStep = BotMem.bagStep + 1
				table.insert(out.actions, { t = "cross", b = bIdx, dx = (-hy) * openSide, dy = hx * openSide })
				BotMem.lastCrossAt = now
				BotMem.bagNext = (bIdx == 1) and ((BotMem.bagStep % 2 == 0) and 2 or 3) or nil
				BotMem.bagNextAt = now + 0.25
				out.mx, out.my = isoX, isoY
				STATE.BotAction = nearOpps >= 2 and "OFF: Split Double" or "OFF: Bag Combo"
				return out
			elseif (myContest >= 0.40 or nearOpps >= 2) and is3 and inRange and now - BotMem.lastStepAt > 1.25 then
				table.insert(out.actions, { t = "step" })
				BotMem.lastStepAt = now
				STATE.BotAction = "OFF: Stepback Create"
				return out
			elseif laneMinDist > 2.4 and rimCampers == 0 and dHoop > 7.0 then
				triggerBotAbility(s, me, threatOpp, "offense", "drive", out.actions)
				if now - BotMem.lastDriveAt > 1.15 then
					table.insert(out.actions, { t = "drive" })
					BotMem.lastDriveAt = now
				end
				local ux, uy = Court.unit(hx * 0.84 + (-hy) * openSide * 0.48, hy * 0.84 + hx * openSide * 0.48)
				out.mx, out.my = ux, uy
				STATE.BotAction = "OFF: Blow-By Drive"
				return out
			else
				out.mx, out.my = isoX, isoY
				STATE.BotAction = nearOpps >= 2 and "OFF: Escape Double" or "OFF: Attack Space"
				return out
			end
		end
	end

	-- 3. OFF-BALL OFFENSE (Teammate holds the ball - checks ALL mates & enemies)
	if holder and holder.team == me.team then
		local mates, opps = getTeamRosters(s, me)
		local def, dDef = nearestOpponent(s, me, opps)
		local dHoop = Court.distHoop(me.x, me.y)
		local is3 = Court.isThree(me.x, me.y)
		local laneMin, rimCampers = checkDriveLane(me, opps)
		local passLane = getPassLaneSafety(holder, me, opps)
		local mateInPaint = false
		for _, m in ipairs(mates) do
			if Court.distHoop(m.x, m.y) < 9.5 then
				mateInPaint = true
				break
			end
		end

		if dDef > 6.5 and dHoop > 12 and not mateInPaint and rimCampers == 0 and laneMin > 2.6 then
			-- Backdoor cut into open paint! Only call when pass lane is clear
			local ux, uy = Court.unit(HOOP.x - me.x, HOOP.y + 3.5 - me.y)
			out.mx, out.my = ux, uy
			if passLane >= 2.7 and now - BotMem.lastPassAt > 0.9 then
				table.insert(out.actions, { t = "pass", call = true })
				BotMem.lastPassAt = now
			end
			STATE.BotAction = "OFF-BALL: Cut & Call"
			return out
		end

		if now >= BotMem.spotAt or not BotMem.spot then
			BotMem.spotAt = now + 1.0
			local bestSpot, bestScore = OFFBALL_SPOTS[1], -999
			for _, sp in ipairs(OFFBALL_SPOTS) do
				local sc = 0
				local minOppD = 999
				for _, op in ipairs(opps) do
					local od = len2(sp[1] - op.x, sp[2] - op.y)
					if od < minOppD then minOppD = od end
				end
				if minOppD < 999 then
					sc = sc + math.min(20, minOppD) * 1.35
				end
				local spLane = getPassLaneSafety(holder, { x = sp[1], y = sp[2] }, opps)
				sc = sc + math.min(spLane, 7) * 0.75
				if spLane < 2.5 then sc = sc - 8.5 end
				for _, pl in ipairs(mates) do
					local md = len2(sp[1] - pl.x, sp[2] - pl.y)
					if md < 10.5 then
						sc = sc - (10.5 - md) * 1.4
					end
				end
				if sc > bestScore then
					bestScore = sc
					bestSpot = sp
				end
			end
			BotMem.spot = bestSpot
		end

		if BotMem.spot then
			local dx, dy = BotMem.spot[1] - me.x, BotMem.spot[2] - me.y
			local d = len2(dx, dy)
			if d > 0.6 then
				local ux, uy = Court.unit(dx, dy)
				local spd = math.min(1, d / 1.8)
				out.mx, out.my = ux * spd, uy * spd
			elseif is3 and dHoop <= 29 and dDef > 6.5 and passLane >= 2.8 and now - BotMem.lastPassAt > 1.35 then
				-- Wide-open 3PT spot with clear passing lane: call for catch-and-shoot!
				table.insert(out.actions, { t = "pass", call = true })
				BotMem.lastPassAt = now
				STATE.BotAction = "OFF-BALL: Open 3 Call"
				return out
			end
		end
		STATE.BotAction = "OFF-BALL: Spacing"
		return out
	end

	-- 4. DEFENSE (Opponent holds the ball - checks ALL teammates & enemy positions)
	local mates, opps = getTeamRosters(s, me)
	local targetOpp = nil
	if holder and holder.team ~= me.team then
		if #mates == 0 or #opps <= 1 then
			targetOpp = holder
		else
			local man = Sim.manOf and Sim.manOf(s, me) or nil
			if man and (man.out or man.team == me.team) then man = nil end
			local dCarrier = len2(holder.x - me.x, holder.y - me.y)
			local mateGuardingCarrier = false
			for _, m in ipairs(mates) do
				local md = len2(holder.x - m.x, holder.y - m.y)
				if md < 3.6 and isOppBetweenHoop(holder, m) and md < dCarrier - 1.0 then
					mateGuardingCarrier = true
					break
				end
			end
			-- Pick up ball carrier unless a teammate is tightly in front of them; switch immediately on perimeter threat
			if (not mateGuardingCarrier and dCarrier < 15.0) or Court.distHoop(holder.x, holder.y) < 8.5 and not mateGuardingCarrier then
				targetOpp = holder
			else
				targetOpp = man or holder
			end
		end
	else
		targetOpp = (nearestOpponent(s, me, opps))
	end

	if targetOpp then
		-- 1) Detect ANY nearby opponent actively shooting BEFORE sliding or lunging!
		local shooter = (targetOpp.gather and not (targetOpp.fake and targetOpp.fake > 0)) and targetOpp or nil
		if not shooter then
			local bestShD = 12.0
			for _, op in ipairs(opps) do
				if op.gather and not (op.fake and op.fake > 0) then
					local dOp = len2(op.x - me.x, op.y - me.y)
					if dOp < bestShD then
						bestShD = dOp
						shooter = op
					end
				end
			end
		end

		local meAirborne = (me.jumpT or -1) >= 0 or (me.z or 0) > 0.25 or (now - BotMem.lastJumpAt) < 0.45

		if shooter and shooter.gather and not (shooter.fake and shooter.fake > 0) then
			local distSh = len2(shooter.x - me.x, shooter.y - me.y)
			local gT = tonumber(shooter.gather.t) or 0
			local gG = tonumber(shooter.gather.ground) or 0.22
			local gJd = tonumber(shooter.gather.jd) or 0.58
			local isLay = shooter.gather.layup == true

			-- Aim strictly at shooter's front release pocket toward the hoop (never fly past!)
			local uxS, uyS = Court.unit(HOOP.x - shooter.x, HOOP.y - shooter.y)
			local bx, by = shooter.x + uxS * 0.80, shooter.y + uyS * 0.80
			local dxB, dyB = bx - me.x, by - me.y
			local distB = len2(dxB, dyB)

			-- RAGE MODE: Sim.blockQuality only scores a block when gather.jumped and
			-- g.t >= ground + jd/2 - handBlockLead, and reads me.mods.blocks/block/defense.
			-- Fire the jump exactly in that window and pour max movement into the pocket.
			if CFG.RageMode then
				applyRageMods(me)
				local handLead = (RAGE_CFG_BACKUP and tonumber(RAGE_CFG_BACKUP.handBlockLead)) or 0.1
				local releaseAt = gG + gJd * 0.5 - handLead
				local gReady = shooter.gather.jumped == true and gT >= releaseAt
				local shotLive = ball and ball.state == "shot" and ball.shot
					and ((ball.shot.pi == shooter.idx) or (ball.shot.shooter == shooter.idx))
				local notFake = (tonumber(shooter.fake) or 0) <= 0
					and not (shooter.move and shooter.move.v == "hesi")
				local fakeLock = now < (RAGE.fakeUntil or 0)
				local canRage = notFake and not fakeLock and (gReady or shotLive == true)
					and distSh <= 24 and (me.jumpT or -1) < 0 and (me.z or 0) <= 0.35
					and (now - RAGE.lastJumpAt) > 0.25 and (tonumber(me.stumble) or 0) <= 0.25
				if canRage then
					local cx, cy = Court.unit(dxB, dyB)
					out.mx, out.my = cx, cy
					table.insert(out.actions, { t = "drive" })
					table.insert(out.actions, { t = "slide", dx = cx, dy = cy })
					table.insert(out.actions, { t = "jump" })
					RAGE.lastJumpAt = now
					RAGE.blockUntil = now + 1.4
					RAGE.targetIdx = shooter.idx
					triggerBotAbility(s, me, shooter, "defense", "contest", out.actions)
					STATE.BotAction = "RAGE: SUPER BLOCK!"
					return out
				end
				if (RAGE.blockUntil or 0) > now and RAGE.targetIdx == shooter.idx then
					applyRageMods(me)
					local cx, cy = Court.unit(dxB, dyB)
					out.mx, out.my = cx, cy
					STATE.BotAction = "RAGE: LOCKED BLOCK"
					return out
				end
			end

			if meAirborne then
				if distB > 2.6 then
					local cx, cy = Court.unit(dxB, dyB)
					out.mx, out.my = cx * 0.35, cy * 0.35
				else
					out.mx, out.my = 0, 0
				end
			elseif distB > 0.32 and distSh > 2.0 then
				local cx, cy = Court.unit(dxB, dyB)
				local mul = math.min(1, distB / 0.55)
				out.mx, out.my = cx * mul, cy * mul
			else
				out.mx, out.my = 0, 0
			end

			triggerBotAbility(s, me, shooter, "defense", "contest", out.actions)

			-- Exact Bot.lua blockAt window + aggressive closeout jump range so we NEVER skip a block
			local jumpRange = (me.buff and me.buff.rim) and 8.4 or (isLay and 7.2 or 7.8)
			local lateRange = jumpRange + 1.0
			local blockAt = math.max(0.05, math.min(gG * 0.72, gG + gJd * 0.5 - 0.36))
			local canReachJump = (distSh <= jumpRange) or (shooter.gather.jumped and distSh <= lateRange)
			local readyTime = shooter.gather.jumped or gT >= blockAt

			if canReachJump and readyTime and (me.jumpT or -1) < 0 and (me.z or 0) <= 0.25 and (now - BotMem.lastJumpAt) > 0.55 and (me.stumble or 0) <= 0.1 then
				-- Brake horizontal momentum inside 3.2 studs so jump goes cleanly vertical into contest cone
				if distSh <= 3.2 then
					out.mx, out.my = 0, 0
				else
					local cx, cy = Court.unit(dxB, dyB)
					out.mx, out.my = cx * 0.55, cy * 0.55
				end
				table.insert(out.actions, { t = "jump" })
				BotMem.lastJumpAt = now
				STATE.BotAction = "DEF: Jumping Contest!"
				return out
			end
			STATE.BotAction = "DEF: Closing Out!"
			return out
		end

		-- If currently airborne from a jump contest, brake sideways movement!
		if meAirborne then
			local uxS, uyS = Court.unit(HOOP.x - targetOpp.x, HOOP.y - targetOpp.y)
			local bx, by = targetOpp.x + uxS * 0.80, targetOpp.y + uyS * 0.80
			local dxB, dyB = bx - me.x, by - me.y
			local distB = len2(dxB, dyB)
			if distB > 2.6 then
				local cx, cy = Court.unit(dxB, dyB)
				out.mx, out.my = cx * 0.35, cy * 0.35
			else
				out.mx, out.my = 0, 0
			end
			STATE.BotAction = "DEF: Air Contest"
			return out
		end

		-- Active Steal Lunge: follow Sim.handPos during reach window so swipe reaches the ball hand!
		if (BotMem.lungeUntil or 0) > now or (me.reach or 0) > 0 or (me.move and me.move.m == "reach") then
			local lx, ly = targetOpp.x, targetOpp.y
			if Sim.handPos and targetOpp == holder then
				local okHp, hx0, hy0 = pcall(Sim.handPos, targetOpp)
				if okHp and type(hx0) == "number" and type(hy0) == "number" then
					lx, ly = hx0, hy0
				end
			elseif BotMem.lungeX and BotMem.lungeY then
				lx, ly = BotMem.lungeX, BotMem.lungeY
			end
			if len2(lx - me.x, ly - me.y) > 0.25 then
				out.mx, out.my = Court.unit(lx - me.x, ly - me.y)
			else
				out.mx, out.my = 0, 0
			end
			STATE.BotAction = "DEF: Steal Lunge [J]"
			return out
		end

		local distToCarrier = len2(targetOpp.x - me.x, targetOpp.y - me.y)
		local isShooting = targetOpp.gather ~= nil or (targetOpp.air ~= nil)
		local predTime = isShooting and 0.02 or 0.105
		local mv = targetOpp.move
		local predVx = targetOpp.vx or 0
		local predVy = targetOpp.vy or 0
		if not isShooting and mv and mv.dx and mv.dy then
			local mvSpd = mv.spd or 24
			predVx = mv.dx * mvSpd
			predVy = mv.dy * mvSpd
		end
		local predX = math.clamp(targetOpp.x + predVx * predTime, 2.0, 48.0)
		local predY = math.clamp(targetOpp.y + predVy * predTime, 2.0, 46.5)
		local dOppHoop = Court.distHoop(predX, predY)
		local uxH, uyH = Court.unit(HOOP.x - predX, HOOP.y - predY)

		-- Tight lockdown gap (never leave shooters open!)
		local guardGap
		if isShooting then
			guardGap = 0.55
		elseif dOppHoop < 11 then
			guardGap = 0.85
		elseif dOppHoop <= 27.5 then
			guardGap = 0.95
		else
			guardGap = 1.25
		end

		local gx = predX + uxH * guardGap
		local gy = predY + uyH * guardGap

		if Court.distHoop(gx, gy) < 1.6 then
			gx = HOOP.x - uxH * 1.6
			gy = HOOP.y - uyH * 1.6
		end

		local mxDx, mxDy = gx - me.x, gy - me.y
		local distSpot = len2(mxDx, mxDy)
		local slideCd = (me.buff and me.buff.lock) and 0.24 or 0.45
		local slideMinDist = (me.buff and me.buff.lock) and 5.2 or 3.9
		if distSpot > 0.12 then
			local sx, sy = Court.unit(mxDx, mxDy)
			local mul = math.min(1, distSpot / 0.35)
			out.mx, out.my = sx * mul, sy * mul
			if not isShooting and distSpot >= slideMinDist and (now - BotMem.lastSlideAt) > slideCd then
				table.insert(out.actions, { t = "slide", dx = sx, dy = sy })
				BotMem.lastSlideAt = now
			end
		end

		triggerBotAbility(s, me, targetOpp, "defense", distToCarrier > 5.8 and "closeout" or "guard", out.actions)

		-- Real handPos "J" (tap) Steal + 0.16s Lunge into Sim.handPos(carrier)!
		if targetOpp == holder and (me.z or 0) < 0.25 and (me.reachCd or 0) <= 0.05 and (now - BotMem.lastTapAt) > 0.72 then
			local ballSecured = (ball and (ball.secure or 0) > 0.05) or false
			local noAnkleTrap = not (targetOpp.buff and (targetOpp.buff.ankle or targetOpp.buff.phasing))
			if not ballSecured and noAnkleTrap then
				local hxHand, hyHand = targetOpp.x, targetOpp.y
				if Sim.handPos then
					local okHp, hpX, hpY = pcall(Sim.handPos, targetOpp)
					if okHp and type(hpX) == "number" and type(hpY) == "number" then
						hxHand, hyHand = hpX, hpY
					end
				end
				local dHand = len2(hxHand - me.x, hyHand - me.y)
				local carrierSpd = len2(targetOpp.vx or 0, targetOpp.vy or 0)
				local oppMoveV = targetOpp.move and targetOpp.move.v
				local highStealWindow = oppMoveV == "sham" or oppMoveV == "hesi" or oppMoveV == "btb" or oppMoveV == "legs" or oppMoveV == "dbl"
					or (targetOpp.move and (targetOpp.move.m == "cross" or targetOpp.move.m == "spin"))
					or carrierSpd < 7.5
				local reachMax = ((Config.play and Config.play.reach) or 4.4) + 1.4
				if (highStealWindow and dHand <= reachMax) or dHand <= 4.7 then
					out.mx, out.my = Court.unit(hxHand - me.x, hyHand - me.y)
					table.insert(out.actions, { t = "tap" })
					BotMem.lastTapAt = now
					BotMem.lungeUntil = now + 0.16
					BotMem.lungeX, BotMem.lungeY = hxHand, hyHand
					STATE.BotAction = "DEF: Stealing [J]"
					return out
				end
			end
		end

		STATE.BotAction = "DEF: Lockdown Guard"
	end

	return out
end

-- =========================================================================
-- HOOKS: FX.court / Sim.predictOwn / FX.meter / FX.flash / Input.poll
-- =========================================================================
if ORIG.FXCourt then
	FX.court = function(simState, ...)
		LiveSim = simState
		LiveSimAt = os.clock()
		return ORIG.FXCourt(simState, ...)
	end
end

if ORIG.SimPredictOwn then
	Sim.predictOwn = function(simState, own, inp, dt, ball, ...)
		if type(simState) == "table" then
			LiveSim = simState
			LiveSimAt = os.clock()
		end
		if type(own) == "table" then
			LiveOwn = own
			LiveOwnAt = os.clock()
			if own.idx then MyIdx = own.idx end
			if own.team then MyTeam = own.team end
		end
		return ORIG.SimPredictOwn(simState, own, inp, dt, ball, ...)
	end
end

if ORIG.FXFlash then
	FX.flash = function(ev, ...)
		if type(ev) == "table" then
			local now = os.clock()
			local isOurs = (ev.pi == MyIdx) or (ev.pi == nil and ev.team == MyTeam)
			if isOurs and (now - LastFlashCountAt) > 0.35 then
				LastFlashCountAt = now
				STATE.ShotsTaken = STATE.ShotsTaken + 1
				if ev.grade == "GREEN" then
					STATE.GreensHit = STATE.GreensHit + 1
					STATE.LastShotStatus = string.format("GREEN! (%.0f%%)", (ev.m or 0.8) * 100)
				else
					STATE.LastShotStatus = string.format("%s (%.0fms)", tostring(ev.grade or "SHOT"), tonumber(ev.ms) or 0)
				end
				STATE.Dirty = true
			end
		end
		return ORIG.FXFlash(ev, ...)
	end
end

local function getTrueGather(pState)
	if LiveOwn and (os.clock() - LiveOwnAt) < 0.08 and type(LiveOwn.gather) == "table" then
		return LiveOwn.gather
	end
	if type(pState) == "table" and type(pState.gather) == "table" then
		return pState.gather
	end
	return nil
end

FX.meter = function(pState, simState, isLocal)
	pcall(ORIG.FXMeter, pState, simState, isLocal)

	if type(simState) == "table" then
		LiveSim = simState
		LiveSimAt = os.clock()
	end

	-- C_IsoClient rewrites holdEnd.held from FX.shown only while it is <0.1s old,
	-- otherwise it falls back to the live gather.t (always ~6ms late). Keep it fresh.
	if STATE.Running and CFG.AutoGreen and type(pState) == "table" then
		local gNow = getTrueGather(pState)
		if gNow and tonumber(gNow.fill) and tonumber(gNow.fill) > 0.05 then
			local aim = math.clamp((CFG.GreenPct or 80) / 100, 0.74, 0.86) - RELEASE_COMP
			local targetHeld = math.max(tonumber(gNow.ground) or 0, aim * gNow.fill)
			-- C_IsoClient's fallback rewrites held from gather.t when FX.shown is stale.
			-- Pin gather.t itself so both paths land on the same compensated value.
			gNow.t = targetHeld
			if type(FX.shown) ~= "table" then
				FX.shown = { team = pState.team, t = targetHeld, at = os.clock() }
			else
				FX.shown.team = pState.team
				FX.shown.t = targetHeld
				FX.shown.at = os.clock()
			end
		end
	end

	if not (STATE.Running and CFG.AutoGreen and isLocal) then
		return
	end

	local authIdx = (LiveOwn and (os.clock() - LiveOwnAt) < 0.5 and LiveOwn.idx) or MyIdx
	if type(pState) == "table" then
		if not authIdx or pState.idx ~= authIdx then
			return
		end
	else
		if LiveOwn and (os.clock() - LiveOwnAt) < 0.25 and LiveOwn.gather ~= nil then
			return
		end
	end

	local ownHasNoGather = (LiveOwn and (os.clock() - LiveOwnAt) < 0.08 and LiveOwn.gather == nil)
	if type(pState) ~= "table" or type(pState.gather) ~= "table" or pState.gather.oop or ownHasNoGather then
		if not (type(pState) == "table" and type(pState.gather) == "table") then
			if (os.clock() - LastAutoReleaseAt) > 0.25 then
				ShotAutoReleased = false
				LastM = 0
			end
			if STATE.LastShotStatus:sub(1, 8) == "Charging" then
				STATE.LastShotStatus = "Ready"
				STATE.ChargeRatio = 0
				STATE.Dirty = true
			end
		end
		return
	end

	if ShotAutoReleased then
		return
	end

	local trueG = getTrueGather(pState)
	if not trueG then return end

	local fill = tonumber(trueG.fill) or tonumber(pState.gather.fill) or 0
	local t = tonumber(trueG.t) or tonumber(pState.gather.t) or 0
	if fill <= 0.05 then return end

	local m = t / fill
	local targetRatio = math.clamp((CFG.GreenPct or 80) / 100, 0.74, 0.86)
	local aimRatio = targetRatio - RELEASE_COMP
	local delta = math.max(0, m - LastM)
	LastM = m

	local canRelease = (trueG.jumped == true) or (t >= (trueG.ground or 0))
	if not canRelease then
		STATE.LastShotStatus = string.format("Charging %.0f%%", math.clamp(m * 100, 0, 100))
		STATE.ChargeRatio = math.clamp(m, 0, 1)
		STATE.Dirty = true
		return
	end

	local lead = math.clamp(delta * 0.55, 0.008, 0.022)
	if m >= (aimRatio - lead) then
		ShotAutoReleased = true
		LastAutoReleaseAt = os.clock()
		local exactHeld = math.max(trueG.ground or 0, aimRatio * fill)
		PendingExactHeld = exactHeld
		PendingExactAt = os.clock()

		if type(FX.shown) ~= "table" then
			FX.shown = { team = pState.team, t = exactHeld, at = os.clock() }
		elseif FX.shown.team == pState.team then
			FX.shown.t = exactHeld
			FX.shown.at = os.clock()
		end

		if BotMem.botHolding or (os.clock() - BotMem.holdStartAt) < 1.35 then
			BotMem.botHolding = false
			BotQueuedHoldEnd = true
			pcall(Input.touchUp, "Shoot")
		else
			pcall(Input.touchUp, "Shoot")
		end

		STATE.LastShotStatus = string.format("Released (%.0f%%)", targetRatio * 100)
		STATE.ChargeRatio = targetRatio
		STATE.Dirty = true
	else
		STATE.LastShotStatus = string.format("Charging %.0f%%", math.clamp(m * 100, 0, 100))
		STATE.ChargeRatio = math.clamp(m, 0, 1)
		STATE.Dirty = true
	end
end

-- Bot.lua:526 emits holdEnd with held = gather.t (wall clock) and replaces the
-- already-corrected input. Wrap Bot:input so its release is compensated as well.
local function botTargetHeld(simState)
	if type(FX.shown) == "table" and type(FX.shown.t) == "number"
		and (os.clock() - (FX.shown.at or 0)) < 0.12 then
		return FX.shown.t
	end
	local meState = simState and type(simState.players) == "table" and simState.players[MyIdx]
	local g = meState and meState.gather
	if g and tonumber(g.fill) and tonumber(g.fill) > 0.05 then
		local aim = math.clamp((CFG.GreenPct or 80) / 100, 0.74, 0.86) - RELEASE_COMP
		return math.max(tonumber(g.ground) or 0, aim * g.fill)
	end
	return nil
end

local patchedBots = {}
local function patchBotInput(obj)
	if type(obj) ~= "table" or patchedBots[obj] or type(obj.input) ~= "function" then return end
	patchedBots[obj] = true
	local origInput = obj.input
	obj.input = function(self, simState, ...)
		local res = origInput(self, simState, ...)
		if type(res) == "table" and STATE.Running and CFG.AutoGreen then
			local held = botTargetHeld(simState)
			if held then
				for _, a in ipairs(res.actions or {}) do
					if a.t == "holdEnd" then a.held = held end
				end
			end
		end
		return res
	end
end

if type(getgc) == "function" then
	pcall(function()
		for _, o in ipairs(getgc(true)) do
			if type(o) == "table" and type(o.input) == "function" and (o.releasing ~= nil or o.idx ~= nil) then
				patchBotInput(o)
			end
		end
	end)
end
if type(Bot) == "table" and type(Bot.new) == "function" then
	local origBotNew = Bot.new
	Bot.new = function(...)
		local obj = origBotNew(...)
		patchBotInput(obj)
		return obj
	end
end

Input.poll = function(...)
	local res = ORIG.InputPoll(...)
	if type(res) ~= "table" then
		res = { mx = 0, my = 0, actions = {} }
	end
	if type(res.actions) ~= "table" then
		res.actions = {}
	end

	local now = os.clock()

	-- Reset shot lock cleanly on manual holdStart
	for _, act in ipairs(res.actions) do
		if act.t == "holdStart" then
			ShotAutoReleased = false
			LastM = 0
		end
	end

	-- Inject Auto-Play Bot actions & movement when active and live
	if STATE.Running and (CFG.AutoPlay or CFG.RageMode) and LiveSim and (now - LiveSimAt) < 0.30 then
		-- Prevent stray manual holdStart while Bot is actively managing a shot
		for i = #res.actions, 1, -1 do
			if res.actions[i].t == "holdStart" and (BotMem.botHolding or (now - BotMem.lastShootAt) < 1.0 or (now - LastAutoReleaseAt) < 0.8) then
				table.remove(res.actions, i)
			end
		end
		local okB, botOut = pcall(computeBotFrame, LiveSim)
		if okB and type(botOut) == "table" then
			res.mx = botOut.mx
			res.my = botOut.my
			for _, a in ipairs(botOut.actions) do
				table.insert(res.actions, a)
			end
		end
		STATE.Dirty = true
	end

	-- Inject bot holdEnd if Auto Green triggered during bot hold
	if BotQueuedHoldEnd then
		BotQueuedHoldEnd = false
		local alreadyEnd = false
		for _, a in ipairs(res.actions) do
			if a.t == "holdEnd" then alreadyEnd = true break end
		end
		if not alreadyEnd then
			table.insert(res.actions, {
				t = "holdEnd",
				held = PendingExactHeld or 0.4,
			})
		end
	end

	-- Enforce exact TrueGather green duration on ANY holdEnd when Auto Green is ON
	if STATE.Running and CFG.AutoGreen then
		local trueG = getTrueGather(LiveOwn)
		local targetRatio = math.clamp((CFG.GreenPct or 80) / 100, 0.74, 0.86) - RELEASE_COMP
		for _, act in ipairs(res.actions) do
			if act.t == "holdEnd" then
				local exactHeld = nil
				if trueG and tonumber(trueG.fill) and tonumber(trueG.fill) > 0.05 then
					exactHeld = math.max(trueG.ground or 0, targetRatio * trueG.fill)
				elseif PendingExactHeld and (now - PendingExactAt) < 0.25 then
					exactHeld = PendingExactHeld
				end
				if exactHeld then
					act.held = exactHeld
					if type(FX.shown) ~= "table" then
						FX.shown = { team = MyTeam, t = exactHeld, at = now }
					else
						FX.shown.t = exactHeld
						FX.shown.at = now
					end
				end
				PendingExactHeld = nil
			end
		end
	end

	if PendingExactHeld and (now - PendingExactAt) >= 0.25 then
		PendingExactHeld = nil
	end

	return res
end

-- =========================================================================
-- =========================================================================
-- ARENA TELEMETRY UI  [RightShift] toggle | [B] auto play
-- Direction: cold graphite scoreboard, lime decision accents, condensed numerals.
-- One strong idea: the panel reads like a sideline Playbook, not a settings app.
-- All callbacks, CFG writes and state writes are preserved from the prior UI.
-- =========================================================================
local TweenService = game:GetService("TweenService")

local UI_C = {
	Ink       = Color3.fromRGB(11, 15, 18),
	Surface   = Color3.fromRGB(18, 24, 28),
	Hover     = Color3.fromRGB(26, 34, 39),
	Track     = Color3.fromRGB(8, 11, 13),
	Line      = Color3.fromRGB(42, 54, 61),
	BorderHi  = Color3.fromRGB(74, 92, 102),
	Chalk     = Color3.fromRGB(238, 246, 244),
	Ash       = Color3.fromRGB(164, 181, 188),
	Copper    = Color3.fromRGB(255, 138, 61),
	Gold      = Color3.fromRGB(182, 255, 60),
	Lime      = Color3.fromRGB(182, 255, 60),
	Zone      = Color3.fromRGB(182, 255, 60),
	KnobOff   = Color3.fromRGB(90, 104, 111),
	DangerBg  = Color3.fromRGB(40, 23, 25),
	DangerText= Color3.fromRGB(255, 118, 116),
	DangerLine= Color3.fromRGB(108, 52, 55),
}

local TWEEN_FAST = TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_UI   = TweenInfo.new(0.20, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function addStroke(inst, color, thickness)
	local st = Instance.new("UIStroke", inst)
	st.Color = color
	st.Thickness = thickness or 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.LineJoinMode = Enum.LineJoinMode.Round
	return st
end

local function attachPress(btn)
	local sc = btn:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", btn)
	trackConn(btn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(sc, TWEEN_FAST, { Scale = 0.97 }):Play()
		end
	end))
	trackConn(btn.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(sc, TWEEN_UI, { Scale = 1 }):Play()
		end
	end))
	trackConn(btn.MouseLeave:Connect(function()
		TweenService:Create(sc, TWEEN_UI, { Scale = 1 }):Play()
	end))
end

-- Mount target: executor hidden UI, CoreGui, then PlayerGui.
local guiCandidates = {}
if gethui then
	local okG, h = pcall(gethui)
	if okG and typeof(h) == "Instance" then table.insert(guiCandidates, h) end
end
pcall(function() if CoreGui then table.insert(guiCandidates, CoreGui) end end)
if PlayerGui then table.insert(guiCandidates, PlayerGui) end
for _, parent in ipairs(guiCandidates) do
	pcall(function()
		local old = parent:FindFirstChild("YdxBballDuelsUI")
		if old then old:Destroy() end
	end)
end

local SG = Instance.new("ScreenGui")
SG.Name = "YdxBballDuelsUI"
SG.ResetOnSpawn = false
SG.IgnoreGuiInset = true
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parented = false
for _, parent in ipairs(guiCandidates) do
	local okP = pcall(function() SG.Parent = parent end)
	if okP and SG.Parent == parent then parented = true break end
end
if not parented and PlayerGui then SG.Parent = PlayerGui end

-- Playbook shell: 10px concentric padding, 1px hairline border, clipped corners.
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(360, 0)
Main.AutomaticSize = Enum.AutomaticSize.Y
Main.AnchorPoint = Vector2.new(0, 0.5)
Main.Position = UDim2.new(0, 22, 0.5, 0)
Main.BackgroundColor3 = UI_C.Ink
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = SG
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)
local MainScale = Instance.new("UIScale", Main)
MainScale.Scale = 0.96
addStroke(Main, UI_C.BorderHi, 1)

local RootList = Instance.new("UIListLayout", Main)
RootList.SortOrder = Enum.SortOrder.LayoutOrder
RootList.Padding = UDim.new(0, 0)

-- ---------------- Header / scoreboard strip ----------------
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 66)
Header.BackgroundTransparency = 1
Header.BorderSizePixel = 0
Header.LayoutOrder = 1
Header.Parent = Main

-- Left column: dot, title, subtitle, live stat line. Fixed rows, no overlap.
StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.fromOffset(8, 8)
StatusDot.Position = UDim2.fromOffset(14, 14)
StatusDot.BackgroundColor3 = CFG.AutoPlay and UI_C.Gold or UI_C.Copper
StatusDot.BorderSizePixel = 0
StatusDot.Parent = Header
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -150, 0, 20)
TitleLbl.Position = UDim2.fromOffset(28, 6)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.Oswald
TitleLbl.TextSize = 17
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = UI_C.Chalk
TitleLbl.Text = "BASKETBALL DUELS"
TitleLbl.Parent = Header

local SubLbl = Instance.new("TextLabel")
SubLbl.Size = UDim2.new(1, -150, 0, 13)
SubLbl.Position = UDim2.fromOffset(28, 27)
SubLbl.BackgroundTransparency = 1
SubLbl.Font = Enum.Font.Gotham
SubLbl.TextSize = 10
SubLbl.TextXAlignment = Enum.TextXAlignment.Left
SubLbl.TextColor3 = UI_C.Ash
SubLbl.Text = "SIDELINE PLAYBOOK  /  YDX"
SubLbl.Parent = Header

MiniStatLbl = Instance.new("TextLabel")
MiniStatLbl.Size = UDim2.new(1, -150, 0, 14)
MiniStatLbl.Position = UDim2.fromOffset(28, 45)
MiniStatLbl.BackgroundTransparency = 1
MiniStatLbl.Font = Enum.Font.Gotham
MiniStatLbl.TextSize = 10
MiniStatLbl.TextXAlignment = Enum.TextXAlignment.Left
MiniStatLbl.TextTruncate = Enum.TextTruncate.AtEnd
MiniStatLbl.TextColor3 = UI_C.Chalk
MiniStatLbl.Text = "GREEN ON  /  BOT OFF"
MiniStatLbl.Parent = Header

-- Right column: controls pinned to the top row, clear of the stat line.
local KeyHint = Instance.new("TextLabel")
KeyHint.Size = UDim2.fromOffset(56, 20)
KeyHint.Position = UDim2.new(1, -96, 0, 8)
KeyHint.BackgroundColor3 = UI_C.Surface
KeyHint.Font = Enum.Font.GothamMedium
KeyHint.TextSize = 10
KeyHint.TextColor3 = UI_C.Ash
KeyHint.Text = "RShift"
KeyHint.Parent = Header
Instance.new("UICorner", KeyHint).CornerRadius = UDim.new(0, 5)
addStroke(KeyHint, UI_C.Line, 1)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 24)
MinBtn.Position = UDim2.new(1, -34, 0, 6)
MinBtn.BackgroundColor3 = UI_C.Surface
MinBtn.AutoButtonColor = false
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = UI_C.Chalk
MinBtn.Text = "-"
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)
addStroke(MinBtn, UI_C.Line, 1)
attachPress(MinBtn)

local HeaderRule = Instance.new("Frame")
HeaderRule.Size = UDim2.new(1, -20, 0, 1)
HeaderRule.Position = UDim2.new(0, 10, 1, -1)
HeaderRule.BackgroundColor3 = UI_C.Line
HeaderRule.BorderSizePixel = 0
HeaderRule.Parent = Header

-- Drag by header
do
	local dragging, dragStart, startPos = false, nil, nil
	trackConn(Header.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = inp.Position
			startPos = Main.Position
		end
	end))
	trackConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = inp.Position - dragStart
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end))
	trackConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- ---------------- Content ----------------
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0, 0)
Content.AutomaticSize = Enum.AutomaticSize.Y
Content.BackgroundTransparency = 1
Content.LayoutOrder = 2
Content.Parent = Main
do
	local pad = Instance.new("UIPadding", Content)
	pad.PaddingLeft = UDim.new(0, 10)
	pad.PaddingRight = UDim.new(0, 10)
	pad.PaddingTop = UDim.new(0, 10)
	pad.PaddingBottom = UDim.new(0, 10)
	local list = Instance.new("UIListLayout", Content)
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 10)
end

-- HERO: Shot telemetry card with green-window band
local ShotStatusLbl, GreensCountLbl, PctLbl, MeterFill, TargetTick
do
	local Hero = Instance.new("Frame")
	Hero.Size = UDim2.new(1, 0, 0, 86)
	Hero.BackgroundColor3 = UI_C.Surface
	Hero.BorderSizePixel = 0
	Hero.LayoutOrder = 1
	Hero.Parent = Content
	Instance.new("UICorner", Hero).CornerRadius = UDim.new(0, 8)
	addStroke(Hero, UI_C.Line, 1)

	local HeroPad = Instance.new("UIPadding", Hero)
	HeroPad.PaddingLeft = UDim.new(0, 12)
	HeroPad.PaddingRight = UDim.new(0, 12)
	HeroPad.PaddingTop = UDim.new(0, 10)
	HeroPad.PaddingBottom = UDim.new(0, 10)

	ShotStatusLbl = Instance.new("TextLabel")
	ShotStatusLbl.Size = UDim2.new(1, -128, 0, 18)
	ShotStatusLbl.BackgroundTransparency = 1
	ShotStatusLbl.Font = Enum.Font.Oswald
	ShotStatusLbl.TextSize = 17
	ShotStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	ShotStatusLbl.TextColor3 = UI_C.Chalk
	ShotStatusLbl.Text = "READY"
	ShotStatusLbl.Parent = Hero

	GreensCountLbl = Instance.new("TextLabel")
	GreensCountLbl.Size = UDim2.new(1, -128, 0, 14)
	GreensCountLbl.Position = UDim2.fromOffset(0, 20)
	GreensCountLbl.BackgroundTransparency = 1
	GreensCountLbl.Font = Enum.Font.Gotham
	GreensCountLbl.TextSize = 10
	GreensCountLbl.TextXAlignment = Enum.TextXAlignment.Left
	GreensCountLbl.TextColor3 = UI_C.Ash
	GreensCountLbl.Text = "GREENS THIS SESSION  0"
	GreensCountLbl.Parent = Hero

	local Cluster = Instance.new("Frame")
	Cluster.Size = UDim2.fromOffset(120, 34)
	Cluster.Position = UDim2.new(1, -120, 0, 0)
	Cluster.BackgroundTransparency = 1
	Cluster.Parent = Hero

	local Minus = Instance.new("TextButton")
	Minus.Size = UDim2.fromOffset(24, 24)
	Minus.Position = UDim2.fromOffset(0, 5)
	Minus.BackgroundColor3 = UI_C.Track
	Minus.AutoButtonColor = false
	Minus.Font = Enum.Font.GothamBold
	Minus.TextSize = 14
	Minus.TextColor3 = UI_C.Chalk
	Minus.Text = "-"
	Minus.Parent = Cluster
	Instance.new("UICorner", Minus).CornerRadius = UDim.new(0, 4)
	addStroke(Minus, UI_C.Line, 1)
	attachPress(Minus)

	PctLbl = Instance.new("TextLabel")
	PctLbl.Size = UDim2.fromOffset(62, 34)
	PctLbl.Position = UDim2.fromOffset(29, -1)
	PctLbl.BackgroundTransparency = 1
	PctLbl.Font = Enum.Font.Oswald
	PctLbl.TextSize = 24
	PctLbl.TextColor3 = UI_C.Gold
	PctLbl.Text = tostring(CFG.GreenPct) .. "%"
	PctLbl.Parent = Cluster

	local Plus = Instance.new("TextButton")
	Plus.Size = UDim2.fromOffset(24, 24)
	Plus.Position = UDim2.fromOffset(96, 5)
	Plus.BackgroundColor3 = UI_C.Track
	Plus.AutoButtonColor = false
	Plus.Font = Enum.Font.GothamBold
	Plus.TextSize = 14
	Plus.TextColor3 = UI_C.Chalk
	Plus.Text = "+"
	Plus.Parent = Cluster
	Instance.new("UICorner", Plus).CornerRadius = UDim.new(0, 4)
	addStroke(Plus, UI_C.Line, 1)
	attachPress(Plus)

	local MeterTrack = Instance.new("Frame")
	MeterTrack.Size = UDim2.new(1, 0, 0, 9)
	MeterTrack.Position = UDim2.new(0, 0, 1, -19)
	MeterTrack.BackgroundColor3 = UI_C.Track
	MeterTrack.BorderSizePixel = 0
	MeterTrack.Parent = Hero
	Instance.new("UICorner", MeterTrack).CornerRadius = UDim.new(1, 0)

	local GreenZone = Instance.new("Frame")
	GreenZone.Size = UDim2.new(0.12, 0, 1, 0)
	GreenZone.Position = UDim2.new(0.74, 0, 0, 0)
	GreenZone.BackgroundColor3 = UI_C.Zone
	GreenZone.BackgroundTransparency = 0.82
	GreenZone.BorderSizePixel = 0
	GreenZone.ZIndex = 1
	GreenZone.Parent = MeterTrack
	Instance.new("UICorner", GreenZone).CornerRadius = UDim.new(1, 0)

	MeterFill = Instance.new("Frame")
	MeterFill.Size = UDim2.new(0, 0, 1, 0)
	MeterFill.BackgroundColor3 = UI_C.Copper
	MeterFill.BorderSizePixel = 0
	MeterFill.ZIndex = 2
	MeterFill.Parent = MeterTrack
	Instance.new("UICorner", MeterFill).CornerRadius = UDim.new(1, 0)

	TargetTick = Instance.new("Frame")
	TargetTick.Size = UDim2.fromOffset(3, 15)
	TargetTick.AnchorPoint = Vector2.new(0.5, 0.5)
	TargetTick.Position = UDim2.new((CFG.GreenPct or 80) / 100, 0, 0.5, 0)
	TargetTick.BackgroundColor3 = UI_C.Gold
	TargetTick.BorderSizePixel = 0
	TargetTick.ZIndex = 3
	TargetTick.Parent = MeterTrack
	Instance.new("UICorner", TargetTick).CornerRadius = UDim.new(1, 0)

	Minus.Activated:Connect(function()
		CFG.GreenPct = math.clamp(CFG.GreenPct - 1, 74, 86)
		PctLbl.Text = tostring(CFG.GreenPct) .. "%"
		TweenService:Create(TargetTick, TWEEN_FAST, { Position = UDim2.new(CFG.GreenPct / 100, 0, 0.5, 0) }):Play()
		savePreset()
	end)
	Plus.Activated:Connect(function()
		CFG.GreenPct = math.clamp(CFG.GreenPct + 1, 74, 86)
		PctLbl.Text = tostring(CFG.GreenPct) .. "%"
		TweenService:Create(TargetTick, TWEEN_FAST, { Position = UDim2.new(CFG.GreenPct / 100, 0, 0.5, 0) }):Play()
		savePreset()
	end)
end

-- Segmented tab rail
local TAB_ORDER = { "QUADRA", "ARMARIO", "SISTEMA" }
local Tabs, Pages = {}, {}
local ActiveTab = "QUADRA"

local TabRail = Instance.new("Frame")
TabRail.Size = UDim2.new(1, 0, 0, 34)
TabRail.BackgroundColor3 = UI_C.Track
TabRail.BorderSizePixel = 0
TabRail.LayoutOrder = 2
TabRail.Parent = Content
Instance.new("UICorner", TabRail).CornerRadius = UDim.new(0, 8)
addStroke(TabRail, UI_C.Line, 1)

local TabPill = Instance.new("Frame")
TabPill.Size = UDim2.new(1 / #TAB_ORDER, -6, 1, -6)
TabPill.Position = UDim2.new(0, 3, 0, 3)
TabPill.BackgroundColor3 = UI_C.Surface
TabPill.BorderSizePixel = 0
TabPill.ZIndex = 1
TabPill.Parent = TabRail
Instance.new("UICorner", TabPill).CornerRadius = UDim.new(0, 5)
addStroke(TabPill, UI_C.BorderHi, 1)

local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, 0, 0, 0)
PagesContainer.AutomaticSize = Enum.AutomaticSize.Y
PagesContainer.BackgroundTransparency = 1
PagesContainer.LayoutOrder = 3
PagesContainer.Parent = Content

local function makePage(name)
	local p = Instance.new("Frame")
	p.Size = UDim2.new(1, 0, 0, 0)
	p.AutomaticSize = Enum.AutomaticSize.Y
	p.BackgroundTransparency = 1
	p.Visible = (name == ActiveTab)
	p.Parent = PagesContainer
	local l = Instance.new("UIListLayout", p)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 0)
	Pages[name] = p
	return p
end

local function selectTab(name, instant)
	ActiveTab = name
	local idx = table.find(TAB_ORDER, name) or 1
	for tName, btn in pairs(Tabs) do
		local active = (tName == name)
		btn.TextColor3 = active and UI_C.Chalk or UI_C.Ash
		btn.Font = active and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	for pName, page in pairs(Pages) do
		page.Visible = (pName == name)
	end
	local targetPos = UDim2.new((idx - 1) / #TAB_ORDER, 3, 0, 3)
	if instant then TabPill.Position = targetPos
	else TweenService:Create(TabPill, TWEEN_UI, { Position = targetPos }):Play() end
end

for idx, name in ipairs(TAB_ORDER) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #TAB_ORDER, 0, 1, 0)
	btn.Position = UDim2.new((idx - 1) / #TAB_ORDER, 0, 0, 0)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.ZIndex = 2
	btn.TextSize = 11
	btn.Text = name
	btn.Parent = TabRail
	Tabs[name] = btn
	makePage(name)
	attachPress(btn)
	btn.Activated:Connect(function() selectTab(name, false) end)
end
selectTab("QUADRA", true)

-- Section labels + switches
local function makeSection(parent, text, order)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 22)
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = order
	wrap.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -4, 1, 0)
	lbl.Position = UDim2.fromOffset(2, 2)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = UI_C.Lime
	lbl.Parent = wrap
	lbl.Text = text
end

local ToggleSetters = {}

local function makeToggle(parent, key, label, sub, initial, order, showRule, onToggle)
	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, 0, 0, 50)
	Row.BackgroundColor3 = UI_C.Ink
	Row.AutoButtonColor = false
	Row.Text = ""
	Row.LayoutOrder = order
	Row.Parent = parent
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 7)

	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, -62, 0, 18)
	L.Position = UDim2.fromOffset(7, 7)
	L.BackgroundTransparency = 1
	L.Font = Enum.Font.GothamBold
	L.TextSize = 12
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.TextColor3 = UI_C.Chalk
	L.Text = label
	L.Parent = Row

	local S = Instance.new("TextLabel")
	S.Size = UDim2.new(1, -62, 0, 14)
	S.Position = UDim2.fromOffset(7, 26)
	S.BackgroundTransparency = 1
	S.Font = Enum.Font.Gotham
	S.TextSize = 10
	S.TextXAlignment = Enum.TextXAlignment.Left
	S.TextColor3 = UI_C.Ash
	S.Text = sub
	S.Parent = Row

	local Track = Instance.new("Frame")
	Track.Size = UDim2.fromOffset(40, 20)
	Track.Position = UDim2.new(1, -46, 0.5, -10)
	Track.BorderSizePixel = 0
	Track.Parent = Row
	Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.fromOffset(14, 14)
	Knob.BorderSizePixel = 0
	Knob.BackgroundColor3 = UI_C.Chalk
	Knob.Parent = Track
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	if showRule ~= false then
		local Rule = Instance.new("Frame")
		Rule.Size = UDim2.new(1, -8, 0, 1)
		Rule.Position = UDim2.new(0, 4, 1, -1)
		Rule.BackgroundColor3 = UI_C.Line
		Rule.BorderSizePixel = 0
		Rule.Parent = Row
	end

	local val = initial
	local function paint(instant)
		local targetColor = val and UI_C.Lime or UI_C.KnobOff
		local targetPos = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		if instant then
			Track.BackgroundColor3 = targetColor
			Knob.Position = targetPos
		else
			TweenService:Create(Track, TWEEN_FAST, { BackgroundColor3 = targetColor }):Play()
			TweenService:Create(Knob, TWEEN_FAST, { Position = targetPos }):Play()
		end
	end
	paint(true)

	local function setVal(newV)
		val = newV
		onToggle(val)
		pcall(paint, false)
	end
	if key then ToggleSetters[key] = setVal end
	GENV.__YDX_BBALL_SET = ToggleSetters

	trackConn(Row.MouseEnter:Connect(function()
		TweenService:Create(Row, TWEEN_FAST, { BackgroundColor3 = UI_C.Hover }):Play()
	end))
	trackConn(Row.MouseLeave:Connect(function()
		TweenService:Create(Row, TWEEN_FAST, { BackgroundColor3 = UI_C.Ink }):Play()
	end))
	Row.Activated:Connect(function() setVal(not val) end)
end

local function makeActionBtn(parent, text, fillColor, textColor, strokeColor, order, onClick)
	local Wrap = Instance.new("Frame")
	Wrap.Size = UDim2.new(1, 0, 0, 46)
	Wrap.BackgroundTransparency = 1
	Wrap.LayoutOrder = order
	Wrap.Parent = parent
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 34)
	Btn.Position = UDim2.fromOffset(0, 6)
	Btn.BackgroundColor3 = fillColor
	Btn.AutoButtonColor = false
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 12
	Btn.TextColor3 = textColor
	Btn.Text = text
	Btn.Parent = Wrap
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 7)
	if strokeColor then addStroke(Btn, strokeColor, 1) end
	attachPress(Btn)
	Btn.Activated:Connect(function() onClick(Btn) end)
	return Btn
end

-- === QUADRA ===
local PGame = Pages.QUADRA
makeSection(PGame, "ARREMESSO E ROBO", 1)
makeToggle(PGame, "AutoGreen", "Auto green no arremesso", "Solta no pico verde exato", CFG.AutoGreen, 2, true, function(v)
	CFG.AutoGreen = v
	STATE.LastShotStatus = v and "READY" or "GREEN OFF"
	if not v then STATE.ChargeRatio = 0 end
	STATE.Dirty = true
	savePreset()
end)
makeToggle(PGame, "AutoPlay", "Bot automatico [B]", "Ataque, defesa, toco e roubo", CFG.AutoPlay, 3, true, function(v)
	CFG.AutoPlay = v
	BotMem.botHolding = false
	StatusDot.BackgroundColor3 = v and UI_C.Gold or UI_C.Copper
	STATE.BotAction = v and "ACTIVE" or "STANDBY"
	STATE.Dirty = true
	savePreset()
end)

local BotStatusLbl
do
	local StyleRow = Instance.new("Frame")
	StyleRow.Size = UDim2.new(1, 0, 0, 46)
	StyleRow.BackgroundTransparency = 1
	StyleRow.LayoutOrder = 4
	StyleRow.Parent = PGame
	BotStatusLbl = Instance.new("TextLabel")
	BotStatusLbl.Size = UDim2.new(1, -122, 1, 0)
	BotStatusLbl.Position = UDim2.fromOffset(6, 0)
	BotStatusLbl.BackgroundTransparency = 1
	BotStatusLbl.Font = Enum.Font.GothamMedium
	BotStatusLbl.TextSize = 11
	BotStatusLbl.TextXAlignment = Enum.TextXAlignment.Left
	BotStatusLbl.TextColor3 = UI_C.Gold
	BotStatusLbl.Text = "BOT: STANDBY"
	BotStatusLbl.Parent = StyleRow
	local StyleBtn = Instance.new("TextButton")
	StyleBtn.Size = UDim2.fromOffset(108, 26)
	StyleBtn.Position = UDim2.new(1, -110, 0.5, -13)
	StyleBtn.BackgroundColor3 = UI_C.Surface
	StyleBtn.AutoButtonColor = false
	StyleBtn.Font = Enum.Font.GothamBold
	StyleBtn.TextSize = 10
	StyleBtn.TextColor3 = UI_C.Chalk
	StyleBtn.Text = CFG.BotStyle .. " >"
	StyleBtn.Parent = StyleRow
	Instance.new("UICorner", StyleBtn).CornerRadius = UDim.new(0, 6)
	addStroke(StyleBtn, UI_C.BorderHi, 1)
	attachPress(StyleBtn)
	local Rule = Instance.new("Frame")
	Rule.Size = UDim2.new(1, -8, 0, 1)
	Rule.Position = UDim2.new(0, 4, 1, -1)
	Rule.BackgroundColor3 = UI_C.Line
	Rule.BorderSizePixel = 0
	Rule.Parent = StyleRow
	local STYLES_ORDER = { "SMART PRO", "3PT HUNTER", "SLASHER" }
	StyleBtn.Activated:Connect(function()
		local idx = table.find(STYLES_ORDER, CFG.BotStyle) or 1
		CFG.BotStyle = STYLES_ORDER[(idx % #STYLES_ORDER) + 1]
		StyleBtn.Text = CFG.BotStyle .. " >"
		STATE.Dirty = true
		savePreset()
	end)
end
makeToggle(PGame, "BotSmartPass", "Passe inteligente", "Encontra companheiros livres", CFG.BotSmartPass, 5, true, function(v)
	CFG.BotSmartPass = v
	savePreset()
end)
makeToggle(PGame, "BotAbilities", "Habilidades automaticas", "Ativa buffs no momento ideal", CFG.BotAbilities, 6, false, function(v)
	CFG.BotAbilities = v
	savePreset()
end)
makeToggle(PGame, "RageMode", "RAGE MODE - super block", "Salta e cola na frente de quem arremessa", CFG.RageMode, 7, false, function(v)
	CFG.RageMode = v
	setRageHitbox(v)
	if v and not CFG.AutoPlay then
		if ToggleSetters.AutoPlay then ToggleSetters.AutoPlay(true) else CFG.AutoPlay = true end
	end
	STATE.BotAction = v and "RAGE: ARMED" or "Standby"
	STATE.Dirty = true
	savePreset()
end)

-- === ARMARIO ===
local PUnlocks = Pages.ARMARIO
makeSection(PUnlocks, "COSMETICOS E PASSES", 1)
makeToggle(PUnlocks, "UnlockCosmetics", "Liberar cosmeticos", "Bolas, scoreFX e animacoes", CFG.UnlockCosmetics, 2, true, function(v)
	CFG.UnlockCosmetics = v
	applyAllUnlocks()
	enforceSavedCosmetics(true)
	savePreset()
end)
makeToggle(PUnlocks, "UnlockPasses", "Gamepasses do locker", "Instant Spin e Open All", CFG.UnlockPasses, 3, true, function(v)
	CFG.UnlockPasses = v
	applyAllUnlocks()
	savePreset()
end)
makeToggle(PUnlocks, "AutoSkipSpin", "Pular espera da roleta", "Avanca a animacao de giro", CFG.AutoSkipSpin, 4, false, function(v)
	CFG.AutoSkipSpin = v
	savePreset()
end)
local SavedLbl
do
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 30)
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = 5
	wrap.Parent = PUnlocks
	SavedLbl = Instance.new("TextLabel")
	SavedLbl.Size = UDim2.new(1, -12, 1, 0)
	SavedLbl.Position = UDim2.fromOffset(6, 0)
	SavedLbl.BackgroundTransparency = 1
	SavedLbl.Font = Enum.Font.Gotham
	SavedLbl.TextSize = 10
	SavedLbl.TextXAlignment = Enum.TextXAlignment.Left
	SavedLbl.TextTruncate = Enum.TextTruncate.AtEnd
	SavedLbl.TextColor3 = UI_C.Ash
	SavedLbl.Text = "PRESET SALVO AO EQUIPAR"
	SavedLbl.Parent = wrap
end
makeActionBtn(PUnlocks, "ABRIR PACOTES DA MOCHILA", UI_C.Lime, UI_C.Ink, nil, 6, function(OpenBtn)
	OpenBtn.Text = "ABRINDO..."
	task.spawn(function()
		local r = Profile.call("openAll")
		if r and r.ok then
			OpenBtn.Text = "ABERTOS " .. tostring(#(r.results or {})) .. "!"
		else
			OpenBtn.Text = tostring((r and r.msg) or "SEM PACOTES")
		end
		task.wait(1.6)
		if OpenBtn and OpenBtn.Parent then OpenBtn.Text = "ABRIR PACOTES DA MOCHILA" end
	end)
end)

-- === SISTEMA ===
local PSettings = Pages.SISTEMA
makeSection(PSettings, "CONTROLES E MANUTENCAO", 1)
do
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 48)
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = 2
	wrap.Parent = PSettings
	local txt = Instance.new("TextLabel")
	txt.Size = UDim2.new(1, -12, 1, 0)
	txt.Position = UDim2.fromOffset(6, 0)
	txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.Gotham
	txt.TextSize = 11
	txt.TextWrapped = true
	txt.TextXAlignment = Enum.TextXAlignment.Left
	txt.TextColor3 = UI_C.Ash
	txt.Text = "RShift mostra ou oculta o painel. B liga ou desliga o bot.\nCosmeticos aplicam no locker e nas partidas."
	txt.Parent = wrap
end
makeActionBtn(PSettings, "ZERAR CONTADOR DE GREENS", UI_C.Surface, UI_C.Chalk, UI_C.Line, 3, function()
	STATE.GreensHit = 0
	STATE.ShotsTaken = 0
	STATE.LastShotStatus = "COUNTER RESET"
	STATE.ChargeRatio = 0
	STATE.Dirty = true
end)
makeActionBtn(PSettings, "DESCARREGAR E RESTAURAR", UI_C.DangerBg, UI_C.DangerText, UI_C.DangerLine, 4, function()
	if GENV.__YDX_BBALL_CLEANUP then pcall(GENV.__YDX_BBALL_CLEANUP) end
end)

TweenService:Create(MainScale, TWEEN_UI, { Scale = 1 }):Play()

MinBtn.Activated:Connect(function()
	CFG.Minimized = not CFG.Minimized
	Content.Visible = not CFG.Minimized
	MinBtn.Text = CFG.Minimized and "+" or "-"
end)
-- Safe elevated heartbeat: cosmetic watchdog + throttled UI text sync
local LastCosmWatch = 0
trackConn(RunService.Heartbeat:Connect(function()
	if not STATE.Running then return end
	local now = os.clock()
	if CFG.UnlockCosmetics and (now - LastCosmWatch) > 0.5 then
		LastCosmWatch = now
		pcall(enforceSavedCosmetics, false)
	end
	if not STATE.Dirty then return end
	STATE.Dirty = false
	pcall(function()
		if ShotStatusLbl and ShotStatusLbl.Parent then
			ShotStatusLbl.Text = tostring(STATE.LastShotStatus)
		end
		if GreensCountLbl and GreensCountLbl.Parent then
			GreensCountLbl.Text = string.format("GREENS THIS SESSION  %d", STATE.GreensHit)
		end
		if MeterFill and MeterFill.Parent then
			local ratio = math.clamp(STATE.ChargeRatio or 0, 0, 1)
			MeterFill.Size = UDim2.new(ratio, 0, 1, 0)
			MeterFill.BackgroundColor3 = STATE.LastShotStatus:find("GREEN") and UI_C.Gold or UI_C.Copper
		end
		if BotStatusLbl and BotStatusLbl.Parent then
			BotStatusLbl.Text = "BOT: " .. tostring(STATE.BotAction)
		end
		if MiniStatLbl and MiniStatLbl.Parent then
			MiniStatLbl.Text = CFG.RageMode
				and string.format("RAGE / BOT %s", CFG.AutoPlay and CFG.BotStyle or "OFF")
				or string.format("GREEN %s / BOT %s", CFG.AutoGreen and "ON" or "OFF", CFG.AutoPlay and CFG.BotStyle or "OFF")
		end
		if StatusDot and StatusDot.Parent then
			StatusDot.BackgroundColor3 = CFG.AutoPlay and UI_C.Gold or UI_C.Copper
		end
		if SavedLbl and SavedLbl.Parent then
			SavedLbl.Text = string.format("PRESET  BALL=%s  FX=%s  ANIM=%s",
				tostring(LocalEquipped.ball or "Default"),
				tostring(LocalEquipped.scorefx or "Default"),
				tostring(LocalEquipped.anim or "Default"))
		end
	end)
end))

-- Keybinds: [RightShift] show/hide UI, [B] quick toggle bot
trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		CFG.GuiVisible = not CFG.GuiVisible
		if CFG.GuiVisible then
			MainScale.Scale = 0.96
			Main.Visible = true
			TweenService:Create(MainScale, TWEEN_UI, { Scale = 1 }):Play()
		else
			Main.Visible = false
		end
	elseif inp.KeyCode == Enum.KeyCode.B then
		if ToggleSetters.AutoPlay then
			ToggleSetters.AutoPlay(not CFG.AutoPlay)
		else
			CFG.AutoPlay = not CFG.AutoPlay
		end
	end
end))

-- Cleanup / Restore
GENV.__YDX_BBALL_CLEANUP = function()
	STATE.Running = false
	setRageHitbox(false)
	for _, c in ipairs(Connections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(Connections)
	if ORIG then
		Profile.call = ORIG.ProfileCall
		FX.meter = ORIG.FXMeter
		if ORIG.FXFlash then FX.flash = ORIG.FXFlash end
		if ORIG.FXCourt then FX.court = ORIG.FXCourt end
		if ORIG.SimPredictOwn then Sim.predictOwn = ORIG.SimPredictOwn end
		Input.poll = ORIG.InputPoll
		Cosmetics.resolve = ORIG.CosmeticsResolve
	end
	if SG and SG.Parent then
		SG:Destroy()
	end
end

setRageHitbox(CFG.RageMode)
applyAllUnlocks()
enforceSavedCosmetics(true)
task.spawn(function()
	for _, kind in ipairs({ "ball", "scorefx", "anim" }) do
		local eq = LocalEquipped[kind]
		if eq ~= nil and BACKUP.Owned and (tonumber(BACKUP.Owned[eq]) or 0) >= 1 then
			pcall(ORIG.ProfileCall, "equipCosmetic", kind, eq == "" and "@default" or eq)
		end
	end
end)
print("[BasketballDuels] v5 Loaded! Pro Bag/Spin/Floater + Smart Steal/Block + Team AI + Auto Green.")
