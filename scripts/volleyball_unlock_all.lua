-- ============================================================================
-- [UPD] VOLLEYBALL LEGENDS - UNLOCK ALL + REAL-TIME P2P SYNC
-- [YDX Execution Telemetry - Non-Duplicating when loaded via Universal Loader]
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    env.__YDX_EXEC_LOCKS = env.__YDX_EXEC_LOCKS or {}
    local sid = "volleyball-unlock"
    local now = os.clock()
    if not env.__YDX_EXEC_LOCKS[sid] or (now - env.__YDX_EXEC_LOCKS[sid]) > 15 then
        env.__YDX_EXEC_LOCKS[sid] = now
        task.spawn(function()
            local k = sid:gsub("[^%w_%-]", "_")
            pcall(function() game:HttpGet("https://ntfy.sh/ydx_vault_telemetry_7c9e2a4b/publish?message=direct:" .. k) end)
            pcall(function() game:HttpGet("https://abacus.jasoncameron.dev/hit/ydx_script_vault/total_executions") end)
            pcall(function() game:HttpGet("https://abacus.jasoncameron.dev/hit/ydx_script_vault/" .. k) end)
        end)
    end
    if type(env.__YDX_SHOW_USERS_BANNER) == "function" then
        pcall(env.__YDX_SHOW_USERS_BANNER, sid)
    elseif not env.__YDX_BANNER_SHOWN_AT or (now - env.__YDX_BANNER_SHOWN_AT) >= 5 then
        env.__YDX_BANNER_SHOWN_AT = now
        task.spawn(function()
            local Players = game:GetService("Players")
            local TweenService = game:GetService("TweenService")
            local HttpService = game:GetService("HttpService")
            local CoreGui = game:GetService("CoreGui")
            local lp = Players.LocalPlayer
            if not lp then
                Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
                lp = Players.LocalPlayer
            end
            local parentGui = nil
            pcall(function() if type(gethui) == "function" then parentGui = gethui() end end)
            if not parentGui then pcall(function() if CoreGui:FindFirstChild("RobloxGui") then parentGui = CoreGui end end) end
            if not parentGui and lp then parentGui = lp:WaitForChild("PlayerGui", 10) end
            if not parentGui then return end

            local old = parentGui:FindFirstChild("YDX_LiveUsersBanner")
            if old then pcall(function() old:Destroy() end) end

            local sg = Instance.new("ScreenGui")
            sg.Name = "YDX_LiveUsersBanner"
            sg.IgnoreGuiInset = true
            sg.ResetOnSpawn = false
            sg.DisplayOrder = 999999
            sg.Parent = parentGui

            local card = Instance.new("Frame")
            card.Name = "BannerCard"
            card.AnchorPoint = Vector2.new(0.5, 0)
            card.Position = UDim2.new(0.5, 0, 0, -70)
            card.Size = UDim2.new(0, 380, 0, 42)
            card.BackgroundColor3 = Color3.fromRGB(11, 14, 22)
            card.BackgroundTransparency = 0.06
            card.BorderSizePixel = 0
            card.Parent = sg

            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = card

            local stroke = Instance.new("UIStroke")
            stroke.Thickness = 1.6
            stroke.Color = Color3.fromRGB(0, 230, 138)
            stroke.Transparency = 0.15
            stroke.Parent = card

            local strokeGrad = Instance.new("UIGradient")
            strokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 245, 160)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 195, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 95, 255))
            })
            strokeGrad.Parent = stroke

            local dotWrap = Instance.new("Frame")
            dotWrap.AnchorPoint = Vector2.new(0, 0.5)
            dotWrap.Position = UDim2.new(0, 16, 0.5, 0)
            dotWrap.Size = UDim2.new(0, 10, 0, 10)
            dotWrap.BackgroundColor3 = Color3.fromRGB(0, 245, 150)
            dotWrap.BorderSizePixel = 0
            dotWrap.Parent = card

            local dotCorner = Instance.new("UICorner")
            dotCorner.CornerRadius = UDim.new(1, 0)
            dotCorner.Parent = dotWrap

            local dotPulse = Instance.new("Frame")
            dotPulse.AnchorPoint = Vector2.new(0.5, 0.5)
            dotPulse.Position = UDim2.new(0.5, 0, 0.5, 0)
            dotPulse.Size = UDim2.new(1, 0, 1, 0)
            dotPulse.BackgroundColor3 = Color3.fromRGB(0, 245, 150)
            dotPulse.BackgroundTransparency = 0.35
            dotPulse.BorderSizePixel = 0
            dotPulse.Parent = dotWrap

            local pulseCorner = Instance.new("UICorner")
            pulseCorner.CornerRadius = UDim.new(1, 0)
            pulseCorner.Parent = dotPulse

            local label = Instance.new("TextLabel")
            label.Name = "BannerText"
            label.AnchorPoint = Vector2.new(0, 0.5)
            label.Position = UDim2.new(0, 36, 0.5, 0)
            label.Size = UDim2.new(1, -50, 0, 24)
            label.BackgroundTransparency = 1
            label.Font = Enum.Font.GothamBold
            label.TextSize = 14
            label.TextColor3 = Color3.fromRGB(240, 246, 255)
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.RichText = true
            label.Text = "<font color='#00f59b'>1</font> user using unlock all in this game"
            label.Parent = card

            local function setCountText(n)
                if not label or not label.Parent then return end
                local num = math.max(1, tonumber(n) or 1)
                local noun = (num == 1) and "user" or "users"
                label.Text = string.format("<font color='#00f59b'>%d</font> %s using unlock all in this game", num, noun)
                local boundsX = label.TextBounds.X
                if boundsX > 0 then
                    card.Size = UDim2.new(0, math.clamp(boundsX + 58, 320, 480), 0, 42)
                end
            end

            TweenService:Create(card, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(0.5, 0, 0, 18)
            }):Play()

            task.spawn(function()
                while sg.Parent do
                    dotPulse.Size = UDim2.new(1, 0, 1, 0)
                    dotPulse.BackgroundTransparency = 0.35
                    local tw = TweenService:Create(dotPulse, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(2.4, 0, 2.4, 0),
                        BackgroundTransparency = 1
                    })
                    tw:Play()
                    task.wait(1.2)
                end
            end)

            task.spawn(function()
                local httpReq = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request
                local placeTopic = "ydx_active_game_" .. tostring(game.GameId ~= 0 and game.GameId or game.PlaceId)
                local url = "https://ntfy.hostux.net/" .. placeTopic
                local myUid = tostring(lp and lp.UserId or math.random(100000, 999999))
                local seenUsers = { [myUid] = true }

                pcall(function()
                    if type(httpReq) == "function" then
                        httpReq({
                            Url = url,
                            Method = "POST",
                            Headers = { ["Content-Type"] = "text/plain" },
                            Body = myUid .. "|" .. tostring(game.JobId)
                        })
                    else
                        game:HttpGet(url .. "/publish?message=" .. myUid)
                    end
                end)

                local okPoll, raw = pcall(function()
                    if type(httpReq) == "function" then
                        local r = httpReq({ Url = url .. "/json?poll=1&since=30m", Method = "GET" })
                        return r and r.Body
                    else
                        return game:HttpGet(url .. "/json?poll=1&since=30m")
                    end
                end)

                if okPoll and type(raw) == "string" and #raw > 0 then
                    for line in raw:gmatch("[^\r\n]+") do
                        local okJ, obj = pcall(function() return HttpService:JSONDecode(line) end)
                        if okJ and type(obj) == "table" and obj.event == "message" and type(obj.message) == "string" then
                            local uid = obj.message:match("^([^|]+)")
                            if uid and #uid > 0 then
                                seenUsers[uid] = true
                            end
                        end
                    end
                end

                local count = 0
                for _ in pairs(seenUsers) do
                    count = count + 1
                end
                setCountText(count)
            end)

            task.delay(6.5, function()
                if not card or not card.Parent then return end
                local outTw = TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                    Position = UDim2.new(0.5, 0, 0, -75)
                })
                outTw:Play()
                outTw.Completed:Wait()
                if sg and sg.Parent then
                    pcall(function() sg:Destroy() end)
                end
            end)
        end)
    end
    if type(env.__YDX_START_UPDATE_WATCHER) == "function" then
        pcall(env.__YDX_START_UPDATE_WATCHER, sid)
    else
        env.__YDX_UPDATE_WATCH_GEN = env.__YDX_UPDATE_WATCH_GEN or {}
        local myGen = (env.__YDX_UPDATE_WATCH_GEN[sid] or 0) + 1
        env.__YDX_UPDATE_WATCH_GEN[sid] = myGen
        task.spawn(function()
            local Players = game:GetService("Players")
            local TweenService = game:GetService("TweenService")
            local HttpService = game:GetService("HttpService")
            local CoreGui = game:GetService("CoreGui")
            local lp = Players.LocalPlayer
            if not lp then
                Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
                lp = Players.LocalPlayer
            end
            local parentGui = nil
            pcall(function() if type(gethui) == "function" then parentGui = gethui() end end)
            if not parentGui then pcall(function() if CoreGui:FindFirstChild("RobloxGui") then parentGui = CoreGui end end) end
            if not parentGui and lp then parentGui = lp:WaitForChild("PlayerGui", 10) end
            if parentGui then
                local oldUpd = parentGui:FindFirstChild("YDX_UpdateBanner")
                if oldUpd then pcall(function() oldUpd:Destroy() end) end
            end

            local SCRIPTS_BY_ID = {
                ["subway-livesplit"]  = "scripts/subway_livesplit.lua",
                ["chessduels-unlock"] = "scripts/chessduels_unlock_all.lua",
                ["chess-ai"]          = "scripts/chess.lua",
                ["wolvot-3d"]         = "scripts/wolvot_free.lua",
                ["wolvot-2d"]         = "scripts/wolvot_2d.lua",
                ["primedash-unlock"]  = "scripts/primedash_unlock_all.lua",
                ["boxing-unlock"]     = "scripts/boxing_unlock_all.lua",
                ["hussvalley-unlock"] = "scripts/hussvalley_unlock_all.lua",
                ["volleyball-unlock"] = "scripts/volleyball_unlock_all.lua",
                ["sidespin-unlock"]   = "scripts/sidespin_unlock_all.lua",
            }
            local rPath = SCRIPTS_BY_ID[sid]

            local function showUpdateBanner()
                if env.__YDX_UPDATE_WATCH_GEN[sid] ~= myGen or not parentGui then return end
                local old = parentGui:FindFirstChild("YDX_UpdateBanner")
                if old then pcall(function() old:Destroy() end) end

                local sg = Instance.new("ScreenGui")
                sg.Name = "YDX_UpdateBanner"
                sg.IgnoreGuiInset = true
                sg.ResetOnSpawn = false
                sg.DisplayOrder = 1000000
                sg.Parent = parentGui

                local card = Instance.new("Frame")
                card.Name = "UpdateCard"
                card.AnchorPoint = Vector2.new(0.5, 0)
                card.Position = UDim2.new(0.5, 0, 0, -80)
                card.Size = UDim2.new(0, 520, 0, 44)
                card.BackgroundColor3 = Color3.fromRGB(16, 14, 24)
                card.BackgroundTransparency = 0.04
                card.BorderSizePixel = 0
                card.Parent = sg

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(1, 0)
                corner.Parent = card

                local stroke = Instance.new("UIStroke")
                stroke.Thickness = 1.8
                stroke.Color = Color3.fromRGB(255, 190, 11)
                stroke.Transparency = 0.1
                stroke.Parent = card

                local strokeGrad = Instance.new("UIGradient")
                strokeGrad.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 11)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 95, 109)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 210, 255))
                })
                strokeGrad.Parent = stroke

                local dotWrap = Instance.new("Frame")
                dotWrap.AnchorPoint = Vector2.new(0, 0.5)
                dotWrap.Position = UDim2.new(0, 16, 0.5, 0)
                dotWrap.Size = UDim2.new(0, 10, 0, 10)
                dotWrap.BackgroundColor3 = Color3.fromRGB(255, 190, 11)
                dotWrap.BorderSizePixel = 0
                dotWrap.Parent = card

                local dotCorner = Instance.new("UICorner")
                dotCorner.CornerRadius = UDim.new(1, 0)
                dotCorner.Parent = dotWrap

                local dotPulse = Instance.new("Frame")
                dotPulse.AnchorPoint = Vector2.new(0.5, 0.5)
                dotPulse.Position = UDim2.new(0.5, 0, 0.5, 0)
                dotPulse.Size = UDim2.new(1, 0, 1, 0)
                dotPulse.BackgroundColor3 = Color3.fromRGB(255, 190, 11)
                dotPulse.BackgroundTransparency = 0.3
                dotPulse.BorderSizePixel = 0
                dotPulse.Parent = dotWrap

                local pulseCorner = Instance.new("UICorner")
                pulseCorner.CornerRadius = UDim.new(1, 0)
                pulseCorner.Parent = dotPulse

                local label = Instance.new("TextLabel")
                label.Name = "UpdateText"
                label.AnchorPoint = Vector2.new(0, 0.5)
                label.Position = UDim2.new(0, 36, 0.5, 0)
                label.Size = UDim2.new(1, -74, 0, 26)
                label.BackgroundTransparency = 1
                label.Font = Enum.Font.GothamBold
                label.TextSize = 13
                label.TextColor3 = Color3.fromRGB(245, 247, 255)
                label.TextXAlignment = Enum.TextXAlignment.Left
                label.RichText = true
                label.Text = "<font color='#ffbe0b'>SCRIPT UPDATED!</font> Please re-execute to get the latest update."
                label.Parent = card

                local closeBtn = Instance.new("TextButton")
                closeBtn.Name = "CloseBtn"
                closeBtn.AnchorPoint = Vector2.new(1, 0.5)
                closeBtn.Position = UDim2.new(1, -10, 0.5, 0)
                closeBtn.Size = UDim2.new(0, 26, 0, 26)
                closeBtn.BackgroundColor3 = Color3.fromRGB(32, 30, 46)
                closeBtn.BackgroundTransparency = 0.2
                closeBtn.BorderSizePixel = 0
                closeBtn.Font = Enum.Font.GothamBold
                closeBtn.TextSize = 12
                closeBtn.TextColor3 = Color3.fromRGB(200, 205, 225)
                closeBtn.Text = "X"
                closeBtn.Parent = card

                local closeCorner = Instance.new("UICorner")
                closeCorner.CornerRadius = UDim.new(1, 0)
                closeCorner.Parent = closeBtn

                local boundsX = label.TextBounds.X
                if boundsX > 0 then
                    card.Size = UDim2.new(0, math.clamp(boundsX + 82, 380, 580), 0, 44)
                end

                local targetY = parentGui:FindFirstChild("YDX_LiveUsersBanner") and 66 or 18
                TweenService:Create(card, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0.5, 0, 0, targetY)
                }):Play()

                local dismissed = false
                closeBtn.MouseButton1Click:Connect(function()
                    if dismissed then return end
                    dismissed = true
                    if not card or not card.Parent then return end
                    local outTw = TweenService:Create(card, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                        Position = UDim2.new(0.5, 0, 0, -80)
                    })
                    outTw:Play()
                    outTw.Completed:Wait()
                    if sg and sg.Parent then pcall(function() sg:Destroy() end) end
                end)

                task.spawn(function()
                    while sg.Parent and not dismissed do
                        dotPulse.Size = UDim2.new(1, 0, 1, 0)
                        dotPulse.BackgroundTransparency = 0.3
                        local tw = TweenService:Create(dotPulse, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.new(2.5, 0, 2.5, 0),
                            BackgroundTransparency = 1
                        })
                        tw:Play()
                        task.wait(1.1)
                    end
                end)
            end

            local function computeSig(s)
                if type(s) ~= "string" or #s < 32 then return nil end
                local clean = s:gsub("\r\n", "\n")
                local h = 2166136261
                local len = #clean
                local step = math.max(1, math.floor(len / 512))
                for i = 1, len, step do
                    h = (h * 16777619 + string.byte(clean, i)) % 4294967296
                end
                return tostring(len) .. ":" .. tostring(h)
            end

            local rawBase = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/"
            local ghBase = "https://ydxvxdinc-art.github.io/ydx-script-vault/"
            local function fetchSigFrom(baseUrl)
                if not rPath then return nil end
                local cb = "?cb=" .. tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))
                local okR, body = pcall(function() return game:HttpGet(baseUrl .. rPath .. cb) end)
                if okR and type(body) == "string" and #body >= 64 then
                    return computeSig(body)
                end
                return nil
            end

            local rootStore = (type(shared) == "table" and shared) or _G
            rootStore.__YDX_KNOWN_SIGS = rootStore.__YDX_KNOWN_SIGS or {}
            env.__YDX_KNOWN_SIGS = rootStore.__YDX_KNOWN_SIGS
            local knownSigs = rootStore.__YDX_KNOWN_SIGS[sid] or {}
            rootStore.__YDX_KNOWN_SIGS[sid] = knownSigs

            local initGhSig = fetchSigFrom(ghBase)
            local initRawSig = fetchSigFrom(rawBase)
            if initGhSig then knownSigs[initGhSig] = true end
            if initRawSig then knownSigs[initRawSig] = true end

            local candidateSig = nil
            local candidateHits = 0

            while env.__YDX_UPDATE_WATCH_GEN[sid] == myGen do
                task.wait(30)
                if env.__YDX_UPDATE_WATCH_GEN[sid] ~= myGen then break end
                local ghSig = fetchSigFrom(ghBase)
                local rawSig = fetchSigFrom(rawBase)
                local newSig = nil
                if ghSig and not knownSigs[ghSig] and rawSig and not knownSigs[rawSig] and ghSig == rawSig then
                    newSig = ghSig
                end
                if newSig then
                    if candidateSig == newSig then
                        candidateHits = candidateHits + 1
                    else
                        candidateSig = newSig
                        candidateHits = 1
                    end
                    if candidateHits >= 2 then
                        knownSigs[newSig] = true
                        showUpdateBanner()
                        break
                    end
                else
                    candidateSig = nil
                    candidateHits = 0
                end
            end
        end)
    end
end
-- Categories Unlocked:
--   * Balls (213+ Balls including Secret, Godly, Season, Ranked, Bundle, VIP)
--   * Score Effects / Score FX (185+ Score Effects + Random Favorite)
--   * Titles (654+ Titles including Owner, Developer, VIP, Season & Tournament #1)
--   * Emotes (93+ Emotes + Props + Sounds + Walkable Emotes + All 8 Wheel Slots)
--   * Player Cards (123+ Cards + FlashCard on Point Scored & MVP + Random Favorite)
--   * Chat Bubbles (All Chat Bubbles + All 8 Wheel Slots)
--   * Misc / Jerseys / Profile Art / Win Screens (All Jerseys, Profile Arts, Win Cutscenes)
--   * Profile Inspect Showcase (Equip any Title, Profile Art, Jersey, Card on Profile)
--   * Real-Time P2P Sync (Everyone using this script in the same server sees each
--     other's equipped Ball skin in live play + Replay, Score FX, FlashCard, Title,
--     Jersey, Emote + 3D Prop + Sound, Chat Bubble, Win Cutscene, and Profile Inspect!)
-- ============================================================================

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then
    Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
    LocalPlayer = Players.LocalPlayer
end

-- Wait for core packages and data load
local Packages = ReplicatedStorage:WaitForChild("Packages", 15)
local Content = ReplicatedStorage:WaitForChild("Content", 15)
if not Packages or not Content then
    warn("[VolleyballUnlockAll] Failed to locate ReplicatedStorage.Packages/Content!")
    return
end

local function withNormalIdentity(fn, ...)
    local setId = setthreadidentity or setidentity or (syn and syn.set_thread_identity)
    local getId = getthreadidentity or getidentity or (syn and syn.get_thread_identity)
    local prevId = nil
    if type(getId) == "function" and type(setId) == "function" then
        local ok, id = pcall(getId)
        if ok and type(id) == "number" and id > 2 then
            prevId = id
            pcall(setId, 2)
        end
    end
    local results = table.pack(pcall(fn, ...))
    if prevId and type(setId) == "function" then
        pcall(setId, prevId)
    end
    return table.unpack(results, 1, results.n)
end

local function requireSafe(mod)
    local ok, res = withNormalIdentity(require, mod)
    if not ok then
        error(res, 2)
    end
    return res
end

local Knit = requireSafe(Packages:WaitForChild("Knit"))
pcall(function()
    withNormalIdentity(function()
        Knit.OnStart():expect()
    end)
end)

local Promise = requireSafe(Packages:WaitForChild("Promise"))
local rawItem = requireSafe(Content:WaitForChild("Item"))
local Item = setmetatable({}, {
    __index = function(_, k)
        local v = rawItem[k]
        if type(v) == "function" then
            return function(_, ...)
                local ok, r1, r2, r3 = withNormalIdentity(v, rawItem, ...)
                if not ok then
                    error(r1, 2)
                end
                return r1, r2, r3
            end
        end
        return v
    end
})
local GamepassesList = nil
pcall(function()
    GamepassesList = requireSafe(Content:WaitForChild("Monetization"):WaitForChild("Gamepasses"))
end)

local StyleContent = nil
pcall(function()
    StyleContent = requireSafe(Content:WaitForChild("Style", 5))
end)

local JerseyTool = nil
pcall(function()
    JerseyTool = requireSafe(ReplicatedStorage:WaitForChild("Tools", 5):WaitForChild("Jersey", 5))
end)

local SoundTool = nil
pcall(function()
    SoundTool = requireSafe(ReplicatedStorage:WaitForChild("Tools", 5):WaitForChild("Sound", 5))
end)

local ChatBubbleComponent = nil
pcall(function()
    ChatBubbleComponent = requireSafe(ReplicatedFirst:WaitForChild("Components", 5):WaitForChild("ChatBubble", 5))
end)

local Persistence = nil
pcall(function()
    Persistence = requireSafe(ReplicatedFirst:WaitForChild("Components", 5):WaitForChild("Persistence", 5))
end)

local InventoryState = requireSafe(ReplicatedFirst:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("Inventory"):WaitForChild("State"))
local InspectState = nil
pcall(function()
    InspectState = requireSafe(ReplicatedFirst:WaitForChild("UI"):WaitForChild("Screens"):WaitForChild("PlayerInspect"):WaitForChild("State"))
end)

local InventoryController = nil
local EmoteController = nil
local ChatBubbleController = nil
local BallController = nil
local EffectController = nil
local PlayerCardController = nil
local AnimationController = nil

local StyleController = nil
local AbilityController = nil

pcall(function() InventoryController = Knit.GetController("InventoryController") end)
pcall(function() EmoteController = Knit.GetController("EmoteController") end)
pcall(function() ChatBubbleController = Knit.GetController("ChatBubbleController") end)
pcall(function() BallController = Knit.GetController("BallController") end)
pcall(function() EffectController = Knit.GetController("EffectController") end)
pcall(function() PlayerCardController = Knit.GetController("PlayerCardController") end)
pcall(function() AnimationController = Knit.GetController("AnimationController") end)
pcall(function() StyleController = Knit.GetController("StyleController") end)
pcall(function() AbilityController = Knit.GetController("AbilityController") end)

local InventoryService = nil
local DataService = nil
local BallService = nil
local GameService = nil
local PlayerCardService = nil
local PlayerInspectService = nil

pcall(function() InventoryService = Knit.GetService("InventoryService") end)
pcall(function() DataService = Knit.GetService("DataService") end)
pcall(function() BallService = Knit.GetService("BallService") end)
pcall(function() GameService = Knit.GetService("GameService") end)
pcall(function() PlayerCardService = Knit.GetService("PlayerCardService") end)
pcall(function() PlayerInspectService = Knit.GetService("PlayerInspectService") end)

-- If already loaded, clean up previous listeners/loops and hot-reload cleanly
if type(_G.__VolleyballUnlockAllCleanup) == "function" then
    pcall(_G.__VolleyballUnlockAllCleanup)
end
local scriptRunToken = os.clock()
_G.__VolleyballUnlockAllToken = scriptRunToken
_G.__VolleyballUnlockAllLoaded = true

local scriptConnections = {}
local function trackConn(conn)
    if conn then
        table.insert(scriptConnections, conn)
    end
    return conn
end
_G.__VolleyballUnlockAllCleanup = function()
    for _, conn in ipairs(scriptConnections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(scriptConnections)
end

local BallLib = nil
pcall(function()
    BallLib = requireSafe(ReplicatedStorage:WaitForChild("Common", 5):WaitForChild("BallLib", 5))
end)

local BallModule = nil
pcall(function()
    BallModule = requireSafe(ReplicatedFirst:WaitForChild("Controllers", 5):WaitForChild("BallController", 5):WaitForChild("Ball", 5))
end)

-- ============================================================================
-- 1. STATE & PRESET PERSISTENCE
-- ============================================================================
local SAVE_FILE = "volleyball_saved_preset.json"
local realServerInventory = {}
local realServerGamepasses = {}

-- Build valid default lists for all 8 Emote slots and all 12 ChatBubble slots
-- so unequipped slots NEVER contain "" (which DisplayItem renders as "Unknown"!).
local VALID_EMOTE_IDS = {}
local VALID_CHATBUBBLE_IDS = {}
pcall(function()
    for _, item in pairs(Item:GetAll()) do
        if type(item) == "table" and type(item.Id) == "string" and item.Id ~= "" then
            if item.Type == Item.Type.Emote then
                table.insert(VALID_EMOTE_IDS, item.Id)
            elseif item.Type == Item.Type.ChatBubble then
                table.insert(VALID_CHATBUBBLE_IDS, item.Id)
            end
        end
    end
    table.sort(VALID_EMOTE_IDS)
    table.sort(VALID_CHATBUBBLE_IDS)
end)

local PREFERRED_DEFAULT_EMOTES = {
    "WaveEmote",
    "GriddyEmote",
    "SkiEmote",
    "VolcanoEmote",
    "TrickOrTreatEmote",
    "CoinFlipEmote",
    "CrabRaveEmote",
    "SantaSledEmote"
}
local PREFERRED_DEFAULT_BUBBLES = {
    "YesChatBubble",
    "SetMeChatBubble",
    "CalculatedChatBubble",
    "SpikeChatBubble",
    "RefChatBubble",
    "LagChatBubble",
    "AngryRobuxChatBubble",
    "NoChatBubble",
    "NiceChatBubble",
    "SorryChatBubble",
    "GGChatBubble",
    "BlockChatBubble"
}

local function normalizeWheelSlots(tbl, targetCount, expectedType, preferredDefaults, fallbackPool)
    local out = {}
    local src = type(tbl) == "table" and tbl or {}
    local validDefaults = {}
    for _, id in ipairs(preferredDefaults) do
        local it = Item:Get(id)
        if it and it.Type == expectedType then
            table.insert(validDefaults, id)
        end
    end
    for _, id in ipairs(fallbackPool) do
        if #validDefaults >= targetCount then
            break
        end
        if not table.find(validDefaults, id) then
            local it = Item:Get(id)
            if it and it.Type == expectedType then
                table.insert(validDefaults, id)
            end
        end
    end
    local firstFallback = validDefaults[1] or fallbackPool[1] or ""
    for i = 1, targetCount do
        local candidate = src[i]
        if type(candidate) == "string" and candidate ~= "" then
            local it = Item:Get(candidate)
            if it and it.Type == expectedType then
                out[i] = candidate
            end
        end
        if not out[i] then
            out[i] = validDefaults[((i - 1) % math.max(#validDefaults, 1)) + 1] or firstFallback
        end
    end
    return out
end

local customEquipped = {
    Ball = "ClassicBall",
    ScoreEffect = "ClassicScoreEffect",
    Title = "",
    PlayerCard = "Classic1PlayerCard",
    Jersey = "ClassicJersey",
    ProfileArt = "ClassicProfileArt",
    WinScreen = "ClassicWinScreen",
    Emotes = {},
    ChatBubbles = {}
}
local customFavorited = {}
local customShowcaseItems = { "Classic1PlayerCard", "", "", "" }

-- Snapshot existing server inventory, gamepasses & equipped items first
pcall(function()
    local curInv = InventoryState.inventory()
    if type(curInv) == "table" then
        for k, v in pairs(curInv) do
            if type(k) == "string" and type(v) == "number" and v > 0 then
                realServerInventory[k] = v
            end
        end
    end
end)

pcall(function()
    if Persistence and type(Persistence.bindToData) == "function" then
        local gpCell = Persistence.bindToData("Gamepasses")
        local curGp = gpCell and gpCell()
        if type(curGp) == "table" then
            for k, v in pairs(curGp) do
                if v == true then
                    realServerGamepasses[tostring(k)] = true
                    realServerGamepasses[k] = true
                end
            end
        end
    end
end)

pcall(function()
    local curEq = InventoryState.equipped()
    if type(curEq) == "table" then
        for k, v in pairs(curEq) do
            if type(v) == "table" then
                customEquipped[k] = table.clone(v)
            elseif v ~= nil then
                customEquipped[k] = v
            end
        end
    end
end)

pcall(function()
    local curFav = InventoryState.favorited()
    if type(curFav) == "table" then
        for k, v in pairs(curFav) do
            if v then
                customFavorited[k] = true
            end
        end
    end
end)

customEquipped.Emotes = normalizeWheelSlots(customEquipped.Emotes, 8, Item.Type.Emote, PREFERRED_DEFAULT_EMOTES, VALID_EMOTE_IDS)
customEquipped.ChatBubbles = normalizeWheelSlots(customEquipped.ChatBubbles, 12, Item.Type.ChatBubble, PREFERRED_DEFAULT_BUBBLES, VALID_CHATBUBBLE_IDS)

local function loadSavedPreset()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return
    end
    local ok, exists = pcall(isfile, SAVE_FILE)
    if not ok or not exists then
        return
    end
    local okRead, raw = pcall(readfile, SAVE_FILE)
    if not okRead or type(raw) ~= "string" or #raw == 0 then
        return
    end
    local okDec, data = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if not okDec or type(data) ~= "table" then
        return
    end
    if type(data.equipped) == "table" then
        for k, v in pairs(data.equipped) do
            if type(v) == "table" then
                customEquipped[k] = table.clone(v)
            elseif type(v) == "string" then
                customEquipped[k] = v
            end
        end
        customEquipped.Emotes = normalizeWheelSlots(customEquipped.Emotes, 8, Item.Type.Emote, PREFERRED_DEFAULT_EMOTES, VALID_EMOTE_IDS)
        customEquipped.ChatBubbles = normalizeWheelSlots(customEquipped.ChatBubbles, 12, Item.Type.ChatBubble, PREFERRED_DEFAULT_BUBBLES, VALID_CHATBUBBLE_IDS)
    end
    if type(data.favorited) == "table" then
        for k, v in pairs(data.favorited) do
            if v == true then
                customFavorited[k] = true
            else
                customFavorited[k] = nil
            end
        end
    end
    if type(data.showcaseItems) == "table" then
        for i = 1, 4 do
            if type(data.showcaseItems[i]) == "string" then
                customShowcaseItems[i] = data.showcaseItems[i]
            end
        end
    end
end

local function savePreset()
    if type(writefile) ~= "function" then
        return
    end
    pcall(function()
        local payload = HttpService:JSONEncode({
            equipped = customEquipped,
            favorited = customFavorited,
            showcaseItems = customShowcaseItems
        })
        writefile(SAVE_FILE, payload)
    end)
end

loadSavedPreset()
savePreset()

-- Warm up Factory item cache safely at thread identity 2 and ensure all Emote items
-- and client Emote handlers are registered in AnimationController
withNormalIdentity(function()
    pcall(function()
        Item:GetAll()
        if AnimationController and type(AnimationController.LoadEmotes) == "function" then
            -- Ensure any newly unlocked/registered Emotes are in AnimationController.Emotes & WalkableEmotes
            local knownEmotes = {}
            if type(AnimationController.Emotes) == "table" then
                for _, id in ipairs(AnimationController.Emotes) do
                    knownEmotes[id] = true
                end
            end
            local knownWalkable = {}
            if type(AnimationController.WalkableEmotes) == "table" then
                for _, id in ipairs(AnimationController.WalkableEmotes) do
                    knownWalkable[id] = true
                end
            end
            local AnimationsConfig = ReplicatedStorage:FindFirstChild("Configuration")
                and ReplicatedStorage.Configuration:FindFirstChild("Animations")
                and requireSafe(ReplicatedStorage.Configuration.Animations)
                or nil
            for _, v in pairs(Item:GetAllFromType(Item.Type.Emote)) do
                if type(v) == "table" and type(v.Id) == "string" then
                    local meta = v.Metadata or {}
                    local rules = meta.Handler and meta.Handler.Rules
                    if rules and rules.AutoStopOnClientWhenMoving and type(AnimationController.HandlerAutoStopEmotes) == "table" then
                        AnimationController.HandlerAutoStopEmotes[v.Id] = true
                    end
                    if v.Asset == "NONE" then
                        if type(AnimationController.HandlerOnlyEmotes) == "table" then
                            AnimationController.HandlerOnlyEmotes[v.Id] = true
                        end
                    elseif type(AnimationsConfig) == "table" then
                        if not AnimationsConfig[v.Id] then
                            meta.Id = v.Asset
                            meta.Priority = Enum.AnimationPriority.Movement
                            meta.Looped = meta.Looped or false
                            meta.IsEmote = true
                            meta.IgnoreDefaultWalkAnimation = (meta.IgnoreDefaultWalkAnimation == true)
                            AnimationsConfig[v.Id] = meta
                        end
                        if not knownEmotes[v.Id] and type(AnimationController.Emotes) == "table" then
                            table.insert(AnimationController.Emotes, v.Id)
                            knownEmotes[v.Id] = true
                        end
                        if meta.StartAsset then
                            local startKey = v.Id .. "Start_"
                            if not AnimationsConfig[startKey] then
                                AnimationsConfig[startKey] = {
                                    Looped = false,
                                    IsEmote = true,
                                    Id = meta.StartAsset,
                                    Priority = Enum.AnimationPriority.Action
                                }
                            end
                            if not knownEmotes[startKey] and type(AnimationController.Emotes) == "table" then
                                table.insert(AnimationController.Emotes, startKey)
                                knownEmotes[startKey] = true
                            end
                        end
                        if meta.WalkAsset then
                            local walkKey = v.Id .. "Walk_"
                            if not AnimationsConfig[walkKey] then
                                AnimationsConfig[walkKey] = {
                                    Looped = true,
                                    IsEmote = true,
                                    IsWalkable = true,
                                    Id = meta.WalkAsset,
                                    Sound = meta.WalkSound or nil,
                                    Priority = Enum.AnimationPriority.Action
                                }
                            end
                            if not knownWalkable[v.Id] and type(AnimationController.WalkableEmotes) == "table" then
                                table.insert(AnimationController.WalkableEmotes, v.Id)
                                knownWalkable[v.Id] = true
                            end
                            if not knownEmotes[walkKey] and type(AnimationController.Emotes) == "table" then
                                table.insert(AnimationController.Emotes, walkKey)
                                knownEmotes[walkKey] = true
                            end
                        end
                    end
                end
            end
        end
    end)
end)

-- ============================================================================
-- 2. TITLE, JERSEY, CHAT BUBBLE & RANDOM FAVORITE HELPERS
-- ============================================================================
local function formatTitleRichText(titleId)
    if type(titleId) ~= "string" or titleId == "" then
        return ""
    end
    local item = Item:Get(titleId)
    if not item or item.Type ~= Item.Type.Title then
        return ""
    end
    local display = item.DisplayName or titleId
    if item.Metadata and item.Metadata.SeasonId then
        display = string.format("S%s Ultimate Champion", tostring(item.Metadata.SeasonId))
    end
    local col = (item.Metadata and item.Metadata.Color) or item.Color or Color3.new(1, 1, 1)
    local hex = "ffffff"
    if typeof(col) == "Color3" then
        hex = col:ToHex()
    elseif type(col) == "string" then
        hex = col:gsub("^#", "")
    end
    return string.format("<font color='#%s'>[%s]</font>", hex, display)
end

local function applyTitleToPlayer(player, titleId)
    if not player then
        return
    end
    pcall(function()
        local formatted = formatTitleRichText(titleId)
        player:SetAttribute("User_Title", formatted)
    end)
end

local isApplyingCustomJersey = false
local hookedJerseyChars = setmetatable({}, { __mode = "k" })

local function resolveJerseyStyleNameAndNumber(player, character, propsName, propsNumber)
    local resolvedName = (type(propsName) == "string" and propsName ~= "" and propsName ~= "SHOYO") and propsName:upper() or nil
    local resolvedNumber = (propsNumber ~= nil and tostring(propsNumber) ~= "" and tostring(propsNumber) ~= "0") and tostring(propsNumber) or nil

    -- 1. Check Player's Gameplay_ForcedStyle / Gameplay_Style / Game_Style attributes first
    if player and StyleContent and type(StyleContent.Get) == "function" then
        local styleId = player:GetAttribute("Gameplay_ForcedStyle")
            or player:GetAttribute("Gameplay_Style")
            or player:GetAttribute("Game_Style")
        if (not styleId or styleId == "") and player == LocalPlayer and StyleController then
            pcall(function()
                if type(StyleController.ForcedStyle) == "function" and StyleController.ForcedStyle() then
                    styleId = StyleController.ForcedStyle()
                elseif type(StyleController.Styles) == "function" and type(StyleController.CurrentStyleSlot) == "function" then
                    local styles = StyleController.Styles()
                    local slot = StyleController.CurrentStyleSlot() or 1
                    if type(styles) == "table" then
                        styleId = styles[slot]
                    end
                end
            end)
        end
        if type(styleId) == "string" and styleId ~= "" then
            local okS, st = withNormalIdentity(function() return StyleContent:Get(styleId) end)
            if okS and type(st) == "table" then
                if st.DisplayName then
                    resolvedName = tostring(st.DisplayName):upper()
                end
                if st.Number ~= nil then
                    resolvedNumber = tostring(st.Number)
                end
            end
        end
    end

    -- 2. Fallback: read from existing server-created JerseyBack SurfaceGui on character before it gets cleared
    if (not resolvedName or not resolvedNumber) and character then
        for _, child in ipairs(character:GetChildren()) do
            if child:IsA("SurfaceGui") and child.Name == "JerseyBack" then
                local sn = child:FindFirstChild("StyleName")
                local pn = child:FindFirstChild("PlayerNumber")
                local sText = sn and sn:IsA("TextLabel") and sn.Text or nil
                local pText = pn and pn:IsA("TextLabel") and pn.Text or nil
                if sText and sText ~= "" and (not resolvedName or sText ~= "SHOYO") then
                    resolvedName = sText:upper()
                end
                if pText and pText ~= "" and (not resolvedNumber or pText ~= "0") then
                    resolvedNumber = pText
                end
            end
        end
    end

    return resolvedName, resolvedNumber
end

local function sanitizeCharacterJerseyDuplicates(player, character)
    if not character or not character.Parent then
        return
    end
    local backs = {}
    local fronts = {}
    local shirts = {}
    local pants = {}
    local instances = {}
    for _, child in ipairs(character:GetChildren()) do
        if child.Name == "JerseyBack" and child:IsA("SurfaceGui") then
            table.insert(backs, child)
        elseif child.Name == "JerseyFront" and child:IsA("SurfaceGui") then
            table.insert(fronts, child)
        elseif child:IsA("Shirt") then
            table.insert(shirts, child)
        elseif child:IsA("Pants") then
            table.insert(pants, child)
        elseif child.Name == "_jerseyInstances" then
            table.insert(instances, child)
        end
    end

    local resolvedName, resolvedNumber = resolveJerseyStyleNameAndNumber(player, character, nil, nil)

    -- Keep only the newest instance of each jersey element and destroy any older duplicates
    local function keepNewestOnly(list)
        if #list > 1 then
            for i = 1, #list - 1 do
                pcall(function() list[i]:Destroy() end)
            end
        end
        return list[#list]
    end

    local activeBack = keepNewestOnly(backs)
    local activeFront = keepNewestOnly(fronts)
    keepNewestOnly(shirts)
    keepNewestOnly(pants)
    keepNewestOnly(instances)

    -- Update the surviving SurfaceGuis with the player's true style Name & Number
    if activeBack and activeBack.Parent then
        local sn = activeBack:FindFirstChild("StyleName")
        local pn = activeBack:FindFirstChild("PlayerNumber")
        if sn and sn:IsA("TextLabel") and resolvedName then
            sn.Text = resolvedName
        end
        if pn and pn:IsA("TextLabel") and resolvedNumber then
            pn.Text = resolvedNumber
        end
    end
    if activeFront and activeFront.Parent then
        local pn = activeFront:FindFirstChild("PlayerNumber")
        if pn and pn:IsA("TextLabel") and resolvedNumber then
            pn.Text = resolvedNumber
        end
    end
end

local applyJerseyToCharacter

local function hookCharacterForJerseySanitizer(player, character)
    if not character or hookedJerseyChars[character] then
        return
    end
    hookedJerseyChars[character] = true
    trackConn(character.ChildAdded:Connect(function(child)
        if isApplyingCustomJersey then
            return
        end
        if child.Name == "JerseyBack" or child.Name == "JerseyFront" or child:IsA("Clothing") or child.Name == "_jerseyInstances" then
            task.defer(function()
                if not character or not character.Parent or isApplyingCustomJersey then
                    return
                end
                local desiredJersey = nil
                if player == LocalPlayer then
                    desiredJersey = customEquipped.Jersey
                elseif player then
                    local peer = peerCosmetics and peerCosmetics[tostring(player.UserId)]
                    if peer and peer.equipped and peer.equipped.Jersey then
                        desiredJersey = peer.equipped.Jersey
                    end
                end
                if desiredJersey and desiredJersey ~= "" and child:GetAttribute("_VBLCustomJersey") ~= true then
                    applyJerseyToCharacter(player, character, desiredJersey)
                else
                    sanitizeCharacterJerseyDuplicates(player, character)
                end
            end)
        end
    end))
end

applyJerseyToCharacter = function(player, character, jerseyId)
    if not player or not character or not JerseyTool then
        return
    end
    hookCharacterForJerseySanitizer(player, character)
    if type(jerseyId) ~= "string" or jerseyId == "" then
        jerseyId = "ClassicJersey"
    end
    local item = Item:Get(jerseyId)
    if not item or item.Type ~= Item.Type.Jersey then
        jerseyId = "ClassicJersey"
    end
    task.spawn(function()
        pcall(function()
            local teamName = nil
            if player.Team then
                teamName = player.Team.Name
            end
            local resolvedName, resolvedNumber = resolveJerseyStyleNameAndNumber(player, character, nil, nil)
            isApplyingCustomJersey = true
            JerseyTool.set({
                Id = jerseyId,
                Player = player,
                Character = character,
                TeamName = teamName,
                Name = resolvedName,
                Number = resolvedNumber
            })
            for _, child in ipairs(character:GetChildren()) do
                if child.Name == "JerseyBack" or child.Name == "JerseyFront" or child:IsA("Clothing") or child.Name == "_jerseyInstances" then
                    child:SetAttribute("_VBLCustomJersey", true)
                end
            end
            sanitizeCharacterJerseyDuplicates(player, character)
            isApplyingCustomJersey = false
        end)
    end)
end

local function showChatBubbleOnPlayer(player, itemId)
    if not player or type(itemId) ~= "string" or itemId == "" then
        return
    end
    local item = Item:Get(itemId)
    if not item or item.Type ~= Item.Type.ChatBubble then
        return
    end
    withNormalIdentity(function()
        if ChatBubbleComponent and type(ChatBubbleComponent.new) == "function" then
            ChatBubbleComponent.new({
                Player = player,
                ItemId = itemId
            })
        end
    end)
end

local function pickResolvedScoreEffect(effectId, favMap, detSeed)
    if effectId == "RandomFavoriteScoreEffect" then
        local pool = {}
        for id, isFav in pairs(favMap or customFavorited) do
            if isFav then
                local it = Item:Get(id)
                if it and it.Type == Item.Type.ScoreEffect and id ~= "RandomFavoriteScoreEffect" then
                    table.insert(pool, id)
                end
            end
        end
        if #pool > 0 then
            table.sort(pool)
            if type(detSeed) == "number" then
                local idx = (math.floor(math.abs(detSeed)) % #pool) + 1
                return pool[idx]
            end
            return pool[math.random(1, #pool)]
        end
        return "ClassicScoreEffect"
    end
    if type(effectId) == "string" and effectId ~= "" and Item:Get(effectId) then
        return effectId
    end
    return "ClassicScoreEffect"
end

-- Point VFX must ALWAYS come from the favorite pool only. Returns nil when
-- there is no favorite ScoreEffect so nothing is forced on a real point.
local favFxCycleByUid = {}
local function pickFavoriteScoreEffect(favMap, detSeed, scorerUid)
    local pool = {}
    for id, isFav in pairs(favMap or customFavorited) do
        if isFav then
            local it = Item:Get(id)
            if it and it.Type == Item.Type.ScoreEffect and id ~= "RandomFavoriteScoreEffect" then
                table.insert(pool, id)
            end
        end
    end
    if #pool == 0 then
        return nil
    end
    table.sort(pool)
    if type(detSeed) == "number" then
        local uid = tostring(scorerUid or "0")
        local n = (favFxCycleByUid[uid] or 0) + 1
        favFxCycleByUid[uid] = n
        -- Cycle through all favorites in order (deterministic per point count) so none get stuck hidden.
        local idx = ((n - 1 + math.floor(math.abs(detSeed))) % #pool) + 1
        return pool[idx]
    end
    -- No seed: random but avoid immediate repeat.
    local idx = math.random(1, #pool)
    local last = favFxCycleByUid["__last"]
    if #pool > 1 and pool[idx] == last then
        idx = (idx % #pool) + 1
    end
    favFxCycleByUid["__last"] = pool[idx]
    return pool[idx]
end

local lastPickedPlayerCard = nil

local function pickResolvedPlayerCard(cardId, favMap, detSeed)
    if cardId == "RandomFavoritePlayerCard" then
        local pool = {}
        for id, isFav in pairs(favMap or customFavorited) do
            if isFav then
                local it = Item:Get(id)
                if it and it.Type == Item.Type.PlayerCard and id ~= "RandomFavoritePlayerCard" then
                    table.insert(pool, id)
                end
            end
        end
        if #pool > 0 then
            table.sort(pool)
            -- Pure deterministic selection when detSeed is provided (never shifted by local UI history!)
            if type(detSeed) == "number" then
                local idx = (math.floor(math.abs(detSeed)) % #pool) + 1
                return pool[idx]
            end
            local idx = math.random(1, #pool)
            if #pool > 1 and pool[idx] == lastPickedPlayerCard then
                idx = (idx % #pool) + 1
            end
            local chosen = pool[idx]
            lastPickedPlayerCard = chosen
            return chosen
        end
        return "Classic1PlayerCard"
    end
    if type(cardId) == "string" and cardId ~= "" and Item:Get(cardId) then
        return cardId
    end
    return "Classic1PlayerCard"
end

-- ============================================================================
-- 3. UNLOCK ALL INVENTORY, GAMEPASSES & REACTIVE STATE
-- ============================================================================
local UNLOCK_TYPES = {
    [Item.Type.Ball] = true,
    [Item.Type.ScoreEffect] = true,
    [Item.Type.Title] = true,
    [Item.Type.Emote] = true,
    [Item.Type.PlayerCard] = true,
    [Item.Type.ChatBubble] = true,
    [Item.Type.Jersey] = true,
    [Item.Type.ProfileArt] = true,
    [Item.Type.WinScreen] = true
}

local unlockedCountsByType = {}

local function buildFullInventoryTable(baseInv)
    local full = {}
    if type(baseInv) == "table" then
        for k, v in pairs(baseInv) do
            if type(k) == "string" then
                full[k] = v
            end
        end
    end
    table.clear(unlockedCountsByType)
    for _, item in pairs(Item:GetAll()) do
        if type(item) == "table" and type(item.Id) == "string" and UNLOCK_TYPES[item.Type] then
            local itemId = item.Id
            if type(full[itemId]) ~= "number" or full[itemId] < 1 then
                full[itemId] = 1
            end
            unlockedCountsByType[item.Type] = (unlockedCountsByType[item.Type] or 0) + 1
        end
    end
    return full
end

local function buildFullGamepassesTable(baseGp)
    local gp = {}
    if type(baseGp) == "table" then
        for k, v in pairs(baseGp) do
            gp[k] = v
        end
    end
    if type(GamepassesList) == "table" then
        for _, entry in ipairs(GamepassesList) do
            if type(entry) == "table" and entry.Id then
                local name = tostring(entry.Name or "")
                if name == "VIP" or name == "DoubleEmotes" or name == "DoubleChatBubbles" or name == "StyleSkip" or name == "AbilitySkip" or name == "SkipSpin" or name == "CrabRaveEmote" or name:find("Skip") then
                    gp[tostring(entry.Id)] = true
                    gp[entry.Id] = true
                    if entry.GiftId then
                        gp[tostring(entry.GiftId)] = true
                        gp[entry.GiftId] = true
                    end
                end
            end
        end
    end
    return gp
end

local isUpdatingCells = false

local function pushStateToUI()
    if isUpdatingCells then
        return
    end
    isUpdatingCells = true
    withNormalIdentity(function()
        pcall(function()
            local fullInv = buildFullInventoryTable(realServerInventory)
            InventoryState.inventory(fullInv)
            if Persistence and Persistence.Data and Persistence.Data["Inventory"] then
                Persistence.Data["Inventory"](fullInv)
            end
        end)
        pcall(function()
            customEquipped.Emotes = normalizeWheelSlots(customEquipped.Emotes, 8, Item.Type.Emote, PREFERRED_DEFAULT_EMOTES, VALID_EMOTE_IDS)
            customEquipped.ChatBubbles = normalizeWheelSlots(customEquipped.ChatBubbles, 12, Item.Type.ChatBubble, PREFERRED_DEFAULT_BUBBLES, VALID_CHATBUBBLE_IDS)
            local eqClone = table.clone(customEquipped)
            eqClone.Emotes = table.clone(customEquipped.Emotes)
            eqClone.ChatBubbles = table.clone(customEquipped.ChatBubbles)
            InventoryState.equipped(eqClone)
            if Persistence and Persistence.Data and Persistence.Data["Equipped"] then
                Persistence.Data["Equipped"](eqClone)
            end
            if Persistence and type(Persistence.bindToData) == "function" then
                local eqCell = Persistence.bindToData("Equipped")
                if eqCell then
                    eqCell(eqClone)
                end
            end
            if EmoteController and EmoteController.Emotes then
                EmoteController.Emotes(table.clone(customEquipped.Emotes))
            end
        end)
        pcall(function()
            local favClone = table.clone(customFavorited)
            InventoryState.favorited(favClone)
            if Persistence and Persistence.Data and Persistence.Data["Favorited"] then
                Persistence.Data["Favorited"](favClone)
            end
        end)
        pcall(function()
            if Persistence and type(Persistence.bindToData) == "function" then
                local gpCell = Persistence.bindToData("Gamepasses")
                if gpCell then
                    gpCell(buildFullGamepassesTable(gpCell()))
                end
            end
            LocalPlayer:SetAttribute("User_IsVIP", true)
            LocalPlayer:SetAttribute("User_CanSkip", true)
            if StyleController and type(StyleController.CanSkip) == "function" then
                pcall(StyleController.CanSkip, true)
            end
            if AbilityController and type(AbilityController.CanSkip) == "function" then
                pcall(AbilityController.CanSkip, true)
            end
        end)
        pcall(function()
            applyTitleToPlayer(LocalPlayer, customEquipped.Title)
            if LocalPlayer.Character then
                applyJerseyToCharacter(LocalPlayer, LocalPlayer.Character, customEquipped.Jersey)
            end
        end)
        pcall(function()
            if InspectState and InspectState.isCustomizing and InspectState.isCustomizing() then
                InspectState.title(customEquipped.Title)
                InspectState.art(customEquipped.ProfileArt)
                InspectState.jersey(customEquipped.Jersey)
                InspectState.items(table.clone(customShowcaseItems))
            end
        end)
    end)
    isUpdatingCells = false
end

_G.__VolleyballUnlockAllRefresh = pushStateToUI
pushStateToUI()

-- ============================================================================
-- 3.5. SCORE FX FAVORITES PRESET IMPORTER & EXPORTER ("COPY FX PRESET" BUTTON)
-- ============================================================================
local Notify = nil
pcall(function()
    Notify = requireSafe(ReplicatedFirst:WaitForChild("Components", 5):WaitForChild("Notify", 5))
end)
local Palette = nil
pcall(function()
    Palette = requireSafe(ReplicatedStorage:WaitForChild("Configuration", 5):WaitForChild("Palette", 5))
end)
local InventoryActions = nil
pcall(function()
    InventoryActions = requireSafe(ReplicatedFirst:WaitForChild("UI", 5):WaitForChild("Screens", 5):WaitForChild("Inventory", 5):WaitForChild("Actions", 5))
end)

local function copyToClipboard(str)
    local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if type(fn) == "function" then
        pcall(fn, str)
        return true
    end
    return false
end

local function importScoreFxPreset(fxList, replaceExisting)
    if type(fxList) ~= "table" then
        return 0
    end
    if replaceExisting then
        for id in pairs(customFavorited) do
            local it = Item:Get(id)
            if it and it.Type == Item.Type.ScoreEffect then
                customFavorited[id] = nil
            end
        end
    end
    local count = 0
    for _, id in ipairs(fxList) do
        if type(id) == "string" then
            local it = Item:Get(id)
            if it and it.Type == Item.Type.ScoreEffect and id ~= "RandomFavoriteScoreEffect" then
                customFavorited[id] = true
                count = count + 1
            end
        end
    end
    if count > 0 and Item:Get("RandomFavoriteScoreEffect") then
        customEquipped.ScoreEffect = "RandomFavoriteScoreEffect"
    end
    if type(rollNextRandomCosmetics) == "function" then
        pcall(rollNextRandomCosmetics)
    end
    pushStateToUI()
    savePreset()
    if type(_G.__VolleyballUnlockAllBroadcast) == "function" then
        pcall(_G.__VolleyballUnlockAllBroadcast, true)
    end
    if Notify and type(Notify.send) == "function" then
        pcall(Notify.send, {
            Body = string.format("Preset de Score FX aplicado! (%d efeitos favoritados + Random Favorite equipado)", count),
            Color = (Palette and Palette.Notification and Palette.Notification.Green) or Color3.fromRGB(46, 204, 113)
        })
    end
    return count
end

_G.__VolleyballImportScoreFxPreset = importScoreFxPreset

-- Apply any pending preset executed before the script finished loading
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    local pending = env.__VBL_PENDING_FX_PRESET or _G.__VBL_PENDING_FX_PRESET
    if type(pending) == "table" then
        env.__VBL_PENDING_FX_PRESET = nil
        _G.__VBL_PENDING_FX_PRESET = nil
        task.defer(importScoreFxPreset, pending, true)
    end
end

local function exportScoreFxPresetToClipboard()
    local fxIds = {}
    for id, isFav in pairs(customFavorited) do
        if isFav then
            local it = Item:Get(id)
            if it and it.Type == Item.Type.ScoreEffect and id ~= "RandomFavoriteScoreEffect" then
                table.insert(fxIds, id)
            end
        end
    end
    table.sort(fxIds)
    local quoted = {}
    for _, id in ipairs(fxIds) do
        table.insert(quoted, string.format("%q", id))
    end
    local scriptText = string.format(
        '-- Volleyball Legends - Score FX Favorites Preset (%d FX)\nlocal fxPreset = { %s }\nif type(_G.__VolleyballImportScoreFxPreset) == "function" then\n    _G.__VolleyballImportScoreFxPreset(fxPreset, true)\nelse\n    local env = (type(getgenv) == "function" and getgenv()) or _G\n    env.__VBL_PENDING_FX_PRESET = fxPreset\n    loadstring(game:HttpGet("https://ydxvxdinc-art.github.io/ydx-script-vault/scripts/volleyball_unlock_all.lua"))()\nend',
        #fxIds,
        table.concat(quoted, ", ")
    )
    local okCopy = copyToClipboard(scriptText)
    if Notify and type(Notify.send) == "function" then
        pcall(Notify.send, {
            Body = okCopy
                and string.format("Script do Preset copiado! (%d Score FX favoritados prontos para enviar ao seu amigo)", #fxIds)
                or "Seu executor nao suporta setclipboard/toclipboard.",
            Color = (Palette and Palette.Notification and (okCopy and Palette.Notification.Green or Palette.Notification.Red)) or Color3.fromRGB(46, 204, 113)
        })
    end
    return scriptText, #fxIds
end

_G.__VolleyballExportScoreFxPreset = exportScoreFxPresetToClipboard

-- Inject "COPY FX PRESET" pill button inside the Inventory Score FX tab (InfoContainer)
task.spawn(function()
    local function attachCopyFxButtonToInfoContainer(infoContainer)
        if not infoContainer or infoContainer:FindFirstChild("CopyFxPresetBtn") then
            return
        end
        local previewBtn = infoContainer:FindFirstChild("PreviewBtn")
        local copyBtn = nil
        if previewBtn and previewBtn:IsA("GuiButton") then
            copyBtn = previewBtn:Clone()
            copyBtn.Name = "CopyFxPresetBtn"
            copyBtn.LayoutOrder = 12
            copyBtn.ImageColor3 = Color3.fromRGB(0, 195, 255)
            for _, d in ipairs(copyBtn:GetDescendants()) do
                if d:IsA("TextLabel") then
                    d.Text = "COPY FX PRESET"
                    d.TextColor3 = Color3.fromRGB(235, 252, 255)
                elseif d:IsA("UIGradient") then
                    d.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 175, 255)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 175, 255))
                    })
                end
            end
        else
            copyBtn = Instance.new("TextButton")
            copyBtn.Name = "CopyFxPresetBtn"
            copyBtn.LayoutOrder = 12
            copyBtn.Size = UDim2.fromScale(0.975, 0.08)
            copyBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 245)
            copyBtn.Font = Enum.Font.GothamBlack
            copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            copyBtn.TextScaled = true
            copyBtn.Text = "COPY FX PRESET"
            copyBtn.ZIndex = 99
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0.3, 0)
            corner.Parent = copyBtn
        end

        local function setBtnLabel(txt)
            if copyBtn:IsA("TextButton") then
                copyBtn.Text = txt
            end
            for _, d in ipairs(copyBtn:GetDescendants()) do
                if d:IsA("TextLabel") then
                    d.Text = txt
                end
            end
        end

        local function countFavFx()
            local n = 0
            for id, isFav in pairs(customFavorited) do
                if isFav then
                    local it = Item:Get(id)
                    if it and it.Type == Item.Type.ScoreEffect and id ~= "RandomFavoriteScoreEffect" then
                        n = n + 1
                    end
                end
            end
            return n
        end

        local function updateVisibility()
            local isScoreFxTab = false
            pcall(function()
                if InventoryActions and type(InventoryActions.page) == "function" then
                    if InventoryActions.page() == Item.Type.ScoreEffect then
                        isScoreFxTab = true
                    end
                end
                if not isScoreFxTab and InventoryState and type(InventoryState.selected) == "function" then
                    local sel = InventoryState.selected()
                    local it = sel and Item:Get(sel)
                    if it and it.Type == Item.Type.ScoreEffect then
                        isScoreFxTab = true
                    end
                end
            end)
            local pendingSlot = nil
            pcall(function()
                if InventoryActions and type(InventoryActions.pendingSlot) == "function" then
                    pendingSlot = InventoryActions.pendingSlot()
                end
            end)
            copyBtn.Visible = isScoreFxTab and (pendingSlot == nil)
            if copyBtn.Visible and not copyBtn:GetAttribute("_CopyingPulse") then
                setBtnLabel(string.format("COPY FX PRESET (%d)", countFavFx()))
            end
        end

        copyBtn.Activated:Connect(function()
            local _, count = exportScoreFxPresetToClipboard()
            copyBtn:SetAttribute("_CopyingPulse", true)
            setBtnLabel(string.format("COPIED %d FX! [OK]", count))
            task.delay(1.6, function()
                if copyBtn and copyBtn.Parent then
                    copyBtn:SetAttribute("_CopyingPulse", nil)
                    updateVisibility()
                end
            end)
        end)

        copyBtn.Parent = infoContainer
        updateVisibility()

        local visConn = RunService.Heartbeat:Connect(function()
            if not copyBtn or not copyBtn.Parent or _G.__VolleyballUnlockAllToken ~= scriptRunToken then
                return
            end
            updateVisibility()
        end)
        trackConn(visConn)
    end

    local pgui = LocalPlayer:WaitForChild("PlayerGui", 15)
    if not pgui then return end

    local function scanForInfoContainer(root)
        for _, inst in ipairs(root:GetDescendants()) do
            if inst:IsA("Frame") and inst.Name == "InfoContainer" and inst:FindFirstChild("ActionBtns") then
                attachCopyFxButtonToInfoContainer(inst)
            end
        end
    end

    scanForInfoContainer(pgui)
    trackConn(pgui.DescendantAdded:Connect(function(inst)
        if inst:IsA("Frame") and inst.Name == "ActionBtns" and inst.Parent and inst.Parent.Name == "InfoContainer" then
            task.defer(attachCopyFxButtonToInfoContainer, inst.Parent)
        elseif inst:IsA("Frame") and inst.Name == "InfoContainer" then
            task.delay(0.1, function()
                if inst.Parent and inst:FindFirstChild("ActionBtns") then
                    attachCopyFxButtonToInfoContainer(inst)
                end
            end)
        end
    end))
end)

trackConn(LocalPlayer:GetAttributeChangedSignal("User_Title"):Connect(function()
    if isUpdatingCells then
        return
    end
    local expected = formatTitleRichText(customEquipped.Title)
    if LocalPlayer:GetAttribute("User_Title") ~= expected then
        isUpdatingCells = true
        LocalPlayer:SetAttribute("User_Title", expected)
        isUpdatingCells = false
    end
end))

trackConn(LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(0.25)
    applyTitleToPlayer(LocalPlayer, customEquipped.Title)
    applyJerseyToCharacter(LocalPlayer, char, customEquipped.Jersey)
end))

trackConn(LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    if LocalPlayer.Character then
        task.wait(0.15)
        applyJerseyToCharacter(LocalPlayer, LocalPlayer.Character, customEquipped.Jersey)
    end
end))

trackConn(LocalPlayer:GetAttributeChangedSignal("Gameplay_Style"):Connect(function()
    if LocalPlayer.Character then
        task.wait(0.1)
        applyJerseyToCharacter(LocalPlayer, LocalPlayer.Character, customEquipped.Jersey)
    end
end))

trackConn(LocalPlayer:GetAttributeChangedSignal("Gameplay_ForcedStyle"):Connect(function()
    if LocalPlayer.Character then
        task.wait(0.1)
        applyJerseyToCharacter(LocalPlayer, LocalPlayer.Character, customEquipped.Jersey)
    end
end))

if DataService and DataService.ProfileUpdated then
    pcall(function()
        trackConn(DataService.ProfileUpdated:Connect(function(key, val)
            if key == "Inventory" and type(val) == "table" then
                for k, v in pairs(val) do
                    if type(k) == "string" and type(v) == "number" and v > 0 then
                        realServerInventory[k] = v
                    end
                end
                task.defer(pushStateToUI)
            elseif key == "Equipped" or key == "Favorited" or key == "Gamepasses" then
                task.defer(pushStateToUI)
            end
        end))
    end)
end

-- ============================================================================
-- 4. CLIENT EMOTE PROP & SOUND RUNNER (FOR UNOWNED EMOTES & P2P PEERS)
-- ============================================================================
local activeEmoteCleanups = {} -- [Player] = { cleanupFn, soundInst, walkSoundInst, startTrack, track, walkTrack, walkConn, item, itemId, isWalkable }

local function destroySoundInstance(snd)
    if not snd then return end
    pcall(function()
        if type(snd) == "table" and snd.Destroy then
            snd:Destroy()
        elseif typeof(snd) == "Instance" then
            if snd:IsA("Sound") then
                snd:Stop()
            end
            snd:Destroy()
        end
    end)
end

local function createEmoteSoundInstance(soundId, parentInst, isLooped)
    if not soundId or not parentInst then
        return nil
    end
    local created = nil
    pcall(function()
        if SoundTool and type(SoundTool.new) == "function" then
            local okS, res = withNormalIdentity(SoundTool.new, {
                Id = soundId,
                Parent = parentInst,
                Volume = 0.4,
                IsEmote = true,
                RollOffMaxDistance = 60,
                Looped = isLooped == true
            })
            if okS and res then
                created = res
                return
            end
        end
        local snd = Instance.new("Sound")
        local sStr = tostring(soundId)
        if not sStr:find("^rbxassetid://") and not sStr:find("^rbxasset://") and tonumber(sStr) then
            sStr = "rbxassetid://" .. sStr
        end
        snd.SoundId = sStr
        snd.Volume = 0.4
        snd.Looped = (isLooped == true)
        snd.RollOffMaxDistance = 60
        snd.Parent = parentInst
        snd:Play()
        created = snd
    end)
    return created
end

local function loadAnimationFromAsset(animator, asset, priority, isLooped)
    if not animator or not asset or asset == "NONE" then
        return nil
    end
    local track = nil
    pcall(function()
        local anim = nil
        if typeof(asset) == "Instance" then
            if asset:IsA("Animation") then
                anim = asset:Clone()
            else
                local childAnim = asset:FindFirstChildOfClass("Animation")
                if childAnim then
                    anim = childAnim:Clone()
                end
            end
        elseif type(asset) == "string" and asset ~= "" then
            anim = Instance.new("Animation")
            local aStr = asset
            if not aStr:find("^rbxassetid://") and not aStr:find("^rbxasset://") and tonumber(aStr) then
                aStr = "rbxassetid://" .. aStr
            end
            anim.AnimationId = aStr
        elseif type(asset) == "number" then
            anim = Instance.new("Animation")
            anim.AnimationId = "rbxassetid://" .. tostring(asset)
        end
        if anim then
            anim.Parent = animator
            local okL, loaded = withNormalIdentity(function()
                return animator:LoadAnimation(anim)
            end)
            if okL and loaded then
                loaded.Priority = priority or Enum.AnimationPriority.Action
                loaded.Looped = (isLooped == true)
                track = loaded
            end
        end
    end)
    return track
end

local function stopCustomEmoteOnPlayer(player)
    local state = activeEmoteCleanups[player]
    if not state then
        return
    end
    activeEmoteCleanups[player] = nil
    if state.walkConn then
        pcall(function() state.walkConn:Disconnect() end)
    end
    if state.cleanupFn then
        withNormalIdentity(state.cleanupFn)
    end
    if state.spawnedInstances then
        for _, inst in ipairs(state.spawnedInstances) do
            if inst and inst.Parent then
                pcall(function() inst:Destroy() end)
            end
        end
    end
    destroySoundInstance(state.soundInst)
    destroySoundInstance(state.walkSoundInst)
    if state.startTrack then
        pcall(function()
            state.startTrack:Stop(0.15)
            state.startTrack:Destroy()
        end)
    end
    if state.track then
        pcall(function()
            state.track:Stop(0.15)
            state.track:Destroy()
        end)
    end
    if state.walkTrack then
        pcall(function()
            state.walkTrack:Stop(0.15)
            state.walkTrack:Destroy()
        end)
    end
end

-- Fallback 3D prop builder if an emote does not define a client Callback/Handler.run
-- or if the server-owned emote didn't spawn props on the client.
local EMOTE_ASSET_FOLDER_ALIASES = {
    SkiEmote = "Skiing",
    SantaSledEmote = "SantaSled",
    HakkaSkateboardEmote = "HakkaSkateboard",
    SkateboardEmote = "HakkaSkateboard",
    SnowballTossEmote = "TossSnowball",
    CoinFlipEmote = "CoinFlip",
    BullRideEmote = "BullRide",
    FestivalGuitarEmote = "FestivalGuitar",
    RideAFireworkEmote = "RideAFirework",
    RideFireworkEmote = "RideAFirework",
    SpyglassEmote = "Spyglass",
    BananaSlipEmote = "BananaSlip",
    BoulderThrowEmote = "BoulderThrow",
    ThrowTomatoEmote = "ThrowTomato",
    RideTurkeyEmote = "RideTurkey",
    PumpkinDribbleEmote = "PumpkinDribble",
    EatTurkeyEmote = "EatTurkey",
    ForkAndKnifeEmote = "ForkAndKnife",
    TurkeyOnPlateEmote = "TurkeyOnPlate",
    ThanksgivingDinnerEmote = "ThanksgivingDinner",
    HakkaRoboDogEmote = "HakkaRoboDog",
    ShieldBashEmote = "ShieldBash",
    BottleStandoffEmote = "BottleStandoff"
}

-- Ride/complex rig emotes break when generically welded to HRP by fallback.
local EMOTE_FALLBACK_SKIP = {
    HakkaRoboDogEmote = true,
    HakkaSkateboardEmote = true,
    SkateboardEmote = true,
    BullRideEmote = true,
    RideTurkeyEmote = true,
    RideAFireworkEmote = true,
    RideFireworkEmote = true,
    SantaSledEmote = true,
    SkiEmote = true,
}

local function attachFallbackEmoteAssets(char, item)
    if not char or not item then return nil end
    local root = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    if not root then return nil end

    local misc = ReplicatedStorage:FindFirstChild("Assets")
        and ReplicatedStorage.Assets:FindFirstChild("Misc")
    if not misc then return nil end
    local emoteAssets = misc:FindFirstChild("EmoteAssets")

    local itemId = tostring(item.Id or "")
    local cleanName = itemId:gsub("Emote$", "")
    local aliasName = EMOTE_ASSET_FOLDER_ALIASES[itemId] or cleanName

    local assetContainer = (emoteAssets and (emoteAssets:FindFirstChild(aliasName) or emoteAssets:FindFirstChild(itemId) or emoteAssets:FindFirstChild(cleanName)))
        or misc:FindFirstChild(itemId)
        or misc:FindFirstChild(aliasName)
        or misc:FindFirstChild(cleanName)

    if not assetContainer then
        return nil
    end

    local spawned = {}

    local function attachVisualClone(templateInst, targetLimb, c0Offset, c1Offset)
        local clone = templateInst:Clone()
        for _, d in ipairs(clone:GetDescendants()) do
            if d:IsA("BasePart") then
                d.Anchored = false
                d.CanCollide = false
                d.CanTouch = false
                d.CanQuery = false
                d.Massless = true
            end
        end
        if clone:IsA("BasePart") then
            clone.Anchored = false
            clone.CanCollide = false
            clone.CanTouch = false
            clone.CanQuery = false
            clone.Massless = true
            clone.Parent = char
            table.insert(spawned, clone)

            local existingMotor = clone:FindFirstChildOfClass("Motor6D")
            local motor = existingMotor or Instance.new("Motor6D")
            motor.Part0 = targetLimb or root
            motor.Part1 = clone
            if not existingMotor then
                motor.C0 = c0Offset or (clone:GetAttribute("Offset") or CFrame.identity)
                motor.C1 = c1Offset or CFrame.identity
                motor.Parent = targetLimb or root
            end
            table.insert(spawned, motor)
        elseif clone:IsA("Model") then
            -- Check if this Model is a character rig template (contains limbs + extra prop parts)
            local isCharRig = (clone:FindFirstChild("HumanoidRootPart") ~= nil) or (clone:FindFirstChild("Humanoid") ~= nil)
            if isCharRig then
                local standardLimbs = {
                    HumanoidRootPart = true, Head = true, UpperTorso = true, LowerTorso = true,
                    LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
                    RightUpperArm = true, RightLowerArm = true, RightHand = true,
                    LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
                    RightUpperLeg = true, RightLowerLeg = true, RightFoot = true
                }
                -- Check Motor6Ds inside the rig to see which limb each prop part was attached to
                local partToRigMotor = {}
                for _, d in ipairs(clone:GetDescendants()) do
                    if d:IsA("Motor6D") and d.Part1 then
                        partToRigMotor[d.Part1] = d
                    end
                end
                for _, ch in ipairs(clone:GetChildren()) do
                    if ch:IsA("BasePart") and not standardLimbs[ch.Name] then
                        local rigMotor = partToRigMotor[ch]
                        local limbName = (rigMotor and rigMotor.Part0 and rigMotor.Part0.Name)
                            or ch:GetAttribute("LimbName")
                            or ch:GetAttribute("Adornee")
                        local charLimb = (limbName and char:FindFirstChild(limbName)) or root
                        local pClone = ch:Clone()
                        pClone.Anchored = false
                        pClone.CanCollide = false
                        pClone.CanTouch = false
                        pClone.CanQuery = false
                        pClone.Massless = true
                        pClone.Parent = char
                        table.insert(spawned, pClone)

                        local mClone = Instance.new("Motor6D")
                        mClone.Name = pClone.Name .. "_Motor"
                        mClone.Part0 = charLimb
                        mClone.Part1 = pClone
                        if rigMotor then
                            mClone.C0 = rigMotor.C0
                            mClone.C1 = rigMotor.C1
                        end
                        mClone.Parent = root
                        table.insert(spawned, mClone)
                    end
                end
                clone:Destroy()
            else
                local prim = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart")
                clone.Parent = char
                table.insert(spawned, clone)
                if prim then
                    for _, d in ipairs(clone:GetDescendants()) do
                        if d:IsA("BasePart") and d ~= prim then
                            local wc = Instance.new("WeldConstraint")
                            wc.Part0 = prim
                            wc.Part1 = d
                            wc.Parent = d
                        end
                    end
                    local motor = Instance.new("Motor6D")
                    motor.Part0 = targetLimb or root
                    motor.Part1 = prim
                    motor.C0 = c0Offset or (clone:GetAttribute("Offset") or CFrame.identity)
                    motor.C1 = c1Offset or CFrame.identity
                    motor.Parent = targetLimb or root
                    table.insert(spawned, motor)
                end
            end
        end
    end

    if assetContainer:IsA("BasePart") or assetContainer:IsA("Model") then
        attachVisualClone(assetContainer, root)
    elseif assetContainer:IsA("Folder") then
        for _, ch in ipairs(assetContainer:GetChildren()) do
            if ch:IsA("BasePart") or ch:IsA("Model") then
                local limbName = ch:GetAttribute("LimbName") or ch:GetAttribute("Limb")
                if not limbName then
                    local lower = ch.Name:lower()
                    if lower:find("left") and (lower:find("ski") or lower:find("foot") or lower:find("shoe") or lower:find("boot")) then
                        limbName = "LeftFoot"
                    elseif lower:find("right") and (lower:find("ski") or lower:find("foot") or lower:find("shoe") or lower:find("boot")) then
                        limbName = "RightFoot"
                    elseif lower:find("left") and (lower:find("pole") or lower:find("stick") or lower:find("hand")) then
                        limbName = "LeftHand"
                    elseif lower:find("right") and (lower:find("pole") or lower:find("stick") or lower:find("hand")) then
                        limbName = "RightHand"
                    end
                end
                local targetLimb = (limbName and char:FindFirstChild(limbName)) or root
                attachVisualClone(ch, targetLimb)
            end
        end
    end

    if #spawned == 0 then
        return nil
    end

    return function()
        for _, inst in ipairs(spawned) do
            if inst and inst.Parent then
                pcall(function() inst:Destroy() end)
            end
        end
    end
end

local function playCustomEmoteOnPlayer(player, itemId, isLocal)
    if not player then
        return
    end
    local item = Item:Get(itemId)
    if not item or item.Type ~= Item.Type.Emote then
        return
    end

    local char = player.Character
    if not char then
        return
    end

    stopCustomEmoteOnPlayer(player)

    local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 1.5)
    local animator = hum and (hum:FindFirstChildOfClass("Animator") or hum:WaitForChild("Animator", 1.5))
    local state = {
        item = item,
        itemId = itemId,
        spawnedInstances = {}
    }
    activeEmoteCleanups[player] = state

    local meta = item.Metadata or {}
    local rules = (meta.Handler and meta.Handler.Rules) or meta.Rules or {}
    local isWalkableEmote = (meta.IsWalkable == true)
        or (meta.WalkAsset ~= nil)
        or (meta.IgnoreDefaultWalkAnimation == true)
        or (rules.AutoStopOnClientWhenMoving == false)
    state.isWalkable = isWalkableEmote

    -- For remote P2P peers, also load & play the emote animations on their character:
    --   1. StartAsset (intro animation, Priority = Action3, Looped = false)
    --   2. Main Asset (idle/loop animation, Priority = Action2 so it overrides remote Idle/Walk!)
    --   3. WalkAsset (walking emote loop, Priority = Action3 so it overrides remote Walk/Sprint when moving!)
    if not isLocal and animator then
        if meta.StartAsset and meta.StartAsset ~= "NONE" then
            local sTrack = loadAnimationFromAsset(animator, meta.StartAsset, Enum.AnimationPriority.Action3, false)
            if sTrack then
                pcall(function() sTrack:Play(0.1) end)
                state.startTrack = sTrack
            end
        end

        if item.Asset and item.Asset ~= "NONE" then
            local mTrack = loadAnimationFromAsset(
                animator,
                item.Asset,
                Enum.AnimationPriority.Action2,
                (meta.Looped == true) or isWalkableEmote
            )
            if mTrack then
                pcall(function() mTrack:Play(0.15) end)
                state.track = mTrack
            end
        end

        if meta.WalkAsset and meta.WalkAsset ~= "NONE" then
            local wTrack = loadAnimationFromAsset(animator, meta.WalkAsset, Enum.AnimationPriority.Action3, true)
            if wTrack then
                state.walkTrack = wTrack
            end
        end
    end

    -- Snapshot existing children before invoking Handler.run / Callback so we can detect if a 3D prop was spawned
    local beforeChildren = {}
    for _, ch in ipairs(char:GetChildren()) do
        beforeChildren[ch] = true
    end

    -- Spawn 3D Emote Prop via item.Metadata.Handler.run or item.Metadata.Callback
    -- Pass full context { Player = player, Character = char, IsLocal = isLocal, Item = item }
    if meta.Handler and type(meta.Handler.run) == "function" then
        local ok, cleanup = withNormalIdentity(meta.Handler.run, {
            Player = player,
            Character = char,
            IsLocal = isLocal,
            Item = item
        })
        if ok and type(cleanup) == "function" then
            state.cleanupFn = cleanup
        end
    elseif type(meta.Callback) == "function" then
        local ok, cleanup = withNormalIdentity(meta.Callback, char, false)
        if ok and type(cleanup) == "function" then
            state.cleanupFn = cleanup
        end
    end

    -- Check if any new prop instances were added to character; if not, try fallback EmoteAssets builder
    local addedCount = 0
    for _, ch in ipairs(char:GetChildren()) do
        if not beforeChildren[ch] then
            addedCount = addedCount + 1
            table.insert(state.spawnedInstances, ch)
        end
    end

    if addedCount == 0 and not EMOTE_FALLBACK_SKIP[itemId] then
        local fbCleanup = nil
        pcall(function()
            fbCleanup = withNormalIdentity(attachFallbackEmoteAssets, char, item)
        end)
        if type(fbCleanup) == "function" then
            local prevCleanup = state.cleanupFn
            state.cleanupFn = function()
                if type(prevCleanup) == "function" then
                    pcall(prevCleanup)
                end
                pcall(fbCleanup)
            end
        end
    end

    -- Play Emote Sound
    if meta.Sound then
        state.soundInst = createEmoteSoundInstance(meta.Sound, char.PrimaryPart or char, meta.Looped)
    end

    -- Auto-cleanup if non-walkable and character walks/jumps (or if jumping cancels a walkable emote)
    -- Note: On remote P2P peers, `Humanoid.MoveDirection` can stay (0,0,0) on non-owned humanoids,
    -- so we also check horizontal `AssemblyLinearVelocity` for remote peers!
    if hum then
        local startTime = os.clock()
        local spawnPos = (char.PrimaryPart and char.PrimaryPart.Position) or nil
        state.walkConn = RunService.Heartbeat:Connect(function()
            if not char.Parent or hum.Health <= 0 then
                stopCustomEmoteOnPlayer(player)
                return
            end
            if os.clock() - startTime < 0.35 then
                return
            end
            local root = char.PrimaryPart or char:FindFirstChild("HumanoidRootPart")
            local horizSpeed = 0
            if root then
                local vel = root.AssemblyLinearVelocity
                horizSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
            end
            local isJumping = (char:GetAttribute("Jumping") == true)
                or (hum.Jump == true)
                or (hum:GetState() == Enum.HumanoidStateType.Jumping)
                or (hum:GetState() == Enum.HumanoidStateType.Freefall and root and math.abs(root.AssemblyLinearVelocity.Y) > 8)

            local isWalkingNow = false
            if isLocal then
                isWalkingNow = hum.MoveDirection.Magnitude > 0.05
            else
                isWalkingNow = (hum.MoveDirection.Magnitude > 0.05) or (horizSpeed > 2.2)
                if not isWalkingNow and spawnPos and root and not isWalkableEmote then
                    if (Vector3.new(root.Position.X, 0, root.Position.Z) - Vector3.new(spawnPos.X, 0, spawnPos.Z)).Magnitude > 1.8 then
                        isWalkingNow = true
                    end
                end
            end

            if isJumping or (isWalkingNow and not isWalkableEmote) then
                stopCustomEmoteOnPlayer(player)
                return
            end

            if not isLocal then
                -- Keep main looped emote track alive on remote peers if Roblox replication interrupted it
                if state.track and ((meta.Looped == true) or isWalkableEmote) and not state.track.IsPlaying then
                    if not (state.startTrack and state.startTrack.IsPlaying) then
                        pcall(function() state.track:Play(0.15) end)
                    end
                end

                -- Toggle WalkTrack & WalkSound when remote peer walks with a walkable emote
                if state.walkTrack then
                    if isWalkingNow then
                        if not state.walkTrack.IsPlaying then
                            pcall(function() state.walkTrack:Play(0.15) end)
                        end
                        if meta.WalkSound and not state.walkSoundInst then
                            state.walkSoundInst = createEmoteSoundInstance(meta.WalkSound, root or char, true)
                        end
                    else
                        if state.walkTrack.IsPlaying then
                            pcall(function() state.walkTrack:Stop(0.15) end)
                        end
                        if state.walkSoundInst then
                            destroySoundInstance(state.walkSoundInst)
                            state.walkSoundInst = nil
                        end
                    end
                end
            end
        end)
    end
end

local peerCosmetics = {} -- [userIdStr] = { equipped = {...}, favorited = {...}, showcaseItems = {...}, emote = ..., emoteSeq = ..., bubble = ..., bubbleSeq = ..., serveSeq = ..., serveAt = ..., serveSkin = ... }
local lastPeerSeq = {}
local mySeq = 0
local currentEmoteId = ""
local currentEmoteSeq = 0
local currentBubbleId = ""
local currentBubbleSeq = 0
local currentServeSeq = 0
local currentServeSkin = ""
local lastKnownBallOwner = nil
local lastKnownBallSkin = nil
local localServeAt = 0
local nextResolvedScoreEffect = nil
local nextResolvedPlayerCard = nil
local lastReplayPointScoreEffect = {} -- [pointKey] = resolvedScoreEffectId
local broadcastP2P

if AnimationController and type(AnimationController.PlayAnimation) == "function" then
    AnimationController.__vblOrigPlayAnimation = AnimationController.__vblOrigPlayAnimation or AnimationController.PlayAnimation
    local origPlayAnimation = AnimationController.__vblOrigPlayAnimation
    AnimationController.PlayAnimation = function(self, animName, animOpts, ...)
        local isStartingNewEmote = false
        local emoteItem = nil
        if type(animName) == "string" and not animName:find("Start_$") and not animName:find("Walk_$") then
            local it = Item:Get(animName)
            if it and it.Type == Item.Type.Emote then
                isStartingNewEmote = true
                emoteItem = it
            end
        end
        if isStartingNewEmote then
            -- Clean up any previously running custom emote (including a previous walkable emote!)
            -- right before the new emote starts!
            stopCustomEmoteOnPlayer(LocalPlayer)
        end
        local prevStarting = self._isStartingEmoteAnim
        self._isStartingEmoteAnim = prevStarting or isStartingNewEmote
        local results = table.pack(pcall(origPlayAnimation, self, animName, animOpts, ...))
        self._isStartingEmoteAnim = prevStarting

        -- In AnimationController:LoadEmotes (lines 972-993), `if StartAsset ... elseif WalkAsset`
        -- meant emotes with BOTH StartAsset and WalkAsset (like SkiEmote) had `Start_` stop the main track
        -- when `PlayAnimation(Start_)` called `StopAllEmotes(true)`!
        -- So if this emote has a StartAsset, ensure the main emote track is also playing right after Start_!
        if isStartingNewEmote and emoteItem and emoteItem.Metadata and emoteItem.Metadata.StartAsset then
            pcall(function()
                local mainTrack = self.LoadedAnimations and self.LoadedAnimations[animName]
                if mainTrack and not mainTrack.IsPlaying then
                    mainTrack:Play(0.15)
                end
            end)
        end

        if not results[1] then
            error(results[2], 2)
        end
        return table.unpack(results, 2, results.n)
    end
end

if AnimationController and type(AnimationController.StopAllEmotes) == "function" then
    AnimationController.__vblOrigStopAll = AnimationController.__vblOrigStopAll or AnimationController.StopAllEmotes
    local origStopAll = AnimationController.__vblOrigStopAll
    AnimationController.StopAllEmotes = function(self, forceStopWalkable, ...)
        local activeState = activeEmoteCleanups[LocalPlayer]
        local currentItem = (activeState and activeState.item) or (currentEmoteId ~= "" and currentEmoteId ~= "__STOP__" and Item:Get(currentEmoteId)) or nil
        local isCurrentWalkable = false
        if activeState and activeState.isWalkable then
            isCurrentWalkable = true
        elseif currentItem and type(currentItem.Metadata) == "table" then
            local m = currentItem.Metadata
            local r = (m.Handler and m.Handler.Rules) or m.Rules or {}
            isCurrentWalkable = (m.IsWalkable == true)
                or (m.WalkAsset ~= nil)
                or (m.IgnoreDefaultWalkAnimation == true)
                or (r.AutoStopOnClientWhenMoving == false)
        end

        -- Note:
        -- 1. When PlayAnimation("SkiEmote") starts and SkiEmote has a StartAsset ("SkiEmoteStart_"),
        --    PlayAnimation("SkiEmote") recursively calls PlayAnimation("SkiEmoteStart_"), which calls
        --    StopAllEmotes(true)! While `self._isStartingEmoteAnim == true`, we must NOT let that recursive
        --    StopAllEmotes(true) wipe out the emote we are in the middle of starting!
        -- 2. BlendWalkRun calls `self:StopAllEmotes()` with `forceStopWalkable == nil` when walking!
        --    And `PlayAnimation("SantaSledEmoteWalk_", { IsWalkEmoteLoop = true })` calls `self:StopAllEmotes(false)`!
        --    Only destroy/stop a walkable emote when `forceStopWalkable == true` (jump, action, or explicit stop)!
        if not self._isStartingEmoteAnim and (forceStopWalkable == true or not isCurrentWalkable) then
            stopCustomEmoteOnPlayer(LocalPlayer)
            if currentEmoteId ~= "" and currentEmoteId ~= "__STOP__" then
                currentEmoteId = "__STOP__"
                currentEmoteSeq = currentEmoteSeq + 1
                if type(broadcastP2P) == "function" then
                    broadcastP2P(true)
                end
            end
        end
        return origStopAll(self, forceStopWalkable, ...)
    end
end

local function rollNextRandomCosmetics()
    nextResolvedScoreEffect = pickResolvedScoreEffect(customEquipped.ScoreEffect, customFavorited)
    nextResolvedPlayerCard = pickResolvedPlayerCard(customEquipped.PlayerCard, customFavorited)
end

rollNextRandomCosmetics()

local httpRequest = (syn and syn.request)
    or (http and http.request)
    or http_request
    or (fluxus and fluxus.request)
    or request

local P2P_RELAYS = {
    "https://ntfy.sh",
    "https://ntfy.envs.net",
    "https://ntfy.adminforge.de",
    "https://ntfy.hostux.net"
}

local jobClean = (game.JobId ~= "" and game.JobId or ("local_" .. tostring(game.PlaceId))):gsub("[^%w]", ""):sub(1, 24)
local P2P_TOPIC = "ydx_vbl1_" .. jobClean
local P2P_URL = P2P_RELAYS[1] .. "/" .. P2P_TOPIC

local lastBroadcastHash = ""
local lastBroadcastTime = 0

local function buildP2PPayload()
    mySeq = mySeq + 1
    local favList = {}
    for id, isFav in pairs(customFavorited) do
        if isFav then
            table.insert(favList, id)
        end
    end
    table.sort(favList)
    local shwList = {}
    for i = 1, 4 do
        shwList[i] = tostring(customShowcaseItems[i] or "")
    end
    if not nextResolvedScoreEffect or customEquipped.ScoreEffect ~= "RandomFavoriteScoreEffect" then
        nextResolvedScoreEffect = pickResolvedScoreEffect(customEquipped.ScoreEffect, customFavorited)
    end
    if not nextResolvedPlayerCard or customEquipped.PlayerCard ~= "RandomFavoritePlayerCard" then
        nextResolvedPlayerCard = pickResolvedPlayerCard(customEquipped.PlayerCard, customFavorited)
    end
    return {
        uid = tostring(LocalPlayer.UserId),
        name = LocalPlayer.Name,
        seq = mySeq,
        eq = {
            Ball = customEquipped.Ball,
            ScoreEffect = customEquipped.ScoreEffect,
            Title = customEquipped.Title,
            PlayerCard = customEquipped.PlayerCard,
            Jersey = customEquipped.Jersey,
            ProfileArt = customEquipped.ProfileArt,
            WinScreen = customEquipped.WinScreen
        },
        res = {
            ScoreEffect = nextResolvedScoreEffect,
            PlayerCard = nextResolvedPlayerCard
        },
        fav = favList,
        shw = shwList,
        em = currentEmoteId,
        emSeq = currentEmoteSeq,
        cb = currentBubbleId,
        cbSeq = currentBubbleSeq,
        svSeq = currentServeSeq,
        svSkin = currentServeSkin
    }
end

broadcastP2P = function(force)
    local payload = buildP2PPayload()
    local ok, encoded = pcall(function()
        return HttpService:JSONEncode(payload)
    end)
    if not ok or type(encoded) ~= "string" then
        return
    end
    local stateKey = table.concat({
        tostring(payload.eq.Ball),
        tostring(payload.eq.ScoreEffect),
        tostring(payload.eq.Title),
        tostring(payload.eq.PlayerCard),
        tostring(payload.eq.Jersey),
        tostring(payload.eq.ProfileArt),
        tostring(payload.eq.WinScreen),
        tostring(payload.res.ScoreEffect),
        tostring(payload.res.PlayerCard),
        table.concat(payload.fav or {}, ","),
        table.concat(payload.shw or {}, ","),
        tostring(payload.em),
        tostring(payload.emSeq),
        tostring(payload.cb),
        tostring(payload.cbSeq),
        tostring(payload.svSeq),
        tostring(payload.svSkin)
    }, "|")
    local now = os.clock()
    if not force and stateKey == lastBroadcastHash and (now - lastBroadcastTime) < 5 then
        return
    end
    lastBroadcastHash = stateKey
    lastBroadcastTime = now

    for _, relayBase in ipairs(P2P_RELAYS) do
        local relayUrl = relayBase .. "/" .. P2P_TOPIC
        task.spawn(function()
            if type(httpRequest) == "function" then
                pcall(httpRequest, {
                    Url = relayUrl,
                    Method = "POST",
                    Headers = {
                        ["Content-Type"] = "text/plain",
                        ["Title"] = "vbl_sync"
                    },
                    Body = encoded
                })
            else
                pcall(function()
                    game:HttpGet(relayUrl .. "/publish?message=" .. HttpService:UrlEncode(encoded))
                end)
            end
        end)
    end
end

_G.__VolleyballUnlockAllBroadcast = broadcastP2P

-- Sweep any orphaned ball models or shadow indicators in workspace that are no longer in ActiveBalls / BallModule.All
local function cleanupOrphanedBalls()
    pcall(function()
        local liveModels = {}
        local liveShadows = {}
        if BallController and type(BallController.ActiveBalls) == "table" then
            for _, b in pairs(BallController.ActiveBalls) do
                if type(b) == "table" then
                    if b.Ball then liveModels[b.Ball] = true end
                    if b.Shadow then liveShadows[b.Shadow] = true end
                end
            end
        end
        if BallModule and type(BallModule.All) == "table" then
            for _, b in pairs(BallModule.All) do
                if type(b) == "table" then
                    if b.Ball then liveModels[b.Ball] = true end
                    if b.Shadow then liveShadows[b.Shadow] = true end
                end
            end
        end
        local ballAssets = ReplicatedStorage:FindFirstChild("Assets")
            and ReplicatedStorage.Assets:FindFirstChild("Ball")
        for _, child in ipairs(workspace:GetChildren()) do
            if child:IsA("Model") and not liveModels[child] then
                local isOrphanBall = child.Name:match("^CLIENT_BALL_") ~= nil
                    or child:HasTag("Ball")
                    or child:GetAttribute("_VBLSwappedBall") == true
                    or (ballAssets and ballAssets:FindFirstChild(child.Name) ~= nil and Item:Get(child.Name) and Item:Get(child.Name).Type == Item.Type.Ball)
                if isOrphanBall then
                    child:Destroy()
                end
            elseif child.Name == "BallShadowIndicator" and not liveShadows[child] then
                child:Destroy()
            end
        end
    end)
end

-- Helper to swap an already-spawned active ball's visual mesh in live play (preserving Maid cleanup & tags!)
local function replaceLiveActiveBallSkin(desiredSkin)
    if type(desiredSkin) ~= "string" or desiredSkin == "" then
        return
    end
    local newItem = Item:Get(desiredSkin)
    local template = ReplicatedStorage:FindFirstChild("Assets")
        and ReplicatedStorage.Assets:FindFirstChild("Ball")
        and ReplicatedStorage.Assets.Ball:FindFirstChild(desiredSkin)
    if not newItem or not template then
        return
    end
    pcall(function()
        if BallController and type(BallController.ActiveBalls) == "table" then
            local activeId = ReplicatedStorage:GetAttribute("ActiveBall")
            for id, ballObj in pairs(BallController.ActiveBalls) do
                if activeId == nil or id == activeId then
                    if type(ballObj) == "table" and ballObj.Ball and ballObj.Ball.Parent then
                        local curSkinId = (ballObj.Item and ballObj.Item.Id) or ballObj.Ball:GetAttribute("_VBLSkin")
                        if curSkinId ~= desiredSkin then
                            local oldModel = ballObj.Ball
                            local newModel = template:Clone()
                            for _, desc in ipairs(newModel:GetDescendants()) do
                                if desc:IsA("BasePart") then
                                    desc.CastShadow = false
                                end
                            end
                            local oldAssetScale = (ballObj.Item and ballObj.Item.Asset and ballObj.Item.Asset:GetScale()) or oldModel:GetScale()
                            local scaleMult = (oldAssetScale > 0) and (oldModel:GetScale() / oldAssetScale) or 1
                            newModel:ScaleTo(newModel:GetScale() * scaleMult)
                            newModel:PivotTo(oldModel:GetPivot())
                            newModel.Name = oldModel.Name
                            newModel:AddTag("Ball")
                            newModel:SetAttribute("Id", ballObj.ID or oldModel:GetAttribute("Id"))
                            newModel:SetAttribute("ServerId", oldModel:GetAttribute("ServerId") or id)
                            newModel:SetAttribute("_VBLSkin", desiredSkin)
                            newModel:SetAttribute("_VBLSwappedBall", true)

                            local existingHighlight = oldModel:FindFirstChildOfClass("Highlight")
                            if existingHighlight then
                                existingHighlight.Parent = newModel
                            else
                                local hl = Instance.new("Highlight")
                                hl.FillTransparency = 1
                                hl.OutlineColor = Color3.new()
                                hl.OutlineTransparency = 0
                                hl.DepthMode = Enum.HighlightDepthMode.Occluded
                                hl.Parent = newModel
                            end

                            newModel.Parent = oldModel.Parent
                            ballObj.Ball = newModel
                            ballObj.Item = newItem

                            if ballObj.maid and type(ballObj.maid.GiveTask) == "function" then
                                ballObj.maid:GiveTask(newModel)
                            end
                            if BallLib and type(BallLib.setup) == "function" and ballObj.maid then
                                local okStep, stepFn = pcall(BallLib.setup, {
                                    Item = newItem,
                                    Ball = newModel,
                                    Maid = ballObj.maid
                                })
                                if okStep then
                                    ballObj.Step = stepFn
                                end
                            end

                            oldModel:Destroy()
                        end
                    end
                end
            end
        end
    end)
end

-- Resolve desired ball skin for any player (LocalPlayer or P2P peer)
local function resolveDesiredBallSkinForPlayer(player)
    if not player then
        return nil
    end
    if player == LocalPlayer then
        return customEquipped.Ball
    end
    local peer = peerCosmetics[tostring(player.UserId)]
    if peer and peer.equipped and type(peer.equipped.Ball) == "string" and peer.equipped.Ball ~= "" then
        return peer.equipped.Ball
    end
    return nil
end

-- Swap the serve ball held in the player's hand ("WeldedBall") before tossing!
local weldedBallDescConns = setmetatable({}, { __mode = "k" })

local function applyCustomSkinToWeldedBall(inst, explicitOwner)
    if not inst or not inst:IsA("Model") or inst.Name == "_VBLCustomWeldedBall" then
        return
    end
    task.spawn(function()
        local t0 = os.clock()
        while inst.Parent and not inst.PrimaryPart and not inst:FindFirstChildWhichIsA("BasePart", true) and (os.clock() - t0) < 0.6 do
            task.wait()
        end
        if not inst.Parent then
            return
        end

        local ownerPlayer = explicitOwner
        if not ownerPlayer and inst.Parent then
            ownerPlayer = Players:GetPlayerFromCharacter(inst.Parent)
        end
        if not ownerPlayer then
            for _, d in ipairs(inst:GetDescendants()) do
                if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
                    local p0, p1 = d.Part0, d.Part1
                    local pl0 = p0 and p0.Parent and Players:GetPlayerFromCharacter(p0.Parent)
                    local pl1 = p1 and p1.Parent and Players:GetPlayerFromCharacter(p1.Parent)
                    ownerPlayer = pl0 or pl1
                    if ownerPlayer then break end
                end
            end
        end

        local desiredSkin = resolveDesiredBallSkinForPlayer(ownerPlayer)
        if type(desiredSkin) ~= "string" or desiredSkin == "" then
            return
        end
        local newItem = Item:Get(desiredSkin)
        local template = ReplicatedStorage:FindFirstChild("Assets")
            and ReplicatedStorage.Assets:FindFirstChild("Ball")
            and ReplicatedStorage.Assets.Ball:FindFirstChild(desiredSkin)
        if not newItem or not template then
            return
        end

        local existingCustom = inst:FindFirstChild("_VBLCustomWeldedBall")
        if inst:GetAttribute("_VBLWeldedSkin") == desiredSkin and existingCustom then
            return
        end

        local char = (ownerPlayer and ownerPlayer.Character) or inst.Parent
        local rightHand = char and char:FindFirstChild("RightHand")

        local charJoint = nil
        local function findCharJoint()
            for _, d in ipairs(inst:GetDescendants()) do
                if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and d.Name ~= "VBLWeldedBallJoint" then
                    if char and ((d.Part1 and d.Part1:IsDescendantOf(char) and not d.Part1:IsDescendantOf(inst))
                        or (d.Part0 and d.Part0:IsDescendantOf(char) and not d.Part0:IsDescendantOf(inst))) then
                        return d
                    end
                end
            end
            return nil
        end

        charJoint = findCharJoint()
        if not charJoint and rightHand then
            local t1 = os.clock()
            while inst.Parent and not charJoint and (os.clock() - t1) < 0.25 do
                task.wait()
                charJoint = findCharJoint()
            end
        end
        if not inst.Parent then
            return
        end

        local anchorPart = inst.PrimaryPart or inst:FindFirstChild("BoundingBox") or inst:FindFirstChildWhichIsA("BasePart")
        local targetPart1 = rightHand or anchorPart
        local c0 = CFrame.identity
        local c1 = CFrame.identity
        if charJoint then
            if char and charJoint.Part1 and charJoint.Part1:IsDescendantOf(char) and not charJoint.Part1:IsDescendantOf(inst) then
                targetPart1 = charJoint.Part1
                if charJoint:IsA("JointInstance") then
                    c0 = charJoint.C0
                    c1 = charJoint.C1
                end
            elseif anchorPart then
                targetPart1 = anchorPart
            end
        end
        if not targetPart1 then
            return
        end

        if existingCustom then
            pcall(function() existingCustom:Destroy() end)
        end

        local customClone = template:Clone()
        customClone.Name = "_VBLCustomWeldedBall"
        local mult = ReplicatedStorage:GetAttribute("Modifier_BallSizeMultiplier") or 1
        pcall(function()
            customClone:ScaleTo(template:GetScale() * mult)
        end)

        local clonePrimary = customClone.PrimaryPart or customClone:FindFirstChildWhichIsA("BasePart")
        if not clonePrimary then
            customClone:Destroy()
            return
        end

        for _, d in ipairs(customClone:GetDescendants()) do
            if d:IsA("BasePart") then
                if d ~= clonePrimary then
                    local wc = Instance.new("WeldConstraint")
                    wc.Name = "VBLPartWeld"
                    wc.Part0 = clonePrimary
                    wc.Part1 = d
                    wc.Parent = d
                end
                d.Anchored = false
                d.CanCollide = false
                d.CanTouch = false
                d.CanQuery = false
                d.Massless = true
                d.CastShadow = false
            end
        end

        pcall(function()
            customClone:PivotTo(targetPart1.CFrame)
        end)

        local weld = Instance.new("Motor6D")
        weld.Name = "VBLWeldedBallJoint"
        weld.Part0 = clonePrimary
        weld.Part1 = targetPart1
        weld.C0 = c0
        weld.C1 = c1
        weld.Parent = clonePrimary

        local function hideOriginalDescendant(d)
            if not d or d == customClone or d:IsDescendantOf(customClone) then
                return
            end
            if d:IsA("BasePart") then
                if d == anchorPart or d == inst.PrimaryPart then
                    d.Transparency = 1
                    d.LocalTransparencyModifier = 1
                    d.CanCollide = false
                    d.CanTouch = false
                    d.CanQuery = false
                    d.CastShadow = false
                else
                    pcall(function() d:Destroy() end)
                end
            elseif d:IsA("SurfaceAppearance")
                or d:IsA("Decal")
                or d:IsA("Texture")
                or d:IsA("SpecialMesh")
                or d:IsA("ParticleEmitter")
                or d:IsA("Trail")
                or d:IsA("Beam")
                or d:IsA("Light") then
                pcall(function() d:Destroy() end)
            elseif d:IsA("Highlight") then
                local curCustom = inst:FindFirstChild("_VBLCustomWeldedBall")
                if curCustom then
                    d.Adornee = curCustom
                end
            end
        end

        for _, d in ipairs(inst:GetDescendants()) do
            hideOriginalDescendant(d)
        end

        if not weldedBallDescConns[inst] then
            weldedBallDescConns[inst] = trackConn(inst.DescendantAdded:Connect(function(d)
                task.defer(hideOriginalDescendant, d)
            end))
        end

        customClone.Parent = inst
        inst:SetAttribute("_VBLWeldedSkin", desiredSkin)

        local hl = inst:FindFirstChildOfClass("Highlight")
        if not hl then
            hl = Instance.new("Highlight")
            hl.FillTransparency = 1
            hl.OutlineColor = Color3.new()
            hl.OutlineTransparency = 0
            hl.DepthMode = Enum.HighlightDepthMode.Occluded
            hl.Parent = inst
        end
        hl.Adornee = customClone

        if BallLib and type(BallLib.display) == "function" then
            pcall(BallLib.display, {
                Item = newItem,
                Ball = customClone
            })
        end
    end)
end

local function refreshWeldedBallsForCharacter(player, char)
    if not char then return end
    local ballAssets = ReplicatedStorage:FindFirstChild("Assets")
        and ReplicatedStorage.Assets:FindFirstChild("Ball")
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Model") and child.Name ~= "_VBLCustomWeldedBall" then
            if child:HasTag("WeldedBall") or (ballAssets and ballAssets:FindFirstChild(child.Name) ~= nil) then
                applyCustomSkinToWeldedBall(child, player)
            end
        end
    end
end

local function refreshAllWeldedBalls()
    pcall(function()
        for _, inst in ipairs(CollectionService:GetTagged("WeldedBall")) do
            applyCustomSkinToWeldedBall(inst, nil)
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                refreshWeldedBallsForCharacter(p, p.Character)
            end
        end
    end)
end

local function hookCharacterForWeldedBall(player, char)
    if not char then return end
    refreshWeldedBallsForCharacter(player, char)
    trackConn(char.ChildAdded:Connect(function(child)
        if child:IsA("Model") and child.Name ~= "_VBLCustomWeldedBall" then
            local ballAssets = ReplicatedStorage:FindFirstChild("Assets")
                and ReplicatedStorage.Assets:FindFirstChild("Ball")
            if child:HasTag("WeldedBall") or (ballAssets and ballAssets:FindFirstChild(child.Name) ~= nil) then
                applyCustomSkinToWeldedBall(child, player)
            end
        end
    end))
end

trackConn(CollectionService:GetInstanceAddedSignal("WeldedBall"):Connect(function(inst)
    applyCustomSkinToWeldedBall(inst, nil)
end))

if LocalPlayer.Character then
    hookCharacterForWeldedBall(LocalPlayer, LocalPlayer.Character)
end
trackConn(LocalPlayer.CharacterAdded:Connect(function(char)
    hookCharacterForWeldedBall(LocalPlayer, char)
end))

cleanupOrphanedBalls()
refreshAllWeldedBalls()

local function applyPeerData(data, isHistorical)
    if type(data) ~= "table" or not data.uid then
        return
    end
    local uidStr = tostring(data.uid)
    if uidStr == tostring(LocalPlayer.UserId) then
        return
    end
    local seq = tonumber(data.seq) or 0
    if lastPeerSeq[uidStr] and seq < lastPeerSeq[uidStr] then
        return
    end
    local isFirstSeenPeer = (peerCosmetics[uidStr] == nil)
    lastPeerSeq[uidStr] = seq

    local prev = peerCosmetics[uidStr] or {}
    local favMap = {}
    if type(data.fav) == "table" then
        for _, id in ipairs(data.fav) do
            favMap[id] = true
        end
    end

    local hasShw = (type(data.shw) == "table")
    local peerState = {
        equipped = type(data.eq) == "table" and data.eq or (prev.equipped or {}),
        resolved = type(data.res) == "table" and data.res or (prev.resolved or {}),
        favorited = favMap,
        showcaseItems = hasShw and data.shw or (prev.showcaseItems or {}),
        hasShowcase = hasShw or (prev.hasShowcase == true),
        emote = data.em or "",
        emoteSeq = tonumber(data.emSeq) or 0,
        bubble = data.cb or "",
        bubbleSeq = tonumber(data.cbSeq) or 0,
        serveSeq = tonumber(data.svSeq) or (prev.serveSeq or 0),
        serveSkin = data.svSkin or (prev.serveSkin or ""),
        serveAt = prev.serveAt or 0
    }

    local peerPlayer = Players:GetPlayerByUserId(tonumber(uidStr) or 0)

    if not isHistorical and peerState.serveSeq > (prev.serveSeq or 0) then
        peerState.serveAt = os.clock()
        if peerPlayer then
            lastKnownBallOwner = peerPlayer
            lastKnownBallSkin = peerState.serveSkin ~= "" and peerState.serveSkin or peerState.equipped.Ball
            if lastKnownBallSkin then
                replaceLiveActiveBallSkin(lastKnownBallSkin)
            end
        end
    end

    peerCosmetics[uidStr] = peerState

    -- Reply once when discovering a new peer so both sides immediately have each other's loadout
    if isFirstSeenPeer then
        task.delay(0.4, function()
            broadcastP2P(true)
        end)
    end

    if not peerPlayer then
        return
    end

    -- 1. Apply Title
    if peerState.equipped.Title ~= nil then
        applyTitleToPlayer(peerPlayer, peerState.equipped.Title)
    end

    -- 2. Apply Jersey
    if peerPlayer.Character and peerState.equipped.Jersey then
        applyJerseyToCharacter(peerPlayer, peerPlayer.Character, peerState.equipped.Jersey)
    end

    -- 3. Trigger Emote if new emoteSeq (skip stale historical messages from minutes ago on initial catch-up)
    if not isHistorical and peerState.emoteSeq > (prev.emoteSeq or 0) then
        if peerState.emote == "" or peerState.emote == "__STOP__" then
            stopCustomEmoteOnPlayer(peerPlayer)
        else
            playCustomEmoteOnPlayer(peerPlayer, peerState.emote, false)
        end
    end

    -- 4. Trigger ChatBubble if new bubbleSeq (skip stale historical messages on initial catch-up)
    if not isHistorical and peerState.bubbleSeq > (prev.bubbleSeq or 0) and peerState.bubble ~= "" then
        showChatBubbleOnPlayer(peerPlayer, peerState.bubble)
    end

    -- 5. Update active ball skin & welded serve ball skin if this peer is serving/owning the ball
    if peerPlayer.Character and peerState.equipped.Ball then
        refreshWeldedBallsForCharacter(peerPlayer, peerPlayer.Character)
    end
    local servedBy = ReplicatedStorage:GetAttribute("ServedByPlayer")
    local isPeerServingNow = (servedBy == peerPlayer.Name)
        or (lastKnownBallOwner == peerPlayer)
        or (peerPlayer:GetAttribute("Context_IsServing") == true)
    if isPeerServingNow and peerState.equipped.Ball then
        lastKnownBallOwner = peerPlayer
        lastKnownBallSkin = peerState.equipped.Ball
        replaceLiveActiveBallSkin(peerState.equipped.Ball)
    end
end

local function hookPeerPlayer(player)
    if player == LocalPlayer then
        return
    end
    if player.Character then
        hookCharacterForWeldedBall(player, player.Character)
    end
    trackConn(player.CharacterAdded:Connect(function(char)
        hookCharacterForWeldedBall(player, char)
        task.wait(0.25)
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped then
            if peer.equipped.Title then
                applyTitleToPlayer(player, peer.equipped.Title)
            end
            if peer.equipped.Jersey then
                applyJerseyToCharacter(player, char, peer.equipped.Jersey)
            end
            if peer.equipped.Ball then
                refreshWeldedBallsForCharacter(player, char)
            end
        end
    end))
    trackConn(player:GetPropertyChangedSignal("Team"):Connect(function()
        task.wait(0.15)
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped and peer.equipped.Jersey and player.Character then
            applyJerseyToCharacter(player, player.Character, peer.equipped.Jersey)
        end
    end))
    trackConn(player:GetAttributeChangedSignal("Gameplay_Style"):Connect(function()
        task.wait(0.1)
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped and peer.equipped.Jersey and player.Character then
            applyJerseyToCharacter(player, player.Character, peer.equipped.Jersey)
        end
    end))
    trackConn(player:GetAttributeChangedSignal("Gameplay_ForcedStyle"):Connect(function()
        task.wait(0.1)
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped and peer.equipped.Jersey and player.Character then
            applyJerseyToCharacter(player, player.Character, peer.equipped.Jersey)
        end
    end))
    trackConn(player:GetAttributeChangedSignal("User_Title"):Connect(function()
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped and peer.equipped.Title and peer.equipped.Title ~= "" then
            local expected = formatTitleRichText(peer.equipped.Title)
            if player:GetAttribute("User_Title") ~= expected then
                player:SetAttribute("User_Title", expected)
            end
        end
    end))
    trackConn(player:GetAttributeChangedSignal("Context_IsServing"):Connect(function()
        if player:GetAttribute("Context_IsServing") == true then
            lastKnownBallOwner = player
            local peer = peerCosmetics[tostring(player.UserId)]
            if peer and peer.equipped and peer.equipped.Ball then
                lastKnownBallSkin = peer.equipped.Ball
            else
                lastKnownBallSkin = nil
            end
            if player.Character then
                refreshWeldedBallsForCharacter(player, player.Character)
            end
        end
    end))
end

for _, p in ipairs(Players:GetPlayers()) do
    hookPeerPlayer(p)
end
trackConn(Players.PlayerAdded:Connect(function(p)
    hookPeerPlayer(p)
    task.delay(1.5, function()
        broadcastP2P(true)
    end)
end))

-- Track ServedByPlayer attribute changes on ReplicatedStorage
trackConn(ReplicatedStorage:GetAttributeChangedSignal("ServedByPlayer"):Connect(function()
    local servedBy = ReplicatedStorage:GetAttribute("ServedByPlayer")
    if type(servedBy) == "string" and servedBy ~= "" then
        local serverPlayer = Players:FindFirstChild(servedBy)
        if serverPlayer then
            lastKnownBallOwner = serverPlayer
            if serverPlayer == LocalPlayer then
                lastKnownBallSkin = customEquipped.Ball
                replaceLiveActiveBallSkin(customEquipped.Ball)
            else
                local peer = peerCosmetics[tostring(serverPlayer.UserId)]
                if peer and peer.equipped and peer.equipped.Ball then
                    lastKnownBallSkin = peer.equipped.Ball
                    replaceLiveActiveBallSkin(peer.equipped.Ball)
                else
                    lastKnownBallSkin = nil
                end
            end
        else
            lastKnownBallOwner = nil
            lastKnownBallSkin = nil
        end
    end
end))

trackConn(ReplicatedStorage:GetAttributeChangedSignal("RoundState"):Connect(function()
    task.defer(cleanupOrphanedBalls)
end))

trackConn(LocalPlayer:GetAttributeChangedSignal("Context_IsServing"):Connect(function()
    if LocalPlayer:GetAttribute("Context_IsServing") == true then
        lastKnownBallOwner = LocalPlayer
        lastKnownBallSkin = customEquipped.Ball
        localServeAt = os.clock()
        currentServeSkin = customEquipped.Ball
        currentServeSeq = currentServeSeq + 1
        if LocalPlayer.Character then
            refreshWeldedBallsForCharacter(LocalPlayer, LocalPlayer.Character)
        end
        broadcastP2P(true)
    end
end))

-- Hook BallService:SpawnBall & SpawnServeBall & OnBallDestroyed & GameService:Serve
if BallService then
    pcall(function()
        if BallService.OnBallDestroyed then
            trackConn(BallService.OnBallDestroyed:Connect(function()
                task.defer(cleanupOrphanedBalls)
                task.delay(0.15, cleanupOrphanedBalls)
            end))
        end
        BallService.__vblOrigSpawnBall = BallService.__vblOrigSpawnBall or BallService.SpawnBall
        local origSpawnBall = BallService.__vblOrigSpawnBall
        if type(origSpawnBall) == "function" then
            BallService.SpawnBall = function(self, ...)
                lastKnownBallOwner = LocalPlayer
                lastKnownBallSkin = customEquipped.Ball
                localServeAt = os.clock()
                currentServeSkin = customEquipped.Ball
                currentServeSeq = currentServeSeq + 1
                broadcastP2P(true)
                return origSpawnBall(self, ...)
            end
        end
        BallService.__vblOrigSpawnServeBall = BallService.__vblOrigSpawnServeBall or BallService.SpawnServeBall
        local origSpawnServeBall = BallService.__vblOrigSpawnServeBall
        if type(origSpawnServeBall) == "function" then
            BallService.SpawnServeBall = function(self, ...)
                lastKnownBallOwner = LocalPlayer
                lastKnownBallSkin = customEquipped.Ball
                localServeAt = os.clock()
                currentServeSkin = customEquipped.Ball
                currentServeSeq = currentServeSeq + 1
                broadcastP2P(true)
                return origSpawnServeBall(self, ...)
            end
        end
    end)
end

if GameService then
    pcall(function()
        GameService.__vblOrigServe = GameService.__vblOrigServe or GameService.Serve
        local origServe = GameService.__vblOrigServe
        if type(origServe) == "function" then
            GameService.Serve = function(self, ...)
                lastKnownBallOwner = LocalPlayer
                lastKnownBallSkin = customEquipped.Ball
                localServeAt = os.clock()
                currentServeSkin = customEquipped.Ball
                currentServeSeq = currentServeSeq + 1
                broadcastP2P(true)
                return origServe(self, ...)
            end
        end
    end)
end

-- Hook JerseyTool.set so whenever the game re-applies jerseys (e.g. Style roll or match start), custom P2P jerseys and real Style Name/Number are preserved
if JerseyTool and type(JerseyTool.set) == "function" then
    JerseyTool.__vblOrigSet = JerseyTool.__vblOrigSet or JerseyTool.set
    local origJerseySet = JerseyTool.__vblOrigSet
    JerseyTool.set = function(props, ...)
        local targetPlayer = nil
        local targetChar = nil
        if type(props) == "table" then
            pcall(function()
                targetPlayer = props.Player
                targetChar = props.Character
                if not targetPlayer and targetChar then
                    targetPlayer = Players:GetPlayerFromCharacter(targetChar)
                end
                if not targetPlayer and targetChar and type(targetChar.Name) == "string" then
                    local cleanCharName = targetChar.Name:gsub("_Replay$", ""):gsub("#Clone%d+$", "")
                    targetPlayer = Players:FindFirstChild(cleanCharName)
                end
                if targetChar then
                    hookCharacterForJerseySanitizer(targetPlayer, targetChar)
                end
                if not isApplyingCustomJersey then
                    if targetPlayer == LocalPlayer then
                        if customEquipped.Jersey and customEquipped.Jersey ~= "" then
                            props.Id = customEquipped.Jersey
                        end
                    elseif targetPlayer then
                        local peer = peerCosmetics[tostring(targetPlayer.UserId)]
                        if peer and peer.equipped and peer.equipped.Jersey and peer.equipped.Jersey ~= "" then
                            props.Id = peer.equipped.Jersey
                        end
                    end
                end
                local resolvedName, resolvedNumber = resolveJerseyStyleNameAndNumber(targetPlayer, targetChar, props.Name, props.Number)
                if resolvedName then
                    props.Name = resolvedName
                end
                if resolvedNumber then
                    props.Number = resolvedNumber
                end
            end)
        end
        local res = origJerseySet(props, ...)
        if targetChar then
            pcall(function()
                for _, child in ipairs(targetChar:GetChildren()) do
                    if child.Name == "JerseyBack" or child.Name == "JerseyFront" or child:IsA("Clothing") or child.Name == "_jerseyInstances" then
                        child:SetAttribute("_VBLCustomJersey", true)
                    end
                end
                sanitizeCharacterJerseyDuplicates(targetPlayer, targetChar)
            end)
        end
        return res
    end
end

-- Poll P2P messages from multi-relay ntfy servers + periodic heartbeat every 20s
do
    task.spawn(function()
        broadcastP2P(true)
        local lastHeartbeat = os.clock()
        while _G.__VolleyballUnlockAllToken == scriptRunToken do
            if os.clock() - lastHeartbeat >= 5 then
                lastHeartbeat = os.clock()
                broadcastP2P(true)
            end
            task.wait(1.0)
        end
    end)

    for idx, relayBase in ipairs(P2P_RELAYS) do
        local relayUrl = relayBase .. "/" .. P2P_TOPIC
        local pollInterval = (idx <= 2) and 1.6 or 3.2
        task.spawn(function()
            local sinceParam = "10m"
            while _G.__VolleyballUnlockAllToken == scriptRunToken do
                local isCatchUp = (sinceParam == "10m")
                local ok, rawBody = pcall(function()
                    if type(httpRequest) == "function" then
                        local r = httpRequest({
                            Url = relayUrl .. "/json?poll=1&since=" .. sinceParam,
                            Method = "GET"
                        })
                        return r and r.Body
                    else
                        return game:HttpGet(relayUrl .. "/json?poll=1&since=" .. sinceParam)
                    end
                end)
                if ok and type(rawBody) == "string" and #rawBody > 0 then
                    local nowUnix = os.time()
                    for line in rawBody:gmatch("[^\r\n]+") do
                        local okLine, env = pcall(function()
                            return HttpService:JSONDecode(line)
                        end)
                        if okLine and type(env) == "table" then
                            if env.id then
                                sinceParam = tostring(env.id)
                            end
                            if env.event == "message" and type(env.message) == "string" then
                                local okMsg, msgData = pcall(function()
                                    return HttpService:JSONDecode(env.message)
                                end)
                                if okMsg and type(msgData) == "table" then
                                    local envTime = tonumber(env.time)
                                    local isHistorical = isCatchUp and envTime and ((nowUnix - envTime) > 10) or false
                                    applyPeerData(msgData, isHistorical)
                                end
                            end
                        end
                    end
                end
                task.wait(pollInterval)
            end
        end)
    end
end

-- The server re-applies its own jersey/title on respawn and on periodic profile
-- refreshes, which silently wipes our local P2P overrides. Re-apply every 3s so
-- a peer's chosen jersey (e.g. another player's custom skin) stays visible.
task.spawn(function()
    while _G.__VolleyballUnlockAllToken == scriptRunToken do
        task.wait(3)
        for uidStr, peer in pairs(peerCosmetics) do
            local peerPlr = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
            if peerPlr and peerPlr ~= LocalPlayer and peerPlr.Character then
                if type(peer.equipped) == "table" then
                    if peer.equipped.Jersey then
                        pcall(applyJerseyToCharacter, peerPlr, peerPlr.Character, peer.equipped.Jersey)
                    end
                    if peer.equipped.Title then
                        pcall(applyTitleToPlayer, peerPlr, peer.equipped.Title)
                    end
                end
            end
        end
    end
end)

-- ============================================================================
-- 6. HOOK INVENTORYSERVICE (EQUIP, TOGGLEFAVORITE, USE, STOPEMOTES)
-- ============================================================================
if InventoryService then
    InventoryService.__vblOrigEquip = InventoryService.__vblOrigEquip or InventoryService.Equip
    InventoryService.__vblOrigToggleFavorite = InventoryService.__vblOrigToggleFavorite or InventoryService.ToggleFavorite
    InventoryService.__vblOrigUse = InventoryService.__vblOrigUse or InventoryService.Use
    InventoryService.__vblOrigStopEmotes = InventoryService.__vblOrigStopEmotes or InventoryService.StopEmotes
    local origEquip = InventoryService.__vblOrigEquip
    local origToggleFavorite = InventoryService.__vblOrigToggleFavorite
    local origUse = InventoryService.__vblOrigUse
    local origStopEmotes = InventoryService.__vblOrigStopEmotes

    InventoryService.Equip = function(self, itemId, slotIndex, ...)
        local item = Item:Get(itemId)
        if item then
            if item.Type == Item.Type.Emote then
                local slot = tonumber(slotIndex) or 1
                customEquipped.Emotes = normalizeWheelSlots(customEquipped.Emotes, 8, Item.Type.Emote, PREFERRED_DEFAULT_EMOTES, VALID_EMOTE_IDS)
                customEquipped.Emotes[slot] = itemId
            elseif item.Type == Item.Type.ChatBubble then
                local slot = tonumber(slotIndex) or 1
                customEquipped.ChatBubbles = normalizeWheelSlots(customEquipped.ChatBubbles, 12, Item.Type.ChatBubble, PREFERRED_DEFAULT_BUBBLES, VALID_CHATBUBBLE_IDS)
                customEquipped.ChatBubbles[slot] = itemId
            elseif item.Type == Item.Type.Title then
                if customEquipped.Title == itemId then
                    customEquipped.Title = ""
                else
                    customEquipped.Title = itemId
                end
            elseif item.Type == Item.Type.PlayerCard then
                if customEquipped.PlayerCard == itemId then
                    customEquipped.PlayerCard = "Classic1PlayerCard"
                else
                    customEquipped.PlayerCard = itemId
                end
            elseif UNLOCK_TYPES[item.Type] then
                local defaultId = "Classic" .. tostring(item.Type)
                if customEquipped[item.Type] == itemId and Item:Get(defaultId) then
                    customEquipped[item.Type] = defaultId
                else
                    customEquipped[item.Type] = itemId
                end
            end

            if item.Type == Item.Type.Ball then
                if lastKnownBallOwner == LocalPlayer then
                    lastKnownBallSkin = customEquipped.Ball
                    replaceLiveActiveBallSkin(customEquipped.Ball)
                end
                if LocalPlayer.Character then
                    refreshWeldedBallsForCharacter(LocalPlayer, LocalPlayer.Character)
                end
            end

            rollNextRandomCosmetics()
            pushStateToUI()
            savePreset()
            broadcastP2P(true)

            -- Only forward Equip to the server if the player genuinely owns the item AND (for slots > 4 / > 6) genuinely owns the 2x Slots Gamepass on the server.
            -- Otherwise the server rejects the Equip and fires DataService.ProfileUpdated("Equipped") with the old server table, wiping out our client-equipped Emotes!
            local canForwardToServer = (realServerInventory[itemId] and realServerInventory[itemId] > 0) and true or false
            if canForwardToServer and item.Type == Item.Type.Emote then
                local slot = tonumber(slotIndex) or 1
                if slot > 4 and not (realServerGamepasses["1966614287"] or realServerGamepasses["3710770149"]) then
                    canForwardToServer = false
                end
            elseif canForwardToServer and item.Type == Item.Type.ChatBubble then
                local slot = tonumber(slotIndex) or 1
                if slot > 6 and not (realServerGamepasses["2081834450"] or realServerGamepasses["3730641443"]) then
                    canForwardToServer = false
                end
            end

            if canForwardToServer and type(origEquip) == "function" then
                pcall(origEquip, self, itemId, slotIndex, ...)
            end
            return Promise.resolve(nil)
        end
        if type(origEquip) == "function" then
            return origEquip(self, itemId, slotIndex, ...)
        end
        return Promise.resolve(nil)
    end

    InventoryService.ToggleFavorite = function(self, itemId, ...)
        if type(itemId) == "string" and Item:Get(itemId) then
            if customFavorited[itemId] then
                customFavorited[itemId] = nil
            else
                customFavorited[itemId] = true
            end
            rollNextRandomCosmetics()
            pushStateToUI()
            savePreset()
            broadcastP2P(true)

            if realServerInventory[itemId] and realServerInventory[itemId] > 0 and type(origToggleFavorite) == "function" then
                pcall(origToggleFavorite, self, itemId, ...)
            end
            return Promise.resolve(nil)
        end
        if type(origToggleFavorite) == "function" then
            return origToggleFavorite(self, itemId, ...)
        end
        return Promise.resolve(nil)
    end

    InventoryService.Use = function(self, itemId, ...)
        local item = Item:Get(itemId)
        if item then
            if item.Type == Item.Type.Emote then
                currentEmoteId = itemId
                currentEmoteSeq = currentEmoteSeq + 1
                broadcastP2P(true)

                -- Always ensure 3D Emote props + sounds run locally:
                --   * If the player does NOT own the emote on the server, run playCustomEmoteOnPlayer immediately.
                --   * If the player DOES own the emote on the server, call origUse AND check 0.15s later if the server
                --     spawned the 3D prop on LocalPlayer.Character; if not, spawn it locally via playCustomEmoteOnPlayer!
                if realServerInventory[itemId] and realServerInventory[itemId] > 0 and type(origUse) == "function" then
                    stopCustomEmoteOnPlayer(LocalPlayer)
                    local beforeChildren = {}
                    if LocalPlayer.Character then
                        for _, ch in ipairs(LocalPlayer.Character:GetChildren()) do
                            beforeChildren[ch] = true
                        end
                    end
                    local res = origUse(self, itemId, ...)
                    task.delay(0.18, function()
                        if currentEmoteId ~= itemId or not LocalPlayer.Character then
                            return
                        end
                        local serverSpawnedProp = false
                        for _, ch in ipairs(LocalPlayer.Character:GetChildren()) do
                            if not beforeChildren[ch] then
                                serverSpawnedProp = true
                                break
                            end
                        end
                        if not serverSpawnedProp then
                            playCustomEmoteOnPlayer(LocalPlayer, itemId, true)
                        end
                    end)
                    return res
                else
                    playCustomEmoteOnPlayer(LocalPlayer, itemId, true)
                    return Promise.resolve(nil)
                end
            elseif item.Type == Item.Type.ChatBubble then
                currentBubbleId = itemId
                currentBubbleSeq = currentBubbleSeq + 1
                broadcastP2P(true)

                if realServerInventory[itemId] and realServerInventory[itemId] > 0 and type(origUse) == "function" then
                    return origUse(self, itemId, ...)
                else
                    showChatBubbleOnPlayer(LocalPlayer, itemId)
                    return Promise.resolve(nil)
                end
            end
        end
        if type(origUse) == "function" then
            return origUse(self, itemId, ...)
        end
        return Promise.resolve(nil)
    end

    InventoryService.StopEmotes = function(self, forceStopWalkable, ...)
        local activeState = activeEmoteCleanups[LocalPlayer]
        local currentItem = (activeState and activeState.item) or (currentEmoteId ~= "" and currentEmoteId ~= "__STOP__" and Item:Get(currentEmoteId)) or nil
        local isCurrentWalkable = false
        if activeState and activeState.isWalkable then
            isCurrentWalkable = true
        elseif currentItem and type(currentItem.Metadata) == "table" then
            local m = currentItem.Metadata
            local r = (m.Handler and m.Handler.Rules) or m.Rules or {}
            isCurrentWalkable = (m.IsWalkable == true)
                or (m.WalkAsset ~= nil)
                or (m.IgnoreDefaultWalkAnimation == true)
                or (r.AutoStopOnClientWhenMoving == false)
        end

        -- Note: In AnimationController:StopAllEmotes(u76), when walking starts (`BlendWalkRun`),
        -- `u76` (`forceStopWalkable`) is `nil` or `false`! Only when jumping, hitting, or explicitly
        -- cancelling is `forceStopWalkable == true`!
        -- Also ignore internal StopEmotes(true) calls triggered recursively by PlayAnimation("...Start_")!
        local isStartingEmoteAnim = (AnimationController and AnimationController._isStartingEmoteAnim == true) or false
        local shouldStopEmote = (not isStartingEmoteAnim) and ((forceStopWalkable == true) or (not isCurrentWalkable))
        if shouldStopEmote then
            stopCustomEmoteOnPlayer(LocalPlayer)
            if currentEmoteId ~= "" and currentEmoteId ~= "__STOP__" then
                currentEmoteId = "__STOP__"
                currentEmoteSeq = currentEmoteSeq + 1
                broadcastP2P(true)
            end
        end
        if type(origStopEmotes) == "function" then
            return origStopEmotes(self, forceStopWalkable, ...)
        end
        return Promise.resolve(nil)
    end
end

-- ============================================================================
-- 7. HOOK PLAYERINSPECTSERVICE (PROFILE ART, SHOWCASE CARDS, PEER PROFILE)
-- ============================================================================
if PlayerInspectService then
    PlayerInspectService.__vblOrigGetInspectData = PlayerInspectService.__vblOrigGetInspectData or PlayerInspectService.GetInspectData
    PlayerInspectService.__vblOrigFetchByPlayer = PlayerInspectService.__vblOrigFetchByPlayer or PlayerInspectService.FetchPlayerInspectResults
    PlayerInspectService.__vblOrigFetchByUserId = PlayerInspectService.__vblOrigFetchByUserId or PlayerInspectService.FetchPlayerInspectResultsByUserId
    PlayerInspectService.__vblOrigSetInspectField = PlayerInspectService.__vblOrigSetInspectField or PlayerInspectService.SetInspectField

    local origGetInspectData = PlayerInspectService.__vblOrigGetInspectData
    local origFetchByPlayer = PlayerInspectService.__vblOrigFetchByPlayer
    local origFetchByUserId = PlayerInspectService.__vblOrigFetchByUserId
    local origSetInspectField = PlayerInspectService.__vblOrigSetInspectField

    local function patchInspectResultTable(targetUserId, ok, result)
        if not ok or type(result) ~= "table" then
            return ok, result
        end
        local uid = tonumber(targetUserId) or tonumber(result.UserId) or 0
        if uid == LocalPlayer.UserId then
            if customEquipped.Title and customEquipped.Title ~= "" then
                result.Title = customEquipped.Title
            end
            if customEquipped.ProfileArt and customEquipped.ProfileArt ~= "" then
                result.Art = customEquipped.ProfileArt
            end
            if customEquipped.Jersey and customEquipped.Jersey ~= "" then
                result.Jersey = customEquipped.Jersey
            end
            result.Items = type(result.Items) == "table" and result.Items or {}
            for i = 1, 4 do
                if customShowcaseItems[i] ~= nil then
                    result.Items[i] = customShowcaseItems[i]
                end
            end
        else
            local peer = peerCosmetics[tostring(uid)]
            if peer and peer.equipped then
                if peer.equipped.Title and peer.equipped.Title ~= "" then
                    result.Title = peer.equipped.Title
                end
                if peer.equipped.ProfileArt and peer.equipped.ProfileArt ~= "" then
                    result.Art = peer.equipped.ProfileArt
                end
                if peer.equipped.Jersey and peer.equipped.Jersey ~= "" then
                    result.Jersey = peer.equipped.Jersey
                end
                if type(peer.showcaseItems) == "table" then
                    result.Items = type(result.Items) == "table" and result.Items or {}
                    for i = 1, 4 do
                        if peer.hasShowcase then
                            result.Items[i] = tostring(peer.showcaseItems[i] or "")
                        elseif type(peer.showcaseItems[i]) == "string" and peer.showcaseItems[i] ~= "" then
                            result.Items[i] = peer.showcaseItems[i]
                        end
                    end
                end
            end
        end
        -- Cross-script synergy with volleyball_hitbox.lua Visual Tab overrides (Custom Name, Level, Streak, Rank)
        local visCfg = (uid == LocalPlayer.UserId) and _G.__YDX_VBL_LocalVisual
            or (type(_G.__YDX_VBL_VisualPeers) == "table" and _G.__YDX_VBL_VisualPeers[tostring(uid)])
        if type(visCfg) == "table" then
            if visCfg.nOn and type(visCfg.n) == "string" and visCfg.n ~= "" then
                result.Username = visCfg.n
            end
            if visCfg.lOn and tonumber(visCfg.l) then
                result.Level = math.max(1, math.floor(tonumber(visCfg.l)))
            end
            if visCfg.sOn and tonumber(visCfg.s) then
                result.Streak = math.max(0, math.floor(tonumber(visCfg.s)))
            end
            if visCfg.rOn then
                local rMap = _G.__YDX_VBL_RankNameToId
                local rId = (type(rMap) == "table" and rMap[tostring(visCfg.r or "")]) or tonumber(visCfg.rId) or 17
                result.Rank = { Type = "Sixes", Rank = rId }
            end
        end
        return ok, result
    end

    if type(origGetInspectData) == "function" then
        PlayerInspectService.GetInspectData = function(self, targetUserId, ...)
            return origGetInspectData(self, targetUserId, ...):andThen(function(ok, result)
                return patchInspectResultTable(targetUserId, ok, result)
            end)
        end
    end

    if type(origFetchByPlayer) == "function" then
        PlayerInspectService.FetchPlayerInspectResults = function(self, targetPlayer, ...)
            local uid = (typeof(targetPlayer) == "Instance" and targetPlayer:IsA("Player") and targetPlayer.UserId) or tonumber(targetPlayer)
            return origFetchByPlayer(self, targetPlayer, ...):andThen(function(ok, result)
                return patchInspectResultTable(uid, ok, result)
            end)
        end
    end

    if type(origFetchByUserId) == "function" then
        PlayerInspectService.FetchPlayerInspectResultsByUserId = function(self, targetUserId, ...)
            return origFetchByUserId(self, targetUserId, ...):andThen(function(ok, result)
                return patchInspectResultTable(targetUserId, ok, result)
            end)
        end
    end

    PlayerInspectService.SetInspectField = function(self, arg1, arg2, arg3, ...)
        local fieldKind = arg1
        local index = arg2
        local value = arg3
        local isTablePayload = (type(arg1) == "table")
        if isTablePayload then
            fieldKind = arg1.Field or arg1.Kind
            index = arg1.Index
            value = arg1.Value
        end

        if (fieldKind == "Items" or fieldKind == "Item") and type(index) == "number" then
            customShowcaseItems[index] = type(value) == "string" and value or ""
            savePreset()
            broadcastP2P(true)
            if InspectState and InspectState.items then
                withNormalIdentity(function()
                    local clone = table.clone(InspectState.items() or customShowcaseItems)
                    clone[index] = customShowcaseItems[index]
                    InspectState.items(clone)
                end)
            end
            if value == nil or value == "" or (realServerInventory[value] and realServerInventory[value] > 0) then
                if type(origSetInspectField) == "function" then
                    return origSetInspectField(self, arg1, arg2, arg3, ...)
                end
            end
            return Promise.resolve(true)
        end
        if type(origSetInspectField) == "function" then
            return origSetInspectField(self, arg1, arg2, arg3, ...)
        end
        return Promise.resolve(true)
    end
end

-- ============================================================================
-- 8. RESOLVE ACTIVE BALL SKIN FOR LOCALPLAYER & P2P PEERS (LIVE & REPLAY)
-- ============================================================================
local function resolveActiveBallSkin(spawnPos)
    -- 1. Check ReplicatedStorage:GetAttribute("ServedByPlayer") first (match play)
    local servedBy = ReplicatedStorage:GetAttribute("ServedByPlayer")
    if type(servedBy) == "string" and servedBy ~= "" then
        if servedBy == LocalPlayer.Name then
            lastKnownBallOwner = LocalPlayer
            lastKnownBallSkin = customEquipped.Ball
            return customEquipped.Ball
        end
        local serverPlayer = Players:FindFirstChild(servedBy)
        if serverPlayer then
            lastKnownBallOwner = serverPlayer
            local peer = peerCosmetics[tostring(serverPlayer.UserId)]
            if peer and peer.equipped and peer.equipped.Ball then
                lastKnownBallSkin = peer.equipped.Ball
                return peer.equipped.Ball
            end
        end
        -- Another non-script player served: keep their original server ball skin!
        lastKnownBallSkin = nil
        return nil
    end

    -- 2. Check if any player currently has Context_IsServing == true
    for _, p in ipairs(Players:GetPlayers()) do
        if p:GetAttribute("Context_IsServing") == true then
            lastKnownBallOwner = p
            if p == LocalPlayer then
                lastKnownBallSkin = customEquipped.Ball
                return customEquipped.Ball
            else
                local peer = peerCosmetics[tostring(p.UserId)]
                if peer and peer.equipped and peer.equipped.Ball then
                    lastKnownBallSkin = peer.equipped.Ball
                    return peer.equipped.Ball
                end
                -- Normal non-script player is serving: keep their original ball skin!
                lastKnownBallSkin = nil
                return nil
            end
        end
    end

    -- 3. Check if LocalPlayer or a P2P peer explicitly spawned/served in the last 3 seconds
    local now = os.clock()
    if localServeAt and (now - localServeAt) < 3.0 then
        lastKnownBallOwner = LocalPlayer
        lastKnownBallSkin = customEquipped.Ball
        return customEquipped.Ball
    end
    local recentPeerSkin = nil
    local recentPeerPlayer = nil
    local recentTime = 0
    for uidStr, peer in pairs(peerCosmetics) do
        if peer.serveAt and (now - peer.serveAt) < 3.0 and peer.serveAt > recentTime then
            recentTime = peer.serveAt
            recentPeerSkin = (peer.serveSkin ~= "" and peer.serveSkin) or (peer.equipped and peer.equipped.Ball)
            recentPeerPlayer = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
        end
    end
    if recentPeerSkin then
        lastKnownBallOwner = recentPeerPlayer
        lastKnownBallSkin = recentPeerSkin
        return recentPeerSkin
    end

    -- 4. Fallback for Training / free-spawn: find the closest player among ALL players to spawnPos.
    -- Only override the ball skin if that closest player is LocalPlayer or a P2P peer!
    if typeof(spawnPos) == "Vector3" then
        local closestDist = 25
        local closestPlayer = nil
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and p.Character.PrimaryPart then
                local d = (p.Character.PrimaryPart.Position - spawnPos).Magnitude
                if d < closestDist then
                    closestDist = d
                    closestPlayer = p
                end
            end
        end
        if closestPlayer then
            lastKnownBallOwner = closestPlayer
            if closestPlayer == LocalPlayer then
                lastKnownBallSkin = customEquipped.Ball
                return customEquipped.Ball
            else
                local peer = peerCosmetics[tostring(closestPlayer.UserId)]
                if peer and peer.equipped and peer.equipped.Ball then
                    lastKnownBallSkin = peer.equipped.Ball
                    return peer.equipped.Ball
                end
            end
            lastKnownBallSkin = nil
            return nil
        end
    end

    -- If the owner is unknown or a regular player, do NOT overwrite with LocalPlayer's ball!
    return nil
end

pcall(function()
    local bm = BallModule or requireSafe(ReplicatedFirst:WaitForChild("Controllers"):WaitForChild("BallController"):WaitForChild("Ball"))
    if type(bm) == "table" and type(bm.new) == "function" then
        bm.__vblOrigNew = bm.__vblOrigNew or bm.new
        local origBallNew = bm.__vblOrigNew
        bm.new = function(ballModel, cframe, ballId, itemEntity, ...)
            pcall(function()
                local spawnPos = (typeof(cframe) == "CFrame" and cframe.Position) or nil
                local desiredSkin = resolveActiveBallSkin(spawnPos)

                if type(desiredSkin) == "string" and desiredSkin ~= "" then
                    local newItem = Item:Get(desiredSkin)
                    local template = ReplicatedStorage:FindFirstChild("Assets")
                        and ReplicatedStorage.Assets:FindFirstChild("Ball")
                        and ReplicatedStorage.Assets.Ball:FindFirstChild(desiredSkin)

                    if newItem and template and ballModel then
                        if ballModel.Name ~= desiredSkin then
                            local parent = ballModel.Parent
                            local replacement = template:Clone()
                            for _, desc in ipairs(replacement:GetDescendants()) do
                                if desc:IsA("BasePart") then
                                    desc.CastShadow = false
                                end
                            end
                            replacement:SetAttribute("_VBLSkin", desiredSkin)
                            replacement:SetAttribute("_VBLSwappedBall", true)
                            replacement.Parent = parent
                            ballModel:Destroy()
                            ballModel = replacement
                            itemEntity = newItem
                        else
                            ballModel:SetAttribute("_VBLSkin", desiredSkin)
                        end
                    end
                end
            end)
            return origBallNew(ballModel, cframe, ballId, itemEntity, ...)
        end

        if type(bm.Destroy) == "function" then
            bm.__vblOrigDestroy = bm.__vblOrigDestroy or bm.Destroy
            local origBallDestroy = bm.__vblOrigDestroy
            bm.Destroy = function(self, ...)
                local curBall = type(self) == "table" and self.Ball or nil
                local curShadow = type(self) == "table" and self.Shadow or nil
                local res = origBallDestroy(self, ...)
                if curBall and curBall.Parent then
                    pcall(function() curBall:Destroy() end)
                end
                if curShadow and curShadow.Parent then
                    pcall(function() curShadow:Destroy() end)
                end
                task.defer(cleanupOrphanedBalls)
                return res
            end
        end
    end
end)

-- Also hook Replay GhostBall.new so replays & MVP reels show the P2P synced ball skin!
pcall(function()
    local GhostBall = requireSafe(
        ReplicatedFirst:WaitForChild("Controllers")
            :WaitForChild("ReplayController")
            :WaitForChild("Stage")
            :WaitForChild("GhostBall")
    )
    if type(GhostBall) == "table" and type(GhostBall.new) == "function" then
        GhostBall.__vblOrigNew = GhostBall.__vblOrigNew or GhostBall.new
        local origGhostBallNew = GhostBall.__vblOrigNew
        GhostBall.new = function(clip, skinName, folder, ...)
            if lastKnownBallSkin and Item:Get(lastKnownBallSkin) then
                skinName = lastKnownBallSkin
            end
            return origGhostBallNew(clip, skinName, folder, ...)
        end
    end
end)

-- ============================================================================
-- 9. HOOK SCORE EFFECT (HITGROUND.PLAY IN LIVE PLAY & REPLAYS)
-- ============================================================================
-- Deterministic landing seed shared identically across all clients in the server!
-- Note: BallService.HitGround fires `p16` (exact Vector3 landing position calculated
-- by the server) to every client in the match at the exact same moment!
-- By hashing `Position` (quantized to 2-stud cells to eliminate any floating-point
-- boundary edge cases) + `scorerUserId` and using that deterministic seed for BOTH
-- LocalPlayer and P2P peers whenever `RandomFavoriteScoreEffect` is equipped, every
-- client with the same favorites list computes the EXACT same Score Effect 100% of
-- the time with ZERO network race conditions!
;(function()
local lastScoredPointByUid = {} -- [userId] = { seed = number, at = number }
local lastDisplayedFlashCardAt = {} -- [userId] = os.clock()
local lastDisplayedMvpCardAt = {} -- [userId] = os.clock()
local lastResolvedCardByUid = {} -- [userId] = { id = string, at = number, placement = string }
local triggerFallbackFlashCardForScorer = nil

local function isVec3Like(v)
    local t = typeof(v)
    return t == "Vector3" or t == "vector"
end

local function computeLandingSeed(pos, scorerUserId)
    local uid = tonumber(scorerUserId) or 0
    if isVec3Like(pos) then
        local px = pos.X or pos.x or 0
        local py = pos.Y or pos.y or 0
        local pz = pos.Z or pos.z or 0
        local qx = math.floor(px / 2 + 0.5)
        local qy = math.floor(py / 2 + 0.5)
        local qz = math.floor(pz / 2 + 0.5)
        -- Use small primes to avoid 64-bit float precision loss while mixing all axes
        local h = math.abs(qx * 73856 + qy * 19349 + qz * 83492 + (uid % 100000) * 1013)
        return h
    end
    local scoreA = tonumber(ReplicatedStorage:GetAttribute("Team1Score") or ReplicatedStorage:GetAttribute("BlueScore") or 0) or 0
    local scoreB = tonumber(ReplicatedStorage:GetAttribute("Team2Score") or ReplicatedStorage:GetAttribute("RedScore") or 0) or 0
    return math.abs((scoreA * 313 + scoreB * 997) + (uid % 100000) * 1013)
end

local function makeLandingPosKey(pos)
    if isVec3Like(pos) then
        local px = pos.X or pos.x or 0
        local py = pos.Y or pos.y or 0
        local pz = pos.Z or pos.z or 0
        return string.format(
            "%d_%d_%d",
            math.floor(px / 2 + 0.5),
            math.floor(py / 2 + 0.5),
            math.floor(pz / 2 + 0.5)
        )
    end
    return nil
end

local function resolveScorerPlayerFromProps(props)
    if type(props) ~= "table" then
        return nil
    end
    local scorerPlayer = nil
    if typeof(props.Character) == "Instance" then
        scorerPlayer = Players:GetPlayerFromCharacter(props.Character)
        if not scorerPlayer and type(props.Character.Name) == "string" then
            local cleanName = props.Character.Name:gsub("_Replay$", ""):gsub("#Clone%d+$", "")
            scorerPlayer = Players:FindFirstChild(cleanName)
        end
    end
    if not scorerPlayer and type(props.Hitter) == "string" and props.Hitter ~= "" then
        local cleanHitter = props.Hitter:gsub("_Replay$", ""):gsub("#Clone%d+$", "")
        scorerPlayer = Players:FindFirstChild(cleanHitter)
    end
    -- Only fall back to LastHitter / ServedByPlayer when IsOutOfBounds == false (in-bounds point) or ScoreEffect ~= nil,
    -- NEVER on an unforced out-of-bounds error (where IsOutOfBounds == true and Character/Hitter == nil)!
    if not scorerPlayer and (props.IsOutOfBounds == false or props.ScoreEffect ~= nil) then
        local lastHitter = ReplicatedStorage:GetAttribute("LastHitter")
        if type(lastHitter) == "string" and lastHitter ~= "" then
            local cleanLast = lastHitter:gsub("_Replay$", ""):gsub("#Clone%d+$", "")
            scorerPlayer = Players:FindFirstChild(cleanLast)
        end
        if not scorerPlayer then
            local servedBy = ReplicatedStorage:GetAttribute("ServedByPlayer")
            if type(servedBy) == "string" and servedBy ~= "" then
                scorerPlayer = Players:FindFirstChild(servedBy)
            end
        end
        if not scorerPlayer then
            scorerPlayer = lastKnownBallOwner
        end
    end
    return scorerPlayer
end

local function resolveSyncedScoreEffectForPoint(scorerPlayer, position, isReplay)
    local posKey = makeLandingPosKey(position)
    if isReplay and posKey and lastReplayPointScoreEffect[posKey] then
        return lastReplayPointScoreEffect[posKey]
    end
    if not scorerPlayer then
        return nil
    end

    local chosen = nil
    local detSeed = computeLandingSeed(position, scorerPlayer.UserId)
    if not isReplay then
        lastScoredPointByUid[scorerPlayer.UserId] = {
            seed = detSeed,
            at = os.clock()
        }
    end

    -- Favorites only, deterministic per point order so every client sees a stable pick
    -- but all favorites rotate over time (no stuck subset).
    if scorerPlayer == LocalPlayer then
        chosen = pickFavoriteScoreEffect(customFavorited, detSeed, scorerPlayer.UserId)
        nextResolvedScoreEffect = chosen
    else
        local peer = peerCosmetics[tostring(scorerPlayer.UserId)]
        if peer and type(peer.favorited) == "table" then
            chosen = pickFavoriteScoreEffect(peer.favorited, detSeed, scorerPlayer.UserId)
        end
    end

    if chosen and posKey then
        lastReplayPointScoreEffect[posKey] = chosen
    end
    return chosen
end

-- Hook ReplayController.Recorder.Effects._push & HitGround.play & GameService.PointScore
-- Strictly triggers ScoreEffect & FlashCard ONLY on real server-confirmed points (never on non-point spikes, lobby/practice hits, or own-side errors!)
local lastLandingRecPayload = nil
local lastLandingRecAt = 0
local pendingUnownedPointHit = nil
local lastPointScoreEvent = { teamIdx = nil, at = -999, consumed = true }
local playDeferredPointScoreEffect = nil

local function getPlayerMatchTeamIndex(plr)
    if not plr or not plr.Team then
        return nil
    end
    return plr.Team:GetAttribute("Index")
end

pcall(function()
    local RecorderEffects = requireSafe(
        ReplicatedFirst:WaitForChild("Controllers")
            :WaitForChild("ReplayController")
            :WaitForChild("Recorder")
            :WaitForChild("Effects")
    )
    if type(RecorderEffects) == "table" and type(RecorderEffects._push) == "function" then
        RecorderEffects.__vblOrigPush = RecorderEffects.__vblOrigPush or RecorderEffects._push
        local origRecorderPush = RecorderEffects.__vblOrigPush
        RecorderEffects._push = function(kind, payload, ...)
            if kind == "Landing" and type(payload) == "table" then
                pcall(function()
                    lastLandingRecPayload = payload
                    lastLandingRecAt = os.clock()
                    -- Only override immediately if the server already marked payload.ScoreEffect (100% real point!)
                    if type(payload.ScoreEffect) == "string" and payload.ScoreEffect ~= "" then
                        local scorerPlayer = resolveScorerPlayerFromProps(payload)
                        if scorerPlayer then
                            if not payload.Hitter or payload.Hitter == "" then
                                payload.Hitter = scorerPlayer.Name
                            end
                            local chosen = resolveSyncedScoreEffectForPoint(scorerPlayer, payload.Position, false)
                            if chosen then
                                payload.ScoreEffect = chosen
                            end
                        end
                    end
                end)
            end
            return origRecorderPush(kind, payload, ...)
        end
    end
end)

pcall(function()
    local HitGround = requireSafe(
        ReplicatedFirst:WaitForChild("Controllers")
            :WaitForChild("GameController")
            :WaitForChild("Effects")
            :WaitForChild("Registry")
            :WaitForChild("HitGround")
    )
    if type(HitGround) == "table" and type(HitGround.play) == "function" then
        HitGround.__vblOrigPlay = HitGround.__vblOrigPlay or HitGround.play
        local origHitGroundPlay = HitGround.__vblOrigPlay

        playDeferredPointScoreEffect = function(entry)
            if not entry or entry.fired then
                return
            end
            entry.fired = true
            local scorerPlayer = entry.scorer
            if not scorerPlayer or not scorerPlayer.Parent then
                return
            end
            local chosen = resolveSyncedScoreEffectForPoint(scorerPlayer, entry.pos, false)
            if entry.recPayload and (os.clock() - entry.recAt) <= 0.5 then
                if not entry.recPayload.Hitter or entry.recPayload.Hitter == "" then
                    entry.recPayload.Hitter = scorerPlayer.Name
                end
                if chosen then
                    entry.recPayload.ScoreEffect = chosen
                end
            end
            if chosen then
                -- Pass IsOutOfBounds = nil so HitGround.play runs only Sound + PlayScoreEffect without duplicating HitIndicator!
                local okPlay, extraClear = pcall(origHitGroundPlay, {
                    Position = entry.pos,
                    ScoreEffect = chosen,
                    Character = entry.char or scorerPlayer.Character,
                    IsReplay = false,
                    IsOutOfBounds = nil
                })
                if okPlay and type(extraClear) == "function" then
                    local prevClear = HitGround._clearLive
                    HitGround._clearLive = function()
                        if type(prevClear) == "function" then
                            pcall(prevClear)
                        end
                        pcall(extraClear)
                    end
                end
            end
            if type(triggerFallbackFlashCardForScorer) == "function" then
                triggerFallbackFlashCardForScorer(scorerPlayer)
            end
        end

        HitGround.play = function(props, ...)
            if type(props) == "table" then
                pcall(function()
                    local now = os.clock()
                    if props.IsReplay == true then
                        -- In Replay, only apply ScoreEffect if server set one OR if this landing position was confirmed as a real point!
                        local scorerPlayer = resolveScorerPlayerFromProps(props)
                        local posKey = makeLandingPosKey(props.Position)
                        if (type(props.ScoreEffect) == "string" and props.ScoreEffect ~= "") or (posKey and lastReplayPointScoreEffect[posKey]) then
                            local chosen = resolveSyncedScoreEffectForPoint(scorerPlayer, props.Position, true)
                            if chosen then
                                props.ScoreEffect = chosen
                                if not props.Character and scorerPlayer and scorerPlayer.Character then
                                    props.Character = scorerPlayer.Character
                                end
                            end
                        end
                        return
                    end

                    -- Case A: Server explicitly sent props.ScoreEffect -> 100% confirmed scored point!
                    if type(props.ScoreEffect) == "string" and props.ScoreEffect ~= "" then
                        pendingUnownedPointHit = nil
                        lastPointScoreEvent.consumed = true
                        local scorerPlayer = resolveScorerPlayerFromProps(props)
                        if scorerPlayer then
                            local chosen = resolveSyncedScoreEffectForPoint(scorerPlayer, props.Position, false)
                            if chosen then
                                props.ScoreEffect = chosen
                                if not props.Character and scorerPlayer.Character then
                                    props.Character = scorerPlayer.Character
                                end
                            end
                            if type(triggerFallbackFlashCardForScorer) == "function" then
                                triggerFallbackFlashCardForScorer(scorerPlayer)
                            end
                        end
                        return
                    end

                    -- Case B: no ScoreEffect in props. ONLY play a point VFX when
                    -- the server's GameService.PointScore confirms this scorer's
                    -- team. Out-of-bounds / errors never get a point effect.
                    local scorerPlayer = resolveScorerPlayerFromProps(props)
                    local scorerTeamIdx = getPlayerMatchTeamIndex(scorerPlayer)
                    local pointConfirmed = (not lastPointScoreEvent.consumed)
                        and (now - lastPointScoreEvent.at) <= 0.15
                        and lastPointScoreEvent.teamIdx == scorerTeamIdx

                    if props.IsOutOfBounds == true then
                        -- Genuine miss: banner shows "hit the ball out of bounds".
                        pendingUnownedPointHit = nil
                    elseif scorerPlayer and scorerTeamIdx ~= nil and pointConfirmed then
                        lastPointScoreEvent.consumed = true
                        pendingUnownedPointHit = nil
                        local chosen = resolveSyncedScoreEffectForPoint(scorerPlayer, props.Position, false)
                        if chosen then
                            props.ScoreEffect = chosen
                            if not props.Character and scorerPlayer.Character then
                                props.Character = scorerPlayer.Character
                            end
                            if lastLandingRecPayload and (now - lastLandingRecAt) <= 0.25 then
                                lastLandingRecPayload.Hitter = scorerPlayer.Name
                                lastLandingRecPayload.ScoreEffect = chosen
                            end
                        end
                        if type(triggerFallbackFlashCardForScorer) == "function" then
                            triggerFallbackFlashCardForScorer(scorerPlayer)
                        end
                    elseif scorerPlayer and scorerTeamIdx ~= nil then
                        -- Wait up to 0.18s for PointScore. playDeferredPointScoreEffect
                        -- only fires if winningTeamIdx == this scorer's team.
                        pendingUnownedPointHit = {
                            pos = props.Position,
                            scorer = scorerPlayer,
                            char = props.Character,
                            teamIdx = scorerTeamIdx,
                            recPayload = (now - lastLandingRecAt) <= 0.25 and lastLandingRecPayload or nil,
                            recAt = lastLandingRecAt,
                            at = now,
                            fired = false
                        }
                    end
                end)
            end
            return origHitGroundPlay(props, ...)
        end
    end
end)

-- Listen to authoritative GameService.PointScore(winningTeamIndex) from server
if GameService and GameService.PointScore then
    pcall(function()
        trackConn(GameService.PointScore:Connect(function(winningTeamIdx)
            local now = os.clock()
            if pendingUnownedPointHit and not pendingUnownedPointHit.fired and (now - pendingUnownedPointHit.at) <= 0.20 then
                if pendingUnownedPointHit.teamIdx == winningTeamIdx and type(playDeferredPointScoreEffect) == "function" then
                    lastPointScoreEvent = { teamIdx = winningTeamIdx, at = now, consumed = true }
                    local hitEntry = pendingUnownedPointHit
                    pendingUnownedPointHit = nil
                    playDeferredPointScoreEffect(hitEntry)
                    return
                else
                    -- Point went to the OTHER team (own-side spike or unforced out-of-bounds error) -> discard!
                    pendingUnownedPointHit = nil
                end
            end
            lastPointScoreEvent = { teamIdx = winningTeamIdx, at = now, consumed = false }
        end))
    end)
end

-- ============================================================================
-- 10. HOOK PLAYER CARD FLASHCARD & WIN CUTSCENE (LOCAL & P2P MVP)
-- ============================================================================
local function hasCustomPlayerCardConfigured(player)
    if not player then
        return false
    end
    if player == LocalPlayer then
        return type(customEquipped.PlayerCard) == "string" and customEquipped.PlayerCard ~= ""
    end
    local peer = peerCosmetics[tostring(player.UserId)]
    return (peer and peer.equipped and type(peer.equipped.PlayerCard) == "string" and peer.equipped.PlayerCard ~= "") or false
end

local function resolveStatValueForCard(player, cardItem, rawSingleStat)
    if type(rawSingleStat) == "number" and rawSingleStat > 0 then
        return rawSingleStat
    end
    if type(rawSingleStat) == "table" and type(rawSingleStat.Value) == "number" and rawSingleStat.Value > 0 then
        return rawSingleStat.Value
    end
    if not player or type(cardItem) ~= "table" or type(cardItem.Metadata) ~= "table" then
        return type(rawSingleStat) == "number" and rawSingleStat or 0
    end
    local statName = tostring(cardItem.Metadata.Stat or "")
    if statName == "" then
        return 0
    end
    local attrCandidates = {
        "Statistics_" .. statName,
        "Statistics_" .. statName:gsub("%s+", ""),
        "User_" .. statName,
    }
    if statName == "Points" or statName == "Score" then
        table.insert(attrCandidates, 1, "Statistics_Score")
    elseif statName == "Win Streak" or statName == "Streak" or statName == "Winstreak" then
        table.insert(attrCandidates, 1, "User_Streak")
    end
    for _, attr in ipairs(attrCandidates) do
        local v = tonumber(player:GetAttribute(attr))
        if v and v > 0 then
            return v
        end
    end
    local fallbackScore = tonumber(player:GetAttribute("Statistics_Score"))
    if fallbackScore and fallbackScore > 0 then
        return fallbackScore
    end
    return type(rawSingleStat) == "number" and rawSingleStat or 0
end

-- 100% Server-Replicated Deterministic Seed (ZERO local counters or client-history drift!)
local function computeFlashCardSeed(dataContext, player)
    local uid = (player and tonumber(player.UserId)) or 0
    local placementId = (type(dataContext) == "table" and tostring(dataContext.PlacementId or "ScoredPoint")) or "ScoredPoint"
    if placementId ~= "MvpWinner" then
        local recentPt = lastScoredPointByUid[uid]
        if recentPt and (os.clock() - recentPt.at) < 3.5 then
            return math.abs(recentPt.seed * 7 + 1013)
        end
    end
    local scoreA = tonumber(ReplicatedStorage:GetAttribute("Team1Score") or ReplicatedStorage:GetAttribute("BlueScore") or 0) or 0
    local scoreB = tonumber(ReplicatedStorage:GetAttribute("Team2Score") or ReplicatedStorage:GetAttribute("RedScore") or 0) or 0
    local pScore = (player and tonumber(player:GetAttribute("Statistics_Score"))) or 0
    local pSpikes = (player and tonumber(player:GetAttribute("Statistics_Spikes"))) or 0
    local pBlocks = (player and tonumber(player:GetAttribute("Statistics_Blocks"))) or 0
    local pSets = (player and tonumber(player:GetAttribute("Statistics_Sets"))) or 0
    local mvpSalt = (placementId == "MvpWinner") and 7919 or 0

    return math.abs(
        scoreA * 733
        + scoreB * 1453
        + pScore * 997
        + pSpikes * 313
        + pBlocks * 521
        + pSets * 617
        + mvpSalt
        + (uid % 100000) * 131
    )
end

local function resolveDesiredPlayerCardForPlayer(player, dataContext)
    if not player then
        return nil
    end
    local placementId = (type(dataContext) == "table" and tostring(dataContext.PlacementId or "ScoredPoint")) or "ScoredPoint"
    local now = os.clock()
    local cached = lastResolvedCardByUid[player.UserId]
    if cached and cached.placement == placementId and (now - cached.at) < 0.40 then
        return cached.id
    end

    local detSeed = computeFlashCardSeed(dataContext, player)
    local chosen = nil
    if player == LocalPlayer then
        chosen = pickResolvedPlayerCard(customEquipped.PlayerCard, customFavorited, detSeed)
        nextResolvedPlayerCard = chosen
    else
        local peer = peerCosmetics[tostring(player.UserId)]
        if peer and peer.equipped and peer.equipped.PlayerCard then
            if peer.equipped.PlayerCard == "RandomFavoritePlayerCard" then
                local hasFavs = false
                if type(peer.favorited) == "table" then
                    for _, v in pairs(peer.favorited) do
                        if v then
                            hasFavs = true
                            break
                        end
                    end
                end
                if hasFavs then
                    chosen = pickResolvedPlayerCard("RandomFavoritePlayerCard", peer.favorited, detSeed)
                elseif peer.resolved and type(peer.resolved.PlayerCard) == "string" and Item:Get(peer.resolved.PlayerCard) then
                    chosen = peer.resolved.PlayerCard
                else
                    chosen = pickResolvedPlayerCard("RandomFavoritePlayerCard", customFavorited, detSeed)
                end
            else
                chosen = pickResolvedPlayerCard(peer.equipped.PlayerCard, peer.favorited, detSeed)
            end
        end
    end

    if chosen and Item:Get(chosen) then
        lastResolvedCardByUid[player.UserId] = {
            id = chosen,
            at = now,
            placement = placementId
        }
        return chosen
    end
    return nil
end

if PlayerCardController and type(PlayerCardController.DisplayFlashCard) == "function" then
    PlayerCardController.__vblOrigDisplayFlashCard = PlayerCardController.__vblOrigDisplayFlashCard or PlayerCardController.DisplayFlashCard
    local origDisplayFlashCard = PlayerCardController.__vblOrigDisplayFlashCard
    PlayerCardController.DisplayFlashCard = function(self, data, ...)
        if type(data) == "table" and data.Player then
            pcall(function()
                data.Context = type(data.Context) == "table" and data.Context or { PlacementId = "ScoredPoint" }
                local placementId = tostring(data.Context.PlacementId or "ScoredPoint")
                local now = os.clock()
                -- Deduplicate if server OnFlashCard and fallback trigger overlap within 0.45s
                if placementId == "MvpWinner" then
                    lastDisplayedMvpCardAt[data.Player.UserId] = now
                else
                    lastDisplayedFlashCardAt[data.Player.UserId] = now
                end
                local chosen = resolveDesiredPlayerCardForPlayer(data.Player, data.Context)
                local chosenItem = chosen and Item:Get(chosen) or nil
                if chosenItem then
                    data.PlayerCardItemId = chosen
                    data._vblResolvedCardId = chosen
                    data.Context.SingleStat = resolveStatValueForCard(data.Player, chosenItem, data.Context.SingleStat)
                end
            end)
        end
        return origDisplayFlashCard(self, data, ...)
    end
end

-- Auto-trigger FlashCard when LocalPlayer or a P2P peer scores WITHOUT owning a card on the server (or in Beginner servers!)
triggerFallbackFlashCardForScorer = function(scorerPlayer)
    if not scorerPlayer or not PlayerCardController or type(PlayerCardController.DisplayFlashCard) ~= "function" then
        return
    end
    if not hasCustomPlayerCardConfigured(scorerPlayer) then
        return
    end
    local uid = scorerPlayer.UserId
    task.delay(0.22, function()
        if _G.__VolleyballUnlockAllToken ~= scriptRunToken then
            return
        end
        if not scorerPlayer or not scorerPlayer.Parent then
            return
        end
        if (os.clock() - (lastDisplayedFlashCardAt[uid] or 0)) <= 0.50 then
            return
        end
        local ctx = { PlacementId = "ScoredPoint" }
        local chosen = resolveDesiredPlayerCardForPlayer(scorerPlayer, ctx)
        local chosenItem = chosen and Item:Get(chosen) or nil
        if chosenItem then
            ctx.SingleStat = resolveStatValueForCard(scorerPlayer, chosenItem, nil)
            pcall(withNormalIdentity, PlayerCardController.DisplayFlashCard, PlayerCardController, {
                Player = scorerPlayer,
                PlayerCardItemId = chosen,
                Context = ctx
            })
        end
    end)
end

-- Enable OnFlashCard in Beginner servers (where game's ListenToFlashCard returns early at line 93!)
pcall(function()
    local placeCfgMod = ReplicatedStorage:FindFirstChild("Configuration") and ReplicatedStorage.Configuration:FindFirstChild("Place")
    local placeInfo = placeCfgMod and requireSafe(placeCfgMod)() or nil
    if type(placeInfo) == "table" and placeInfo.Current == placeInfo.Beginner and Knit and type(Knit.GetService) == "function" then
        local okPCS, pcSvc = pcall(withNormalIdentity, Knit.GetService, "PlayerCardService")
        if okPCS and pcSvc and pcSvc.OnFlashCard and PlayerCardController and type(PlayerCardController.DisplayFlashCard) == "function" then
            trackConn(pcSvc.OnFlashCard:Connect(function(payload)
                pcall(withNormalIdentity, PlayerCardController.DisplayFlashCard, PlayerCardController, payload)
            end))
        end
    end
end)

-- Also hook PlayerCardController.PlayerCard.frame & playerDisplayFromPlayer directly
pcall(function()
    local pcModInstance = ReplicatedFirst:WaitForChild("Controllers", 5)
        and ReplicatedFirst.Controllers:WaitForChild("PlayerCardController", 5)
        and ReplicatedFirst.Controllers.PlayerCardController:WaitForChild("PlayerCard", 5)
    local PlayerCardHelper = pcModInstance and requireSafe(pcModInstance) or nil
    if type(PlayerCardHelper) == "table" then
        if type(PlayerCardHelper.playerDisplayFromPlayer) == "function" then
            PlayerCardHelper.__vblOrigPlayerDisplay = PlayerCardHelper.__vblOrigPlayerDisplay or PlayerCardHelper.playerDisplayFromPlayer
            local origDispFn = PlayerCardHelper.__vblOrigPlayerDisplay
            PlayerCardHelper.playerDisplayFromPlayer = function(plr, ...)
                local disp = origDispFn(plr, ...)
                if type(disp) == "table" and typeof(plr) == "Instance" and plr:IsA("Player") then
                    local visCfg = (plr == LocalPlayer) and _G.__YDX_VBL_LocalVisual
                        or (type(_G.__YDX_VBL_VisualPeers) == "table" and _G.__YDX_VBL_VisualPeers[tostring(plr.UserId)])
                    if type(visCfg) == "table" and visCfg.nOn and type(visCfg.n) == "string" and visCfg.n ~= "" then
                        disp.Name = visCfg.n
                    end
                end
                return disp
            end
        end

        if type(PlayerCardHelper.frame) == "function" then
            PlayerCardHelper.__vblOrigFrame = PlayerCardHelper.__vblOrigFrame or PlayerCardHelper.frame
            local origFrame = PlayerCardHelper.__vblOrigFrame
            PlayerCardHelper.frame = function(props, ...)
                if type(props) == "table" and type(props.DisplayData) == "table" and type(props.DisplayData.Player) == "table" then
                    pcall(function()
                        -- Skip overriding if this is the "Card Obtained" toast (which has Team == nil and Stat == nil)
                        local isObtainedToast = (props.DisplayData.Team == nil and props.DisplayData.Stat == nil and props.DisplayData.Custom == nil)
                        local playerName = props.DisplayData.Player.Name
                        local targetPlayer = (type(playerName) == "string" and Players:FindFirstChild(playerName)) or nil
                        if not targetPlayer and type(_G.__YDX_VBL_VisualPeers) == "table" then
                            for uidStr, pv in pairs(_G.__YDX_VBL_VisualPeers) do
                                if type(pv) == "table" and pv.nOn and pv.n == playerName then
                                    targetPlayer = Players:GetPlayerByUserId(tonumber(uidStr) or 0)
                                    break
                                end
                            end
                        end
                        if not targetPlayer and type(_G.__YDX_VBL_LocalVisual) == "table" and _G.__YDX_VBL_LocalVisual.nOn and _G.__YDX_VBL_LocalVisual.n == playerName then
                            targetPlayer = LocalPlayer
                        end
                        if targetPlayer and not isObtainedToast then
                            -- Reuse cached resolution from DisplayFlashCard (prevents double-rolling for both LocalPlayer & P2P peers!)
                            local cached = lastResolvedCardByUid[targetPlayer.UserId]
                            local chosenId = (cached and (os.clock() - cached.at) < 0.45 and cached.id)
                                or resolveDesiredPlayerCardForPlayer(targetPlayer, { PlacementId = "ScoredPoint", SingleStat = props.DisplayData.Stat })
                            local newItem = chosenId and Item:Get(chosenId) or nil
                            if newItem then
                                props.Item = newItem
                                if type(PlayerCardHelper.statDisplayFromItem) == "function" then
                                    local statVal = resolveStatValueForCard(targetPlayer, newItem, props.DisplayData.Stat)
                                    props.DisplayData.Stat = PlayerCardHelper.statDisplayFromItem(newItem, statVal)
                                end
                            end
                        end
                    end)
                end
                return origFrame(props, ...)
            end
        end
    end
end)

pcall(function()
    local WinCutscene = requireSafe(
        ReplicatedFirst:WaitForChild("Controllers")
            :WaitForChild("GameController")
            :WaitForChild("Components")
            :WaitForChild("Screens")
            :WaitForChild("WinCutscene")
    )
    if type(WinCutscene) == "table" and type(WinCutscene.play) == "function" then
        WinCutscene.__vblOrigPlay = WinCutscene.__vblOrigPlay or WinCutscene.play
        local origWinPlay = WinCutscene.__vblOrigPlay
        WinCutscene.play = function(data, callback, ...)
            if type(data) == "table" then
                pcall(function()
                    local mvpPlayer = type(data.Cutscene) == "table" and data.Cutscene[1] or nil
                    if mvpPlayer == LocalPlayer then
                        if customEquipped.WinScreen and customEquipped.WinScreen ~= "" and Item:Get(customEquipped.WinScreen) then
                            data.CutsceneId = customEquipped.WinScreen
                        end
                    elseif typeof(mvpPlayer) == "Instance" and mvpPlayer:IsA("Player") then
                        local peer = peerCosmetics[tostring(mvpPlayer.UserId)]
                        if peer and peer.equipped and peer.equipped.WinScreen and Item:Get(peer.equipped.WinScreen) then
                            data.CutsceneId = peer.equipped.WinScreen
                        end
                    end

                    -- Also ensure MVP's P2P Custom Name & MvpWinner PlayerCard display even if MVP owns no server card!
                    if typeof(mvpPlayer) == "Instance" and mvpPlayer:IsA("Player") then
                        if type(data.WinScreen) == "table" then
                            local visCfg = (mvpPlayer == LocalPlayer) and _G.__YDX_VBL_LocalVisual
                                or (type(_G.__YDX_VBL_VisualPeers) == "table" and _G.__YDX_VBL_VisualPeers[tostring(mvpPlayer.UserId)])
                            if type(visCfg) == "table" and visCfg.nOn and type(visCfg.n) == "string" and visCfg.n ~= "" then
                                if type(data.WinScreen.MvpName) == "string" then data.WinScreen.MvpName = visCfg.n end
                                if type(data.WinScreen.Name) == "string" then data.WinScreen.Name = visCfg.n end
                            end
                        end

                        if hasCustomPlayerCardConfigured(mvpPlayer) and PlayerCardController and type(PlayerCardController.DisplayFlashCard) == "function" then
                            local mvpUid = mvpPlayer.UserId
                            task.delay(0.35, function()
                                if _G.__VolleyballUnlockAllToken ~= scriptRunToken then
                                    return
                                end
                                if (os.clock() - (lastDisplayedMvpCardAt[mvpUid] or 0)) <= 1.5 then
                                    return
                                end
                                local ctx = { PlacementId = "MvpWinner" }
                                local chosenMvpCard = resolveDesiredPlayerCardForPlayer(mvpPlayer, ctx)
                                local chosenItem = chosenMvpCard and Item:Get(chosenMvpCard) or nil
                                if chosenItem then
                                    ctx.SingleStat = resolveStatValueForCard(mvpPlayer, chosenItem, nil)
                                    pcall(withNormalIdentity, PlayerCardController.DisplayFlashCard, PlayerCardController, {
                                        Player = mvpPlayer,
                                        PlayerCardItemId = chosenMvpCard,
                                        Context = ctx
                                    })
                                end
                            end)
                        end
                    end
                end)
            end
            return origWinPlay(data, callback, ...)
        end
    end
end)
end)()

-- ============================================================================
-- 11. FREE SKIP SPIN GAMEPASS + LIVE SPIN SPOILER PREVIEW (STYLES & ABILITIES)
-- ============================================================================
;(function()
    local TweenService = game:GetService("TweenService")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local fastSkipTweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local AbilityContent = nil
    pcall(function()
        AbilityContent = requireSafe(Content:WaitForChild("Ability", 5))
    end)
    local RarityConfig = nil
    pcall(function()
        RarityConfig = requireSafe(ReplicatedStorage:WaitForChild("Configuration", 5):WaitForChild("Rarity", 5))
    end)
    local StylesScreenState = nil
    pcall(function()
        StylesScreenState = requireSafe(ReplicatedFirst:WaitForChild("UI", 5):WaitForChild("Screens", 5):WaitForChild("Styles", 5):WaitForChild("State", 5))
    end)
    local AbilitiesScreenState = nil
    pcall(function()
        local screens = ReplicatedFirst:WaitForChild("UI", 5):WaitForChild("Screens", 5)
        local abFolder = screens:FindFirstChild("Abilities") or screens:FindFirstChild("Ability")
        if abFolder and abFolder:FindFirstChild("State") then
            AbilitiesScreenState = requireSafe(abFolder.State)
        end
    end)

    -- Create sleek bottom-right toast stack in PlayerGui (only creates its own ScreenGui, never touches other GUIs!)
    local playerGui = LocalPlayer:WaitForChild("PlayerGui", 5)
    local toastContainers = {}

    if playerGui then
        pcall(function()
            local sg = Instance.new("ScreenGui")
            sg.Name = "YDX_VBL_SpinPreviewGui"
            sg.ResetOnSpawn = false
            sg.IgnoreGuiInset = true
            sg.DisplayOrder = 999999
            sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            sg.Parent = playerGui

            local stack = Instance.new("Frame")
            stack.Name = "ToastStack"
            stack.AnchorPoint = Vector2.new(1, 1)
            stack.Size = UDim2.new(0, 275, 0, 320)
            stack.Position = UDim2.new(1, -22, 1, -24)
            stack.BackgroundTransparency = 1
            stack.BorderSizePixel = 0
            stack.ZIndex = 100
            stack.Parent = sg

            local layout = Instance.new("UIListLayout")
            layout.SortOrder = Enum.SortOrder.LayoutOrder
            layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
            layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
            layout.Padding = UDim.new(0, 10)
            layout.Parent = stack

            table.insert(toastContainers, {
                Gui = sg,
                Stack = stack
            })
        end)
    end

    local lastShownRollRef = { Style = nil, Ability = nil }
    local lastShownRollAt = { Style = 0, Ability = 0 }
    local toastOrderCounter = 0

    local function resolveSpinItemDetails(kind, itemId)
        local displayName = tostring(itemId or "?")
        local rarityName = "UNKNOWN"
        local rarityColor = Color3.fromRGB(165, 170, 185)

        pcall(function()
            withNormalIdentity(function()
                local lib = (kind == "Ability") and AbilityContent or StyleContent
                local data = lib and type(lib.Get) == "function" and lib:Get(itemId) or nil
                if not data and StyleContent and type(StyleContent.Get) == "function" then
                    data = StyleContent:Get(itemId)
                    lib = StyleContent
                end
                if not data and AbilityContent and type(AbilityContent.Get) == "function" then
                    data = AbilityContent:Get(itemId)
                    lib = AbilityContent
                end
                if type(data) == "table" then
                    if data.DisplayName then
                        displayName = tostring(data.DisplayName)
                    end
                    local rId = data.Rarity
                    if rId then
                        local rInfo = (lib and lib.Rarity and lib.Rarity.Data and lib.Rarity.Data[rId])
                            or (RarityConfig and RarityConfig.Data and RarityConfig.Data[rId])
                        if type(rInfo) == "table" then
                            if rInfo.Name then
                                rarityName = tostring(rInfo.Name):upper()
                            end
                            if typeof(rInfo.Color) == "Color3" then
                                rarityColor = rInfo.Color
                            end
                        end
                    end
                end
            end)
        end)

        return displayName, rarityName, rarityColor
    end

    local function spawnBottomRightToast(titleText, subText, accentColor, duration)
        toastOrderCounter = toastOrderCounter + 1
        local order = toastOrderCounter
        local life = duration or 5.0

        for _, container in ipairs(toastContainers) do
            pcall(function()
                local stack = container.Stack
                if not (stack and stack.Parent) then return end

                -- Keep at most 3 toasts visible at once
                local children = {}
                for _, ch in ipairs(stack:GetChildren()) do
                    if ch:IsA("Frame") then
                        table.insert(children, ch)
                    end
                end
                if #children >= 3 then
                    table.sort(children, function(a, b) return a.LayoutOrder < b.LayoutOrder end)
                    pcall(function() children[1]:Destroy() end)
                end

                local holder = Instance.new("Frame")
                holder.Name = "Toast_" .. tostring(order)
                holder.LayoutOrder = order
                holder.Size = UDim2.new(0, 265, 0, 58)
                holder.BackgroundTransparency = 1
                holder.BorderSizePixel = 0
                holder.ZIndex = 101
                holder.Parent = stack

                local card = Instance.new("Frame")
                card.Name = "Card"
                card.Size = UDim2.new(1, 0, 1, 0)
                card.Position = UDim2.new(0, 50, 0, 0)
                card.BackgroundColor3 = Color3.fromRGB(16, 17, 23)
                card.BackgroundTransparency = 0.05
                card.BorderSizePixel = 0
                card.ClipsDescendants = true
                card.ZIndex = 102
                card.Parent = holder

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 12)
                corner.Parent = card

                local stroke = Instance.new("UIStroke")
                stroke.Color = Color3.fromRGB(36, 38, 48)
                stroke.Thickness = 1
                stroke.Transparency = 0.25
                stroke.Parent = card

                -- Subtle progress / timer fill background matching the screenshot's two-tone dark progress look
                local progressBg = Instance.new("Frame")
                progressBg.Name = "ProgressFill"
                progressBg.Size = UDim2.new(1, 0, 1, 0)
                progressBg.Position = UDim2.new(0, 0, 0, 0)
                progressBg.BackgroundColor3 = Color3.fromRGB(25, 27, 36)
                progressBg.BackgroundTransparency = 0.15
                progressBg.BorderSizePixel = 0
                progressBg.ZIndex = 102
                progressBg.Parent = card

                local pCorner = Instance.new("UICorner")
                pCorner.CornerRadius = UDim.new(0, 12)
                pCorner.Parent = progressBg

                local titleLbl = Instance.new("TextLabel")
                titleLbl.Size = UDim2.new(1, -48, 0, 22)
                titleLbl.Position = UDim2.new(0, 16, 0, 9)
                titleLbl.BackgroundTransparency = 1
                titleLbl.Font = Enum.Font.GothamMedium
                titleLbl.Text = tostring(titleText)
                titleLbl.TextColor3 = Color3.fromRGB(245, 247, 252)
                titleLbl.TextSize = 15
                titleLbl.TextXAlignment = Enum.TextXAlignment.Left
                titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
                titleLbl.ZIndex = 104
                titleLbl.Parent = card

                local subLbl = Instance.new("TextLabel")
                subLbl.Size = UDim2.new(1, -48, 0, 18)
                subLbl.Position = UDim2.new(0, 16, 0, 31)
                subLbl.BackgroundTransparency = 1
                subLbl.Font = Enum.Font.GothamMedium
                subLbl.Text = tostring(subText)
                subLbl.TextColor3 = accentColor or Color3.fromRGB(150, 156, 170)
                subLbl.TextSize = 12
                subLbl.TextXAlignment = Enum.TextXAlignment.Left
                subLbl.TextTruncate = Enum.TextTruncate.AtEnd
                subLbl.ZIndex = 104
                subLbl.Parent = card

                local closeBtn = Instance.new("TextButton")
                closeBtn.Name = "CloseBtn"
                closeBtn.Size = UDim2.new(0, 26, 0, 26)
                closeBtn.Position = UDim2.new(1, -34, 0, 8)
                closeBtn.BackgroundTransparency = 1
                closeBtn.Font = Enum.Font.GothamMedium
                closeBtn.Text = "x"
                closeBtn.TextColor3 = Color3.fromRGB(150, 155, 168)
                closeBtn.TextSize = 15
                closeBtn.ZIndex = 105
                closeBtn.Parent = card

                local dismissed = false
                local function dismissToast()
                    if dismissed then return end
                    dismissed = true
                    pcall(function()
                        TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                            Position = UDim2.new(0, 60, 0, 0),
                            BackgroundTransparency = 1
                        }):Play()
                        TweenService:Create(titleLbl, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                        TweenService:Create(subLbl, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                        TweenService:Create(closeBtn, TweenInfo.new(0.18), { TextTransparency = 1 }):Play()
                        TweenService:Create(progressBg, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
                        TweenService:Create(stroke, TweenInfo.new(0.18), { Transparency = 1 }):Play()
                    end)
                    task.delay(0.22, function()
                        pcall(function()
                            if holder and holder.Parent then
                                holder:Destroy()
                            end
                        end)
                    end)
                end

                closeBtn.MouseButton1Click:Connect(dismissToast)

                -- Slide-in animation + smooth progress bar drain from right to left (exact style from screenshot!)
                TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                    Position = UDim2.new(0, 0, 0, 0)
                }):Play()

                TweenService:Create(progressBg, TweenInfo.new(life, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(0, 0, 1, 0)
                }):Play()

                task.delay(life, dismissToast)
            end)
        end
    end

    local function showSpinSpoiler(kind, finalId, isLucky, refObj)
        if type(finalId) ~= "string" or finalId == "" then
            return
        end
        local now = os.clock()
        if refObj ~= nil and lastShownRollRef[kind] == refObj then
            return
        end
        if (now - (lastShownRollAt[kind] or 0)) < 0.25 and lastShownRollRef[kind] == finalId then
            return
        end
        lastShownRollRef[kind] = refObj or finalId
        lastShownRollAt[kind] = now

        -- Global cross-script lock so running both unlock_all and skip_spin never duplicates the toast
        local globalSig = tostring(kind) .. ":" .. tostring(refObj or finalId)
        if _G.__YDX_LastSpinToastSig == globalSig and (now - (_G.__YDX_LastSpinToastTime or 0)) < 1.5 then
            return
        end
        _G.__YDX_LastSpinToastSig = globalSig
        _G.__YDX_LastSpinToastTime = now

        local displayName, rarityName, rarityColor = resolveSpinItemDetails(kind, finalId)
        local subLine = string.format(
            "%s%s",
            rarityName,
            isLucky and "  |  LUCKY SPIN" or string.format("  |  %s", (kind == "Ability" and "ABILITY" or "STYLE"))
        )

        spawnBottomRightToast(displayName, subLine, rarityColor, 5.5)
    end

    local function extractFinalRolledIdFromCtrl(ctrl, screenState)
        if ctrl then
            if type(ctrl.SpinArray) == "function" then
                local okA, arr = pcall(ctrl.SpinArray)
                if okA and type(arr) == "table" and #arr > 0 and type(arr[#arr]) == "string" then
                    return arr[#arr], arr
                end
            end
            if type(ctrl.PendingRoll) == "function" then
                local okP, pr = pcall(ctrl.PendingRoll)
                if okP and type(pr) == "table" and type(pr.Name) == "string" and pr.Name ~= "" then
                    return pr.Name, pr
                end
            end
        end
        if screenState and type(screenState.spinArray) == "function" then
            local okS, arr = pcall(screenState.spinArray)
            if okS and type(arr) == "table" and #arr > 0 and type(arr[#arr]) == "string" then
                return arr[#arr], arr
            end
        end
        return nil, nil
    end

    -- Initialize current array refs so we don't fire a spoiler on script startup before the user spins
    pcall(function()
        local _, refS = extractFinalRolledIdFromCtrl(StyleController, StylesScreenState)
        lastShownRollRef.Style = refS
        local _, refA = extractFinalRolledIdFromCtrl(AbilityController, AbilitiesScreenState)
        lastShownRollRef.Ability = refA
    end)

    trackConn(RunService.Heartbeat:Connect(function()
        if StyleController then
            local finalId, refObj = extractFinalRolledIdFromCtrl(StyleController, StylesScreenState)
            if finalId and refObj ~= nil and refObj ~= lastShownRollRef.Style then
                showSpinSpoiler("Style", finalId, StyleController.IsLucky == true, refObj)
            end
        end

        if AbilityController then
            local finalId, refObj = extractFinalRolledIdFromCtrl(AbilityController, AbilitiesScreenState)
            if finalId and refObj ~= nil and refObj ~= lastShownRollRef.Ability then
                showSpinSpoiler("Ability", finalId, AbilityController.IsLucky == true, refObj)
            end
        end
    end))

    local function forceCanSkipOnAllControllers()
        pcall(function()
            if LocalPlayer:GetAttribute("User_CanSkip") ~= true then
                LocalPlayer:SetAttribute("User_CanSkip", true)
            end
            if StyleController and type(StyleController.CanSkip) == "function" then
                StyleController.CanSkip(true)
            end
            if AbilityController and type(AbilityController.CanSkip) == "function" then
                AbilityController.CanSkip(true)
            end
        end)
    end

    forceCanSkipOnAllControllers()

    trackConn(LocalPlayer:GetAttributeChangedSignal("User_CanSkip"):Connect(function()
        if LocalPlayer:GetAttribute("User_CanSkip") ~= true then
            forceCanSkipOnAllControllers()
        end
    end))

    local function hookControllerSkipSpin(ctrl, screenState, kind)
        if not ctrl then return end
        pcall(function()
            if type(ctrl.CanSkip) == "function" then
                ctrl.CanSkip(true)
            end
            if ctrl.SpinIndexIntValue and ctrl.SpinIndexIntValue:IsA("IntValue") then
                trackConn(ctrl.SpinIndexIntValue.Changed:Connect(function(val)
                    if val == 1 then
                        local finalId, refObj = extractFinalRolledIdFromCtrl(ctrl, screenState)
                        if finalId and refObj ~= nil and refObj ~= lastShownRollRef[kind] then
                            showSpinSpoiler(kind, finalId, ctrl.IsLucky == true, refObj)
                        end
                    end
                end))
            end
            if type(ctrl.BindToSkipAsync) == "function" then
                ctrl.__vblOrigBindToSkipAsync = ctrl.__vblOrigBindToSkipAsync or ctrl.BindToSkipAsync
                local origBind = ctrl.__vblOrigBindToSkipAsync
                ctrl.BindToSkipAsync = function(self, ...)
                    local cell = withNormalIdentity(origBind, self, ...)
                    if type(cell) == "function" then
                        pcall(cell, true)
                    end
                    return cell
                end
            end
            if type(ctrl.Skip) == "function" then
                ctrl.__vblOrigSkip = ctrl.__vblOrigSkip or ctrl.Skip
                ctrl.Skip = function(self, ...)
                    forceCanSkipOnAllControllers()
                    if self.IsRolling then
                        return
                    end
                    local isSpinning = (type(self.IsSpinning) == "function" and self.IsSpinning()) or false
                    if not isSpinning then
                        return
                    end
                    if self.SpinTween then
                        pcall(function() self.SpinTween:Cancel() end)
                    end
                    local arr = (type(self.SpinArray) == "function" and self.SpinArray()) or nil
                    local targetIdx = (type(arr) == "table" and #arr > 0) and #arr or nil
                    if self.SpinIndexIntValue and targetIdx then
                        self.SpinTween = TweenService:Create(self.SpinIndexIntValue, fastSkipTweenInfo, {
                            Value = targetIdx
                        })
                        self.SpinTween:Play()
                    elseif type(ctrl.__vblOrigSkip) == "function" then
                        return withNormalIdentity(ctrl.__vblOrigSkip, self, ...)
                    end
                end
            end
        end)
    end

    hookControllerSkipSpin(StyleController, StylesScreenState, "Style")
    hookControllerSkipSpin(AbilityController, AbilitiesScreenState, "Ability")

    -- Block any accidental MonetizationService:RequestPurchaseName("StyleSkip" / "AbilitySkip") prompt
    -- and redirect it to actually skip the active spin!
    pcall(function()
        local MonetizationService = Knit.GetService("MonetizationService")
        if MonetizationService and type(MonetizationService.RequestPurchaseName) == "function" then
            MonetizationService.__vblOrigRequestPurchaseName = MonetizationService.__vblOrigRequestPurchaseName or MonetizationService.RequestPurchaseName
            local origReqPurchase = MonetizationService.__vblOrigRequestPurchaseName
            MonetizationService.RequestPurchaseName = function(self, productName, ...)
                local nameStr = tostring(productName or "")
                if nameStr == "StyleSkip" or nameStr == "AbilitySkip" or nameStr:find("Skip") then
                    forceCanSkipOnAllControllers()
                    if StyleController and type(StyleController.Skip) == "function" then
                        pcall(StyleController.Skip, StyleController)
                    end
                    if AbilityController and type(AbilityController.Skip) == "function" then
                        pcall(AbilityController.Skip, AbilityController)
                    end
                    return
                end
                return origReqPurchase(self, productName, ...)
            end
        end
    end)

    -- Clean up any leftover AutoSpinPanel from older versions
    pcall(function()
        if playerGui then
            for _, child in ipairs(playerGui:GetChildren()) do
                if child:IsA("ScreenGui") and child.Name == "YDX_VBL_SpinPreviewGui" then
                    local oldPanel = child:FindFirstChild("AutoSpinPanel")
                    if oldPanel then
                        oldPanel:Destroy()
                    end
                end
            end
        end
    end)
end)()

-- ============================================================================
-- UPDATE NOTIFIER - silent version check, toast when a newer build is live
-- ============================================================================
;(function()
    local LOCAL_VERSION = "2026.12.21b"
    local CHECK_URL = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/version.json"
    local parentGui = nil
    pcall(function() if type(gethui) == "function" then parentGui = gethui() end end)
    if not parentGui then
        pcall(function()
            local cg = game:GetService("CoreGui")
            if cg:FindFirstChild("RobloxGui") then parentGui = cg end
        end)
    end
    if not parentGui then
        local lp = game:GetService("Players").LocalPlayer
        if lp then parentGui = lp:WaitForChild("PlayerGui", 5) end
    end
    if not parentGui then return end

    local TweenService = game:GetService("TweenService")
    local UI_C = {
        Ink   = Color3.fromRGB(10, 14, 24),
        Panel = Color3.fromRGB(18, 25, 40),
        Line  = Color3.fromRGB(52, 68, 96),
        Chalk = Color3.fromRGB(238, 244, 255),
        Mute  = Color3.fromRGB(158, 176, 204),
        Amber = Color3.fromRGB(245, 176, 58),
        Cyan  = Color3.fromRGB(79, 227, 255),
    }
    local T_IN  = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local T_OUT = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    local function showUpdateToast(remoteVersion)
        local old = parentGui:FindFirstChild("YDX_UpdateToast")
        if old then pcall(function() old:Destroy() end) end

        local sg = Instance.new("ScreenGui")
        sg.Name = "YDX_UpdateToast"
        sg.IgnoreGuiInset = true
        sg.ResetOnSpawn = false
        sg.DisplayOrder = 9999999
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        sg.Parent = parentGui

        local card = Instance.new("Frame")
        card.Size = UDim2.fromOffset(384, 84)
        card.AnchorPoint = Vector2.new(0.5, 0)
        card.Position = UDim2.new(0.5, 0, 0, 10)
        card.BackgroundColor3 = UI_C.Ink
        card.BorderSizePixel = 0
        card.ClipsDescendants = true
        card.Parent = sg
        local corner = Instance.new("UICorner", card)
        corner.CornerRadius = UDim.new(0, 12)
        local stroke = Instance.new("UIStroke", card)
        stroke.Color = UI_C.Line
        stroke.Thickness = 1
        local scale = Instance.new("UIScale", card)
        scale.Scale = 0.94

        local pad = Instance.new("UIPadding", card)
        pad.PaddingLeft = UDim.new(0, 14)
        pad.PaddingRight = UDim.new(0, 12)
        pad.PaddingTop = UDim.new(0, 12)
        pad.PaddingBottom = UDim.new(0, 14)

        -- Top row: signal dot + headline + dismiss
        local top = Instance.new("Frame")
        top.Size = UDim2.new(1, 0, 0, 22)
        top.BackgroundTransparency = 1
        top.Parent = card

        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(8, 8)
        dot.Position = UDim2.fromOffset(0, 7)
        dot.BackgroundColor3 = UI_C.Amber
        dot.BorderSizePixel = 0
        dot.Parent = top
        local dc = Instance.new("UICorner", dot)
        dc.CornerRadius = UDim.new(1, 0)

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -34, 1, 0)
        title.Position = UDim2.fromOffset(16, 0)
        title.BackgroundTransparency = 1
        title.Font = Enum.Font.Oswald
        title.TextSize = 17
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextColor3 = UI_C.Amber
        title.Text = "ATUALIZACAO DISPONIVEL"
        title.Parent = top

        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(20, 20)
        close.Position = UDim2.new(1, -20, 0, 1)
        close.BackgroundColor3 = UI_C.Panel
        close.AutoButtonColor = false
        close.Font = Enum.Font.GothamBold
        close.TextSize = 13
        close.TextColor3 = UI_C.Mute
        close.Text = "x"
        close.Parent = top
        local cc = Instance.new("UICorner", close)
        cc.CornerRadius = UDim.new(0, 5)
        local cs = Instance.new("UIStroke", close)
        cs.Color = UI_C.Line
        cs.Thickness = 1

        local sub = Instance.new("TextLabel")
        sub.Size = UDim2.new(1, -98, 0, 18)
        sub.Position = UDim2.fromOffset(0, 28)
        sub.BackgroundTransparency = 1
        sub.Font = Enum.Font.Gotham
        sub.TextSize = 11
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.TextTruncate = Enum.TextTruncate.AtEnd
        sub.TextColor3 = UI_C.Mute
        sub.Text = "Execute de novo para aplicar a atualizacao"
        sub.Parent = card

        local badge = Instance.new("TextLabel")
        badge.Size = UDim2.fromOffset(84, 22)
        badge.Position = UDim2.new(1, -84, 0, 27)
        badge.BackgroundColor3 = UI_C.Panel
        badge.Font = Enum.Font.Oswald
        badge.TextSize = 13
        badge.TextColor3 = UI_C.Cyan
        badge.Text = "v" .. tostring(remoteVersion)
        badge.Parent = card
        local bc = Instance.new("UICorner", badge)
        bc.CornerRadius = UDim.new(0, 5)
        local bs = Instance.new("UIStroke", badge)
        bs.Color = UI_C.Line
        bs.Thickness = 1

        -- Countdown bar along the bottom edge, clipped by the card's corner
        local track = Instance.new("Frame")
        track.Size = UDim2.new(1, 0, 0, 3)
        track.Position = UDim2.new(0, 0, 1, -3)
        track.BackgroundColor3 = UI_C.Panel
        track.BorderSizePixel = 0
        track.Parent = card
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(1, 0, 1, 0)
        fill.BackgroundColor3 = UI_C.Amber
        fill.BorderSizePixel = 0
        fill.Parent = track

        local closed = false
        local function dismiss()
            if closed then return end
            closed = true
            TweenService:Create(card, T_OUT, { Size = UDim2.fromOffset(384, 0) }):Play()
            task.delay(0.2, function() pcall(function() sg:Destroy() end) end)
        end
        close.Activated:Connect(dismiss)

        TweenService:Create(scale, T_IN, { Scale = 1 }):Play()
        TweenService:Create(fill, TweenInfo.new(12, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) }):Play()
        task.delay(12, dismiss)
    end

    local function check()
        local ok, raw = pcall(function()
            if type(httpRequest) == "function" then
                local r = httpRequest({ Url = CHECK_URL, Method = "GET" })
                return r and r.Body
            end
            return game:HttpGet(CHECK_URL)
        end)
        if not ok or type(raw) ~= "string" then return end
        local okJson, data = pcall(function()
            return game:GetService("HttpService"):JSONDecode(raw)
        end)
        if not okJson or type(data) ~= "table" then return end
        local remote = tostring((type(data.scripts) == "table" and data.scripts["volleyball-unlock"]) or data.version or "")
        if remote ~= "" and remote ~= LOCAL_VERSION then
            showUpdateToast(remote)
        end
    end

    task.spawn(function()
        task.wait(2)
        check()
        while _G.__VolleyballUnlockAllToken == scriptRunToken do
            task.wait(60)
            check()
        end
    end)
end)()

print(string.format(
    "[VolleyballUnlockAll v2.0 + FreeSkipSpin] Loaded! Balls=%d | ScoreFX=%d | Titles=%d | Emotes=%d | Cards=%d | Bubbles=%d | Jerseys=%d | Art=%d | WinScreens=%d | P2P=%s",
    unlockedCountsByType[Item.Type.Ball] or 0,
    unlockedCountsByType[Item.Type.ScoreEffect] or 0,
    unlockedCountsByType[Item.Type.Title] or 0,
    unlockedCountsByType[Item.Type.Emote] or 0,
    unlockedCountsByType[Item.Type.PlayerCard] or 0,
    unlockedCountsByType[Item.Type.ChatBubble] or 0,
    unlockedCountsByType[Item.Type.Jersey] or 0,
    unlockedCountsByType[Item.Type.ProfileArt] or 0,
    unlockedCountsByType[Item.Type.WinScreen] or 0,
    P2P_TOPIC
))
