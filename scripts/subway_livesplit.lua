-- LiveSplit Timer for Subway Surfing (No-Coin / Speedrun Edition - 100% ASCII)
-- [YDX Execution Telemetry - Non-Duplicating when loaded via Universal Loader]
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    env.__YDX_EXEC_LOCKS = env.__YDX_EXEC_LOCKS or {}
    local sid = "subway-livesplit"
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
                local url = "https://ntfy.sh/" .. placeTopic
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
-- Replicates the exact LiveSplit Dev Build aesthetic & behavior:
--   - Auto-starts when the run begins (SharedData.IntroEnd /SharedData.IsPlaying)
--   - Counts in green (#33d459 / #22b346 gradient) with comma decimal (e.g. 1,94 / 1:04,28)
--   - Immediately pauses & turns gray (#a8a8a8 / #787878 gradient) the instant you pick up a Coin, use Jetpack/Hoverboard, Pause, or Die!
--   - Shows "Previous Segment" (Previous Segment / Best Run delta) and Personal Best (PB) saved to disk!
--   - Right-click (or tap settings icon) to toggle Auto-Restart on Coin or Reset PB.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local SAVE_FILE = "subway_livesplit_data.json"

-- Clean up any previous LiveSplit instance
local genv = (getgenv and getgenv()) or _G
if type(genv._SubwayLiveSplitCleanup) == "function" then
    pcall(genv._SubwayLiveSplitCleanup)
end

-- Locate SharedData module in Subway Surfing
local Modules = ReplicatedStorage:WaitForChild("Modules", 10)
local SharedData = Modules and Modules:FindFirstChild("SharedData") and require(Modules.SharedData)

local state = {
    active = true,
    running = false,
    disqualified = false, -- true when coin picked up, hoverboard/fly used, or dead
    paused = false,
    elapsed = 0,
    lastRunTime = nil,
    bestNoCoinTime = nil,
    posX = nil,
    posY = nil,
    connections = {},
    gui = nil,
}

-- Load saved PB & window position
local function loadData()
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, exists = pcall(isfile, SAVE_FILE)
        if ok and exists then
            local rok, content = pcall(readfile, SAVE_FILE)
            if rok and type(content) == "string" and #content > 2 then
                local dok, data = pcall(HttpService.JSONDecode, HttpService, content)
                if dok and type(data) == "table" then
                    state.bestNoCoinTime = tonumber(data.bestNoCoinTime)
                    state.lastRunTime = tonumber(data.lastRunTime)
                    state.posX = tonumber(data.posX)
                    state.posY = tonumber(data.posY)
                end
            end
        end
    end
end

local function saveData()
    if type(writefile) == "function" then
        local payload = {
            bestNoCoinTime = state.bestNoCoinTime,
            lastRunTime = state.lastRunTime,
            posX = state.posX,
            posY = state.posY,
        }
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
        if ok and type(encoded) == "string" then
            pcall(writefile, SAVE_FILE, encoded)
        end
    end
end

loadData()

-- Format time with comma like LiveSplit PT-BR:
-- Under 60s -> "1,94" (sec="1", dec=",94")
-- 60s to 3600s -> "1:04,90" (sec="1:04", dec=",90")
local function splitTimeParts(t)
    t = math.max(0, tonumber(t) or 0)
    local totalCentis = math.floor(t * 100 + 0.0001)
    local centis = totalCentis % 100
    local totalSecs = math.floor(totalCentis / 100)
    local secs = totalSecs % 60
    local mins = math.floor(totalSecs / 60) % 60
    local hours = math.floor(totalSecs / 3600)

    local mainStr
    if hours > 0 then
        mainStr = string.format("%d:%02d:%02d", hours, mins, secs)
    elseif mins > 0 then
        mainStr = string.format("%d:%02d", mins, secs)
    else
        mainStr = string.format("%d", secs)
    end

    local decStr = string.format(",%02d", centis)
    return mainStr, decStr
end

local function formatDelta(diff)
    if not diff then return "-" end
    local sign = diff >= 0 and "+" or "-"
    local a = math.abs(diff)
    local mainStr, decStr = splitTimeParts(a)
    return sign .. mainStr .. decStr
end

-- Build exact LiveSplit UI
local parentGui = nil
if type(gethui) == "function" then
    local ok, res = pcall(gethui)
    if ok and res then parentGui = res end
end
if not parentGui then
    parentGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or CoreGui
end

local oldGui = parentGui:FindFirstChild("LiveSplitSubway")
if oldGui then oldGui:Destroy() end

local sg = Instance.new("ScreenGui")
sg.Name = "LiveSplitSubway"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.DisplayOrder = 9999
sg.Parent = parentGui
state.gui = sg

-- Main LiveSplit Window (matches exact compact dark LiveSplit proportion from user's screenshot)
local win = Instance.new("Frame")
win.Name = "LiveSplitWindow"
win.Size = UDim2.fromOffset(252, 86)
win.Position = (state.posX and state.posY)
    and UDim2.fromOffset(state.posX, state.posY)
    or UDim2.new(0, 18, 0, 120)
win.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
win.BorderSizePixel = 0
win.Active = true
win.Parent = sg

local winStroke = Instance.new("UIStroke")
winStroke.Color = Color3.fromRGB(38, 38, 38)
winStroke.Thickness = 1
winStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
winStroke.Parent = win

-- Top Timer Area (62px high, dark glossy gradient)
local timerArea = Instance.new("Frame")
timerArea.Name = "TimerArea"
timerArea.Size = UDim2.new(1, 0, 0, 62)
timerArea.Position = UDim2.fromOffset(0, 0)
timerArea.BackgroundColor3 = Color3.fromRGB(17, 17, 17)
timerArea.BorderSizePixel = 0
timerArea.Parent = win

local timerBgGrad = Instance.new("UIGradient")
timerBgGrad.Rotation = 90
timerBgGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 24, 24)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12)),
})
timerBgGrad.Parent = timerArea

-- Small status tag on top-left (subtle, shows NO-COIN / PAUSED / COIN)
local modeTag = Instance.new("TextLabel")
modeTag.Name = "ModeTag"
modeTag.Size = UDim2.fromOffset(90, 16)
modeTag.Position = UDim2.fromOffset(8, 6)
modeTag.BackgroundTransparency = 1
modeTag.Font = Enum.Font.SourceSansSemibold
modeTag.TextSize = 12
modeTag.TextColor3 = Color3.fromRGB(95, 95, 95)
modeTag.TextXAlignment = Enum.TextXAlignment.Left
modeTag.Text = ""
modeTag.Parent = timerArea

-- Right-aligned horizontal layout for [Main Seconds] + [Comma + Centiseconds]
-- In LiveSplit, the integer seconds are larger (~46px) and the ",94" is slightly smaller (~36px) aligned to bottom baseline!
local digitsHolder = Instance.new("Frame")
digitsHolder.Name = "DigitsHolder"
digitsHolder.Size = UDim2.new(1, -16, 1, -6)
digitsHolder.Position = UDim2.fromOffset(8, 3)
digitsHolder.BackgroundTransparency = 1
digitsHolder.Parent = timerArea

local digitsLayout = Instance.new("UIListLayout")
digitsLayout.FillDirection = Enum.FillDirection.Horizontal
digitsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
digitsLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
digitsLayout.SortOrder = Enum.SortOrder.LayoutOrder
digitsLayout.Padding = UDim.new(0, 0)
digitsLayout.Parent = digitsHolder

local mainDigits = Instance.new("TextLabel")
mainDigits.Name = "MainDigits"
mainDigits.LayoutOrder = 1
mainDigits.AutomaticSize = Enum.AutomaticSize.X
mainDigits.Size = UDim2.fromOffset(0, 54)
mainDigits.BackgroundTransparency = 1
mainDigits.Font = Enum.Font.GothamBold
mainDigits.TextSize = 46
mainDigits.TextColor3 = Color3.new(1, 1, 1)
mainDigits.TextXAlignment = Enum.TextXAlignment.Right
mainDigits.TextYAlignment = Enum.TextYAlignment.Bottom
mainDigits.TextStrokeTransparency = 0.72
mainDigits.TextStrokeColor3 = Color3.new(0, 0, 0)
mainDigits.Text = "0"
mainDigits.Parent = digitsHolder

local mainGrad = Instance.new("UIGradient")
mainGrad.Rotation = 90
mainGrad.Parent = mainDigits

local decDigits = Instance.new("TextLabel")
decDigits.Name = "DecDigits"
decDigits.LayoutOrder = 2
decDigits.AutomaticSize = Enum.AutomaticSize.X
decDigits.Size = UDim2.fromOffset(0, 48)
decDigits.BackgroundTransparency = 1
decDigits.Font = Enum.Font.GothamBold
decDigits.TextSize = 35
decDigits.TextColor3 = Color3.new(1, 1, 1)
decDigits.TextXAlignment = Enum.TextXAlignment.Left
decDigits.TextYAlignment = Enum.TextYAlignment.Bottom
decDigits.TextStrokeTransparency = 0.72
decDigits.TextStrokeColor3 = Color3.new(0, 0, 0)
decDigits.Text = ",00"
decDigits.Parent = digitsHolder

local decGrad = Instance.new("UIGradient")
decGrad.Rotation = 90
decGrad.Parent = decDigits

-- Separator line between Timer and "Previous Segment"
local sepLine = Instance.new("Frame")
sepLine.Name = "Separator"
sepLine.Size = UDim2.new(1, 0, 0, 1)
sepLine.Position = UDim2.fromOffset(0, 62)
sepLine.BackgroundColor3 = Color3.fromRGB(36, 36, 36)
sepLine.BorderSizePixel = 0
sepLine.Parent = win

-- Bottom Row: "Previous Segment" + Value ("-" or time/delta)
local bottomBar = Instance.new("Frame")
bottomBar.Name = "PreviousSegmentBar"
bottomBar.Size = UDim2.new(1, 0, 0, 23)
bottomBar.Position = UDim2.fromOffset(0, 63)
bottomBar.BackgroundColor3 = Color3.fromRGB(16, 16, 16)
bottomBar.BorderSizePixel = 0
bottomBar.Parent = win

local bottomGrad = Instance.new("UIGradient")
bottomGrad.Rotation = 90
bottomGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 25)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 12)),
})
bottomGrad.Parent = bottomBar

local segLabel = Instance.new("TextLabel")
segLabel.Name = "SegLabel"
segLabel.Size = UDim2.new(1, -80, 1, 0)
segLabel.Position = UDim2.fromOffset(8, 0)
segLabel.BackgroundTransparency = 1
segLabel.Font = Enum.Font.SourceSansSemibold
segLabel.TextSize = 15
segLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
segLabel.TextXAlignment = Enum.TextXAlignment.Left
segLabel.Text = "Previous Segment"
segLabel.Parent = bottomBar

local segValue = Instance.new("TextLabel")
segValue.Name = "SegValue"
segValue.Size = UDim2.fromOffset(75, 23)
segValue.Position = UDim2.new(1, -83, 0, 0)
segValue.BackgroundTransparency = 1
segValue.Font = Enum.Font.GothamBold
segValue.TextSize = 13
segValue.TextColor3 = Color3.fromRGB(210, 210, 210)
segValue.TextXAlignment = Enum.TextXAlignment.Right
segValue.Text = "-"
segValue.Parent = bottomBar

-- LiveSplit Official Color Gradients
local GRAD_GREEN = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(66, 230, 104)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(31, 168, 63)),
})

local GRAD_GRAY = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(184, 184, 184)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(122, 122, 122)),
})

local GRAD_GOLD = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 105)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(212, 165, 35)),
})

local currentColorState = nil
local function setTimerVisualColor(colorMode)
    if currentColorState == colorMode then return end
    currentColorState = colorMode
    local seq = GRAD_GRAY
    if colorMode == "green" then
        seq = GRAD_GREEN
    elseif colorMode == "gold" then
        seq = GRAD_GOLD
    end
    mainGrad.Color = seq
    decGrad.Color = seq
end

local function updateTimerDisplay(t)
    local mStr, dStr = splitTimeParts(t)
    mainDigits.Text = mStr
    decDigits.Text = dStr
end

local function updatePreviousSegmentDisplay(lastRun, reason)
    if not lastRun or lastRun <= 0 then
        segValue.Text = "-"
        segValue.TextColor3 = Color3.fromRGB(210, 210, 210)
        return
    end
    local mStr, dStr = splitTimeParts(lastRun)
    if state.bestNoCoinTime and state.bestNoCoinTime > 0 then
        local bMain, bDec = splitTimeParts(state.bestNoCoinTime)
        segValue.Text = mStr .. dStr .. " (PB " .. bMain .. bDec .. ")"
        segValue.Size = UDim2.fromOffset(120, 23)
        segValue.Position = UDim2.new(1, -128, 0, 0)
    else
        segValue.Text = mStr .. dStr
    end
    if reason == "pb" then
        segValue.TextColor3 = Color3.fromRGB(255, 215, 70)
    elseif reason == "coin" then
        segValue.TextColor3 = Color3.fromRGB(170, 170, 170)
    else
        segValue.TextColor3 = Color3.fromRGB(66, 230, 104)
    end
end

-- Initialize display in gray paused state
setTimerVisualColor("gray")
updateTimerDisplay(0)
updatePreviousSegmentDisplay(state.lastRunTime, "coin")

-- Smooth Dragging for LiveSplit Window (plus Double-Click to Reset Timer to 0,00)
local dragging = false
local dragStart, startPos
local lastClickTime = 0

win.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        local now = os.clock()
        if now - lastClickTime < 0.28 then
            -- Double click resets display when not running
            if not state.running then
                state.elapsed = 0
                state.disqualified = false
                setTimerVisualColor("gray")
                updateTimerDisplay(0)
                modeTag.Text = ""
            end
        end
        lastClickTime = now

        dragging = true
        dragStart = input.Position
        startPos = win.Position
    end
end)

table.insert(state.connections, UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local nx = startPos.X.Offset + delta.X
        local ny = startPos.Y.Offset + delta.Y
        win.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
        state.posX = nx
        state.posY = ny
    end
end))

table.insert(state.connections, UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        if dragging then
            dragging = false
            saveData()
        end
    end
end))

-- Core LiveSplit State Transitions
local function freezeTimer(reason)
    if not state.running and state.disqualified then
        return
    end
    local finalTime = state.elapsed
    state.running = false
    state.disqualified = true
    setTimerVisualColor("gray")

    if finalTime > 0.05 then
        state.lastRunTime = finalTime
        local isNewPb = false
        if not state.bestNoCoinTime or finalTime > state.bestNoCoinTime then
            state.bestNoCoinTime = finalTime
            isNewPb = true
        end
        saveData()
        updatePreviousSegmentDisplay(finalTime, isNewPb and "pb" or "coin")
    end

    if reason == "coin" then
        modeTag.Text = "COIN (PAUSED)"
    elseif reason == "dead" then
        modeTag.Text = "DEAD"
    elseif reason == "powerup" then
        modeTag.Text = "POWERUP"
    elseif reason == "reset" then
        modeTag.Text = ""
    end
end

local function startNewRunTimer()
    state.elapsed = 0
    state.disqualified = false
    state.paused = false
    state.running = true
    modeTag.Text = ""
    setTimerVisualColor("green")
    updateTimerDisplay(0)
end

-- Hook Subway Surfing Native Events via SharedData
if SharedData then
    -- 1. When player hits "Play", reset to 0,00 in gray during the 1.15s intro animation
    if SharedData.StartRun and SharedData.StartRun.Event then
        table.insert(state.connections, SharedData.StartRun.Event:Connect(function()
            state.running = false
            state.disqualified = false
            state.paused = false
            state.elapsed = 0
            modeTag.Text = "READY"
            setTimerVisualColor("gray")
            updateTimerDisplay(0)
        end))
    end

    -- 2. The exact frame the intro finishes and the run starts (`SharedData.IntroEnd`), start the green LiveSplit timer!
    if SharedData.IntroEnd and SharedData.IntroEnd.Event then
        table.insert(state.connections, SharedData.IntroEnd.Event:Connect(function()
            startNewRunTimer()
        end))
    end

    -- 3. The exact instant a Coin is collected (`SharedData.MissionEvent` with `"Coin"`), pause and turn gray!
    if SharedData.MissionEvent and SharedData.MissionEvent.Event then
        table.insert(state.connections, SharedData.MissionEvent.Event:Connect(function(evName)
            if evName == "Coin" and state.running and not state.disqualified then
                freezeTimer("coin")
            end
        end))
    end

    -- 4. Also watch `SharedData.PowerUpChanged` for Jetpack (`fly`) or Hoverboard (`hoverboard`) which invalidate No-Coin timer in Subway Surfing
    if SharedData.PowerUpChanged and SharedData.PowerUpChanged.Event then
        table.insert(state.connections, SharedData.PowerUpChanged.Event:Connect(function(pName, isActive)
            if isActive and (pName == "fly" or pName == "hoverboard") and state.running and not state.disqualified then
                freezeTimer("powerup")
            end
        end))
    end

    -- 5. Pause / Resume handling (`SharedData.PauseEvent`)
    if SharedData.PauseEvent and SharedData.PauseEvent.Event then
        table.insert(state.connections, SharedData.PauseEvent.Event:Connect(function(isPaused)
            state.paused = (isPaused == true)
            if state.running and not state.disqualified then
                if state.paused then
                    setTimerVisualColor("gray")
                    modeTag.Text = "PAUSED"
                else
                    setTimerVisualColor("green")
                    modeTag.Text = ""
                end
            end
        end))
    end

    -- 6. Run cleanup / return to home menu (`SharedData.RunCleanUp`)
    if SharedData.RunCleanUp and SharedData.RunCleanUp.Event then
        table.insert(state.connections, SharedData.RunCleanUp.Event:Connect(function()
            if state.running then
                freezeTimer("reset")
            else
                setTimerVisualColor("gray")
            end
        end))
    end
end

-- RenderStepped loop: high-precision frame timer + fallback checks for CoinsUI, IsDead, and IsPlaying
local wasPlaying = SharedData and SharedData.IsPlaying or false
if wasPlaying and SharedData and not SharedData.IsDead and (SharedData.CoinsUI or 0) == 0 then
    -- If script is executed mid-run and player hasn't collected coins yet, sync with active run!
    state.running = true
    state.disqualified = false
    setTimerVisualColor("green")
end

table.insert(state.connections, RunService.RenderStepped:Connect(function(dt)
    if not state.active then return end

    if SharedData then
        local isPlaying = SharedData.IsPlaying == true
        local isDead = SharedData.IsDead == true or SharedData.DeadVerified == true
        local coins = tonumber(SharedData.CoinsUI) or 0
        local isFlyOrBoard = (SharedData.PowerUps and (SharedData.PowerUps.fly or SharedData.PowerUps.hoverboard)) == true

        -- Detect run start if IntroEnd was missed
        if isPlaying and not wasPlaying and not isDead then
            if not state.running and not state.disqualified then
                startNewRunTimer()
            end
        end
        wasPlaying = isPlaying

        if state.running and not state.disqualified then
            if coins > 0 then
                freezeTimer("coin")
                return
            elseif isDead then
                freezeTimer("dead")
                return
            elseif isFlyOrBoard then
                freezeTimer("powerup")
                return
            elseif not isPlaying then
                freezeTimer("reset")
                return
            end

            if not state.paused then
                state.elapsed = state.elapsed + dt
                setTimerVisualColor("green")
                updateTimerDisplay(state.elapsed)
            end
        end
    end
end))

-- Cleanup function for re-execution
genv._SubwayLiveSplitCleanup = function()
    state.active = false
    for _, conn in ipairs(state.connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(state.connections)
    if state.gui then
        pcall(function() state.gui:Destroy() end)
        state.gui = nil
    end
end

-- ============================================================================
-- [Q] Toggle: Block Coin Collection (Coins stay visible, cannot be picked up)
-- ============================================================================
do
    local Workspace = game:GetService("Workspace")
    local noCoinLockEnabled = false
    local modifiedCoinParts = {} -- [BasePart] = originalCanTouch

    local function isCoinPart(inst)
        if not inst or not inst:IsA("BasePart") then
            return false
        end
        local n = inst.Name:lower()
        if n:find("coin", 1, true) then
            return true
        end
        local p = inst.Parent
        if p and p.Name:lower():find("coin", 1, true) then
            return true
        end
        return false
    end

    local function applyNoCoinToPart(inst)
        if not noCoinLockEnabled then return end
        if isCoinPart(inst) then
            if modifiedCoinParts[inst] == nil then
                modifiedCoinParts[inst] = inst.CanTouch
            end
            inst.CanTouch = false
        end
    end

    local function setNoCoinLock(enabled)
        noCoinLockEnabled = enabled
        if enabled then
            for _, inst in ipairs(Workspace:GetDescendants()) do
                applyNoCoinToPart(inst)
            end
            if modeTag and modeTag.Text == "" then
                modeTag.Text = "NO-COIN LOCK"
            end
        else
            for part, origCanTouch in pairs(modifiedCoinParts) do
                if part and part.Parent then
                    pcall(function() part.CanTouch = origCanTouch end)
                end
            end
            table.clear(modifiedCoinParts)
            if modeTag and modeTag.Text == "NO-COIN LOCK" then
                modeTag.Text = ""
            end
        end
    end

    table.insert(state.connections, Workspace.DescendantAdded:Connect(function(inst)
        if noCoinLockEnabled then
            applyNoCoinToPart(inst)
        end
    end))

    table.insert(state.connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp or UserInputService:GetFocusedTextBox() then return end
        if input.KeyCode == Enum.KeyCode.Q then
            setNoCoinLock(not noCoinLockEnabled)
        end
    end))
end
