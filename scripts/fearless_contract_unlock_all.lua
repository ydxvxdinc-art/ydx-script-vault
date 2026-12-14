-- ============================================================
-- [AGENTS!] FEARLESS CONTRACT - COMPLETE UNLOCK ALL & CHANGER
-- GameId: 10768266283 | PlaceId: 126053292546368
-- GUI: biblioteca custom (source.lua) + Drawing ESP
-- ============================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Debris = game:GetService("Debris")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")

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
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then
        for _, gui in ipairs(pg:GetChildren()) do
            local name = gui.Name or ""
            if name == "YDX_FC_ESP_Gui" or name == "YDX_FC_CombatHud" or name == "FC_GuiV2" then
                pcall(function() gui:Destroy() end)
            end
        end
    end
    for _, bindName in ipairs({
        "YDX_FC_Aimbot",
        "YDX_FC_CombatFovCircle",
        "YDX_FC_ThirdPerson",
    }) do
        pcall(function() RunService:UnbindFromRenderStep(bindName) end)
    end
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
        TargetLead = true,
        MinimapEsp = true,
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
                    if type(decoded.Combat) == "table" then
                        for k, v in pairs(decoded.Combat) do
                            PersistentState.Combat[k] = v
                        end
                    end
                    if type(decoded.SelectedAgent) == "string" then
                        PersistentState.SelectedAgent = decoded.SelectedAgent
                    end
                    if type(decoded.EquippedCardId) == "string" then
                        PersistentState.EquippedCardId = decoded.EquippedCardId
                    end
                    if type(decoded.EquippedTitleId) == "string" then
                        PersistentState.EquippedTitleId = decoded.EquippedTitleId
                    end
                    if type(decoded.AccountLevel) == "number" then
                        PersistentState.AccountLevel = decoded.AccountLevel
                    end
                    if type(decoded.MasteryLevel) == "number" then
                        PersistentState.MasteryLevel = decoded.MasteryLevel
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

-- ============================================================
-- 2. SERVICES / MODS / HELPERS
-- ============================================================
local Cfg = PersistentState.Combat
local LocalPlayer = Players.LocalPlayer
local Workspace = workspace
local Camera = Workspace.CurrentCamera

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
        out.level = PersistentState.AccountLevel or 500
        out.accountLevel = PersistentState.AccountLevel or 500
        out.masteryLevel = PersistentState.MasteryLevel or 30
        out.masteryActLevel = 10
        out.masteryFlourish = 3
        out.flourishTier = 3
        out.masteryBorder = 4
        if PersistentState.EquippedCardId then
            out.cardId = PersistentState.EquippedCardId
            out.playerCardId = PersistentState.EquippedCardId
            out.bannerId = PersistentState.EquippedCardId
        end
        if PersistentState.EquippedTitleId then out.titleId = PersistentState.EquippedTitleId end
    end
    return out
end

local function xSyncAttributes()
    if not LocalPlayer then return end
    pcall(function()
        if PersistentState.EquippedCardId and LocalPlayer:GetAttribute("PlayerCardId") ~= PersistentState.EquippedCardId then
            LocalPlayer:SetAttribute("PlayerCardId", PersistentState.EquippedCardId)
        end
        if PersistentState.EquippedTitleId and LocalPlayer:GetAttribute("TitleId") ~= PersistentState.EquippedTitleId then
            LocalPlayer:SetAttribute("TitleId", PersistentState.EquippedTitleId)
        end
        if PersistentState.SelectedAgent and LocalPlayer:GetAttribute("Agent") ~= PersistentState.SelectedAgent then
            LocalPlayer:SetAttribute("Agent", PersistentState.SelectedAgent)
        end
        if LocalPlayer:GetAttribute("AccountLevel") ~= (PersistentState.AccountLevel or 500) then
            LocalPlayer:SetAttribute("AccountLevel", PersistentState.AccountLevel or 500)
        end
        local char = LocalPlayer.Character
        if char then
            if PersistentState.EquippedSkins then
                char:SetAttribute("EquippedSkinId", tostring(next(PersistentState.EquippedSkins) or ""))
            end
            if PersistentState.EquippedBuddies then
                char:SetAttribute("EquippedBuddyId", tostring(next(PersistentState.EquippedBuddies) or ""))
            end
        end
    end)
end

-- ============================================================
-- 3. LIBRARY DE UI (source.lua embutido)
-- ============================================================
local library = { count = 0, queue = {}, callbacks = {}, rainbowtable = {}, toggled = true, binds = {} }
local defaults;

do
	local dragger = {};
	do
        local players = game:service('Players');
		local player = players.LocalPlayer;
		local mouse = player:GetMouse();
		local run = game:service('RunService');
		local stepped = run.Stepped;
		dragger.new = function(obj)
			spawn(function()
				local minitial;
				local initial;
				local isdragging;
				obj.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
						isdragging = true;
						minitial = input.Position;
						initial = obj.Position;
						local con;
						con = stepped:Connect(function()
							if isdragging then
								local delta = Vector3.new(mouse.X, mouse.Y, 0) - minitial;
								obj.Position = UDim2.new(initial.X.Scale, initial.X.Offset + delta.X, initial.Y.Scale, initial.Y.Offset + delta.Y);
							else
								con:Disconnect();
							end;
						end);
						input.Changed:Connect(function()
							if input.UserInputState == Enum.UserInputState.End then
								isdragging = false;
							end;
						end);
					end;
				end);
			end)
		end;
    end
    
    local types = {}; do
        types.__index = types;
        function types.window(name, options)
            library.count = library.count + 1
            local newWindow = library:Create('Frame', {
                Name = name;
                Size = UDim2.new(0, 190, 0, 30);
                BackgroundColor3 = options.topcolor;
                BorderSizePixel = 0;
                Parent = library.container;
                Position = UDim2.new(0, (15 + (200 * library.count) - 200), 0, 0);
                ZIndex = 3;
                library:Create('TextLabel', {
                    Text = name;
                    Size = UDim2.new(1, -10, 1, 0);
                    Position = UDim2.new(0, 5, 0, 0);
                    BackgroundTransparency = 1;
                    Font = Enum.Font.Code;
                    TextSize = options.titlesize;
                    Font = options.titlefont;
                    TextColor3 = options.titletextcolor;
                    TextStrokeTransparency = library.options.titlestroke;
                    TextStrokeColor3 = library.options.titlestrokecolor;
                    ZIndex = 3;
                });
                library:Create("TextButton", {
                    Size = UDim2.new(0, 30, 0, 30);
                    Position = UDim2.new(1, -35, 0, 0);
                    BackgroundTransparency = 1;
                    Text = "-";
                    TextSize = options.titlesize;
                    Font = options.titlefont;--Enum.Font.Code;
                    Name = 'window_toggle';
                    TextColor3 = options.titletextcolor;
                    TextStrokeTransparency = library.options.titlestroke;
                    TextStrokeColor3 = library.options.titlestrokecolor;
                    ZIndex = 3;
                });
                library:Create("Frame", {
                    Name = 'Underline';
                    Size = UDim2.new(1, 0, 0, 2);
                    Position = UDim2.new(0, 0, 1, -2);
                    BackgroundColor3 = (options.underlinecolor ~= "rainbow" and options.underlinecolor or Color3.new());
                    BorderSizePixel = 0;
                    ZIndex = 3;
                });
                library:Create('Frame', {
                    Name = 'container';
                    Position = UDim2.new(0, 0, 1, 0);
                    Size = UDim2.new(1, 0, 0, 0);
                    BorderSizePixel = 0;
                    BackgroundColor3 = options.bgcolor;
                    ClipsDescendants = false;
                    library:Create('UIListLayout', {
                        Name = 'List';
                        SortOrder = Enum.SortOrder.LayoutOrder;
                    })
                });
            })
            
            if options.underlinecolor == "rainbow" then
                table.insert(library.rainbowtable, newWindow:FindFirstChild('Underline'))
            end

            local window = setmetatable({
                count = 0;
                object = newWindow;
                container = newWindow.container;
                toggled = true;
                flags   = {};

            }, types)

            table.insert(library.queue, {
                w = window.object;
                p = window.object.Position;
            })

            newWindow:FindFirstChild("window_toggle").MouseButton1Click:connect(function()
                window.toggled = not window.toggled;
                newWindow:FindFirstChild("window_toggle").Text = (window.toggled and "+" or "-")
                if (not window.toggled) then
                    window.container.ClipsDescendants = true;
                end
                wait();
                local y = 0;
                for i, v in next, window.container:GetChildren() do
                    if (not v:IsA('UIListLayout')) then
                        y = y + v.AbsoluteSize.Y;
                    end
                end 

                local targetSize = window.toggled and UDim2.new(1, 0, 0, y+5) or UDim2.new(1, 0, 0, 0);
                local targetDirection = window.toggled and "In" or "Out"

                window.container:TweenSize(targetSize, targetDirection, "Quad", 0.15, true)
                wait(.15)
                if window.toggled then
                    window.container.ClipsDescendants = false;
                end
            end)

            return window;
        end
        
        function types:Resize()
            local y = 0;
            for i, v in next, self.container:GetChildren() do
                if (not v:IsA('UIListLayout')) then
                    y = y + v.AbsoluteSize.Y;
                end
            end 
            self.container.Size = UDim2.new(1, 0, 0, y+5)
        end
        
        function types:GetOrder() 
            local c = 0;
            for i, v in next, self.container:GetChildren() do
                if (not v:IsA('UIListLayout')) then
                    c = c + 1
                end
            end
            return c
        end
        
        function types:Toggle(name, options, callback)
            local default  = options.default or false;
            local location = options.location or self.flags;
            local flag     = options.flag or "";
            local callback = callback or function() end;
            
            location[flag] = default;

            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                LayoutOrder = self:GetOrder();
                library:Create('TextLabel', {
                    Name = name;
                    Text = "\r" .. name;
                    BackgroundTransparency = 1;
                    TextColor3 = library.options.textcolor;
                    Position = UDim2.new(0, 5, 0, 0);
                    Size     = UDim2.new(1, -5, 1, 0);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    library:Create('TextButton', {
                        Text = (location[flag] and utf8.char(10003) or "");
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        Name = 'Checkmark';
                        Size = UDim2.new(0, 20, 0, 20);
                        Position = UDim2.new(1, -25, 0, 4);
                        TextColor3 = library.options.textcolor;
                        BackgroundColor3 = library.options.bgcolor;
                        BorderColor3 = library.options.bordercolor;
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                    })
                });
                Parent = self.container;
            });
                
            local function click(t)
                location[flag] = not location[flag];
                callback(location[flag])
                check:FindFirstChild(name).Checkmark.Text = location[flag] and utf8.char(10003) or "";
            end

            check:FindFirstChild(name).Checkmark.MouseButton1Click:connect(click)
            library.callbacks[flag] = click;

            if location[flag] == true then
                callback(location[flag])
            end

            self:Resize();
            return {
                Set = function(self, b)
                    location[flag] = b;
                    callback(location[flag])
                    check:FindFirstChild(name).Checkmark.Text = location[flag] and utf8.char(10003) or "";
                end
            }
        end
        
        function types:Button(name, callback)
            callback = callback or function() end;
            
            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                LayoutOrder = self:GetOrder();
                library:Create('TextButton', {
                    Name = name;
                    Text = name;
                    BackgroundColor3 = library.options.btncolor;
                    BorderColor3 = library.options.bordercolor;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    TextColor3 = library.options.textcolor;
                    Position = UDim2.new(0, 5, 0, 5);
                    Size     = UDim2.new(1, -10, 0, 20);
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                });
                Parent = self.container;
            });
            
            check:FindFirstChild(name).MouseButton1Click:connect(callback)
            self:Resize();

            return {
                Fire = function()
                    callback();
                end
            }
        end
        
        function types:Box(name, options, callback)
            local type   = options.type or "";
            local default = options.default or "";
            local data = options.data
            local location = options.location or self.flags;
            local flag     = options.flag or "";
            local callback = callback or function() end;
            local min      = options.min or 0;
            local max      = options.max or 9e9;

            if type == 'number' and (not tonumber(default)) then
                location[flag] = default;
            else
                location[flag] = "";
                default = "";
            end

            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                LayoutOrder = self:GetOrder();
                library:Create('TextLabel', {
                    Name = name;
                    Text = "\r" .. name;
                    BackgroundTransparency = 1;
                    TextColor3 = library.options.textcolor;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    Position = UDim2.new(0, 5, 0, 0);
                    Size     = UDim2.new(1, -5, 1, 0);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    library:Create('TextBox', {
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                        Text = tostring(default);
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        Name = 'Box';
                        Size = UDim2.new(0, 60, 0, 20);
                        Position = UDim2.new(1, -65, 0, 3);
                        TextColor3 = library.options.textcolor;
                        BackgroundColor3 = library.options.boxcolor;
                        BorderColor3 = library.options.bordercolor;
                        PlaceholderColor3 = library.options.placeholdercolor;
                    })
                });
                Parent = self.container;
            });
        
            local box = check:FindFirstChild(name):FindFirstChild('Box');
            box.FocusLost:connect(function(e)
                local old = location[flag];
                if type == "number" then
                    local num = tonumber(box.Text)
                    if (not num) then
                        box.Text = tonumber(location[flag])
                    else
                        location[flag] = math.clamp(num, min, max)
                        box.Text = tonumber(location[flag])
                    end
                else
                    location[flag] = tostring(box.Text)
                end

                callback(location[flag], old, e)
            end)
            
            if type == 'number' then
                box:GetPropertyChangedSignal('Text'):connect(function()
                    box.Text = string.gsub(box.Text, "[%a+]", "");
                end)
            end
            
            self:Resize();
            return box
        end
        
        function types:Bind(name, options, callback)
            local location     = options.location or self.flags;
            local keyboardOnly = options.kbonly or false
            local flag         = options.flag or "";
            local callback     = callback or function() end;
            local default      = options.default;
            location[flag] = default;
            local banned = {
                Return = true;
                Space = true;
                Tab = true;
                Unknown = true;
            }
            
            local shortNames = {
                RightControl = 'RightCtrl';
                LeftControl = 'LeftCtrl';
                LeftShift = 'LShift';
                RightShift = 'RShift';
                MouseButton1 = "Mouse1";
                MouseButton2 = "Mouse2";
            }
            
            local allowed = {
                MouseButton1 = true;
                MouseButton2 = true;
            }      

            local nm = (default and (shortNames[default.Name] or default.Name) or "None");
            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 30);
                LayoutOrder = self:GetOrder();
                library:Create('TextLabel', {
                    Name = name;
                    Text = "\r" .. name;
                    BackgroundTransparency = 1;
                    TextColor3 = library.options.textcolor;
                    Position = UDim2.new(0, 5, 0, 0);
                    Size     = UDim2.new(1, -5, 1, 0);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    BorderColor3     = library.options.bordercolor;
                    BorderSizePixel  = 1;
                    library:Create('TextButton', {
                        Name = 'Keybind';
                        Text = nm;
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        Size = UDim2.new(0, 60, 0, 20);
                        Position = UDim2.new(1, -65, 0, 5);
                        TextColor3 = library.options.textcolor;
                        BackgroundColor3 = library.options.bgcolor;
                        BorderColor3     = library.options.bordercolor;
                        BorderSizePixel  = 1;
                    })
                });
                Parent = self.container;
            });
             
            local button = check:FindFirstChild(name).Keybind;
            button.MouseButton1Click:connect(function()
                library.binding = true

                button.Text = "..."
                local a, b = game:GetService('UserInputService').InputBegan:wait();
                local name = tostring(a.KeyCode.Name);
                local typeName = tostring(a.UserInputType.Name);

                if (a.UserInputType ~= Enum.UserInputType.Keyboard and (allowed[a.UserInputType.Name]) and (not keyboardOnly)) or (a.KeyCode and (not banned[a.KeyCode.Name])) then
                    local name = (a.UserInputType ~= Enum.UserInputType.Keyboard and a.UserInputType.Name or a.KeyCode.Name);
                    location[flag] = (a);
                    button.Text = shortNames[name] or name;
                    
                else
                    if (location[flag]) then
                        if (not pcall(function()
                            return location[flag].UserInputType
                        end)) then
                            local name = tostring(location[flag])
                            button.Text = shortNames[name] or name
                        else
                            local name = (location[flag].UserInputType ~= Enum.UserInputType.Keyboard and location[flag].UserInputType.Name or location[flag].KeyCode.Name);
                            button.Text = shortNames[name] or name;
                        end
                    end
                end

                wait(0.1)  
                library.binding = false;
            end)
            
            if location[flag] then
                button.Text = shortNames[tostring(location[flag].Name)] or tostring(location[flag].Name)
            end

            library.binds[flag] = {
                location = location;
                callback = callback;
            };

            self:Resize();
        end
    
        function types:Section(name)
            local order = self:GetOrder();
            local determinedSize = UDim2.new(1, 0, 0, 25)
            local determinedPos = UDim2.new(0, 0, 0, 4);
            local secondarySize = UDim2.new(1, 0, 0, 20);
                        
            if order == 0 then
                determinedSize = UDim2.new(1, 0, 0, 21)
                determinedPos = UDim2.new(0, 0, 0, -1);
                secondarySize = nil
            end
            
            local check = library:Create('Frame', {
                Name = 'Section';
                BackgroundTransparency = 1;
                Size = determinedSize;
                BackgroundColor3 = library.options.sectncolor;
                BorderSizePixel = 0;
                LayoutOrder = order;
                library:Create('TextLabel', {
                    Name = 'section_lbl';
                    Text = name;
                    BackgroundTransparency = 0;
                    BorderSizePixel = 0;
                    BackgroundColor3 = library.options.sectncolor;
                    TextColor3 = library.options.textcolor;
                    Position = determinedPos;
                    Size     = (secondarySize or UDim2.new(1, 0, 1, 0));
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                });
                Parent = self.container;
            });
        
            self:Resize();
        end

        function types:Slider(name, options, callback)
            local default = options.default or options.min;
            local min     = options.min or 0;
            local max      = options.max or 1;
            local location = options.location or self.flags;
            local precise  = options.precise  or false -- e.g 0, 1 vs 0, 0.1, 0.2, ...
            local flag     = options.flag or "";
            local callback = callback or function() end

            location[flag] = default;

            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                LayoutOrder = self:GetOrder();
                library:Create('TextLabel', {
                    Name = name;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    Text = "\r" .. name;
                    BackgroundTransparency = 1;
                    TextColor3 = library.options.textcolor;
                    Position = UDim2.new(0, 5, 0, 2);
                    Size     = UDim2.new(1, -5, 1, 0);
                    TextXAlignment = Enum.TextXAlignment.Left;
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    library:Create('Frame', {
                        Name = 'Container';
                        Size = UDim2.new(0, 60, 0, 20);
                        Position = UDim2.new(1, -65, 0, 3);
                        BackgroundTransparency = 1;
                        --BorderColor3 = library.options.bordercolor;
                        BorderSizePixel = 0;
                        library:Create('TextLabel', {
                            Name = 'ValueLabel';
                            Text = default;
                            BackgroundTransparency = 1;
                            TextColor3 = library.options.textcolor;
                            Position = UDim2.new(0, -10, 0, 0);
                            Size     = UDim2.new(0, 1, 1, 0);
                            TextXAlignment = Enum.TextXAlignment.Right;
                            Font = library.options.font;
                            TextSize = library.options.fontsize;
                            TextStrokeTransparency = library.options.textstroke;
                            TextStrokeColor3 = library.options.strokecolor;
                        });
                        library:Create('TextButton', {
                            Name = 'Button';
                            Size = UDim2.new(0, 5, 1, -2);
                            Position = UDim2.new(0, 0, 0, 1);
                            AutoButtonColor = false;
                            Text = "";
                            BackgroundColor3 = Color3.fromRGB(20, 20, 20);
                            BorderSizePixel = 0;
                            ZIndex = 2;
                            TextStrokeTransparency = library.options.textstroke;
                            TextStrokeColor3 = library.options.strokecolor;
                        });
                        library:Create('Frame', {
                            Name = 'Line';
                            BackgroundTransparency = 0;
                            Position = UDim2.new(0, 0, 0.5, 0);
                            Size     = UDim2.new(1, 0, 0, 1);
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255);
                            BorderSizePixel = 0;
                        });
                    })
                });
                Parent = self.container;
            });

            local overlay = check:FindFirstChild(name);

            local renderSteppedConnection;
            local inputBeganConnection;
            local inputEndedConnection;
            local mouseLeaveConnection;
            local mouseDownConnection;
            local mouseUpConnection;

            check:FindFirstChild(name).Container.MouseEnter:connect(function()
                local function update()
                    if renderSteppedConnection then renderSteppedConnection:disconnect() end 
                    

                    renderSteppedConnection = game:GetService('RunService').RenderStepped:connect(function()
                        local mouse = game:GetService("UserInputService"):GetMouseLocation()
                        local percent = (mouse.X - overlay.Container.AbsolutePosition.X) / (overlay.Container.AbsoluteSize.X)
                        percent = math.clamp(percent, 0, 1)
                        percent = tonumber(string.format("%.2f", percent))

                        overlay.Container.Button.Position = UDim2.new(math.clamp(percent, 0, 0.99), 0, 0, 1)
                        
                        local num = min + (max - min) * percent
                        local value = (precise and num or math.floor(num))

                        overlay.Container.ValueLabel.Text = value;
                        callback(tonumber(value))
                        location[flag] = tonumber(value)
                    end)
                end

                local function disconnect()
                    if renderSteppedConnection then renderSteppedConnection:disconnect() end
                    if inputBeganConnection then inputBeganConnection:disconnect() end
                    if inputEndedConnection then inputEndedConnection:disconnect() end
                    if mouseLeaveConnection then mouseLeaveConnection:disconnect() end
                    if mouseUpConnection then mouseUpConnection:disconnect() end
                end

                inputBeganConnection = check:FindFirstChild(name).Container.InputBegan:connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        update()
                    end
                end)

                inputEndedConnection = check:FindFirstChild(name).Container.InputEnded:connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        disconnect()
                    end
                end)

                mouseDownConnection = check:FindFirstChild(name).Container.Button.MouseButton1Down:connect(update)
                mouseUpConnection   = game:GetService("UserInputService").InputEnded:connect(function(a, b)
                    if a.UserInputType == Enum.UserInputType.MouseButton1 and (mouseDownConnection.Connected) then
                        disconnect()
                    end
                end)
            end)    

            if default ~= min then
                local percent = 1 - ((max - default) / (max - min))
                local number  = default 

                number = tonumber(string.format("%.2f", number))
                if (not precise) then
                    number = math.floor(number)
                end

                overlay.Container.Button.Position  = UDim2.new(math.clamp(percent, 0, 0.99), 0,  0, 1) 
                overlay.Container.ValueLabel.Text  = number
            end

            self:Resize();
            return {
                Set = function(self, value)
                    local percent = 1 - ((max - value) / (max - min))
                    local number  = value 

                    number = tonumber(string.format("%.2f", number))
                    if (not precise) then
                        number = math.floor(number)
                    end

                    overlay.Container.Button.Position  = UDim2.new(math.clamp(percent, 0, 0.99), 0,  0, 1) 
                    overlay.Container.ValueLabel.Text  = number
                    location[flag] = number
                    callback(number)
                end
            }
        end 

        function types:SearchBox(text, options, callback)
            local list = options.list or {};
            local flag = options.flag or "";
            local location = options.location or self.flags;
            local callback = callback or function() end;

            local busy = false;
            local box = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                LayoutOrder = self:GetOrder();
                library:Create('TextBox', {
                    Text = "";
                    PlaceholderText = text;
                    PlaceholderColor3 = Color3.fromRGB(60, 60, 60);
                    Font = library.options.font;
                    TextSize = library.options.fontsize;
                    Name = 'Box';
                    Size = UDim2.new(1, -10, 0, 20);
                    Position = UDim2.new(0, 5, 0, 4);
                    TextColor3 = library.options.textcolor;
                    BackgroundColor3 = library.options.dropcolor;
                    BorderColor3 = library.options.bordercolor;
                    TextStrokeTransparency = library.options.textstroke;
                    TextStrokeColor3 = library.options.strokecolor;
                    library:Create('ScrollingFrame', {
                        Position = UDim2.new(0, 0, 1, 1);
                        Name = 'Container';
                        BackgroundColor3 = library.options.btncolor;
                        ScrollBarThickness = 0;
                        BorderSizePixel = 0;
                        BorderColor3 = library.options.bordercolor;
                        Size = UDim2.new(1, 0, 0, 0);
                        library:Create('UIListLayout', {
                            Name = 'ListLayout';
                            SortOrder = Enum.SortOrder.LayoutOrder;
                        });
                        ZIndex = 2;
                    });
                });
                Parent = self.container;
            })

            local function rebuild(text)
                box:FindFirstChild('Box').Container.ScrollBarThickness = 0
                for i, child in next, box:FindFirstChild('Box').Container:GetChildren() do
                    if (not child:IsA('UIListLayout')) then
                        child:Destroy();
                    end
                end

                if #text > 0 then
                    for i, v in next, list do
                        if string.sub(string.lower(v), 1, string.len(text)) == string.lower(text) then
                            local button = library:Create('TextButton', {
                                Text = v;
                                Font = library.options.font;
                                TextSize = library.options.fontsize;
                                TextColor3 = library.options.textcolor;
                                BorderColor3 = library.options.bordercolor;
                                TextStrokeTransparency = library.options.textstroke;
                                TextStrokeColor3 = library.options.strokecolor;
                                Parent = box:FindFirstChild('Box').Container;
                                Size = UDim2.new(1, 0, 0, 20);
                                LayoutOrder = i;
                                BackgroundColor3 = library.options.btncolor;
                                ZIndex = 2;
                            })

                            button.MouseButton1Click:connect(function()
                                busy = true;
                                box:FindFirstChild('Box').Text = button.Text;
                                wait();
                                busy = false;

                                location[flag] = button.Text;
                                callback(location[flag])

                                box:FindFirstChild('Box').Container.ScrollBarThickness = 0
                                for i, child in next, box:FindFirstChild('Box').Container:GetChildren() do
                                    if (not child:IsA('UIListLayout')) then
                                        child:Destroy();
                                    end
                                end
                                box:FindFirstChild('Box').Container:TweenSize(UDim2.new(1, 0, 0, 0), 'Out', 'Quad', 0.25, true)
                            end)
                        end
                    end
                end

                local c = box:FindFirstChild('Box').Container:GetChildren()
                local ry = (20 * (#c)) - 20

                local y = math.clamp((20 * (#c)) - 20, 0, 100)
                if ry > 100 then
                    box:FindFirstChild('Box').Container.ScrollBarThickness = 5;
                end

                box:FindFirstChild('Box').Container:TweenSize(UDim2.new(1, 0, 0, y), 'Out', 'Quad', 0.25, true)
                box:FindFirstChild('Box').Container.CanvasSize = UDim2.new(1, 0, 0, (20 * (#c)) - 20)
            end

            box:FindFirstChild('Box'):GetPropertyChangedSignal('Text'):connect(function()
                if (not busy) then
                    rebuild(box:FindFirstChild('Box').Text)
                end
            end);

            local function reload(new_list)
                list = new_list;
                rebuild("")
            end
            self:Resize();
            return reload, box:FindFirstChild('Box');
        end
        
        function types:Dropdown(name, options, callback)
            local location = options.location or self.flags;
            local flag = options.flag or "";
            local callback = callback or function() end;
            local list = options.list or {};

            location[flag] = list[1]
            local check = library:Create('Frame', {
                BackgroundTransparency = 1;
                Size = UDim2.new(1, 0, 0, 25);
                BackgroundColor3 = Color3.fromRGB(25, 25, 25);
                BorderSizePixel = 0;
                LayoutOrder = self:GetOrder();
                library:Create('Frame', {
                    Name = 'dropdown_lbl';
                    BackgroundTransparency = 0;
                    BackgroundColor3 = library.options.dropcolor;
                    Position = UDim2.new(0, 5, 0, 4);
                    BorderColor3 = library.options.bordercolor;
                    Size     = UDim2.new(1, -10, 0, 20);
                    library:Create('TextLabel', {
                        Name = 'Selection';
                        Size = UDim2.new(1, 0, 1, 0);
                        Text = list[1];
                        TextColor3 = library.options.textcolor;
                        BackgroundTransparency = 1;
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                    });
                    library:Create("TextButton", {
                        Name = 'drop';
                        BackgroundTransparency = 1;
                        Size = UDim2.new(0, 20, 1, 0);
                        Position = UDim2.new(1, -25, 0, 0);
                        Text = 'v';
                        TextColor3 = library.options.textcolor;
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                    })
                });
                Parent = self.container;
            });
            
            local button = check:FindFirstChild('dropdown_lbl').drop;
            local input;
            
            button.MouseButton1Click:connect(function()
                if (input and input.Connected) then
                    return
                end 
                
                check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').TextColor3 = Color3.fromRGB(60, 60, 60);
                check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').Text = name;
                local c = 0;
                for i, v in next, list do
                    c = c + 20;
                end

                local size = UDim2.new(1, 0, 0, c)

                local clampedSize;
                local scrollSize = 0;
                if size.Y.Offset > 100 then
                    clampedSize = UDim2.new(1, 0, 0, 100)
                    scrollSize = 5;
                end
                
                local goSize = (clampedSize ~= nil and clampedSize) or size;    
                local container = library:Create('ScrollingFrame', {
                    TopImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';
                    BottomImage = 'rbxasset://textures/ui/Scroll/scroll-middle.png';
                    Name = 'DropContainer';
                    Parent = check:FindFirstChild('dropdown_lbl');
                    Size = UDim2.new(1, 0, 0, 0);
                    BackgroundColor3 = library.options.bgcolor;
                    BorderColor3 = library.options.bordercolor;
                    Position = UDim2.new(0, 0, 1, 0);
                    ScrollBarThickness = scrollSize;
                    CanvasSize = UDim2.new(0, 0, 0, size.Y.Offset);
                    ZIndex = 5;
                    ClipsDescendants = true;
                    library:Create('UIListLayout', {
                        Name = 'List';
                        SortOrder = Enum.SortOrder.LayoutOrder
                    })
                })

                for i, v in next, list do
                    local btn = library:Create('TextButton', {
                        Size = UDim2.new(1, 0, 0, 20);
                        BackgroundColor3 = library.options.btncolor;
                        BorderColor3 = library.options.bordercolor;
                        Text = v;
                        Font = library.options.font;
                        TextSize = library.options.fontsize;
                        LayoutOrder = i;
                        Parent = container;
                        ZIndex = 5;
                        TextColor3 = library.options.textcolor;
                        TextStrokeTransparency = library.options.textstroke;
                        TextStrokeColor3 = library.options.strokecolor;
                    })
                    
                    btn.MouseButton1Click:connect(function()
                        check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').TextColor3 = library.options.textcolor
                        check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').Text = btn.Text;

                        location[flag] = tostring(btn.Text);
                        callback(location[flag])

                        game:GetService('Debris'):AddItem(container, 0)
                        input:disconnect();
                    end)
                end
                
                container:TweenSize(goSize, 'Out', 'Quad', 0.15, true)
                
                local function isInGui(frame)
                    local mloc = game:GetService('UserInputService'):GetMouseLocation();
                    local mouse = Vector2.new(mloc.X, mloc.Y - 36);
                    
                    local x1, x2 = frame.AbsolutePosition.X, frame.AbsolutePosition.X + frame.AbsoluteSize.X;
                    local y1, y2 = frame.AbsolutePosition.Y, frame.AbsolutePosition.Y + frame.AbsoluteSize.Y;
                
                    return (mouse.X >= x1 and mouse.X <= x2) and (mouse.Y >= y1 and mouse.Y <= y2)
                end
                
                input = game:GetService('UserInputService').InputBegan:connect(function(a)
                    if a.UserInputType == Enum.UserInputType.MouseButton1 and (not isInGui(container)) then
                        check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').TextColor3 = library.options.textcolor
                        check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').Text       = location[flag];

                        container:TweenSize(UDim2.new(1, 0, 0, 0), 'In', 'Quad', 0.15, true)
                        wait(0.15)

                        game:GetService('Debris'):AddItem(container, 0)
                        input:disconnect();
                    end
                end)
            end)
            
            self:Resize();
            local function reload(self, array)
                options = array;
                location[flag] = array[1];
                pcall(function()
                    input:disconnect()
                end)
                check:WaitForChild('dropdown_lbl').Selection.Text = location[flag]
                check:FindFirstChild('dropdown_lbl'):WaitForChild('Selection').TextColor3 = library.options.textcolor
                game:GetService('Debris'):AddItem(container, 0)
            end

            return {
                Refresh = reload;
            }
        end
    end
    
    function library:Create(class, data)
        local obj = Instance.new(class);
        for i, v in next, data do
            if i ~= 'Parent' then
                
                if typeof(v) == "Instance" then
                    v.Parent = obj;
                else
                    obj[i] = v
                end
            end
        end
        
        obj.Parent = data.Parent;
        return obj
    end
    
    function library:CreateWindow(name, options)
        if (not library.container) then
            library.container = self:Create("ScreenGui", {
                self:Create('Frame', {
                    Name = 'Container';
                    Size = UDim2.new(1, -30, 1, 0);
                    Position = UDim2.new(0, 20, 0, 20);
                    BackgroundTransparency = 1;
                    Active = false;
                });
                Parent = game:GetService("CoreGui");
            }):FindFirstChild('Container');
        end
        
        if (not library.options) then
            library.options = setmetatable(options or {}, {__index = defaults})
        end
        
        local window = types.window(name, library.options);
        dragger.new(window.object);
        return window
    end
    
    default = {
        topcolor       = Color3.fromRGB(30, 30, 30);
        titlecolor     = Color3.fromRGB(255, 255, 255);
        
        underlinecolor = Color3.fromRGB(0, 255, 140);
        bgcolor        = Color3.fromRGB(35, 35, 35);
        boxcolor       = Color3.fromRGB(35, 35, 35);
        btncolor       = Color3.fromRGB(25, 25, 25);
        dropcolor      = Color3.fromRGB(25, 25, 25);
        sectncolor     = Color3.fromRGB(25, 25, 25);
        bordercolor    = Color3.fromRGB(60, 60, 60);

        font           = Enum.Font.SourceSans;
        titlefont      = Enum.Font.Code;

        fontsize       = 17;
        titlesize      = 18;

        textstroke     = 1;
        titlestroke    = 1;

        strokecolor    = Color3.fromRGB(0, 0, 0);

        textcolor      = Color3.fromRGB(255, 255, 255);
        titletextcolor = Color3.fromRGB(255, 255, 255);

        placeholdercolor = Color3.fromRGB(255, 255, 255);
        titlestrokecolor = Color3.fromRGB(0, 0, 0);
    }

    library.options = setmetatable({}, {__index = default})

    spawn(function()
        while true do
            for i=0, 1, 1 / 300 do              
                for _, obj in next, library.rainbowtable do
                    obj.BackgroundColor3 = Color3.fromHSV(i, 1, 1);
                end
                wait()
            end;
        end
    end)

    local function isreallypressed(bind, inp)
        local key = bind
        if typeof(key) == "Instance" then
            if key.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == key.KeyCode then
                return true;
            elseif tostring(key.UserInputType):find('MouseButton') and inp.UserInputType == key.UserInputType then
                return true
			end
        end
        if tostring(key):find'MouseButton' then
            return key == inp.UserInputType
        else
            return key == inp.KeyCode
        end
    end

    game:GetService("UserInputService").InputBegan:connect(function(input)
        if (not library.binding) then
            for idx, binds in next, library.binds do
                local real_binding = binds.location[idx];
                if real_binding and isreallypressed(real_binding, input) then
                    binds.callback(input, true)
                end
            end
        end
	end)
	game:GetService("UserInputService").InputEnded:connect(function(input)
        if (not library.binding) then
            for idx, binds in next, library.binds do
                local real_binding = binds.location[idx];
                if real_binding and isreallypressed(real_binding, input) then
                    binds.callback(input, false)
                end
            end
        end
    end)

end

-- ============================================================
-- 4. GUI WINDOWS (nova biblioteca)
-- ============================================================
local toggles = {
    abk = Enum.UserInputType.MouseButton2,
    iag = false,
    aimbot = true,
    silent = true,
    tracers = true,
    nESP = true,
    hESP = true,
    showfov = true,
    filled = false,
    abp = "Head",
    fov = 50,
    esp = true,
    boxes = true,
    hp = true,
    names = true,
    chams = true,
    rage = false,
    trigger = true,
    norecoil = true,
    rapid = true,
    wall = true,
    minimap = true,
    skinFx = true,
    finisher = true,
}

local gs = GuiService:GetGuiInset()
local sc = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
local tsp = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2 + 400)

local traced = {}

local combat = library:CreateWindow('Aimbot')
local visuals = library:CreateWindow('Visuals')

visuals:Section('ESP')
visuals:Toggle('Enemy ESP', { location = toggles, flag = "esp", default = true })
visuals:Toggle('Tracers', { location = toggles, flag = "tracers" })
visuals:Toggle('Name ESP', { location = toggles , flag = "nESP" })
visuals:Toggle('Box ESP', { location = toggles , flag = "hESP" })
visuals:Toggle('Chams Highlight', { location = toggles, flag = "chams", default = true })

combat:Section('Aimbot')
combat:Toggle('Silent Aim', { location = toggles, flag = "silent", default = true })
combat:Toggle('Aimbot', { location = toggles, flag = "aimbot" })
combat:Bind('Aimbot Hotkey', { location = toggles, flag = 'abk', kbonly = false, default = Enum.UserInputType.MouseButton2 },
function(k, b)
    toggles.iag = b;
end);
combat:Dropdown('Aim Part', { location = toggles, flag = 'abp', list = { "Head", "UpperTorso", "LowerTorso", "HumanoidRootPart" } });
combat:Toggle('Draw FOV Circle', { location = toggles, flag = 'showfov' })
combat:Toggle('Filled FOV Circle', { location = toggles, flag = 'filled' })
combat:Slider('FOV', { location = toggles, flag = 'fov', precise = false, default = 50, min = 50, max = 500 });
combat:Toggle('Rage Mode', { location = toggles, flag = "rage", default = false })
combat:Toggle('Trigger Bot', { location = toggles, flag = "trigger", default = true })
combat:Toggle('No Recoil / Spread', { location = toggles, flag = "norecoil", default = true })
combat:Toggle('Rapid Fire', { location = toggles, flag = "rapid", default = true })

-- ============================================================
-- 5. ESP / DESENHO (Drawing.new)
-- ============================================================
function createline()
    local a = Drawing.new("Line")
    a.Thickness = 1.5
    a.Transparency = 1
    a.Visible = true
    a.Color = Color3.fromRGB(0, 240, 90)
    a.From = tsp
    return a;
end;

function createname(text)
    local a = Drawing.new("Text")
    a.Transparency = 1
    a.Visible = true
    a.Color = Color3.fromRGB(0, 240, 90)
    a.Text = text
    a.Size = 15
    return a;
end;

function createcircle()
    local a = Drawing.new('Circle')
    a.Transparency = 0.3
    a.Thickness = 1.5
    a.Visible = true
    a.Color = Color3.fromRGB(0, 240, 90)
    a.Filled = false
    a.Radius = toggles.fov
    return a;
end;

function createsquare()
    local a = Drawing.new('Square')
    a.Transparency = 1
    a.Thickness = 1.5
    a.Visible = true
    a.Color = Color3.fromRGB(0, 240, 90)
    a.Filled = false;
    return a;
end;

local curc = createcircle();

function isInTeam(char)
    if player and players:GetPlayerFromCharacter(char) and players:GetPlayerFromCharacter(char).Team and player.Team then
        if player.FriendlyFire.Value then
            return false;
        else
            return (player.Team == players:GetPlayerFromCharacter(char).Team);
        end;
    end;
    return false;
end;

local gc = function()
    local nearest = math.huge
    local nearplr;
    for i, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and not isInTeam(v.Character) and v.Character:FindFirstChild(toggles.abp) then
            local pos = Camera:WorldToScreenPoint(v.Character[toggles.abp].Position)
            local diff = math.sqrt((pos.X - sc.X)^2 + (pos.Y + gs.Y - sc.Y)^2)
            if diff < nearest and diff < toggles.fov then
                nearest = diff;
                nearplr = v;
            end;
        end;
    end;
    return nearplr
end;

local getrel = function(x, y)
    local newx, newy;
    if x > sc.X then
        newx = -(sc.X - x)
        newx = newx / 5
    else
        newx = x - sc.X
        newx = newx / 5
    end;
    if y > sc.Y then
        newy = -(sc.Y - y)
        newy = newy / 5
    else
        newy = y - sc.Y
        newy = newy / 5
    end;
    return newx, newy
end;

-- Sincroniza atributos de nivel/mastery (unlock perfil)
RunService.Heartbeat:Connect(function()
    pcall(function()
        xPatchCatalog("ShopCatalog")
        xPatchAgents()
        xPatchBuddies()
        xPatchSprays()
        xPatchTitles()
        xSyncAttributes()
        SavePersistentState()
    end)
    task.wait(2)
end)

pcall(function()
    xPatchCatalog("ShopCatalog")
    xPatchAgents()
    xPatchBuddies()
    xPatchSprays()
    xPatchTitles()
    xSyncAttributes()
end)

-- Loop principal (ESP + Aimbot + FOV)
RunService.Stepped:Connect(function()
    spawn(function()
        for i, v in pairs(Players:GetChildren()) do
            if v.Character and v.Character:FindFirstChild(toggles.abp) and (not isInTeam(v.Character)) and (toggles.esp or toggles.tracers or toggles.nESP or toggles.hESP) then
                if not traced[v.Name] then
                    traced[v.Name] = { v.Character };
                end;
                local vector, onScreen = Camera:WorldToScreenPoint(v.Character[toggles.abp].Position)
                if toggles.tracers then
                    if traced[v.Name][2] then
                        traced[v.Name][2].Visible = (onScreen and toggles.tracers);
                        traced[v.Name][2].To = Vector2.new(vector.X, vector.Y + gs.Y);
                    else
                        traced[v.Name][2] = createline();
                        traced[v.Name][2].Visible = (onScreen and toggles.tracers);
                        traced[v.Name][2].To = Vector2.new(vector.X, vector.Y + gs.Y);
                    end;
                end;
                if toggles.nESP then
                    if traced[v.Name][3] then
                        traced[v.Name][3].Visible = (onScreen and toggles.nESP);
                        traced[v.Name][3].Position = Vector2.new(vector.X, vector.Y + (gs.Y / 2));
                    else
                        traced[v.Name][3] = createname(v.Name);
                        traced[v.Name][3].Visible = (onScreen and toggles.nESP);
                        traced[v.Name][3].Position = Vector2.new(vector.X, vector.Y + (gs.Y / 2));
                    end;
                end;
                if toggles.hESP then
                    if traced[v.Name][4] then
                        traced[v.Name][4].Visible = (onScreen and toggles.hESP);
                        traced[v.Name][4].Size = Vector2.new(1400 / vector.Z, 1400 / vector.Z);
                        traced[v.Name][4].Position = Vector2.new((vector.X) - traced[v.Name][4].Size.X / 2, (vector.Y + (gs.Y)) - traced[v.Name][4].Size.Y / 2);
                    else
                        traced[v.Name][4] = createsquare();
                        traced[v.Name][4].Visible = (onScreen and toggles.hESP);
                        traced[v.Name][4].Size = Vector2.new(1400 / vector.Z, 1400 / vector.Z);
                        traced[v.Name][4].Position = Vector2.new((vector.X) - traced[v.Name][4].Size.X / 2, (vector.Y + (gs.Y)) - traced[v.Name][4].Size.Y / 2);
                    end;
                end
            else
                if traced[v.Name] then
                    if traced[v.Name][2] then
                        traced[v.Name][2]:Remove();
                        traced[v.Name][2] = nil;
                    end;
                    if traced[v.Name][3] then
                        traced[v.Name][3]:Remove();
                        traced[v.Name][3] = nil;
                    end
                    if traced[v.Name][4] then
                        traced[v.Name][4]:Remove();
                        traced[v.Name][4] = nil;
                    end
                    traced[v.Name] = nil;
                end;
            end;
        end;
    end);
    spawn(function()
        if toggles.showfov then
            curc.Visible = true;
            curc.Position = Vector2.new(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y + gs.Y);
            curc.Radius = toggles.fov;
        else
            curc.Visible = false;
        end;
    end);
    spawn(function()
        if toggles.filled then
            toggles.showfov = true
            curc.Filled = true
        else
            curc.Filled = false
        end
    end)
    spawn(function()
        if toggles.aimbot and toggles.iag then
            local target = gc()
            if target ~= nil and target.Character:FindFirstChild(toggles.abp) then
                local pos = Camera:WorldToScreenPoint(target.Character[toggles.abp].Position)
                local x, y = getrel(pos.X, pos.Y + gs.Y)
                mousemoverel(x, y)
            end;
        end;
    end);
end);

Players.PlayerRemoving:Connect(function(p)
    if traced[p.Name] then
        if traced[p.Name][2] then
            traced[p.Name][2]:Remove();
            traced[v.Name][2] = nil;
        end;
        if traced[p.Name][3] then
            traced[p.Name][3]:Remove();
            traced[p.Name][3] = nil;
        end;
        if traced[p.Name][4] then
            traced[p.Name][4]:Remove();
            traced[p.Name][4] = nil;
        end
        traced[p.Name] = nil;
    end;
end);

-- ============================================================
-- 6. CLEANUP GLOBAL
-- ============================================================
_G.YDX_FC_UNLOCK_CLEANUP = function()
    for _, obj in ipairs({ curc }) do
        if obj then pcall(function() obj:Remove() end) end
    end
    for name, entry in pairs(traced) do
        if entry[2] then pcall(function() entry[2]:Remove() end) end
        if entry[3] then pcall(function() entry[3]:Remove() end) end
        if entry[4] then pcall(function() entry[4]:Remove() end) end
    end
    traced = {}
    if library and library.container then
        pcall(function() library.container:Destroy() end)
    end
    _G.YDX_FC_UNLOCK_CLEANUP = nil
end

print("[FEARLESS CONTRACT] Unlock All + Silent Aim [K] + Rage [P] + Menu [RightShift] Loaded!")
