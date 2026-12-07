-- Basketball Duels - Cosmetics & Gamepasses Unlock All + Auto Green
-- PlaceId: 134954408729617 | GameId: 10773229738

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")

local LP = Players.LocalPlayer
while not LP do
	Players.PlayerAdded:Wait()
	LP = Players.LocalPlayer
end
local PlayerGui = LP:WaitForChild("PlayerGui", 10)
local Iso = ReplicatedStorage:WaitForChild("Iso", 15)

local Profile = require(Iso:WaitForChild("Profile"))
local Cosmetics = require(Iso:WaitForChild("Cosmetics"))
local ShopConfig = require(Iso:WaitForChild("ShopConfig"))
local Config = require(Iso:WaitForChild("Config"))
local Input = require(Iso:WaitForChild("Input"))
local FX = require(Iso:WaitForChild("FX"))
local Sim = require(Iso:WaitForChild("Sim"))

local C_Data
pcall(function()
	local Core = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Core"))
	C_Data = Core.GetController("C_Data")
end)

-- Persistent shared state across re-executions
local GENV = (getgenv and getgenv()) or _G
if GENV.__YDX_BBALL_CLEANUP then
	pcall(GENV.__YDX_BBALL_CLEANUP)
end

local CFG = {
	AutoGreen = true,
	GreenPct = 80, -- 80% = exact Config.FE (0.8)
	UnlockCosmetics = true,
	UnlockPasses = true,
	AutoSkipSpin = true,
	GuiVisible = true,
}

local STATE = {
	Running = true,
	LastShotStatus = "Idle",
	GreensHit = 0,
	OpeningBag = false,
}

-- Preserve original table functions across reloads
local ORIG = GENV.__YDX_BBALL_ORIG
if not ORIG then
	ORIG = {
		ProfileCall = Profile.call,
		FXMeter = FX.meter,
		InputPoll = Input.poll,
		CosmeticsResolve = Cosmetics.resolve,
	}
	GENV.__YDX_BBALL_ORIG = ORIG
end

-- Track real server data across reloads so toggling OFF restores cleanly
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

	-- Unlock Cosmetics (only cosmetics: ball, scorefx, anim)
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

	-- Unlock Gamepasses (Instant Spin + Open All Packs)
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

-- Helper to open all real packs currently in player's bag using server openPack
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
			if not res.ok then
				-- Keep trying others unless inventory empty
			end
		end
		task.wait(0.06)
	end
	STATE.OpeningBag = false

	if #results > 0 then
		return { ok = true, results = results }
	end
	return { ok = false, msg = lastErr or "Couldn't open packs" }
end

-- Hook Profile.call cleanly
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
		local okR, realRes = pcall(ORIG.ProfileCall, method, table.unpack(args, 1, args.n))
		if okR and type(realRes) == "table" and realRes.ok then
			LocalEquipped[kind] = nil
			applyCosmeticAttribute(kind, rawId)
			if type(realRes.profile) == "table" then
				syncReplicaData(realRes.profile)
			end
			patchLiveTablesOnly()
			safeFireProfileChanged()
			return realRes
		end
		-- Client-side equip for unlocked cosmetics
		if type(kind) == "string" and (kind == "ball" or kind == "scorefx" or kind == "anim") then
			local resolvedStored = rawId
			if rawId == "@random" then
				resolvedStored = Cosmetics.RANDOM
			elseif rawId == "@default" and kind == "scorefx" then
				resolvedStored = ""
			end
			LocalEquipped[kind] = resolvedStored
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

-- Hook Cosmetics.resolve so locally equipped cosmetics render in-match too
Cosmetics.resolve = function(plr, kind, round)
	if CFG.UnlockCosmetics and plr == LP and LocalEquipped[kind] ~= nil then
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

-- Enforce LocalEquipped attributes if server sync resets them while unlocked
for kind, attrName in pairs(Cosmetics.EQUIP_ATTR or {}) do
	trackConn(LP:GetAttributeChangedSignal(attrName):Connect(function()
		if not STATE.Running or not CFG.UnlockCosmetics then return end
		local eq = LocalEquipped[kind]
		if eq ~= nil then
			local cur = LP:GetAttribute(attrName)
			if cur ~= eq and eq ~= "" then
				task.defer(function()
					if STATE.Running and CFG.UnlockCosmetics and LocalEquipped[kind] == eq then
						applyCosmeticAttribute(kind, eq == Cosmetics.RANDOM and "@random" or eq)
					end
				end)
			end
		end
	end))
end

-- Keep replica/profile patched whenever game data updates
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

-- Auto-Skip Spin Reel watcher (for Instant Spin pass)
local IsoLocker = PlayerGui and PlayerGui:FindFirstChild("IsoLocker")
if IsoLocker then
	trackConn(IsoLocker:GetAttributeChangedSignal("Rolling"):Connect(function()
		if not (STATE.Running and CFG.UnlockPasses and CFG.AutoSkipSpin) then return end
		if IsoLocker:GetAttribute("Rolling") == true then
			task.delay(0.05, function()
				if not (STATE.Running and CFG.UnlockPasses and CFG.AutoSkipSpin) then return end
				local root = IsoLocker:FindFirstChild("Root")
				local skipBtn = root and root:FindFirstChild("Skip")
				if skipBtn and skipBtn.Visible then
					if firesignal then
						pcall(firesignal, skipBtn.Activated)
					end
				end
			end)
		end
	end))
end

-- =========================================================================
-- AUTO GREEN ENGINE
-- =========================================================================
-- Hooks FX.meter(playerState, simState, isLocal) & Input.poll().
-- Triggers Input.touchUp("Shoot") -> clears u5 & emits holdEnd at exact FE center
-- even if the player keeps physically holding Space / ButtonX / Touch Shoot!

local LastGatherTriggered = nil
local LastMeterRatio = 0
local PendingExactHeld = nil
local PendingExactAt = 0
local OnStatusUpdate = nil

FX.meter = function(pState, simState, isLocal)
	ORIG.FXMeter(pState, simState, isLocal)

	if not (STATE.Running and CFG.AutoGreen and isLocal) then return end
	if type(pState) ~= "table" or type(pState.gather) ~= "table" or pState.gather.oop then
		LastGatherTriggered = nil
		LastMeterRatio = 0
		return
	end

	local gather = pState.gather
	if gather == LastGatherTriggered then
		return
	end

	local fill = tonumber(gather.fill) or 0
	local t = tonumber(gather.t) or 0
	if fill <= 0.05 then return end

	local m = t / fill
	local targetRatio = math.clamp((CFG.GreenPct or 80) / 100, 0.70, 0.90)
	local delta = math.max(0, m - LastMeterRatio)
	LastMeterRatio = m

	-- Wait until past pump-fake threshold (ground) so normal pump-fakes work
	local canRelease = gather.jumped == true or t >= (gather.ground or 0)
	if not canRelease then
		STATE.LastShotStatus = string.format("Charging %.0f%%", math.clamp(m * 100, 0, 100))
		STATE.StatusDirty = true
		return
	end

	-- Lead by ~0.6 of one frame delta (capped cleanly) so we hit right on center
	local lead = math.clamp(delta * 0.6, 0.008, 0.022)
	if m >= (targetRatio - lead) then
		LastGatherTriggered = gather
		local exactHeld = math.max(gather.ground or 0, targetRatio * fill)
		PendingExactHeld = exactHeld
		PendingExactAt = os.clock()

		if type(FX.shown) == "table" and FX.shown.team == pState.team then
			FX.shown.t = exactHeld
			FX.shown.at = os.clock()
		end

		pcall(Input.touchUp, "Shoot")
		STATE.GreensHit = STATE.GreensHit + 1
		STATE.LastShotStatus = string.format("GREEN! (%.0f%%)", targetRatio * 100)
		STATE.StatusDirty = true
	else
		STATE.LastShotStatus = string.format("Charging %.0f%%", math.clamp(m * 100, 0, 100))
		STATE.StatusDirty = true
	end
end

Input.poll = function(...)
	local res = ORIG.InputPoll(...)
	if STATE.Running and CFG.AutoGreen and PendingExactHeld and (os.clock() - PendingExactAt) < 0.25 then
		if type(res) == "table" and type(res.actions) == "table" then
			for _, act in ipairs(res.actions) do
				if act.t == "holdEnd" then
					act.held = PendingExactHeld
					if type(FX.shown) == "table" then
						FX.shown.t = PendingExactHeld
						FX.shown.at = os.clock()
					end
					PendingExactHeld = nil
					break
				end
			end
		end
	elseif PendingExactHeld and (os.clock() - PendingExactAt) >= 0.25 then
		PendingExactHeld = nil
	end
	return res
end

-- =========================================================================
-- CLEAN DRAGGABLE GUI ([RightShift])
-- =========================================================================
local guiCandidates = {}
if gethui then
	local okG, h = pcall(gethui)
	if okG and typeof(h) == "Instance" then
		table.insert(guiCandidates, h)
	end
end
pcall(function()
	if CoreGui then table.insert(guiCandidates, CoreGui) end
end)
if PlayerGui then
	table.insert(guiCandidates, PlayerGui)
end

for _, parent in ipairs(guiCandidates) do
	pcall(function()
		local old = parent:FindFirstChild("YdxBballDuelsUI")
		if old then old:Destroy() end
	end)
end

local SG = Instance.new("ScreenGui")
SG.Name = "YdxBballDuelsUI"
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local parented = false
for _, parent in ipairs(guiCandidates) do
	local okP = pcall(function()
		SG.Parent = parent
	end)
	if okP and SG.Parent == parent then
		parented = true
		break
	end
end
if not parented and PlayerGui then
	SG.Parent = PlayerGui
end

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(308, 344)
Main.Position = UDim2.new(0, 22, 0.5, -172)
Main.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
Main.BorderSizePixel = 0
Main.Parent = SG

local MainCorner = Instance.new("UICorner", Main)
MainCorner.CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(48, 226, 150)
MainStroke.Thickness = 1.4
MainStroke.Transparency = 0.25

-- Top Header (Draggable)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 42)
Header.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
Header.BorderSizePixel = 0
Header.Parent = Main
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 12)

local HeaderFix = Instance.new("Frame")
HeaderFix.Size = UDim2.new(1, 0, 0, 12)
HeaderFix.Position = UDim2.new(0, 0, 1, -12)
HeaderFix.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
HeaderFix.BorderSizePixel = 0
HeaderFix.Parent = Header

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -90, 1, 0)
TitleLbl.Position = UDim2.fromOffset(14, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = Color3.fromRGB(240, 246, 255)
TitleLbl.Text = "BASKETBALL DUELS"
TitleLbl.Parent = Header

local SubTag = Instance.new("TextLabel")
SubTag.Size = UDim2.fromOffset(82, 20)
SubTag.Position = UDim2.new(1, -92, 0.5, -10)
SubTag.BackgroundColor3 = Color3.fromRGB(28, 36, 48)
SubTag.Font = Enum.Font.GothamBold
SubTag.TextSize = 10
SubTag.TextColor3 = Color3.fromRGB(80, 245, 165)
SubTag.Text = "[RightShift]"
SubTag.Parent = Header
Instance.new("UICorner", SubTag).CornerRadius = UDim.new(0, 6)

-- Drag logic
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

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1, -20, 1, -54)
Body.Position = UDim2.fromOffset(10, 48)
Body.BackgroundTransparency = 1
Body.Parent = Main

local Layout = Instance.new("UIListLayout", Body)
Layout.Padding = UDim.new(0, 8)
Layout.SortOrder = Enum.SortOrder.LayoutOrder

local function makeSectionLabel(text, order)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 16)
	lbl.BackgroundTransparency = 1
	lbl.LayoutOrder = order
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(130, 150, 175)
	lbl.Text = string.upper(text)
	lbl.Parent = Body
end

local function makeToggleRow(label, sub, initial, order, onToggle)
	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, 0, 0, 42)
	Row.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	Row.AutoButtonColor = false
	Row.Text = ""
	Row.LayoutOrder = order
	Row.Parent = Body
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 9)

	local St = Instance.new("UIStroke", Row)
	St.Color = Color3.fromRGB(45, 55, 72)
	St.Thickness = 1

	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, -74, 0, 18)
	L.Position = UDim2.fromOffset(12, 5)
	L.BackgroundTransparency = 1
	L.Font = Enum.Font.GothamBold
	L.TextSize = 13
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.TextColor3 = Color3.fromRGB(238, 244, 255)
	L.Text = label
	L.Parent = Row

	local S = Instance.new("TextLabel")
	S.Size = UDim2.new(1, -74, 0, 14)
	S.Position = UDim2.fromOffset(12, 23)
	S.BackgroundTransparency = 1
	S.Font = Enum.Font.Gotham
	S.TextSize = 10
	S.TextXAlignment = Enum.TextXAlignment.Left
	S.TextColor3 = Color3.fromRGB(145, 162, 185)
	S.Text = sub
	S.Parent = Row

	local Pill = Instance.new("Frame")
	Pill.Size = UDim2.fromOffset(48, 22)
	Pill.Position = UDim2.new(1, -58, 0.5, -11)
	Pill.BorderSizePixel = 0
	Pill.Parent = Row
	Instance.new("UICorner", Pill).CornerRadius = UDim.new(1, 0)

	local PillLbl = Instance.new("TextLabel")
	PillLbl.Size = UDim2.fromScale(1, 1)
	PillLbl.BackgroundTransparency = 1
	PillLbl.Font = Enum.Font.GothamBold
	PillLbl.TextSize = 11
	PillLbl.Parent = Pill

	local val = initial
	local function paint()
		if val then
			Pill.BackgroundColor3 = Color3.fromRGB(46, 214, 138)
			PillLbl.TextColor3 = Color3.fromRGB(12, 18, 22)
			PillLbl.Text = "ON"
			St.Color = Color3.fromRGB(46, 214, 138)
			St.Transparency = 0.45
		else
			Pill.BackgroundColor3 = Color3.fromRGB(44, 50, 66)
			PillLbl.TextColor3 = Color3.fromRGB(170, 180, 200)
			PillLbl.Text = "OFF"
			St.Color = Color3.fromRGB(45, 55, 72)
			St.Transparency = 0
		end
	end
	paint()

	Row.Activated:Connect(function()
		val = not val
		paint()
		onToggle(val)
	end)
end

-- Section 1: Shooting / Auto Green
makeSectionLabel("Shooting", 1)
makeToggleRow("Auto Green (Anti-Hold)", "Releases right on Green even while held", CFG.AutoGreen, 2, function(v)
	CFG.AutoGreen = v
	STATE.LastShotStatus = v and "Ready" or "Auto Green OFF"
	if OnStatusUpdate then OnStatusUpdate() end
end)

-- Timing Target adjuster + Live status row
local TimingCard = Instance.new("Frame")
TimingCard.Size = UDim2.new(1, 0, 0, 38)
TimingCard.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
TimingCard.BorderSizePixel = 0
TimingCard.LayoutOrder = 3
TimingCard.Parent = Body
Instance.new("UICorner", TimingCard).CornerRadius = UDim.new(0, 9)

local StatusLbl = Instance.new("TextLabel")
StatusLbl.Size = UDim2.new(1, -118, 1, 0)
StatusLbl.Position = UDim2.fromOffset(12, 0)
StatusLbl.BackgroundTransparency = 1
StatusLbl.Font = Enum.Font.GothamMedium
StatusLbl.TextSize = 11
StatusLbl.TextXAlignment = Enum.TextXAlignment.Left
StatusLbl.TextColor3 = Color3.fromRGB(80, 245, 165)
StatusLbl.Text = "Shot: Ready | Greens: 0"
StatusLbl.Parent = TimingCard

OnStatusUpdate = function()
	pcall(function()
		if StatusLbl and StatusLbl.Parent then
			StatusLbl.Text = string.format("%s | Greens: %d", STATE.LastShotStatus, STATE.GreensHit)
		end
	end)
end

trackConn(RunService.Heartbeat:Connect(function()
	if not STATE.Running then return end
	if STATE.StatusDirty then
		STATE.StatusDirty = false
		OnStatusUpdate()
	end
end))

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.fromOffset(24, 24)
MinusBtn.Position = UDim2.new(1, -108, 0.5, -12)
MinusBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
MinusBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
MinusBtn.Text = "-"
MinusBtn.Parent = TimingCard
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

local PctLbl = Instance.new("TextLabel")
PctLbl.Size = UDim2.fromOffset(46, 24)
PctLbl.Position = UDim2.new(1, -80, 0.5, -12)
PctLbl.BackgroundTransparency = 1
PctLbl.Font = Enum.Font.GothamBold
PctLbl.TextSize = 12
PctLbl.TextColor3 = Color3.fromRGB(240, 246, 255)
PctLbl.Text = tostring(CFG.GreenPct) .. "%"
PctLbl.Parent = TimingCard

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.fromOffset(24, 24)
PlusBtn.Position = UDim2.new(1, -32, 0.5, -12)
PlusBtn.BackgroundColor3 = Color3.fromRGB(34, 40, 56)
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
PlusBtn.TextColor3 = Color3.fromRGB(220, 230, 245)
PlusBtn.Text = "+"
PlusBtn.Parent = TimingCard
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

MinusBtn.Activated:Connect(function()
	CFG.GreenPct = math.clamp(CFG.GreenPct - 1, 74, 86)
	PctLbl.Text = tostring(CFG.GreenPct) .. "%"
end)
PlusBtn.Activated:Connect(function()
	CFG.GreenPct = math.clamp(CFG.GreenPct + 1, 74, 86)
	PctLbl.Text = tostring(CFG.GreenPct) .. "%"
end)

-- Section 2: Cosmetics & Gamepasses Unlock All
makeSectionLabel("Unlock All (Cosmetics & Gamepasses)", 4)

makeToggleRow("Unlock All Cosmetics", "61 Balls + 44 ScoreFX + 18 Anim Packs", CFG.UnlockCosmetics, 5, function(v)
	CFG.UnlockCosmetics = v
	applyAllUnlocks()
end)

makeToggleRow("Unlock Gamepasses", "Instant Spin + Open All Packs", CFG.UnlockPasses, 6, function(v)
	CFG.UnlockPasses = v
	applyAllUnlocks()
end)

makeToggleRow("Auto-Skip Spin Reel", "Skips Locker spin wait with Instant Spin", CFG.AutoSkipSpin, 7, function(v)
	CFG.AutoSkipSpin = v
end)

-- Action button: Open All Bag Packs now
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(1, 0, 0, 36)
OpenBtn.BackgroundColor3 = Color3.fromRGB(42, 185, 122)
OpenBtn.Font = Enum.Font.GothamBold
OpenBtn.TextSize = 13
OpenBtn.TextColor3 = Color3.fromRGB(10, 16, 18)
OpenBtn.Text = "OPEN ALL BAG PACKS NOW"
OpenBtn.LayoutOrder = 8
OpenBtn.Parent = Body
Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(0, 9)

OpenBtn.Activated:Connect(function()
	OpenBtn.Text = "OPENING PACKS..."
	task.spawn(function()
		local r = Profile.call("openAll")
		if r and r.ok then
			OpenBtn.Text = "OPENED " .. tostring(#(r.results or {})) .. " PACK(S)!"
		else
			OpenBtn.Text = tostring((r and r.msg) or "NO PACKS IN BAG")
		end
		task.wait(1.6)
		if OpenBtn and OpenBtn.Parent then
			OpenBtn.Text = "OPEN ALL BAG PACKS NOW"
		end
	end)
end)

-- Keybind [RightShift]
trackConn(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift then
		CFG.GuiVisible = not CFG.GuiVisible
		Main.Visible = CFG.GuiVisible
	end
end))

-- Cleanup on re-inject or unload
GENV.__YDX_BBALL_CLEANUP = function()
	STATE.Running = false
	for _, c in ipairs(Connections) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(Connections)
	if ORIG then
		Profile.call = ORIG.ProfileCall
		FX.meter = ORIG.FXMeter
		Input.poll = ORIG.InputPoll
		Cosmetics.resolve = ORIG.CosmeticsResolve
	end
	if SG and SG.Parent then
		SG:Destroy()
	end
end

-- Initial Unlock Application
applyAllUnlocks()
print("[BasketballDuels] Loaded! Unlock All (Cosmetics & Gamepasses) + Auto Green Ready.")
