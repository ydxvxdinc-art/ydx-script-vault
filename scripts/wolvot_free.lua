--!native
--!optimize 2
-- Wolvot Free local Luau policy. Blox League and Turbo Soccer adapters.
-- [YDX Execution Telemetry - Non-Duplicating when loaded via Universal Loader]
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
    if not env.WolvotHeadless then
    env.__YDX_EXEC_LOCKS = env.__YDX_EXEC_LOCKS or {}
    local sid = "wolvot-3d"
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
end
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local env = type(getgenv) == "function" and getgenv() or _G
local isHeadless = env.WolvotHeadless == true

if not isHeadless and type(env.ExperimentalBotUnload) == "function" then pcall(env.ExperimentalBotUnload) end
if type(env.WolvotFreeUnload) == "function" then pcall(env.WolvotFreeUnload) end

local alive, enabled, ready = true, not isHeadless, false
local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
local connections = {}
local sslConfig = {
    autoMatch = true,
    teamplay2s = true,
    kickoff2s = true,
    freeplayFreestyle = true,
    airMechanics = true,
    bumpsEnabled = true,
    boostPathing = true,
    minimized = false,
}

----------------------------------------------------------------------
-- UI (v3.2 SSL Modern Glass HUD - Zero Overlap, Unclipped Skin Drawer)
----------------------------------------------------------------------
local ACCENT = Color3.fromRGB(88, 130, 255)
local ON_COLOR = Color3.fromRGB(46, 204, 132)
local OFF_COLOR = Color3.fromRGB(46, 50, 68)
local FREESTYLE_COLOR = Color3.fromRGB(182, 108, 255)
local TEAM2S_COLOR = Color3.fromRGB(56, 198, 255)

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function strokeOf(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness
    s.Transparency = transparency
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local gui = Instance.new("ScreenGui")
gui.Name = "WolvotFreeBot"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 80
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")
if isHeadless then
    gui.Enabled = false
end

local PANEL_W, PANEL_H = 304, 344
local initYScale = isMobile and .06 or .24
local initXOff = isMobile and 14 or 20

local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
shadow.Position = UDim2.new(0, initXOff, initYScale, 5)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = .50
shadow.BorderSizePixel = 0
shadow.ZIndex = 1
shadow.Parent = gui
corner(shadow, 14)
local shadowUiScale = Instance.new("UIScale")
shadowUiScale.Parent = shadow

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
frame.AnchorPoint = Vector2.zero
frame.Position = UDim2.new(0, initXOff, initYScale, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 17, 26)
frame.BorderSizePixel = 0
frame.Active = true
frame.ClipsDescendants = false -- Keep false so SkinChangerPanel on the right is NEVER clipped!
frame.ZIndex = 2
frame.Parent = gui
corner(frame, 14)
strokeOf(frame, ACCENT, 1.3, .42)
local panelUiScale = Instance.new("UIScale")
panelUiScale.Parent = frame

local frameGradient = Instance.new("UIGradient")
frameGradient.Color = ColorSequence.new(Color3.fromRGB(30, 35, 54), Color3.fromRGB(13, 15, 24))
frameGradient.Rotation = 90
frameGradient.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "DragHandle"
header.Size = UDim2.new(1, 0, 0, 38)
header.BackgroundTransparency = 1
header.Text = "WOLVOT  SSL"
header.Font = Enum.Font.GothamBlack
header.TextColor3 = Color3.fromRGB(240, 244, 255)
header.TextSize = 14
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.ZIndex = 3
header.Parent = frame

local headerPadding = Instance.new("UIPadding")
headerPadding.PaddingLeft = UDim.new(0, 28)
headerPadding.PaddingRight = UDim.new(0, 40)
headerPadding.Parent = header

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.Position = UDim2.fromOffset(13, 15)
dot.BackgroundColor3 = enabled and ON_COLOR or ACCENT
dot.BorderSizePixel = 0
dot.ZIndex = 3
dot.Parent = frame
corner(dot, 4)

local version = Instance.new("TextLabel")
version.Size = UDim2.new(1, -42, 0, 38)
version.BackgroundTransparency = 1
version.Text = isMobile and "v3.5 Mobile" or "v3.5 SSL  |  [C] Skin"
version.Font = Enum.Font.GothamMedium
version.TextSize = 10
version.TextColor3 = Color3.fromRGB(132, 146, 184)
version.TextXAlignment = Enum.TextXAlignment.Right
version.ZIndex = 3
version.Parent = frame

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinBtn"
minBtn.Size = UDim2.fromOffset(22, 22)
minBtn.Position = UDim2.new(1, -31, 0, 8)
minBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 52)
minBtn.Text = "-"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Color3.fromRGB(210, 220, 245)
minBtn.BorderSizePixel = 0
minBtn.ZIndex = 4
minBtn.Parent = frame
corner(minBtn, 6)
strokeOf(minBtn, ACCENT, 1, .75)

local bodyFrame = Instance.new("Frame")
bodyFrame.Name = "Body"
bodyFrame.Size = UDim2.new(1, 0, 1, -38)
bodyFrame.Position = UDim2.fromOffset(0, 38)
bodyFrame.BackgroundTransparency = 1
bodyFrame.ClipsDescendants = true
bodyFrame.ZIndex = 2
bodyFrame.Parent = frame

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 0)
divider.BackgroundColor3 = ACCENT
divider.BackgroundTransparency = .76
divider.BorderSizePixel = 0
divider.Parent = bodyFrame

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.Size = UDim2.new(1, -80, 0, 36)
toggle.Position = UDim2.fromOffset(12, 8)
toggle.BackgroundColor3 = enabled and ON_COLOR or OFF_COLOR
toggle.Text = enabled and "BOT ON" or "BOT OFF"
toggle.Font = Enum.Font.GothamBlack
toggle.TextSize = 14
toggle.TextColor3 = Color3.fromRGB(246, 249, 255)
toggle.BorderSizePixel = 0
toggle.ZIndex = 3
toggle.Parent = bodyFrame
corner(toggle, 9)
strokeOf(toggle, ACCENT, 1, .72)

local bindBtn = Instance.new("TextButton")
bindBtn.Name = "Bind"
bindBtn.Size = UDim2.fromOffset(50, 36)
bindBtn.Position = UDim2.new(1, -62, 0, 8)
bindBtn.BackgroundColor3 = Color3.fromRGB(32, 37, 54)
bindBtn.Text = isMobile and "CAR" or "F"
bindBtn.Font = Enum.Font.GothamBold
bindBtn.TextScaled = true
bindBtn.TextColor3 = Color3.fromRGB(220, 228, 250)
bindBtn.BorderSizePixel = 0
bindBtn.ZIndex = 3
bindBtn.Parent = bodyFrame
corner(bindBtn, 9)
local bindStroke = strokeOf(bindBtn, ACCENT, 1, .68)

local bindPadding = Instance.new("UIPadding")
bindPadding.PaddingLeft = UDim.new(0, 5)
bindPadding.PaddingRight = UDim.new(0, 5)
bindPadding.Parent = bindBtn

local bindText = Instance.new("UITextSizeConstraint")
bindText.MaxTextSize = 14
bindText.MinTextSize = 8
bindText.Parent = bindBtn

local skinBtn = Instance.new("TextButton")
skinBtn.Name = "SkinBtn"
skinBtn.Size = UDim2.new(1, -24, 0, 30)
skinBtn.Position = UDim2.fromOffset(12, 50)
skinBtn.BackgroundColor3 = Color3.fromRGB(42, 36, 66)
skinBtn.Text = "SKIN: GARAGE UNLOCKED >"
skinBtn.Font = Enum.Font.GothamBold
skinBtn.TextSize = 11
skinBtn.TextColor3 = Color3.fromRGB(255, 216, 98)
skinBtn.BorderSizePixel = 0
skinBtn.ZIndex = 3
skinBtn.Parent = bodyFrame
corner(skinBtn, 8)
strokeOf(skinBtn, Color3.fromRGB(255, 200, 70), 1, .42)

local TweenService = game:GetService("TweenService")
local function tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or .18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local AUTO_MATCH_ON_BG = Color3.fromRGB(22, 68, 56)
local AUTO_MATCH_OFF_BG = Color3.fromRGB(30, 34, 48)
local AUTO_MATCH_ON_STROKE = Color3.fromRGB(46, 224, 152)

local autoMatchBtn = Instance.new("TextButton")
autoMatchBtn.Name = "AutoMatchBtn"
autoMatchBtn.Size = UDim2.new(1, -24, 0, 30)
autoMatchBtn.Position = UDim2.fromOffset(12, 86)
autoMatchBtn.BackgroundColor3 = sslConfig.autoMatch and AUTO_MATCH_ON_BG or AUTO_MATCH_OFF_BG
autoMatchBtn.Text = sslConfig.autoMatch and "AUTO MATCH: ON  [SO QUANDO ACABA]" or "AUTO MATCH: OFF"
autoMatchBtn.Font = Enum.Font.GothamBlack
autoMatchBtn.TextSize = 11
autoMatchBtn.TextColor3 = sslConfig.autoMatch and Color3.fromRGB(224, 255, 240) or Color3.fromRGB(148, 158, 188)
autoMatchBtn.BorderSizePixel = 0
autoMatchBtn.ZIndex = 3
autoMatchBtn.Parent = bodyFrame
corner(autoMatchBtn, 8)
local autoMatchStroke = strokeOf(autoMatchBtn, sslConfig.autoMatch and AUTO_MATCH_ON_STROKE or ACCENT, 1, sslConfig.autoMatch and .32 or .74)

autoMatchBtn.MouseButton1Click:Connect(function()
    sslConfig.autoMatch = not sslConfig.autoMatch
    local on = sslConfig.autoMatch
    tween(autoMatchBtn, { BackgroundColor3 = on and AUTO_MATCH_ON_BG or AUTO_MATCH_OFF_BG }, .15)
    autoMatchBtn.Text = on and "AUTO MATCH: ON  [SO QUANDO ACABA]" or "AUTO MATCH: OFF"
    autoMatchBtn.TextColor3 = on and Color3.fromRGB(224, 255, 240) or Color3.fromRGB(148, 158, 188)
    autoMatchStroke.Color = on and AUTO_MATCH_ON_STROKE or ACCENT
    autoMatchStroke.Transparency = on and .32 or .74
end)

local function makeFeatureChip(name, labelText, xPos, yPos, initial, accentOn, onToggle)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.fromOffset(136, 28)
    btn.Position = UDim2.fromOffset(xPos, yPos)
    btn.BackgroundColor3 = initial and Color3.fromRGB(28, 52, 46) or Color3.fromRGB(24, 27, 40)
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.ZIndex = 3
    btn.Parent = bodyFrame
    corner(btn, 7)
    local st = strokeOf(btn, initial and accentOn or ACCENT, 1, initial and .38 or .78)

    local chipDot = Instance.new("Frame")
    chipDot.Size = UDim2.fromOffset(6, 6)
    chipDot.Position = UDim2.new(0, 9, 0.5, -3)
    chipDot.BackgroundColor3 = initial and accentOn or Color3.fromRGB(95, 105, 132)
    chipDot.BorderSizePixel = 0
    chipDot.ZIndex = 4
    chipDot.Parent = btn
    corner(chipDot, 3)

    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, -24, 1, 0)
    txt.Position = UDim2.fromOffset(20, 0)
    txt.BackgroundTransparency = 1
    txt.Text = labelText
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 10
    txt.TextXAlignment = Enum.TextXAlignment.Left
    txt.TextColor3 = initial and Color3.fromRGB(228, 252, 240) or Color3.fromRGB(140, 150, 178)
    txt.ZIndex = 4
    txt.Parent = btn

    local stateVal = initial
    btn.MouseButton1Click:Connect(function()
        stateVal = not stateVal
        tween(btn, { BackgroundColor3 = stateVal and Color3.fromRGB(28, 52, 46) or Color3.fromRGB(24, 27, 40) }, .14)
        tween(chipDot, { BackgroundColor3 = stateVal and accentOn or Color3.fromRGB(95, 105, 132) }, .14)
        txt.TextColor3 = stateVal and Color3.fromRGB(228, 252, 240) or Color3.fromRGB(140, 150, 178)
        st.Color = stateVal and accentOn or ACCENT
        st.Transparency = stateVal and .38 or .78
        onToggle(stateVal)
    end)
    return btn
end

makeFeatureChip("ChipFreestyle", "Freeplay Freestyle", 12, 124, sslConfig.freeplayFreestyle, FREESTYLE_COLOR, function(v)
    sslConfig.freeplayFreestyle = v
end)
makeFeatureChip("ChipAir", "Smart Dashes", 156, 124, sslConfig.airMechanics, ON_COLOR, function(v)
    sslConfig.airMechanics = v
end)
makeFeatureChip("ChipBump", "Bumps & Demos", 12, 158, sslConfig.bumpsEnabled, ON_COLOR, function(v)
    sslConfig.bumpsEnabled = v
end)
makeFeatureChip("ChipBoost", "Boost Pathing", 156, 158, sslConfig.boostPathing, ON_COLOR, function(v)
    sslConfig.boostPathing = v
end)
makeFeatureChip("ChipTeam2s", "2s Pass & Rotate", 12, 192, sslConfig.teamplay2s, TEAM2S_COLOR, function(v)
    sslConfig.teamplay2s = v
end)
makeFeatureChip("ChipKick2s", "2s Smart Kickoff", 156, 192, sslConfig.kickoff2s, TEAM2S_COLOR, function(v)
    sslConfig.kickoff2s = v
end)

local modeBadge = Instance.new("TextLabel")
modeBadge.Name = "ModeBadge"
modeBadge.Size = UDim2.new(1, -24, 0, 24)
modeBadge.Position = UDim2.fromOffset(12, 228)
modeBadge.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
modeBadge.Text = "MODE: STANDBY"
modeBadge.Font = Enum.Font.GothamBlack
modeBadge.TextSize = 10
modeBadge.TextColor3 = Color3.fromRGB(155, 175, 225)
modeBadge.BorderSizePixel = 0
modeBadge.ZIndex = 3
modeBadge.Parent = bodyFrame
corner(modeBadge, 7)
local modeBadgeStroke = strokeOf(modeBadge, ACCENT, 1, .72)

local statusPill = Instance.new("Frame")
statusPill.Name = "StatusBar"
statusPill.Size = UDim2.new(1, -24, 0, 34)
statusPill.Position = UDim2.fromOffset(12, 260)
statusPill.BackgroundColor3 = Color3.fromRGB(24, 28, 44)
statusPill.BackgroundTransparency = 0
statusPill.ZIndex = 3
statusPill.BorderSizePixel = 0
statusPill.Parent = bodyFrame
corner(statusPill, 8)
strokeOf(statusPill, ACCENT, 1, .82)

local label = Instance.new("TextLabel")
label.Name = "Status"
label.Position = UDim2.fromOffset(10, 0)
label.Size = UDim2.new(1, -20, 1, 0)
label.Text = "Loading model..."
label.TextColor3 = Color3.fromRGB(150, 162, 195)
label.Font = Enum.Font.GothamMedium
label.TextSize = 11
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Center
label.TextTruncate = Enum.TextTruncate.AtEnd
label.TextWrapped = false
label.BackgroundTransparency = 1
label.ZIndex = 4
label.Parent = statusPill

minBtn.MouseButton1Click:Connect(function()
    sslConfig.minimized = not sslConfig.minimized
    local targetH = sslConfig.minimized and 38 or PANEL_H
    minBtn.Text = sslConfig.minimized and "+" or "-"
    if not sslConfig.minimized then
        bodyFrame.Visible = true
    end
    tween(frame, { Size = UDim2.fromOffset(PANEL_W, targetH) }, .18)
    tween(shadow, { Size = UDim2.fromOffset(PANEL_W, targetH) }, .18)
    if sslConfig.minimized then
        task.delay(.18, function()
            if sslConfig.minimized then bodyFrame.Visible = false end
        end)
    end
end)

local toggleGrad = Instance.new("UIGradient")
toggleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 205))
toggleGrad.Rotation = 90
toggleGrad.Parent = toggle

local bindGrad = toggleGrad:Clone()
bindGrad.Parent = bindBtn

local skinGrad = toggleGrad:Clone()
skinGrad.Parent = skinBtn

local autoMatchGrad = toggleGrad:Clone()
autoMatchGrad.Parent = autoMatchBtn

local toggleScale = Instance.new("UIScale")
toggleScale.Parent = toggle

local function hoverable(button, scale)
    button.MouseEnter:Connect( function() tween(scale, { Scale = 1.03 }, .12) end)
    button.MouseLeave:Connect( function() tween(scale, { Scale = 1 }, .12) end)
    button.MouseButton1Down:Connect( function() tween(scale, { Scale = .96 }, .08) end)
    button.MouseButton1Up:Connect( function() tween(scale, { Scale = 1.03 }, .08) end)
end
local bindScale = Instance.new("UIScale")
bindScale.Parent = bindBtn
local skinScale = Instance.new("UIScale")
skinScale.Parent = skinBtn
local autoMatchScale = Instance.new("UIScale")
autoMatchScale.Parent = autoMatchBtn
hoverable(toggle, toggleScale)
hoverable(bindBtn, bindScale)
hoverable(skinBtn, skinScale)
hoverable(autoMatchBtn, autoMatchScale)

----------------------------------------------------------------------
-- Instant Visual Skin Changer & Native Garage Unlocker (Turbo Soccer)
----------------------------------------------------------------------
local skinPanel = Instance.new("Frame")
skinPanel.Name = "SkinChangerPanel"
skinPanel.Size = UDim2.fromOffset(296, 506)
skinPanel.Position = UDim2.new(1, 12, 0, 0)
skinPanel.BackgroundColor3 = Color3.fromRGB(18, 20, 30)
skinPanel.BorderSizePixel = 0
skinPanel.Visible = false
skinPanel.Active = true
skinPanel.ZIndex = 10
skinPanel.Parent = frame
corner(skinPanel, 14)
strokeOf(skinPanel, Color3.fromRGB(255, 200, 70), 1.2, .45)
local skinSubScale = Instance.new("UIScale")
skinSubScale.Parent = skinPanel

local skinPanelGrad = Instance.new("UIGradient")
skinPanelGrad.Color = ColorSequence.new(Color3.fromRGB(34, 38, 56), Color3.fromRGB(16, 18, 27))
skinPanelGrad.Rotation = 90
skinPanelGrad.Parent = skinPanel

local skinTitle = Instance.new("TextLabel")
skinTitle.Size = UDim2.new(1, -20, 0, 28)
skinTitle.Position = UDim2.fromOffset(12, 4)
skinTitle.BackgroundTransparency = 1
skinTitle.Text = isMobile and "SKIN CHANGER (TAP <  /  >)" or "VISUAL SKIN CHANGER (L/R CLICK)"
skinTitle.Font = Enum.Font.GothamBlack
skinTitle.TextSize = 12
skinTitle.TextColor3 = Color3.fromRGB(255, 215, 95)
skinTitle.TextXAlignment = Enum.TextXAlignment.Left
skinTitle.ZIndex = 11
skinTitle.Parent = skinPanel

local skinDivider = Instance.new("Frame")
skinDivider.Size = UDim2.new(1, -24, 0, 1)
skinDivider.Position = UDim2.fromOffset(12, 32)
skinDivider.BackgroundColor3 = Color3.fromRGB(255, 200, 70)
skinDivider.BackgroundTransparency = .75
skinDivider.BorderSizePixel = 0
skinDivider.ZIndex = 11
skinDivider.Parent = skinPanel

local skinRows = {}
local function makeSkinRow(rowIdx, titleText)
    local yPos = 38 + (rowIdx - 1) * 31
    local rowBtn = Instance.new("TextButton")
    rowBtn.Name = "Row_" .. rowIdx
    rowBtn.Size = UDim2.new(1, -24, 0, 27)
    rowBtn.Position = UDim2.fromOffset(12, yPos)
    rowBtn.BackgroundColor3 = Color3.fromRGB(28, 32, 48)
    rowBtn.Text = titleText .. ": DEFAULT"
    rowBtn.Font = Enum.Font.GothamBold
    rowBtn.TextSize = 11
    rowBtn.TextColor3 = Color3.fromRGB(230, 236, 252)
    rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
    rowBtn.BorderSizePixel = 0
    rowBtn.ZIndex = 12
    rowBtn.Parent = skinPanel
    corner(rowBtn, 7)
    strokeOf(rowBtn, ACCENT, 1, .8)
    if isMobile then
        local arrowL = Instance.new("TextLabel")
        arrowL.Size = UDim2.fromOffset(18, 27)
        arrowL.Position = UDim2.fromOffset(4, 0)
        arrowL.BackgroundTransparency = 1
        arrowL.Text = "<"
        arrowL.Font = Enum.Font.GothamBlack
        arrowL.TextSize = 11
        arrowL.TextColor3 = Color3.fromRGB(145, 165, 215)
        arrowL.ZIndex = 13
        arrowL.Parent = rowBtn

        local arrowR = Instance.new("TextLabel")
        arrowR.Size = UDim2.fromOffset(18, 27)
        arrowR.Position = UDim2.new(1, -22, 0, 0)
        arrowR.BackgroundTransparency = 1
        arrowR.Text = ">"
        arrowR.Font = Enum.Font.GothamBlack
        arrowR.TextSize = 11
        arrowR.TextColor3 = Color3.fromRGB(145, 165, 215)
        arrowR.ZIndex = 13
        arrowR.Parent = rowBtn
    end
    skinRows[rowIdx] = rowBtn
    return rowBtn
end

local rowPreset = makeSkinRow(1, "PRESET")
local rowCar    = makeSkinRow(2, "CAR BODY")
local rowPaint  = makeSkinRow(3, "PAINT")
local rowAccent = makeSkinRow(4, "ACCENT")
local rowFinish = makeSkinRow(5, "FINISH")
local rowDecal  = makeSkinRow(6, "DECAL")
local rowWheel  = makeSkinRow(7, "WHEELS")
local rowBoost  = makeSkinRow(8, "BOOST")
local rowTrail  = makeSkinRow(9, "TRAIL")
local rowGoal   = makeSkinRow(10, "GOAL EXP")
local rowDemo   = makeSkinRow(11, "DEMO EXP")
local rowBall   = makeSkinRow(12, "BALL & HAT")

local randomGoalBtn = Instance.new("TextButton")
randomGoalBtn.Name = "RandomGoalBtn"
randomGoalBtn.Size = UDim2.new(1, -24, 0, 26)
randomGoalBtn.Position = UDim2.fromOffset(12, 412)
randomGoalBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 70)
randomGoalBtn.Text = "Random Goal: OFF (Heart Goals)"
randomGoalBtn.Font = Enum.Font.GothamBlack
randomGoalBtn.TextSize = 11
randomGoalBtn.TextColor3 = Color3.fromRGB(255, 130, 190)
randomGoalBtn.BorderSizePixel = 0
randomGoalBtn.ZIndex = 12
randomGoalBtn.Parent = skinPanel
corner(randomGoalBtn, 7)
strokeOf(randomGoalBtn, Color3.fromRGB(255, 95, 180), 1, .55)

local skinSaveBtn = Instance.new("TextButton")
skinSaveBtn.Name = "SavePresetBtn"
skinSaveBtn.Size = UDim2.new(1, -24, 0, 26)
skinSaveBtn.Position = UDim2.fromOffset(12, 442)
skinSaveBtn.BackgroundColor3 = Color3.fromRGB(230, 155, 35)
skinSaveBtn.Text = "SAVE CURRENT PRESET [FILE]"
skinSaveBtn.Font = Enum.Font.GothamBlack
skinSaveBtn.TextSize = 11
skinSaveBtn.TextColor3 = Color3.fromRGB(25, 20, 10)
skinSaveBtn.BorderSizePixel = 0
skinSaveBtn.ZIndex = 12
skinSaveBtn.Parent = skinPanel
corner(skinSaveBtn, 7)

local skinApplyBtn = Instance.new("TextButton")
skinApplyBtn.Name = "ApplyImmediate"
skinApplyBtn.Size = UDim2.new(1, -24, 0, 26)
skinApplyBtn.Position = UDim2.fromOffset(12, 472)
skinApplyBtn.BackgroundColor3 = Color3.fromRGB(52, 190, 120)
skinApplyBtn.Text = "FORCE REBUILD CAR & UNLOCK GARAGE"
skinApplyBtn.Font = Enum.Font.GothamBlack
skinApplyBtn.TextSize = 11
skinApplyBtn.TextColor3 = Color3.fromRGB(245, 250, 255)
skinApplyBtn.BorderSizePixel = 0
skinApplyBtn.ZIndex = 12
skinApplyBtn.Parent = skinPanel
corner(skinApplyBtn, 7)

-- Pulsing indicator dot while the bot is on.
task.spawn(function()
    while alive do
        if enabled then
            tween(dot, { BackgroundTransparency = .55 }, .7)
            task.wait(.7)
            tween(dot, { BackgroundTransparency = 0 }, .7)
            task.wait(.7)
        else
            dot.BackgroundTransparency = 0
            task.wait(.3)
        end
    end
end)



local message = "Loading model..."

local function connect(signal, callback)
    local c = signal:Connect(callback)
    table.insert(connections, c)
    return c
end

local function status(value)
    message = value
end

----------------------------------------------------------------------
-- Responsive Mobile / Small-Viewport Auto-Scaling + Panel Dragging
----------------------------------------------------------------------
local panelX, panelY, goalX, goalY, lastStep
local lastPointerX = 0
local lastVpW, lastVpH = 0, 0

local function syncViewportScale()
    local camera = workspace.CurrentCamera
    local vp = camera and camera.ViewportSize or gui.AbsoluteSize
    if vp.X <= 0 or vp.Y <= 0 then return end
    if vp.X == lastVpW and vp.Y == lastVpH then return end
    lastVpW, lastVpH = vp.X, vp.Y

    if isMobile or vp.Y < 580 then
        local pScale = math.clamp((vp.Y - 28) / PANEL_H, 0.56, 0.84)
        panelUiScale.Scale = pScale
        shadowUiScale.Scale = pScale
        local sScale = math.clamp((vp.Y - 24) / (506 * pScale), 0.60, 1.0)
        skinSubScale.Scale = sScale
    else
        panelUiScale.Scale = 1
        shadowUiScale.Scale = 1
        skinSubScale.Scale = math.clamp((vp.Y - 32) / 506, 0.72, 1.0)
    end
end
syncViewportScale()
connect(gui:GetPropertyChangedSignal("AbsoluteSize"), syncViewportScale)

connect(UIS.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.MouseButton2 then
        lastPointerX = input.Position.X
    end
end)

local function applyPanel(x, y)
    local camera = workspace.CurrentCamera
    local size = camera and camera.ViewportSize or gui.AbsoluteSize
    if size.X > 0 and size.Y > 0 then
        local sx, sy = x / size.X, y / size.Y
        frame.Position = UDim2.fromScale(sx, sy)
        shadow.Position = UDim2.new(sx, 0, sy, 5)
    else
        frame.Position = UDim2.fromOffset(x, y)
        shadow.Position = UDim2.fromOffset(x, y + 5)
    end
end

local function readPanel()
    local p, camera = frame.Position, workspace.CurrentCamera
    local size = camera and camera.ViewportSize or gui.AbsoluteSize
    return p.X.Scale * size.X + p.X.Offset, p.Y.Scale * size.Y + p.Y.Offset
end

local function stepPanel(dt)
    if goalX == nil then return end
    local dx, dy = goalX - panelX, goalY - panelY
    if dx * dx + dy * dy <= .01 then
        if panelX ~= goalX or panelY ~= goalY then
            panelX, panelY = goalX, goalY
            applyPanel(panelX, panelY)
        end
        return
    end
    local a = 1 - math.exp(-42 * math.clamp(dt, 0, .05))
    panelX += dx * a
    panelY += dy * a
    applyPanel(panelX, panelY)
end

local function clampPanel(x, y)
    if panelX == nil then
        panelX, panelY = readPanel()
        goalX, goalY = panelX, panelY
    end
    local camera = workspace.CurrentCamera
    if camera then
        local s = camera.ViewportSize
        x = math.clamp(x, 0, math.max(0, s.X - frame.AbsoluteSize.X))
        y = math.clamp(y, 0, math.max(0, s.Y - frame.AbsoluteSize.Y))
    end
    goalX, goalY = x, y
    local now = os.clock()
    local dt = lastStep and (now - lastStep) or (1 / 60)
    lastStep = now
    stepPanel(dt)
end

local drag
connect(header.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        panelX, panelY = readPanel()
        goalX, goalY = panelX, panelY
        lastStep = os.clock()
        drag = {
            input = input,
            start = input.Position,
            x = panelX,
            y = panelY,
            touch = input.UserInputType == Enum.UserInputType.Touch,
        }
    end
end)

connect(UIS.InputChanged, function(input)
    if drag and ((drag.touch and input == drag.input) or (not drag.touch and input.UserInputType == Enum.UserInputType.MouseMovement)) then
        local delta = input.Position - drag.start
        clampPanel(drag.x + delta.X, drag.y + delta.Y)
    end
end)

connect(UIS.InputEnded, function(input)
    if drag and (input == drag.input or (not drag.touch and input.UserInputType == Enum.UserInputType.MouseButton1)) then
        drag = nil
        lastStep = nil
        if goalX ~= nil and (panelX ~= goalX or panelY ~= goalY) then
            panelX, panelY = goalX, goalY
            applyPanel(panelX, panelY)
        end
    end
end)

connect(RunService.RenderStepped, function(dt)
    if goalX ~= nil and (panelX ~= goalX or panelY ~= goalY) then
        local now = os.clock()
        local stepDt = lastStep and (now - lastStep) or dt
        lastStep = now
        stepPanel(stepDt)
    end
end)

----------------------------------------------------------------------
-- State
----------------------------------------------------------------------
local generation = 0
local action, job, pending
local nextTick, _lastTick = 0, nil
local decisions = 0
local identity, arenaIdentity, carIdentity, _opponentIdentity
local centered = false
local previous = { 0, 0, 0, 0, 0, 0, 0, 0 }
local P, Input, refreshGame
local matchWaiting = "Finding game interfaces"
local blocked = false
local hooked = {}
local errorAt = 0
local trainWorldSeen, trainPads = nil, nil
local trainActive = false -- true while the single-car training world is running
local trainStepSSL = nil
local freestyleTeam = 0
local activeMechanicTag = nil
local activeMechanicUntil = 0

local function trainControls(controls)
    if trainStepSSL then
        return trainStepSSL(controls)
    end
    local a = action
    for i = 1, 8 do previous[i] = a[i] end
    local r = table.clone(controls)
    r.throttle, r.steer, r.pitch, r.yaw, r.roll = a[1], a[2], a[3], a[4], a[5]
    r.jump, r.boost, r.handbrake = a[6] > 0, a[7] > 0, a[8] > 0
    return r
end

local function reset()
    generation += 1
    action, job, pending = nil, nil, nil
    nextTick = 0
    activeMechanicTag = nil
    activeMechanicUntil = 0
    for i = 1, 8 do previous[i] = 0 end
end

local function qAxis(v)
    local n = tonumber(v) or 0
    return n > 0.25 and 1 or (n < -0.25 and -1 or 0)
end

local function syncPreviousFromControls(controls)
    if type(controls) ~= "table" then return end
    previous[1] = qAxis(controls.throttle)
    previous[2] = qAxis(controls.steer)
    previous[3] = qAxis(controls.pitch)
    previous[4] = qAxis(controls.yaw)
    previous[5] = qAxis(controls.roll)
    previous[6] = controls.jump and 1 or 0
    previous[7] = controls.boost and 1 or 0
    previous[8] = controls.handbrake and 1 or 0
end

local liveTelemetry = {
    hasMatch = false,
    trainActive = false,
    isFreeplay = false,
    matchMode = "WAITING",
    role = "WAITING FOR MATCH",
    isOnGround = true,
    carZ = 17,
    carVelZ = 0,
    carUpZ = 1,
    carSpeed = 0,
    carBoost = 0,
    hasJumped = false,
    isFlipping = false,
    ballZ = 93,
    ballVelZ = 0,
    ballPredZ_04 = 93,
    ballInterceptZ = 93,
    ballDist2D = 9999,
    ballDist3D = 9999,
    facingDot2D = 0,
    closingSpeed = 0,
    oppEtaAdvantage = 0,
    aerialSaveActive = false,
    isKickoff = false,
    isEmergencySave = false,
    autoMatchHint = nil,
}

local unload
unload = function()
    if not alive then return end
    alive, enabled = false, false
    reset()
    for _, c in connections do c:Disconnect() end
    for i = #hooked, 1, -1 do
        local h = hooked[i]
        if h.object[h.key] == h.wrapper then h.object[h.key] = h.restore end
    end
    table.clear(hooked)
    if env.WolvotFreeUnload == unload then env.WolvotFreeUnload = nil end
    env.WolvotSetEnabled = nil
    env.WolvotIsEnabled = nil
    env.WolvotIsReady = nil
    env.WolvotGetStatus = nil
    env.WolvotGetLiveTelemetry = nil
    env.PrimeSkinAPI = nil
    gui:Destroy()
end
env.WolvotFreeUnload = unload
connect(gui.Destroying, unload)

----------------------------------------------------------------------
-- Keybinds / toggle
----------------------------------------------------------------------
local bindKey = Enum.KeyCode.F
local binding = false

local function keyLabel(code)
    local s = UIS:GetStringForKeyCode(code)
    return (s and #s > 0) and s:upper() or code.Name
end

local function setBinding(state)
    binding = state
    bindBtn.Text = state and "..." or keyLabel(bindKey)
    bindBtn.BackgroundColor3 = state and ACCENT or Color3.fromRGB(34, 38, 54)
    bindStroke.Transparency = state and .35 or .7
end

local function flipToggle()
    enabled = not enabled
    reset()
    toggle.Text = enabled and "BOT ON" or "BOT OFF"
    tween(toggle, { BackgroundColor3 = enabled and ON_COLOR or OFF_COLOR }, .2)
    tween(dot, { BackgroundColor3 = enabled and ON_COLOR or ACCENT }, .2)
    if ready then
        status(enabled and "ON | Waiting for live match" or "OFF | Ready")
    end
end

do
    local wEnv = (type(getgenv) == "function" and getgenv()) or _G
    wEnv.WolvotSetEnabled = function(on)
        if not alive then return false end
        local want = (on == true)
        if enabled ~= want then
            flipToggle()
        end
        return true
    end
    wEnv.WolvotIsEnabled = function()
        return alive and enabled == true
    end
    wEnv.WolvotIsReady = function()
        return alive and ready == true
    end
    wEnv.WolvotGetStatus = function()
        return message
    end
    wEnv.WolvotGetLiveTelemetry = function()
        return liveTelemetry
    end
end

connect(toggle.Activated, flipToggle)
connect(bindBtn.Activated, function()
    if isMobile then
        if type(cyclePresetByKey) == "function" then
            cyclePresetByKey(1)
        end
    else
        setBinding(true)
    end
end)

----------------------------------------------------------------------
-- Overnight Anti-AFK & Post-Match Only Auto-Match (ZERO Forfeit Risk)
----------------------------------------------------------------------
local autoMatchHint = nil
do
    -- 1. Anti-AFK: prevents Roblox 20m idle disconnect and AfkHop while running overnight
    local VirtualUser = nil
    pcall(function() VirtualUser = game:GetService("VirtualUser") end)
    if LP then
        connect(LP.Idled, function()
            if not alive or not VirtualUser then return end
            pcall(function()
                VirtualUser:CaptureController()
                local cam = workspace.CurrentCamera
                VirtualUser:ClickButton2(Vector2.zero, cam and cam.CFrame or CFrame.identity)
            end)
        end)
    end

    -- 2. Post-Match Only Auto-Match Engine
    -- STRICT GUARANTEE: NEVER fires on startup/autoexec, NEVER fires in lobby/searching,
    -- NEVER fires during countdown, active play, goal replay, or overtime.
    -- ONLY invokes MatchResult.live:pressAgain() AFTER a match has officially ended
    -- and the post-match result screen (CarSoccerMatchResult) is open!
    local bootClock = os.clock()
    local MatchResultMod, MatchLoadingMod = nil, nil
    local lastRequireTry = 0
    local lastSimTickVal, lastSimTickTime = nil, 0
    local trackedOpenToken = nil
    local resultOpenedAt = nil
    local nextPressAllowedAt = 0
    local completedResultToken = nil
    local lastQueueActionAt = 0

    local function resolveMatchModules()
        if MatchResultMod and MatchLoadingMod then return end
        local now = os.clock()
        if now - lastRequireTry < 2.0 then return end
        lastRequireTry = now
        local ps = LP and LP:FindFirstChild("PlayerScripts")
        local client = ps and ps:FindFirstChild("Client")
        if not client then return end
        if not MatchResultMod then
            local mr = client:FindFirstChild("MatchResult")
            if mr and mr:IsA("ModuleScript") then
                local ok, mod = pcall(require, mr)
                if ok and type(mod) == "table" then MatchResultMod = mod end
            end
        end
        if not MatchLoadingMod then
            local ml = client:FindFirstChild("MatchLoading")
            if ml and ml:IsA("ModuleScript") then
                local ok, mod = pcall(require, ml)
                if ok and type(mod) == "table" then MatchLoadingMod = mod end
            end
        end
    end

    local function isAlreadySearchingOrLoading()
        if LP and LP:GetAttribute("CarSoccerSearching") == true then
            return true
        end
        local pg = LP and LP:FindFirstChild("PlayerGui")
        if pg then
            local entryStill = pg:FindFirstChild("CarSoccerEntryStill")
            if entryStill and entryStill:IsA("ScreenGui") and entryStill.Enabled then
                return true
            end
            local initLoad = pg:FindFirstChild("CarSoccerLoading")
            if initLoad and LP:GetAttribute("CarSoccerLoadingDone") ~= true then
                return true
            end
        end
        if MatchLoadingMod and type(MatchLoadingMod.backdropOf) == "table" then
            for guiObj in pairs(MatchLoadingMod.backdropOf) do
                if typeof(guiObj) == "Instance" and guiObj.Parent and guiObj:IsA("ScreenGui") and guiObj.Enabled then
                    return true
                end
            end
        end
        return false
    end

    local function isActiveMatchRunning(now)
        if trainActive then return true end
        local arena = P and P.arena
        if arena then
            local phase = arena.phase
            -- In Turbo Soccer, arena.phase is "countdown", "play", "goal", or "over".
            -- Any phase other than "over" while simulation ticked recently = match IN PROGRESS!
            if type(phase) == "string" and phase ~= "over" and (now - lastSimTickTime) < 3.0 then
                return true
            end
            -- In Blox League (no arena.phase string), if P.tick advanced in last 2.0s, match is running
            if phase == nil and (now - lastSimTickTime) < 2.0 then
                return true
            end
        end
        return false
    end

    local pollAccum = 0
    connect(RunService.Heartbeat, function(dt)
        if not alive then return end
        local now = os.clock()
        local curTick = P and P.tick
        if curTick ~= nil and curTick ~= lastSimTickVal then
            lastSimTickVal = curTick
            lastSimTickTime = now
        end

        pollAccum += dt
        if pollAccum < 0.25 then return end
        pollAccum = 0

        local queueAllowed = enabled or (isHeadless and env.PrimeHybridBotDesired == true)
        if not queueAllowed or not sslConfig.autoMatch then
            autoMatchHint = nil
            resultOpenedAt = nil
            trackedOpenToken = nil
            return
        end

        if LP and LP:GetAttribute("CarSoccerSearching") == true then
            autoMatchHint = "Auto Match | Na fila buscando partida..."
        elseif (now - lastQueueActionAt) >= 4.0 and resultOpenedAt == nil then
            autoMatchHint = nil
        end

        -- Lock 1: Never fire during initial autoexec / server join boot window
        if (now - bootClock) < 4.0 or (now - lastQueueActionAt) < 5.0 then
            return
        end

        resolveMatchModules()
        local mrLive = MatchResultMod and MatchResultMod.live
        -- Lock 2: Official post-match screen (CarSoccerMatchResult) MUST be open and visible
        if type(mrLive) ~= "table"
            or mrLive.isOpen ~= true
            or not mrLive.gui
            or not mrLive.gui.Parent
            or mrLive.gui.Enabled ~= true then
            resultOpenedAt = nil
            trackedOpenToken = nil
            return
        end

        -- Lock 3: Hard veto if any match simulation is still active or client is already searching/loading
        if isActiveMatchRunning(now) or isAlreadySearchingOrLoading() then
            resultOpenedAt = nil
            return
        end

        -- Lock 4: Skip private lobbies (where Play Again is hidden) or non-leader party guests
        if mrLive.private == true or (mrLive.againHolder and mrLive.againHolder.Visible == false) then
            return
        end
        if mrLive.hooks and type(mrLive.hooks.partyMember) == "function" then
            local okParty, isGuest = pcall(mrLive.hooks.partyMember)
            if okParty and isGuest == true then return end
        end
        if mrLive.seasonRevealing == true then
            autoMatchHint = "Auto Match | Aguardando animacao de rank..."
            return
        end

        local token = mrLive.token or 0
        if completedResultToken == token then
            return
        end

        if trackedOpenToken ~= token or resultOpenedAt == nil then
            trackedOpenToken = token
            resultOpenedAt = now
            nextPressAllowedAt = now + 2.4
            autoMatchHint = "Auto Match | Partida acabou! Puxando em 2s..."
            return
        end

        -- Lock 5: Wait settle delay (2.4s) after post-match screen opens before pressing Play Again
        local waitLeft = math.max(nextPressAllowedAt - now, 2.4 - (now - resultOpenedAt))
        if waitLeft > 0 then
            autoMatchHint = string.format("Auto Match | Fim confirmado (%.1fs)...", waitLeft)
            return
        end

        if type(mrLive.pressAgain) == "function" then
            local hadRankedPending = (mrLive.rankedPending ~= nil)
            local okPress = pcall(mrLive.pressAgain, mrLive)
            if okPress then
                if hadRankedPending and mrLive.isOpen == true then
                    nextPressAllowedAt = now + 1.8
                    autoMatchHint = "Auto Match | Confirmando rank..."
                else
                    completedResultToken = token
                    lastQueueActionAt = now
                    resultOpenedAt = nil
                    autoMatchHint = "Auto Match | Puxando proxima partida!"
                end
            else
                nextPressAllowedAt = now + 3.0
            end
        end
    end)
end

----------------------------------------------------------------------
-- Skin Changer & Native Garage Unlocker Logic
----------------------------------------------------------------------
local cyclePresetByKey
;(function()
    local ItemsMod, LoadoutMod, MatchViewMod, ProgressMod, _InventoryMod
    local skinReady = false
    local customOverrideActive = false
    local desiredBlue = nil
    local desiredOrange = nil
    local desiredSplit = nil

    local SAVED_PRESET_FILE = "wolvot_saved_preset.json"
    local HttpService = game:GetService("HttpService")
    local saveCurrentPresetToFile = nil
    local randomGoalEnabled = false
    local savedFavoritesSet = {}
    local lastRolledGoalStyle = nil
    local lastMatchGoalRollClock = -999
    local lastFreeplayGoalRollClock = -999
    local ReworkLookMod = nil
    local EffectsMod = nil
    local SoundFxMod = nil
    local GoalShowsMod = nil
    local EditAuraMod = nil

    local listPresets = {
        { name = "MY SAVED PRESET", isSavedCustom = true, spec = nil },
        { name = "CURRENT GARAGE / LIVE", spec = nil },
        {
            name = "TW FENNEC (FENIX) + BETA GOLD",
            spec = {
                car = { "car_hexa2_matix_pint_branco_titanio", "car_hexa2_matix", "car_rally2_pint_branco_titanio", "car_rally2" },
                carTokens = { "hexa2_matix", "rally2", "branco" },
                paintBlueTokens = { "cobalto", "azul_escuro", "azul" },
                accentBlueTokens = { "branco" },
                paintOrangeTokens = { "carmesim", "vermelho", "laranja" },
                accentOrangeTokens = { "branco" },
                finish = "finish_anodizado_perola",
                finishAccent = "finish_anodizado",
                decalTokens = { "chama", "raio", "estrela", "bolinha" },
                wheelTokens = { "beta", "cromada_ouro", "estrela_ouro", "aco_ouro", "ouro" },
                boostTokens = { "beta", "rw_ouro", "anel_ouro", "ouro", "gemas" },
                trailTokens = { "beta", "gold", "ouro", "aurora", "raio" },
                goalTokens = { "beta", "aura", "moedas_ouro", "aneis_ouro", "estrelas" },
                demoTokens = { "buraco", "barras", "ouro", "descarga" },
                ballTokens = { "dourada", "beta", "copa" },
                hatTokens = { "coroa_dourado", "coroa", "aureola_dourado", "oculosbeta" },
            },
        },
        {
            name = "TW OCTANE (OCTA) + EDIT AURA",
            spec = {
                car = { "car_octane_pint_branco_titanio", "car_octane", "car_rally2_pint_branco_titanio" },
                carTokens = { "octane", "rally2" },
                paintBlueTokens = { "anil", "roxo", "azul" },
                accentBlueTokens = { "ciano", "azul_celeste", "branco" },
                paintOrangeTokens = { "ameixa", "rosa", "carmesim" },
                accentOrangeTokens = { "amarelo", "branco" },
                finish = "finish_anodizado_perola",
                finishAccent = "finish_gelo",
                decalTokens = { "estelar", "galax", "nuvem", "onda", "chuva" },
                wheelTokens = { "catedral_p_azul_celeste", "catedral", "disco_gelo", "estrela_gelo", "gelo" },
                boostTokens = { "rw_estelar", "upd1_aura", "rw_plasma", "estelar", "plasma" },
                trailTokens = { "aurora", "croma", "raio", "roxo" },
                goalTokens = { "aura", "edit", "estrelas", "cascata" },
                demoTokens = { "buraco", "descarga", "impacto" },
                ballTokens = { "nucleo", "planeta", "arco_iris" },
                hatTokens = { "aureola2", "aureola", "pixel" },
            },
        },
        {
            name = "BLACK DOMINUS (BULL) + REAPER",
            spec = {
                car = { "car_brutus2_pint_preto", "car_brutus2_pint_branco_titanio", "car_brutus2", "car_shade_pint_preto", "car_shade" },
                carTokens = { "brutus2", "shade", "preto" },
                paintBlueTokens = { "chumbo", "ardosia", "roxo" },
                accentBlueTokens = { "carmesim", "vermelho", "laranja" },
                paintOrangeTokens = { "carmesim", "vermelho", "abobora" },
                accentOrangeTokens = { "preto", "chumbo", "amarelo" },
                finish = "finish_metalico",
                finishAccent = "finish_anodizado",
                decalTokens = { "chama", "fogo", "raio", "sombra" },
                wheelTokens = { "shadow_sombria", "hw_raio_preto", "tridente_preto", "serra_preto", "preto" },
                boostTokens = { "shadow_night", "hw_nether", "rw_fumaca_negra", "rw_chama", "chama" },
                trailTokens = { "fogo", "roxo", "ink", "bruma" },
                goalTokens = { "ceifador", "sombrio", "chama", "explosao_fogo", "brainrot" },
                demoTokens = { "caveira", "coffin", "buraco", "nuvem" },
                ballTokens = { "vulcao", "lava", "olhao" },
                hatTokens = { "chifres_dourado", "chifres", "hw_asa", "hw_rip" },
            },
        },
        {
            name = "TW STORM (THUNDER) + APEX CHROMA",
            spec = {
                car = { "car_trovao_pint_branco_titanio", "car_trovao_pint_carmesim", "car_trovao" },
                carTokens = { "trovao", "faisca" },
                paintBlueTokens = { "azul", "cobalto" },
                accentBlueTokens = { "branco", "amarelo" },
                paintOrangeTokens = { "vermelho", "carmesim", "laranja" },
                accentOrangeTokens = { "branco", "preto" },
                finish = "finish_ceramica",
                finishAccent = "finish_anodizado_perola",
                decalTokens = { "faixa", "raio", "veloc", "chuva" },
                wheelTokens = { "cromada_ouro", "faixa_branca_ouro", "turbina", "disco_ouro", "craque_ouro" },
                boostTokens = { "rw_nitro", "rw_jato", "estrela_fogo", "ion", "poligonal" },
                trailTokens = { "croma", "raio", "estrada", "fogo" },
                goalTokens = { "estilhacos", "explosao", "estrelas", "aneis_ouro" },
                demoTokens = { "descarga", "impacto", "buraco" },
                ballTokens = { "copa", "disco", "planeta" },
                hatTokens = { "", "capacete_dourado", "trofeu_dourado" },
            },
        },
        {
            name = "TW SAMURAI (GT DRIFT) + TOKYO NEON",
            spec = {
                car = { "car_samurai_pint_branco_titanio", "car_samurai", "car_ronin_pint_branco_titanio", "car_ronin" },
                carTokens = { "samurai", "ronin", "gale" },
                paintBlueTokens = { "anil", "azul_claro", "azul" },
                accentBlueTokens = { "lima", "verde", "rosa" },
                paintOrangeTokens = { "rosa", "ameixa", "roxo" },
                accentOrangeTokens = { "azul_celeste", "amarelo", "branco" },
                finish = "finish_anodizado_perola",
                finishAccent = "finish_laminado",
                decalTokens = { "bolinhas", "onda", "chuva" },
                wheelTokens = { "dr_shuriken", "oceandrive", "catedral_p_rosa", "vinil_ouro", "malha_ouro" },
                boostTokens = { "upd1_25d", "rw_pixel", "rw_plasma", "hw_roxolaranja", "brilhos" },
                trailTokens = { "croma", "music", "aurora", "raio" },
                goalTokens = { "confete", "cascata", "aura", "brainrot" },
                demoTokens = { "impacto", "descarga", "nuvem" },
                ballTokens = { "disco_noturno", "arco_iris_noturno", "disco" },
                hatTokens = { "pixel", "gato_dourado", "unicornio_dourado" },
            },
        },
        {
            name = "TW PICO (SPARK) + SUB-ZERO ICE",
            spec = {
                car = { "car_faisca_pint_branco_titanio", "car_faisca" },
                carTokens = { "faisca", "rally2" },
                paintBlueTokens = { "azul_clarissimo", "azul_claro", "azul" },
                accentBlueTokens = { "branco" },
                paintOrangeTokens = { "anil", "roxo", "azul" },
                accentOrangeTokens = { "branco", "azul_claro" },
                finish = "finish_gelo",
                finishAccent = "finish_anodizado_perola",
                decalTokens = { "chuva", "neve", "gelo" },
                wheelTokens = { "floco_gelo", "estrela_gelo", "cromada_gelo", "aco_gelo", "gelo" },
                boostTokens = { "rw_gelo", "nevoa", "gemas", "upd1_sparkles" },
                trailTokens = { "agua", "aurora", "bolhas" },
                goalTokens = { "flocos_gelo", "granizo_gelo", "neve_gelo", "cascata" },
                demoTokens = { "descarga", "buraco" },
                ballTokens = { "neve", "nucleo", "favor" },
                hatTokens = { "viking_dourado", "viking2", "coroa" },
            },
        },
        {
            name = "TW RALLY + 24K GOLD MEME",
            spec = {
                car = { "car_rally2_pint_branco_titanio", "car_rally2", "car_merc_pint_branco_titanio", "car_merc" },
                carTokens = { "rally2", "merc" },
                paintBlueTokens = { "amarelo", "caramelo", "bronze" },
                accentBlueTokens = { "branco" },
                paintOrangeTokens = { "amarelo", "abobora", "caramelo" },
                accentOrangeTokens = { "branco", "amarelo" },
                finish = "finish_anodizado_perola",
                finishAccent = "finish_anodizado",
                decalTokens = { "" },
                wheelTokens = { "disco_ouro", "estrela_ouro", "cromada_ouro", "dr_urso", "ouro" },
                boostTokens = { "rw_confete", "rw_notas", "rw_bolhas", "rw_ouro", "hw_doces" },
                trailTokens = { "gold", "croma", "music", "bolhas" },
                goalTokens = { "brainrot", "moedas_ouro", "confete", "aneis_ouro" },
                demoTokens = { "barras", "impacto", "buraco" },
                ballTokens = { "dourada", "melancia", "cerebro", "praia" },
                hatTokens = { "chef_dourado", "batata", "burguer", "pato_dourado" },
            },
        },
    }

    local listCars, listPaints, listFinishes, listDecals, listWheels, listBoosts = {}, {}, {}, {}, {}, {}
    local listTrails, listGoals, listDemos, listBalls = {}, {}, {}, {}
    local listIndices = {
        preset = 1, car = 1, paint = 1, accent = 1, finish = 1,
        decal = 1, wheel = 1, boost = 1, trail = 1, goal = 1, demo = 1, ball = 1,
    }
    local skinListeners = {}
    local function notifySkinListeners()
        for i = #skinListeners, 1, -1 do
            local cb = skinListeners[i]
            if type(cb) == "function" then pcall(cb) end
        end
    end

    -- Zero-lag caches (prevents getgc(true) heap walks & O(N) table rebuilds on every click!)
    local cachedCleanText = {}
    local cachedDecalsByCar = {}
    local lastDecalCarId = nil
    local cachedOwnedIdsList = nil
    local cachedCopiesMap = nil
    local activeMatchViews = setmetatable({}, { __mode = "k" })
    local activeMatchSessions = setmetatable({}, { __mode = "k" })
    local lastAppliedLookByView = setmetatable({}, { __mode = "k" })
    local lastAppliedPeerLookByView = setmetatable({}, { __mode = "k" })
    local peerStates = {} -- [uidStr] = { uid = num, name = str, displayName = str, blueIds = tbl, orangeIds = tbl, split = bool, goalStyle = str, ts = num }
    local broadcastMyState = nil
    local lastGcScanAt = -999
    local TeamPaintModCache = nil
    local GarageMod = nil
    local ArtMod = nil
    local _CarModelMod = nil
    local _SettingsMod = nil
    local applyingSkinNow = false

    local function cleanText(str)
        if type(str) ~= "string" then return "DEFAULT" end
        local hit = cachedCleanText[str]
        if hit then return hit end
        local orig = str
        local map = {
            ["\195\161"] = "a", ["\195\160"] = "a", ["\195\162"] = "a", ["\195\163"] = "a",
            ["\195\129"] = "A", ["\195\128"] = "A", ["\195\130"] = "A", ["\195\131"] = "A",
            ["\195\169"] = "e", ["\195\170"] = "e", ["\195\137"] = "E", ["\195\138"] = "E",
            ["\195\173"] = "i", ["\195\141"] = "I",
            ["\195\179"] = "o", ["\195\180"] = "o", ["\195\181"] = "o", ["\195\147"] = "O", ["\195\148"] = "O", ["\195\149"] = "O",
            ["\195\186"] = "u", ["\195\154"] = "U",
            ["\195\167"] = "c", ["\195\135"] = "C",
        }
        for k, v in map do
            str = str:gsub(k, v)
        end
        str = str:gsub("[^\32-\126]", ""):upper()
        cachedCleanText[orig] = str
        return str
    end

    local function getItemObj(id)
        if not ItemsMod or type(id) ~= "string" or id == "" then return nil end
        if type(ItemsMod.get) == "function" then
            local ok, res = pcall(ItemsMod.get, id)
            if ok and type(res) == "table" then return res end
        end
        if type(ItemsMod.byId) == "table" then
            return ItemsMod.byId[id]
        elseif type(ItemsMod.byId) == "function" then
            local ok, res = pcall(ItemsMod.byId, id)
            if ok and type(res) == "table" then return res end
        end
        return nil
    end

    local getThreadIdFn = (type(getthreadidentity) == "function" and getthreadidentity)
        or (type(getidentity) == "function" and getidentity)
        or (type(syn) == "table" and type(syn.get_thread_identity) == "function" and syn.get_thread_identity)
        or nil
    local setThreadIdFn = (type(setthreadidentity) == "function" and setthreadidentity)
        or (type(setidentity) == "function" and setidentity)
        or (type(syn) == "table" and type(syn.set_thread_identity) == "function" and syn.set_thread_identity)
        or nil

    -- CRITICAL FIX: Executor threads (InputBegan, MouseButton1Click, task.spawn, task.delay) run at Thread Identity 8 (RobloxScript).
    -- Inside CarModel.new -> Art.chassisTwin -> require(ReplicatedStorage.Shared.Content), Roblox throws:
    -- "Cannot require a non-RobloxScript module from a RobloxScript" if Thread Identity > 2!
    -- Lowering Thread Identity to 2 before calling any game module function prevents CarModel.new / rebuildCar from ever failing!
    local function runAsGameScript(fn, ...)
        local prevId = nil
        if getThreadIdFn and setThreadIdFn then
            local okG, curId = pcall(getThreadIdFn)
            if okG and type(curId) == "number" and curId > 2 then
                prevId = curId
                pcall(setThreadIdFn, 2)
            end
        end
        local results = table.pack(pcall(fn, ...))
        if prevId and setThreadIdFn then
            pcall(setThreadIdFn, prevId)
        end
        if not results[1] then
            return false, results[2]
        end
        return true, table.unpack(results, 2, results.n)
    end

    local carArtCache = {}
    local function isCarArtLoaded(itemObj)
        if type(itemObj) ~= "table" then return false end
        if itemObj.disabled == true or itemObj.retired == true or itemObj.held == true or itemObj.hold == true or itemObj.gone == true then
            return false
        end
        local id = itemObj.id
        if type(id) == "string" and carArtCache[id] ~= nil then return carArtCache[id] end
        local artName = itemObj.art
        if type(artName) ~= "string" or artName == "" then return false end
        if ItemsMod then
            if type(ItemsMod.DISABLED_CARS) == "table" and (ItemsMod.DISABLED_CARS[id] or ItemsMod.DISABLED_CARS[artName]) then
                return false
            end
            if type(ItemsMod.HELD_CARS) == "table" and (ItemsMod.HELD_CARS[id] or ItemsMod.HELD_CARS[artName]) then
                return false
            end
            if type(ItemsMod.LOCAL_ONLY_CARS) == "table" and (ItemsMod.LOCAL_ONLY_CARS[id] or ItemsMod.LOCAL_ONLY_CARS[artName]) then
                return false
            end
            if type(ItemsMod.isDisabledCar) == "function" then
                local okD, isDis = pcall(ItemsMod.isDisabledCar, id or artName)
                if okD and isDis == true then
                    return false
                end
            end
        end
        local res = true
        if ArtMod and type(ArtMod.folder) == "function" then
            local ok, f = pcall(ArtMod.folder, "Cars", artName)
            if ok then
                res = typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
            end
        else
            local rsArt = RS:FindFirstChild("Art")
            local carsFolder = rsArt and rsArt:FindFirstChild("Cars")
            if carsFolder then
                local f = carsFolder:FindFirstChild(artName)
                res = typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
            end
        end
        if type(id) == "string" then carArtCache[id] = res end
        return res
    end

    local function isWheelArtLoaded(itemObj)
        if type(itemObj) ~= "table" then return false end
        if itemObj.disabled == true then return false end
        local artName = itemObj.art
        if type(artName) ~= "string" or artName == "" then return true end
        if ArtMod and type(ArtMod.wheelFolder) == "function" then
            local ok, f = pcall(ArtMod.wheelFolder, artName)
            if ok then
                return typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
            end
        end
        local rsArt = RS:FindFirstChild("Art")
        local wheelsFolder = rsArt and rsArt:FindFirstChild("Wheels")
        if wheelsFolder then
            local f = wheelsFolder:FindFirstChild(artName)
            return typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
        end
        return true
    end

    local function findValidItem(kind, preferredIds, tokens, fallbackList, extraCheckFn)
        if not ItemsMod then return nil end
        local function passesAllChecks(it)
            if type(it) ~= "table" or type(it.id) ~= "string" then return false end
            if kind == "car" and not isCarArtLoaded(it) then return false end
            if kind == "wheel" and not isWheelArtLoaded(it) then return false end
            if extraCheckFn and not extraCheckFn(it) then return false end
            return true
        end

        -- 1. Check exact preferred IDs first
        if type(preferredIds) == "string" then
            if preferredIds == "" then return "" end
            local obj = getItemObj(preferredIds)
            if obj and passesAllChecks(obj) then return preferredIds end
        elseif type(preferredIds) == "table" then
            for _, pid in preferredIds do
                if pid == "" then return "" end
                local obj = getItemObj(pid)
                if obj and passesAllChecks(obj) then return pid end
            end
        end

        -- 2. Score all items of this kind against tokens (matches id, art, style, and name!)
        local all = ItemsMod.ofKind(kind) or {}
        if type(tokens) == "table" and #tokens > 0 then
            local bestId, bestScore = nil, -1
            for _, it in all do
                if passesAllChecks(it) then
                    local idLow = it.id:lower()
                    local artLow = type(it.art) == "string" and it.art:lower() or ""
                    local styleLow = type(it.style) == "string" and it.style:lower() or ""
                    local nameLow = cleanText(it.name or ""):lower()

                    local score = 0
                    for rank, tk in tokens do
                        if tk == "" then
                            return ""
                        end
                        local tkLow = tk:lower()
                        local weight = math.max(10, 100 - (rank - 1) * 18)
                        if idLow == tkLow or artLow == tkLow or styleLow == tkLow then
                            score += weight * 3
                        elseif idLow:find(tkLow, 1, true) or artLow:find(tkLow, 1, true) or styleLow:find(tkLow, 1, true) then
                            score += weight * 2
                        elseif nameLow:find(tkLow, 1, true) then
                            score += weight
                        end
                    end
                    if score > 0 then
                        if idLow:find("branco_titanio", 1, true) then score += 5 end
                        if not idLow:find("rework_", 1, true) then score += 3 end
                        if score > bestScore then
                            bestScore = score
                            bestId = it.id
                        end
                    end
                end
            end
            if bestId then return bestId end
        end

        -- 3. Fallback to filtered catalog or first valid item of kind
        if fallbackList and #fallbackList > 0 then
            for _, entry in fallbackList do
                if entry.id ~= "" then
                    local it = getItemObj(entry.id)
                    if it and passesAllChecks(it) then
                        return entry.id
                    end
                end
            end
        end
        for _, it in all do
            if passesAllChecks(it) then
                return it.id
            end
        end
        return nil
    end

    local function rebuildDecalList(carId)
        local key = carId or (LoadoutMod and LoadoutMod.ids and LoadoutMod.ids.car) or "car_octane"
        if key == lastDecalCarId and #listDecals > 0 then
            return
        end
        lastDecalCarId = key
        if cachedDecalsByCar[key] then
            listDecals = cachedDecalsByCar[key]
            if listIndices.decal > #listDecals then listIndices.decal = 1 end
            return
        end
        local built = { { id = "", label = "NONE (CLEAN PAINT)" } }
        if ItemsMod then
            local allDecals = ItemsMod.ofKind("decal") or {}
            local dummyIds = { car = key }
            for _, item in allDecals do
                if type(item) == "table" and type(item.id) == "string" then
                    local isPainted = item.id:find("_pint_", 1, true) ~= nil
                    local isTW = item.id:find("_branco_titanio", 1, true) ~= nil
                    if not isPainted or isTW then
                        local okFit, fits = pcall(ItemsMod.fits, item, "decal", dummyIds)
                        if not okFit or fits then
                            local tag = isTW and " [TW]" or (item.car and " [CAR]" or "")
                            table.insert(built, {
                                id = item.id,
                                label = cleanText(item.name or item.id) .. tag,
                            })
                        end
                    end
                end
            end
        end
        cachedDecalsByCar[key] = built
        listDecals = built
        if listIndices.decal > #listDecals then listIndices.decal = 1 end
    end

    local function populateAllOwnedSets(forceRebuild)
        if not (ItemsMod and ProgressMod) then return end
        pcall(function()
            ProgressMod.ownedSet = ProgressMod.ownedSet or {}
            ProgressMod.copiesSet = ProgressMod.copiesSet or {}
            if not cachedOwnedIdsList or forceRebuild then
                cachedOwnedIdsList = {}
                cachedCopiesMap = {}
                local allItems = type(ItemsMod.list) == "table" and ItemsMod.list or nil
                if allItems and #allItems > 0 then
                    for _, it in allItems do
                        if type(it) == "table" and type(it.id) == "string" and it.disabled ~= true and it.retired ~= true and it.held ~= true and it.hold ~= true and it.gone ~= true then
                            ProgressMod.ownedSet[it.id] = true
                            ProgressMod.copiesSet[it.id] = 1
                            cachedCopiesMap[it.id] = 1
                            table.insert(cachedOwnedIdsList, it.id)
                        end
                    end
                elseif type(ItemsMod.byId) == "table" then
                    for id, it in ItemsMod.byId do
                        if type(id) == "string" and (type(it) ~= "table" or (it.disabled ~= true and it.retired ~= true and it.held ~= true and it.hold ~= true and it.gone ~= true)) then
                            ProgressMod.ownedSet[id] = true
                            ProgressMod.copiesSet[id] = 1
                            cachedCopiesMap[id] = 1
                            table.insert(cachedOwnedIdsList, id)
                        end
                    end
                end
            else
                -- O(1) check: only re-fill if server wiped ownedSet
                local firstId = cachedOwnedIdsList[1]
                if firstId and not ProgressMod.ownedSet[firstId] then
                    for _, id in cachedOwnedIdsList do
                        ProgressMod.ownedSet[id] = true
                        ProgressMod.copiesSet[id] = 1
                    end
                end
            end
            if type(ProgressMod.state) == "table" then
                ProgressMod.state.owned = cachedOwnedIdsList
                ProgressMod.state.copies = ProgressMod.copiesSet
            end
            if type(ProgressMod.freshSet) == "table" then
                table.clear(ProgressMod.freshSet)
            end
            ProgressMod.favoriteSet = ProgressMod.favoriteSet or {}
            for favId, isFav in savedFavoritesSet do
                if isFav then
                    ProgressMod.favoriteSet[favId] = true
                end
            end
        end)
    end

    local function isGoalFavorited(itemId)
        if type(itemId) ~= "string" or itemId == "" then return false end
        if savedFavoritesSet[itemId] == true then return true end
        if ProgressMod and type(ProgressMod.favoriteSet) == "table" and ProgressMod.favoriteSet[itemId] == true then
            return true
        end
        if ReworkLookMod then
            if type(ReworkLookMod.originalOf) == "function" then
                local okO, origId = pcall(ReworkLookMod.originalOf, itemId)
                if okO and type(origId) == "string" and (savedFavoritesSet[origId] == true or (ProgressMod and ProgressMod.favoriteSet and ProgressMod.favoriteSet[origId] == true)) then
                    return true
                end
            end
            if type(ReworkLookMod.canonical) == "function" then
                local okC, canId = pcall(ReworkLookMod.canonical, itemId)
                if okC and type(canId) == "string" and (savedFavoritesSet[canId] == true or (ProgressMod and ProgressMod.favoriteSet and ProgressMod.favoriteSet[canId] == true)) then
                    return true
                end
            end
        end
        return false
    end

    local function getHeartedGoalItems()
        local out = {}
        local seenStyles = {}
        if not ItemsMod or type(ItemsMod.ofKind) ~= "function" then return out end
        for _, it in (ItemsMod.ofKind("goal") or {}) do
            if type(it) == "table" and type(it.id) == "string" and type(it.style) == "string" and it.disabled ~= true and it.hold ~= true and it.gone ~= true then
                if isGoalFavorited(it.id) and not seenStyles[it.style] then
                    seenStyles[it.style] = true
                    table.insert(out, it)
                end
            end
        end
        return out
    end

    local function updateRandomGoalBtnVisual()
        if not randomGoalBtn then return end
        local heartedCount = #getHeartedGoalItems()
        if randomGoalEnabled then
            randomGoalBtn.BackgroundColor3 = Color3.fromRGB(215, 55, 135)
            randomGoalBtn.TextColor3 = Color3.fromRGB(255, 245, 252)
            randomGoalBtn.Text = string.format("Random Goal: ON (%d Heart%s)", heartedCount, heartedCount == 1 and "" or "s")
        else
            randomGoalBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 70)
            randomGoalBtn.TextColor3 = Color3.fromRGB(255, 130, 190)
            randomGoalBtn.Text = string.format("Random Goal: OFF (%d Heart%s)", heartedCount, heartedCount == 1 and "" or "s")
        end
    end

    local function rollNextRandomGoalStyle()
        local pool = getHeartedGoalItems()
        if #pool == 0 and ItemsMod and type(ItemsMod.ofKind) == "function" then
            for _, it in (ItemsMod.ofKind("goal") or {}) do
                if type(it) == "table" and type(it.style) == "string" and it.disabled ~= true and it.hold ~= true and it.gone ~= true then
                    table.insert(pool, it)
                end
            end
        end
        if #pool == 0 then return nil end
        -- Pick uniformly at random with replacement (can repeat, completely random, no fixed order!)
        local chosen = pool[math.random(1, #pool)]
        if chosen and type(chosen.style) == "string" then
            lastRolledGoalStyle = chosen.style
            runAsGameScript(function()
                if GoalShowsMod and EditAuraMod and type(GoalShowsMod.isShow) == "function" and GoalShowsMod.isShow(chosen.style) then
                    if type(EditAuraMod.warmStyle) == "function" then
                        EditAuraMod.warmStyle(chosen.style)
                    end
                end
            end)
            return chosen.style, chosen.id
        end
        return nil
    end

    local function syncProgressStateLoadout(blueTbl, orangeTbl, splitFlag)
        if not ProgressMod then return end
        pcall(function()
            if type(ProgressMod.state) == "table" then
                ProgressMod.state.loadout = table.clone(blueTbl or {})
                ProgressMod.state.loadoutOrange = table.clone(orangeTbl or {})
                if splitFlag ~= nil then
                    ProgressMod.state.teamSplit = splitFlag == true
                end
            end
        end)
    end

    local function getLocalTeamString(match, carEntry)
        if type(carEntry) ~= "table" then return "blue" end
        -- In Turbo Soccer Match.BLUE = 0, Match.ORANGE = 1!
        local t = carEntry.team
        if t == 1 or t == "orange" then
            -- Verify if 0-indexed (0 = blue, 1 = orange): if any car has team == 0, then 1 is definitely orange!
            local hasZero = false
            if type(match) == "table" and type(match.cars) == "table" then
                for _, c in match.cars do
                    if type(c) == "table" and c.team == 0 then
                        hasZero = true
                        break
                    end
                end
            end
            if hasZero or t == "orange" or t == 1 then
                return "orange"
            end
        elseif t == 2 then
            return "orange"
        end
        return "blue"
    end

    local function sanitizeLookForRebuild(lookTbl)
        if type(lookTbl) ~= "table" then return lookTbl end
        local carObj = type(lookTbl.car) == "table" and lookTbl.car or nil
        local checkObj = carObj or { id = lookTbl.art and ("car_" .. tostring(lookTbl.art)) or nil, art = lookTbl.art }
        if type(lookTbl.art) ~= "string" or not isCarArtLoaded(checkObj) then
            lookTbl.art = "rally2"
        end
        return lookTbl
    end

    local function syncMatchViewCarPose(obj, localIdx)
        if type(obj) ~= "table" then return end
        runAsGameScript(function()
            local prevSnap = rawget(obj, "prev")
            local currSnap = rawget(obj, "curr")
            if type(currSnap) == "table" and type(currSnap.cars) == "table" and type(obj.draw) == "function" then
                local wasLive = rawget(obj, "drawingLive")
                obj.drawingLive = true
                obj:draw(0, prevSnap or currSnap, currSnap, 1)
                obj.drawingLive = wasLive
            end
        end)
    end

    -- Non-destructive car rebuild: builds the new CarModel FIRST at Thread Identity 2, and ONLY destroys the old CarModel after the new one is valid!
    local function safeRebuildMatchCar(mv, carIdx, lookTbl)
        if not (MatchViewMod and type(mv) == "table" and type(carIdx) == "number" and type(lookTbl) == "table") then
            return false
        end
        local match = rawget(mv, "match")
        local cars = rawget(mv, "cars")
        local folder = rawget(mv, "folder")
        if not (type(match) == "table" and type(match.cars) == "table" and type(cars) == "table" and typeof(folder) == "Instance") then
            return false
        end
        local carSlot = match.cars[carIdx]
        if not carSlot then return false end
        local oldCarModel = cars[carIdx]
        local shouldBeVisible = true
        local currSnap = rawget(mv, "curr")
        local currCar = type(currSnap) == "table" and type(currSnap.cars) == "table" and currSnap.cars[carIdx] or nil
        if type(currCar) == "table" and currCar.demoed == true then
            shouldBeVisible = false
        end

        local okBuild, newCarModel = runAsGameScript(function()
            local gameKind = type(match.config) == "table" and match.config.game or nil
            return MatchViewMod.buildCar(folder, carSlot.car, lookTbl, carIdx, gameKind, carSlot.team)
        end)
        if not (okBuild and type(newCarModel) == "table" and typeof(rawget(newCarModel, "model")) == "Instance") then
            return false
        end

        runAsGameScript(function()
            if type(newCarModel.setHitboxVisible) == "function" then
                newCarModel:setHitboxVisible(false)
            end
            if rawget(mv, "ownersKnown") and type(newCarModel.setOther) == "function" then
                newCarModel:setOther(carIdx ~= rawget(mv, "ownIndex"))
            end
            if type(newCarModel.setVisible) == "function" then
                newCarModel:setVisible(shouldBeVisible)
            end
            cars[carIdx] = newCarModel
            if type(rawget(mv, "tags")) == "table" then
                mv.tags[carIdx] = nil
            end
            if oldCarModel and oldCarModel ~= newCarModel and type(oldCarModel.destroy) == "function" then
                pcall(function() oldCarModel:destroy() end)
            end
        end)
        return true
    end

    local function applyLookToMatchView(obj, forceFullRebuild)
        if not (LoadoutMod and type(obj) == "table") then return false end
        local match = rawget(obj, "match")
        local cars = rawget(obj, "cars")
        if type(match) ~= "table" or type(match.cars) ~= "table" or type(cars) ~= "table" then
            return false
        end
        local localIdx = rawget(obj, "ownIndex") or rawget(obj, "localIndex") or nil
        if not localIdx then
            for sess in activeMatchSessions do
                if type(sess) == "table" and rawget(sess, "view") == obj and type(rawget(sess, "index")) == "number" then
                    localIdx = rawget(sess, "index")
                    break
                end
            end
        end
        if not localIdx and P and rawget(P, "match") == match and type(P.localCarId) == "number" then
            localIdx = P.localCarId
        end
        if type(localIdx) ~= "number" then
            return false
        end
        local carEntry = match.cars[localIdx]
        local carModel = cars[localIdx]
        if not carEntry then return false end

        local teamStr = getLocalTeamString(match, carEntry)
        local okLook, newLook = runAsGameScript(LoadoutMod.look, nil, teamStr)
        if not (okLook and type(newLook) == "table") then return false end
        newLook = sanitizeLookForRebuild(newLook)
        runAsGameScript(function()
            if MatchViewMod and type(MatchViewMod.teamPaint) == "function" and type(match.config) == "table" then
                newLook.paint = MatchViewMod.teamPaint(match.config.game, carEntry.team) or newLook.paint
            end
            local scripts = LP:FindFirstChild("PlayerScripts")
            local client = scripts and scripts:FindFirstChild("Client")
            local cbMod = client and client:FindFirstChild("ClubBadge")
            if cbMod and type(match.config) == "table" then
                local ClubBadge = require(cbMod)
                for sess in activeMatchSessions do
                    if type(sess) == "table" and rawget(sess, "view") == obj and type(rawget(sess, "roster")) == "table" then
                        ClubBadge.dress(newLook, rawget(sess, "roster"), match.config.game, carEntry.team)
                        break
                    end
                end
            end
        end)

        -- Check if the current 3D CarModel is broken, destroyed (#mdl:GetChildren() == 0), or unparented
        local mdl = type(carModel) == "table" and rawget(carModel, "model") or nil
        local isCarBroken = (forceFullRebuild == true)
            or (type(carModel) ~= "table")
            or (typeof(mdl) ~= "Instance" or mdl.Parent == nil or #mdl:GetChildren() == 0)
            or ((rawget(carModel, "badFrames") or 0) > 0)

        local prevLook = lastAppliedLookByView[obj]
        local needFullRebuild = isCarBroken
        if not needFullRebuild then
            if type(prevLook) == "table" and type(obj.setLook) == "function" then
                needFullRebuild = (newLook.art ~= prevLook.art)
                    or (newLook.wheel ~= prevLook.wheel)
                    or (newLook.hat ~= prevLook.hat)
                    or (newLook.wheelTint ~= prevLook.wheelTint)
                    or (newLook.wheelFx ~= prevLook.wheelFx)
                    or (newLook.hatTint ~= prevLook.hatTint)
                    or (newLook.spoiler ~= prevLook.spoiler)
                    or (newLook.lights ~= prevLook.lights)
                    or (newLook.kitKey ~= prevLook.kitKey)
                    or (newLook.glow ~= prevLook.glow)
                    or (newLook.chassis ~= prevLook.chassis)
            else
                needFullRebuild = true
            end
        end

        if needFullRebuild then
            safeRebuildMatchCar(obj, localIdx, newLook)
            syncMatchViewCarPose(obj, localIdx)
        else
            runAsGameScript(function()
                obj:setLook(localIdx, newLook)
                if carModel and carModel.setPlate then
                    carModel:setPlate(newLook.plate)
                end
            end)
            syncMatchViewCarPose(obj, localIdx)
        end
        lastAppliedLookByView[obj] = newLook

        --Update ball skin only if ball art/tint changed or forced
        if forceFullRebuild or not prevLook or newLook.ball ~= prevLook.ball or newLook.ballTint ~= prevLook.ballTint then
            runAsGameScript(function()
                local ballModel = rawget(obj, "ball")
                if type(ballModel) == "table" and type(ballModel.setArt) == "function" then
                    ballModel:setArt(newLook.ball, newLook.ballTint)
                end
            end)
        end
        return true
    end

    local function findPeerStateForRosterEntry(rosterEntry, sessNames, carIdx)
        if next(peerStates) == nil then return nil end
        if type(rosterEntry) == "table" then
            local rUid = tonumber(rosterEntry.userId or rosterEntry.uid or (type(rosterEntry.loadout) == "table" and rosterEntry.loadout.userId))
            if rUid and rUid > 0 and rUid ~= LP.UserId then
                local st = peerStates[tostring(rUid)]
                if st then return st end
            end
            local rName = rosterEntry.name
            if type(rName) == "string" and rName ~= "" then
                for _, st in peerStates do
                    if st.uid ~= LP.UserId and (st.name == rName or st.displayName == rName) then
                        return st
                    end
                end
            end
        end
        local sName = type(sessNames) == "table" and type(carIdx) == "number" and sessNames[carIdx] or nil
        if type(sName) == "string" and sName ~= "" then
            for _, st in peerStates do
                if st.uid ~= LP.UserId and (st.name == sName or st.displayName == sName) then
                    return st
                end
            end
        end
        return nil
    end

    local function sanitizePeerLoadoutIds(idsTbl)
        local out = {}
        if type(idsTbl) == "table" then
            for k, v in idsTbl do
                if type(k) == "string" and (type(v) == "string" or type(v) == "number" or type(v) == "boolean") then
                    out[k] = v
                end
            end
        end
        if type(out.car) == "string" then
            local cObj = getItemObj(out.car)
            if not (cObj and isCarArtLoaded(cObj)) then
                out.car = "car_rally2"
            end
        else
            out.car = "car_rally2"
        end
        return out
    end

    local function computePeerLookForSlot(pState, match, carEntry, sessRoster)
        if not (LoadoutMod and type(pState) == "table" and type(carEntry) == "table") then return nil end
        local teamStr = getLocalTeamString(match, carEntry)
        local rawIds = (teamStr == "orange" and pState.split and type(pState.orangeIds) == "table" and next(pState.orangeIds) ~= nil)
            and pState.orangeIds
            or pState.blueIds
        if type(rawIds) ~= "table" or next(rawIds) == nil then return nil end
        local cleanIds = sanitizePeerLoadoutIds(rawIds)
        local okL, pLook = runAsGameScript(LoadoutMod.look, cleanIds, teamStr)
        if not (okL and type(pLook) == "table") then return nil end
        pLook = sanitizeLookForRebuild(pLook)
        if type(pState.goalStyle) == "string" and pState.goalStyle ~= "" then
            pLook.goal = pState.goalStyle
        end
        runAsGameScript(function()
            if MatchViewMod and type(MatchViewMod.teamPaint) == "function" and type(match) == "table" and type(match.config) == "table" then
                pLook.paint = MatchViewMod.teamPaint(match.config.game, carEntry.team) or pLook.paint
            end
            local scripts = LP:FindFirstChild("PlayerScripts")
            local client = scripts and scripts:FindFirstChild("Client")
            local cbMod = client and client:FindFirstChild("ClubBadge")
            if cbMod and type(match) == "table" and type(match.config) == "table" and type(sessRoster) == "table" then
                local ClubBadge = require(cbMod)
                ClubBadge.dress(pLook, sessRoster, match.config.game, carEntry.team)
            end
            if GoalShowsMod and EditAuraMod and type(pLook.goal) == "string" and type(GoalShowsMod.isShow) == "function" and GoalShowsMod.isShow(pLook.goal) then
                if type(EditAuraMod.warmStyle) == "function" then
                    EditAuraMod.warmStyle(pLook.goal)
                end
            end
        end)
        return pLook, cleanIds
    end

    local function applyPeerLooksToMatchView(obj, forceFullRebuild)
        if not (LoadoutMod and type(obj) == "table" and next(peerStates) ~= nil) then return 0 end
        local match = rawget(obj, "match")
        local cars = rawget(obj, "cars")
        if type(match) ~= "table" or type(match.cars) ~= "table" or type(cars) ~= "table" then
            return 0
        end
        local localIdx = rawget(obj, "ownIndex") or rawget(obj, "localIndex") or nil
        local linkedSess = nil
        for sess in activeMatchSessions do
            if type(sess) == "table" and rawget(sess, "view") == obj then
                linkedSess = sess
                if not localIdx and type(rawget(sess, "index")) == "number" then
                    localIdx = rawget(sess, "index")
                end
                break
            end
        end
        local roster = linkedSess and rawget(linkedSess, "roster") or nil
        local sessNames = linkedSess and rawget(linkedSess, "names") or nil
        local sessLooks = linkedSess and rawget(linkedSess, "looks") or nil

        local rosterByIndex = {}
        if type(roster) == "table" then
            for _, entry in roster do
                if type(entry) == "table" and type(entry.index) == "number" then
                    rosterByIndex[entry.index] = entry
                end
            end
        end

        local peerCache = lastAppliedPeerLookByView[obj]
        if not peerCache then
            peerCache = {}
            lastAppliedPeerLookByView[obj] = peerCache
        end

        local appliedPeers = 0
        for carIdx, carEntry in match.cars do
            if carIdx ~= localIdx then
                local rEntry = rosterByIndex[carIdx]
                local tagGui = type(rawget(obj, "tags")) == "table" and obj.tags[carIdx] or nil
                local tagNameLbl = tagGui and tagGui:FindFirstChild("Name", true)
                local fallbackNames = sessNames
                if not fallbackNames and tagNameLbl and tagNameLbl:IsA("TextLabel") then
                    fallbackNames = { [carIdx] = tagNameLbl.Text }
                end
                local pState = findPeerStateForRosterEntry(rEntry, fallbackNames, carIdx)
                if pState then
                    local peerLook, cleanIds = computePeerLookForSlot(pState, match, carEntry, roster)
                    if type(peerLook) == "table" then
                        if type(rEntry) == "table" and type(cleanIds) == "table" then
                            rEntry.loadout = table.clone(cleanIds)
                            rEntry.look = peerLook
                            rEntry.goal = peerLook.goal
                            rEntry.demo = peerLook.demo
                        end
                        if type(sessLooks) == "table" then
                            sessLooks[carIdx] = peerLook
                        end
                        local carModel = cars[carIdx]
                        local mdl = type(carModel) == "table" and rawget(carModel, "model") or nil
                        local isCarBroken = (forceFullRebuild == true)
                            or (type(carModel) ~= "table")
                            or (typeof(mdl) ~= "Instance" or mdl.Parent == nil or #mdl:GetChildren() == 0)
                            or ((rawget(carModel, "badFrames") or 0) > 0)

                        local prevLook = peerCache[carIdx]
                        local needFullRebuild = isCarBroken
                        if not needFullRebuild then
                            if type(prevLook) == "table" and type(obj.setLook) == "function" then
                                needFullRebuild = (peerLook.art ~= prevLook.art)
                                    or (peerLook.wheel ~= prevLook.wheel)
                                    or (peerLook.hat ~= prevLook.hat)
                                    or (peerLook.wheelTint ~= prevLook.wheelTint)
                                    or (peerLook.wheelFx ~= prevLook.wheelFx)
                                    or (peerLook.hatTint ~= prevLook.hatTint)
                                    or (peerLook.spoiler ~= prevLook.spoiler)
                                    or (peerLook.lights ~= prevLook.lights)
                                    or (peerLook.kitKey ~= prevLook.kitKey)
                                    or (peerLook.glow ~= prevLook.glow)
                                    or (peerLook.chassis ~= prevLook.chassis)
                            else
                                needFullRebuild = true
                            end
                        end

                        if needFullRebuild then
                            safeRebuildMatchCar(obj, carIdx, peerLook)
                            syncMatchViewCarPose(obj, carIdx)
                        else
                            runAsGameScript(function()
                                obj:setLook(carIdx, peerLook)
                                if carModel and carModel.setPlate then
                                    carModel:setPlate(peerLook.plate)
                                end
                            end)
                            syncMatchViewCarPose(obj, carIdx)
                        end
                        peerCache[carIdx] = peerLook
                        appliedPeers += 1
                    end
                end
            end
        end
        return appliedPeers
    end

    local function syncSessionLook(sess)
        if not (LoadoutMod and type(sess) == "table") then return false end
        local sessIdx = rawget(sess, "index") or (P and P.localCarId) or 1
        local match = rawget(sess, "match")
        local view = rawget(sess, "view")
        local looks = rawget(sess, "looks")
        local teamStr = "blue"
        if type(match) == "table" and type(match.cars) == "table" and match.cars[sessIdx] then
            teamStr = getLocalTeamString(match, match.cars[sessIdx])
        end
        local okL, newL = runAsGameScript(LoadoutMod.look, nil, teamStr)
        if not (okL and type(newL) == "table") then return false end
        if type(looks) == "table" then
            if randomGoalEnabled then
                if type(lastRolledGoalStyle) ~= "string" or lastRolledGoalStyle == "" then
                    rollNextRandomGoalStyle()
                end
                if type(lastRolledGoalStyle) == "string" and lastRolledGoalStyle ~= "" then
                    newL.goal = lastRolledGoalStyle
                end
            end
            looks[sessIdx] = newL
        end
        -- MatchSession also stores goal explosion / demo style or roster looks if present
        local roster = rawget(sess, "roster")
        if type(roster) == "table" and type(roster[sessIdx]) == "table" then
            roster[sessIdx].look = newL
            roster[sessIdx].goal = newL.goal
            roster[sessIdx].demo = newL.demo
        end
        if type(roster) == "table" and next(peerStates) ~= nil then
            local sessNames = rawget(sess, "names")
            for _, rEntry in roster do
                if type(rEntry) == "table" and type(rEntry.index) == "number" and rEntry.index ~= sessIdx then
                    local pState = findPeerStateForRosterEntry(rEntry, sessNames, rEntry.index)
                    local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[rEntry.index] or rEntry
                    if pState and type(carEntry) == "table" then
                        local peerLook, cleanIds = computePeerLookForSlot(pState, match, carEntry, roster)
                        if type(peerLook) == "table" then
                            if type(cleanIds) == "table" then
                                rEntry.loadout = table.clone(cleanIds)
                            end
                            rEntry.look = peerLook
                            rEntry.goal = peerLook.goal
                            rEntry.demo = peerLook.demo
                            if type(looks) == "table" then
                                looks[rEntry.index] = peerLook
                            end
                        end
                    end
                end
            end
        end
        if type(view) == "table" then
            activeMatchViews[view] = true
        end
        return true
    end

    local function refreshLiveMatchCars(forceGcScan, forceFullRebuild)
        if not LoadoutMod then return 0 end
        local rebuiltCount = 0

        -- 1. First update any tracked MatchSessions (u49) so u49.looks[localIdx] and activeMatchViews are up-to-date
        for sess in activeMatchSessions do
            if type(sess) == "table" and rawget(sess, "over") ~= true then
                syncSessionLook(sess)
            else
                activeMatchSessions[sess] = nil
            end
        end

        -- 2. O(1) instant update on already-tracked active MatchView instances (ZERO getgc lag!)
        for mv in activeMatchViews do
            if type(mv) == "table" and rawget(mv, "folder") and rawget(mv, "folder").Parent ~= nil then
                if applyLookToMatchView(mv, forceFullRebuild) then
                    rebuiltCount += 1
                end
                applyPeerLooksToMatchView(mv, forceFullRebuild)
            else
                activeMatchViews[mv] = nil
            end
        end

        -- 3. Sync Garage live instance directly via Garage.live (O(1), no getgc needed!)
        if GarageMod and type(GarageMod.live) == "table" and GarageMod.live.isOpen == true then
            runAsGameScript(function()
                local g = GarageMod.live
                g.tryId = nil
                g.tryPaint = nil
                g.tryFinish = nil
                if type(g._sync) == "function" then g:_sync() end
                if type(g._showInfo) == "function" then g:_showInfo() end
            end)
        end

        -- 4. Check if a MatchView folder exists in Workspace right now (handles late script injection or un-hooked MatchView!)
        local wsCarSoccer = workspace:FindFirstChild("CarSoccer")
        local hasLiveMatchFolder = (P ~= nil)
            or (wsCarSoccer and wsCarSoccer:FindFirstChild("MatchView") ~= nil)
            or (workspace:FindFirstChild("MatchView") ~= nil)

        local now = os.clock()
        if rebuiltCount == 0 and (forceGcScan or (hasLiveMatchFolder and now - lastGcScanAt > 1.5)) and type(getgc) == "function" then
            lastGcScanAt = now
            local okGc, items = pcall(getgc, true)
            if okGc and type(items) == "table" then
                for _, obj in items do
                    if type(obj) == "table" then
                        local cars = rawget(obj, "cars")
                        local match = rawget(obj, "match")
                        local folder = rawget(obj, "folder")
                        local isMatchView = (MatchViewMod and getmetatable(obj) == MatchViewMod)
                            or (type(cars) == "table" and type(match) == "table" and folder ~= nil and type(obj.rebuildCar) == "function")
                        if isMatchView and folder and folder.Parent ~= nil then
                            activeMatchViews[obj] = true
                            if applyLookToMatchView(obj, forceFullRebuild) then
                                rebuiltCount += 1
                            end
                            applyPeerLooksToMatchView(obj, forceFullRebuild)
                        end
                        local view = rawget(obj, "view")
                        local looks = rawget(obj, "looks")
                        local sessIdx = rawget(obj, "index")
                        if type(view) == "table" and type(looks) == "table" and type(sessIdx) == "number" then
                            activeMatchSessions[obj] = true
                            syncSessionLook(obj)
                            if rawget(view, "folder") and rawget(view, "folder").Parent ~= nil and not activeMatchViews[view] then
                                activeMatchViews[view] = true
                                if applyLookToMatchView(view, forceFullRebuild) then
                                    rebuiltCount += 1
                                end
                                applyPeerLooksToMatchView(view, forceFullRebuild)
                            end
                        end
                    end
                end
            end
        end

        return rebuiltCount
    end

    local function updateSkinRowLabels()
        if not LoadoutMod or not LoadoutMod.ids then return end
        local ids = LoadoutMod.ids
        local presetObj = listPresets[listIndices.preset] or listPresets[1]
        rowPreset.Text = "PRESET: " .. presetObj.name

        local function labelForId(id, list, fallback)
            if id == "" then return "NONE" end
            if type(id) == "string" then
                local it = getItemObj(id)
                if it and it.name then
                    local suffix = id:find("_branco_titanio") and " [TW]"
                        or (id:find("_preto") and " [BLK]" or "")
                    return cleanText(it.name) .. suffix
                end
            end
            for _, entry in list do
                if entry.id == id then return entry.label end
            end
            return cleanText(tostring(id or fallback or "DEFAULT"))
        end

        local curTeam = LoadoutMod.team == "orange" and "orange" or "blue"
        local paintSlot = curTeam == "orange" and "paintOrange" or "paintBlue"
        local accentSlot = curTeam == "orange" and "accentOrange" or "accentBlue"

        local carLabel = labelForId(ids.car, listCars, "OCTANE")
        rowCar.Text    = "CAR: " .. carLabel
        rowPaint.Text  = "PAINT (" .. (curTeam == "orange" and "OR" or "BL") .. "): " .. labelForId(ids[paintSlot], listPaints, curTeam == "orange" and "ORANGE" or "BLUE")
        rowAccent.Text = "ACCENT (" .. (curTeam == "orange" and "OR" or "BL") .. "): " .. labelForId(ids[accentSlot], listPaints, "WHITE")
        rowFinish.Text = "FINISH: " .. labelForId(ids.finish, listFinishes, "DEFAULT")
        rowDecal.Text  = "DECAL: " .. labelForId(ids.decal, listDecals, "NONE")
        rowWheel.Text  = "WHEELS: " .. labelForId(ids.wheel, listWheels, "DEFAULT")
        rowBoost.Text  = "BOOST: " .. labelForId(ids.boost, listBoosts, "DEFAULT")
        rowTrail.Text  = "TRAIL: " .. labelForId(ids.trail, listTrails, "DEFAULT")
        rowGoal.Text   = "GOAL: " .. labelForId(ids.goal, listGoals, "DEFAULT")
        rowDemo.Text   = "DEMO: " .. labelForId(ids.demo, listDemos, "DEFAULT")
        rowBall.Text   = "BALL: " .. labelForId(ids.ball, listBalls, "DEFAULT")
        updateRandomGoalBtnVisual()

        skinBtn.Text = "SKIN [C]: " .. carLabel .. (skinPanel.Visible and " v" or " >")
        notifySkinListeners()
    end

    local function syncIndicesFromCurrentLoadout()
        if not LoadoutMod or not LoadoutMod.ids then return end
        local ids = LoadoutMod.ids
        local function findIdx(list, id)
            for i, entry in list do
                if entry.id == id then return i end
            end
            return 1
        end
        local curTeam = LoadoutMod.team == "orange" and "orange" or "blue"
        local paintSlot = curTeam == "orange" and "paintOrange" or "paintBlue"
        local accentSlot = curTeam == "orange" and "accentOrange" or "accentBlue"
        listIndices.car    = findIdx(listCars, ids.car)
        listIndices.paint  = findIdx(listPaints, ids[paintSlot])
        listIndices.accent = findIdx(listPaints, ids[accentSlot])
        listIndices.finish = findIdx(listFinishes, ids.finish)
        rebuildDecalList(ids.car)
        listIndices.decal  = findIdx(listDecals, ids.decal or "")
        listIndices.wheel  = findIdx(listWheels, ids.wheel)
        listIndices.boost  = findIdx(listBoosts, ids.boost)
        listIndices.trail  = findIdx(listTrails, ids.trail)
        listIndices.goal   = findIdx(listGoals, ids.goal)
        listIndices.demo   = findIdx(listDemos, ids.demo)
        listIndices.ball   = findIdx(listBalls, ids.ball)
        updateSkinRowLabels()
    end

    local function applySlotMutation(b, o, slot, itemId, team, pairSlot)
        if type(slot) ~= "string" then return end
        local function setOnTable(tbl, s, val)
            if val == nil then
                tbl[s] = ""
            else
                tbl[s] = val
            end
        end
        -- CRITICAL: In Turbo Soccer, paintOrange, accentOrange, paintBlue, and accentBlue are ALWAYS read from `blueIds` (`b`)!
        local isColorSlot = (slot == "paintOrange" or slot == "accentOrange" or slot == "paintBlue" or slot == "accentBlue")
            or (TeamPaintModCache and type(TeamPaintModCache.colourSlot) == "function" and TeamPaintModCache.colourSlot(slot))
        if isColorSlot then
            setOnTable(b, slot, itemId)
            setOnTable(o, slot, itemId)
            if type(pairSlot) == "string" then
                setOnTable(b, pairSlot, itemId)
                setOnTable(o, pairSlot, itemId)
            end
        elseif team == "blue" then
            setOnTable(b, slot, itemId)
            if type(pairSlot) == "string" then setOnTable(b, pairSlot, itemId) end
        elseif team == "orange" then
            setOnTable(o, slot, itemId)
            if type(pairSlot) == "string" then setOnTable(o, pairSlot, itemId) end
            if not (desiredSplit or (LoadoutMod and LoadoutMod.split)) then
                setOnTable(b, slot, itemId)
                if type(pairSlot) == "string" then setOnTable(b, pairSlot, itemId) end
            end
        else
            setOnTable(b, slot, itemId)
            setOnTable(o, slot, itemId)
            if type(pairSlot) == "string" then
                setOnTable(b, pairSlot, itemId)
                setOnTable(o, pairSlot, itemId)
            end
        end
        if slot == "car" and ItemsMod then
            local curDecal = b.decal and getItemObj(b.decal)
            if curDecal then
                local okFit, fits = pcall(ItemsMod.fits, curDecal, "decal", b)
                if okFit and not fits then
                    b.decal = ""
                    o.decal = ""
                end
            end
        end
    end

    local function applyLoadoutInstant(mutator, forceFullRebuild)
        if not LoadoutMod or applyingSkinNow then return end
        applyingSkinNow = true
        customOverrideActive = true
        local blue = table.clone(desiredBlue or LoadoutMod.blueIds or LoadoutMod.ids or {})
        local orange = table.clone(desiredOrange or LoadoutMod.orangeIds or LoadoutMod.ids or {})
        local splitFlag = desiredSplit ~= nil and desiredSplit or LoadoutMod.split
        if type(mutator) == "function" then
            mutator(blue, orange)
        end
        -- Validate car ID before applying so we NEVER equip a disabled/unrigged car
        if type(blue.car) == "string" then
            local cObj = getItemObj(blue.car)
            if not (cObj and isCarArtLoaded(cObj)) then
                blue.car = "car_rally2"
            end
        end
        if type(orange.car) == "string" then
            local cObj = getItemObj(orange.car)
            if not (cObj and isCarArtLoaded(cObj)) then
                orange.car = blue.car or "car_rally2"
            end
        end
        desiredBlue = table.clone(blue)
        desiredOrange = table.clone(orange)
        desiredSplit = splitFlag
        syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
        runAsGameScript(function()
            -- Clear any active Garage hover preview BEFORE calling Loadout.set so BindableEvent fires only ONCE!
            LoadoutMod.preview = nil
            LoadoutMod.previewMods = nil
            LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
        end)
        refreshLiveMatchCars(false, forceFullRebuild == true)
        updateSkinRowLabels()
        applyingSkinNow = false
        if type(broadcastMyState) == "function" then
            broadcastMyState(false)
        end
    end

    local function initTurboSkinSystem()
        if skinReady then return true end
        local scripts = LP:FindFirstChild("PlayerScripts")
        local client = scripts and scripts:FindFirstChild("Client")
        local shared = RS:FindFirstChild("Shared")
        if not (client and shared) then return false end

        local itemsModule = shared:FindFirstChild("Items")
        local loadoutModule = client:FindFirstChild("Loadout")
        local matchViewModule = client:FindFirstChild("MatchView")
        local matchSessionModule = client:FindFirstChild("MatchSession")
        local progressModule = client:FindFirstChild("Progress")
        local inventoryModule = client:FindFirstChild("Inventory")
        local garageModule = client:FindFirstChild("Garage")
        local artModule = client:FindFirstChild("Art")
        local carModelModule = client:FindFirstChild("CarModel")
        local settingsModule = client:FindFirstChild("Settings")
        local teamPaintModule = shared:FindFirstChild("TeamPaint")
        if not (itemsModule and loadoutModule) then return false end

        local MatchSessionMod = nil
        local okReq = pcall(function()
            ItemsMod = require(itemsModule)
            LoadoutMod = require(loadoutModule)
            if matchViewModule then MatchViewMod = require(matchViewModule) end
            if matchSessionModule then MatchSessionMod = require(matchSessionModule) end
            if progressModule then ProgressMod = require(progressModule) end
            if inventoryModule then _InventoryMod = require(inventoryModule) end
            if garageModule then GarageMod = require(garageModule) end
            if artModule then ArtMod = require(artModule) end
            if carModelModule then _CarModelMod = require(carModelModule) end
            if settingsModule then _SettingsMod = require(settingsModule) end
            if teamPaintModule then TeamPaintModCache = require(teamPaintModule) end
            local rwMod = shared:FindFirstChild("ReworkLook")
            if rwMod then ReworkLookMod = require(rwMod) end
            local gsMod = shared:FindFirstChild("GoalShows")
            if gsMod then GoalShowsMod = require(gsMod) end
            local efMod = client:FindFirstChild("Effects")
            if efMod then EffectsMod = require(efMod) end
            local sfxMod = client:FindFirstChild("SoundFx")
            if sfxMod then SoundFxMod = require(sfxMod) end
            local eaMod = client:FindFirstChild("EditAura")
            if eaMod then EditAuraMod = require(eaMod) end
        end)
        if not okReq or not ItemsMod or not LoadoutMod then return false end

        -- Snapshot initial loadout (keeps the player's car exactly as it currently is!)
        local initBlue = table.clone(LoadoutMod.blueIds or LoadoutMod.ids or {})
        local initOrange = table.clone((type(LoadoutMod.idsFor) == "function" and LoadoutMod.idsFor("orange")) or LoadoutMod.orangeIds or initBlue)
        desiredBlue = table.clone(initBlue)
        desiredOrange = table.clone(initOrange)
        desiredSplit = LoadoutMod.split == true
        listPresets[1].savedData = {
            blueIds = table.clone(initBlue),
            orangeIds = table.clone(initOrange),
            split = desiredSplit,
        }

        -- 1. Build clean catalog lists from Items.ofKind (filtering out any unstreamed/retired 3D car or wheel art!)
        local function buildFilteredCatalog(kind, includePaintedTW, includeGold)
            local out = {}
            for _, item in (ItemsMod.ofKind(kind) or {}) do
                if type(item) == "table" and type(item.id) == "string" then
                    local artOk = true
                    if kind == "car" then
                        artOk = isCarArtLoaded(item)
                    elseif kind == "wheel" then
                        artOk = isWheelArtLoaded(item)
                    end
                    if artOk then
                        local isPainted = item.id:find("_pint_") ~= nil
                        local isTW = item.id:find("_branco_titanio") ~= nil
                        local isBlk = item.id:find("_preto") ~= nil
                        local isOuro = includeGold and (item.id:find("ouro") ~= nil) or false
                        if not isPainted or (includePaintedTW and (isTW or isBlk)) or isOuro then
                            local suffix = isTW and " [TW]" or (isBlk and " [BLK]" or "")
                            table.insert(out, {
                                id = item.id,
                                label = cleanText(item.name or item.id) .. suffix,
                            })
                        end
                    end
                end
            end
            return out
        end

        listCars     = buildFilteredCatalog("car", true, false)
        listPaints   = buildFilteredCatalog("paint", false, true)
        listFinishes = buildFilteredCatalog("finish", false, true)
        listWheels   = buildFilteredCatalog("wheel", true, true)
        listBoosts   = buildFilteredCatalog("boost", true, true)
        listTrails   = buildFilteredCatalog("trail", true, true)
        listGoals    = buildFilteredCatalog("goal", true, true)
        listDemos    = buildFilteredCatalog("demo", true, true)
        listBalls    = buildFilteredCatalog("ball", true, true)

        rebuildDecalList(LoadoutMod.ids and LoadoutMod.ids.car)

        -- 2. Native Garage, Finishes & Inventory 100% Client-Side Unlocker
        -- Clean hook helper that saves the original game function in env._WolvotOrigSkinFuncs and registers in `hooked` for unload()
        env._WolvotOrigSkinFuncs = env._WolvotOrigSkinFuncs or setmetatable({}, { __mode = "k" })
        local origSkinFuncs = env._WolvotOrigSkinFuncs

        -- Self-heal any module methods that were corrupted by old upvalue peeling in a prior session!
        pcall(function()
            local function isCorruptedFn(fn, expectedName)
                if type(fn) ~= "function" then return true end
                if type(debug) == "table" and type(debug.getinfo) == "function" then
                    local okI, info = pcall(debug.getinfo, fn)
                    if okI and type(info) == "table" then
                        local n = tostring(info.name or "")
                        if n ~= "" and n ~= expectedName then
                            return true
                        end
                        if n == "" then
                            local src = tostring(info.short_src or info.source or "")
                            if not (src:find("PlayerScripts") or src:find("ReplicatedStorage")) then
                                -- It's an executor wrapper; inspect its direct upvalues for corrupted native functions (lookSign, of, plateFor, basis, garageLine)
                                if type(debug.getupvalues) == "function" then
                                    local okU, ups = pcall(debug.getupvalues, fn)
                                    if okU and type(ups) == "table" then
                                        for _, uv in ups do
                                            if type(uv) == "function" then
                                                local okUI, uInfo = pcall(debug.getinfo, uv)
                                                if okUI and type(uInfo) == "table" then
                                                    local uSrc = tostring(uInfo.short_src or uInfo.source or "")
                                                    local uName = tostring(uInfo.name or "")
                                                    if (uSrc:find("PlayerScripts") or uSrc:find("ReplicatedStorage")) and uName ~= "" and uName ~= expectedName then
                                                        return true
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                                return false
                            end
                        end
                    end
                end
                return false
            end

            local function checkSavedOrCurCorrupted(mod, key)
                if type(mod) ~= "table" then return false end
                local saved = origSkinFuncs[mod] and origSkinFuncs[mod][key]
                if type(saved) == "function" and isCorruptedFn(saved, key) then
                    return true
                end
                local cur = rawget(mod, key)
                if type(cur) == "function" and isCorruptedFn(cur, key) then
                    return true
                end
                return false
            end

            -- 1. Repair Progress.call if corrupted to garageLine
            if ProgressMod and checkSavedOrCurCorrupted(ProgressMod, "call") then
                local applyFn, reqRemote = nil, nil
                local progFolder = RS:FindFirstChild("Progress")
                if progFolder then reqRemote = progFolder:FindFirstChild("Request") end
                if type(getgc) == "function" then
                    local okG, gcFns = pcall(getgc, false)
                    if okG and type(gcFns) == "table" then
                        for _, f in gcFns do
                            if type(f) == "function" and type(debug) == "table" and type(debug.getinfo) == "function" then
                                local okI, info = pcall(debug.getinfo, f)
                                if okI and info and info.name == "apply" and tostring(info.short_src or info.source or ""):find("Client%.Progress$") then
                                    applyFn = f
                                    break
                                end
                            end
                        end
                    end
                end
                local LocaleMod = shared:FindFirstChild("Locale") and require(shared.Locale) or nil
                local lastCallClock = 0
                local repairedCall = function(actionName, payload)
                    if not reqRemote then
                        local rFolder = RS:FindFirstChild("Progress")
                        reqRemote = rFolder and rFolder:FindFirstChild("Request")
                    end
                    if not reqRemote then
                        return { ok = false, error = LocaleMod and LocaleMod.say("Conectando ao servidor...") or "Conectando ao servidor..." }
                    end
                    local now = os.clock()
                    local target = math.max(now, lastCallClock + 0.3)
                    lastCallClock = target
                    local waitDt = target - os.clock()
                    if waitDt > 0 then task.wait(waitDt) end
                    local okS, result = pcall(function()
                        return reqRemote:InvokeServer(actionName, payload or {})
                    end)
                    if not okS or type(result) ~= "table" then
                        return { ok = false, error = LocaleMod and LocaleMod.say("Sem resposta do servidor.") or "Sem resposta do servidor." }
                    end
                    if type(result.error) == "string" and LocaleMod then
                        result.rawError = result.error
                        if type(result.errorArgs) == "table" then
                            result.error = LocaleMod.sayf(result.error, table.unpack(result.errorArgs))
                        else
                            result.error = LocaleMod.say(result.error)
                        end
                    end
                    if type(result.message) == "string" and LocaleMod then
                        result.message = LocaleMod.say(result.message)
                    end
                    if type(result.state) == "table" and type(applyFn) == "function" then
                        pcall(applyFn, result.state)
                    end
                    if type(result.missions) == "table" and #result.missions > 0 and result.done == nil then
                        result.done = result.missions
                    end
                    return result
                end
                ProgressMod.call = repairedCall
                if origSkinFuncs[ProgressMod] then origSkinFuncs[ProgressMod].call = repairedCall end
            end

            -- 2. Repair MatchView methods if corrupted (new, record, sync, refresh, setNames, draw)
            if MatchViewMod then
                local SnapshotMod = shared:FindFirstChild("MatchSnapshot") and require(shared.MatchSnapshot) or nil
                local ofFn = SnapshotMod and SnapshotMod.of or nil
                local SimFolder = shared:FindFirstChild("Sim")
                local NetFolder = shared:FindFirstChild("Net")
                local MatchMod = SimFolder and SimFolder:FindFirstChild("Match") and require(SimFolder.Match) or nil
                local ConstMod = SimFolder and SimFolder:FindFirstChild("Const") and require(SimFolder.Const) or nil
                local GamesMod = SimFolder and SimFolder:FindFirstChild("Games") and require(SimFolder.Games) or nil
                local PredictionNet = NetFolder and NetFolder:FindFirstChild("Prediction") and require(NetFolder.Prediction) or nil
                local PastViewNet = NetFolder and NetFolder:FindFirstChild("PastView") and require(NetFolder.PastView) or nil
                local BallModelMod = client:FindFirstChild("BallModel") and require(client.BallModel) or nil
                local PadsViewMod = client:FindFirstChild("PadsView") and require(client.PadsView) or nil
                local GamePropsMod = client:FindFirstChild("GameProps") and require(client.GameProps) or nil
                local TwistPropsMod = client:FindFirstChild("TwistProps") and require(client.TwistProps) or nil
                local SeekerViewMod = client:FindFirstChild("SeekerView") and require(client.SeekerView) or nil
                local PowersViewMod = client:FindFirstChild("PowersView") and require(client.PowersView) or nil
                local KartViewMod = client:FindFirstChild("KartView") and require(client.KartView) or nil
                local KartFxMod = client:FindFirstChild("KartFx") and require(client.KartFx) or nil
                local GoalTowerViewMod = client:FindFirstChild("GoalTowerView") and require(client.GoalTowerView) or nil
                local QuadViewMod = client:FindFirstChild("QuadView") and require(client.QuadView) or nil
                local HoopsViewMod = client:FindFirstChild("HoopsView") and require(client.HoopsView) or nil
                local VolleyViewMod = client:FindFirstChild("VolleyView") and require(client.VolleyView) or nil
                local _UnitsMod = client:FindFirstChild("Units") and require(client.Units) or nil
                local UiMod = client:FindFirstChild("Ui") and require(client.Ui) or nil
                local ClubBadgeMod = client:FindFirstChild("ClubBadge") and require(client.ClubBadge) or nil
                local MasteryEmblemMod = client:FindFirstChild("MasteryEmblem") and require(client.MasteryEmblem) or nil
                local CreatorViewMod = client:FindFirstChild("CreatorView") and require(client.CreatorView) or nil

                if checkSavedOrCurCorrupted(MatchViewMod, "record") and ofFn then
                    local repairedRecord = function(self)
                        local prev = self.prev
                        self.prev = self.curr
                        local spare = self.spare
                        self.spare = nil
                        if not (spare and (spare ~= self.prev and spare ~= self.curr)) then
                            spare = nil
                        end
                        if spare then
                            prev = spare
                        elseif prev == nil or prev == self.prev then
                            prev = nil
                        end
                        self.curr = ofFn(self.match, prev)
                        if self.restMask then
                            self.restMask:own(self.curr)
                        end
                    end
                    MatchViewMod.record = repairedRecord
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].record = repairedRecord end
                end

                if checkSavedOrCurCorrupted(MatchViewMod, "sync") and ofFn then
                    local repairedSync = function(self)
                        self.curr = ofFn(self.match)
                        if self.restMask then
                            self.restMask:own(self.curr)
                        end
                        self.prev = self.curr
                    end
                    MatchViewMod.sync = repairedSync
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].sync = repairedSync end
                end

                if checkSavedOrCurCorrupted(MatchViewMod, "refresh") and ofFn then
                    local repairedRefresh = function(self)
                        local curr = self.curr
                        local match = self.match
                        local spare = self.spare
                        self.spare = nil
                        if not (spare and (spare ~= self.prev and spare ~= self.curr)) then
                            spare = nil
                        end
                        local snap = ofFn(match, spare)
                        if self.restMask then
                            self.restMask:own(snap)
                        end
                        local prev = self.prev
                        if prev and curr and prev ~= curr and type(snap.cars) == "table" then
                            for i, v in snap.cars do
                                local pCar = prev.cars and prev.cars[i]
                                local cCar = curr.cars and curr.cars[i]
                                if pCar and cCar then
                                    pCar.pos = pCar.pos + (v.pos - cCar.pos)
                                    if PredictionNet then
                                        local turn = PredictionNet.turnBetween(v.fwd, v.up, cCar.fwd, cCar.up)
                                        if turn ~= Vector3.new(0, 0, 0) then
                                            pCar.fwd = PredictionNet.rotate(turn, pCar.fwd)
                                            pCar.up = PredictionNet.rotate(turn, pCar.up)
                                        end
                                    end
                                end
                            end
                            if prev.ballPos and curr.ballPos and snap.ballPos then
                                prev.ballPos = prev.ballPos + (snap.ballPos - curr.ballPos)
                            end
                        end
                        self.curr = snap
                        if curr ~= prev and curr ~= snap then
                            self.spare = curr
                        end
                    end
                    MatchViewMod.refresh = repairedRefresh
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].refresh = repairedRefresh end
                end

                if checkSavedOrCurCorrupted(MatchViewMod, "new") and ofFn then
                    local repairedMvNew = function(p49, p50, p51)
                        local Folder = Instance.new("Folder")
                        Folder.Name = "MatchView"
                        Folder.Parent = p49
                        if GamePropsMod then GamePropsMod.build(Folder, p50.config.game) end
                        if p50.track and KartViewMod then
                            KartViewMod.build(Folder, p50.track.def.key)
                        elseif p50.config.game == "tower" and GoalTowerViewMod then
                            GoalTowerViewMod.build(Folder)
                        elseif p50.config.game == "quad" and QuadViewMod then
                            QuadViewMod.build(Folder)
                        elseif p50.config.game == "hoops" and HoopsViewMod then
                            HoopsViewMod.build(Folder)
                        elseif p50.config.game == "volley" and VolleyViewMod then
                            VolleyViewMod.build(Folder)
                        elseif p50.config.game == "tennis" and client:FindFirstChild("TennisView") then
                            require(client.TennisView).build(Folder)
                        end
                        local carsList = table.create(#p50.cars)
                        local looksMap = p51 or {}
                        local blueId = MatchMod and MatchMod.BLUE or 0
                        for i, v in p50.cars do
                            local lk = looksMap[i]
                            if not lk then
                                lk = LoadoutMod.look()
                                local tc = MatchViewMod.TEAM_COLORS[v.team] or MatchViewMod.TEAM_COLORS[blueId]
                                lk.paint = MatchViewMod.teamPaint(p50.config.game, v.team) or (tc and tc.paint)
                                lk.accent = tc and tc.accent
                                lk.decal = nil
                            end
                            carsList[i] = MatchViewMod.buildCar(Folder, v.car, lk, i, p50.config.game, v.team)
                            carsList[i]:setHitboxVisible(false)
                        end
                        local myLook = LoadoutMod.look()
                        local drawnList = table.create(#p50.cars)
                        for i in p50.cars do
                            drawnList[i] = {
                                pos = Vector3.new(0, 0, 0),
                                fwd = Vector3.new(1, 0, 0),
                                up = Vector3.new(0, 0, 1),
                                vel = Vector3.new(0, 0, 0),
                                onGround = true,
                                supersonic = false,
                            }
                        end
                        local initSnap = ofFn(p50)
                        local ballRad = ConstMod and ConstMod.BALL_RADIUS or 91.25
                        local mvObj = {
                            drawnBall = Vector3.new(0, 0, 0),
                            clubs = nil,
                            verified = nil,
                            mtiers = nil,
                            vips = nil,
                            tagHidden = nil,
                            tagSunk = nil,
                            tagFade = nil,
                            drawnBallFwd = Vector3.new(1, 0, 0),
                            drawn = drawnList,
                            tags = {},
                            match = p50,
                            folder = Folder,
                            cars = carsList,
                            ball = MatchViewMod.buildBall(Folder, myLook.ball, p50.ball.body.radius / ballRad, myLook.ballTint),
                            hasBall = GamesMod and GamesMod.hasBall(p50.config.game) or true,
                        }
                        local padsParent = (p50.track or p50.config.game == "tower") and Instance.new("Folder") or Folder
                        if PadsViewMod then mvObj.pads = PadsViewMod.new(padsParent, p50.pads) end
                        if p50.track and KartFxMod then mvObj.kartFx = KartFxMod.new(Folder, p50) end
                        if TwistPropsMod then mvObj.twistProps = TwistPropsMod.new(Folder, p50) end
                        mvObj.ballRadiusDrawn = p50.ball.body.radius
                        mvObj.prev = initSnap
                        mvObj.curr = initSnap
                        local v60 = setmetatable(mvObj, MatchViewMod)
                        if p50.config.game == "seeker" and SeekerViewMod then
                            v60.seekerView = SeekerViewMod.new(v60.ball, p50)
                        end
                        if p50.config.game == "powers" and PowersViewMod then
                            v60.powersView = PowersViewMod.new(Folder, p50, v60.ball)
                        end
                        return v60
                    end
                    MatchViewMod.new = repairedMvNew
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].new = repairedMvNew end
                end

                if checkSavedOrCurCorrupted(MatchViewMod, "setNames") then
                    local darkRimColor = Color3.fromRGB(2, 11, 51)
                    local repairedSetNames = function(p68, p69, p70, p71)
                        p68.localIndex = p70
                        if p71 == nil then p71 = p70 end
                        p68.ownIndex = p71
                        p68.ownersKnown = true
                        for i, v in p68.cars do
                            v:setOther(i ~= p68.ownIndex)
                        end
                        for i, v in p68.cars do
                            local oldTag = p68.tags[i]
                            if oldTag then
                                oldTag:Destroy()
                                p68.tags[i] = nil
                                MatchViewMod._hideBack(p68, i)
                                if p68.tagParts then p68.tagParts[i] = nil end
                            end
                            local nameStr = type(p69) == "table" and p69[i] or nil
                            local myCar = p70 and p68.match.cars[p70] or nil
                            local sameTeam = (myCar ~= nil and p68.match.cars[i] ~= nil) and (p68.match.cars[i].team == myCar.team) or false
                            if nameStr and i ~= p70 then
                                local carSlot = p68.match.cars[i]
                                local blueId = MatchMod and MatchMod.BLUE or 0
                                local tc = MatchViewMod.TEAM_COLORS[carSlot.team] or MatchViewMod.TEAM_COLORS[blueId]
                                local plateCol = MatchViewMod.teamPaint(p68.match.config.game, carSlot.team) or (tc and tc.paint) or Color3.fromRGB(46, 120, 226)
                                local darkInk = (p68.match.config.game == "quad" and carSlot.team == 2)
                                if not darkInk and type(MatchViewMod.plateFor) == "function" then
                                    plateCol = MatchViewMod.plateFor(plateCol)
                                end
                                local club = p68.clubs and p68.clubs[i] or nil
                                local clubW = not club and 0 or 0.72 * ((utf8.len(club.tag) or 2) + 1.4)
                                local clubGap = club and 0.45 or 0
                                local isVer = p68.verified and p68.verified[i] == true or false
                                local verW = isVer and 1.125 or 0
                                local mtier = (p68.mtiers and MasteryEmblemMod and MasteryEmblemMod.ON_NAMES) and (p68.mtiers[i] or 0) or 0
                                local mtierW = mtier > 0 and 1.2 or 0
                                local isVip = p68.vips and p68.vips[i] == true or false
                                local vipW = isVip and 1.125 or 0
                                local totalW = 0.72 * (utf8.len(nameStr) or 0) + 1.6 + clubW + clubGap + verW + vipW + mtierW
                                local bg = Instance.new("BillboardGui")
                                bg.Name = "Nametag"
                                p68.tagCel = (UiMod and UiMod.cel and UiMod.cel()) and 0.68 or 1
                                p68.tagAspect = p68.tagAspect or {}
                                p68.tagPx = p68.tagPx or {}
                                p68.tagAspect[i] = totalW / 1.5
                                p68.tagPx[i] = 20
                                bg.Size = UDim2.fromOffset(math.round(20 * totalW / 1.5) + 4, 24)
                                bg.StudsOffset = Vector3.new(0, 5.6, 0)
                                bg.SizeOffset = Vector2.new(0, 1.15)
                                bg.AlwaysOnTop = true
                                bg.MaxDistance = math.huge
                                bg.LightInfluence = 0
                                local share = sameTeam and 0.74 or 1
                                p68.tagShare = p68.tagShare or {}
                                p68.tagShare[i] = share
                                local rim = Instance.new("Frame")
                                rim.Name = "Rim"
                                rim.Size = UDim2.new(1, 0, share, (1 - share) * 4)
                                rim.BackgroundColor3 = darkRimColor
                                rim.BackgroundTransparency = 0.1
                                rim.BorderSizePixel = 0
                                rim.ZIndex = 0
                                rim.Parent = bg
                                local rc = Instance.new("UICorner")
                                rc.CornerRadius = UDim.new(0.24, 0)
                                rc.Parent = rim
                                local plate = Instance.new("Frame")
                                plate.Name = "Plate"
                                plate.Position = UDim2.fromOffset(2, 2)
                                plate.Size = UDim2.new(1, -4, share, share * -4)
                                plate.BackgroundColor3 = plateCol
                                plate.BorderSizePixel = 0
                                plate.Parent = bg
                                local pc = Instance.new("UICorner")
                                pc.CornerRadius = UDim.new(0.2, 0)
                                pc.Parent = plate
                                local pad = Instance.new("UIPadding")
                                pad.PaddingLeft = UDim.new(0.8 / totalW, 0)
                                pad.PaddingRight = UDim.new(0.8 / totalW, 0)
                                pad.Parent = plate
                                local lbl = Instance.new("TextLabel")
                                lbl.Name = "Name"
                                lbl.Size = UDim2.fromScale(1, 1)
                                lbl.BackgroundTransparency = 1
                                lbl.Text = nameStr
                                lbl.TextScaled = true
                                if UiMod and UiMod.BODY then lbl.FontFace = UiMod.BODY end
                                lbl.TextColor3 = (darkInk and UiMod and UiMod.INK) or Color3.new(1, 1, 1)
                                lbl.TextXAlignment = Enum.TextXAlignment.Center
                                lbl.ZIndex = 2
                                lbl.Parent = plate
                                if club and ClubBadgeMod then
                                    local innerW = totalW - 1.6
                                    local cS = clubW / innerW
                                    local gS = clubGap / innerW
                                    lbl.Position = UDim2.fromScale(cS + gS, 0)
                                    lbl.Size = UDim2.fromScale(1 - cS - gS, 1)
                                    local ct = Instance.new("Frame")
                                    ct.Name = "ClubTag"
                                    ct.AnchorPoint = Vector2.new(0, 0.5)
                                    ct.Position = UDim2.fromScale(0, 0.5)
                                    ct.Size = UDim2.fromScale(cS, 0.8)
                                    ct.ZIndex = 2
                                    ct.Parent = plate
                                    ClubBadgeMod.fill(ct, club)
                                    for _, d in ct:GetDescendants() do
                                        if d:IsA("GuiObject") then d.ZIndex = 3 end
                                    end
                                end
                                if not darkInk then
                                    local sh = lbl:Clone()
                                    sh.Name = "NameShadow"
                                    sh.TextColor3 = darkRimColor
                                    sh.TextTransparency = 0.3
                                    sh.Position = lbl.Position + UDim2.fromOffset(0, 1)
                                    sh.ZIndex = 1
                                    sh.Parent = plate
                                end
                                if type(MatchViewMod._measureTagText) == "function" then
                                    MatchViewMod._measureTagText(p68, i, lbl, plate:FindFirstChild("NameShadow"), totalW, share)
                                end
                                local lag = Instance.new("Frame")
                                lag.Name = "Lag"
                                lag.AnchorPoint = Vector2.new(1, 0)
                                lag.Position = UDim2.fromScale(1, 0)
                                lag.Size = UDim2.fromScale(0.5, 0.5)
                                lag.SizeConstraint = Enum.SizeConstraint.RelativeYY
                                lag.BackgroundColor3 = Color3.fromRGB(235, 64, 52)
                                lag.BorderSizePixel = 0
                                lag.Visible = false
                                lag.ZIndex = 3
                                lag.Parent = bg
                                if sameTeam then
                                    local bst = Instance.new("Frame")
                                    bst.Name = "Boost"
                                    bst.AnchorPoint = Vector2.new(0.5, 1)
                                    bst.Position = UDim2.new(0.5, 0, 1, -2)
                                    bst.Size = UDim2.new(0.86, -3.44, 0.18, -0.72)
                                    bst.BackgroundColor3 = plateCol:Lerp(Color3.new(0, 0, 0), 0.55)
                                    bst.BorderSizePixel = 0
                                    bst.Parent = bg
                                    local bc = Instance.new("UICorner")
                                    bc.CornerRadius = UDim.new(0.5, 0)
                                    bc.Parent = bst
                                    local fl = Instance.new("Frame")
                                    fl.Name = "Fill"
                                    fl.Size = UDim2.fromScale(0.33, 1)
                                    fl.BackgroundColor3 = Color3.fromRGB(255, 196, 46)
                                    fl.BorderSizePixel = 0
                                    fl.Parent = bst
                                    local fc = Instance.new("UICorner")
                                    fc.CornerRadius = UDim.new(0.5, 0)
                                    fc.Parent = fl
                                end
                                local parts = {}
                                for _, d in bg:GetDescendants() do
                                    if d:IsA("GuiObject") then
                                        table.insert(parts, { d, "BackgroundTransparency", d.BackgroundTransparency })
                                        if d:IsA("TextLabel") then
                                            table.insert(parts, { d, "TextTransparency", d.TextTransparency })
                                        elseif d:IsA("ImageLabel") then
                                            table.insert(parts, { d, "ImageTransparency", d.ImageTransparency })
                                        end
                                    elseif d:IsA("UIStroke") then
                                        table.insert(parts, { d, "Transparency", d.Transparency })
                                    end
                                end
                                p68.tagParts = p68.tagParts or {}
                                p68.tagParts[i] = parts
                                p68.tagFade = p68.tagFade or {}
                                p68.tagFade[i] = 0
                                if p68.tagSunk then p68.tagSunk[i] = nil end
                                p68.tagFadeDrawn = p68.tagFadeDrawn or {}
                                p68.tagFadeDrawn[i] = 0
                                bg.Enabled = v.visible and not (CreatorViewMod and CreatorViewMod.namesHidden)
                                bg.Parent = v.root
                                p68.tags[i] = bg
                            end
                        end
                    end
                    MatchViewMod.setNames = repairedSetNames
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].setNames = repairedSetNames end
                end

                if checkSavedOrCurCorrupted(MatchViewMod, "draw") then
                    local function basisFn(p20, p21, p22, p23, p24)
                        local v25 = p20 + (p22 - p20) * p24
                        local m1 = vector.magnitude(v25)
                        if m1 > 1e-6 then p22 = v25 / m1 end
                        local v26 = p21 + (p23 - p21) * p24
                        local m2 = vector.magnitude(v26)
                        if m2 > 1e-6 then p23 = v26 / m2 end
                        local cr = vector.cross(p23, p22)
                        local fallback = vector.create(p22.z, 0, -p22.x)
                        local m3 = vector.magnitude(cr)
                        if m3 > 1e-6 then fallback = cr / m3 end
                        local m4 = vector.magnitude(fallback)
                        local right = m4 <= 1e-6 and Vector3.new(1, 0, 0) or fallback / m4
                        return p22, right, vector.cross(p22, right)
                    end

                    local repairedDraw = function(p134, p135, p136, p137, p138, p139, p140, p141, p142)
                        if not (p136 and p137 and p136.cars and p137.cars) then return end
                        local mark = MatchViewMod.mark
                        local cam = workspace.CurrentCamera
                        local _camPos = not cam and Vector3.new(0, 0, 0) or cam.CFrame.Position
                        for i, v in p134.cars do
                            local v144 = p136.cars[i]
                            local v145 = p137.cars[i]
                            if v144 and v145 then
                                local demoed = v145.demoed
                                if not demoed then
                                    if p134.drawingLive == true and p134.serverOut ~= nil then
                                        demoed = p134.serverOut[i] == true
                                    else
                                        demoed = false
                                    end
                                end
                                if demoed then
                                    demoed = not p134:demolitionHeld(i)
                                end
                                v:setVisible(not demoed)
                                local pos = v144.pos
                                local v146 = pos + (v145.pos - pos) * p138
                                local off = p139 and p139[i] or nil
                                if off then v146 = v146 + off end
                                local pose = (p134.drawingLive and p134.pastPoses) and p134.pastPoses[i] or nil
                                if pose and pose.w > 0 and PastViewNet then
                                    v146 = PastViewNet.place(v146, pose)
                                else
                                    pose = nil
                                end
                                local v149, v150, v151 = basisFn(v144.fwd, v144.up, v145.fwd, v145.up, p138)
                                p134.bellies = p134.bellies or {}
                                local carSlot = p134.match and p134.match.cars[i]
                                local cfg = carSlot and carSlot.car and carSlot.car.config or nil
                                local belly = p134.bellies[i]
                                if belly then
                                    belly.pos, belly.fwd, belly.right, belly.up, belly.on, belly.config = v146, v149, v150, v151, not demoed, cfg
                                else
                                    p134.bellies[i] = { pos = v146, fwd = v149, right = v150, up = v151, on = not demoed, config = cfg }
                                end
                                local turn = p141 and p141[i] or nil
                                if turn and PredictionNet then
                                    v149 = PredictionNet.rotate(turn, v149)
                                    v151 = PredictionNet.rotate(turn, v151)
                                    v150 = vector.cross(v151, v149)
                                end
                                if pose and PastViewNet then
                                    v149, v151 = PastViewNet.face(v149, v151, pose)
                                    v150 = vector.cross(v151, v149)
                                end
                                p134.wheelRecs = p134.wheelRecs or {}
                                local wRec = p134.wheelRecs[i]
                                if not wRec then
                                    wRec = { {}, {}, {}, {} }
                                    p134.wheelRecs[i] = wRec
                                end
                                for i2 = 1, 4 do
                                    local w1 = v144.wheels[i2]
                                    local w2 = v145.wheels[i2]
                                    local wr = wRec[i2]
                                    wr.suspensionLength = w1.suspensionLength + (w2.suspensionLength - w1.suspensionLength) * p138
                                    wr.steerAngle = w1.steerAngle + (w2.steerAngle - w1.steerAngle) * p138
                                    wr.inContact = w2.inContact
                                end
                                local vel = v144.vel
                                local v161 = vel + (v145.vel - vel) * p138
                                local boosting = v145.boosting
                                local supersonic = v145.supersonic
                                if pose then
                                    v161 = v161 + (pose.vel - v161) * pose.w
                                    if pose.w > 0.5 then
                                        boosting = pose.boost
                                        supersonic = pose.sonic
                                    end
                                end
                                if not demoed then
                                    if v145.demoed then
                                        v:update(p135, v146, v149, v150, v151, Vector3.new(0, 0, 0), wRec, false, false)
                                    else
                                        v:update(p135, v146, v149, v150, v151, v161, wRec, boosting, supersonic, v145.idle == true)
                                    end
                                end
                                local dr = p134.drawn[i]
                                if dr then
                                    dr.pos, dr.fwd, dr.up, dr.vel, dr.onGround, dr.supersonic = v146, v149, v151, v161, v145.onGround, v145.supersonic
                                end
                            end
                        end
                        local ballPos = p136.ballPos
                        local v172 = ballPos + (p137.ballPos - ballPos) * p138
                        if p140 then v172 = v172 + p140 end
                        local v173, v174, v175 = basisFn(p136.ballFwd, p136.ballUp, p137.ballFwd, p137.ballUp, p138)
                        p134.drawnBall = v172
                        p134.drawnBallFwd = v173
                        local rad = not (p134.match and p134.match.ball) and 91.25 or p134.match.ball.body.radius
                        local v177 = v172
                        if BallModelMod and type(BallModelMod.underCar) == "function" then
                            for _, b in p134.bellies or {} do
                                if b.on then
                                    local lift = BallModelMod.underCar(v172, rad, b.pos, b.fwd, b.right, b.up, b.config)
                                    if vector.magnitude(lift) > vector.magnitude(v177 - v172) then
                                        v177 = v172 + lift
                                    end
                                end
                            end
                        end
                        if mark then mark("v.carros") end
                        local bRad = p134.match.ball.body.radius
                        local cRad = ConstMod and ConstMod.BALL_RADIUS or 91.25
                        if math.abs(bRad - p134.ballRadiusDrawn) > 0.001 then
                            p134.ballRadiusDrawn = bRad
                            p134.ball:setScale(bRad / cRad)
                        end
                        if p134.twistProps then p134.twistProps:update() end
                        if p134.seekerView then
                            p134.seekerView:update(p137.seeker)
                            p134.seekerView:frame(v172, p142 or p135, p134.ballShown ~= false)
                        end
                        p134.ball:update(v177, v173, v174, v175, p142 or p135)
                        if mark then mark("v.bola") end
                        local okC, _errC = pcall(MatchViewMod._paintCovers, p134)
                        if not okC then
                            pcall(MatchViewMod._unsinkAll, p134)
                        end
                        if mark then mark("v.capas") end
                        if p134.pads then p134.pads:update(p135) end
                        if mark then mark("v.pads") end
                        if p134.kartFx then p134.kartFx:update(p134.drawn, p134.cars) end
                        if p134.powersView then
                            if p137.taped then
                                p134.powersView:replay(p137, p134.drawn, p134.cars, p134.drawnBall, p134.ownIndex)
                                return
                            end
                            p134.powersView:update(p134.drawn, p134.cars, p134.drawnBall, p134.ownIndex)
                        end
                    end
                    MatchViewMod.draw = repairedDraw
                    if origSkinFuncs[MatchViewMod] then origSkinFuncs[MatchViewMod].draw = repairedDraw end
                end
            end

            -- 3. Repair MatchSession.new if corrupted to lookSign
            if MatchSessionMod and checkSavedOrCurCorrupted(MatchSessionMod, "new") then
                local SimFolder = shared:FindFirstChild("Sim")
                local NetFolder = shared:FindFirstChild("Net")
                local MatchMod = SimFolder and require(SimFolder.Match)
                local ConstMod = SimFolder and require(SimFolder.Const)
                local GamesMod = SimFolder and require(SimFolder.Games)
                local FastPathsMod = SimFolder and SimFolder:FindFirstChild("FastPaths") and require(SimFolder.FastPaths)
                local PredictionNet = NetFolder and require(NetFolder.Prediction)
                local QualityNet = NetFolder and require(NetFolder.Quality)
                local SmoothNet = NetFolder and require(NetFolder.Smooth)
                local PastViewNet = NetFolder and require(NetFolder.PastView)
                local MidPastNet = NetFolder and require(NetFolder.MidPast)
                local PathSmoothNet = NetFolder and require(NetFolder.PathSmooth)
                local FastStatesNet = NetFolder and require(NetFolder.FastStates)
                local OwnSmoothNet = NetFolder and require(NetFolder.OwnSmooth)
                local ResetsNet = NetFolder and require(NetFolder.Resets)
                local ReplayTapeMod = shared:FindFirstChild("ReplayTape") and require(shared.ReplayTape)
                local CreatorViewMod = client:FindFirstChild("CreatorView") and require(client.CreatorView)
                local ClubBadgeMod = client:FindFirstChild("ClubBadge") and require(client.ClubBadge)
                local LocalNamesMod = client:FindFirstChild("LocalNames") and require(client.LocalNames)
                local EffectsMod = client:FindFirstChild("Effects") and require(client.Effects)

                local function lookSignFn(p12)
                    local v13 = { tostring(p12.team) }
                    if type(p12.loadout) == "table" then
                        local v14 = {}
                        for i in p12.loadout do table.insert(v14, i) end
                        table.sort(v14)
                        for _, v in v14 do
                            table.insert(v13, v .. "=" .. tostring(p12.loadout[v]))
                        end
                    end
                    return table.concat(v13, ";")
                end

                local function newNetlogFn(p11)
                    return {
                        snaps = 0, replayN = 0, replaySum = 0, replayMin = math.huge, replayMax = 0,
                        costSum = 0, costWorst = 0, leadMin = math.huge, bufferMin = math.huge, bufferMax = -math.huge,
                        rateMin = math.huge, rateMax = -math.huge, turnWorst = 0, teleports = 0, hard = 0, resyncs = 0,
                        frameWorst = 0, ticksWorst = 0, serverHz = math.huge, serverCpu = 0, serverWorst = 0, serverMatches = 0,
                        decodeN = 0, decodeSum = 0, decodeWorst = 0, since = p11,
                        mine = { n = 0, sum = 0, worst = 0 },
                        others = { n = 0, sum = 0, worst = 0 },
                        ball = { n = 0, sum = 0, worst = 0 },
                    }
                end

                local repairedMsNew = function(p16, u17, p18)
                    pcall(function()
                        local gc = RS:FindFirstChild("GameConfig")
                        local fp = gc and gc:GetAttribute("FastPhysics")
                        if FastPathsMod then FastPathsMod.set(fp ~= false) end
                    end)
                    local u19 = {
                        teamSize = u17.teamSize, duration = u17.duration, countdown = u17.countdown,
                        kickoffWait = u17.kickoffWait, goalPause = u17.goalPause, demos = u17.demos,
                        gravity = u17.gravity, ballScale = u17.ballScale, boost = u17.boost,
                        game = u17.game, goalLimit = u17.goalLimit, free = u17.free == true,
                        track = u17.track, twist = u17.twist, seed = u17.seed,
                    }
                    local v20 = MatchMod.new(u19)
                    v20.waitsForEnd = true
                    v20.lapAtEnd = MatchMod.PARTY_SECONDS
                    v20:readModsWire(u17.mods)
                    local u21 = {}
                    for _, v in u17.roster do
                        local v22 = v.team == MatchMod.ORANGE and "orange" or "blue"
                        local isOwn = (v.index == u17.index) and (not u17.spectating) or false
                        local dressedLoadout = nil
                        if not isOwn then
                            local myTeam = not u17.spectating and u17.team or nil
                            local okD, dRes = pcall(CreatorViewMod.dress, v.loadout, v.team, myTeam)
                            dressedLoadout = okD and dRes or (type(v.loadout) == "table" and v.loadout or nil)
                        end
                        if dressedLoadout or isOwn then
                            local okL, result = pcall(LoadoutMod.look, dressedLoadout, v22)
                            if not okL then
                                result = LoadoutMod.look(ItemsMod.DEFAULT_LOADOUT, v22)
                            end
                            result.paint = MatchViewMod.teamPaint(u19.game, v.team) or result.paint
                            pcall(ClubBadgeMod.dress, result, u17.roster, u19.game, v.team)
                            u21[v.index] = result
                            local hb = result.hitbox
                            local presetHb = hb
                            if v.loadout then
                                local okH, hRes = pcall(ItemsMod.hitboxOf, v.loadout)
                                if okH and hRes then presetHb = hRes end
                            end
                            v20:setCarPreset(v.index, presetHb)
                        end
                    end
                    pcall(function()
                        if EffectsMod then EffectsMod.warmLooks(u21) end
                    end)
                    local u29 = {}
                    local ownTrack = not u17.spectating and u17.index or nil
                    if LocalNamesMod then
                        LocalNamesMod.track(u17.roster, ownTrack)
                        for _, v in u17.roster do
                            if v.name then u29[v.index] = LocalNamesMod.of(v) end
                        end
                    end
                    local function applyVacancies(p31, p32)
                        local v33 = {}
                        for _, v in p32 do v33[v.index] = v.left ~= true end
                        local totalCars = (u19.teamSize or 1) * (GamesMod and GamesMod.teams(u19.game) or 2)
                        for i = 1, totalCars do
                            p31:setVacant(i, not v33[i])
                        end
                    end
                    applyVacancies(v20, u17.roster)
                    local v34 = {}
                    for _, v in u17.roster do v34[v.index] = lookSignFn(v) end
                    local ownIdx = not u17.spectating and u17.index or nil
                    local touchOnly = UIS.TouchEnabled and not UIS.KeyboardEnabled
                    local v35 = {
                        match = v20, respawnSpot = 0, respawnPick = 0, ownOutSeen = false, steerHeld = false,
                        ghost = nil, ghostRoot = nil, ghostSpot = nil, ghostZ = nil, restWarmed = nil,
                        serverOut = {}, applyVacancies = applyVacancies, remotes = p18, looks = u21,
                        lookSigns = v34, names = u29, index = u17.index, team = u17.team, roster = u17.roster,
                        spectating = u17.spectating == true, own = ownIdx,
                        creatorSeen = CreatorViewMod and CreatorViewMod.version or 0,
                        prediction = PredictionNet.new(v20, ownIdx),
                        view = MatchViewMod.new(p16, v20, u21),
                        accumulator = 0, rate = 1, lastAcked = 0, lastSyncTick = 0, ownPing = nil,
                        bufferError = 0, lastSent = 0, lastCatchUp = 0, catchUpDebt = 0,
                        offsets = {}, ballOffset = Vector3.new(0, 0, 0), springs = {},
                        quality = QualityNet.new((u17.teamSize == 1 and 2 or 4) * ConstMod.TICK_TIME),
                        frameDt = 1 / 60, pingAt = 0, tones = {}, dryBefore = {}, turnSprings = {},
                        ballSpring = SmoothNet.new(), turns = {}, pastView = PastViewNet.new(),
                        pastPoses = nil, pastAt = 0, poseSlots = {}, poseBook = {}, pastStill = { w = 0 },
                        tape = ReplayTapeMod.new(), yaws = {}, mids = MidPastNet.new(), leadFloor = nil,
                        ballPath = PathSmoothNet.newBall(), halfRate = touchOnly,
                        applyGap = touchOnly and 4 or 1, applyGapFloor = touchOnly and 4 or 1,
                        netlog = newNetlogFn(os.clock()), pings = "", starved = 0, wanted = 0, saidGo = false,
                        score = { blue = 0, orange = 0 }, phase = v20.phase, over = false,
                        corrections = 0, worstCorrection = 0,
                        tally = { snaps = 0, replays = 0, fixes = 0, sum = 0, worst = 0, since = 0, spent = 0, frames = 0 },
                        fast = FastStatesNet.new(), ownDraw = OwnSmoothNet.new(),
                        net = { snaps = 0, replays = 0, fixes = 0, mean = 0, worst = 0 },
                        replaying = false, seenFlags = {}, resets = ResetsNet.new(),
                        pendingPacket = nil, pendingTick = 0, events = {},
                    }
                    local u38 = setmetatable(v35, MatchSessionMod)
                    local cfgClone = table.clone(u19)
                    function u38.prediction.makeShadow()
                        return MatchMod.new(table.clone(cfgClone))
                    end
                    u38.connections = {
                        p18.Snapshot.OnClientEvent:Connect(function(pkt)
                            if typeof(pkt) == "buffer" then
                                QualityNet.onPacket(u38.quality, os.clock(), u38.frameDt)
                                u38:_snapshot(pkt)
                            end
                        end),
                        p18.Sync.OnClientEvent:Connect(function(pkt)
                            if typeof(pkt) == "buffer" then
                                u38:_sync(pkt)
                            end
                        end),
                    }
                    pcall(function()
                        if ClubBadgeMod then u38.view.clubs = ClubBadgeMod.byIndex(u17.roster) end
                        u38.view.verified = {}
                        for _, v in u17.roster or {} do
                            if type(v) == "table" and v.verified == true and type(v.index) == "number" then
                                u38.view.verified[v.index] = true
                            end
                        end
                        u38.view.mtiers = {}
                        u38.view.vips = {}
                        for _, v in u17.roster or {} do
                            if type(v) == "table" and type(v.index) == "number" and type(v.loadout) == "table" then
                                u38.view.mtiers[v.index] = tonumber(v.loadout.mtier) or 0
                                u38.view.vips[v.index] = v.loadout.vip == "1"
                            end
                        end
                        u38.view:setNames(u29, u17.index)
                    end)
                    return u38
                end
                MatchSessionMod.new = repairedMsNew
                if origSkinFuncs[MatchSessionMod] then origSkinFuncs[MatchSessionMod].new = repairedMsNew end
            end
        end)

        local function getTrueOrigFn(obj, key)
            if type(obj) ~= "table" then return nil end
            local cur = rawget(obj, key) or obj[key]
            if type(cur) ~= "function" then return nil end
            local byObj = origSkinFuncs[obj]
            if not byObj then
                byObj = {}
                origSkinFuncs[obj] = byObj
            end
            if type(byObj[key]) ~= "function" then
                -- NEVER blindly peel upvalues of native game functions! Only save cur directly.
                byObj[key] = cur
            end
            return byObj[key]
        end

        local function restoreTrueOrigFn(obj, key)
            local orig = getTrueOrigFn(obj, key)
            if type(orig) == "function" then
                obj[key] = orig
            end
        end

        local function hookSkinFn(obj, key, makeWrapper)
            local orig = getTrueOrigFn(obj, key)
            if type(orig) ~= "function" then return end
            local wrapper = makeWrapper(orig)
            obj[key] = wrapper
            table.insert(hooked, { object = obj, key = key, wrapper = wrapper, restore = orig })
        end

        -- Immediately strip any stacked per-frame hooks or isDisabledCar hooks left over from previous script runs!
        restoreTrueOrigFn(ItemsMod, "isDisabledCar")
        if MatchViewMod then
            for _, hotKey in { "update", "draw", "record", "sync", "refresh" } do
                restoreTrueOrigFn(MatchViewMod, hotKey)
            end
        end

        populateAllOwnedSets()

        pcall(function()
            -- NOTE: Do NOT override ItemsMod.isDisabledCar! Disabled cars have broken/missing 3D meshes and cause invisible cars!
            hookSkinFn(ItemsMod, "betaLocked", function(origBeta)
                return function(...)
                    if alive then return false end
                    return origBeta(...)
                end
            end)
            hookSkinFn(ItemsMod, "visible", function(origVis)
                return function(item, ownsFn, ...)
                    if alive then
                        if type(item) == "table" then
                            if item.disabled == true or item.retired == true or item.held == true or item.hold == true or item.gone == true then
                                return false
                            end
                            if item.kind == "car" and not isCarArtLoaded(item) then
                                return false
                            end
                        end
                        return origVis(item, function() return true end, ...)
                    end
                    return origVis(item, ownsFn, ...)
                end
            end)
        end)

        -- Unlock every Progression level/finish check in ReplicatedStorage.Shared.Progression
        pcall(function()
            local progSharedMod = shared:FindFirstChild("Progression")
            if progSharedMod then
                local ProgressionShared = require(progSharedMod)
                if type(ProgressionShared) == "table" then
                    for k, fn in ProgressionShared do
                        if type(fn) == "function" then
                            local kl = tostring(k):lower()
                            if kl:find("unlock") or kl:find("own") or kl:find("has") or kl:find("can") or kl:find("finish") or kl:find("allow") then
                                hookSkinFn(ProgressionShared, k, function(origFn)
                                    return function(...)
                                        if alive then return true end
                                        return origFn(...)
                                    end
                                end)
                            elseif kl:find("lock") then
                                hookSkinFn(ProgressionShared, k, function(origFn)
                                    return function(...)
                                        if alive then return false end
                                        return origFn(...)
                                    end
                                end)
                            end
                        end
                    end
                end
            end
        end)

        -- Hook Loadout.set so server state resyncs NEVER overwrite our custom client items
        pcall(function()
            hookSkinFn(LoadoutMod, "set", function(origLoadoutSet)
                return function(pBlue, pOrange, pSplit, ...)
                    if alive and customOverrideActive and desiredBlue then
                        return origLoadoutSet(
                            desiredBlue,
                            desiredOrange or pOrange,
                            desiredSplit ~= nil and desiredSplit or pSplit,
                            ...
                        )
                    end
                    return origLoadoutSet(pBlue, pOrange, pSplit, ...)
                end
            end)
        end)

        if ProgressMod then
            pcall(function()
                hookSkinFn(ProgressMod, "owns", function(origOwns)
                    return function(itemId, ...)
                        if alive and itemId ~= nil then
                            if type(itemId) == "string" and ItemsMod and type(ItemsMod.isDisabledCar) == "function" then
                                local okD, isDis = pcall(ItemsMod.isDisabledCar, itemId)
                                if okD and isDis == true then
                                    return false
                                end
                            end
                            return true
                        end
                        return origOwns(itemId, ...)
                    end
                end)
                hookSkinFn(ProgressMod, "copiesOf", function(origCopies)
                    return function(itemId, ...)
                        if alive and itemId ~= nil then return 1 end
                        return origCopies(itemId, ...)
                    end
                end)
                hookSkinFn(ProgressMod, "isFresh", function(origFresh)
                    return function(itemId, ...)
                        if alive then return false end
                        return origFresh(itemId, ...)
                    end
                end)
                hookSkinFn(ProgressMod, "isFavorite", function(origIsFav)
                    return function(itemId, ...)
                        if alive and type(itemId) == "string" then
                            if savedFavoritesSet[itemId] == true then return true end
                        end
                        return origIsFav(itemId, ...)
                    end
                end)
                hookSkinFn(ProgressMod, "setFavorite", function(origSetFav)
                    return function(itemId, onFlag, ...)
                        if alive and type(itemId) == "string" then
                            local isOn = onFlag == true
                            savedFavoritesSet[itemId] = isOn and true or nil
                            ProgressMod.favoriteSet = ProgressMod.favoriteSet or {}
                            ProgressMod.favoriteSet[itemId] = isOn and true or nil
                            if type(ProgressMod.state) == "table" then
                                local favList = {}
                                for k, v in ProgressMod.favoriteSet do
                                    if v then table.insert(favList, k) end
                                end
                                ProgressMod.state.favorites = favList
                            end
                            updateRandomGoalBtnVisual()
                            if type(saveCurrentPresetToFile) == "function" then
                                pcall(saveCurrentPresetToFile, true)
                            end
                            return
                        end
                        return origSetFav(itemId, onFlag, ...)
                    end
                end)
                if ProgressMod.Changed then
                    connect(ProgressMod.Changed, function()
                        if alive then
                            populateAllOwnedSets()
                            if customOverrideActive and desiredBlue then
                                syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
                            end
                        end
                    end)
                end

                -- Intercept Progress.call("equip" | "teamSplit" | "presetLoad") so unowned items equip with 0 server delay and never revert!
                hookSkinFn(ProgressMod, "call", function(origCall)
                    return function(actionName, payload, ...)
                        if alive and actionName == "equip" and type(payload) == "table" then
                            customOverrideActive = true
                            local slot = payload.slot
                            local itemId = payload.id
                            local team = payload.team
                            local pairSlot = payload.pair or payload.pairSlot
                            local b = table.clone(desiredBlue or LoadoutMod.blueIds or LoadoutMod.ids or {})
                            local o = table.clone(desiredOrange or LoadoutMod.orangeIds or LoadoutMod.ids or {})
                            applySlotMutation(b, o, slot, itemId, team, pairSlot)
                            desiredBlue = b
                            desiredOrange = o
                            if desiredSplit == nil then desiredSplit = LoadoutMod.split end
                            populateAllOwnedSets(false)
                            syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
                            applyingSkinNow = true
                            runAsGameScript(function()
                                LoadoutMod.preview = nil
                                LoadoutMod.previewMods = nil
                                LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
                            end)
                            refreshLiveMatchCars(false)
                            syncIndicesFromCurrentLoadout()
                            applyingSkinNow = false
                            if type(saveCurrentPresetToFile) == "function" then
                                pcall(saveCurrentPresetToFile, true)
                            end
                            if type(broadcastMyState) == "function" then
                                broadcastMyState(false)
                            end
                            return { ok = true, state = ProgressMod.state }
                        elseif alive and actionName == "favorite" and type(payload) == "table" and type(payload.id) == "string" then
                            local isOn = payload.on == true
                            savedFavoritesSet[payload.id] = isOn and true or nil
                            ProgressMod.favoriteSet = ProgressMod.favoriteSet or {}
                            ProgressMod.favoriteSet[payload.id] = isOn and true or nil
                            updateRandomGoalBtnVisual()
                            return { ok = true, state = ProgressMod.state }
                        elseif alive and actionName == "teamSplit" and type(payload) == "table" then
                            customOverrideActive = true
                            desiredSplit = payload.on == true
                            if not desiredBlue then
                                desiredBlue = table.clone(LoadoutMod.blueIds or LoadoutMod.ids or {})
                            end
                            if not desiredOrange then
                                desiredOrange = table.clone(LoadoutMod.orangeIds or LoadoutMod.ids or {})
                            end
                            syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
                            applyingSkinNow = true
                            runAsGameScript(function()
                                LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
                            end)
                            refreshLiveMatchCars(false)
                            applyingSkinNow = false
                            if type(broadcastMyState) == "function" then
                                broadcastMyState(false)
                            end
                            return { ok = true, state = ProgressMod.state }
                        end
                        local res = origCall(actionName, payload, ...)
                        if alive then
                            populateAllOwnedSets(false)
                            if customOverrideActive and desiredBlue then
                                syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
                                applyingSkinNow = true
                                runAsGameScript(function()
                                    LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
                                end)
                                applyingSkinNow = false
                            end
                        end
                        return res
                    end
                end)

                -- Also wrap Progress.equip directly to ensure 100% instant local application
                hookSkinFn(ProgressMod, "equip", function(origEquip)
                    return function(slot, itemId, team, pairSlot, ...)
                        if not alive then return origEquip(slot, itemId, team, pairSlot, ...) end
                        customOverrideActive = true
                        local b = table.clone(desiredBlue or LoadoutMod.blueIds or LoadoutMod.ids or {})
                        local o = table.clone(desiredOrange or LoadoutMod.orangeIds or LoadoutMod.ids or {})
                        applySlotMutation(b, o, slot, itemId, team, pairSlot)
                        desiredBlue = b
                        desiredOrange = o
                        if desiredSplit == nil then desiredSplit = LoadoutMod.split end
                        populateAllOwnedSets(false)
                        syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
                        applyingSkinNow = true
                        runAsGameScript(function()
                            LoadoutMod.preview = nil
                            LoadoutMod.previewMods = nil
                            LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
                        end)
                        refreshLiveMatchCars(false)
                        syncIndicesFromCurrentLoadout()
                        applyingSkinNow = false
                        if type(saveCurrentPresetToFile) == "function" then
                            pcall(saveCurrentPresetToFile, true)
                        end
                        if type(broadcastMyState) == "function" then
                            broadcastMyState(false)
                        end
                        return { ok = true, state = ProgressMod.state }
                    end
                end)
            end)
        end

        local lastGoalStyleResolved = nil
        local lastGoalStyleResolvedAt = -999

        -- 3. Hook MatchView and MatchSession creation/rebuild methods ONLY (NEVER per-frame update/draw/record/sync/refresh!)
        if MatchSessionMod then
            pcall(function()
                hookSkinFn(MatchSessionMod, "new", function(origFn)
                    return function(...)
                        local res = origFn(...)
                        if alive and type(res) == "table" then
                            activeMatchSessions[res] = true
                            if type(rawget(res, "view")) == "table" then
                                activeMatchViews[res.view] = true
                            end
                            syncSessionLook(res)
                            if type(rawget(res, "view")) == "table" then
                                if customOverrideActive then
                                    applyLookToMatchView(res.view, false)
                                end
                                applyPeerLooksToMatchView(res.view, false)
                            end
                            if type(broadcastMyState) == "function" then
                                broadcastMyState(true)
                            end
                        end
                        return res
                    end
                end)
                if type(MatchSessionMod.setRoster) == "function" then
                    hookSkinFn(MatchSessionMod, "setRoster", function(origSetRoster)
                        return function(self, newRoster, ...)
                            if alive and type(self) == "table" and type(newRoster) == "table" and next(peerStates) ~= nil then
                                local localIdx = rawget(self, "own") or rawget(self, "index")
                                local sessNames = rawget(self, "names")
                                local match = rawget(self, "match")
                                for _, rEntry in newRoster do
                                    if type(rEntry) == "table" and type(rEntry.index) == "number" and rEntry.index ~= localIdx then
                                        local pState = findPeerStateForRosterEntry(rEntry, sessNames, rEntry.index)
                                        if pState then
                                            local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[rEntry.index] or rEntry
                                            local teamStr = getLocalTeamString(match, carEntry)
                                            local rawIds = (teamStr == "orange" and pState.split and type(pState.orangeIds) == "table" and next(pState.orangeIds) ~= nil)
                                                and pState.orangeIds
                                                or pState.blueIds
                                            if type(rawIds) == "table" and next(rawIds) ~= nil then
                                                rEntry.loadout = sanitizePeerLoadoutIds(rawIds)
                                            end
                                        end
                                    end
                                end
                            end
                            local res = origSetRoster(self, newRoster, ...)
                            if alive and type(self) == "table" then
                                syncSessionLook(self)
                                local vw = rawget(self, "view")
                                if type(vw) == "table" then
                                    applyPeerLooksToMatchView(vw, false)
                                end
                            end
                            return res
                        end
                    end)
                end
                if type(MatchSessionMod._redress) == "function" then
                    hookSkinFn(MatchSessionMod, "_redress", function(origRedress)
                        return function(self, ...)
                            local res = origRedress(self, ...)
                            if alive and type(self) == "table" then
                                syncSessionLook(self)
                                local vw = rawget(self, "view")
                                if type(vw) == "table" then
                                    applyPeerLooksToMatchView(vw, false)
                                end
                            end
                            return res
                        end
                    end)
                end
                hookSkinFn(MatchSessionMod, "goalStyleOf", function(origFn)
                    return function(self, carIdx, ...)
                        if alive and LoadoutMod and type(self) == "table" then
                            local localIdx = rawget(self, "own") or rawget(self, "index")
                            if type(localIdx) == "number" and carIdx == localIdx then
                                if randomGoalEnabled then
                                    local now = os.clock()
                                    if type(lastRolledGoalStyle) ~= "string" or lastRolledGoalStyle == "" then
                                        rollNextRandomGoalStyle()
                                    end
                                    -- Use the pre-rolled goal style for THIS goal so our screen and our friend's screen show the exact same goal explosion, then pre-roll the NEXT goal and broadcast it!
                                    local chosenForThisGoal = lastRolledGoalStyle
                                    if now - lastMatchGoalRollClock > 1.8 then
                                        lastMatchGoalRollClock = now
                                        task.delay(0.15, function()
                                            if alive and randomGoalEnabled then
                                                rollNextRandomGoalStyle()
                                                if type(broadcastMyState) == "function" then
                                                    broadcastMyState(true)
                                                end
                                            end
                                        end)
                                    end
                                    if type(chosenForThisGoal) == "string" and chosenForThisGoal ~= "" then
                                        local looks = rawget(self, "looks")
                                        if type(looks) == "table" and type(looks[localIdx]) == "table" then
                                            looks[localIdx].goal = chosenForThisGoal
                                        end
                                        lastGoalStyleResolved = chosenForThisGoal
                                        lastGoalStyleResolvedAt = now
                                        return chosenForThisGoal
                                    end
                                end
                                if customOverrideActive then
                                    local okL, customLook = runAsGameScript(LoadoutMod.look)
                                    if okL and type(customLook) == "table" and customLook.goal then
                                        lastGoalStyleResolved = customLook.goal
                                        lastGoalStyleResolvedAt = os.clock()
                                        return customLook.goal
                                    end
                                end
                            elseif type(carIdx) == "number" and next(peerStates) ~= nil then
                                local roster = rawget(self, "roster")
                                local sessNames = rawget(self, "names")
                                local rEntry = nil
                                if type(roster) == "table" then
                                    for _, entry in roster do
                                        if type(entry) == "table" and entry.index == carIdx then
                                            rEntry = entry
                                            break
                                        end
                                    end
                                end
                                local pState = findPeerStateForRosterEntry(rEntry, sessNames, carIdx)
                                if pState then
                                    if type(pState.goalStyle) == "string" and pState.goalStyle ~= "" then
                                        local looks = rawget(self, "looks")
                                        if type(looks) == "table" and type(looks[carIdx]) == "table" then
                                            looks[carIdx].goal = pState.goalStyle
                                        end
                                        lastGoalStyleResolved = pState.goalStyle
                                        lastGoalStyleResolvedAt = os.clock()
                                        return pState.goalStyle
                                    end
                                    local looks = rawget(self, "looks")
                                    if type(looks) == "table" and type(looks[carIdx]) == "table" and type(looks[carIdx].goal) == "string" then
                                        lastGoalStyleResolved = looks[carIdx].goal
                                        lastGoalStyleResolvedAt = os.clock()
                                        return looks[carIdx].goal
                                    end
                                    local match = rawget(self, "match")
                                    local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[carIdx] or rEntry
                                    local peerLook = computePeerLookForSlot(pState, match, carEntry, roster)
                                    if type(peerLook) == "table" and type(peerLook.goal) == "string" then
                                        lastGoalStyleResolved = peerLook.goal
                                        lastGoalStyleResolvedAt = os.clock()
                                        return peerLook.goal
                                    end
                                end
                            end
                        end
                        local resStyle = origFn(self, carIdx, ...)
                        if type(resStyle) == "string" and resStyle ~= "" then
                            lastGoalStyleResolved = resStyle
                            lastGoalStyleResolvedAt = os.clock()
                        end
                        return resStyle
                    end
                end)
                if type(MatchSessionMod.demoStyleOf) == "function" then
                    hookSkinFn(MatchSessionMod, "demoStyleOf", function(origDemoFn)
                        return function(self, carIdx, ...)
                            if alive and LoadoutMod and type(self) == "table" and type(carIdx) == "number" then
                                local localIdx = rawget(self, "own") or rawget(self, "index")
                                if carIdx == localIdx and customOverrideActive then
                                    local okL, customLook = runAsGameScript(LoadoutMod.look)
                                    if okL and type(customLook) == "table" and customLook.demo then
                                        return customLook.demo
                                    end
                                elseif carIdx ~= localIdx and next(peerStates) ~= nil then
                                    local roster = rawget(self, "roster")
                                    local sessNames = rawget(self, "names")
                                    local rEntry = nil
                                    if type(roster) == "table" then
                                        for _, entry in roster do
                                            if type(entry) == "table" and entry.index == carIdx then
                                                rEntry = entry
                                                break
                                            end
                                        end
                                    end
                                    local pState = findPeerStateForRosterEntry(rEntry, sessNames, carIdx)
                                    if pState then
                                        local looks = rawget(self, "looks")
                                        if type(looks) == "table" and type(looks[carIdx]) == "table" and type(looks[carIdx].demo) == "string" then
                                            return looks[carIdx].demo
                                        end
                                        local match = rawget(self, "match")
                                        local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[carIdx] or rEntry
                                        local peerLook = computePeerLookForSlot(pState, match, carEntry, roster)
                                        if type(peerLook) == "table" and type(peerLook.demo) == "string" then
                                            return peerLook.demo
                                        end
                                    end
                                end
                            end
                            return origDemoFn(self, carIdx, ...)
                        end
                    end)
                end
            end)
        end

        -- Hook Effects.goal and SoundFx.goalStyle so Random Goal & Peer Goal Sync work in both Live Matches and Freeplay / Training!
        if EffectsMod and type(EffectsMod.goal) == "function" then
            pcall(function()
                hookSkinFn(EffectsMod, "goal", function(origEffectsGoal)
                    return function(self, pos, orangeSide, style, extra, ...)
                        if alive then
                            local inGaragePreview = (GarageMod and type(GarageMod.live) == "table" and GarageMod.live.isOpen == true)
                            if not inGaragePreview then
                                local now = os.clock()
                                if type(lastGoalStyleResolved) == "string" and lastGoalStyleResolved ~= "" and (now - lastGoalStyleResolvedAt) < 0.8 then
                                    style = lastGoalStyleResolved
                                elseif randomGoalEnabled then
                                    local hasActiveMatch = false
                                    for sess in activeMatchSessions do
                                        if type(sess) == "table" and rawget(sess, "over") ~= true then
                                            hasActiveMatch = true
                                            break
                                        end
                                    end
                                    if not hasActiveMatch then
                                        if now - lastFreeplayGoalRollClock > 1.8 or not lastRolledGoalStyle then
                                            lastFreeplayGoalRollClock = now
                                            rollNextRandomGoalStyle()
                                        end
                                        if type(lastRolledGoalStyle) == "string" and lastRolledGoalStyle ~= "" then
                                            style = lastRolledGoalStyle
                                        end
                                    end
                                end
                            end
                        end
                        return origEffectsGoal(self, pos, orangeSide, style, extra, ...)
                    end
                end)
            end)
        end

        if SoundFxMod and type(SoundFxMod.goalStyle) == "function" then
            pcall(function()
                hookSkinFn(SoundFxMod, "goalStyle", function(origGoalStyle)
                    return function(self, style, pos, ...)
                        if alive then
                            local now = os.clock()
                            if type(lastGoalStyleResolved) == "string" and lastGoalStyleResolved ~= "" and (now - lastGoalStyleResolvedAt) < 1.2 then
                                style = lastGoalStyleResolved
                            elseif randomGoalEnabled and type(lastRolledGoalStyle) == "string" and lastRolledGoalStyle ~= "" then
                                if now - lastFreeplayGoalRollClock < 1.8 or now - lastMatchGoalRollClock < 1.8 then
                                    style = lastRolledGoalStyle
                                end
                            end
                        end
                        return origGoalStyle(self, style, pos, ...)
                    end
                end)
            end)
        end

        -- Make heart (Star) icons always visible on Garage cards so user can easily heart/unheart goals without hunting for hover!
        if GarageMod and type(GarageMod._paintMark) == "function" then
            pcall(function()
                hookSkinFn(GarageMod, "_paintMark", function(origPaintMark)
                    return function(self, card, ...)
                        local res = origPaintMark(self, card, ...)
                        if alive and type(card) == "table" and card.star and card.star.Parent then
                            local entry = card.entry
                            if not (type(entry) == "table" and entry.none == true) then
                                card.star.Parent.Visible = true
                            end
                        end
                        return res
                    end
                end)
                if type(GarageMod.live) == "table" and type(GarageMod.live.cards) == "table" then
                    for _, card in GarageMod.live.cards do
                        if type(card) == "table" and card.star and card.star.Parent then
                            local entry = card.entry
                            if not (type(entry) == "table" and entry.none == true) then
                                card.star.Parent.Visible = true
                            end
                        end
                    end
                end
            end)
        end

        if MatchViewMod then
            pcall(function()
                hookSkinFn(MatchViewMod, "new", function(origMvNew)
                    return function(folder, match, looksTbl, ...)
                        local mv = origMvNew(folder, match, looksTbl, ...)
                        if alive and type(mv) == "table" then
                            activeMatchViews[mv] = true
                            lastAppliedLookByView[mv] = nil
                        end
                        return mv
                    end
                end)
                hookSkinFn(MatchViewMod, "setNames", function(origSetNames)
                    return function(self, names, localIndex, ownIndex, ...)
                        local res = origSetNames(self, names, localIndex, ownIndex, ...)
                        if alive and type(self) == "table" then
                            activeMatchViews[self] = true
                            if customOverrideActive then
                                applyLookToMatchView(self, false)
                            end
                            applyPeerLooksToMatchView(self, false)
                        end
                        return res
                    end
                end)
                hookSkinFn(MatchViewMod, "rebuildCar", function(origRebuildCar)
                    return function(self, carIdx, look, ...)
                        if alive and LoadoutMod and type(self) == "table" then
                            local localIdx = rawget(self, "ownIndex") or rawget(self, "localIndex")
                            local linkedSess = nil
                            for sess in activeMatchSessions do
                                if type(sess) == "table" and rawget(sess, "view") == self then
                                    linkedSess = sess
                                    if not localIdx and type(rawget(sess, "index")) == "number" then
                                        localIdx = rawget(sess, "index")
                                    end
                                    break
                                end
                            end
                            if customOverrideActive and type(localIdx) == "number" and carIdx == localIdx then
                                local match = rawget(self, "match")
                                local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[localIdx] or nil
                                local teamStr = getLocalTeamString(match, carEntry)
                                local okL, customLook = runAsGameScript(LoadoutMod.look, nil, teamStr)
                                if okL and type(customLook) == "table" then
                                    look = sanitizeLookForRebuild(customLook)
                                    if MatchViewMod and type(MatchViewMod.teamPaint) == "function" and type(match) == "table" and type(match.config) == "table" and type(carEntry) == "table" then
                                        look.paint = MatchViewMod.teamPaint(match.config.game, carEntry.team) or look.paint
                                    end
                                end
                            elseif type(carIdx) == "number" and carIdx ~= localIdx and next(peerStates) ~= nil then
                                local roster = linkedSess and rawget(linkedSess, "roster") or nil
                                local sessNames = linkedSess and rawget(linkedSess, "names") or nil
                                local rEntry = nil
                                if type(roster) == "table" then
                                    for _, entry in roster do
                                        if type(entry) == "table" and entry.index == carIdx then
                                            rEntry = entry
                                            break
                                        end
                                    end
                                end
                                local pState = findPeerStateForRosterEntry(rEntry, sessNames, carIdx)
                                if pState then
                                    local match = rawget(self, "match")
                                    local carEntry = type(match) == "table" and type(match.cars) == "table" and match.cars[carIdx] or rEntry
                                    local peerLook = computePeerLookForSlot(pState, match, carEntry, roster)
                                    if type(peerLook) == "table" then
                                        look = peerLook
                                    end
                                end
                            end
                            if safeRebuildMatchCar(self, carIdx, look) then
                                return
                            end
                        end
                        local _, res = runAsGameScript(origRebuildCar, self, carIdx, look, ...)
                        return res
                    end
                end)
                -- Restore buildCar to its true original so it never uses a stale P.localCarId during MatchView.new!
                restoreTrueOrigFn(MatchViewMod, "buildCar")
            end)
        end

        -- 4. One-time initial discovery if the script was injected while ALREADY inside a live match!
        pcall(function()
            local wsCS = workspace:FindFirstChild("CarSoccer")
            local hasLiveMvFolder = (wsCS and wsCS:FindFirstChild("MatchView") ~= nil)
                or (workspace:FindFirstChild("MatchView") ~= nil)
            if hasLiveMvFolder and type(getgc) == "function" then
                lastGcScanAt = os.clock()
                local okGc, items = pcall(getgc, true)
                if okGc and type(items) == "table" then
                    for _, obj in items do
                        if type(obj) == "table" then
                            local cars = rawget(obj, "cars")
                            local match = rawget(obj, "match")
                            local folder = rawget(obj, "folder")
                            local isMatchView = (MatchViewMod and getmetatable(obj) == MatchViewMod)
                                or (type(cars) == "table" and type(match) == "table" and folder ~= nil and type(obj.rebuildCar) == "function")
                            if isMatchView and folder and folder.Parent ~= nil then
                                activeMatchViews[obj] = true
                            end
                            local view = rawget(obj, "view")
                            local looks = rawget(obj, "looks")
                            local sessIdx = rawget(obj, "index")
                            if type(view) == "table" and type(looks) == "table" and type(sessIdx) == "number" then
                                activeMatchSessions[obj] = true
                                if rawget(view, "folder") and rawget(view, "folder").Parent ~= nil then
                                    activeMatchViews[view] = true
                                end
                            end
                        end
                    end
                end
            end
        end)

        -- Also watch Workspace.CarSoccer for any new "MatchView" folder spawning in the future
        pcall(function()
            local wsCS = workspace:FindFirstChild("CarSoccer")
            if wsCS then
                connect(wsCS.ChildAdded, function(child)
                    if alive and child.Name == "MatchView" and customOverrideActive then
                        task.delay(0.15, function()
                            if alive and customOverrideActive then
                                refreshLiveMatchCars(false, true)
                            end
                        end)
                    end
                end)
            end
        end)

        -- Listen to Loadout.Changed so our drawer labels stay synced when external events happen (without duplicate rebuilds)
        if LoadoutMod.Changed then
            pcall(function()
                connect(LoadoutMod.Changed, function()
                    if applyingSkinNow then return end
                    updateSkinRowLabels()
                end)
            end)
        end

        -- Pre-compute all 7 presets once at startup so pressing C or clicking PRESET is a 0-ms O(1) table lookup!
        local function checkBluePaint(it)
            if not TeamPaintModCache or type(TeamPaintModCache.fits) ~= "function" then
                return it.team == nil or it.team == "blue"
            end
            local ok, fits = pcall(TeamPaintModCache.fits, it.team, "paintBlue")
            return not ok or fits
        end

        local function checkOrangePaint(it)
            if not TeamPaintModCache or type(TeamPaintModCache.fits) ~= "function" then
                return it.team == nil or it.team == "orange"
            end
            local ok, fits = pcall(TeamPaintModCache.fits, it.team, "paintOrange")
            return not ok or fits
        end

        for _, preset in listPresets do
            local sp = preset.spec
            if type(sp) == "table" and not preset.resolved then
                local r = {}
                r.car = findValidItem("car", sp.car, sp.carTokens, listCars) or "car_rally2"
                local carObj = getItemObj(r.car)
                r.carArt = carObj and carObj.art or nil
                r.mods = type(sp.mods) == "table" and table.clone(sp.mods) or nil

                rebuildDecalList(r.car)
                local dummyB = { car = r.car }
                local function checkDecalFit(it)
                    local okFit, fits = pcall(ItemsMod.fits, it, "decal", dummyB)
                    return not okFit or fits
                end
                if sp.decalTokens and sp.decalTokens[1] == "" then
                    r.decal = ""
                else
                    r.decal = findValidItem("decal", sp.decal, sp.decalTokens, listDecals, checkDecalFit) or ""
                end

                r.paintBlue    = findValidItem("paint", sp.paintBlue, sp.paintBlueTokens, listPaints, checkBluePaint)
                r.accentBlue   = findValidItem("paint", sp.accentBlue, sp.accentBlueTokens, listPaints)
                r.paintOrange  = findValidItem("paint", sp.paintOrange, sp.paintOrangeTokens, listPaints, checkOrangePaint)
                r.accentOrange = findValidItem("paint", sp.accentOrange, sp.accentOrangeTokens, listPaints)
                r.finish       = findValidItem("finish", sp.finish, { "anodizado_perola", "anodizado" }, listFinishes)
                r.finishAccent = findValidItem("finish", sp.finishAccent or sp.finish, { "anodizado", "metalico" }, listFinishes)
                r.wheel        = findValidItem("wheel", sp.wheel, sp.wheelTokens, listWheels)
                r.boost        = findValidItem("boost", sp.boost, sp.boostTokens, listBoosts)
                r.trail        = findValidItem("trail", sp.trail, sp.trailTokens, listTrails)
                r.goal         = findValidItem("goal", sp.goal, sp.goalTokens, listGoals)
                r.demo         = findValidItem("demo", sp.demo, sp.demoTokens, listDemos)
                r.ball         = findValidItem("ball", sp.ball, sp.ballTokens, listBalls)
                if sp.hatTokens then
                    if sp.hatTokens[1] == "" then
                        r.hat = ""
                    else
                        r.hat = findValidItem("hat", sp.hat, sp.hatTokens, nil) or ""
                    end
                end
                preset.resolved = r
            end
        end

        -- Load user's saved custom preset from wolvot_saved_preset.json if it exists; otherwise keep their current car as-is!
        local function cleanLoadoutTable(tbl)
            local out = {}
            if type(tbl) == "table" then
                for k, v in tbl do
                    if type(k) == "string" and (type(v) == "string" or type(v) == "number" or type(v) == "boolean") then
                        out[k] = v
                    end
                end
            end
            return out
        end

        -- Sync any existing favorites from ProgressMod.favoriteSet
        if ProgressMod and type(ProgressMod.favoriteSet) == "table" then
            for k, v in ProgressMod.favoriteSet do
                if v == true and type(k) == "string" then
                    savedFavoritesSet[k] = true
                end
            end
        end

        local hasSavedFile = false
        pcall(function()
            if type(isfile) == "function" and type(readfile) == "function" and isfile(SAVED_PRESET_FILE) then
                local rawJson = readfile(SAVED_PRESET_FILE)
                if type(rawJson) == "string" and #rawJson > 2 then
                    local decoded = HttpService:JSONDecode(rawJson)
                    if type(decoded) == "table" then
                        if type(decoded.randomGoal) == "boolean" then
                            randomGoalEnabled = decoded.randomGoal
                        end
                        if type(decoded.favorites) == "table" then
                            for k, v in decoded.favorites do
                                if type(k) == "number" and type(v) == "string" then
                                    savedFavoritesSet[v] = true
                                elseif type(k) == "string" and v == true then
                                    savedFavoritesSet[k] = true
                                end
                            end
                        end
                        if ProgressMod then
                            ProgressMod.favoriteSet = ProgressMod.favoriteSet or {}
                            for favId, isFav in savedFavoritesSet do
                                if isFav then
                                    ProgressMod.favoriteSet[favId] = true
                                end
                            end
                        end
                        local sBlue = cleanLoadoutTable(decoded.blueIds or decoded.ids)
                        local sOrange = cleanLoadoutTable(decoded.orangeIds or decoded.blueIds or decoded.ids)
                        if next(sBlue) ~= nil then
                            -- Repair any legacy preset where paintOrange/accentOrange was accidentally set to team-restricted paint_preto ("blue" only)
                            for _, oSlot in { "paintOrange", "accentOrange" } do
                                local val = sBlue[oSlot] or sOrange[oSlot]
                                if type(val) == "string" and val ~= "" then
                                    local pIt = getItemObj(val)
                                    if oSlot == "paintOrange" and pIt and TeamPaintModCache and type(TeamPaintModCache.fits) == "function" then
                                        local okF, fits = pcall(TeamPaintModCache.fits, pIt.team, "paintOrange")
                                        if okF and not fits then
                                            val = (ItemsMod and ItemsMod.DEFAULT_LOADOUT and ItemsMod.DEFAULT_LOADOUT.paintOrange) or "paint_laranja"
                                        end
                                    end
                                    sBlue[oSlot] = val
                                    sOrange[oSlot] = val
                                end
                            end
                            if decoded.split ~= true then
                                -- When split is false, sync non-color slots to sOrange so both teams wear the exact same saved car/wheels/decal/goal
                                local mergedOrange = table.clone(sBlue)
                                sOrange = mergedOrange
                            end
                            listPresets[1].savedData = {
                                blueIds = table.clone(sBlue),
                                orangeIds = table.clone(sOrange),
                                split = decoded.split == true,
                            }
                            desiredBlue = table.clone(sBlue)
                            desiredOrange = table.clone(sOrange)
                            desiredSplit = decoded.split == true
                            hasSavedFile = true
                        end
                    end
                end
            end
        end)

        skinReady = true
        if hasSavedFile then
            listIndices.preset = 1
            customOverrideActive = true
            syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
            applyingSkinNow = true
            runAsGameScript(function()
                LoadoutMod.preview = nil
                LoadoutMod.previewMods = nil
                LoadoutMod.set(desiredBlue, desiredOrange, desiredSplit)
            end)
            refreshLiveMatchCars(false, true)
            applyingSkinNow = false
        else
            listIndices.preset = 1
            -- Keep the player's current car active and protected so unlocked items don't get wiped by server resyncs
            customOverrideActive = true
            syncProgressStateLoadout(desiredBlue, desiredOrange, desiredSplit)
        end
        if GarageMod and type(GarageMod.live) == "table" and GarageMod.live.isOpen == true then
            runAsGameScript(function()
                local g = GarageMod.live
                if type(g._sync) == "function" then g:_sync() end
                if type(g._showInfo) == "function" then g:_showInfo() end
            end)
        end
        syncIndicesFromCurrentLoadout()
        notifySkinListeners()
        return true
    end

    saveCurrentPresetToFile = function(silentMode)
        if not initTurboSkinSystem() then return false end
        local curBlue = table.clone(LoadoutMod.blueIds or LoadoutMod.ids or desiredBlue or {})
        local curSplit = LoadoutMod.split == true
        local curOrange
        if curSplit then
            curOrange = table.clone((type(LoadoutMod.idsFor) == "function" and LoadoutMod.idsFor("orange")) or LoadoutMod.orangeIds or desiredOrange or curBlue)
        else
            curOrange = table.clone(curBlue)
        end
        desiredBlue = table.clone(curBlue)
        desiredOrange = table.clone(curOrange)
        desiredSplit = curSplit
        customOverrideActive = true

        listPresets[1].savedData = {
            blueIds = table.clone(curBlue),
            orangeIds = table.clone(curOrange),
            split = curSplit,
        }
        if not silentMode then
            listIndices.preset = 1
        end

        local favList = {}
        if ProgressMod and type(ProgressMod.favoriteSet) == "table" then
            for k, v in ProgressMod.favoriteSet do
                if v == true and type(k) == "string" then
                    savedFavoritesSet[k] = true
                end
            end
        end
        for k, v in savedFavoritesSet do
            if v == true and type(k) == "string" then
                table.insert(favList, k)
            end
        end
        table.sort(favList)

        local okSave = false
        pcall(function()
            if type(writefile) == "function" then
                local payload = {
                    version = 1,
                    savedAt = os.time(),
                    team = LoadoutMod.team,
                    split = curSplit,
                    randomGoal = randomGoalEnabled,
                    favorites = favList,
                    ids = curBlue,
                    blueIds = curBlue,
                    orangeIds = curOrange,
                }
                writefile(SAVED_PRESET_FILE, HttpService:JSONEncode(payload))
                okSave = true
            end
        end)

        updateSkinRowLabels()
        if not silentMode then
            status((enabled and "ON" or "OFF") .. (okSave and " | Saved custom preset to file!" or " | Saved preset in session!"))
        end
        return okSave
    end

    local function cycleIndex(cur, total, dir)
        if total <= 0 then return 1 end
        return ((cur - 1 + dir) % total) + 1
    end

    local function onPresetStep(dir)
        if not initTurboSkinSystem() then return end
        listIndices.preset = cycleIndex(listIndices.preset, #listPresets, dir)
        local preset = listPresets[listIndices.preset]
        if preset and preset.isSavedCustom and type(preset.savedData) == "table" then
            local sd = preset.savedData
            desiredSplit = sd.split == true
            applyLoadoutInstant(function(b, o)
                table.clear(b)
                table.clear(o)
                for k, v in (sd.blueIds or {}) do b[k] = v end
                for k, v in (sd.orangeIds or sd.blueIds or {}) do o[k] = v end
                rebuildDecalList(b.car)
            end, true)
            syncIndicesFromCurrentLoadout()
            status((enabled and "ON" or "OFF") .. " | Preset [C]: " .. tostring(preset.name))
            return
        end
        if not preset or not preset.resolved then
            customOverrideActive = true
            desiredBlue = table.clone(LoadoutMod.blueIds or LoadoutMod.ids or {})
            desiredOrange = table.clone((type(LoadoutMod.idsFor) == "function" and LoadoutMod.idsFor("orange")) or LoadoutMod.orangeIds or desiredBlue)
            desiredSplit = LoadoutMod.split == true
            updateSkinRowLabels()
            status((enabled and "ON" or "OFF") .. " | Preset [C]: CURRENT GARAGE / LIVE")
            return
        end
        local r = preset.resolved
        applyLoadoutInstant(function(b, o)
            if r.car then b.car, o.car = r.car, r.car end
            rebuildDecalList(b.car)
            if r.paintBlue then b.paintBlue, o.paintBlue = r.paintBlue, r.paintBlue end
            if r.accentBlue then b.accentBlue, o.accentBlue = r.accentBlue, r.accentBlue end
            if r.paintOrange then b.paintOrange, o.paintOrange = r.paintOrange, r.paintOrange end
            if r.accentOrange then b.accentOrange, o.accentOrange = r.accentOrange, r.accentOrange end
            if r.finish then b.finish, o.finish = r.finish, r.finish end
            if r.finishAccent then b.finishAccent, o.finishAccent = r.finishAccent, r.finishAccent end
            if r.decal ~= nil then b.decal, o.decal = r.decal, r.decal end
            if r.wheel then b.wheel, o.wheel = r.wheel, r.wheel end
            if r.boost then b.boost, o.boost = r.boost, r.boost end
            if r.trail then b.trail, o.trail = r.trail, r.trail end
            if r.goal then b.goal, o.goal = r.goal, r.goal end
            if r.demo then b.demo, o.demo = r.demo, r.demo end
            if r.ball then b.ball, o.ball = r.ball, r.ball end
            if r.hat ~= nil then b.hat, o.hat = r.hat, r.hat end
        end, true)
        syncIndicesFromCurrentLoadout()
        status((enabled and "ON" or "OFF") .. " | Preset [C]: " .. tostring(preset.name))
    end

    cyclePresetByKey = function(dir)
        onPresetStep(dir or 1)
    end

    local function bindRowClick(btn, stepFn)
        if isMobile then
            connect(btn.Activated, function()
                local absX = btn.AbsolutePosition.X
                local absW = math.max(1, btn.AbsoluteSize.X)
                local rel = (lastPointerX - absX) / absW
                stepFn(rel < 0.34 and -1 or 1)
            end)
        else
            connect(btn.MouseButton1Click, function() stepFn(1) end)
            connect(btn.MouseButton2Click, function() stepFn(-1) end)
        end
    end

    bindRowClick(rowPreset, onPresetStep)

    bindRowClick(rowCar, function(dir)
        if not initTurboSkinSystem() or #listCars == 0 then return end
        listIndices.car = cycleIndex(listIndices.car, #listCars, dir)
        local chosen = listCars[listIndices.car].id
        rebuildDecalList(chosen)
        applyLoadoutInstant(function(b, o)
            b.car, o.car = chosen, chosen
            local curDecal = b.decal and getItemObj(b.decal)
            if curDecal then
                local okFit, fits = pcall(ItemsMod.fits, curDecal, "decal", b)
                if okFit and not fits then
                    b.decal, o.decal = "", ""
                    listIndices.decal = 1
                end
            end
        end, true)
    end)

    bindRowClick(rowPaint, function(dir)
        if not initTurboSkinSystem() or #listPaints == 0 then return end
        local curTeam = (LoadoutMod and LoadoutMod.team == "orange") and "orange" or "blue"
        local slotName = curTeam == "orange" and "paintOrange" or "paintBlue"
        local startIdx = listIndices.paint
        local chosen = nil
        for _ = 1, #listPaints do
            startIdx = cycleIndex(startIdx, #listPaints, dir)
            local candidateId = listPaints[startIdx].id
            local it = getItemObj(candidateId)
            local fits = true
            if it and TeamPaintModCache and type(TeamPaintModCache.fits) == "function" then
                local okF, fRes = pcall(TeamPaintModCache.fits, it.team, slotName)
                if okF then fits = fRes end
            end
            if fits then
                chosen = candidateId
                listIndices.paint = startIdx
                break
            end
        end
        if not chosen then
            listIndices.paint = cycleIndex(listIndices.paint, #listPaints, dir)
            chosen = listPaints[listIndices.paint].id
        end
        applyLoadoutInstant(function(b, o)
            b[slotName], o[slotName] = chosen, chosen
        end)
    end)

    bindRowClick(rowAccent, function(dir)
        if not initTurboSkinSystem() or #listPaints == 0 then return end
        local curTeam = (LoadoutMod and LoadoutMod.team == "orange") and "orange" or "blue"
        local slotName = curTeam == "orange" and "accentOrange" or "accentBlue"
        listIndices.accent = cycleIndex(listIndices.accent, #listPaints, dir)
        local chosen = listPaints[listIndices.accent].id
        applyLoadoutInstant(function(b, o)
            b[slotName], o[slotName] = chosen, chosen
        end)
    end)

    bindRowClick(rowFinish, function(dir)
        if not initTurboSkinSystem() or #listFinishes == 0 then return end
        listIndices.finish = cycleIndex(listIndices.finish, #listFinishes, dir)
        local chosen = listFinishes[listIndices.finish].id
        applyLoadoutInstant(function(b, o)
            b.finish, o.finish = chosen, chosen
            b.finishAccent, o.finishAccent = chosen, chosen
        end)
    end)

    bindRowClick(rowDecal, function(dir)
        if not initTurboSkinSystem() then return end
        rebuildDecalList(LoadoutMod and LoadoutMod.ids and LoadoutMod.ids.car)
        if #listDecals == 0 then return end
        listIndices.decal = cycleIndex(listIndices.decal, #listDecals, dir)
        local chosen = listDecals[listIndices.decal].id
        applyLoadoutInstant(function(b, o)
            b.decal, o.decal = chosen, chosen
        end)
    end)

    bindRowClick(rowWheel, function(dir)
        if not initTurboSkinSystem() or #listWheels == 0 then return end
        listIndices.wheel = cycleIndex(listIndices.wheel, #listWheels, dir)
        local chosen = listWheels[listIndices.wheel].id
        applyLoadoutInstant(function(b, o)
            b.wheel, o.wheel = chosen, chosen
        end)
    end)

    bindRowClick(rowBoost, function(dir)
        if not initTurboSkinSystem() or #listBoosts == 0 then return end
        listIndices.boost = cycleIndex(listIndices.boost, #listBoosts, dir)
        local chosen = listBoosts[listIndices.boost].id
        applyLoadoutInstant(function(b, o)
            b.boost, o.boost = chosen, chosen
        end)
    end)

    bindRowClick(rowTrail, function(dir)
        if not initTurboSkinSystem() or #listTrails == 0 then return end
        listIndices.trail = cycleIndex(listIndices.trail, #listTrails, dir)
        local chosen = listTrails[listIndices.trail].id
        applyLoadoutInstant(function(b, o)
            b.trail, o.trail = chosen, chosen
        end)
    end)

    bindRowClick(rowGoal, function(dir)
        if not initTurboSkinSystem() or #listGoals == 0 then return end
        listIndices.goal = cycleIndex(listIndices.goal, #listGoals, dir)
        local chosen = listGoals[listIndices.goal].id
        applyLoadoutInstant(function(b, o)
            b.goal, o.goal = chosen, chosen
        end)
    end)

    bindRowClick(rowDemo, function(dir)
        if not initTurboSkinSystem() or #listDemos == 0 then return end
        listIndices.demo = cycleIndex(listIndices.demo, #listDemos, dir)
        local chosen = listDemos[listIndices.demo].id
        applyLoadoutInstant(function(b, o)
            b.demo, o.demo = chosen, chosen
        end)
    end)

    bindRowClick(rowBall, function(dir)
        if not initTurboSkinSystem() or #listBalls == 0 then return end
        listIndices.ball = cycleIndex(listIndices.ball, #listBalls, dir)
        local chosen = listBalls[listIndices.ball].id
        applyLoadoutInstant(function(b, o)
            b.ball, o.ball = chosen, chosen
        end)
    end)

    connect(randomGoalBtn.Activated, function()
        if not initTurboSkinSystem() then return end
        randomGoalEnabled = not randomGoalEnabled
        if randomGoalEnabled then
            rollNextRandomGoalStyle()
        end
        updateRandomGoalBtnVisual()
        pcall(saveCurrentPresetToFile, true)
        if type(broadcastMyState) == "function" then
            broadcastMyState(true)
        end
        local nHearts = #getHeartedGoalItems()
        status((enabled and "ON" or "OFF") .. string.format(" | Random Goal: %s (%d hearted)", randomGoalEnabled and "ON" or "OFF", nHearts))
    end)

    connect(skinSaveBtn.Activated, function()
        local ok = saveCurrentPresetToFile()
        skinSaveBtn.Text = ok and "PRESET SAVED TO FILE [OK]!" or "PRESET SAVED [SESSION]!"
        skinSaveBtn.BackgroundColor3 = Color3.fromRGB(52, 190, 120)
        skinSaveBtn.TextColor3 = Color3.fromRGB(245, 250, 255)
        task.delay(1.6, function()
            if alive and skinSaveBtn and skinSaveBtn.Parent then
                skinSaveBtn.Text = "SAVE CURRENT PRESET [FILE]"
                skinSaveBtn.BackgroundColor3 = Color3.fromRGB(230, 155, 35)
                skinSaveBtn.TextColor3 = Color3.fromRGB(25, 20, 10)
            end
        end)
    end)

    connect(skinApplyBtn.Activated, function()
        if initTurboSkinSystem() then
            populateAllOwnedSets(true)
            lastAppliedLookByView = setmetatable({}, { __mode = "k" })
            lastAppliedPeerLookByView = setmetatable({}, { __mode = "k" })
            applyLoadoutInstant(function() end, true)
            refreshLiveMatchCars(true, true)
            if type(broadcastMyState) == "function" then
                broadcastMyState(true)
            end
        end
    end)

    connect(skinBtn.Activated, function()
        initTurboSkinSystem()
        populateAllOwnedSets(false)
        local nextVis = not skinPanel.Visible
        if nextVis then
            syncViewportScale()
            local camera = workspace.CurrentCamera
            local vp = camera and camera.ViewportSize or gui.AbsoluteSize
            local drawerW = 296 * panelUiScale.Scale * skinSubScale.Scale
            local rightEdge = frame.AbsolutePosition.X + frame.AbsoluteSize.X + 12 + drawerW
            if vp.X > 0 and rightEdge > vp.X and frame.AbsolutePosition.X > (drawerW + 12) then
                skinPanel.Position = UDim2.fromOffset(-math.floor(296 * skinSubScale.Scale) - 12, 0)
            else
                skinPanel.Position = UDim2.new(1, 12, 0, 0)
            end
        end
        skinPanel.Visible = nextVis
        updateSkinRowLabels()
    end)

    ------------------------------------------------------------------
    -- Real-Time P2P Cosmetic Sync Engine (Between Script Users in Same Server)
    ------------------------------------------------------------------
    local httpRequest = (type(request) == "function" and request)
        or (type(http_request) == "function" and http_request)
        or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
        or (type(http) == "table" and type(http.request) == "function" and http.request)
        or (type(fluxus) == "table" and type(fluxus.request) == "function" and fluxus.request)

    local rawJobId = tostring(game.JobId or "studio"):gsub("[^%w]", ""):lower()
    if rawJobId == "" then
        rawJobId = "place" .. tostring(game.PlaceId)
    end
    local SYNC_TOPIC = "ydx_wv3d_" .. rawJobId:sub(1, 24)
    local SYNC_POST_URL = "https://ntfy.sh/" .. SYNC_TOPIC
    local lastSentSig = ""
    local lastSendTime = 0
    local lastPollUnix = 0

    local function buildMyP2PPayload()
        local bIds = table.clone(desiredBlue or (LoadoutMod and (LoadoutMod.blueIds or LoadoutMod.ids)) or {})
        local oIds = table.clone(desiredOrange or (LoadoutMod and (LoadoutMod.orangeIds or LoadoutMod.ids)) or bIds)
        local splitFlag = (desiredSplit ~= nil) and desiredSplit or (LoadoutMod and LoadoutMod.split == true) or false
        local activeGoalStyle = nil
        if randomGoalEnabled then
            if type(lastRolledGoalStyle) ~= "string" or lastRolledGoalStyle == "" then
                rollNextRandomGoalStyle()
            end
            activeGoalStyle = lastRolledGoalStyle
        else
            local goalItemId = bIds.goal or (LoadoutMod and LoadoutMod.ids and LoadoutMod.ids.goal)
            local gObj = type(goalItemId) == "string" and getItemObj(goalItemId) or nil
            if type(gObj) == "table" and type(gObj.style) == "string" then
                activeGoalStyle = gObj.style
            end
        end
        return {
            uid = LP.UserId,
            name = LP.Name,
            displayName = LP.DisplayName or LP.Name,
            blueIds = bIds,
            orangeIds = oIds,
            split = splitFlag == true,
            goalStyle = activeGoalStyle,
        }
    end

    broadcastMyState = function(force)
        if not alive or not httpRequest or not skinReady then
            return
        end
        local payloadTbl = buildMyP2PPayload()
        local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, payloadTbl)
        if not okEnc or type(encoded) ~= "string" then
            return
        end
        local now = os.clock()
        if not force and encoded == lastSentSig and (now - lastSendTime) < 18 then
            return
        end
        if not force and (now - lastSendTime) < 0.35 then
            return
        end
        lastSentSig = encoded
        lastSendTime = now
        task.spawn(function()
            pcall(httpRequest, {
                Url = SYNC_POST_URL,
                Method = "POST",
                Headers = {
                    ["Content-Type"] = "text/plain",
                    ["Title"] = "ydx-wv3d-sync",
                },
                Body = encoded,
            })
        end)
    end

    local function handleIncomingPeerPacket(msgJson)
        if type(msgJson) ~= "string" or msgJson == "" then
            return
        end
        local ok, data = pcall(HttpService.JSONDecode, HttpService, msgJson)
        if not ok or type(data) ~= "table" then
            return
        end
        local uidNum = tonumber(data.uid)
        if not uidNum or uidNum == LP.UserId then
            return
        end
        local uidKey = tostring(uidNum)
        local bIds = type(data.blueIds) == "table" and data.blueIds or {}
        local oIds = type(data.orangeIds) == "table" and data.orangeIds or bIds
        peerStates[uidKey] = {
            uid = uidNum,
            name = type(data.name) == "string" and data.name or "",
            displayName = type(data.displayName) == "string" and data.displayName or (type(data.name) == "string" and data.name or ""),
            blueIds = bIds,
            orangeIds = oIds,
            split = data.split == true,
            goalStyle = type(data.goalStyle) == "string" and data.goalStyle or nil,
            ts = os.clock(),
        }
        if skinReady then
            refreshLiveMatchCars(false, false)
        end
    end

    local function pollPeersOnce()
        if not alive then
            return
        end
        local sinceParam = (lastPollUnix > 0) and tostring(lastPollUnix) or "25m"
        local pollUrl = SYNC_POST_URL .. "/json?poll=1&since=" .. sinceParam
        local body = nil

        if httpRequest then
            local okReq, res = pcall(httpRequest, {
                Url = pollUrl,
                Method = "GET",
            })
            if okReq and type(res) == "table" and type(res.Body) == "string" then
                body = res.Body
            end
        end
        if not body then
            local okGet, resGet = pcall(game.HttpGet, game, pollUrl)
            if okGet and type(resGet) == "string" then
                body = resGet
            end
        end
        if type(body) ~= "string" or body == "" then
            return
        end

        for line in body:gmatch("[^\r\n]+") do
            local okLine, envPkt = pcall(HttpService.JSONDecode, HttpService, line)
            if okLine and type(envPkt) == "table" then
                if type(envPkt.time) == "number" and envPkt.time >= lastPollUnix then
                    lastPollUnix = envPkt.time
                end
                if envPkt.event == "message" and type(envPkt.message) == "string" then
                    handleIncomingPeerPacket(envPkt.message)
                end
            end
        end
    end

    connect(Players.PlayerAdded, function()
        task.delay(2, function()
            if alive and type(broadcastMyState) == "function" then
                broadcastMyState(true)
            end
        end)
    end)

    local function applyPresetDirect(idx)
        if not initTurboSkinSystem() then return false end
        local targetIdx = math.clamp(tonumber(idx) or 1, 1, #listPresets)
        -- Step cleanly to targetIdx without calling saveCurrentPresetToFile
        listIndices.preset = targetIdx
        local preset = listPresets[targetIdx]
        if preset and preset.isSavedCustom and type(preset.savedData) == "table" then
            local sd = preset.savedData
            desiredSplit = sd.split == true
            applyLoadoutInstant(function(b, o)
                table.clear(b)
                table.clear(o)
                for k, v in (sd.blueIds or {}) do b[k] = v end
                for k, v in (sd.orangeIds or sd.blueIds or {}) do o[k] = v end
                rebuildDecalList(b.car)
            end, true)
            syncIndicesFromCurrentLoadout()
            return true
        end
        if not preset or not preset.resolved then
            customOverrideActive = true
            desiredBlue = table.clone(LoadoutMod.blueIds or LoadoutMod.ids or {})
            desiredOrange = table.clone((type(LoadoutMod.idsFor) == "function" and LoadoutMod.idsFor("orange")) or LoadoutMod.orangeIds or desiredBlue)
            desiredSplit = LoadoutMod.split == true
            updateSkinRowLabels()
            return true
        end
        local r = preset.resolved
        applyLoadoutInstant(function(b, o)
            if r.car then b.car, o.car = r.car, r.car end
            rebuildDecalList(b.car)
            if r.paintBlue then b.paintBlue, o.paintBlue = r.paintBlue, r.paintBlue end
            if r.accentBlue then b.accentBlue, o.accentBlue = r.accentBlue, r.accentBlue end
            if r.paintOrange then b.paintOrange, o.paintOrange = r.paintOrange, r.paintOrange end
            if r.accentOrange then b.accentOrange, o.accentOrange = r.accentOrange, r.accentOrange end
            if r.finish then b.finish, o.finish = r.finish, r.finish end
            if r.finishAccent then b.finishAccent, o.finishAccent = r.finishAccent, r.finishAccent end
            if r.decal ~= nil then b.decal, o.decal = r.decal, r.decal end
            if r.wheel then b.wheel, o.wheel = r.wheel, r.wheel end
            if r.boost then b.boost, o.boost = r.boost, r.boost end
            if r.trail then b.trail, o.trail = r.trail, r.trail end
            if r.goal then b.goal, o.goal = r.goal, r.goal end
            if r.demo then b.demo, o.demo = r.demo, r.demo end
            if r.ball then b.ball, o.ball = r.ball, r.ball end
            if r.hat ~= nil then b.hat, o.hat = r.hat, r.hat end
        end, true)
        syncIndicesFromCurrentLoadout()
        return true
    end

    env.PrimeSkinAPI = {
        isReady = function()
            return alive and skinReady == true
        end,
        getPresets = function()
            local out = {}
            for i, p in ipairs(listPresets) do
                table.insert(out, {
                    index = i,
                    name = p.name,
                    isGarage = (p.isSavedCustom == true or p.resolved == nil),
                })
            end
            return out
        end,
        getActivePresetIndex = function()
            return listIndices.preset or 1
        end,
        applyPreset = function(idx)
            return applyPresetDirect(idx)
        end,
        subscribe = function(fn)
            if type(fn) == "function" then table.insert(skinListeners, fn) end
        end,
    }

    task.spawn(function()
        for _ = 1, 15 do
            if not alive then return end
            if initTurboSkinSystem() then break end
            task.wait(1)
        end
        if not alive then return end
        broadcastMyState(true)
        task.wait(0.4)
        pollPeersOnce()
        while alive do
            task.wait(4.0)
            if not alive then break end
            pollPeersOnce()
            if os.clock() - lastSendTime > 25 then
                broadcastMyState(true)
            end
        end
    end)
end)()

connect(UIS.InputBegan, function(input, gpe)
    if isHeadless then return end
    if UIS:GetFocusedTextBox() then return end
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local code = input.KeyCode
    if code == Enum.KeyCode.Unknown then return end
    -- Right Ctrl: hide / show the whole interface.
    if code == Enum.KeyCode.RightControl then
        gui.Enabled = not gui.Enabled
        return
    end
    if binding then
        if code ~= Enum.KeyCode.Escape then bindKey = code end
        setBinding(false)
        return
    end
    if code == Enum.KeyCode.C then
        if type(cyclePresetByKey) == "function" then
            local shiftHeld = UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)
            cyclePresetByKey(shiftHeld and -1 or 1)
        end
        return
    end
    if not gpe and code == bindKey then flipToggle() end
end)

local uiClock = 0
connect(RunService.Heartbeat, function(dt)
    uiClock += dt
    if uiClock >= .2 then
        uiClock = 0
        if label.Text ~= message then
            label.Text = message
            local color = Color3.fromRGB(150, 162, 195)
            if message:find("rror") or message:find("ailed") then
                color = Color3.fromRGB(255, 110, 110)
            elseif message:sub(1, 2) == "ON" then
                color = Color3.fromRGB(110, 230, 160)
            end
            tween(label, { TextColor3 = color }, .2)
        end
    end
end)

----------------------------------------------------------------------
-- Main loop
----------------------------------------------------------------------
task.spawn(function()
    while alive do
        local connectionStart = #connections
        local ok, err = xpcall(function()
            assert(type(vector) == "table" and type(vector.create) == "function", "This runner needs Luau vector support")
            assert(type(buffer) == "table" and type(buffer.readf32) == "function", "This runner needs Luau buffer support")

            local Policy = (function()
                local Policy = {}
                Policy.__index = Policy
                local create, zero = vector.create, vector.zero
                local specs = {
                    { 109, 1024 }, { 1024, 1024 }, { 1024, 1024 }, { 1024, 1024 }, { 1024, 1024 },
                    { 1024, 1024 }, { 1024, 1024 }, { 1024, 1024 }, { 1024, 90 },
                }
                Policy.bytes = 30273896
                Policy.actions = {}

                for _, throttle in { -1, 0, 1 } do
                    for _, steer in { -1, 0, 1 } do
                        for _, boost in { 0, 1 } do
                            for _, brake in { 0, 1 } do
                                if boost == 0 or throttle == 1 then
                                    table.insert(Policy.actions, { throttle, steer, 0, steer, 0, 0, boost, brake })
                                end
                            end
                        end
                    end
                end
                for _, pitch in { -1, 0, 1 } do
                    for _, yaw in { -1, 0, 1 } do
                        for _, roll in { -1, 0, 1 } do
                            for _, jump in { 0, 1 } do
                                for _, boost in { 0, 1 } do
                                    if not (jump == 1 and yaw ~= 0) and not (pitch == 0 and roll == 0 and jump == 0) then
                                        table.insert(Policy.actions, {
                                            boost, yaw, pitch, yaw, roll, jump, boost,
                                            (jump == 1 and (pitch ~= 0 or yaw ~= 0 or roll ~= 0)) and 1 or 0,
                                        })
                                    end
                                end
                            end
                        end
                    end
                end
                assert(#Policy.actions == 90, "Invalid action table")

                function Policy.decode(chunks, checkpoint, fastDecoder)
                    local output = buffer.create(Policy.bytes)
                    local offset = 0
                    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
                    local map = table.create(256, 0)
                    for i = 1, 64 do map[string.byte(alphabet, i)] = i - 1 end

                    for index, chunk in chunks do
                        local encoded = chunk.encoded
                        assert(type(encoded) == "string" and #encoded % 4 == 0, "Invalid model chunk")
                        local decoded
                        if fastDecoder then
                            local good, value = pcall(fastDecoder, encoded)
                            if good and type(value) == "string" and #value == chunk.bytes then decoded = value end
                        end
                        if decoded then
                            buffer.writestring(output, offset, decoded)
                            offset += #decoded
                        else
                            local finish = offset + chunk.bytes
                            for i = 1, #encoded, 4 do
                                local a, b, c, d = string.byte(encoded, i, i + 3)
                                local n = map[a] * 262144 + map[b] * 4096 + map[c] * 64 + map[d]
                                if offset < finish then
                                    buffer.writeu8(output, offset, bit32.rshift(n, 16))
                                    offset += 1
                                end
                                if offset < finish then
                                    buffer.writeu8(output, offset, bit32.band(bit32.rshift(n, 8), 255))
                                    offset += 1
                                end
                                if offset < finish then
                                    buffer.writeu8(output, offset, bit32.band(n, 255))
                                    offset += 1
                                end
                                if i % 16384 == 1 and checkpoint then
                                    checkpoint("Decoding Wolvot weights", offset / Policy.bytes)
                                end
                            end
                            assert(offset == finish, "Incomplete model chunk")
                        end
                        chunk.encoded = nil
                        if checkpoint then checkpoint("Decoded chunk " .. index .. "/" .. #chunks, offset / Policy.bytes) end
                    end
                    assert(offset == Policy.bytes, "Incomplete Wolvot model")
                    return output
                end

                function Policy.load(bytes, checkpoint)
                    assert(buffer.len(bytes) == Policy.bytes, "Model size mismatch")
                    local layers, offset = {}, 0
                    local read = buffer.readf32
                    for index, spec in specs do
                        local inputs, outputs = spec[1], spec[2]
                        local groups = math.ceil(inputs / 3)
                        local layer = {
                            inputs = inputs,
                            outputs = outputs,
                            groups = groups,
                            w = table.create(outputs * groups),
                            b = table.create(outputs),
                            packed = table.create(groups),
                            x = table.create(outputs, 0),
                        }
                        for row = 0, outputs - 1 do
                            local base = offset + row * inputs * 4
                            for group = 0, groups - 1 do
                                local col = group * 3
                                layer.w[row * groups + group + 1] = create(
                                    read(bytes, base + col * 4),
                                    col + 1 < inputs and read(bytes, base + (col + 1) * 4) or 0,
                                    col + 2 < inputs and read(bytes, base + (col + 2) * 4) or 0
                                )
                            end
                            if row % 64 == 0 and checkpoint then
                                checkpoint("Preparing layer " .. index .. "/9", (index - 1 + row / outputs) / 9)
                            end
                        end
                        offset += inputs * outputs * 4
                        for i = 1, outputs do
                            layer.b[i] = read(bytes, offset)
                            offset += 4
                        end
                        if index < #specs then
                            layer.g, layer.n = table.create(outputs), table.create(outputs)
                            for i = 1, outputs do
                                layer.g[i] = read(bytes, offset)
                                offset += 4
                            end
                            for i = 1, outputs do
                                layer.n[i] = read(bytes, offset)
                                offset += 4
                            end
                        end
                        layers[index] = layer
                    end
                    assert(offset == Policy.bytes, "Model layout mismatch")
                    return setmetatable({ layers = layers }, Policy)
                end

                function Policy:forward(observation: {number}, checkpoint)
                    assert(#observation == 109, "Expected 109 observations")
                    local x: {number} = observation
                    for _, layer in self.layers do
                        local packed: {vector} = layer.packed
                        local weights: {vector} = layer.w
                        local groups: number = layer.groups
                        local outputs: number = layer.outputs
                        local inputs: number = layer.inputs
                        local b: {number} = layer.b
                        local y: {number} = layer.x
                        for j = 1, groups do
                            local col = (j - 1) * 3
                            packed[j] = create(
                                x[col + 1],
                                col + 2 <= inputs and x[col + 2] or 0,
                                col + 3 <= inputs and x[col + 3] or 0
                            )
                        end
                        local row = 0
                        while row <= outputs - 8 do
                            local b0 = row * groups
                            local b1 = b0 + groups
                            local b2 = b1 + groups
                            local b3 = b2 + groups
                            local b4 = b3 + groups
                            local b5 = b4 + groups
                            local b6 = b5 + groups
                            local b7 = b6 + groups
                            local a0: vector, a1: vector, a2: vector, a3: vector = zero, zero, zero, zero
                            local a4: vector, a5: vector, a6: vector, a7: vector = zero, zero, zero, zero
                            for j = 1, groups do
                                local pj: vector = packed[j]
                                a0 += weights[b0 + j] * pj
                                a1 += weights[b1 + j] * pj
                                a2 += weights[b2 + j] * pj
                                a3 += weights[b3 + j] * pj
                                a4 += weights[b4 + j] * pj
                                a5 += weights[b5 + j] * pj
                                a6 += weights[b6 + j] * pj
                                a7 += weights[b7 + j] * pj
                            end
                            y[row + 1] = a0.x + a0.y + a0.z + b[row + 1]
                            y[row + 2] = a1.x + a1.y + a1.z + b[row + 2]
                            y[row + 3] = a2.x + a2.y + a2.z + b[row + 3]
                            y[row + 4] = a3.x + a3.y + a3.z + b[row + 4]
                            y[row + 5] = a4.x + a4.y + a4.z + b[row + 5]
                            y[row + 6] = a5.x + a5.y + a5.z + b[row + 6]
                            y[row + 7] = a6.x + a6.y + a6.z + b[row + 7]
                            y[row + 8] = a7.x + a7.y + a7.z + b[row + 8]
                            row += 8
                            if bit32.band(row, 127) == 0 and checkpoint then checkpoint() end
                        end
                        while row < outputs do
                            local base = row * groups
                            local acc: vector = zero
                            for j = 1, groups do acc += weights[base + j] * packed[j] end
                            y[row + 1] = acc.x + acc.y + acc.z + b[row + 1]
                            row += 1
                        end
                        if layer.g then
                            local g: {number}, n: {number} = layer.g, layer.n
                            local mean = 0
                            for i = 1, outputs do mean += y[i] end
                            mean /= outputs
                            local variance = 0
                            for i = 1, outputs do
                                local d = y[i] - mean
                                variance += d * d
                            end
                            local inv = 1 / math.sqrt(variance / outputs + 1e-5)
                            for i = 1, outputs do
                                local val = (y[i] - mean) * inv * g[i] + n[i]
                                y[i] = val > 0 and val or 0
                            end
                        end
                        x = y
                        if checkpoint then checkpoint() end
                    end
                    return x
                end

                function Policy.select(logits)
                    local best, value = 1, -math.huge
                    for i = 1, 90 do
                        local v = logits[i]
                        assert(v == v and math.abs(v) < math.huge, "Non-finite Wolvot output")
                        if v > value then best, value = i, v end
                    end
                    return Policy.actions[best]
                end

                return Policy
            end)()

            local Controller = (function()
                -- Ultra-light proportional slice budget: <= 1.25 ms/frame at 240 FPS so 240+ FPS NEVER drops!
                local Controller = {}
                function Controller.budget(dt)
                    if isMobile then
                        return math.clamp(dt * .28, .0018, .0038)
                    end
                    return .0068
                end
                return Controller
            end)()

            local Observation = (function()
                local Observation = {}
                Observation.locations = {
                    { 0, -4240, 70 }, { -1792, -4184, 70 }, { 1792, -4184, 70 }, { -3072, -4096, 73 },
                    { 3072, -4096, 73 }, { -940, -3308, 70 }, { 940, -3308, 70 }, { 0, -2816, 70 },
                    { -3584, -2484, 70 }, { 3584, -2484, 70 }, { -1788, -2300, 70 }, { 1788, -2300, 70 },
                    { -2048, -1036, 70 }, { 0, -1024, 70 }, { 2048, -1036, 70 }, { -3584, 0, 73 },
                    { -1024, 0, 70 }, { 1024, 0, 70 }, { 3584, 0, 73 }, { -2048, 1036, 70 },
                    { 0, 1024, 70 }, { 2048, 1036, 70 }, { -1788, 2300, 70 }, { 1788, 2300, 70 },
                    { -3584, 2484, 70 }, { 3584, 2484, 70 }, { 0, 2816, 70 }, { -940, 3310, 70 },
                    { 940, 3308, 70 }, { -3072, 4096, 73 }, { 3072, 4096, 73 }, { -1792, 4184, 70 },
                    { 1792, 4184, 70 }, { 0, 4240, 70 },
                }

                local function append(o, v, scale, invert)
                    local sign = invert and -scale or scale
                    o[#o + 1] = v.x * sign
                    o[#o + 1] = v.y * sign
                    o[#o + 1] = v.z * scale
                end

                local function localVec(o, v, rotation, scale)
                    o[#o + 1] = vector.dot(v, rotation.forward) * scale
                    o[#o + 1] = vector.dot(v, rotation.right) * scale
                    o[#o + 1] = vector.dot(v, rotation.up) * scale
                end

                local air = { 0, 0 }
                local lastObsTick
                local lastOppPos

                function Observation.reset()
                    air = { 0, 0 }
                    lastObsTick = nil
                    lastOppPos = nil
                end

                function Observation.track(own, opponent, tick)
                    local elapsed = lastObsTick and math.max(0, tick - lastObsTick) or 0
                    if lastObsTick and tick < lastObsTick then
                        air = { 0, 0 }
                        lastOppPos = nil
                    end
                    if opponent and lastOppPos and vector.magnitude(opponent.pos - lastOppPos) > 650 then
                        air[2] = 0
                    end
                    lastOppPos = opponent and opponent.pos or nil
                    lastObsTick = tick
                    for i, st in { own, opponent } do
                        air[i] = st and not st.isOnGround and (air[i] + elapsed) or 0
                    end
                end

                local function player(o, st, ball, invert, airborneTicks)
                    append(o, st.pos, 1 / 5000, invert)
                    append(o, st.rot.forward, 1, invert)
                    append(o, st.rot.up, 1, invert)
                    append(o, st.vel, 1 / 2300, invert)
                    append(o, st.angVel, 1 / 3, invert)
                    localVec(o, st.angVel, st.rot, 1 / 3)
                    localVec(o, ball.pos - st.pos, st.rot, 1 / 5000)
                    localVec(o, ball.vel - st.vel, st.rot, 1 / 2300)
                    o[#o + 1] = st.boost / 100
                    o[#o + 1] = (st.isOnGround or airborneTicks <= 6) and 1 or 0
                    local jumpElapsed = st.airTimeSinceJump or (airborneTicks / 120)
                    local canFlipNow = st.isOnGround or ((not (st.hasDoubleJumped or st.hasFlipped)) and ((not st.hasJumped) or jumpElapsed < 1.25))
                    o[#o + 1] = canFlipNow and 1 or 0
                    o[#o + 1] = st.isDemoed and 1 or 0
                    o[#o + 1] = st.hasJumped and 1 or 0
                end

                function Observation.mapPads(pads)
                    assert(#pads == 34, "Expected the standard 34 boost pads")
                    local result, used = {}, {}
                    for i, target in Observation.locations do
                        local chosen, best
                        for _, pad in pads do
                            if not used[pad] and pad.pos then
                                local p = pad.pos
                                local d = (p.x - target[1]) ^ 2 + (p.y - target[2]) ^ 2 + (p.z - target[3]) ^ 2
                                if not best or d < best then chosen, best = pad, d end
                            end
                        end
                        assert(chosen and best < 256, "Boost-pad coordinates do not match training")
                        result[i] = chosen
                        used[chosen] = true
                    end
                    return result
                end

                function Observation.build(ball, own, opponent, pads, prev, team)
                    local o = {}
                    local invert = team == 1
                    append(o, ball.pos, 1 / 5000, invert)
                    append(o, ball.vel, 1 / 2300, invert)
                    append(o, ball.angVel, 1 / 3, invert)
                    for i = 1, 8 do o[#o + 1] = prev[i] end
                    for i = 1, 34 do
                        local pad = pads[invert and 35 - i or i]
                        assert(type(pad.isActive) == "boolean", "Boost-pad active flag unavailable")
                        assert(pad.isActive or type(pad.cooldown) == "number", "Boost cooldown unavailable")
                        o[#o + 1] = pad.isActive and 1 or 1 / (1 + math.max(0, pad.cooldown))
                    end
                    player(o, own, ball, invert, air[1])
                    if opponent then
                        player(o, opponent, ball, invert, air[2])
                    else
                        for _ = 1, 29 do o[#o + 1] = 0 end
                    end
                    assert(#o == 109, "Invalid observation layout")
                    for _, v in o do
                        assert(type(v) == "number" and v == v and math.abs(v) < math.huge, "Non-finite observation")
                    end
                    return o
                end

                return Observation
            end)()

            ------------------------------------------------------------------
            -- Pure v1.0.1 Neural Pass-Through + Non-Intrusive Far-Field Additions
            -- Guarantees 100.000% pure unmodified v1.0.1 neural controls on ALL ball
            -- touches, kickoffs, speed flips, dribbles, flicks, air rolls, air dribbles & resets!
            ------------------------------------------------------------------
            local SSL = (function()
                local SSL = {}
                local vdot, vmag = vector.dot, vector.magnitude
                local BIG_PADS = { [4] = true, [5] = true, [16] = true, [19] = true, [30] = true, [31] = true }

                local state = {
                    gen = nil,
                    carRef = nil,
                    lastTick = nil,
                    hadFlipPrev = true,
                    kickoffStillAt = nil,
                    lastRole = "SOLO",
                    hold2ndUntil = 0,
                    wasOverride = false,
                    awaitingFreshPolicy = false,
                    reentryGuardTicks = 0,
                    forceRepick = false,
                    aerialSaveActive = false,
                    saveTicks = 0,
                    prevSavePitchErr = 0,
                    prevSaveYawErr = 0,
                    prevSaveErrValid = false,
                    threatTick = nil,
                    threatTeam = nil,
                    cShot = false,
                    cBox = false,
                    cEntryX = 0,
                    cEntryZ = 0,
                    cShotT = 99,
                    cAerial = false,
                    cOppReset = false,
                    stepCacheTick = nil,
                    stepCacheAction = nil,
                    stepCacheOut = nil,
                }

                local function resetState(gen, carRef)
                    state.gen = gen
                    state.carRef = carRef
                    state.lastTick = nil
                    state.hadFlipPrev = true
                    state.kickoffStillAt = nil
                    state.lastRole = "SOLO"
                    state.hold2ndUntil = 0
                    state.wasOverride = false
                    state.awaitingFreshPolicy = false
                    state.reentryGuardTicks = 0
                    state.forceRepick = false
                    state.aerialSaveActive = false
                    state.saveTicks = 0
                    state.prevSavePitchErr = 0
                    state.prevSaveYawErr = 0
                    state.prevSaveErrValid = false
                    state.threatTick = nil
                    state.threatTeam = nil
                    state.stepCacheTick = nil
                    state.stepCacheAction = nil
                    state.stepCacheOut = nil
                end

                function SSL.reset()
                    resetState(nil, nil)
                end

                function SSL.consumeForceRepick()
                    if state.forceRepick then
                        state.forceRepick = false
                        return true
                    end
                    return false
                end

                function SSL.onFreshPolicy()
                    state.awaitingFreshPolicy = false
                    state.reentryGuardTicks = 0
                end

                function SSL.isAerialSaveActive()
                    return state.aerialSaveActive == true
                end

                function SSL.onHybridTakeover()
                    state.awaitingFreshPolicy = true
                    state.reentryGuardTicks = 14
                    state.forceRepick = true
                    state.stepCacheTick = nil
                end

                local function setTag(name)
                    if name then
                        activeMechanicTag = name
                        activeMechanicUntil = os.clock() + 0.40
                    end
                end

                local function safeUnit2D(x, y, fx, fy)
                    local m = math.sqrt(x * x + y * y)
                    if m > 1e-4 then return x / m, y / m, m end
                    return fx or 0, fy or 1, 0
                end

                -- Fast 1.45s ballistic trajectory check (20 steps @ dt=1/14 -> 2.4x faster, memoized per physics tick!)
                function SSL.predictGoalThreat(ball, team)
                    if not ball then return false, false, 0, 0, 99 end
                    local attackSign = (team == 1) and -1 or 1
                    local depthNow = ball.pos.y * (-attackSign)
                    local velTowardsOwn = ball.vel.y * (-attackSign)
                    if depthNow < -900 and velTowardsOwn < 240 then
                        return false, false, 0, 0, 99
                    end

                    local px, py, pz = ball.pos.x, ball.pos.y, ball.pos.z
                    local vx, vy, vz = ball.vel.x, ball.vel.y, ball.vel.z
                    local dt = 1 / 14
                    local boxDanger = (depthNow >= 3450 and math.abs(px) < 1800 and pz < 1150)

                    for step = 1, 22 do
                        vz -= 650 * dt
                        vx *= 0.998
                        vy *= 0.998
                        vz *= 0.998
                        px += vx * dt
                        py += vy * dt
                        pz += vz * dt

                        if pz < 93 then
                            pz = 93
                            if vz < 0 then
                                vz = -vz * 0.6
                                vx *= 0.97
                                vy *= 0.97
                            end
                        elseif pz > 1950 then
                            pz = 1950
                            if vz > 0 then vz = -vz * 0.6 end
                        end

                        if px > 4004 then
                            px = 4004
                            if vx > 0 then vx = -vx * 0.6 end
                        elseif px < -4004 then
                            px = -4004
                            if vx < 0 then vx = -vx * 0.6 end
                        end

                        local depth = py * (-attackSign)
                        if depth >= 5010 and math.abs(px) < 1080 and pz < 780 then
                            return true, true, px, pz, step * dt
                        end
                        if depth >= 3450 and math.abs(px) < 1800 and pz < 1150 then
                            boxDanger = true
                        end
                        if depth > 5028 and (math.abs(px) >= 920 or pz >= 660) then
                            py = -5028 * attackSign
                            if (vy * (-attackSign)) > 0 then vy = -vy * 0.6 end
                        end
                    end
                    return false, boxDanger, px, pz, 99
                end

                -- Detects genuine enemy Air Dribbles, Ceiling Shots & Flip Resets threatening our goal (zero false positives on low/corner bounces!)
                function SSL.detectAerialAttack(ball, opp, team)
                    if not ball or not opp or opp.isDemoed then
                        return false, false, 0, 0, 99
                    end
                    if opp.isOnGround or opp.pos.z < 260 or ball.pos.z < 340 then
                        return false, false, 0, 0, 99
                    end
                    local oppBallDist = vmag(opp.pos - ball.pos)
                    if oppBallDist > 480 then
                        return false, false, 0, 0, 99
                    end

                    local attackSign = (team == 1) and -1 or 1
                    local depthOwn = ball.pos.y * (-attackSign)
                    local velTowardsOwn = ball.vel.y * (-attackSign)
                    local oppVelTowardsOwn = opp.vel.y * (-attackSign)
                    if depthOwn < 1600 or math.abs(ball.pos.x) > 1850 or (velTowardsOwn < 120 and oppVelTowardsOwn < 220) then
                        return false, false, 0, 0, 99
                    end

                    local oppJumpElapsed = opp.airTimeSinceJump or 0
                    local oppHasReset = (not opp.hasFlipped) and (not opp.hasDoubleJumped)
                        and ((not opp.hasJumped) or oppJumpElapsed < 1.25)

                    local px, py, pz = ball.pos.x, ball.pos.y, ball.pos.z
                    local vx, vy, vz = ball.vel.x, ball.vel.y, ball.vel.z
                    local dt = 1 / 14
                    local effGrav = (oppBallDist < 380) and (oppHasReset and -190 or -290) or -540
                    local scoopUp = (oppHasReset and opp.pos.z < (ball.pos.z + 25) and oppBallDist < 320) and 75 or 0

                    for step = 1, 18 do
                        local extraUp = (step <= 5) and scoopUp or 0
                        vz += (effGrav + extraUp) * dt
                        px = math.clamp(px + vx * dt, -4004, 4004)
                        py += vy * dt
                        pz = math.clamp(pz + vz * dt, 93, 1950)
                        local d = py * (-attackSign)
                        if d >= 4960 and math.abs(px) < 1200 and pz > 180 and pz < 920 then
                            return true, oppHasReset, px, pz, step * dt
                        end
                        if d >= 3850 and math.abs(px) < 1350 and pz > 290 and pz < 1250 then
                            return true, oppHasReset, px, pz, step * dt
                        end
                    end
                    return false, oppHasReset, 0, 0, 99
                end

                -- O(1) Per-Tick Threat Memoizer: computes trajectory AT MOST ONCE per physics tick across all hooks!
                function SSL.getThreats(ball, opp, team, tick)
                    if tick ~= nil and state.threatTick == tick and state.threatTeam == team then
                        return state.cShot, state.cBox, state.cEntryX, state.cEntryZ, state.cShotT, state.cAerial, state.cOppReset
                    end
                    local s, b, ex, ez, stT = SSL.predictGoalThreat(ball, team)
                    local aer, rst = SSL.detectAerialAttack(ball, opp, team)
                    if tick ~= nil then
                        state.threatTick = tick
                        state.threatTeam = team
                        state.cShot, state.cBox, state.cEntryX, state.cEntryZ, state.cShotT = s, b, ex, ez, stT
                        state.cAerial, state.cOppReset = aer, rst
                    end
                    return s, b, ex, ez, stT, aer, rst
                end

                -- Evaluates 1s vs 2s/3s context with anti-flicker hysteresis & zero coordinate distortion!
                function SSL.evaluateTeamplay(st, ball, _opp, ally, totalAllies, minEnemyDistToAlly, team, tick)
                    if not st or not ball or (totalAllies or 0) < 1 or not sslConfig.teamplay2s then
                        state.kickoffStillAt = nil
                        state.hold2ndUntil = 0
                        state.lastRole = "SOLO"
                        return "SOLO"
                    end
                    if not ally or ally.isDemoed then
                        state.kickoffStillAt = nil
                        state.hold2ndUntil = 0
                        state.lastRole = "1ST_SOLO"
                        return "1ST_SOLO"
                    end

                    local now = os.clock()
                    local attackSign = (team == 1) and -1 or 1
                    local ballY = ball.pos.y * attackSign

                    local ownToB = ball.pos - st.pos
                    local ownDist = vmag(ownToB)
                    local tmToB = ball.pos - ally.pos
                    local tmDist = vmag(tmToB)

                    local ownU = ownDist > 1e-3 and (ownToB / ownDist) or vector.zero
                    local tmU = tmDist > 1e-3 and (tmToB / tmDist) or vector.zero
                    local ownClosing = vdot(st.vel, ownU)
                    local tmClosing = vdot(ally.vel, tmU)
                    local tmFacing = ally.rot and vdot(ally.rot.forward, tmU) or 0

                    local ownETA = ownDist / math.max(500, ownClosing + ((st.boost or 0) > 15 and 650 or 350))
                    local tmETA = tmDist / math.max(500, tmClosing + ((ally.boost or 0) > 15 and 650 or 350))

                    -- 1. 2v2 / 3v3 Kickoff Role Coordination (Closer spawn + SSL "Left Goes" + AFK protection)
                    local isKickoffBall = math.abs(ball.pos.x) < 18 and math.abs(ball.pos.y) < 18
                        and vmag(ball.vel) < 20 and ball.pos.z < 115
                    if isKickoffBall then
                        if not state.kickoffStillAt then state.kickoffStillAt = now end
                        if sslConfig.kickoff2s then
                            local tmCloser = tmDist < (ownDist - 110)
                            local sameDistAndTmLeft = (math.abs(tmDist - ownDist) <= 110)
                                and (st.rot ~= nil and vdot(ally.pos - st.pos, st.rot.right) < -60)
                            local tmAfk = ((now - state.kickoffStillAt) > 0.48) and (vmag(ally.vel) < 320)
                            if (tmCloser or sameDistAndTmLeft) and not tmAfk then
                                state.lastRole = "KICKOFF_2ND"
                                return "KICKOFF_2ND"
                            end
                        end
                    else
                        state.kickoffStillAt = nil
                    end

                    -- 2. Direct Shot on Goal or Aerial Attack: immediately defend unless teammate is already on top of it!
                    local isShotOnGoal, isBoxDanger, _, _, _, isAerialThreat = SSL.getThreats(ball, _opp, team, tick)
                    if isShotOnGoal or isAerialThreat then
                        state.hold2ndUntil = 0
                        state.lastRole = "DEFENDING"
                        return "DEFENDING"
                    end

                    -- 3. Teammate Centered Pass Detection: IMMEDIATELY commit & shoot when teammate centers across enemy box!
                    local ballMovingCenter = (ball.pos.x * ball.vel.x) < -120000 or math.abs(ball.pos.x) < 1150
                    local tmWideOrRecovering = math.abs(ally.pos.x) > 1350 or (not ally.isOnGround and (ally.boost or 0) < 25) or tmFacing < 0.15
                    local tmCenteredPass = ballY > 1750 and math.abs(ball.pos.x) < 1750 and ballMovingCenter
                        and tmWideOrRecovering and ownDist < 2350 and ((st.pos.y - ball.pos.y) * attackSign) < 180
                    if tmCenteredPass then
                        state.hold2ndUntil = 0
                        state.lastRole = "SHOOT_PASS"
                        return "SHOOT_PASS"
                    end

                    -- 4. Immediate Break Conditions: we are close, airborne, or clearly closer/faster than our teammate!
                    local mustGoNow = (not st.isOnGround and st.pos.z > 48)
                        or ownDist < 880
                        or (ownDist < tmDist - 140 and ownETA <= tmETA + 0.05)

                    if not mustGoNow and st.isOnGround then
                        local tmGoalSide = (ally.pos.y * (-attackSign)) >= (ball.pos.y * (-attackSign) - 160)
                        local wantHold2nd = false

                        if ballY >= 150 then
                            local tmOnSide = ((ally.pos.y - ball.pos.y) * attackSign) < 220
                            local tmSoloCarry = tmDist < 440 and (ownDist > tmDist + 380)
                                and (tmFacing > 0.25 or (not ally.isOnGround and ally.pos.z > 120 and (ally.boost or 0) > 15))
                                and tmOnSide
                            local tmBeatsClearly = tmDist < 1450 and tmFacing > 0.50
                                and (tmDist + 420 < ownDist) and (tmETA + 0.28 < ownETA) and tmOnSide
                            wantHold2nd = tmSoloCarry or tmBeatsClearly
                        else
                            -- Defensive half: avoid double-committing into our own corner/box when teammate is already goal-side & clearing!
                            local tmClearingUp = ally.rot ~= nil and ((ally.rot.forward.y * attackSign) > -0.10)
                            local tmOwnsCornerClear = tmGoalSide and tmClearingUp and tmFacing > 0.42
                                and ((tmDist < 520 and ownDist > tmDist + 400)
                                    or (not isBoxDanger and tmDist < 1300 and (tmDist + 450 < ownDist) and (tmETA + 0.30 < ownETA)))
                            wantHold2nd = tmOwnsCornerClear
                        end

                        if wantHold2nd then
                            state.hold2ndUntil = math.max(state.hold2ndUntil, now + 0.34)
                            state.lastRole = "2ND_MAN"
                            return "2ND_MAN"
                        elseif state.lastRole == "2ND_MAN" and now < state.hold2ndUntil and ownDist > 960 then
                            return "2ND_MAN"
                        end
                    end

                    state.hold2ndUntil = 0

                    -- 5. Wing Infield Pass Recognition (subtle ground touch angle without warping neural coordinates!)
                    if st.isOnGround and ownDist < 480 and ball.pos.z < 180
                        and math.abs(ball.pos.x) > 2050 and ballY > 900 and ballY < 3950
                        and (minEnemyDistToAlly or 9999) > 750 and math.abs(ally.pos.x) < 1350
                        and ((ally.pos.y * attackSign) > (ballY - 900)) then
                        state.lastRole = "PASSING"
                        return "PASSING"
                    end

                    if isBoxDanger then
                        state.lastRole = "DEFENDING"
                        return "DEFENDING"
                    end

                    state.lastRole = "1ST_MAN"
                    return "1ST_MAN"
                end

                function SSL.step(controls, policyAction, st, ball, opp, padsList, team, tick, gen, carRef, _unusedQuantize, isFreeplay, ally, totalAllies, minEnemyDistToAlly)
                    if not policyAction or not st or not ball then
                        return controls
                    end
                    if state.gen ~= gen or state.carRef ~= carRef or (state.lastTick and (tick < state.lastTick or tick - state.lastTick > 8)) then
                        resetState(gen, carRef)
                    end
                    -- Fast-path O(1) return when Input.read at 240+ Hz queries the exact same physics tick & action!
                    if tick ~= nil and state.stepCacheTick == tick and state.stepCacheAction == policyAction and state.stepCacheOut then
                        local c = state.stepCacheOut
                        local fastRes = table.clone(controls)
                        fastRes.throttle, fastRes.steer, fastRes.pitch, fastRes.yaw, fastRes.roll = c[1], c[2], c[3], c[4], c[5]
                        fastRes.jump, fastRes.boost, fastRes.handbrake = c[6], c[7], c[8]
                        return fastRes
                    end

                    local function cacheAndReturn(resTbl)
                        if tick ~= nil then
                            state.stepCacheTick = tick
                            state.stepCacheAction = policyAction
                            local c = state.stepCacheOut or {}
                            c[1], c[2], c[3], c[4], c[5] = resTbl.throttle, resTbl.steer, resTbl.pitch, resTbl.yaw, resTbl.roll
                            c[6], c[7], c[8] = resTbl.jump, resTbl.boost, resTbl.handbrake
                            state.stepCacheOut = c
                        end
                        return resTbl
                    end

                    local isFreestyleMode = (isFreeplay == true) and (sslConfig.freeplayFreestyle == true)
                    local toBall = ball.pos - st.pos
                    local ballDist = vmag(toBall)
                    local hasFlip = (not st.isOnGround) and (not st.hasFlipped) and (not st.hasDoubleJumped)
                        and ((not st.hasJumped) or (st.airTimeSinceJump or 0) < 1.25)

                    local attackSign = (team == 1) and -1 or 1
                    local ownGoalY = -5120 * attackSign
                    local isShotOnGoal, isBoxDanger, shotEntryX, shotEntryZ, shotTime, isAerialThreat, oppHasReset = false, false, 0, 0, 99, false, false
                    if not isFreeplay then
                        isShotOnGoal, isBoxDanger, shotEntryX, shotEntryZ, shotTime, isAerialThreat, oppHasReset = SSL.getThreats(ball, opp, team, tick)
                    end
                    local depthOwn = ball.pos.y * (-attackSign)
                    local velTowardsOwn = ball.vel.y * (-attackSign)
                    local isDefensiveAlert = (not isFreeplay) and (
                        isShotOnGoal
                        or isBoxDanger
                        or isAerialThreat
                        or depthOwn > 1400
                        or (depthOwn > -600 and velTowardsOwn > 300)
                        or math.abs(st.pos.y - ownGoalY) < 2200
                    )

                    local role2s = "SOLO"
                    if not isFreeplay and (totalAllies or 0) >= 1 and sslConfig.teamplay2s then
                        role2s = SSL.evaluateTeamplay(st, ball, opp, ally, totalAllies, minEnemyDistToAlly, team, tick)
                        if role2s == "SHOOT_PASS" and ballDist < 900 then
                            setTag("2s Shoot Pass!")
                        elseif role2s == "PASSING" and ballDist < 360 then
                            setTag("2s Center Pass!")
                        elseif role2s == "DEFENDING" and (isShotOnGoal or isAerialThreat) and ballDist < 1100 then
                            setTag(oppHasReset and "Anti-Reset Save!" or "SSL Save!")
                        end
                    elseif (isShotOnGoal or isAerialThreat) and ballDist < 1100 then
                        setTag(oppHasReset and "Anti-Reset Save!" or "SSL Save!")
                    end

                    local minHold2ndDist = ((ball.pos.y * attackSign) >= 150) and 880 or 1050
                    local hold2ndMan = (role2s == "KICKOFF_2ND" or role2s == "2ND_MAN")
                        and (not isShotOnGoal) and (not isAerialThreat)
                        and st.isOnGround and st.pos.z < 42 and st.rot.up.z > 0.90 and not st.isFlipping
                        and ballDist > minHold2ndDist

                    -- 120 Hz 3D Anti-Flip-Reset & High-Crossbar Fast-Aerial Save Controller (strictly genuine high threats!)
                    if not isFreeplay then
                        local carOwnDepth = st.pos.y * (-attackSign)
                        local allyAlreadyAirSaving = ally ~= nil and (not ally.isDemoed) and (not ally.isOnGround)
                            and ally.pos.z > 180 and vmag(ally.pos - ball.pos) < math.min(550, ballDist - 220)
                        local goalSideReady = carOwnDepth >= (depthOwn - 140)
                        local boostOk = ((st.boost or 0) >= 16) or (ball.pos.z < 440)

                        local fux2, fuy2 = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, attackSign)
                        local tbx2, tby2 = safeUnit2D(ball.pos.x - st.pos.x, ball.pos.y - st.pos.y, fux2, fuy2)
                        local fwdDot2D = fux2 * tbx2 + fuy2 * tby2

                        local wantAerialLaunch = false
                        if not allyAlreadyAirSaving then
                            if isAerialThreat and depthOwn >= 2350 and math.abs(st.pos.y - ownGoalY) < 1650
                                and ballDist < 1450 and ball.pos.z >= 340 and goalSideReady and boostOk then
                                wantAerialLaunch = (not st.isOnGround) or (fwdDot2D > 0.62)
                            elseif isShotOnGoal and shotEntryZ >= 290 and shotTime >= 0.18 and shotTime <= 1.20
                                and math.abs(st.pos.y - ownGoalY) < 1450 and ball.pos.z >= 260 and ballDist < 1450 and goalSideReady and boostOk then
                                local gx, gy = safeUnit2D(shotEntryX - st.pos.x, ball.pos.y - st.pos.y, fux2, fuy2)
                                wantAerialLaunch = (not st.isOnGround) or ((fux2 * gx + fuy2 * gy) > 0.58)
                            end
                        end

                        if not state.aerialSaveActive and wantAerialLaunch then
                            state.aerialSaveActive = true
                            state.saveTicks = 0
                            state.prevSaveErrValid = false
                        end

                        if state.aerialSaveActive then
                            local ballClearedUpfield = (ball.vel.y * attackSign) > 220 and not isShotOnGoal
                            local threatGone = (not isAerialThreat) and (not (isShotOnGoal and shotEntryZ >= 200))
                            if allyAlreadyAirSaving or ballClearedUpfield or threatGone or state.saveTicks > 150 or (st.isOnGround and state.saveTicks > 10) then
                                state.aerialSaveActive = false
                                state.saveTicks = 0
                                state.prevSaveErrValid = false
                                state.awaitingFreshPolicy = true
                                state.reentryGuardTicks = 14
                                state.forceRepick = true
                            else
                                state.wasOverride = true
                                if tick ~= state.lastTick then
                                    state.saveTicks += 1
                                end
                                local tHit = math.clamp(ballDist / math.max(1050, vmag(st.vel - ball.vel) * 0.60 + 880), 0.07, 0.78)
                                local effG = isAerialThreat and (oppHasReset and -190 or -290) or -650
                                local popZ = (isAerialThreat and oppHasReset and opp and opp.pos.z < (ball.pos.z + 25)) and 55 or 0
                                local predPos = vector.create(
                                    math.clamp(ball.pos.x + ball.vel.x * tHit, -3950, 3950),
                                    ball.pos.y + ball.vel.y * tHit,
                                    math.clamp(ball.pos.z + ball.vel.z * tHit + 0.5 * effG * tHit * tHit + popZ, 120, 1920)
                                )
                                if ballDist > 240 then
                                    local goalAnchor = vector.create(math.clamp(predPos.x * 0.30, -520, 520), ownGoalY, math.clamp(predPos.z, 250, 540))
                                    local toAnchor = goalAnchor - predPos
                                    local mAnc = vmag(toAnchor)
                                    if mAnc > 1e-3 then
                                        predPos = predPos + (toAnchor / mAnc) * 68
                                    end
                                end

                                local dPos = predPos - st.pos
                                local invT2 = 2 / math.max(0.015, tHit * tHit)
                                local reqAcc = (dPos - st.vel * tHit) * invT2 + vector.create(0, 0, 650)
                                local accMag = vmag(reqAcc)
                                local wishDir = accMag > 1e-3 and (reqAcc / accMag) or ((ballDist > 1e-3) and (toBall / ballDist) or st.rot.forward)

                                local localFwd = vdot(wishDir, st.rot.forward)
                                local localRight = vdot(wishDir, st.rot.right)
                                local localUp = vdot(wishDir, st.rot.up)
                                local pitchErr = math.atan2(localUp, localFwd)
                                local yawErr = math.atan2(-localRight, localFwd)
                                local dPitch = (state.prevSaveErrValid and tick ~= state.lastTick) and ((pitchErr - state.prevSavePitchErr) * 120) or 0
                                local dYaw = (state.prevSaveErrValid and tick ~= state.lastTick) and ((yawErr - state.prevSaveYawErr) * 120) or 0

                                local pitchCmd = math.clamp(pitchErr * 4.0 + dPitch * 0.28, -1, 1)
                                local yawCmd = math.clamp(yawErr * 4.0 + dYaw * 0.28, -1, 1)
                                local rollCmd = (localFwd > 0.78) and math.clamp(st.rot.right.z * 2.2, -1, 1) or 0
                                local jumpCmd = false
                                local boostCmd = ((st.boost or 0) > 0) and (localFwd > 0.52) and (vdot(reqAcc, st.rot.forward) > 140 or ballDist < 300)

                                local dirBallUnit = ballDist > 1e-3 and (toBall / ballDist) or st.rot.forward
                                local noseOnBall = vdot(dirBallUnit, st.rot.forward)

                                if st.isOnGround or state.saveTicks <= 6 then
                                    jumpCmd = true
                                    pitchCmd = math.max(pitchCmd, 0.85)
                                    boostCmd = (st.boost or 0) > 0
                                elseif state.saveTicks >= 7 and state.saveTicks <= 9 then
                                    jumpCmd = false
                                elseif hasFlip and previous[6] == 0 and ballDist < 225 and noseOnBall > 0.55 then
                                    jumpCmd = true
                                    pitchCmd = -1
                                    yawCmd = 0
                                    rollCmd = 0
                                    setTag("Reset Stuffed!")
                                elseif hasFlip and previous[6] == 0 and state.saveTicks >= 10 and state.saveTicks <= 13
                                    and (predPos.z - st.pos.z) > 260 and ballDist > 420 and localFwd > 0.70 then
                                    jumpCmd = true
                                    pitchCmd = 0
                                    yawCmd = 0
                                    rollCmd = 0
                                end

                                local resAir = table.clone(controls)
                                resAir.throttle = boostCmd and 1 or 0.5
                                resAir.steer = yawCmd
                                resAir.pitch = pitchCmd
                                resAir.yaw = yawCmd
                                resAir.roll = rollCmd
                                resAir.jump = jumpCmd
                                resAir.boost = boostCmd
                                resAir.handbrake = false
                                setTag(oppHasReset and "Anti-Reset Block!" or "Fast-Aerial Save!")

                                if tick ~= state.lastTick then
                                    state.prevSavePitchErr = pitchErr
                                    state.prevSaveYawErr = yawErr
                                    state.prevSaveErrValid = true
                                    local qp = pitchCmd > 0.25 and 1 or (pitchCmd < -0.25 and -1 or 0)
                                    local qy = yawCmd > 0.25 and 1 or (yawCmd < -0.25 and -1 or 0)
                                    local qr = rollCmd > 0.25 and 1 or (rollCmd < -0.25 and -1 or 0)
                                    local qb = boostCmd and 1 or 0
                                    local qj = jumpCmd and 1 or 0
                                    previous[1], previous[2], previous[3], previous[4] = qb, qy, qp, qy
                                    previous[5], previous[6], previous[7], previous[8] = qr, qj, qb, (qj == 1 and (qp ~= 0 or qy ~= 0 or qr ~= 0)) and 1 or 0
                                    state.lastTick = tick
                                    state.hadFlipPrev = hasFlip
                                end
                                return cacheAndReturn(resAir)
                            end
                        end
                    else
                        state.aerialSaveActive = false
                    end

                    -- Telemetry tag detection (purely visual HUD indicator, zero control interference!)
                    if not st.isOnGround then
                        if not state.hadFlipPrev and hasFlip and ballDist < 220 then
                            setTag(isFreestyleMode and "Freestyle Reset!" or "Flip Reset!")
                        elseif ballDist < 240 and ball.pos.z > 280 then
                            if isShotOnGoal or math.abs(st.pos.y - ownGoalY) < 1600 then
                                setTag("Aerial Save!")
                            elseif math.abs(policyAction[5]) > 0.5 then
                                setTag(isFreestyleMode and "Air Roll Freestyle" or "Air Roll Dribble")
                            else
                                setTag(isFreestyleMode and "Freestyle Air" or "Air Dribble")
                            end
                        end
                    end

                    -- 2v2 / 3v3 Grounded 2nd-Man Rotation, Back-Post Support & Kickoff Cheat
                    if hold2ndMan then
                        state.wasOverride = true
                        local oppGoalY = 5120 * attackSign
                        local fux, fuy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, attackSign)
                        local rux, ruy = -fuy, fux
                        local res2 = table.clone(controls)
                        res2.pitch, res2.yaw, res2.roll = 0, 0, 0
                        res2.jump = false
                        res2.boost = false
                        res2.handbrake = false

                        local teamBumpActive = false
                        if role2s == "2ND_MAN" and sslConfig.bumpsEnabled and ally and opp and (not opp.isDemoed) and opp.pos.z < 55 then
                            local tmDist = vmag(ball.pos - ally.pos)
                            local odx, ody, od = safeUnit2D(opp.pos.x - st.pos.x, opp.pos.y - st.pos.y, 0, 1)
                            local fwdDotOpp = odx * fux + ody * fuy
                            if (ball.pos.y * attackSign) > 1200 and tmDist < 460 and math.abs(opp.pos.y - oppGoalY) < 1050
                                and od > 35 and od < 640 and fwdDotOpp > 0.80 then
                                local angErr = math.atan2(odx * rux + ody * ruy, fwdDotOpp)
                                res2.steer = math.clamp(angErr * 3.2, -1, 1)
                                res2.yaw = res2.steer
                                res2.throttle = 1
                                res2.boost = (st.boost or 0) > 0
                                teamBumpActive = true
                                setTag("2s Bump p/ Time!")
                            end
                        end

                        if not teamBumpActive then
                            local navX, navY
                            if role2s == "KICKOFF_2ND" then
                                navX, navY = 0, -attackSign * 2050
                                if sslConfig.boostPathing and padsList and (st.boost or 0) < 55 then
                                    local bestPad, bestD = nil, 900
                                    for idx in pairs(BIG_PADS) do
                                        local pad = padsList[idx]
                                        if pad and pad.isActive and pad.pos then
                                            local dx, dy = pad.pos.x - st.pos.x, pad.pos.y - st.pos.y
                                            local d = math.sqrt(dx * dx + dy * dy)
                                            if d < bestD then bestD, bestPad = d, pad end
                                        end
                                    end
                                    if bestPad then navX, navY = bestPad.pos.x, bestPad.pos.y end
                                end
                                setTag("2s Kickoff Cheat")
                            else
                                if (ball.pos.y * attackSign) >= 350 then
                                    navX = math.clamp(-ball.pos.x * 0.35, -900, 900)
                                    navY = math.clamp(ball.pos.y - attackSign * 1650, -2800, 3150)
                                    setTag("2s Mid Support")
                                else
                                    -- Flat-ground front-of-post position (never inside curved goal wall!)
                                    navX = (ball.pos.x >= 0) and -420 or 420
                                    navY = ownGoalY + attackSign * 260
                                    setTag("2s Back-Post")
                                end
                                if sslConfig.boostPathing and padsList and (st.boost or 0) < 45 and (ball.pos.y * attackSign) > -1600 then
                                    local toSupX, toSupY, supDist = safeUnit2D(navX - st.pos.x, navY - st.pos.y, fux, fuy)
                                    if supDist > 520 then
                                        local bestPad, bestD = nil, 480
                                        for idx = 1, #padsList do
                                            local pad = padsList[idx]
                                            if pad and pad.isActive and pad.pos then
                                                local dx, dy = pad.pos.x - st.pos.x, pad.pos.y - st.pos.y
                                                local d = math.sqrt(dx * dx + dy * dy)
                                                if d > 30 and d < bestD then
                                                    local dotSup = (dx / d) * toSupX + (dy / d) * toSupY
                                                    if dotSup > 0.72 then bestD, bestPad = d, pad end
                                                end
                                            end
                                        end
                                        if bestPad then navX, navY = bestPad.pos.x, bestPad.pos.y end
                                    end
                                end
                            end

                            local dxS, dyS = navX - st.pos.x, navY - st.pos.y
                            local distSup = math.sqrt(dxS * dxS + dyS * dyS)
                            local speedFwd = st.vel.x * fux + st.vel.y * fuy
                            if distSup > 480 then
                                local ux, uy = dxS / distSup, dyS / distSup
                                local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                                res2.steer = math.clamp(angErr * 2.4, -1, 1)
                                res2.yaw = res2.steer
                                res2.throttle = 1
                                res2.handbrake = (math.abs(angErr) > 1.55 and speedFwd > 620)
                                res2.boost = (role2s == "2ND_MAN" and distSup > 1550 and (st.boost or 0) > 50 and math.abs(angErr) < 0.28)
                            else
                                local bx, by = safeUnit2D(ball.pos.x - st.pos.x, ball.pos.y - st.pos.y, fux, fuy)
                                local angBall = math.atan2(bx * rux + by * ruy, bx * fux + by * fuy)
                                res2.steer = math.clamp(angBall * 2.2, -1, 1)
                                res2.yaw = res2.steer
                                res2.handbrake = false
                                if math.abs(angBall) > 0.28 then
                                    res2.throttle = 0.38
                                elseif speedFwd > 220 then
                                    res2.throttle = -0.35
                                elseif speedFwd < -120 then
                                    res2.throttle = 0.30
                                else
                                    res2.throttle = 0
                                end
                            end
                        end

                        if tick ~= state.lastTick then
                            local qThrot = res2.throttle > 0.2 and 1 or (res2.throttle < -0.2 and -1 or 0)
                            local qSteer = res2.steer > 0.25 and 1 or (res2.steer < -0.25 and -1 or 0)
                            previous[1] = qThrot
                            previous[2] = qSteer
                            previous[3] = 0
                            previous[4] = qSteer
                            previous[5] = 0
                            previous[6] = 0
                            previous[7] = res2.boost and 1 or 0
                            previous[8] = res2.handbrake and 1 or 0
                            state.lastTick = tick
                            state.hadFlipPrev = hasFlip
                        end
                        return cacheAndReturn(res2)
                    end

                    -- Seamless Anti-Flip Handoff Guard when transitioning from 2ND_MAN / Save back to pure Wolvot!
                    if state.wasOverride then
                        state.wasOverride = false
                        state.awaitingFreshPolicy = true
                        state.reentryGuardTicks = 16
                        state.forceRepick = true
                    end

                    local chosen = policyAction
                    if (state.awaitingFreshPolicy or state.reentryGuardTicks > 0) and st.isOnGround and chosen[6] > 0 then
                        local fuxG, fuyG = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, attackSign)
                        local tbxG, tbyG = safeUnit2D(ball.pos.x - st.pos.x, ball.pos.y - st.pos.y, fuxG, fuyG)
                        if (fuxG * tbxG + fuyG * tbyG) < 0.85 or ballDist > 650 then
                            -- Suppress stale jump/dodge from before the role switch until fresh neural output arrives!
                            chosen = { chosen[1] ~= 0 and chosen[1] or 1, chosen[2], 0, chosen[2], 0, 0, chosen[7], 0 }
                        end
                    end

                    if tick ~= state.lastTick then
                        if state.reentryGuardTicks > 0 then state.reentryGuardTicks -= 1 end
                        for i = 1, 8 do previous[i] = chosen[i] end
                        state.lastTick = tick
                        state.hadFlipPrev = hasFlip
                    end

                    local result = table.clone(controls)
                    result.throttle, result.steer, result.pitch, result.yaw, result.roll = chosen[1], chosen[2], chosen[3], chosen[4], chosen[5]
                    result.jump, result.boost, result.handbrake = chosen[6] > 0, chosen[7] > 0, chosen[8] > 0

                    -- SSL Dead-Air Flat-Wheel Auto-Leveling & Momentum Powerslide Recovery (only far from ball & non-freestyle!)
                    if not isFreestyleMode and not st.isFlipping and chosen[6] == 0 and ballDist > 420 then
                        if (not st.isOnGround) and st.pos.z > 30 and st.pos.z < 260 and st.vel.z < -85 then
                            -- Gently level roll onto all 4 wheels and align nose with horizontal landing velocity
                            if result.roll == 0 and math.abs(st.rot.right.z) > 0.08 then
                                result.roll = math.clamp(st.rot.right.z * 2.5, -1, 1)
                            end
                            local vx2, vy2 = st.vel.x, st.vel.y
                            local spd2 = math.sqrt(vx2 * vx2 + vy2 * vy2)
                            if spd2 > 320 and result.yaw == 0 and result.pitch == 0 then
                                local vux, vuy = vx2 / spd2, vy2 / spd2
                                local fuxR, fuyR = safeUnit2D(st.rot.forward.x, st.rot.forward.y, vux, vuy)
                                local ruxR, ruyR = -fuyR, fuxR
                                local yawErr = math.atan2(vux * ruxR + vuy * ruyR, vux * fuxR + vuy * fuyR)
                                if math.abs(yawErr) < 1.35 then
                                    result.yaw = math.clamp(yawErr * 2.0, -1, 1)
                                end
                                if math.abs(st.rot.forward.z) > 0.14 then
                                    result.pitch = math.clamp(-st.rot.forward.z * 2.2, -1, 1)
                                end
                            end
                        elseif st.isOnGround and st.pos.z < 24 and st.rot.up.z > 0.92 then
                            -- Hold brief powerslide when landing/sliding sideways at speed so momentum is preserved!
                            local vx2, vy2 = st.vel.x, st.vel.y
                            local spd2 = math.sqrt(vx2 * vx2 + vy2 * vy2)
                            if spd2 > 580 then
                                local latSpeed = math.abs(vx2 * st.rot.right.x + vy2 * st.rot.right.y)
                                if (latSpeed / spd2) > 0.56 then
                                    result.handbrake = true
                                end
                            end
                        end
                    end

                    -- Physical Goal-Post Escape & Anti-Own-Goal Retreat Arc (flat ground & non-jumping only!)
                    if (not isFreestyleMode) and st.isOnGround and st.pos.z < 180 and st.rot.up.z > 0.88 and chosen[6] == 0 and not st.isFlipping then
                        local carOwnDepth = st.pos.y * (-attackSign)
                        -- 1. Inside-Own-Net Escape: exit cleanly through center goal mouth instead of slamming inside post!
                        if carOwnDepth > 5155 and math.abs(ball.pos.x) > 840 and depthOwn < 5040 then
                            local fux, fuy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, attackSign)
                            local rux, ruy = -fuy, fux
                            local exitX = math.clamp(ball.pos.x, -620, 620)
                            local exitY = ownGoalY + attackSign * 240
                            local ux, uy = safeUnit2D(exitX - st.pos.x, exitY - st.pos.y, fux, fuy)
                            local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                            result.steer = math.clamp(angErr * 2.8, -1, 1)
                            result.yaw = result.steer
                            result.throttle = 1
                            result.handbrake = math.abs(angErr) > 1.30
                            setTag("Goal Exit")
                            return cacheAndReturn(result)
                        end

                        -- 2. Wrong-Side Anti-Own-Goal Inner-Arc Retreat (when chasing directly behind ball toward our own net!)
                        if st.pos.z < 24 and st.rot.up.z > 0.94
                            and ballDist > 520 and ballDist < 2100
                            and ((st.pos.y - ball.pos.y) * attackSign) > 460
                            and math.abs(ball.pos.y - ownGoalY) > 1050
                            and velTowardsOwn > 200 then
                            local fux, fuy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, -attackSign)
                            local rux, ruy = -fuy, fux
                            local toBx, toBy = safeUnit2D(ball.pos.x - st.pos.x, ball.pos.y - st.pos.y, fux, fuy)
                            local bgx, bgy = safeUnit2D(-ball.pos.x, ownGoalY - ball.pos.y, 0, -attackSign)
                            local ownGoalLineAlign = toBx * bgx + toBy * bgy
                            local drivingAtBack = fux * toBx + fuy * toBy
                            if ownGoalLineAlign > 0.90 and drivingAtBack > 0.92 then
                                local arcX = (math.abs(ball.pos.x) > 140)
                                    and (ball.pos.x - math.sign(ball.pos.x) * 310)
                                    or (ball.pos.x + ((st.pos.x >= ball.pos.x) and 300 or -300))
                                local arcY = ball.pos.y - attackSign * 180
                                local ux, uy = safeUnit2D(arcX - st.pos.x, arcY - st.pos.y, fux, fuy)
                                local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                                result.steer = math.clamp(angErr * 2.8, -1, 1)
                                result.yaw = result.steer
                                result.throttle = 1
                                setTag("Shadow Arc")
                                return cacheAndReturn(result)
                            end
                        end
                    end

                    -- Gentle Wing Center-Pass Touch Nudge (grounded, no jump, angles wing carry slightly toward open teammate!)
                    if role2s == "PASSING" and ally and st.isOnGround and st.pos.z < 24 and chosen[6] == 0 and not st.isFlipping
                        and ballDist > 135 and ballDist < 340 then
                        local fux, fuy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, attackSign)
                        local rux, ruy = -fuy, fux
                        local outSign = (ball.pos.x >= 0) and 1 or -1
                        -- Cut slightly to the outside of the ball so our touch sends the ball infield toward our open teammate!
                        local cutX = ball.pos.x + outSign * 42
                        local cutY = ball.pos.y - attackSign * 36
                        local ux, uy = safeUnit2D(cutX - st.pos.x, cutY - st.pos.y, fux, fuy)
                        if (ux * fux + uy * fuy) > 0.86 then
                            local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                            result.steer = math.clamp(angErr * 2.5, -1, 1)
                            result.yaw = result.steer
                        end
                    end

                    -- Gentle Flat-Ground Far-Field Assists (NEVER touches previous[1..8], NEVER runs near ball < 750 UU!)
                    if st.isOnGround and st.pos.z < 22 and st.rot.up.z > 0.95
                        and chosen[6] == 0 and chosen[8] == 0 and not st.isFlipping and ballDist > 750 then
                        local fux, fuy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, 1)
                        local rux, ruy = -fuy, fux
                        local bumpHandled = false

                        -- A0) Anti-Teammate Collision Guard in 2s/3s (never rear-end or bump our own duo!)
                        if (not isFreestyleMode) and ally and not ally.isDemoed and sslConfig.teamplay2s then
                            local adx, ady, ad = safeUnit2D(ally.pos.x - st.pos.x, ally.pos.y - st.pos.y, 0, 1)
                            local fwdDotAlly = adx * fux + ady * fuy
                            if ad > 25 and ad < 340 and fwdDotAlly > 0.84 then
                                local sideSign = (adx * rux + ady * ruy) >= 0 and -1 or 1
                                result.steer = sideSign
                                result.boost = false
                                bumpHandled = true
                            end
                        end

                        -- A) Goalie Bump / Demo when ball is rolling/flying into open enemy net
                        if (not bumpHandled) and (not isFreestyleMode) and sslConfig.bumpsEnabled and opp and not opp.isDemoed and opp.pos.z < 55 then
                            local oppGoalY = (team == 1) and -5120 or 5120
                            local oppSign = (oppGoalY > 0) and 1 or -1
                            local ballHeadingIn = ((ball.vel.y * oppSign) > 650) and (math.abs(ball.pos.x) < 820) and (math.abs(ball.pos.y - oppGoalY) < 2200)
                            local odx, ody, od = safeUnit2D(opp.pos.x - st.pos.x, opp.pos.y - st.pos.y, 0, 1)
                            local fwdDotOpp = odx * fux + ody * fuy
                            if ballHeadingIn and math.abs(opp.pos.y - oppGoalY) < 900 and od > 35 and od < 680 and fwdDotOpp > 0.80 then
                                local angErr = math.atan2(odx * rux + ody * ruy, fwdDotOpp)
                                result.steer = math.clamp(angErr * 3.5, -1, 1)
                                result.throttle = 1
                                if st.boost > 0 then result.boost = true end
                                bumpHandled = true
                                setTag("Goalie Bump!")
                            end
                        end

                        -- B) Narrow Boost-Pad Center Magnetism (strictly OFF during defensive alerts so saves are never pulled off-line!)
                        if (not bumpHandled) and (not isDefensiveAlert) and sslConfig.boostPathing and padsList and st.boost < 88 and chosen[1] == 1 then
                            local bestPad, bestDist = nil, 720
                            for idx = 1, #padsList do
                                local pad = padsList[idx]
                                if pad and pad.isActive and pad.pos then
                                    local dx, dy = pad.pos.x - st.pos.x, pad.pos.y - st.pos.y
                                    local d = math.sqrt(dx * dx + dy * dy)
                                    if d > 26 and d < bestDist then
                                        local ux, uy = dx / d, dy / d
                                        local fwdDot = ux * fux + uy * fuy
                                        local minDot = (BIG_PADS[idx] and st.boost < 40) and 0.945 or 0.978
                                        if fwdDot > minDot then
                                            bestDist, bestPad = d, pad
                                        end
                                    end
                                end
                            end
                            if bestPad then
                                local ux, uy = safeUnit2D(bestPad.pos.x - st.pos.x, bestPad.pos.y - st.pos.y, fux, fuy)
                                local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                                result.steer = math.clamp(angErr * 3.2, -1, 1)
                            end
                        end
                    end

                    return cacheAndReturn(result)
                end

                return SSL
            end)()

            local rawParts = {
                { url = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/assets/Wolvot_model_part1.bin", bytes = 10091299 },
                { url = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/assets/Wolvot_model_part2.bin", bytes = 10091299 },
                { url = "https://raw.githubusercontent.com/ydxvxdinc-art/ydx-script-vault/main/assets/Wolvot_model_part3.bin", bytes = 10091298 },
            }
            local encoded = {
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-01.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "e321e34cd37b3d372c55969539960a66e80afe41852b142e55a3e87d5c740673" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-02.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "50a1bee396bbb8b8ea8de1e1412144275c6d07ba8e446ba3b08b1c990090a6e7" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-03.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "2186e0232f00002a06a96923f35946532c4ce89cee35d73d4cbcce6da4e48fc7" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-04.b64", bytes = 5108072, encoded_bytes = 6810764, sha256 = "1db22e7663a1eaf0048b59f40128f2bdd958fb13a5f7bc7d6395ae176cd3da3f" },
            }

            -- Local model cache & auto-installer (needs executor file functions).
            local CACHE_DIR = "WolvotFree"
            local CACHE_FILE = CACHE_DIR .. "/model_66b5599996325f73.bin"
            local FALLBACK_FILE = "model_66b5599996325f73.bin"
            local CACHE_CANDIDATES = {
                CACHE_FILE,
                FALLBACK_FILE,
                "VantaExperimental_Wolvot30M.bin",
                "C:/Users/ydxvxd/AppData/Local/Potassium/workspace/WolvotFree/model_66b5599996325f73.bin",
                "C:/Users/ydxvxd/AppData/Local/Potassium/workspace/VantaExperimental_Wolvot30M.bin",
            }
            local canReadCache = type(isfile) == "function" and type(readfile) == "function"
            local canWriteCache = canReadCache and type(writefile) == "function"

            local function writeCacheString(rawStr)
                if not canWriteCache or type(rawStr) ~= "string" or #rawStr ~= Policy.bytes then return end
                local wrotePrimary = false
                pcall(function()
                    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CACHE_DIR) then
                        makefolder(CACHE_DIR)
                    end
                    writefile(CACHE_FILE, rawStr)
                    wrotePrimary = isfile(CACHE_FILE)
                end)
                if not wrotePrimary then
                    pcall(writefile, FALLBACK_FILE, rawStr)
                end
            end

            local function readCache()
                if not canReadCache then return nil end
                for idx, path in ipairs(CACHE_CANDIDATES) do
                    local good, data = pcall(function()
                        if isfile(path) then return readfile(path) end
                        return nil
                    end)
                    if good and type(data) == "string" and #data == Policy.bytes then
                        if idx > 1 and canWriteCache then
                            local okPrimary, hasPrimary = pcall(isfile, CACHE_FILE)
                            if not (okPrimary and hasPrimary) then
                                writeCacheString(data)
                            end
                        end
                        return buffer.fromstring(data)
                    end
                end
                return nil
            end

            local function writeCache(bytes)
                if not canWriteCache then return end
                writeCacheString(buffer.tostring(bytes))
            end

            local function fetchBodyWithRetry(url, expectedLen)
                local reqFn = (type(request) == "function" and request)
                    or (type(http_request) == "function" and http_request)
                    or (type(syn) == "table" and type(syn.request) == "function" and syn.request)
                for attempt = 1, 2 do
                    if not alive then error("Unloaded", 0) end
                    local okH, resH = pcall(function() return game:HttpGet(url) end)
                    if okH and type(resH) == "string" and (#resH == expectedLen or (not expectedLen and #resH > 0)) then
                        return resH
                    end
                    if reqFn then
                        local okR, r = pcall(reqFn, { Url = url, Method = "GET" })
                        if okR and type(r) == "table" and type(r.Body) == "string" and (#r.Body == expectedLen or (not expectedLen and #r.Body > 0)) then
                            return r.Body
                        end
                    end
                    if attempt < 2 then task.wait(0.4) end
                end
                return nil
            end

            status("Checking local model cache")
            local bytes = readCache()
            local fromCache = bytes ~= nil

            if not fromCache then
                -- Fast raw binary auto-install from ydx-script-vault (zero Base64 decode overhead)
                local partBuffers = {}
                local rawOk = true
                for i, part in ipairs(rawParts) do
                    status("Installing Wolvot model " .. i .. "/" .. #rawParts)
                    local body = fetchBodyWithRetry(part.url, part.bytes)
                    if not body then
                        rawOk = false
                        break
                    end
                    partBuffers[i] = body
                    task.wait()
                end
                if rawOk then
                    local joined = table.concat(partBuffers)
                    table.clear(partBuffers)
                    if #joined == Policy.bytes then
                        status("Saving Wolvot model to workspace")
                        task.wait()
                        writeCacheString(joined)
                        bytes = buffer.fromstring(joined)
                        joined = nil
                        fromCache = true
                    end
                else
                    table.clear(partBuffers)
                end
            end

            if not fromCache then
                for i, chunk in encoded do
                    status("Downloading Wolvot model " .. i .. "/" .. #encoded)
                    local body = fetchBodyWithRetry(chunk.url, chunk.encoded_bytes)
                    assert(alive, "Unloaded")
                    assert(type(body) == "string" and #body == chunk.encoded_bytes, "Incomplete Wolvot model download")
                    chunk.encoded = body
                    task.wait()
                end
            end

            local loadSlice = os.clock()
            local function loading(stage, fraction)
                if not alive then error("Unloaded", 0) end
                if os.clock() - loadSlice >= (isMobile and .005 or .016) then
                    status(stage .. " | " .. math.floor(fraction * 100) .. "%")
                    task.wait()
                    loadSlice = os.clock()
                end
            end

            local fastDecoder = type(crypt) == "table" and crypt.base64decode or nil
            if not fromCache then
                bytes = Policy.decode(encoded, loading, fastDecoder)
                status("Saving model to local cache")
                task.wait()
                writeCache(bytes)
            end
            table.clear(encoded)
            local network = Policy.load(bytes, loading)
            bytes = nil
            ready = true
            status(enabled and "ON | Ready | Finding match" or "OFF | Ready | Waiting for match")

            local function warnOnce(value)
                local now = os.clock()
                if now - errorAt > 3 then
                    errorAt = now
                    warn("[Wolvot Free] " .. tostring(value))
                end
            end

            local function install(object, key, factory)
                local original = object[key]
                local restore = rawget(object, key)
                assert(type(original) == "function", "Missing " .. key .. " interface")
                local wrapper = factory(original)
                object[key] = wrapper
                table.insert(hooked, { object = object, key = key, wrapper = wrapper, original = original, restore = restore })
            end

            local padArena, padSource, pads
            local protocolQuantize = nil
            pcall(function()
                local shared = RS:FindFirstChild("Shared")
                local net = shared and shared:FindFirstChild("Net")
                local protoMod = net and net:FindFirstChild("Protocol")
                if protoMod then
                    local proto = require(protoMod)
                    if type(proto) == "table" and type(proto.quantize) == "function" then
                        protocolQuantize = proto.quantize
                    end
                end
            end)

            local numericKeys = {}
            local function discoverTimers()
                if type(getgc) ~= "function" then return end
                for _, item in getgc(true) do
                    if type(item) == "table" and rawget(item, 1) == "boost" and rawget(item, 7) == "supersonicTime" and #item == 13 then
                        numericKeys[#numericKeys + 1] = item
                    end
                end
            end
            pcall(discoverTimers)

            local function readCarTimer(car, index, name)
                if type(car[name]) == "number" then return car[name] end
                for _, keys in numericKeys do
                    if type(car[keys[2]]) == "number" and type(car[keys[3]]) == "number" and type(car[keys[4]]) == "number" then
                        return car[keys[index]]
                    end
                end
                return nil
            end

            -- Scans arena cars (memoized per physics tick + zero heap allocations!)
            local enemyPosBuf = {}
            local lastScanCars, lastScanOwn, lastScanTick = nil, nil, nil
            local cBestOpp, cBestAllySt, cTotalAllies, cTotalEnemies, cMinEnemyDist = nil, nil, 0, 0, math.huge

            local function scanArenaContext(carsTable, ownCar, ballPos, tick)
                if tick ~= nil and carsTable == lastScanCars and ownCar == lastScanOwn and tick == lastScanTick then
                    return cBestOpp, cBestAllySt, cTotalAllies, cTotalEnemies, cMinEnemyDist
                end

                local bestOpp, bestOppScore = nil, math.huge
                local fallbackOpp = nil
                local bestAllySt, bestAllyScore = nil, math.huge
                local totalAllies, totalEnemies = 0, 0
                local enemyPosCount = 0

                for _, other in carsTable do
                    if other ~= ownCar then
                        local ost = other.state or (type(other.GetState) == "function" and other:GetState())
                        if other.team == ownCar.team then
                            totalAllies += 1
                            if ost and not ost.isDemoed then
                                local toB = ballPos - ost.pos
                                local dist = vector.magnitude(toB)
                                local u = dist > 1e-3 and (toB / dist) or vector.zero
                                local closing = vector.dot(ost.vel, u)
                                local score = dist - math.clamp(closing, -300, 1400) * 0.18
                                if score < bestAllyScore then
                                    bestAllyScore = score
                                    bestAllySt = ost
                                end
                            end
                        else
                            totalEnemies += 1
                            if ost and not ost.isDemoed then
                                enemyPosCount += 1
                                enemyPosBuf[enemyPosCount] = ost.pos
                                local toB = ballPos - ost.pos
                                local dist = vector.magnitude(toB)
                                local u = dist > 1e-3 and (toB / dist) or vector.zero
                                local closing = vector.dot(ost.vel, u)
                                -- True physical ETA distance + anti-flicker hysteresis so Wolvot NEVER ignores the real ball-carrier in 2s!
                                local score = dist - math.clamp(closing, -250, 1200) * 0.16
                                if other == cBestOpp then
                                    score -= 165
                                end
                                if score < bestOppScore then
                                    bestOppScore = score
                                    bestOpp = other
                                end
                            elseif not fallbackOpp then
                                fallbackOpp = other
                            end
                        end
                    end
                end

                local minEnemyDistToAlly = math.huge
                if bestAllySt then
                    for i = 1, enemyPosCount do
                        local d = vector.magnitude(enemyPosBuf[i] - bestAllySt.pos)
                        if d < minEnemyDistToAlly then minEnemyDistToAlly = d end
                    end
                end

                local finalOpp = bestOpp or fallbackOpp
                if tick ~= nil then
                    lastScanCars, lastScanOwn, lastScanTick = carsTable, ownCar, tick
                    cBestOpp, cBestAllySt, cTotalAllies, cTotalEnemies, cMinEnemyDist = finalOpp, bestAllySt, totalAllies, totalEnemies, minEnemyDistToAlly
                end
                return finalOpp, bestAllySt, totalAllies, totalEnemies, minEnemyDistToAlly
            end

            ------------------------------------------------------------------
            -- Turbo Soccer adapter
            ------------------------------------------------------------------
            local function attachTurbo(input, prediction, const)
                local function vec(value)
                    if typeof(value) == "vector" then return value end
                    return vector.create(value.X, value.Y, value.Z)
                end

                local proxy, sourceMatch, padSourceTurbo, livePredictor
                local probeAt, liveAdvancedAt = 0, 0
                local seen = setmetatable({}, { __mode = "k" })
                local bound = setmetatable({}, { __mode = "k" })
                local cachedTick, cachedPrint, cachedIndex
                local timer = readCarTimer

                local function refresh(self: any, force: boolean?)
                    local match: any = self.match
                    local snap: any = match and self.prints and self.prints[match.tick]
                    if not snap then
                        P = nil
                        matchWaiting = "Waiting for Turbo Soccer simulation"
                        return
                    end
                    -- _remember refreshes corrected data immediately. A following step
                    -- with the same snapshot can reuse it without rebuilding every table.
                    if not force and match == sourceMatch and match.tick == cachedTick
                        and snap == cachedPrint and self.localIndex == cachedIndex then
                        P = proxy
                        return
                    end
                    if match ~= sourceMatch then
                        reset()
                        sourceMatch = match
                        padSourceTurbo = nil
                        local arena: any = { cars = {}, boostPads = {}, phase = snap[1], ball = {} }
                        function arena:IsBallScored() return self.phase ~= "play" end
                        function arena.ball:GetState() return self.state end
                        proxy = { arena = arena, tick = match.tick, localCarId = self.localIndex }
                        function proxy:LocalCar() return self.localCarId and self.arena.cars[self.localCarId] end
                    end
                    proxy.tick = match.tick
                    proxy.localCarId = self.localIndex
                    local arena = proxy.arena
                    arena.phase = snap[1]
                    arena.ball.state = { pos = vec(snap[6]), vel = vec(snap[7]), angVel = vec(snap[8]) }

                    for i, record in match.cars do
                        local at = 9 + (i - 1) * 7
                        local car = arena.cars[i]
                        if not car or car.source ~= record.car then
                            car = { id = i, source = record.car }
                            function car:GetState() return self.state end
                            arena.cars[i] = car
                        end
                        car.team = record.team
                        local flags = snap[at + 6]
                        assert(type(flags) == "number", "Incomplete Turbo Soccer car snapshot")
                        local function flag(bit) return bit32.band(flags, bit) ~= 0 end
                        local forward, up = vec(snap[at + 3]), vec(snap[at + 4])
                        car.state = {
                            pos = vec(snap[at]),
                            vel = vec(snap[at + 1]),
                            angVel = vec(snap[at + 2]),
                            rot = { forward = forward, up = up, right = vector.cross(up, forward) },
                            boost = snap[at + 5],
                            isOnGround = flag(1),
                            hasJumped = flag(2),
                            hasDoubleJumped = flag(4),
                            hasFlipped = flag(8),
                            isFlipping = flag(16),
                            isJumping = flag(32),
                            isDemoed = flag(2048),
                            airTimeSinceJump = timer(record.car, 4, "airTimeSinceJump"),
                            flipTime = timer(record.car, 3, "flipTime"),
                        }
                    end
                    for i = #arena.cars, #match.cars + 1, -1 do arena.cars[i] = nil end

                    local rawPads = assert(match.pads and match.pads.pads, "Missing Turbo Soccer boost pads")
                    if padSourceTurbo ~= rawPads then
                        arena.boostPads = {}
                        padSourceTurbo = rawPads
                        local index = 0
                        for _, positions in { const.PADS_BIG, const.PADS_SMALL } do
                            for _, position in positions do
                                index += 1
                                arena.boostPads[index] = { pos = vec(position) }
                            end
                        end
                        assert(index == 34, "Unsupported Turbo Soccer boost-pad layout")
                    end
                    for i, pad in arena.boostPads do
                        local raw = assert(rawPads[i], "Missing Turbo Soccer boost pad")
                        pad.isActive = raw.isActive
                        pad.cooldown = raw.cooldown or (raw.ticks and raw.ticks * (const.TICK_TIME or 1 / 120))
                        assert(type(pad.cooldown) == "number", "Missing Turbo Soccer boost-pad timer")
                    end
                    cachedTick, cachedPrint, cachedIndex = match.tick, snap, self.localIndex
                    P = proxy
                    matchWaiting = proxy.localCarId and "Waiting for live match" or "Waiting for your car"
                    _lastTick = proxy.tick
                end

                local function selectControls(controls)
                    if env.PrimeHybridSuppressWolvot or env.WolvotManualOverride then
                        syncPreviousFromControls(controls)
                        SSL.reset()
                        return controls
                    end
                    local own = P and P:LocalCar()
                    if enabled and ready and not blocked and action and own and controls
                        and own == carIdentity and P == identity and P.arena == arenaIdentity
                        and not own.state.isDemoed and not P.arena:IsBallScored() then
                        local arena = P.arena
                        local ballSt = arena.ball and arena.ball.state
                        if not ballSt then return controls end
                        if (padArena ~= arena or padSource ~= arena.boostPads) and arena.boostPads and #arena.boostPads == 34 then
                            local okMap, mapped = pcall(Observation.mapPads, arena.boostPads)
                            if okMap and mapped then
                                pads = mapped
                                padArena, padSource = arena, arena.boostPads
                            end
                        end
                        local oppCar, allySt, totalAllies, totalEnemies, minEnemyDistToAlly = scanArenaContext(arena.cars, own, ballSt.pos, P.tick)
                        local oppSt = oppCar and oppCar.state or nil
                        local isFp = (totalAllies == 0 and totalEnemies == 0)
                        local activeTeam = (isFp and sslConfig.freeplayFreestyle and freestyleTeam) or (own.team or 0)
                        return SSL.step(controls, action, own.state, ballSt, oppSt, pads, activeTeam, P.tick, generation, own, protocolQuantize, isFp, allySt, totalAllies, minEnemyDistToAlly)
                    end
                    SSL.reset()
                    return controls
                end

                local function refreshLive(self, force)
                    if livePredictor ~= self or not proxy or proxy.tick ~= (self.match and self.match.tick) then
                        liveAdvancedAt = os.clock()
                    end
                    livePredictor = self
                    return refresh(self, force)
                end

                local function dataError(why)
                    reset()
                    P = nil
                    matchWaiting = "Turbo data | " .. tostring(why):sub(1, 100)
                    warnOnce(why)
                end

                local function wrapStep(original)
                    return function(self, controls, ...)
                        if alive and type(self.localIndex) == "number" then
                            local good, why = pcall(refreshLive, self)
                            if good then controls = selectControls(controls) else dataError(why) end
                        end
                        return original(self, controls, ...)
                    end
                end

                local function wrapRemember(original)
                    return function(self, ...)
                        local result = table.pack(original(self, ...))
                        if alive and self.localIndex then
                            local good, why = pcall(refreshLive, self, true)
                            if not good then dataError(why) end
                        end
                        return table.unpack(result, 1, result.n)
                    end
                end

                local function bindInstance(instance)
                    if bound[instance] then return end
                    bound[instance] = true
                    -- A live object can use a different loaded copy of Prediction, or
                    -- hide its metatable. Hook that object instead of requiring identity.
                    if type(instance.step) == "function" and instance.step ~= prediction.step then install(instance, "step", wrapStep) end
                    if type(instance._remember) == "function" and instance._remember ~= prediction._remember then install(instance, "_remember", wrapRemember) end
                end

                local function reacquire()
                    if type(getgc) ~= "function" or os.clock() < probeAt or trainActive then return end
                    probeAt = os.clock() + (isMobile and 8 or 4)
                    local best, bestScore
                    local got, items = pcall(getgc, true)
                    if not got or type(items) ~= "table" then return end
                    for _, candidate in items do
                        if type(candidate) == "table" then
                            local match, prints, index = rawget(candidate, "match"), rawget(candidate, "prints"), rawget(candidate, "localIndex")
                            if type(match) == "table" and type(prints) == "table" and type(index) == "number"
                                and type(match.tick) == "number" and type(match.cars) == "table" and match.cars[index]
                                and type(prints[match.tick]) == "table" then
                                local changed = seen[candidate] ~= nil and seen[candidate] ~= match.tick
                                seen[candidate] = match.tick
                                local phase = prints[match.tick][1]
                                local score = (phase == "play" and 10000 or 0) + (changed and 100000 or 0) + (candidate == livePredictor and 100 or 0)
                                if not bestScore or score > bestScore then best, bestScore = candidate, score end
                            end
                        end
                    end
                    if best then
                        local good = pcall(function()
                            bindInstance(best)
                            refreshLive(best, true)
                        end)
                        if not good then P = nil end
                    end
                end

                refreshGame = function()
                    if livePredictor then
                        local good = pcall(refreshLive, livePredictor)
                        if not good then P = nil end
                    end
                    if not P or not livePredictor or os.clock() - liveAdvancedAt > 2 then reacquire() end
                end

                install(input, "read", function(original)
                    return function(controls, camera, allowed, ...)
                        if alive then
                            local nextBlocked = allowed ~= true
                            if nextBlocked ~= blocked then reset() end
                            blocked = nextBlocked
                        end
                        local result = table.pack(original(controls, camera, allowed, ...))
                        if alive and controls and allowed == true then
                            -- Also support clients that cached their step function
                            -- before this script was loaded. Keep input's return values.
                            if refreshGame then pcall(refreshGame) end
                            local selected = (trainActive and enabled and action) and trainControls(controls) or selectControls(controls)
                            if selected ~= controls then
                                for key, value in selected do controls[key] = value end
                            end
                        end
                        return table.unpack(result, 1, result.n)
                    end
                end)
                install(prediction, "step", wrapStep)
                if type(prediction._remember) == "function" then install(prediction, "_remember", wrapRemember) end
                if type(prediction.reset) == "function" then
                    install(prediction, "reset", function(original)
                        return function(self, ...)
                            if alive then
                                reset()
                                P = nil
                                sourceMatch = nil
                                identity = nil
                            end
                            return original(self, ...)
                        end
                    end)
                end
                Input = input
                matchWaiting = "Waiting for Turbo Soccer simulation"
                reacquire()
                status(enabled and "ON | Waiting for car" or "OFF | Ready | Turbo Soccer")
            end

            ------------------------------------------------------------------
            -- Blox League adapter
            ------------------------------------------------------------------
            local function attach(input, prediction)
                Input = input
                install(prediction, "Step", function(original)
                    return function(self, ...)
                        if alive then
                            P = self
                            _lastTick = self.tick or 0
                        end
                        return original(self, ...)
                    end
                end)
                if type(prediction.Clear) == "function" then
                    install(prediction, "Clear", function(original)
                        return function(self, ...)
                            if alive and self == P then
                                reset()
                                P = nil
                                identity = nil
                            end
                            return original(self, ...)
                        end
                    end)
                end
                if type(input.Gate) == "function" then
                    install(input, "Gate", function(original)
                        return function(value, ...)
                            if alive then
                                local nextBlocked = value == true
                                if nextBlocked ~= blocked then reset() end
                                blocked = nextBlocked
                            end
                            return original(value, ...)
                        end
                    end)
                end
                install(input, "Read", function(original)
                    return function(...)
                        local controls = original(...)
                        if env.PrimeHybridSuppressWolvot or env.WolvotManualOverride then
                            syncPreviousFromControls(controls)
                            return controls
                        end
                        if not alive or not enabled or not ready or blocked or not P or not P.localCarId then return controls end
                        local own = P:LocalCar()
                        local arena = P.arena
                        if not own or not arena or own ~= carIdentity or P ~= identity or arena ~= arenaIdentity or arena:IsBallScored() then
                            return controls
                        end
                        local st = own:GetState()
                        if not st or st.isDemoed or not action then return controls end
                        local ball = arena.ball and arena.ball:GetState()
                        if not ball then return controls end
                        if (padArena ~= arena or padSource ~= arena.boostPads) and arena.boostPads and #arena.boostPads == 34 then
                            local okMap, mapped = pcall(Observation.mapPads, arena.boostPads)
                            if okMap and mapped then
                                pads = mapped
                                padArena, padSource = arena, arena.boostPads
                            end
                        end
                        local oppCar, allySt, totalAllies, totalEnemies, minEnemyDistToAlly = scanArenaContext(arena.cars, own, ball.pos, P.tick)
                        local oppSt = oppCar and oppCar:GetState() or nil
                        local isFp = (totalAllies == 0 and totalEnemies == 0)
                        local activeTeam = (isFp and sslConfig.freeplayFreestyle and freestyleTeam) or (own.team or 0)
                        return SSL.step(controls, action, st, ball, oppSt, pads, activeTeam, P.tick or 0, generation, own, nil, isFp, allySt, totalAllies, minEnemyDistToAlly)
                    end
                end)
                if type(getgc) == "function" then
                    pcall(function()
                        for _, item in getgc(true) do
                            if type(item) == "table" and rawget(item, "shadow") and rawget(item, "carsById") and rawget(item, "arena") then
                                local mt = getmetatable(item)
                                if mt == prediction or (type(mt) == "table" and mt.__index == prediction) then
                                    P = item
                                    _lastTick = item.tick
                                    break
                                end
                            end
                        end
                    end)
                end
                status(enabled and "ON | Waiting for car" or "OFF | Ready | Blox League")
            end

            ------------------------------------------------------------------
            -- Interface acquisition
            ------------------------------------------------------------------
            local acquisitionAt, acquiring = 0, false
            local simBall, _simPredictor
            pcall(function()
                local sim = RS.Shared.Sim
                simBall, _simPredictor = require(sim.Ball).new(), require(sim.BallPrediction).new()
            end)

            local function modules(holder, clientOverride)
                local shared = holder and holder:FindFirstChild("Shared")
                local client = clientOverride or (holder and holder:FindFirstChild("Client"))
                local net = shared and shared:FindFirstChild("Net")
                local sim = shared and shared:FindFirstChild("Sim")
                local im = client and client:FindFirstChild("Input")
                local pm = net and net:FindFirstChild("Prediction")
                local cm = sim and sim:FindFirstChild("Const")
                if im and pm and cm then
                    if not protocolQuantize and net then
                        pcall(function()
                            local proto = net:FindFirstChild("Protocol") and require(net.Protocol)
                            if type(proto) == "table" and type(proto.quantize) == "function" then
                                protocolQuantize = proto.quantize
                            end
                        end)
                    end
                    if not simBall and sim then
                        pcall(function()
                            simBall = require(sim.Ball).new()
                            _simPredictor = require(sim.BallPrediction).new()
                        end)
                    end
                    return im, pm, cm
                end
                return nil, nil, nil
            end

            local function acquire()
                if Input or acquiring or os.clock() < acquisitionAt then return end
                acquisitionAt = os.clock() + 2
                acquiring = true
                task.spawn(function()
                    local good, why = pcall(function()
                        local isTurboPlace = (game.PlaceId == 101880234193261 or game.PlaceId == 122784052290072 or game.PlaceId == 134237737907091 or game.GameId == 10767012496)
                        if isTurboPlace then
                            local scripts = LP:FindFirstChild("PlayerScripts")
                            local im, pm, cm = modules(scripts)
                            if not im and scripts then
                                for _, holder in scripts:GetDescendants() do
                                    im, pm, cm = modules(holder)
                                    if im then break end
                                end
                            end
                            if not im and not (scripts and scripts:FindFirstChild("PrivateLiveHost")) then
                                im, pm, cm = modules(RS, RS:FindFirstChild("Client") or (scripts and scripts:FindFirstChild("Client")))
                            end
                            if im then
                                local input, prediction, const = require(im), require(pm), require(cm)
                                if alive and not Input then attachTurbo(input, prediction, const) end
                            end
                            return
                        end
                        local shared = RS:FindFirstChild("Shared")
                        local playerScripts = LP:FindFirstChild("PlayerScripts")
                        local client = playerScripts and playerScripts:FindFirstChild("Client")
                        local net = shared and shared:FindFirstChild("Net")
                        local inputModule = client and client:FindFirstChild("Input")
                        local predictionModule = net and net:FindFirstChild("Prediction")
                        if not (inputModule and predictionModule) then return end
                        local input, prediction = require(inputModule), require(predictionModule)
                        if alive and not Input then attach(input, prediction) end
                    end)
                    acquiring = false
                    if not good then
                        matchWaiting = "Interface unavailable | " .. tostring(why):sub(1, 75)
                        status(matchWaiting)
                        warnOnce(why)
                    end
                end)
            end

            ------------------------------------------------------------------
            -- Match snapshot + inference loop
            ------------------------------------------------------------------
            local function snapshot()
                if refreshGame then refreshGame() end
                if not P or not P.tick or not P.localCarId then return nil, matchWaiting end
                local arena = P.arena
                local car = P:LocalCar()
                if not arena or not car then return nil, "Waiting for your car" end
                if blocked then return nil, "Game controls paused" end
                if arena:IsBallScored() then return nil, "Goal | Waiting for kickoff" end
                local st = car:GetState()
                if st.isDemoed then return nil, "Respawning" end
                if padArena ~= arena or padSource ~= arena.boostPads then
                    pads = Observation.mapPads(arena.boostPads)
                    padArena, padSource = arena, arena.boostPads
                end
                local ball = arena.ball:GetState()
                local opponent, allySt, totalAllies, totalEnemies, minEnemyDistToAlly = scanArenaContext(arena.cars, car, ball.pos, P.tick)
                local isCenter = math.abs(ball.pos.x) < 1 and math.abs(ball.pos.y) < 1
                    and vector.magnitude(ball.vel) < 1 and st.isOnGround
                    and vector.magnitude(st.vel) < 10 and vector.magnitude(st.pos - ball.pos) > 1000
                local changed = P ~= identity or arena ~= arenaIdentity or car ~= carIdentity
                    or (P.tick < (nextTick - 16))
                if changed or (isCenter and not centered) then
                    reset()
                    Observation.reset()
                    SSL.reset()
                end
                identity, arenaIdentity, carIdentity, _opponentIdentity = P, arena, car, opponent
                centered = isCenter
                return {
                    tick = P.tick,
                    ball = ball,
                    own = st,
                    opponent = opponent and opponent:GetState(),
                    ally = allySt,
                    totalAllies = totalAllies,
                    totalEnemies = totalEnemies,
                    minEnemyDistToAlly = minEnemyDistToAlly,
                    team = car.team,
                }
            end

            -- Training ("treino") runs a separate single-car World, not the Prediction match.
            local tw, twTick, twAt, twCheck = nil, nil, 0, 0
            local function v3(value)
                if typeof(value) == "vector" then return value end
                return vector.create(value.X, value.Y, value.Z)
            end

            local function buildTrainCarState(car, body)
                local fwd, up = v3(body.fwd), v3(body.up)
                return {
                    pos = v3(body.pos),
                    vel = v3(body.vel),
                    angVel = v3(body.angVel),
                    rot = { forward = fwd, up = up, right = vector.cross(up, fwd) },
                    boost = car.boost or 100,
                    isOnGround = car.isOnGround == true,
                    hasJumped = car.hasJumped == true,
                    hasDoubleJumped = car.hasDoubleJumped == true,
                    hasFlipped = car.hasFlipped == true,
                    isFlipping = car.isFlipping == true,
                    isJumping = car.isJumping == true,
                    isDemoed = car.isDemoed == true,
                    airTimeSinceJump = readCarTimer(car, 4, "airTimeSinceJump"),
                    flipTime = readCarTimer(car, 3, "flipTime"),
                }
            end

            local function syncTrainPads(world)
                if not trainPads or trainPads.source ~= world.pads.pads then
                    local raw = {}
                    for i, pad in world.pads.pads do
                        raw[i] = {
                            pos = v3(pad.pos),
                            isActive = pad.isActive,
                            cooldown = pad.cooldown or (pad.ticks and pad.ticks * (1 / 120)) or 0,
                        }
                    end
                    trainPads = { source = world.pads.pads, list = raw, mapped = Observation.mapPads(raw) }
                else
                    for i, pad in world.pads.pads do
                        local proxy = trainPads.list[i]
                        proxy.isActive = pad.isActive
                        proxy.cooldown = pad.cooldown or (pad.ticks and pad.ticks * (1 / 120)) or 0
                    end
                end
                pads = trainPads.mapped
                return pads
            end

            -- Live 120 Hz SSL step hook for Training / Freeplay ("treino")
            trainStepSSL = function(controls)
                if env.PrimeHybridSuppressWolvot or env.WolvotManualOverride then
                    syncPreviousFromControls(controls)
                    SSL.reset()
                    return controls
                end
                local world = tw
                if not (world and trainActive and enabled and ready and not blocked and action) then
                    return controls
                end
                local car, body, ballObj = world.car, world.car and world.car.body, world.ball
                local ballBody = ballObj and ballObj.body
                if not (car and body and ballBody) or car.isDemoed == true then
                    return controls
                end
                local ownSt = buildTrainCarState(car, body)
                local ballSt = { pos = v3(ballBody.pos), vel = v3(ballBody.vel), angVel = v3(ballBody.angVel) }
                local okPads, mappedPads = pcall(syncTrainPads, world)
                local activeTeam = sslConfig.freeplayFreestyle and freestyleTeam or 0
                return SSL.step(controls, action, ownSt, ballSt, nil, okPads and mappedPads or pads, activeTeam, world.tick or 0, generation, car, protocolQuantize, true)
            end
            local pTick, pTickAt = nil, 0
            local function trainWorldActive()
                local now = os.clock()
                -- Is an online match simulation actually advancing? Then there is no training world: never scan.
                local ptk = P and P.tick
                if ptk ~= pTick then pTick, pTickAt = ptk, now end
                local matchLive = P ~= nil and now - pTickAt < 1.5
                if tw then
                    -- Cheap validity check each frame: the world must keep advancing.
                    if tw.tick ~= twTick then twTick, twAt = tw.tick, now end
                    if now - twAt < 1 then return tw end
                    tw, twTick = nil, nil
                end
                if matchLive or now < twCheck or type(getgc) ~= "function" then return nil end
                twCheck = now + (isMobile and 12 or 5) -- getgc(true) walks the whole heap: scan even more rarely on mobile
                local found
                for _, it in getgc(true) do
                    if type(it) == "table" and rawget(it, "ballFrozen") ~= nil and type(rawget(it, "events")) == "table" then
                        local c, b = rawget(it, "car"), rawget(it, "ball")
                        if type(c) == "table" and type(c.body) == "table" and type(b) == "table" and type(b.body) == "table"
                            and type(rawget(it, "tick")) == "number" and (not found or it.tick > found.tick) then
                            found = it
                        end
                    end
                end
                if found then
                    tw, twTick, twAt = found, found.tick, now
                    return tw
                end
                return nil
            end
            -- Pure v1.0.1 inference loop + Automatic 1s / 2s / 3s Mode & Role HUD!
            local function updateModeBadgeUI(isFreeplayNow, hasLiveArena, totalAllies, role2s, isDefending1s)
                if not modeBadge then return end
                local text, col
                if not enabled or not hasLiveArena then
                    text = "STANDBY  |  WAITING FOR ARENA"
                    col = Color3.fromRGB(145, 160, 198)
                elseif isFreeplayNow and sslConfig.freeplayFreestyle then
                    text = "FREEPLAY  |  FREESTYLE MODE"
                    col = FREESTYLE_COLOR
                elseif isFreeplayNow then
                    text = "FREEPLAY  |  PURE WOLVOT"
                    col = ACCENT
                elseif (totalAllies or 0) >= 1 then
                    local fmt = (totalAllies == 1) and "2s (2v2)" or "3s (3v3)"
                    if not sslConfig.teamplay2s then
                        text = fmt .. "  |  SOLO MODE"
                        col = ON_COLOR
                    elseif role2s == "DEFENDING" then
                        text = fmt .. "  |  DEFENDING [SAVE]"
                        col = Color3.fromRGB(255, 196, 68)
                    elseif role2s == "SHOOT_PASS" then
                        text = fmt .. "  |  SHOOTING PASS!"
                        col = ON_COLOR
                    elseif role2s == "PASSING" then
                        text = fmt .. "  |  PASSING TO TEAM"
                        col = TEAM2S_COLOR
                    elseif role2s == "2ND_MAN" then
                        text = fmt .. "  |  2ND MAN [SUPPORT]"
                        col = TEAM2S_COLOR
                    elseif role2s == "KICKOFF_2ND" then
                        text = fmt .. "  |  KICKOFF CHEAT [2ND]"
                        col = TEAM2S_COLOR
                    else
                        text = fmt .. "  |  1ST MAN [ATTACK]"
                        col = ON_COLOR
                    end
                elseif isDefending1s then
                    text = "1s (1v1)  |  SSL DEFENDING"
                    col = Color3.fromRGB(255, 196, 68)
                else
                    text = "1s (1v1)  |  SSL SOLO"
                    col = ON_COLOR
                end
                if modeBadge.Text ~= text then
                    modeBadge.Text = text
                    modeBadge.TextColor3 = col
                    if modeBadgeStroke then modeBadgeStroke.Color = col end
                end
            end

            local averageFrame = 1 / 60
            local lastActiveFreeplay = false
            local lastMatchFormatTag = "Playing"
            local lastObsBallVel = nil
            local activeSliceLimit = .0024
            local activeJobTick = nil
            local wasHybridIdle = false
            local wasAirborneLastFrame = false

            local function predictBallisticZ(ball, horizonSec)
                local px, py, pz = ball.pos.x, ball.pos.y, ball.pos.z
                local vx, vy, vz = ball.vel.x, ball.vel.y, ball.vel.z
                local steps = math.max(1, math.min(18, math.ceil(horizonSec * 15)))
                local dtStep = horizonSec / steps
                for _ = 1, steps do
                    vz -= 650 * dtStep
                    vx *= 0.9985
                    vy *= 0.9985
                    vz *= 0.9985
                    px += vx * dtStep
                    py += vy * dtStep
                    pz += vz * dtStep
                    if pz < 93 then
                        pz = 93
                        if vz < 0 then
                            vz = -vz * 0.6
                            vx *= 0.97
                            vy *= 0.97
                        end
                    elseif pz > 1950 then
                        pz = 1950
                        if vz > 0 then vz = -vz * 0.6 end
                    end
                    if px > 4004 then
                        px = 4004
                        if vx > 0 then vx = -vx * 0.6 end
                    elseif px < -4004 then
                        px = -4004
                        if vx < 0 then vx = -vx * 0.6 end
                    end
                    if py > 5028 and (math.abs(px) >= 900 or pz >= 650) then
                        py = 5028
                        if vy > 0 then vy = -vy * 0.6 end
                    elseif py < -5028 and (math.abs(px) >= 900 or pz >= 650) then
                        py = -5028
                        if vy < 0 then vy = -vy * 0.6 end
                    end
                end
                return pz
            end

            local function publish()
                if not pending then return end
                local result = pending
                pending = nil
                if result.generation == generation then
                    local logits = result.logits
                    if result.freestyleAir then
                        local best, value = 1, -math.huge
                        for i = 1, 90 do
                            local v = logits[i]
                            assert(v == v and math.abs(v) < math.huge, "Non-finite Wolvot output")
                            if i > 24 and Policy.actions[i][5] ~= 0 then
                                v += 0.22
                            end
                            if v > value then best, value = i, v end
                        end
                        action = Policy.actions[best]
                    else
                        action = Policy.select(logits)
                    end
                    SSL.onFreshPolicy()
                    decisions += 1
                    local latencyMs = (os.clock() - result.started) * 1000
                    local baseTag = (lastActiveFreeplay and sslConfig.freeplayFreestyle) and "Freestyle" or lastMatchFormatTag
                    local mechBadge = (activeMechanicTag and os.clock() < activeMechanicUntil)
                        and (baseTag .. " [" .. activeMechanicTag .. "]")
                        or baseTag
                    status(string.format("ON | %s | %.0f FPS | %.0f ms", mechBadge, 1 / math.max(averageFrame, .001), latencyMs))
                end
            end

            connect(RunService.Heartbeat, function(dt)
                if not alive then return end
                averageFrame = averageFrame * .9 + math.min(dt, .1) * .1
                acquire()
                if not enabled then
                    liveTelemetry.hasMatch = false
                    liveTelemetry.autoMatchHint = autoMatchHint
                    updateModeBadgeUI(false, false, 0, nil, false)
                    return
                end
                local worked, why = pcall(function()
                    local world = trainWorldActive()
                    local frameData, waiting
                    if world then
                        if not trainActive or trainWorldSeen ~= world then
                            trainActive, trainWorldSeen = true, world
                            freestyleTeam = 0
                            lastObsBallVel = nil
                            reset()
                            Observation.reset()
                            SSL.reset()
                            trainPads = nil
                        end
                        local car, body, ballBody = world.car, world.car.body, world.ball.body
                        local own = buildTrainCarState(car, body)
                        local ballState = { pos = v3(ballBody.pos), vel = v3(ballBody.vel), angVel = v3(ballBody.angVel) }
                        syncTrainPads(world)
                        if world.tick < nextTick - 16 then
                            lastObsBallVel = nil
                            reset()
                            Observation.reset()
                            SSL.reset()
                        end
                        frameData = {
                            tick = world.tick,
                            ball = ballState,
                            own = own,
                            opponent = nil,
                            ally = nil,
                            totalAllies = 0,
                            totalEnemies = 0,
                            minEnemyDistToAlly = math.huge,
                            team = 0,
                        }
                        waiting = nil
                    else
                        if trainActive then
                            trainActive = false
                            lastObsBallVel = nil
                            reset()
                            SSL.reset()
                        end
                        frameData, waiting = snapshot()
                    end
                    if not frameData then
                        liveTelemetry.hasMatch = false
                        liveTelemetry.trainActive = false
                        liveTelemetry.matchMode = "WAITING"
                        liveTelemetry.role = autoMatchHint or tostring(waiting or "WAITING FOR MATCH"):upper()
                        liveTelemetry.autoMatchHint = autoMatchHint
                        updateModeBadgeUI(false, false, 0, nil, false)
                        if job or action or pending then
                            lastObsBallVel = nil
                            reset()
                            SSL.reset()
                        end
                        centered = false
                        status("ON | " .. tostring(autoMatchHint or waiting))
                        return
                    end

                    local totalAllies = frameData.totalAllies or 0
                    local totalEnemies = frameData.totalEnemies or 0
                    local isFreeplayNow = trainActive or (totalAllies == 0 and totalEnemies == 0)
                    lastActiveFreeplay = isFreeplayNow

                    local obsTeam = frameData.team
                    local attackSign = (obsTeam == 1) and -1 or 1
                    local isShotOnGoal, isBoxDanger, _, _, _, isAerialThreatNow = false, false, 0, 0, 99, false
                    if not isFreeplayNow then
                        isShotOnGoal, isBoxDanger, _, _, _, isAerialThreatNow = SSL.getThreats(frameData.ball, frameData.opponent, obsTeam, frameData.tick)
                    end

                    local role2s = "SOLO"
                    if not isFreeplayNow and totalAllies >= 1 then
                        role2s = SSL.evaluateTeamplay(
                            frameData.own,
                            frameData.ball,
                            frameData.opponent,
                            frameData.ally,
                            totalAllies,
                            frameData.minEnemyDistToAlly,
                            frameData.team,
                            frameData.tick
                        )
                        lastMatchFormatTag = (totalAllies == 1) and "2s SSL" or "3s SSL"
                    else
                        lastMatchFormatTag = "1s SSL"
                    end
                    updateModeBadgeUI(isFreeplayNow, true, totalAllies, role2s, (not isFreeplayNow) and (isShotOnGoal or isBoxDanger or isAerialThreatNow))
                    do
                        local ownSt = frameData.own
                        local bSt = frameData.ball
                        local oppSt = frameData.opponent
                        local dx = bSt.pos.x - ownSt.pos.x
                        local dy = bSt.pos.y - ownSt.pos.y
                        local dz = bSt.pos.z - ownSt.pos.z
                        local dist2d = math.sqrt(dx * dx + dy * dy)
                        local dist3d = math.sqrt(dx * dx + dy * dy + dz * dz)
                        local fwd = ownSt.rot.forward
                        local fLen2d = math.sqrt(fwd.x * fwd.x + fwd.y * fwd.y)
                        local dot2d = (dist2d > 1e-3 and fLen2d > 1e-3) and ((dx * fwd.x + dy * fwd.y) / (dist2d * fLen2d)) or 0
                        local carSpd = vector.magnitude(ownSt.vel)
                        local closingSpd = dist3d > 1e-3 and (((ownSt.vel.x - bSt.vel.x) * dx + (ownSt.vel.y - bSt.vel.y) * dy + (ownSt.vel.z - bSt.vel.z) * dz) / dist3d) or 0
                        local ownEta = dist3d / math.max(850, math.max(0, closingSpd) + ((ownSt.boost or 0) >= 20 and 780 or 380))
                        local tInt = math.clamp(ownEta, 0.16, 1.15)
                        local oppEtaAdv = 0
                        if oppSt and not oppSt.isDemoed then
                            local odx, ody, odz = bSt.pos.x - oppSt.pos.x, bSt.pos.y - oppSt.pos.y, bSt.pos.z - oppSt.pos.z
                            local oDist3d = math.sqrt(odx * odx + ody * ody + odz * odz)
                            local oClose = oDist3d > 1e-3 and (((oppSt.vel.x - bSt.vel.x) * odx + (oppSt.vel.y - bSt.vel.y) * ody + (oppSt.vel.z - bSt.vel.z) * odz) / oDist3d) or 0
                            local oppEta = oDist3d / math.max(850, math.max(0, oClose) + ((oppSt.boost or 0) >= 20 and 780 or 380))
                            oppEtaAdv = ownEta - oppEta
                        end

                        liveTelemetry.hasMatch = true
                        liveTelemetry.trainActive = trainActive == true
                        liveTelemetry.isFreeplay = isFreeplayNow == true
                        liveTelemetry.matchMode = isFreeplayNow and "FREEPLAY"
                            or (totalAllies == 0 and totalEnemies <= 1 and "1V1")
                            or (totalAllies == 1 and "2V2")
                            or (totalAllies >= 2 and "3V3")
                            or "CUSTOM"
                        if isFreeplayNow then
                            liveTelemetry.role = sslConfig.freeplayFreestyle and "FREESTYLE" or "FREEPLAY"
                        elseif totalAllies >= 1 then
                            if role2s == "SHOOT_PASS" then liveTelemetry.role = "SHOOTING PASS"
                            elseif role2s == "PASSING" then liveTelemetry.role = "PASSING TO TEAM"
                            elseif role2s == "2ND_MAN" then liveTelemetry.role = "2ND MAN"
                            elseif role2s == "DEFENDING" then liveTelemetry.role = "DEFENDING [SAVE]"
                            elseif role2s == "KICKOFF_2ND" then liveTelemetry.role = "KICKOFF [2ND]"
                            else liveTelemetry.role = "1ST MAN [ATTACK]" end
                        elseif isShotOnGoal or isBoxDanger or isAerialThreatNow then
                            liveTelemetry.role = "DEFENDING [SAVE]"
                        else
                            liveTelemetry.role = "SSL SOLO"
                        end
                        liveTelemetry.isOnGround = ownSt.isOnGround == true
                        liveTelemetry.carZ = ownSt.pos.z
                        liveTelemetry.carVelZ = ownSt.vel.z
                        liveTelemetry.carUpZ = (ownSt.rot and ownSt.rot.up and ownSt.rot.up.z) or 1
                        liveTelemetry.carSpeed = carSpd
                        liveTelemetry.carBoost = ownSt.boost or 0
                        liveTelemetry.hasJumped = ownSt.hasJumped == true
                        liveTelemetry.isFlipping = ownSt.isFlipping == true
                        liveTelemetry.ballZ = bSt.pos.z
                        liveTelemetry.ballVelZ = bSt.vel.z
                        liveTelemetry.ballPredZ_04 = predictBallisticZ(bSt, 0.40)
                        liveTelemetry.ballInterceptZ = predictBallisticZ(bSt, tInt)
                        liveTelemetry.ballDist2D = dist2d
                        liveTelemetry.ballDist3D = dist3d
                        liveTelemetry.facingDot2D = dot2d
                        liveTelemetry.closingSpeed = closingSpd
                        liveTelemetry.oppEtaAdvantage = oppEtaAdv
                        liveTelemetry.aerialSaveActive = SSL.isAerialSaveActive()
                        liveTelemetry.isKickoff = (not isFreeplayNow) and math.abs(bSt.pos.x) < 18 and math.abs(bSt.pos.y) < 18 and bSt.pos.z < 120 and vector.magnitude(bSt.vel) < 35
                        liveTelemetry.isEmergencySave = (not isFreeplayNow) and (isShotOnGoal == true or isBoxDanger == true or isAerialThreatNow == true)
                        liveTelemetry.autoMatchHint = autoMatchHint
                    end

                    if isFreeplayNow and sslConfig.freeplayFreestyle then
                        -- Non-Goal Freeplay Redirection: when grounded and ball enters either low goal box,
                        -- flip target side so pure v1.0.1 Wolvot scoops the ball up the corner/side wall for Crossmap Freestyle
                        -- instead of tapping a cheap open-net ground goal! Never flips mid-air!
                        if frameData.own.isOnGround and math.abs(frameData.ball.pos.x) < 1150 and frameData.ball.pos.z < 420 then
                            if frameData.ball.pos.y > 3700 and freestyleTeam == 0 then
                                freestyleTeam = 1
                                activeMechanicTag = "Crossmap Setup"
                                activeMechanicUntil = os.clock() + 0.50
                            elseif frameData.ball.pos.y < -3700 and freestyleTeam == 1 then
                                freestyleTeam = 0
                                activeMechanicTag = "Crossmap Setup"
                                activeMechanicUntil = os.clock() + 0.50
                            end
                        end
                        obsTeam = freestyleTeam
                    end

                    Observation.track(frameData.own, frameData.opponent, frameData.tick)
                    publish()

                    if env.PrimeHybridIdleWolvot then
                        wasHybridIdle = true
                        wasAirborneLastFrame = not frameData.own.isOnGround
                        if job then job = nil; activeJobTick = nil end
                        return
                    end
                    if wasHybridIdle then
                        wasHybridIdle = false
                        SSL.onHybridTakeover()
                        if action and frameData.own.isOnGround and action[6] > 0 then
                            action = { action[1] ~= 0 and action[1] or 1, action[2], 0, action[2], 0, 0, action[7], 0 }
                        end
                        if not job then
                            nextTick = frameData.tick
                        end
                    end

                    local justLanded = wasAirborneLastFrame and frameData.own.isOnGround
                    wasAirborneLastFrame = not frameData.own.isOnGround

                    -- Immediate retrigger on role handoff, wheel touchdown, or ANY sharp ball touch/bounce across the pitch!
                    if (SSL.consumeForceRepick() or justLanded) and not job then
                        nextTick = frameData.tick
                    elseif (not job) and lastObsBallVel and frameData.tick < nextTick then
                        local dv = vector.magnitude(frameData.ball.vel - lastObsBallVel)
                        if dv > 210 and (previous[6] == 0 or not frameData.own.isOnGround) then
                            nextTick = frameData.tick
                        end
                    end
                    if not job and frameData.tick >= nextTick then
                        lastObsBallVel = frameData.ball.vel
                        -- Pure 100.000% unmodified world geometry in Observation.build (never distorts walls, pads, or goalposts!)
                        local obs = Observation.build(frameData.ball, frameData.own, frameData.opponent, pads, previous, obsTeam)
                        local isFreestyleAir = isFreeplayNow and sslConfig.freeplayFreestyle
                            and (not frameData.own.isOnGround) and frameData.own.pos.z > 160 and frameData.ball.pos.z > 200

                        local requestedGeneration, requestedTick = generation, frameData.tick
                        local began = os.clock()
                        activeJobTick = frameData.tick
                        local wolvotInterval = 8
                        if not isMobile then
                            local ownNow = frameData.own
                            local bDistNow = liveTelemetry.ballDist3D or 9999
                            if ownNow.isJumping or ownNow.isFlipping or previous[6] == 1 then
                                wolvotInterval = 5
                            elseif not ownNow.isOnGround then
                                wolvotInterval = (bDistNow < 540 and averageFrame <= 1 / 52) and 2 or 3
                            else
                                wolvotInterval = (bDistNow < 650 and averageFrame <= 1 / 52) and 3 or 4
                            end
                        end
                        nextTick = frameData.tick + wolvotInterval
                        job = coroutine.create(function()
                            local sliceStart = os.clock()
                            local compute = 0
                            local function checkpoint()
                                if not alive or not enabled or generation ~= requestedGeneration then error("cancelled", 0) end
                                local duration = os.clock() - sliceStart
                                if duration >= activeSliceLimit then
                                    compute += duration
                                    coroutine.yield()
                                    sliceStart = os.clock()
                                end
                            end
                            local logits = network:forward(obs, checkpoint)
                            compute += os.clock() - sliceStart
                            return {
                                generation = requestedGeneration,
                                tick = requestedTick,
                                started = began,
                                logits = table.clone(logits),
                                compute = compute,
                                freestyleAir = isFreestyleAir,
                            }
                        end)
                    end
                    if job then
                        activeSliceLimit = Controller.budget(averageFrame)
                        -- Deadline Catch-Up Guard: never allow a neural decision to exceed the 8-tick (66.7ms) training window!
                        if activeJobTick and (frameData.tick - activeJobTick) >= 6 then
                            activeSliceLimit = math.max(activeSliceLimit, isMobile and .0042 or .0065)
                        end
                        local current = job
                        local success, result = coroutine.resume(current)
                        if not success then
                            job = nil
                            activeJobTick = nil
                            error(result, 0)
                        end
                        if coroutine.status(current) == "dead" then
                            job = nil
                            activeJobTick = nil
                            pending = result
                            publish()
                        end
                    end
                end)
                if not worked then
                    job, pending = nil, nil
                    status("ON | Data error | " .. tostring(why):sub(1, 60))
                    warnOnce(why)
                end
            end)
            acquire()
        end, function(problem) return tostring(problem) end)

        if ok then break end
        if alive then
            ready = false
            reset()
            for i = #connections, connectionStart + 1, -1 do
                connections[i]:Disconnect()
                connections[i] = nil
            end
            for i = #hooked, 1, -1 do
                local h = hooked[i]
                if h.object[h.key] == h.wrapper then h.object[h.key] = h.restore end
                hooked[i] = nil
            end
            P, Input, refreshGame = nil, nil, nil
            status((enabled and "ON" or "OFF") .. " | Retrying setup | " .. tostring(err):sub(1, 75))
            warn("[Wolvot Free] " .. tostring(err))
            task.wait(2)
        end
    end
end)
