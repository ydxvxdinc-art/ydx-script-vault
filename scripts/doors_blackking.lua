local s1 = "https://raw.githubusercontent.com/DarkDoorsKing/Gui/main/"
local lib = loadstring(game:HttpGet(s1 .. "Library"))()
local lib2 = loadstring(game:HttpGet(s1 .. "ThemeManager"))()
local lib3 = loadstring(game:HttpGet(s1 .. "SaveManager"))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local ProximityPromptService = game:GetService("ProximityPromptService")

local LocalPlayer = Players.LocalPlayer

-- Safe Floor & LatestRoom accessors (never crash if GameData or Floor hasn't loaded yet)
local function GetFloor()
	local GameData = ReplicatedStorage:FindFirstChild("GameData") or ReplicatedStorage:WaitForChild("GameData", 5)
	if not GameData then
		return "Hotel"
	end
	local Floor = GameData:FindFirstChild("Floor") or GameData:WaitForChild("Floor", 5)
	if not Floor or type(Floor.Value) ~= "string" or Floor.Value == "" then
		return "Hotel"
	end
	return Floor.Value
end

local function GetLatestRoom()
	local GameData = ReplicatedStorage:FindFirstChild("GameData")
	local LatestRoom = GameData and GameData:FindFirstChild("LatestRoom")
	return (LatestRoom and LatestRoom.Value) or 0
end

local function GetRemoteFolder()
	local folderName = _G.Remote or "RemotesFolder"
	return ReplicatedStorage:FindFirstChild(folderName)
		or ReplicatedStorage:FindFirstChild("RemotesFolder")
		or ReplicatedStorage:FindFirstChild("EntityInfo")
end

local function FireDoorsRemote(remoteName, ...)
	local folder = GetRemoteFolder()
	local rem = folder and folder:FindFirstChild(remoteName)
	if rem and rem:IsA("RemoteEvent") then
		rem:FireServer(...)
	end
end

local FloorName = GetFloor()

lib:Notify("BlackKing : Loading Gui")
task.wait(0.5)
lib:Notify("Welcome to BlackKing  " .. LocalPlayer.DisplayName)
lib:Notify("Blackking Doors Rework!")

pcall(function()
	local Sound = Instance.new("Sound")
	Sound.Parent = game:GetService("SoundService")
	Sound.SoundId = "rbxassetid://4590662766"
	Sound.Volume = 5
	Sound.PlayOnRemove = true
	Sound:Destroy()
end)

local v6 = lib:CreateWindow({
	Title = "[ Rework! ] Blackking | Doors : " .. tostring(FloorName) .. " | " .. LocalPlayer.DisplayName,
	Center = true,
	AutoShow = true,
	ShowCustomCursor = false,
	TabPadding = 5,
	MenuFadeTime = 0.2
})

local v7 = false
_G.Remote = "RemotesFolder"

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

local function setupCharacterCollisionAndEvents(char)
	if not char then return end
	Character = char
	task.spawn(function()
		local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
		if hum then
			hum:GetPropertyChangedSignal("Health"):Connect(function()
				pcall(function()
					if hum.Health ~= 0 then
						return
					end

					local function ReviveCallback(p1)
						if p1 == "Yes" then
							FireDoorsRemote("Revive")
						end
					end

					local BindableFunction = Instance.new("BindableFunction")
					BindableFunction.OnInvoke = ReviveCallback
					game:GetService("StarterGui"):SetCore("SendNotification", {
						Title = "You Want to Revive?",
						Text = "(Not Free)",
						Duration = 60,
						Button1 = "Yes",
						Button2 = "No",
						Icon = "rbxassetid://",
						Callback = BindableFunction
					})
				end)
			end)

			hum.Changed:Connect(function(p7)
				pcall(function()
					if p7 ~= "JumpHeight" or not _G.EnableJump then
						return
					end
					hum.JumpHeight = _G.JumpPower
				end)
			end)
		end

		-- Safely wait for or fallback on Character.Collision (prevents "Collision is not a valid member of Model" crash!)
		local col = char:FindFirstChild("Collision") or char:WaitForChild("Collision", 5)
		if col and not char:FindFirstChild("DumbCollision") then
			pcall(function()
				local clone = col:Clone()
				clone.CanCollide = false
				clone.Name = "DumbCollision"
				clone.Massless = true
				clone.Parent = char
			end)
		end
	end)
end

setupCharacterCollisionAndEvents(Character)
LocalPlayer.CharacterAdded:Connect(setupCharacterCollisionAndEvents)

local function v12()
	_G.entitynames = {
		"RushMoving",
		"AmbushMoving",
		"Snare",
		"A60",
		"A120",
		"SeekMovingNewClone",
		"JeffTheKiller",
		"Eyes",
		"BackdoorRush",
		"BackdoorLookman"
	}
	_G.KeyColor = Color3.fromRGB(0, 255, 230)
	_G.LeverColor = Color3.fromRGB(0, 255, 230)
	_G.BookColor = Color3.fromRGB(0, 25, 255)
	_G.BreakerColor = Color3.fromRGB(0, 25, 255)
	_G.SelectSpeedBoost = "SpeedBoostBehind"
	_G.CaptionText = "Welcome to BlackKing"
	_G.CaptionTime = 5
	_G.CaptionId = "3848738542"
	_G.CaptionVolume = 5
	_G.JumpPower = 5
	_G.ThirdPersonMove = 0
	_G.ThirdPersonDistanceZoom = 10
	_G.SelectBoots = 6
	_G.FieldOfViewe = 70
	_G.DistanceInteract = 14.5
	_G.DoorsColor = Color3.fromRGB(5, 255, 0)
	_G.FakeDoorsColor = Color3.fromRGB(255, 0, 0)
	_G.FuseColor = Color3.fromRGB(0, 255, 230)
	_G.GuidingLightColor = Color3.fromRGB(0, 255, 230)
	_G.EntityColor = Color3.fromRGB(255, 0, 0)
	_G.PlayersColor = Color3.fromRGB(5, 255, 0)
	_G.GeneratorColor = Color3.fromRGB(203, 255, 0)
	_G.LockerColor = Color3.fromRGB(56, 127, 0)
	_G.ItemColor = Color3.fromRGB(0, 255, 230)
	_G.AnchorColor = Color3.fromRGB(73, 0, 255)
	_G.WaterPumpColor = Color3.fromRGB(73, 0, 255)
	_G.Itemshop = "Lockpick"
	_G.ItemNumber = 1
	_G.chattext = "Has Spawn"
	_G.VersionBypassSpeed = "Version2"
	_G.SelectPlayer = LocalPlayer.Name
	_G.BackpackSelect = "Character"
	_G.FillTransparency = 0.9
	_G.OutlineTransparency = 0
	_G.DelayHide = 1
	_G.KeyEsp = false
	_G.AutoCompleteBreaker = false
	_G.EspLever = false
	_G.EspBreaker = false
	_G.EspBook = false
	_G.PadLock = false
	_G.BypassAntiCheatBest = false
	_G.AnchorAuto = false
	_G.CaptionNotification = false
	_G.LibraryNotification = false
	_G.HideHeartbeat = false
	_G.chat = false
	_G.NotifyEvent = false
	_G.BootsSpeed = false
	_G.noAcceleration = false
	_G.FullBright = false
	_G.IncreasedDistance = false
	_G.InteractNoclip = false
	_G.SeekBypass = false
	_G.BypassEyes = false
	_G.BypassScreech = false
	_G.BypassHalte = false
	_G.ShowKb = false
	_G.Highlight = false
	_G.Heartbeat = false
	_G.DoorsEsp = false
	_G.Text = false
	_G.AntiCheatv1 = false
	_G.AntiCheatv2 = false
	_G.EnableWalkSpeedBypassCheat = false
	_G.EnableInteract = false
	_G.EspEntity = false
	_G.EspPlayer = false
	_G.FuseEsp = false
	_G.GeneratorEsp = false
	_G.LockerEsp = false
	_G.ItemEsp = false
	_G.ThirdPersonEnabled = false
	_G.AnchorEsp = false
	_G.WaterPumpEsp = false
	_G.GuidingLightEsp = false
	_G.EnableJump = false
	_G.FieldOfView = false
	_G.CustomCursor = false
	_G.Noclip = false
	_G.SpamMinecart = false
	_G.bypassSnare = false
	_G.AntiLagLight = false
	_G.AutoHide = false
	_G.Nofallhide = false
	_G.CheckRush = false
	_G.SpamTool = false
	_G.figureheard = false
	_G.AntiLagSeek = false
	_G.StopLag = false
	_G.infcrucifix = false
	_G.InfItems = false
	_G.AutoLoot = false
	_G.Tpnextdoor = false
	_G.SeekObstructions = false
	_G.AutoPlay = false
	_G.DelaTeleport = 0.5
	_G.DelaDrop = 0.25
	_G.ToolEquip = false
	_G.DoorsTroll = false
	_G.Godmode = false
	_G.AnchorSolverloop = 4
	_G.TextSize = 20
	_G.GoldColor = Color3.fromRGB(219, 255, 0)
	_G.ClosetColor = Color3.fromRGB(56, 127, 0)
	_G.EspGoldPile = false
	_G.EspCloset = false
	_G.LootColor = Color3.fromRGB(219, 255, 0)
	_G.LootEsp = false
	_G.EnableVisual = false
	_G.InfSkeletonKey = false
	_G.InfShear = false
	_G.ThirdPersonMove = 0
	_G.ThirdPersonHead = false
	_G.ThirdPersonUp = 0
	_G.ChatRush = "Rush Has Spawn"
	_G.ChatAmbush = "Ambush Has Spawn"
	_G.ChatSeek = "Seek Chase GoodLuck"
	_G.ChatEyes = "Eyes has Spawn Avoid looking at it"
	_G.Chata60 = "A60 Has Spawn"
	_G.Chata120 = "A120 Has Spawn"
	_G.ChatBlitz = "Blitz Has Spawn"
	_G.ChatLookman = "Lookman has Spawn Avoid looking at it"
end

v12()
task.wait(0.1)
_G.CaptionNotification = true
_G.LibraryNotification = true
_G.Highlight = true
_G.Heartbeat = true
_G.Text = true
_G.CustomCursor = true

local t1 = {
	Godmode = false,
	Loot = false,
	PadLock = false,
	Player = false,
	Event = false,
	Guiding = false,
	Entity = false,
	EnableVisual = false
}

local function getCaptionLabel()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local mainUI = pg and pg:FindFirstChild("MainUI")
	local mainFrame = mainUI and mainUI:FindFirstChild("MainFrame")
	return mainFrame and mainFrame:FindFirstChild("Caption")
end

local function v14()
	local cap = getCaptionLabel()
	if not cap then return end
	for i = 10, 0, -1 do
		cap.TextTransparency = i / 10
		task.wait()
	end
end

local function v16()
	local cap = getCaptionLabel()
	if not cap then return end
	for i = 0, 10 do
		cap.TextTransparency = i / 10
		task.wait(0.05)
	end
end

local function v18()
	task.spawn(function()
		pcall(function()
			local Sound2 = Instance.new("Sound")
			Sound2.Parent = game:GetService("SoundService")
			Sound2.SoundId = "rbxassetid://" .. tostring(_G.CaptionId)
			Sound2.Volume = _G.CaptionVolume
			Sound2.PlayOnRemove = true
			Sound2:Destroy()

			local cap = getCaptionLabel()
			if not cap then return end
			cap.Text = tostring(_G.CaptionText)
			cap.Visible = true
			v14()
			task.wait(_G.CaptionTime or 5)
			v16()
			cap.Visible = false
		end)
	end)
end

local function v20(p2, p3)
	if not p2 then return end
	pcall(function()
		if p2:FindFirstChild("CreateHighlight : Blacking") then
			p2["CreateHighlight : Blacking"]:Destroy()
		end
		local Highlight = Instance.new("Highlight")
		Highlight.Name = "CreateHighlight : Blacking"
		Highlight.FillColor = p3
		Highlight.FillTransparency = _G.FillTransparency
		Highlight.OutlineColor = p3
		Highlight.OutlineTransparency = _G.OutlineTransparency
		Highlight.Parent = p2
	end)
end

local function v22(p4, p5, p6)
	if not p4 then return end
	pcall(function()
		if p4:FindFirstChild("CreateText : Blacking") then
			p4["CreateText : Blacking"]:Destroy()
		end
		local bill = Instance.new("BillboardGui", p4)
		bill.Name = "CreateText : Blacking"
		bill.AlwaysOnTop = true
		bill.Size = UDim2.new(0, 400, 0, 100)
		bill.Adornee = p4
		bill.MaxDistance = 10000

		local TextLabel = Instance.new("TextLabel", bill)
		TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
		TextLabel.BackgroundTransparency = 1
		TextLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		TextLabel.TextColor3 = p6
		TextLabel.Size = UDim2.new(1, 0, 0, 20)
		TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
		TextLabel.Text = tostring(p5)
		TextLabel.TextSize = _G.TextSize or 20
		TextLabel.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
		Instance.new("UIStroke", TextLabel)
	end)
end

if GetFloor() == "Hotel" or GetFloor() == "Mines" then
	ProximityPromptService.PromptTriggered:Connect(function(prompt, player)
		pcall(function()
			if player ~= LocalPlayer or not LocalPlayer.Character then
				return
			end
			local char = LocalPlayer.Character
			if not ((_G.InfSkeletonKey or _G.InfShear) and prompt.Parent and (prompt.Name == "UnlockPrompt" or (prompt.Parent.Name == "Lock" or (prompt.Parent.Name == "ChestBoxLocked" or (prompt.Parent.Name == "SkullLock" or (prompt.Parent.Name == "Cellar" or (prompt.Parent.Name == "Chest_Vine" or prompt.Parent.Name == "CuttableVines")))))) and (char:FindFirstChild("SkeletonKey") or char:FindFirstChild("Shears"))) then
				return
			end

			if prompt.Name ~= "ChestBoxLocked" then
				if prompt.Parent.Name == "Cellar" or (prompt.Parent.Name == "Chest_Vine" or prompt.Parent.Name == "CuttableVines") then
					task.wait()
				end
			else
				task.wait(0.35)
			end

			if char:FindFirstChild("SkeletonKey") then
				FireDoorsRemote("DropItem", char.SkeletonKey)
				lib:Notify("Your SkeletonKey Has Drop!")
			elseif char:FindFirstChild("Shears") and (prompt.Parent.Name == "Cellar" or (prompt.Parent.Name == "Chest_Vine" or prompt.Parent.Name == "CuttableVines")) then
				FireDoorsRemote("DropItem", char.Shears)
				lib:Notify("Your Shears Has Drop!")
			end

			local Sound2 = Instance.new("Sound")
			Sound2.Parent = game:GetService("SoundService")
			Sound2.SoundId = "rbxassetid://4590657391"
			Sound2.Volume = 5
			Sound2.PlayOnRemove = true
			Sound2:Destroy()

			task.spawn(function()
				task.wait(0.7)
				local drops = workspace:FindFirstChild("Drops")
				if not drops then return end
				if drops:FindFirstChild("SkeletonKey") and drops.SkeletonKey:FindFirstChild("ModulePrompt") and fireproximityprompt then
					fireproximityprompt(drops.SkeletonKey.ModulePrompt)
					lib:Notify("Pick up SkeletonKey!")
				elseif drops:FindFirstChild("Shears") and drops.Shears:FindFirstChild("ModulePrompt") and fireproximityprompt then
					fireproximityprompt(drops.Shears.ModulePrompt)
					lib:Notify("Pick up Shears!")
				end
			end)
		end)
	end)
end

RunService.RenderStepped:Connect(function()
	pcall(function()
		local char = LocalPlayer.Character
		if _G.CustomCursor and lib.Toggled then
			UserInputService.MouseIconEnabled = true
		end

		if _G.BootsSpeed and char then
			if char:GetAttribute("Crouching") ~= true then
				char:SetAttribute(_G.SelectSpeedBoost, _G.SelectBoots)
			else
				char:SetAttribute(_G.SelectSpeedBoost, _G.SelectBoots + 5)
			end
		end

		if _G.EnableJump and char then
			char:SetAttribute("CanJump", true)
		end

		if _G.NoFall and char and char:FindFirstChild("HumanoidRootPart") and workspace:FindFirstChild("FallPart") then
			workspace.FallPart.CFrame = char.HumanoidRootPart.CFrame * CFrame.new(0, -4, 0)
		end

		if _G.FieldOfView and workspace.CurrentCamera then
			workspace.CurrentCamera.FieldOfView = _G.FieldOfViewe
		end

		local currentRooms = workspace:FindFirstChild("CurrentRooms")
		local latestRoomVal = GetLatestRoom()
		local curRoom = currentRooms and currentRooms:FindFirstChild(tostring(latestRoomVal))

		if _G.AntiSeekFall and curRoom then
			if curRoom:FindFirstChild("KillBrick") then
				curRoom.KillBrick.CanTouch = false
				curRoom.KillBrick.Name = "KillLego"
			elseif curRoom:FindFirstChild("Assets") and curRoom.Assets:FindFirstChild("KillBrick") then
				curRoom.Assets.KillBrick.CanTouch = false
				curRoom.Assets.KillBrick.Name = "KillLego"
			end
		end

		if _G.DoorReach and not _G.StopLag and curRoom and curRoom:FindFirstChild("Door") and curRoom.Door:FindFirstChild("ClientOpen") then
			curRoom.Door.ClientOpen:FireServer()
		end

		if _G.EspEntity and not _G.StopLag and curRoom then
			local FigureSetup = curRoom:FindFirstChild("FigureSetup")
			if FigureSetup and FigureSetup:FindFirstChild("FigureRig") then
				if _G.Highlight and not FigureSetup.FigureRig:FindFirstChild("Figure Esp : Blacking") then
					local Highlight = Instance.new("Highlight")
					Highlight.Name = "Figure Esp : Blacking"
					Highlight.FillColor = _G.EntityColor
					Highlight.FillTransparency = _G.FillTransparency
					Highlight.OutlineColor = _G.EntityColor
					Highlight.OutlineTransparency = _G.OutlineTransparency
					Highlight.Parent = FigureSetup.FigureRig
				end

				if _G.Text and FigureSetup.FigureRig:FindFirstChild("Torso") and not FigureSetup.FigureRig.Torso:FindFirstChild("Figure Text Esp : Blacking") then
					local bill = Instance.new("BillboardGui", FigureSetup.FigureRig.Torso)
					bill.Name = "Figure Text Esp : Blacking"
					bill.AlwaysOnTop = true
					bill.Size = UDim2.new(0, 400, 0, 100)
					bill.Adornee = FigureSetup.FigureRig.Torso
					bill.MaxDistance = 10000

					local TextLabel = Instance.new("TextLabel", bill)
					TextLabel.AnchorPoint = Vector2.new(0.5, 0.5)
					TextLabel.BackgroundTransparency = 1
					TextLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					TextLabel.TextColor3 = _G.EntityColor
					TextLabel.Size = UDim2.new(1, 0, 0, 20)
					TextLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
					TextLabel.Text = "Figure"
					TextLabel.TextSize = _G.TextSize
					TextLabel.FontFace = Font.new("rbxasset://fonts/families/FredokaOne.json")
					Instance.new("UIStroke", TextLabel)
				end
			end

			if curRoom:FindFirstChild("SideroomDupe") and curRoom.SideroomDupe:FindFirstChild("DoorFake") then
				local doorFake = curRoom.SideroomDupe.DoorFake
				if _G.Highlight and not doorFake:FindFirstChild("CreateHighlight : Blacking") then
					v20(doorFake, _G.EntityColor)
				end
				if _G.Text and doorFake:FindFirstChild("Door") then
					if doorFake.Door:FindFirstChild("CreateText : Blacking") then
						curRoom.SideroomDupe.Name = "SideroomDupe_Esp"
					else
						v22(doorFake.Door, "Dupe", _G.EntityColor)
					end
				end
			end
		end

		if _G.SeekFlood and not _G.StopLag and currentRooms and currentRooms:FindFirstChild("100") then
			local r100 = currentRooms["100"]
			if r100:FindFirstChild("_DamHandler") and r100._DamHandler:FindFirstChild("SeekFloodline") then
				r100._DamHandler.SeekFloodline.CanCollide = true
				r100._DamHandler.SeekFloodline.Transparency = 0.7
				r100._DamHandler.SeekFloodline.Color = Color3.fromRGB(0, 255, 0)
			end
		end

		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local modulesFolder = pg
			and pg:FindFirstChild("MainUI")
			and pg.MainUI:FindFirstChild("Initiator")
			and pg.MainUI.Initiator:FindFirstChild("Main_Game")
			and pg.MainUI.Initiator.Main_Game:FindFirstChild("RemoteListener")
			and pg.MainUI.Initiator.Main_Game.RemoteListener:FindFirstChild("Modules")

		local entityModules = ReplicatedStorage:FindFirstChild("ClientModules")
			and ReplicatedStorage.ClientModules:FindFirstChild("EntityModules")

		if _G.HideHeartbeat and not _G.StopLag and modulesFolder and modulesFolder:FindFirstChild("HideMonster") then
			modulesFolder.HideMonster.Name = "HideMonster_Dumb"
		end

		if _G.BypassHalte and not _G.StopLag and entityModules and entityModules:FindFirstChild("Shade") then
			entityModules.Shade.Name = "Shade_Dumb"
		end

		if _G.BypassScreech and not _G.StopLag and modulesFolder and modulesFolder:FindFirstChild("Screech") then
			modulesFolder.Screech.Name = "Screech_Dumb"
		end

		if _G.SpiderJumpscare and not _G.StopLag and modulesFolder and modulesFolder:FindFirstChild("SpiderJumpscare") then
			modulesFolder.SpiderJumpscare.Name = "SpiderJumpscare_Dumb"
		end

		if _G.Glitch and not _G.StopLag and entityModules and entityModules:FindFirstChild("Glitch") then
			entityModules.Glitch.Name = "Glitch_Dumb"
		end

		if _G.Void and not _G.StopLag and entityModules and entityModules:FindFirstChild("Void") then
			entityModules.Void.Name = "Void_Dumb"
		end

		if _G.noAcceleration and not _G.StopLag and char then
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" and part.Name ~= "Collision" and part.Name ~= "DumbCollision" then
					part.Massless = false
				end
			end
		end

		if _G.Climbing and not _G.StopLag and char and char:GetAttribute("Climbing") == true and char:FindFirstChildOfClass("Humanoid") then
			char:FindFirstChildOfClass("Humanoid").WalkSpeed = 75
		end

		if _G.AutoCompleteBreaker and not _G.StopLag then
			FireDoorsRemote("EBF")
		end

		if _G.FullBright then
			Lighting.FogEnd = math.huge
			Lighting.Ambient = Color3.fromRGB(255, 255, 255)
		end

		if _G.Godmode and char then
			if char:FindFirstChild("Collision") then char.Collision.CanCollide = false end
			if char:FindFirstChild("LowerTorso") then char.LowerTorso.CanCollide = false end
			if char:FindFirstChild("UpperTorso") then char.UpperTorso.CanCollide = false end
			FireDoorsRemote("Crouch", true)
			char:SetAttribute("Crouching", false)
		end

		if _G.ThirdPersonEnabled and char and char:FindFirstChild("Head") and workspace.CurrentCamera then
			local Head = char.Head
			local CurrentCamera = workspace.CurrentCamera
			if _G.ThirdPersonDistanceZoom ~= 0 then
				if _G.ThirdPersonHead then
					CurrentCamera.CameraSubject = char:FindFirstChildWhichIsA("Humanoid")
				end
				CurrentCamera.CFrame = CFrame.lookAt(Head:GetPivot().Position - CurrentCamera.CFrame.LookVector * _G.ThirdPersonDistanceZoom, Head.Position) * CFrame.new(_G.ThirdPersonMove, _G.ThirdPersonUp, 0)
			else
				CurrentCamera.CFrame = Head.CFrame
			end
		end

		if _G.GiggleCeiling and not _G.StopLag and curRoom and curRoom:FindFirstChild("GiggleCeiling") then
			if curRoom.GiggleCeiling:FindFirstChild("Hitbox") then
				curRoom.GiggleCeiling.Hitbox.CanTouch = false
			end
			curRoom.GiggleCeiling.Name = "GiggleCeiling_Dumb"
		end

		if _G.GloomEgg and not _G.StopLag and curRoom and curRoom:FindFirstChild("GloomPile") then
			if curRoom.GloomPile:FindFirstChild("GloomEgg") then
				if curRoom.GloomPile.GloomEgg:FindFirstChild("Egg") then
					curRoom.GloomPile.GloomEgg.Egg.CanTouch = false
					curRoom.GloomPile.GloomEgg.Egg.Name = "BypassEgg"
				else
					curRoom.GloomPile.GloomEgg.Name = "GloomBypass"
				end
			else
				curRoom.GloomPile.Name = "GloomBypass"
			end
		end

		if _G.bypassDupe and not _G.StopLag and curRoom then
			local dupe = curRoom:FindFirstChild("SideroomDupe") or curRoom:FindFirstChild("SideroomDupe_Esp")
			if dupe and dupe:FindFirstChild("DoorFake") and dupe.DoorFake:FindFirstChild("Hidden") then
				dupe.DoorFake.Hidden.CanTouch = false
				dupe.Name = "SideroomDupe_Esp_Bypass"
			end
		end

		if _G.BypassEyes and not _G.StopLag and workspace:FindFirstChild("Eyes") then
			FireDoorsRemote("MotorReplication", -650)
		end

		if _G.SeekBypass and not _G.StopLag and currentRooms and char and char:FindFirstChild("HumanoidRootPart") then
			local nextRoom = currentRooms:FindFirstChild(tostring(latestRoomVal + 1))
			if nextRoom and nextRoom:FindFirstChild("TriggerEventCollision") and nextRoom.TriggerEventCollision:FindFirstChild("Collision") then
				nextRoom.TriggerEventCollision.Collision.CanCollide = false
				nextRoom.TriggerEventCollision.Collision.CFrame = char.HumanoidRootPart.CFrame
			end
		end

		if _G.A90 and not _G.StopLag and modulesFolder and modulesFolder:FindFirstChild("A90") then
			modulesFolder.A90.Name = "A90_Dumb"
		end

		if _G.figureheard and not _G.StopLag and currentRooms and char then
			local myRoomAttr = LocalPlayer:GetAttribute("CurrentRoom")
			local myRoom = myRoomAttr and currentRooms:FindFirstChild(tostring(myRoomAttr))
			if myRoom and myRoom:FindFirstChild("FigureSetup") then
				FireDoorsRemote("Crouch", true)
				char:SetAttribute("Crouching", false)
			end
		end

		if _G.Noclip and not _G.StopLag and char then
			if char:FindFirstChild("Collision") then
				char.Collision.CanCollide = false
				if char.Collision:FindFirstChild("CollisionCrouch") then
					char.Collision.CollisionCrouch.CanCollide = false
				end
			end
			if char:FindFirstChild("LowerTorso") then char.LowerTorso.CanCollide = false end
			if char:FindFirstChild("UpperTorso") then char.UpperTorso.CanCollide = false end
			if char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.CanCollide = false end
		end

		if _G.SpamMinecart and not _G.StopLag and currentRooms then
			local myRoomAttr = LocalPlayer:GetAttribute("CurrentRoom")
			local myRoom = myRoomAttr and currentRooms:FindFirstChild(tostring(myRoomAttr))
			local cart = myRoom and myRoom:FindFirstChild("Assets")
				and myRoom.Assets:FindFirstChild("MinecartSet")
				and myRoom.Assets.MinecartSet:FindFirstChild("MinecartMoving")
				and myRoom.Assets.MinecartSet.MinecartMoving:FindFirstChild("Cart")
			if cart and cart:FindFirstChild("PushPrompt") and fireproximityprompt then
				cart.PushPrompt.Enabled = true
				fireproximityprompt(cart.PushPrompt, 0.5)
			end
		end

		if _G.Nofog and not _G.StopLag then
			if Lighting:FindFirstChild("CaveAtmosphere") then
				Lighting.CaveAtmosphere.Density = 0
			elseif Lighting:FindFirstChild("Fog") then
				Lighting.Fog.Density = 0
			end
		end

		if _G.bypassSnare and not _G.StopLag and curRoom and curRoom:FindFirstChild("Assets") then
			for _, child in pairs(curRoom.Assets:GetChildren()) do
				if child.Name == "Snare" and child:FindFirstChild("Hitbox") and child.Hitbox:FindFirstChild("TouchInterest") then
					child.Hitbox.TouchInterest:Destroy()
				end
			end
		end

		if _G.CheckRush and not _G.StopLag and char and char:FindFirstChild("HumanoidRootPart") then
			if workspace:FindFirstChild("RushMoving") or workspace:FindFirstChild("AmbushMoving") then
				if workspace:FindFirstChild("Dumbpart") then
					workspace.Dumbpart.CFrame = char.HumanoidRootPart.CFrame * CFrame.new(0, -4, 0)
				end
			else
				if workspace:FindFirstChild("Dumbpart") then
					workspace.Dumbpart:Destroy()
				end
				_G.CheckRush = false
				_G.Nofallhide = false
				char.HumanoidRootPart.Anchored = false
			end
		end

		if _G.SpamTool and not _G.StopLag and _G.SelectPlayer and Players:FindFirstChild(_G.SelectPlayer) then
			local targetP = Players[_G.SelectPlayer]
			local container = targetP:FindFirstChild(_G.BackpackSelect)
			if container then
				for _, child in pairs(container:GetChildren()) do
					if child:IsA("Tool") and child:FindFirstChild("Remote") then
						child.Remote:FireServer()
					end
				end
			end
		end

		if _G.Tpnextdoor and not _G.StopLag and curRoom and curRoom:FindFirstChild("Door") and char then
			local Door = curRoom.Door
			if Door:FindFirstChild("Door") then
				char:PivotTo(Door.Door.CFrame)
			end
			if Door:FindFirstChild("ClientOpen") then
				Door.ClientOpen:FireServer()
			end
		end

		if _G.AutoHSkipHalt and not _G.StopLag and curRoom and curRoom:GetAttribute("RawName") == "HaltHallway" and curRoom:FindFirstChild("Door") and char then
			local Door = curRoom.Door
			if Door:FindFirstChild("Door") then
				char:PivotTo(Door.Door.CFrame)
			end
			if Door:FindFirstChild("ClientOpen") then
				Door.ClientOpen:FireServer()
			end
		end

		if _G.SeekObstructions and not _G.StopLag and curRoom and curRoom:FindFirstChild("Assets") then
			if curRoom.Assets:FindFirstChild("Seek_Arm") then
				for _, child in pairs(curRoom.Assets:GetChildren()) do
					if child.Name == "ChandelierObstruction" and child:FindFirstChild("HurtPart") then
						child.HurtPart.CanTouch = false
					elseif child.Name == "Seek_Arm" and child:FindFirstChild("AnimatorPart") then
						child.AnimatorPart.CanTouch = false
						child.AnimatorPart.Transparency = 0.7
						child.AnimatorPart.Color = Color3.fromRGB(0, 255, 0)
					end
				end
			end
		end

		if _G.AntiLagLight and not _G.StopLag and curRoom and curRoom:FindFirstChild("Assets") and curRoom.Assets:FindFirstChild("Light_Fixtures") then
			for _, descendant in pairs(curRoom.Assets.Light_Fixtures:GetDescendants()) do
				if descendant:IsA("PointLight") or descendant:IsA("SpotLight") then
					descendant.Brightness = 0.5
				end
			end
		end
	end)
end)

RunService.RenderStepped:Connect(function()
	pcall(function()
		if not _G.AntiLagSeek then
			return
		end
		local fr = ReplicatedStorage:FindFirstChild("FloorReplicated")
		local sm = fr and fr:FindFirstChild("SeekMusic")
		if sm and ((sm:FindFirstChild("Normal") and sm.Normal.Playing) or (sm:FindFirstChild("End") and sm.End.Playing) or (sm:FindFirstChild("Chill") and sm.Chill.Playing) or (sm:FindFirstChild("Hype") and sm.Hype.Playing)) then
			_G.StopLag = true
		else
			_G.StopLag = false
		end
	end)
end)

task.spawn(function()
	while task.wait(0.2) do
		pcall(function()
			local char = LocalPlayer.Character
			if not char then return end
			if _G.AntiCheatv1 and char:FindFirstChild("HumanoidRootPart") then
				char.HumanoidRootPart.Size = Vector3.new(2, 1, 2)
				task.wait(0.2)
				char.HumanoidRootPart.Size = Vector3.new(1, 1, 1)
			elseif _G.AntiCheatv2 and char:FindFirstChild("DumbCollision") then
				char.DumbCollision.Massless = false
				task.wait(0.2)
				char.DumbCollision.Massless = true
			end
		end)
	end
end)

task.spawn(function()
	while task.wait(0.1) do
		pcall(function()
			local char = LocalPlayer.Character
			if not (_G.BypassAntiCheatBest and char and char:GetAttribute("Climbing") == true) then
				return
			end

			lib:Notify("Pls Wait for Bypass")
			task.wait(1)
			char:SetAttribute("Climbing", false)
			lib:Notify("Done")
			lib:Notify("If Cutscene Is come Bypass will gone!")

			local Sound2 = Instance.new("Sound")
			Sound2.Parent = game:GetService("SoundService")
			Sound2.SoundId = "rbxassetid://4590662766"
			Sound2.Volume = 5
			Sound2.PlayOnRemove = true
			Sound2:Destroy()
		end)
	end
end)

task.spawn(function()
	while task.wait(0.1) do
		pcall(function()
			if not _G.ToolEquip then
				return
			end
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local tool = LocalPlayer.Backpack:FindFirstChildOfClass("Tool")
			if hum and tool then
				hum:EquipTool(tool)
			end
		end)
	end
end)

workspace.ChildAdded:Connect(function(child)
	pcall(function()
		task.spawn(function()
			if not _G.AutoHide then
				return
			end
			if not (child.Name == "RushMoving" or child.Name == "AmbushMoving") then
				return
			end

			repeat
				task.wait()
			until not child.Parent or LocalPlayer:DistanceFromCharacter(child:GetPivot().Position) < 1000

			if not child.Parent then return end
			local char = LocalPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not root then return end

			if GetLatestRoom() < 90 then
				lib:Notify("Auto Hide : Auto Hide Working!")
				lib:Notify("Auto Hide : Don't Move")
				root.Anchored = true

				local Sound2 = Instance.new("Sound")
				Sound2.Parent = game:GetService("SoundService")
				Sound2.SoundId = "rbxassetid://4590657391"
				Sound2.Volume = 5
				Sound2.PlayOnRemove = true
				Sound2:Destroy()

				local Part = Instance.new("Part")
				Part.Name = "Dumbpart"
				Part.CanCollide = true
				Part.Anchored = true
				Part.Transparency = 1
				Part.Material = Enum.Material.Plastic
				Part.Color = Color3.fromRGB(255, 255, 255)
				Part.Size = Vector3.new(3, 1, 3)
				Part.CFrame = root.CFrame * CFrame.new(0, -4, 0)
				Part.Parent = workspace

				task.wait(_G.DelayHide or 1)
				root.Anchored = false
				_G.CheckRush = true

				for _ = 1, 100 do
					if char and root.Parent then
						char:PivotTo(root.CFrame * CFrame.new(0, 1, 0))
					end
					task.wait()
				end

				task.wait(0.25)
				if root.Parent then
					root.Anchored = true
				end
			else
				lib:Notify("Auto Hide : Auto Hide Not Work on doors 90 - 100!")
			end
		end)
	end)
end)

-- Wait safely for CurrentRooms if in lobby or loading
local CurrentRoomsFolder = workspace:FindFirstChild("CurrentRooms")
if CurrentRoomsFolder then
	CurrentRoomsFolder.ChildAdded:Connect(function(child)
		pcall(function()
			task.spawn(function()
				if not _G.BypassAntiCheatBest or _G.StopLag then
					return
				end
				if child:GetAttribute("RawName") ~= "HaltHallway" then
					return
				end
				lib:Notify("Halt is spawn in next door Anti Cheat Bypass is gone!")
				lib:Notify("Find New Ladder!")
			end)

			task.spawn(function()
				if not _G.EspEntity or _G.StopLag then
					return
				end
				task.wait(0.5)
				if GetFloor() ~= "Mines" then
					return
				end
				for _, child2 in pairs(child:GetChildren()) do
					if child2.Name == "GiggleCeiling" then
						if _G.Text == true and child2:FindFirstChild("Main") then
							v22(child2.Main, "Giggle", _G.EntityColor)
						end
						if _G.Highlight == true then
							v20(child2, _G.EntityColor)
						end
					end
				end
			end)

			task.spawn(function()
				if not _G.BypassAntiCheatBest or _G.StopLag then
					return
				end
				task.wait(0.5)
				if GetFloor() ~= "Mines" then
					return
				end
				for _, descendant in pairs(child:GetDescendants()) do
					if descendant.Name == "Ladder" then
						if _G.Text == true and descendant:FindFirstChild("MainPart") then
							v22(descendant.MainPart, "Ladder : For Bypass Anti Cheat", Color3.fromRGB(255, 255, 255))
						end
						if _G.Highlight == true then
							v20(descendant, Color3.fromRGB(255, 255, 255))
						end
					end
				end
			end)
		end)
	end)

	CurrentRoomsFolder.ChildAdded:Connect(function()
		pcall(function()
			if not (_G.DoorsEsp and _G.Highlight) then
				return
			end
			local latest = GetLatestRoom()
			local curR = CurrentRoomsFolder:FindFirstChild(tostring(latest))
			local prevR = CurrentRoomsFolder:FindFirstChild(tostring(latest - 1))
			if curR and curR:FindFirstChild("Door") and curR.Door:FindFirstChild("Door") then
				v20(curR.Door.Door, _G.DoorsColor)
			end
			if prevR and prevR:FindFirstChild("Door") and prevR.Door:FindFirstChild("Door") and prevR.Door.Door:FindFirstChild("CreateHighlight : Blacking") then
				prevR.Door.Door["CreateHighlight : Blacking"]:Destroy()
			end
		end)
	end)

	CurrentRoomsFolder.ChildAdded:Connect(function()
		pcall(function()
			if not (_G.DoorsEsp and _G.Text) then
				return
			end
			task.wait(0.2)
			local latest = GetLatestRoom()
			local v76 = CurrentRoomsFolder:FindFirstChild(tostring(latest))
			local v77 = CurrentRoomsFolder:FindFirstChild(tostring(latest + 1))
			if not (v76 and v76:FindFirstChild("Door") and v76.Door:FindFirstChild("Door")) then
				return
			end
			local rawName = (v77 and v77:GetAttribute("RawName")) or "Room"
			local floorVal = GetFloor()
			local labelText
			if floorVal == "Mines" then
				labelText = tostring(rawName):gsub("Mines_", "") .. " | " .. tostring(latest + 101)
			else
				labelText = tostring(rawName):gsub(floorVal .. "_", "") .. " | " .. tostring(latest + 1)
				if v76.Door:FindFirstChild("Lock") then
					labelText = labelText .. " [Lock]"
				end
			end
			v22(v76.Door.Door, labelText, _G.DoorsColor)

			local prevR = CurrentRoomsFolder:FindFirstChild(tostring(latest - 1))
			if prevR and prevR:FindFirstChild("Door") and prevR.Door:FindFirstChild("Door") and prevR.Door.Door:FindFirstChild("CreateText : Blacking") then
				prevR.Door.Door["CreateText : Blacking"]:Destroy()
			end
		end)
	end)
end

local t2 = {
	Main = v6:AddTab("Functions")
}
local v83 = t2.Main:AddLeftTabbox()
local LocalPlayer2 = v83:AddTab("LocalPlayer")

LocalPlayer2:AddDropdown("SpeedBoostSelect", {
	Values = { "SpeedBoost", "SpeedBoostBehind", "SpeedBoostExtra" },
	Default = 2,
	Multi = false,
	Text = "Select SpeedBoost",
	Tooltip = "Select a SpeedBoost",
	Callback = function(p8)
		_G.SelectSpeedBoost = p8
		if LocalPlayer.Character then
			LocalPlayer.Character:SetAttribute("SpeedBoost", 0)
			LocalPlayer.Character:SetAttribute("SpeedBoostBehind", 0)
			LocalPlayer.Character:SetAttribute("SpeedBoostExtra", 0)
		end
	end
})
LocalPlayer2:AddSlider("SpeedBoostSlie", {
	Text = "Speed Boost ",
	Default = 6,
	Min = 1,
	Max = 6,
	Rounding = 0,
	Compact = true,
	Callback = function(p9)
		_G.SelectBoots = p9
	end
})
LocalPlayer2:AddSlider("JumpBoost", {
	Text = "JumpBoost ",
	Default = 5,
	Min = 1,
	Max = 20,
	Rounding = 0,
	Compact = true,
	Callback = function(p10)
		_G.JumpPower = p10
	end
})
LocalPlayer2:AddDivider()
LocalPlayer2:AddToggle("SpeedBoost", {
	Text = "Enable Speed Boost",
	Default = false,
	Tooltip = "Speed Boots",
	Callback = function(p11)
		_G.BootsSpeed = p11
		if _G.BootsSpeed == false and LocalPlayer.Character then
			LocalPlayer.Character:SetAttribute("SpeedBoost", 0)
			LocalPlayer.Character:SetAttribute("SpeedBoostBehind", 0)
			LocalPlayer.Character:SetAttribute("SpeedBoostExtra", 0)
		end
	end
})
LocalPlayer2:AddToggle("JumpEnable", {
	Text = "Enable Jump",
	Default = false,
	Tooltip = "Enable Jump",
	Callback = function(p12)
		_G.EnableJump = p12
		if _G.EnableJump == false and LocalPlayer.Character then
			LocalPlayer.Character:SetAttribute("CanJump", false)
		end
	end
})
LocalPlayer2:AddToggle("Acceleration", {
	Text = "No Acceleration",
	Default = false,
	Tooltip = "No Slow Down",
	Callback = function(p13)
		_G.noAcceleration = p13
		if _G.noAcceleration == false and LocalPlayer.Character then
			for _, part in ipairs(LocalPlayer.Character:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					part.Massless = true
				end
			end
		end
	end
})
LocalPlayer2:AddToggle("Noclip", {
	Text = "Noclip",
	Default = false,
	Tooltip = "Wall Hack",
	Callback = function(p14)
		_G.Noclip = p14
		if _G.Noclip == false and LocalPlayer.Character then
			local char = LocalPlayer.Character
			if char:FindFirstChild("Collision") then char.Collision.CanCollide = true end
			if char:FindFirstChild("LowerTorso") then char.LowerTorso.CanCollide = true end
			if char:FindFirstChild("UpperTorso") then char.UpperTorso.CanCollide = true end
			if char:FindFirstChild("HumanoidRootPart") then char.HumanoidRootPart.CanCollide = true end
		end
	end
}):AddKeyPicker("Noclip", {
	Default = "N",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Noclip",
	NoUI = false
})

if GetFloor() == "Mines" then
	LocalPlayer2:AddToggle("NoFall", {
		Text = "No Fall",
		Default = false,
		Tooltip = "No Fall",
		Callback = function(p15)
			_G.NoFall = p15
			if _G.NoFall ~= true then
				if workspace:FindFirstChild("FallPart") then
					workspace.FallPart:Destroy()
				end
			else
				local Part = Instance.new("Part")
				Part.Name = "FallPart"
				Part.CanCollide = true
				Part.Anchored = true
				Part.Transparency = 1
				Part.Material = Enum.Material.Plastic
				Part.Color = Color3.fromRGB(255, 255, 255)
				Part.Size = Vector3.new(3, 1, 3)
				Part.CFrame = CFrame.new(0, 250, 0)
				Part.Parent = workspace
				if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
					Part.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, -3.9, 0)
				end
			end
		end
	}):AddKeyPicker("NoFall", {
		Default = "Z",
		SyncToggleState = true,
		Mode = "Toggle",
		Text = "No Fall",
		NoUI = false
	})
end

local Camera = v83:AddTab("Camera")

Camera:AddSlider("FieldofView", {
	Text = "Field of View ",
	Default = 70,
	Min = 70,
	Max = 120,
	Rounding = 0,
	Compact = true,
	Callback = function(p16)
		_G.FieldOfViewe = p16
	end
})
Camera:AddSlider("DistanceZoom", {
	Text = "DistanceZoom ",
	Default = 10,
	Min = 0,
	Max = 20,
	Rounding = 0,
	Compact = true,
	Callback = function(p17)
		_G.ThirdPersonDistanceZoom = p17
	end
})
Camera:AddDivider()
Camera:AddToggle("FieldView", {
	Text = "Enable Field of View",
	Default = false,
	Tooltip = "Field of View Hack",
	Callback = function(p18)
		if p18 == true then
			game:GetService("TweenService"):Create(workspace.CurrentCamera, TweenInfo.new(0.7), {
				FieldOfView = _G.FieldOfViewe
			}):Play()
		else
			_G.FieldOfView = false
			game:GetService("TweenService"):Create(workspace.CurrentCamera, TweenInfo.new(0.7), {
				FieldOfView = 70
			}):Play()
		end
		task.wait(0.6)
		_G.FieldOfView = p18
	end
})
Camera:AddToggle("ThirdPerson", {
	Text = "Third Person",
	Default = false,
	Tooltip = "Third Person",
	Callback = function(p19)
		_G.ThirdPersonEnabled = p19
	end
}):AddKeyPicker("ThirdPerson", {
	Default = "T",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "Third Person",
	NoUI = false
})

local v88 = t2.Main:AddRightTabbox()
local Game = v88:AddTab("Game")

if GetFloor() == "Hotel" then
	Game:AddSlider("DelayHide", {
		Text = "Auto Hide Delay ",
		Default = 1,
		Min = 0,
		Max = 3.5,
		Rounding = 1,
		Compact = true,
		Callback = function(p20)
			_G.DelayHide = p20
		end
	})
	Game:AddDivider()
end

Game:AddToggle("FullBright", {
	Text = "FullBright",
	Default = false,
	Tooltip = "FullBright",
	Callback = function(p21)
		if p21 then
			_G.FullBright = true
		else
			_G.FullBright = false
			Lighting.FogEnd = 250
		end
	end
})

if Lighting:FindFirstChild("CaveAtmosphere") then
	Game:AddToggle("Nofog", {
		Text = "No Fog",
		Default = false,
		Tooltip = "No Fog",
		Callback = function(p22)
			_G.Nofog = p22
			if Lighting:FindFirstChild("CaveAtmosphere") then
				Lighting.CaveAtmosphere.Density = _G.Nofog and 0 or 0.679
			end
		end
	})
elseif Lighting:FindFirstChild("Fog") then
	Game:AddToggle("Nofog", {
		Text = "No Fog",
		Default = false,
		Tooltip = "No Fog",
		Callback = function(p23)
			_G.Nofog = p23
			if Lighting:FindFirstChild("Fog") then
				Lighting.Fog.Density = _G.Nofog and 0 or 0.938
			end
		end
	})
end

Game:AddToggle("Godmode", {
	Text = "GodMode",
	Default = false,
	Tooltip = "GodMode",
	Callback = function(p24)
		_G.Godmode = p24
		local char = LocalPlayer.Character
		if not char then return end
		local Collision = char:FindFirstChild("Collision")

		if _G.Godmode then
			if t1.Godmode ~= false then return end
			t1.Godmode = true
			lib:Notify("GodMode = true!")
			if Collision then
				Collision.CanCollide = false
				Collision.Position = Collision.Position - Vector3.new(0, 2.54, 0)
			end
			if char:FindFirstChild("LowerTorso") then char.LowerTorso.CanCollide = false end
			if char:FindFirstChild("UpperTorso") then char.UpperTorso.CanCollide = false end
		else
			if t1.Godmode ~= true then return end
			t1.Godmode = false
			lib:Notify("GodMode = false!")
			if Collision then
				Collision.CanCollide = true
				Collision.Position = Collision.Position + Vector3.new(0, 2.54, 0)
			end
			if char:FindFirstChild("LowerTorso") then char.LowerTorso.CanCollide = true end
			if char:FindFirstChild("UpperTorso") then char.UpperTorso.CanCollide = true end
		end
	end
}):AddKeyPicker("Godmode", {
	Default = "G",
	SyncToggleState = true,
	Mode = "Toggle",
	Text = "GodMode",
	NoUI = false
})

if GetFloor() == "Hotel" then
	Game:AddToggle("Hideauto", {
		Text = "Auto Hide",
		Default = false,
		Tooltip = "Rush & Ambush",
		Callback = function(p25)
			_G.AutoHide = p25
			if _G.AutoHide == false then
				_G.CheckRush = false
				_G.Nofallhide = false
				if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
					LocalPlayer.Character.HumanoidRootPart.Anchored = false
				end
			end
		end
	})
end

if GetFloor() == "Hotel" or GetFloor() == "Mines" then
	Game:AddToggle("AutoSkipHalt", {
		Text = "Auto Skip Halt",
		Default = false,
		Tooltip = "Auto Skip Halt Room",
		Callback = function(p26)
			_G.AutoHSkipHalt = p26
		end
	})
end

if GetFloor() == "Mines" then
	Game:AddToggle("Ladderfast", {
		Text = "Fast Ladder",
		Default = false,
		Tooltip = "Fast Ladder",
		Callback = function(p27)
			_G.Climbing = p27
		end
	})
end

Game:AddToggle("Loot", {
	Text = "Auto Loot",
	Default = false,
	Tooltip = "Auto Loot",
	Callback = function(p28)
		_G.AutoLoot = p28
		if not (_G.AutoLoot and t1.Loot == false) then
			return
		end
		t1.Loot = true

		local function handleRoomLoot(room)
			local function checkPromptModel(p30)
				if not p30 or not p30:IsA("Model") then return end
				pcall(function()
					local prompt, refPart
					if p30.Name == "DrawerContainer" then
						refPart = p30:FindFirstChild("Knobs") or p30:FindFirstChild("Metal")
						prompt = refPart and refPart:FindFirstChild("ActivateEventPrompt")
					elseif p30.Name == "Toolbox" then
						refPart = p30:FindFirstChild("Main")
						prompt = p30:FindFirstChild("ActivateEventPrompt")
					elseif p30.Name == "Locker_Small" then
						refPart = p30:FindFirstChild("Door")
						prompt = refPart and refPart:FindFirstChild("ActivateEventPrompt")
					elseif p30.Name == "Toolshed_Small" then
						refPart = p30:FindFirstChild("Door")
						prompt = p30:FindFirstChild("ActivateEventPrompt")
					elseif p30.Name == "FuseObtain" then
						refPart = p30.PrimaryPart
						prompt = p30:FindFirstChild("ModulePrompt")
					elseif p30:FindFirstChild("PickedUpEvent") and LocalPlayer:GetAttribute("CurrentRoom") ~= 52 then
						refPart = p30:FindFirstChild("Main")
						prompt = p30:FindFirstChild("ModulePrompt")
					elseif p30.Name == "GoldPile" then
						refPart = p30.PrimaryPart
						prompt = p30:FindFirstChild("LootPrompt")
					elseif p30.Name:sub(1, 8) == "ChestBox" or p30.Name == "RolltopContainer" then
						refPart = p30.PrimaryPart
						prompt = p30:FindFirstChild("ActivateEventPrompt")
					end

					if prompt and refPart and not prompt:GetAttribute("Interactions") then
						task.spawn(function()
							while _G.AutoLoot and prompt.Parent and refPart.Parent and not prompt:GetAttribute("Interactions") do
								task.wait(0.1)
								if LocalPlayer:DistanceFromCharacter(refPart.Position) <= 12 and fireproximityprompt then
									fireproximityprompt(prompt)
								end
							end
						end)
					end
				end)
			end

			local connection = room.DescendantAdded:Connect(checkPromptModel)
			for _, d in pairs(room:GetDescendants()) do
				checkPromptModel(d)
			end
			task.spawn(function()
				repeat task.wait() until not _G.AutoLoot
				connection:Disconnect()
			end)
		end

		local cr = workspace:FindFirstChild("CurrentRooms")
		if cr then
			local connection = cr.ChildAdded:Connect(handleRoomLoot)
			for _, r in pairs(cr:GetChildren()) do
				handleRoomLoot(r)
			end
			task.spawn(function()
				repeat task.wait() until not _G.AutoLoot
				t1.Loot = false
				connection:Disconnect()
			end)
		else
			t1.Loot = false
		end
	end
})

local Remote = v88:AddTab("Remote")

Remote:AddToggle("DoorReach", {
	Text = "Door Reach",
	Default = false,
	Tooltip = "Door Reach",
	Callback = function(p31)
		_G.DoorReach = p31
	end
})

if GetFloor() == "Hotel" or GetFloor() == "Mines" then
	Remote:AddToggle("figureheard", {
		Text = "No figure heard",
		Default = false,
		Tooltip = "No Figure heard",
		Callback = function(p32)
			_G.figureheard = p32
		end
	})

	if GetFloor() == "Mines" then
		Remote:AddToggle("Anchorauto", {
			Text = "Auto Anchor Solver",
			Default = false,
			Tooltip = "Auto Anchor Solver Aura",
			Callback = function(p33)
				_G.AnchorAuto = p33
				task.spawn(function()
					while _G.AnchorAuto do
						task.wait(0.25)
						pcall(function()
							if _G.StopLag then return end
							local cr = workspace:FindFirstChild("CurrentRooms")
							local r50 = cr and cr:FindFirstChild("50")
							if not r50 or not r50:FindFirstChild("_NestHandler") then return end
							local frame = LocalPlayer.PlayerGui.MainUI.MainFrame.AnchorHintFrame
							local designated = frame.AnchorCode.Text
							local code = frame.Code.Text

							for _, child in pairs(r50._NestHandler:GetChildren()) do
								if child.Name == "MinesAnchor" and child.Sign.TextLabel.Text == designated then
									child.AnchorRemote:InvokeServer(code)
									lib:Notify(designated .. " : " .. tostring(code) .. " is Done!")
								end
							end
						end)
					end
				end)
			end
		})
	else
		Remote:AddToggle("PadLockauto", {
			Text = "Pad Lock",
			Default = false,
			Tooltip = "Auto Pad Lock [library]",
			Callback = function(p34)
				_G.PadLock = p34
				if not (_G.PadLock and t1.PadLock == false) then
					return
				end
				t1.PadLock = true

				local function solveLibraryCode()
					local char = LocalPlayer.Character
					local LibraryHintPaper = char and char:FindFirstChild("LibraryHintPaper")
					local Hints = LocalPlayer.PlayerGui:WaitForChild("PermUI"):WaitForChild("Hints")
					local t4 = { "_", "_", "_", "_", "_" }
					if not LibraryHintPaper then return t4 end

					for _, child in pairs(LibraryHintPaper:WaitForChild("UI"):GetChildren()) do
						if child:IsA("ImageLabel") and child.Name ~= "Image" then
							for _, child2 in pairs(Hints:GetChildren()) do
								if child2:IsA("ImageLabel") and child2.Visible and child.ImageRectOffset == child2.ImageRectOffset then
									local Text = child2:FindFirstChild("TextLabel").Text
									t4[tonumber(child.Name)] = Text
								end
							end
						end
					end
					return t4
				end

				local connection = LocalPlayer.Character.ChildAdded:Connect(function(child)
					if not (child:IsA("Tool") and child.Name == "LibraryHintPaper") then return end
					task.wait()
					local code = table.concat(solveLibraryCode())
					if code:find("_") then
						lib:Notify("Code = " .. code)
						lib:Notify("You Need collect all the books.")
					else
						lib:Notify("Code = " .. code)
						FireDoorsRemote("PL", code)
						lib:Notify("The library has been unlocked.")
					end
				end)

				task.spawn(function()
					repeat task.wait() until not _G.PadLock
					t1.PadLock = false
					connection:Disconnect()
				end)
			end
		})
		Remote:AddToggle("Breakerauto", {
			Text = "Complete Breaker",
			Default = false,
			Tooltip = "Auto Complete Breaker Minigame",
			Callback = function(p35)
				_G.AutoCompleteBreaker = p35
			end
		})
	end
end

local v134 = t2.Main:AddLeftTabbox()

if GetFloor() == "Mines" or GetFloor() == "Hotel" or GetFloor() == "Rooms" then
	local Anti = v134:AddTab("Anti")

	if GetFloor() == "Hotel" then
		Anti:AddToggle("SeekObstructions", {
			Text = "Anti Seek Obstructions",
			Default = false,
			Tooltip = "Anti Seek Arms/Fire Damage",
			Callback = function(p36)
				_G.SeekObstructions = p36
			end
		})
	end

	if GetFloor() == "Rooms" or GetFloor() == "Hotel" then
		Anti:AddToggle("A90", {
			Text = "Anti A-90",
			Default = false,
			Tooltip = "No A-90",
			Callback = function(p37)
				_G.A90 = p37
				pcall(function()
					if _G.A90 == false then
						local m = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules
						if m:FindFirstChild("A90_Dumb") then
							m.A90_Dumb.Name = "A90"
						end
					end
				end)
			end
		})
	end

	if GetFloor() == "Mines" or GetFloor() == "Hotel" then
		Anti:AddToggle("AntiDupe", {
			Text = "Anti Dupe",
			Default = false,
			Tooltip = "Anti Dupe",
			Callback = function(p38)
				_G.bypassDupe = p38
			end
		})

		if GetFloor() == "Mines" then
			Anti:AddToggle("SeekFlood", {
				Text = "Anti Seek Flood",
				Default = false,
				Tooltip = "Anti SeekFlood",
				Callback = function(p39)
					_G.SeekFlood = p39
					pcall(function()
						if _G.SeekFlood == false and workspace.CurrentRooms:FindFirstChild("100") then
							workspace.CurrentRooms["100"]._DamHandler.SeekFloodline.CanCollide = false
							workspace.CurrentRooms["100"]._DamHandler.SeekFloodline.Transparency = 1
						end
					end)
				end
			})
			Anti:AddToggle("Antifall", {
				Text = "Anti KillBrick",
				Default = false,
				Tooltip = "Anti KillBrick From Seek Chase",
				Callback = function(p40)
					_G.AntiSeekFall = p40
				end
			})
			Anti:AddToggle("Giggle", {
				Text = "Anti Giggle",
				Default = false,
				Tooltip = "Anti GiggleCeiling",
				Callback = function(p41)
					_G.GiggleCeiling = p41
				end
			})
			Anti:AddToggle("GloomPile", {
				Text = "Anti GloomPile",
				Default = false,
				Tooltip = "Anti GloomPile",
				Callback = function(p42)
					_G.GloomEgg = p42
					if not _G.GloomEgg or not workspace:FindFirstChild("CurrentRooms") then return end
					for _, child in pairs(workspace.CurrentRooms:GetChildren()) do
						for _, child2 in pairs(child:GetChildren()) do
							if child2.Name == "GloomPile" then
								for _, descendant in pairs(child2:GetDescendants()) do
									if descendant.Name == "Egg" then
										descendant.CanTouch = false
									end
								end
							end
						end
					end
				end
			})
		end

		Anti:AddToggle("Hide", {
			Text = "Anti Hide MiniGame",
			Default = false,
			Tooltip = "No Hide Heartbeat MiniGame",
			Callback = function(p43)
				_G.HideHeartbeat = p43
				pcall(function()
					if _G.HideHeartbeat == false then
						local m = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules
						if m:FindFirstChild("HideMonster_Dumb") then
							m.HideMonster_Dumb.Name = "HideMonster"
						end
					end
				end)
			end
		})
		Anti:AddToggle("Halt", {
			Text = "Anti Halt",
			Default = false,
			Tooltip = "Remove Halt",
			Callback = function(p44)
				_G.BypassHalte = p44
				pcall(function()
					if _G.BypassHalte == false and ReplicatedStorage.ClientModules.EntityModules:FindFirstChild("Shade_Dumb") then
						ReplicatedStorage.ClientModules.EntityModules.Shade_Dumb.Name = "Shade"
					end
				end)
			end
		})
		Anti:AddToggle("Screech", {
			Text = "Anti Screech",
			Default = false,
			Tooltip = " Remove Screech",
			Callback = function(p45)
				_G.BypassScreech = p45
				pcall(function()
					if _G.BypassScreech == false then
						local m = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules
						if m:FindFirstChild("Screech_Dumb") then
							m.Screech_Dumb.Name = "Screech"
						end
					end
				end)
			end
		})

		if GetFloor() == "Hotel" then
			Anti:AddToggle("Snare", {
				Text = "Anti Snare",
				Default = false,
				Tooltip = "Anti Snare",
				Callback = function(p46)
					_G.bypassSnare = p46
				end
			})
		end

		Anti:AddToggle("Eyes", {
			Text = "Anti Eyes",
			Default = false,
			Tooltip = " No Eyes Damage",
			Callback = function(p47)
				_G.BypassEyes = p47
			end
		})
	end
end

local Jumpscare = v134:AddTab("Jumpscare")

Jumpscare:AddToggle("Timothy", {
	Text = "No Timothy Jumpscare",
	Default = false,
	Tooltip = "No Timothy Jumpscare",
	Callback = function(p48)
		_G.SpiderJumpscare = p48
		pcall(function()
			if _G.SpiderJumpscare == false then
				local m = LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game.RemoteListener.Modules
				if m:FindFirstChild("SpiderJumpscare_Dumb") then
					m.SpiderJumpscare_Dumb.Name = "SpiderJumpscare"
				end
			end
		end)
	end
})
Jumpscare:AddToggle("Glitch", {
	Text = "No Glitch JumpScares",
	Default = false,
	Tooltip = "No Glitch JumpScares",
	Callback = function(p49)
		_G.Glitch = p49
		pcall(function()
			if _G.Glitch == false and ReplicatedStorage.ClientModules.EntityModules:FindFirstChild("Glitch_Dumb") then
				ReplicatedStorage.ClientModules.EntityModules.Glitch_Dumb.Name = "Glitch"
			end
		end)
	end
})
Jumpscare:AddToggle("Void", {
	Text = "No Void JumpScares",
	Default = false,
	Tooltip = "No Void JumpScares",
	Callback = function(p50)
		_G.Void = p50
		pcall(function()
			if _G.Void == false and ReplicatedStorage.ClientModules.EntityModules:FindFirstChild("Void_Dumb") then
				ReplicatedStorage.ClientModules.EntityModules.Void_Dumb.Name = "Void"
			end
		end)
	end
})

local v145 = t2.Main:AddRightTabbox()
local Visuals = v145:AddTab("Visuals")

Visuals:AddSlider("InteractDistance", {
	Text = "Max Interact Distance ",
	Default = 14.5,
	Min = 0,
	Max = 14.5,
	Rounding = 1,
	Compact = true,
	Callback = function(p51)
		_G.DistanceInteract = p51
	end
})
Visuals:AddDivider()
Visuals:AddToggle("EnableVisuals", {
	Text = "Enable Visuals & Interact",
	Default = false,
	Tooltip = "Enable Visuals & Interact",
	Callback = function(p52)
		_G.EnableVisual = p52
		task.spawn(function()
			if not (_G.EnableVisual and t1.EnableVisual == false) then
				return
			end
			t1.EnableVisual = true

			local function v147(p53)
				if not p53 then return end
				if p53:IsA("Model") then
					task.wait()
					if _G.KeyEsp and p53.Name == "KeyObtain" then
						if _G.Text then v22(p53, "Key", _G.KeyColor) end
						if _G.Highlight then v20(p53, _G.KeyColor) end
					elseif _G.EspLever and (p53.Name == "TimerLever" or p53.Name == "LeverForGate") then
						if _G.Text then v22(p53, "Lever", _G.LeverColor) end
						if _G.Highlight then v20(p53, _G.LeverColor) end
					elseif _G.EspBook and p53.Name == "LiveHintBook" then
						if _G.Text then v22(p53, "Book", _G.BookColor) end
						if _G.Highlight then v20(p53, _G.BookColor) end
					elseif _G.EspBreaker and p53.Name == "LiveBreakerPolePickup" then
						if _G.Text then v22(p53, "Breaker", _G.BreakerColor) end
						if _G.Highlight then v20(p53, _G.BreakerColor) end
					elseif _G.FuseEsp and p53.Name == "FuseObtain" then
						if _G.Text then v22(p53, "Fuse", _G.FuseColor) end
						if _G.Highlight then v20(p53, _G.FuseColor) end
					elseif _G.GeneratorEsp and p53.Name == "MinesGenerator" then
						if _G.Text then v22(p53, "Generator", _G.GeneratorColor) end
						if _G.Highlight then v20(p53, _G.GeneratorColor) end
					elseif _G.AnchorEsp and p53.Name == "MinesAnchor" then
						if _G.Text and p53:FindFirstChild("Sign") and p53.Sign:FindFirstChild("TextLabel") then
							v22(p53, "Anchor : " .. p53.Sign.TextLabel.Text, _G.AnchorColor)
						end
						if _G.Highlight then v20(p53, _G.AnchorColor) end
					elseif _G.WaterPumpEsp and p53.Name == "WaterPump" then
						if _G.Text then v22(p53, "WaterPump", _G.WaterPumpColor) end
						if _G.Highlight then v20(p53, _G.WaterPumpColor) end
					elseif _G.LockerEsp and p53.Name == "Locker_Large" then
						if _G.Text then v22(p53, "Locker", _G.LockerColor) end
						if _G.Highlight then v20(p53, _G.LockerColor) end
					elseif _G.EspCloset and p53.Name == "Wardrobe" then
						if _G.Text then v22(p53, "Wardrobe", _G.ClosetColor) end
						if _G.Highlight then v20(p53, _G.ClosetColor) end
					elseif _G.EspGoldPile and p53.Name == "GoldPile" then
						if _G.Text then v22(p53, "Gold | " .. tostring(p53:GetAttribute("GoldValue")), _G.GoldColor) end
						if _G.Highlight then v20(p53, _G.GoldColor) end
					elseif _G.ItemEsp and (p53:GetAttribute("Pickup") or p53:GetAttribute("PropType")) then
						local Handle = p53:FindFirstChild("Handle") or p53:FindFirstChild("Prop") or p53
						if _G.Text then v22(Handle, p53.Name, _G.ItemColor) end
						if _G.Highlight then v20(p53, _G.ItemColor) end
					elseif _G.LootEsp and (p53.Name == "ChestBox" or p53.Name == "ChestBoxLocked" or p53.Name == "Toolshed_Small" or p53.Name == "Toolbox" or p53.Name == "Chest_Vine") then
						if _G.Text and p53:FindFirstChild("Main") then
							v22(p53.Main, p53.Name, _G.LootColor)
						end
						if _G.Highlight then v20(p53, _G.LootColor) end
					end
				elseif p53:IsA("ProximityPrompt") then
					if _G.InstantInteract then p53.HoldDuration = 0 end
					if _G.IncreasedDistance then p53.MaxActivationDistance = _G.DistanceInteract end
					if _G.InteractNoclip then p53.RequiresLineOfSight = false end
				end
			end

			local function v149(p54)
				if not p54 then return end
				local connection = p54.DescendantAdded:Connect(function(descendant)
					if not _G.StopLag then
						task.wait(0.7)
						v147(descendant)
					end
				end)
				for _, d in pairs(p54:GetDescendants()) do
					v147(d)
				end
				task.spawn(function()
					repeat task.wait() until not _G.EnableVisual
					connection:Disconnect()
				end)
			end

			local cr = workspace:FindFirstChild("CurrentRooms")
			if cr then
				local connection = cr.ChildAdded:Connect(v149)
				for _, r in pairs(cr:GetChildren()) do
					v149(r)
				end
				repeat task.wait() until not _G.EnableVisual
				t1.EnableVisual = false
				connection:Disconnect()
			else
				t1.EnableVisual = false
			end
		end)
	end
})

local v157 = Visuals:AddDependencyBox()

v157:AddDivider()
v157:AddToggle("InstantInteract", {
	Text = "Instant Interact",
	Default = false,
	Tooltip = "Instant Interact",
	Callback = function(p55)
		_G.InstantInteract = p55
		if not _G.InstantInteract or not workspace:FindFirstChild("CurrentRooms") then return end
		for _, descendant in pairs(workspace.CurrentRooms:GetDescendants()) do
			if descendant:IsA("ProximityPrompt") then
				descendant.HoldDuration = 0
			end
		end
	end
})
v157:AddToggle("MaxInteract", {
	Text = "Max Interact",
	Default = false,
	Tooltip = "More Interact Distance",
	Callback = function(p56)
		_G.IncreasedDistance = p56
		if not _G.IncreasedDistance or not workspace:FindFirstChild("CurrentRooms") then return end
		for _, descendant in pairs(workspace.CurrentRooms:GetDescendants()) do
			if descendant:IsA("ProximityPrompt") then
				descendant.MaxActivationDistance = _G.DistanceInteract
			end
		end
	end
})
v157:AddToggle("InteractThroughObjects", {
	Text = "Interact Through Objects",
	Default = false,
	Tooltip = "Interact Through Objects",
	Callback = function(p57)
		_G.InteractNoclip = p57
		if not _G.InteractNoclip or not workspace:FindFirstChild("CurrentRooms") then return end
		for _, descendant in pairs(workspace.CurrentRooms:GetDescendants()) do
			if descendant:IsA("ProximityPrompt") then
				descendant.RequiresLineOfSight = false
			end
		end
	end
})
v157:AddDivider()

local function applyCurrentRoomAssetEsp(targetNames, enabled, colorGetter, labelFn)
	local cr = workspace:FindFirstChild("CurrentRooms")
	local room = cr and cr:FindFirstChild(tostring(GetLatestRoom()))
	local assets = room and room:FindFirstChild("Assets")
	if not assets then return end

	for _, descendant in pairs(assets:GetDescendants()) do
		local match = false
		if type(targetNames) == "function" then
			match = targetNames(descendant)
		elseif type(targetNames) == "table" then
			match = table.find(targetNames, descendant.Name) ~= nil
		else
			match = (descendant.Name == targetNames)
		end

		if match then
			if enabled then
				local col = colorGetter()
				if _G.Text then
					local adornee, txt = labelFn(descendant)
					if adornee and not adornee:FindFirstChild("CreateText : Blacking") then
						v22(adornee, txt, col)
					end
				end
				if _G.Highlight and not descendant:FindFirstChild("CreateHighlight : Blacking") then
					v20(descendant, col)
				end
			else
				for _, d in pairs(descendant:GetDescendants()) do
					if d.Name == "CreateText : Blacking" or d.Name == "CreateHighlight : Blacking" then
						d:Destroy()
					end
				end
				if descendant:FindFirstChild("CreateText : Blacking") then
					descendant["CreateText : Blacking"]:Destroy()
				end
				if descendant:FindFirstChild("CreateHighlight : Blacking") then
					descendant["CreateHighlight : Blacking"]:Destroy()
				end
			end
		end
	end
end

v157:AddToggle("Doorsesp", {
	Text = "Doors",
	Default = false,
	Tooltip = "Esp Doors",
	Callback = function(p58)
		_G.DoorsEsp = p58
		if not _G.DoorsEsp then return end
		pcall(function()
			local cr = workspace:FindFirstChild("CurrentRooms")
			local latest = GetLatestRoom()
			local v164 = cr and cr:FindFirstChild(tostring(latest))
			local v165 = cr and cr:FindFirstChild(tostring(latest + 1))
			if not (v164 and v164:FindFirstChild("Door") and v164.Door:FindFirstChild("Door")) then return end
			if _G.Highlight then
				v20(v164.Door.Door, _G.DoorsColor)
			end
			if _G.Text then
				local rawName = (v165 and v165:GetAttribute("RawName")) or "Room"
				local floorVal = GetFloor()
				local txt = (floorVal == "Mines")
					and (tostring(rawName):gsub("Mines_", "") .. " | " .. tostring(latest + 101))
					or (tostring(rawName):gsub(floorVal .. "_", "") .. " | " .. tostring(latest + 1) .. (v164.Door:FindFirstChild("Lock") and " [Lock]" or ""))
				v22(v164.Door.Door, txt, _G.DoorsColor)
			end
		end)
	end
})

if GetFloor() == "Hotel" or GetFloor() == "Backdoor" then
	v157:AddToggle("Keysesp", {
		Text = "Keys",
		Default = false,
		Tooltip = "Esp Keys",
		Callback = function(p59)
			_G.KeyEsp = p59
			applyCurrentRoomAssetEsp("KeyObtain", p59, function() return _G.KeyColor end, function(d) return d, "Key" end)
		end
	})

	if GetFloor() == "Backdoor" then
		v157:AddToggle("Timeesp", {
			Text = "Time Levers",
			Default = false,
			Tooltip = "Esp Time Levers",
			Callback = function(p60)
				_G.EspLever = p60
				applyCurrentRoomAssetEsp("TimerLever", p60, function() return _G.LeverColor end, function(d) return d, "Lever" end)
			end
		})
	end

	if GetFloor() == "Hotel" then
		v157:AddToggle("Leversesp", {
			Text = "Levers",
			Default = false,
			Tooltip = "Esp Levers",
			Callback = function(p61)
				_G.EspLever = p61
				applyCurrentRoomAssetEsp("LeverForGate", p61, function() return _G.LeverColor end, function(d) return d, "Lever" end)
			end
		})
		v157:AddToggle("Booksesp", {
			Text = "Books",
			Default = false,
			Tooltip = "Esp Books",
			Callback = function(p62)
				_G.EspBook = p62
				applyCurrentRoomAssetEsp("LiveHintBook", p62, function() return _G.BookColor end, function(d) return d, "Book" end)
			end
		})
		v157:AddToggle("Breakersesp", {
			Text = "Breakers",
			Default = false,
			Tooltip = "Esp Breakers",
			Callback = function(p63)
				_G.EspBreaker = p63
				applyCurrentRoomAssetEsp("LiveBreakerPolePickup", p63, function() return _G.BreakerColor end, function(d) return d, "Breaker" end)
			end
		})
	end
elseif GetFloor() == "Mines" then
	v157:AddToggle("Fusesesp", {
		Text = "Fuses",
		Default = false,
		Tooltip = "Esp Fuses",
		Callback = function(p64)
			_G.FuseEsp = p64
			applyCurrentRoomAssetEsp("FuseObtain", p64, function() return _G.FuseColor end, function(d) return d, "Fuse" end)
		end
	})
	v157:AddToggle("Generatorsesp", {
		Text = "Generators",
		Default = false,
		Tooltip = "Esp Generators",
		Callback = function(p65)
			_G.GeneratorEsp = p65
			applyCurrentRoomAssetEsp("MinesGenerator", p65, function() return _G.GeneratorColor end, function(d) return d, "Generator" end)
		end
	})
	v157:AddToggle("Anchoresp", {
		Text = "Anchor",
		Default = false,
		Tooltip = "Esp Anchor",
		Callback = function(p66)
			_G.AnchorEsp = p66
			applyCurrentRoomAssetEsp("MinesAnchor", p66, function() return _G.AnchorColor end, function(d)
				local signTxt = (d:FindFirstChild("Sign") and d.Sign:FindFirstChild("TextLabel") and d.Sign.TextLabel.Text) or "?"
				return d, "Anchor : " .. signTxt
			end)
		end
	})
	v157:AddToggle("WaterPumpesp", {
		Text = "WaterPump",
		Default = false,
		Tooltip = "Esp WaterPump",
		Callback = function(p67)
			_G.WaterPumpEsp = p67
			applyCurrentRoomAssetEsp("WaterPump", p67, function() return _G.WaterPumpColor end, function(d) return d, "WaterPump" end)
		end
	})
	v157:AddToggle("Lockersesp", {
		Text = "Lockers",
		Default = false,
		Tooltip = "Esp Lockers",
		Callback = function(p68)
			_G.LockerEsp = p68
			applyCurrentRoomAssetEsp("Locker_Large", p68, function() return _G.LockerColor end, function(d) return d, "Locker" end)
		end
	})
end

if GetFloor() == "Hotel" then
	v157:AddToggle("Closetesp", {
		Text = "Closet",
		Default = false,
		Tooltip = "Esp Closets",
		Callback = function(p69)
			_G.EspCloset = p69
			applyCurrentRoomAssetEsp("Wardrobe", p69, function() return _G.ClosetColor end, function(d) return d, "Wardrobe" end)
		end
	})
end

v157:AddToggle("Goldesp", {
	Text = "Gold Pile",
	Default = false,
	Tooltip = "Esp GoldPile",
	Callback = function(p70)
		_G.EspGoldPile = p70
		applyCurrentRoomAssetEsp("GoldPile", p70, function() return _G.GoldColor end, function(d)
			return d, "Gold | " .. tostring(d:GetAttribute("GoldValue"))
		end)
	end
})
v157:AddToggle("Lootesp", {
	Text = "Loot",
	Default = false,
	Tooltip = "Esp Loot",
	Callback = function(p71)
		_G.LootEsp = p71
		applyCurrentRoomAssetEsp({ "ChestBox", "ChestBoxLocked", "Toolshed_Small", "Toolbox", "Chest_Vine" }, p71, function() return _G.LootColor end, function(d)
			return d:FindFirstChild("Main") or d, d.Name
		end)
	end
})
v157:AddToggle("Itemsesp", {
	Text = "Items",
	Default = false,
	Tooltip = "Esp Items",
	Callback = function(p72)
		_G.ItemEsp = p72
		applyCurrentRoomAssetEsp(function(d)
			return d:IsA("Model") and (d:GetAttribute("Pickup") or d:GetAttribute("PropType"))
		end, p72, function() return _G.ItemColor end, function(d)
			return d:FindFirstChild("Handle") or d:FindFirstChild("Prop") or d, d.Name
		end)
	end
})
v157:AddToggle("Entitysesp", {
	Text = "Entitys",
	Default = false,
	Tooltip = "Esp Entitys",
	Callback = function(p73)
		_G.EspEntity = p73
		if not (_G.EspEntity and t1.Entity == false) then
			return
		end
		t1.Entity = true

		local connection = workspace.ChildAdded:Connect(function(child)
			if not table.find(_G.entitynames, child.Name) then
				return
			end
			task.wait(0.1)
			if _G.Highlight == true and not child:FindFirstChildOfClass("Humanoid") then
				Instance.new("Humanoid").Parent = child
			end
			if _G.Text == true then
				if child.Name ~= "SeekMovingNewClone" then
					v22(child, child.Name:gsub("Moving", " | Entity"), _G.EntityColor)
				else
					v22(child, child.Name:gsub("MovingNewClone", " | Entity"), _G.EntityColor)
				end
			end
			if _G.Highlight == true then
				if child:FindFirstChild("RushNew") then child.RushNew.Transparency = 0.99 end
				if child:FindFirstChild("Core") then child.Core.Transparency = 0.99 end
				if child:FindFirstChild("Main") then child.Main.Transparency = 0.99 end
				v20(child, _G.EntityColor)
			end
		end)

		local function v226(p74)
			if not (p74 and p74:IsA("Model") and table.find(_G.entitynames, p74.Name)) then
				return
			end
			task.wait(0.1)
			if _G.Highlight then
				v20(p74, _G.EntityColor)
			end
		end

		local roomConns = {}
		local function setup(room)
			local assets = room and room:WaitForChild("Assets", 5)
			if not assets then return end
			local c = assets.DescendantAdded:Connect(function(descendant)
				if not _G.StopLag then
					task.wait(1)
					v226(descendant)
				end
			end)
			table.insert(roomConns, c)
			for _, d in pairs(assets:GetDescendants()) do
				v226(d)
			end
		end

		local cr = workspace:FindFirstChild("CurrentRooms")
		local connection2
		if cr then
			connection2 = cr.ChildAdded:Connect(function(child)
				if not _G.StopLag then
					setup(child)
				end
			end)
			for _, child in pairs(cr:GetChildren()) do
				if not _G.StopLag then
					setup(child)
				end
			end
		end

		task.spawn(function()
			repeat task.wait() until not _G.EspEntity
			t1.Entity = false
			connection:Disconnect()
			if connection2 then connection2:Disconnect() end
			for _, c in ipairs(roomConns) do
				pcall(function() c:Disconnect() end)
			end
		end)
	end
})

if GetFloor() == "Mines" then
	v157:AddToggle("Guidingesp", {
		Text = "Guiding Light",
		Default = false,
		Tooltip = "Esp Guiding Light",
		Callback = function(p75)
			_G.GuidingLightEsp = p75
			if not (_G.GuidingLightEsp and t1.Guiding == false) then
				return
			end
			t1.Guiding = true

			local function v236(p76)
				if not (p76 and p76:IsA("Part") and p76.Name == "Guidance") then
					return
				end
				task.wait(0.1)
				if _G.Text then v22(p76, "Guiding Light", _G.GuidingLightColor) end
				if _G.Highlight then
					v20(p76, _G.GuidingLightColor)
					p76.Transparency = 0
				end
			end

			local cam = workspace.CurrentCamera
			local connection = cam.ChildAdded:Connect(v236)
			for _, c in pairs(cam:GetChildren()) do
				v236(c)
			end

			task.spawn(function()
				repeat task.wait() until not _G.GuidingLightEsp
				t1.Guiding = false
				connection:Disconnect()
			end)
		end
	})
end

v157:AddToggle("PlayersEsp", {
	Text = "Players",
	Default = false,
	Tooltip = "Esp Players",
	Callback = function(p77)
		_G.EspPlayer = p77
		if not (_G.EspPlayer and t1.Player == false) then
			return
		end
		t1.Player = true

		local function v243(p78)
			local function applyCharEsp(character)
				if not character then return end
				local hum = character:WaitForChild("Humanoid", 5)
				local UpperTorso = character:WaitForChild("UpperTorso", 5) or character:WaitForChild("HumanoidRootPart", 5)
				if not (hum and UpperTorso) then return end
				task.wait(0.1)
				if _G.Text then
					v22(UpperTorso, p78.DisplayName .. " | Health : " .. tostring(hum.Health), _G.PlayersColor)
				end
				if _G.Highlight then
					v20(character, _G.PlayersColor)
				end
			end

			p78.CharacterAdded:Connect(applyCharEsp)
			if p78.Character then
				applyCharEsp(p78.Character)
			end
		end

		local connection = Players.PlayerAdded:Connect(function(player)
			if player ~= LocalPlayer then v243(player) end
		end)
		for _, p in pairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then v243(p) end
		end

		task.spawn(function()
			repeat task.wait() until not _G.EspPlayer
			t1.Player = false
			connection:Disconnect()
			for _, player in pairs(Players:GetPlayers()) do
				if player ~= LocalPlayer and player.Character then
					for _, d in pairs(player.Character:GetDescendants()) do
						if d.Name == "CreateText : Blacking" or d.Name == "CreateHighlight : Blacking" then
							d:Destroy()
						end
					end
				end
			end
		end)
	end
})
v157:SetupDependencies({
	{ Toggles.EnableVisuals, true }
})

local Colors = v145:AddTab("Colors")

Colors:AddLabel("Door"):AddColorPicker("DoorsColor", {
	Default = Color3.fromRGB(5, 255, 0),
	Title = "Doors Color",
	Transparency = nil,
	Callback = function(p79)
		_G.DoorsColor = p79
	end
})

if GetFloor() == "Backdoor" then
	Colors:AddLabel("Key"):AddColorPicker("KeysColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Keys Color",
		Transparency = nil,
		Callback = function(p80)
			_G.KeyColor = p80
		end
	})
	Colors:AddLabel("Lever"):AddColorPicker("TimeColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Time Levers Color",
		Transparency = nil,
		Callback = function(p81)
			_G.LeverColor = p81
		end
	})
end

if GetFloor() == "Hotel" then
	Colors:AddLabel("Key"):AddColorPicker("KeysColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Keys Color",
		Transparency = nil,
		Callback = function(p82)
			_G.KeyColor = p82
		end
	})
	Colors:AddLabel("Lever"):AddColorPicker("LeversColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Levers Color",
		Transparency = nil,
		Callback = function(p83)
			_G.LeverColor = p83
		end
	})
	Colors:AddLabel("Book"):AddColorPicker("BooksColor", {
		Default = Color3.fromRGB(0, 25, 255),
		Title = "Books Color",
		Transparency = nil,
		Callback = function(p84)
			_G.BookColor = p84
		end
	})
	Colors:AddLabel("Breaker"):AddColorPicker("BreakersColor", {
		Default = Color3.fromRGB(0, 25, 255),
		Title = "Breakers Color",
		Transparency = nil,
		Callback = function(p85)
			_G.BreakerColor = p85
		end
	})
end

if GetFloor() == "Mines" then
	Colors:AddLabel("Fuse"):AddColorPicker("FusesColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Fuses Color",
		Transparency = nil,
		Callback = function(p86)
			_G.FuseColor = p86
		end
	})
	Colors:AddLabel("Generator"):AddColorPicker("GeneratorColor", {
		Default = Color3.fromRGB(203, 255, 0),
		Title = "Generator Color",
		Transparency = nil,
		Callback = function(p87)
			_G.GeneratorColor = p87
		end
	})
	Colors:AddLabel("Anchor"):AddColorPicker("AnchorColor", {
		Default = Color3.fromRGB(73, 0, 255),
		Title = "Anchor Color",
		Transparency = nil,
		Callback = function(p88)
			_G.AnchorColor = p88
		end
	})
	Colors:AddLabel("WaterPump"):AddColorPicker("WaterPumpColor", {
		Default = Color3.fromRGB(73, 0, 255),
		Title = "WaterPump Color",
		Transparency = nil,
		Callback = function(p89)
			_G.WaterPumpColor = p89
		end
	})
	Colors:AddLabel("Locker"):AddColorPicker("LockerColor", {
		Default = Color3.fromRGB(56, 127, 0),
		Title = "Locker Color",
		Transparency = nil,
		Callback = function(p90)
			_G.LockerColor = p90
		end
	})
end

if GetFloor() == "Hotel" then
	Colors:AddLabel("Closet"):AddColorPicker("ClosetColor", {
		Default = Color3.fromRGB(56, 127, 0),
		Title = "Closet Color",
		Transparency = nil,
		Callback = function(p91)
			_G.ClosetColor = p91
		end
	})
end

Colors:AddLabel("Gold"):AddColorPicker("GoldColor", {
	Default = Color3.fromRGB(219, 255, 0),
	Title = "Gold Color",
	Transparency = nil,
	Callback = function(p92)
		_G.GoldColor = p92
	end
})
Colors:AddLabel("Loot"):AddColorPicker("LootColor", {
	Default = Color3.fromRGB(219, 255, 0),
	Title = "Loot Color",
	Transparency = nil,
	Callback = function(p93)
		_G.LootColor = p93
	end
})
Colors:AddLabel("Item"):AddColorPicker("ItemColor", {
	Default = Color3.fromRGB(0, 255, 230),
	Title = "Item Color",
	Transparency = nil,
	Callback = function(p94)
		_G.ItemColor = p94
	end
})
Colors:AddLabel("Entity"):AddColorPicker("EntitysColor", {
	Default = Color3.fromRGB(255, 0, 0),
	Title = "Entitys Color",
	Transparency = nil,
	Callback = function(p95)
		_G.EntityColor = p95
	end
})

if GetFloor() == "Mines" then
	Colors:AddLabel("Guiding Light"):AddColorPicker("GuidingColor", {
		Default = Color3.fromRGB(0, 255, 230),
		Title = "Guiding Light Color",
		Transparency = nil,
		Callback = function(p96)
			_G.GuidingLightColor = p96
		end
	})
end

Colors:AddLabel("Player"):AddColorPicker("PlayersColor", {
	Default = Color3.fromRGB(5, 255, 0),
	Title = "Players Color",
	Transparency = nil,
	Callback = function(p97)
		_G.PlayersColor = p97
	end
})

local v262 = t2.Main:AddLeftTabbox()
local Bypass = v262:AddTab("Bypass")

if GetFloor() == "Hotel" or GetFloor() == "Mines" then
	Bypass:AddToggle("BypassSeekChase", {
		Text = "Bypass Seek Chase",
		Default = false,
		Tooltip = "Remove Seek Chase [Everyone]",
		Callback = function(p98)
			_G.SeekBypass = p98
		end
	})

	if GetFloor() == "Mines" then
		Bypass:AddToggle("BypassCheat", {
			Text = "Bypass Anti Cheat",
			Default = false,
			Tooltip = "Interact Ladder",
			Callback = function(p99)
				_G.BypassAntiCheatBest = p99
				if _G.BypassAntiCheatBest ~= true then
					FireDoorsRemote("ClimbLadder")
					lib:Notify("Bypass Anti Cheat is Disabled")
				else
					lib:Notify("Interact Ladder to Bypass Anti Cheat")
				end
			end
		})
	end

	Bypass:AddDivider()
end

Bypass:AddDropdown("SelectSpeedBypass", {
	Values = { "Version1", "Version2" },
	Default = 2,
	Multi = false,
	Text = "Select Speed Bypass",
	Tooltip = "Select a Speed Bypass Anti Cheat",
	Callback = function(p100)
		_G.VersionBypassSpeed = p100
	end
})
Bypass:AddToggle("BypassSpeed", {
	Text = "Bypass Speed Anti Cheat",
	Default = false,
	Tooltip = "Bypass Speed Anti Cheat",
	Callback = function(p101)
		_G.AntiCheat = p101
		if _G.AntiCheat then
			Options.SpeedBoostSlie:SetMax(35)
			if _G.VersionBypassSpeed == "Version1" then
				_G.AntiCheatv1 = true
			elseif _G.VersionBypassSpeed == "Version2" then
				_G.AntiCheatv2 = true
			end
		else
			Options.SpeedBoostSlie:SetMax(6)
			_G.SelectBoots = 6
			_G.AntiCheatv1 = false
			_G.AntiCheatv2 = false
		end
	end
})

if GetFloor() == "Mines" or GetFloor() == "Hotel" then
	local Lag = v262:AddTab("Lag")

	if GetFloor() == "Mines" then
		Lag:AddToggle("AntilagSeek", {
			Text = "Anti Lag Seek Chase",
			Default = false,
			Tooltip = "Anti Lag On Seek Chase",
			Callback = function(p102)
				_G.AntiLagSeek = p102
				if _G.AntiLagSeek == false then
					_G.StopLag = false
				end
			end
		})
	end

	Lag:AddToggle("AntiLagLight", {
		Text = "Anti Lag Light",
		Default = false,
		Tooltip = "Anti Lag Light",
		Callback = function(p103)
			_G.AntiLagLight = p103
		end
	})
end

local Notification = t2.Main:AddLeftTabbox():AddTab("Notification")

Notification:AddToggle("EventNotify", {
	Text = "Event",
	Default = false,
	Tooltip = "Enable Event Notify",
	Callback = function(p104)
		_G.NotifyEvent = p104
		if not (_G.NotifyEvent and t1.Event == false) then
			return
		end
		t1.Event = true

		local entityMessages = {
			RushMoving = { notify = "[Event Notification] : Rush Is Coming Find Hide Spot!", caption = "Rush Is Coming Find Hide Spot!", chatKey = "ChatRush" },
			AmbushMoving = { notify = "[Event Notification] : Ambush Is Coming Find Hide Spot!", caption = "Ambush Is Coming Find Hide Spot!", chatKey = "ChatAmbush" },
			SeekMovingNewClone = { notify = "[Event Notification] : Seek Chase GoodLuck!", caption = "Seek Chase GoodLuck!", chatKey = "ChatSeek" },
			Eyes = { notify = "[Event Notification] : Eyes has Spawn Avoid looking at it!", caption = "Eyes has Spawn Avoid looking at it!", chatKey = "ChatEyes" },
			A60 = { notify = "[Event Notifier] : A60 Is Coming Find Hide Spot!", caption = "A60 Is Coming Find Hide Spot!", chatKey = "Chata60" },
			A120 = { notify = "[Event Notifier] : A120 Is Coming Find Hide Spot!", caption = "A120 Is Coming Find Hide Spot!", chatKey = "Chata120" },
			BackdoorRush = { notify = "[Event Notifier] : Blitz Is Coming Find Hide Spot!", caption = "Blitz Is Coming Find Hide Spot!", chatKey = "ChatBlitz" },
			BackdoorLookman = { notify = "[Event Notifier] : Lookman Is Coming Find Hide Spot!", caption = "Lookman Is Coming Find Hide Spot!", chatKey = "ChatLookman" }
		}

		local connection = workspace.ChildAdded:Connect(function(child)
			if not table.find(_G.entitynames, child.Name) then
				return
			end
			repeat
				task.wait()
			until not child:IsDescendantOf(workspace) or LocalPlayer:DistanceFromCharacter(child:GetPivot().Position) < 1000
			if not child:IsDescendantOf(workspace) then return end

			local info = entityMessages[child.Name] or { notify = "[Event Notification] : something Is Coming", caption = "something Is Coming" }
			if _G.LibraryNotification then
				lib:Notify(info.notify)
				local Sound2 = Instance.new("Sound")
				Sound2.Parent = game:GetService("SoundService")
				Sound2.SoundId = "rbxassetid://4590657391"
				Sound2.Volume = 5
				Sound2.PlayOnRemove = true
				Sound2:Destroy()
			end
			if _G.chat and info.chatKey and _G[info.chatKey] then
				pcall(function()
					game:GetService("TextChatService").TextChannels.RBXGeneral:SendAsync(_G[info.chatKey])
				end)
			end
			if _G.CaptionNotification then
				_G.CaptionText = info.caption
				v18()
			end
		end)

		task.spawn(function()
			repeat task.wait() until not _G.NotifyEvent
			t1.Event = false
			connection:Disconnect()
		end)
	end
})
Notification:AddToggle("ChatNotify", {
	Text = "Chat Notify",
	Default = false,
	Tooltip = "Chat Notify",
	Callback = function(p105)
		_G.chat = p105
	end
})

local t5 = {
	Main = v6:AddTab("Additional")
}
local Trolling = t5.Main:AddRightTabbox():AddTab("Trolling")

Trolling:AddDropdown("PlayerSelect", {
	SpecialType = "Player",
	Text = "Select Players",
	Tooltip = "Select Player",
	Callback = function(p106)
		_G.SelectPlayer = p106
	end
})
Trolling:AddDropdown("SelectBackpack", {
	Values = { "Character", "Backpack" },
	Default = 1,
	Multi = false,
	Text = "Player Items Backpack",
	Tooltip = "Select Backpack",
	Callback = function(p107)
		_G.BackpackSelect = p107
	end
})
Trolling:AddDivider()
Trolling:AddButton({
	Text = "Use tool",
	Func = function()
		pcall(function()
			local targetP = Players:FindFirstChild(tostring(_G.SelectPlayer))
			local container = targetP and targetP:FindFirstChild(tostring(_G.BackpackSelect))
			if container then
				for _, child in pairs(container:GetChildren()) do
					if child:IsA("Tool") and child:FindFirstChild("Remote") then
						child.Remote:FireServer()
					end
				end
			end
		end)
	end,
	DoubleClick = false,
	Tooltip = "Use Select Player Tool"
})
Trolling:AddToggle("SpamTool", {
	Text = "Spam Tool",
	Default = false,
	Tooltip = "Spam Select Player Tool",
	Callback = function(p108)
		_G.SpamTool = p108
	end
})
Trolling:AddToggle("Stun", {
	Text = "Stun self",
	Default = false,
	Tooltip = "Stun self",
	Callback = function(p109)
		if LocalPlayer.Character then
			LocalPlayer.Character:SetAttribute("Stunned", p109)
		end
	end
})
Trolling:AddToggle("SpamEquipSelf", {
	Text = "Spam Equip self",
	Default = false,
	Tooltip = "Spam Equip Tool self",
	Callback = function(p110)
		_G.ToolEquip = p110
	end
})

local Functions = t5.Main:AddRightTabbox():AddTab("Functions")

Functions:AddButton({
	Text = "Reset Character",
	Func = function()
		FireDoorsRemote("Underwater", true)
	end,
	DoubleClick = false,
	Tooltip = "real dead [22 - 25 sec]"
})
Functions:AddButton({
	Text = "Stop Reset Character",
	Func = function()
		FireDoorsRemote("Underwater", false)
	end,
	DoubleClick = false,
	Tooltip = "real dead [Stop]"
})
Functions:AddDivider()
Functions:AddButton({
	Text = "Teleport To Lobby",
	Func = function()
		lib:Notify("Teleport To Lobby")
		task.wait(0.5)
		FireDoorsRemote("Lobby")
	end,
	DoubleClick = true,
	Tooltip = "Double Click To Teleport To Lobby"
})
Functions:AddButton({
	Text = "Play Again",
	Func = function()
		lib:Notify("Play Again")
		FireDoorsRemote("PlayAgain")
	end,
	DoubleClick = true,
	Tooltip = "Click To Play Again"
})
Functions:AddButton({
	Text = "Claim Knobs & Reset",
	Func = function()
		lib:Notify("Claim Knobs")
		FireDoorsRemote("Statistics")
		task.wait(1)
		if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
			LocalPlayer.Character:FindFirstChildOfClass("Humanoid").Health = -1
		end
	end,
	DoubleClick = true,
	Tooltip = "Double Click To Reset Character"
})
Functions:AddButton({
	Text = "Revive (Not Free)",
	Func = function()
		lib:Notify("Revive")
		FireDoorsRemote("Revive")
	end,
	DoubleClick = true,
	Tooltip = "Click To Revive"
})

local v285 = t5.Main:AddLeftTabbox():AddTab("Item Shop")

if GetFloor() == "Mines" then
	v285:AddDropdown("SelectItem", {
		Values = { "Straplight", "Flashlight", "Bulklight", "BandagePack" },
		Default = 1,
		Multi = false,
		Text = "Select Item",
		Tooltip = "Select Item",
		Callback = function(p111)
			_G.Itemshop = p111
		end
	})
else
	v285:AddDropdown("MyMultiDropdown", {
		Values = { "Lockpick", "Vitamins", "Flashlight", "Lighter" },
		Default = 1,
		Multi = false,
		Text = "Select Item",
		Tooltip = "Select Item",
		Callback = function(p112)
			_G.Itemshop = p112
		end
	})
end

v285:AddSlider("MySlider", {
	Text = "Number of items",
	Default = 1,
	Min = 1,
	Max = 10,
	Rounding = 0,
	Compact = true,
	Callback = function(p113)
		_G.ItemNumber = p113
	end
})
v285:AddDivider()
v285:AddButton({
	Text = "Buy Select Items",
	Func = function()
		local Itemshop = _G.Itemshop
		local ItemNumber = _G.ItemNumber or 1
		local t6 = {}
		for i = 1, ItemNumber do
			table.insert(t6, i, Itemshop)
		end
		FireDoorsRemote("PreRunShop", t6)
	end,
	DoubleClick = false,
	Tooltip = "Buy Select Items"
})

if GetFloor() == "Hotel" or GetFloor() == "Mines" then
	t5.Main:AddLeftTabbox():AddTab("Rift"):AddButton({
		Text = "Unlock Golden Rift",
		Func = function()
			pcall(function()
				local r100 = workspace.CurrentRooms["100"]
				local riftSpawn = (GetFloor() == "Mines") and r100.RiftSpawn or r100.Assets.RiftSpawn
				riftSpawn.Rift.StarCenter.StarRiftPrompt.Enabled = true
				riftSpawn.Rift.StarCenter.Rift.Transparency = 0
			end)
		end,
		DoubleClick = false,
		Tooltip = "Room 100 or 200 Only"
	})

	local v290 = t5.Main:AddLeftTabbox():AddTab("infinite Item")
	if GetFloor() == "Hotel" then
		v290:AddToggle("InfSkeletonKey", {
			Text = "Infinite SkeletonKey",
			Default = false,
			Tooltip = "Infinite SkeletonKey",
			Callback = function(p114)
				_G.InfSkeletonKey = p114
			end
		})
	end
	v290:AddToggle("InfShears", {
		Text = "Infinite Shears",
		Default = false,
		Tooltip = "Infinite Shears",
		Callback = function(p115)
			_G.InfShear = p115
		end
	})
end

if GetFloor() == "Mines" then
	local v291 = t5.Main:AddLeftTabbox():AddTab("Beat [Need Byass anti cheat]")

	v291:AddToggle("TeleportNextDoor", {
		Text = "Auto Teleport to Next Door",
		Default = false,
		Tooltip = "Need Byass anti cheat",
		Callback = function(p116)
			_G.Tpnextdoor = p116
		end
	})
	v291:AddDivider()
	v291:AddButton({
		Text = "Teleport to Next Door",
		Func = function()
			pcall(function()
				local Door = workspace.CurrentRooms[tostring(GetLatestRoom())].Door
				LocalPlayer.Character:PivotTo(Door.Door.CFrame)
				Door.ClientOpen:FireServer()
			end)
		end,
		DoubleClick = false,
		Tooltip = "Need Byass anti cheat"
	})
	v291:AddSlider("DoneAnchorSolverLoop", {
		Text = "Done Anchor Solver Loop ",
		Default = 4,
		Min = 4,
		Max = 6,
		Rounding = 0,
		Compact = true,
		Callback = function(p117)
			_G.AnchorSolverloop = p117
		end
	})
	v291:AddButton({
		Text = "Done Anchor Solver",
		Func = function()
			pcall(function()
				for _ = 1, _G.AnchorSolverloop do
					local frame = LocalPlayer.PlayerGui.MainUI.MainFrame.AnchorHintFrame
					local designated = frame.AnchorCode.Text
					local code = frame.Code.Text
					local n50 = workspace.CurrentRooms["50"]

					for _, child in pairs(n50._NestHandler:GetChildren()) do
						if child.Name == "MinesAnchor" and child.Sign.TextLabel.Text == designated then
							LocalPlayer.Character:PivotTo(child.LeverHitbox.CFrame)
							task.wait(0.2)
							child.AnchorRemote:InvokeServer(code)
							task.wait(0.25)
						end
					end

					LocalPlayer.Character:PivotTo(n50._NestHandler.Console.Button.CFrame)
					task.wait(0.25)
					if fireproximityprompt then
						fireproximityprompt(n50._NestHandler.Console.Button.ActivateEventPrompt)
					end
					task.wait(0.1)
				end
			end)
		end,
		DoubleClick = false,
		Tooltip = "Need Byass anti cheat"
	})
	for idx = 1, 3 do
		v291:AddButton({
			Text = "Done WaterPump [" .. tostring(idx) .. "]",
			Func = function()
				pcall(function()
					local flood = workspace.CurrentRooms["100"]._DamHandler["Flood" .. tostring(idx)]
					for _, child in pairs(flood.Pumps:GetChildren()) do
						if child.Name == "WaterPump" then
							task.wait()
							LocalPlayer.Character:PivotTo(child.Wheel.CFrame)
							task.wait(0.15)
							if fireproximityprompt then
								fireproximityprompt(child.Wheel.ValvePrompt)
							end
						end
					end
				end)
			end,
			DoubleClick = false,
			Tooltip = "Need Byass anti cheat"
		})
	end
	v291:AddButton({
		Text = "End",
		Func = function()
			pcall(function()
				local r100 = workspace.CurrentRooms["100"]
				LocalPlayer.Character:PivotTo(r100.Assets.MinesGenerator.Lever.CFrame)
				task.wait(0.25)
				if fireproximityprompt then
					fireproximityprompt(r100.Assets.MinesGenerator.Fuses.FusesPrompt)
					task.wait(0.25)
					LocalPlayer.Character:PivotTo(r100.Assets.MinesGateButton.Button.CFrame)
					task.wait(0.25)
					fireproximityprompt(r100.Assets.MinesGateButton.Button.ActivateEventPrompt)
					task.wait(0.25)
					LocalPlayer.Character:PivotTo(r100._DamHandler._OutsideCutscene.DungeonDoor.DoubleDoors.DoorCore.CFrame)
					task.wait(0.25)
					fireproximityprompt(r100._DamHandler._OutsideCutscene.DungeonDoor.DoubleDoors.ActivateEventPrompt)
				end
			end)
		end,
		DoubleClick = false,
		Tooltip = "Need Byass anti cheat"
	})
end

local t8 = {
	Main = v6:AddTab("Settings")
}
local v309 = t8.Main:AddLeftTabbox():AddTab("Esp Settings")

v309:AddToggle("EnableText", {
	Text = "Enable Text",
	Default = true,
	Tooltip = "Esp Text",
	Callback = function(p118)
		_G.Text = p118
	end
})
v309:AddSlider("TextSize", {
	Text = "TextSize ",
	Default = 20,
	Min = 20,
	Max = 100,
	Rounding = 0,
	Compact = true,
	Callback = function(p119)
		_G.TextSize = p119
	end
})
v309:AddDivider()
v309:AddToggle("EnableHighlight", {
	Text = "Enable Highlight",
	Default = true,
	Tooltip = "Esp Highlight",
	Callback = function(p120)
		_G.Highlight = p120
	end
})
v309:AddSlider("FillTransparency", {
	Text = "FillTransparency ",
	Default = 0.9,
	Min = 0,
	Max = 1,
	Rounding = 1,
	Compact = true,
	Callback = function(p121)
		_G.FillTransparency = p121
	end
})
v309:AddSlider("OutlineTransparency", {
	Text = "OutlineTransparency ",
	Default = 0,
	Min = 0,
	Max = 1,
	Rounding = 1,
	Compact = true,
	Callback = function(p122)
		_G.OutlineTransparency = p122
	end
})

local Notification2 = t8.Main:AddRightTabbox():AddTab("Notification")

Notification2:AddToggle("Libraryon", {
	Text = "Library",
	Default = true,
	Tooltip = "Enable Library Notification",
	Callback = function(p123)
		_G.LibraryNotification = p123
	end
})
Notification2:AddDivider()
Notification2:AddButton({
	Text = "Send Caption Text",
	Func = function()
		_G.CaptionText = "Caption Text Test"
		v18()
	end,
	DoubleClick = false,
	Tooltip = "Test Caption Text"
})
Notification2:AddToggle("Caption", {
	Text = "Caption",
	Default = true,
	Tooltip = "Enable Caption Notification",
	Callback = function(p124)
		_G.CaptionNotification = p124
	end
})
Notification2:AddInput("CaptionIdSuncd", {
	Default = "3848738542",
	Numeric = false,
	Finished = false,
	Text = "Sound Id",
	Tooltip = "Your Sound Id",
	Placeholder = "Sound Id",
	Callback = function(p125)
		_G.CaptionId = p125
	end
})
Notification2:AddSlider("TimeCaption", {
	Text = "Time ",
	Default = 5,
	Min = 1,
	Max = 20,
	Rounding = 0,
	Compact = true,
	Callback = function(p126)
		_G.CaptionTime = p126
	end
})
Notification2:AddSlider("VolumeCaption", {
	Text = "Volume ",
	Default = 5,
	Min = 1,
	Max = 10,
	Rounding = 0,
	Compact = true,
	Callback = function(p127)
		_G.CaptionVolume = p127
	end
})

local v311 = t8.Main:AddRightTabbox():AddTab("Chat Notify")

v311:AddInput("chatRush", {
	Default = "Rush Has Spawn",
	Numeric = false,
	Finished = false,
	Text = "Rush",
	Tooltip = "Your Rush Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p128)
		_G.ChatRush = p128
	end
})
v311:AddInput("chatAmbush", {
	Default = "Ambush Has Spawn",
	Numeric = false,
	Finished = false,
	Text = "Ambush",
	Tooltip = "Your Ambush Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p129)
		_G.ChatAmbush = p129
	end
})
v311:AddInput("chatSeek", {
	Default = "Seek Chase GoodLuck",
	Numeric = false,
	Finished = false,
	Text = "Seek",
	Tooltip = "Your Seek Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p130)
		_G.ChatSeek = p130
	end
})
v311:AddInput("chatEyes", {
	Default = "Eyes has Spawn Avoid looking at it",
	Numeric = false,
	Finished = false,
	Text = "Eyes",
	Tooltip = "Your Eyes Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p131)
		_G.ChatEyes = p131
	end
})
v311:AddInput("chata60", {
	Default = "A60 Has Spawn",
	Numeric = false,
	Finished = false,
	Text = "A60",
	Tooltip = "Your A60 Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p132)
		_G.Chata60 = p132
	end
})
v311:AddInput("chata120", {
	Default = "A120 Has Spawn",
	Numeric = false,
	Finished = false,
	Text = "A120",
	Tooltip = "Your A120 Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p133)
		_G.Chata120 = p133
	end
})
v311:AddInput("chatBlitz", {
	Default = "Blitz Has Spawn",
	Numeric = false,
	Finished = false,
	Text = "Blitz",
	Tooltip = "Your Blitz Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p134)
		_G.ChatBlitz = p134
	end
})
v311:AddInput("chatLookman", {
	Default = "Lookman has Spawn Avoid looking at it",
	Numeric = false,
	Finished = false,
	Text = "Lookman",
	Tooltip = "Your Lookman Chat Notify",
	Placeholder = "Chat Notify",
	Callback = function(p135)
		_G.ChatLookman = p135
	end
})

local v312 = t8.Main:AddLeftTabbox():AddTab("Third Person")

v312:AddToggle("ThirdPersonHead", {
	Text = "Head",
	Default = false,
	Tooltip = "See your Head",
	Callback = function(p136)
		_G.ThirdPersonHead = p136
	end
})
v312:AddSlider("ThirdPersonMove", {
	Text = "Move ",
	Default = 0,
	Min = -3,
	Max = 3,
	Rounding = 1,
	Compact = true,
	Callback = function(p137)
		_G.ThirdPersonMove = p137
	end
})
v312:AddSlider("ThirdPersonUp", {
	Text = "Up ",
	Default = 0,
	Min = 0,
	Max = 1,
	Rounding = 2,
	Compact = true,
	Callback = function(p138)
		_G.ThirdPersonUp = p138
	end
})

local t11 = {
	["UI Settings"] = v6:AddTab("UI Settings")
}

RunService.RenderStepped:Connect(function()
	pcall(function()
		local ping = 0
		pcall(function()
			ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		local floorVal = GetFloor()
		local latest = GetLatestRoom()
		if floorVal == "Mines" then
			local oxy = math.floor((LocalPlayer.Character and LocalPlayer.Character:GetAttribute("Oxygen")) or 100)
			lib:SetWatermark(("%s : Oxygen | %s : CurrentRooms | %s : ms"):format(oxy, math.floor(latest + 100), ping))
		elseif floorVal == "Backdoor" then
			local fr = ReplicatedStorage:FindFirstChild("FloorReplicated")
			local timer = (fr and fr:FindFirstChild("DigitalTimer") and math.floor(fr.DigitalTimer.Value)) or 0
			lib:SetWatermark(("%s : Time | %s : CurrentRooms | %s : ms"):format(timer, math.floor(latest), ping))
		else
			lib:SetWatermark(("%s : CurrentRooms | %s : ms"):format(math.floor(latest), ping))
		end
	end)
end)

lib:OnUnload(function()
	print("Unloaded!")
	lib.Unloaded = true
end)

local Menu = t11["UI Settings"]:AddLeftGroupbox("Menu")

if getexecutorname then
	pcall(getexecutorname)
end

local isMob = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
lib.KeybindFrame.Visible = not isMob
_G.ShowKb = not isMob

Menu:AddToggle("ShowKeybindToggle", {
	Text = "Show Keybind",
	Default = _G.ShowKb,
	Tooltip = "Show or hide the keybind list.",
	Callback = function(p145)
		_G.ShowKb = p145
		lib.KeybindFrame.Visible = (p145 == true)
	end
})

Menu:AddToggle("ShowCustomCursor", {
	Text = "Fix Cursor",
	Default = true,
	Tooltip = "Fix Your Cursor",
	Callback = function(p146)
		_G.CustomCursor = p146
	end
})
Menu:AddButton("Copy Discord Server Link", function()
	if setclipboard then
		setclipboard("https://discord.gg/j25CmcJrwN")
	end
	lib:Notify("Copy Discord Server Link : Done!")
end)
Menu:AddDivider()
Menu:AddButton("Unload", function()
	v12()
	if getgenv then
		getgenv().blackkingloaded = false
	end
	lib:Unload()
end)
Menu:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", {
	Default = "RightControl",
	NoUI = true,
	Text = "Menu keybind"
})
lib.ToggleKeybind = Options.MenuKeybind
lib2:SetLibrary(lib)
lib3:SetLibrary(lib)
lib3:IgnoreThemeSettings()
lib3:SetIgnoreIndexes({ "MenuKeybind" })
lib2:SetFolder("blackking")
lib3:SetFolder("blackking/doorssave")
lib3:BuildConfigSection(t11["UI Settings"])
lib2:ApplyToTab(t11["UI Settings"])
lib3:LoadAutoloadConfig()

local function IYCallback(p147)
	if p147 == "Yes" then
		loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
	end
end

pcall(function()
	local BindableFunction = Instance.new("BindableFunction")
	BindableFunction.OnInvoke = IYCallback
	game:GetService("StarterGui"):SetCore("SendNotification", {
		Title = "You Want Infinite Yield?",
		Text = "From Blackking",
		Duration = 30,
		Button1 = "Yes",
		Button2 = "No",
		Icon = "rbxassetid://",
		Callback = BindableFunction
	})
end)

v18()
