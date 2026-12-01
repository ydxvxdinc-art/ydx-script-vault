--!native
--!optimize 2
-- Wolvot Free local Luau policy. Blox League and Turbo Soccer adapters.
-- [YDX Execution Telemetry - Non-Duplicating when loaded via Universal Loader]
do
    local env = (type(getgenv) == "function" and getgenv()) or _G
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
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local env = type(getgenv) == "function" and getgenv() or _G

if type(env.ExperimentalBotUnload) == "function" then pcall(env.ExperimentalBotUnload) end
if type(env.WolvotFreeUnload) == "function" then pcall(env.WolvotFreeUnload) end

local alive, enabled, ready = true, true, true
local connections = {}
local sslConfig = {
    freeplayFreestyle = true,
    airMechanics = true,
    bumpsEnabled = true,
    boostPathing = true,
    minimized = false,
}

----------------------------------------------------------------------
-- UI (v3.0 SSL Modern HUD)
----------------------------------------------------------------------
local ACCENT = Color3.fromRGB(88, 130, 255)
local ON_COLOR = Color3.fromRGB(52, 190, 120)
local OFF_COLOR = Color3.fromRGB(48, 52, 70)
local FREESTYLE_COLOR = Color3.fromRGB(168, 95, 255)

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

local PANEL_W, PANEL_H = 296, 266

local shadow = Instance.new("Frame")
shadow.Name = "Shadow"
shadow.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
shadow.Position = UDim2.new(0, 20, .24, 5)
shadow.BackgroundColor3 = Color3.new(0, 0, 0)
shadow.BackgroundTransparency = .55
shadow.BorderSizePixel = 0
shadow.ZIndex = 1
shadow.Parent = gui
corner(shadow, 14)

local frame = Instance.new("Frame")
frame.Name = "Panel"
frame.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
frame.AnchorPoint = Vector2.zero
frame.Position = UDim2.new(0, 20, .24, 0)
frame.BackgroundColor3 = Color3.fromRGB(16, 18, 28)
frame.BorderSizePixel = 0
frame.Active = true
frame.ClipsDescendants = true
frame.ZIndex = 2
frame.Parent = gui
corner(frame, 14)
strokeOf(frame, ACCENT, 1.3, .45)

local frameGradient = Instance.new("UIGradient")
frameGradient.Color = ColorSequence.new(Color3.fromRGB(32, 36, 54), Color3.fromRGB(14, 16, 25))
frameGradient.Rotation = 90
frameGradient.Parent = frame

local header = Instance.new("TextLabel")
header.Name = "DragHandle"
header.Size = UDim2.new(1, 0, 0, 36)
header.BackgroundTransparency = 1
header.Text = "WOLVOT  SSL"
header.Font = Enum.Font.GothamBlack
header.TextColor3 = Color3.fromRGB(238, 242, 255)
header.TextSize = 14
header.TextXAlignment = Enum.TextXAlignment.Left
header.Active = true
header.Parent = frame

local headerPadding = Instance.new("UIPadding")
headerPadding.PaddingLeft = UDim.new(0, 28)
headerPadding.PaddingRight = UDim.new(0, 38)
headerPadding.Parent = header

local dot = Instance.new("Frame")
dot.Size = UDim2.fromOffset(8, 8)
dot.Position = UDim2.fromOffset(13, 14)
dot.BackgroundColor3 = enabled and ON_COLOR or ACCENT
dot.BorderSizePixel = 0
dot.Parent = frame
corner(dot, 4)

local version = Instance.new("TextLabel")
version.Size = UDim2.new(1, -40, 0, 36)
version.BackgroundTransparency = 1
version.Text = "v3.0 SSL  |  C preset"
version.Font = Enum.Font.Gotham
version.TextSize = 10
version.TextColor3 = Color3.fromRGB(130, 142, 175)
version.TextXAlignment = Enum.TextXAlignment.Right
version.Parent = frame

local minBtn = Instance.new("TextButton")
minBtn.Name = "MinBtn"
minBtn.Size = UDim2.fromOffset(22, 22)
minBtn.Position = UDim2.new(1, -30, 0, 7)
minBtn.BackgroundColor3 = Color3.fromRGB(32, 36, 52)
minBtn.Text = "-"
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.TextColor3 = Color3.fromRGB(200, 210, 235)
minBtn.BorderSizePixel = 0
minBtn.ZIndex = 4
minBtn.Parent = frame
corner(minBtn, 6)

local divider = Instance.new("Frame")
divider.Size = UDim2.new(1, -24, 0, 1)
divider.Position = UDim2.fromOffset(12, 36)
divider.BackgroundColor3 = ACCENT
divider.BackgroundTransparency = .75
divider.BorderSizePixel = 0
divider.Parent = frame

local toggle = Instance.new("TextButton")
toggle.Name = "Toggle"
toggle.Size = UDim2.new(1, -78, 0, 36)
toggle.Position = UDim2.fromOffset(12, 44)
toggle.BackgroundColor3 = enabled and ON_COLOR or OFF_COLOR
toggle.Text = enabled and "BOT ON" or "BOT OFF"
toggle.Font = Enum.Font.GothamBold
toggle.TextSize = 14
toggle.TextColor3 = Color3.fromRGB(244, 247, 255)
toggle.BorderSizePixel = 0
toggle.Parent = frame
corner(toggle, 9)
strokeOf(toggle, ACCENT, 1, .75)

local bindBtn = Instance.new("TextButton")
bindBtn.Name = "Bind"
bindBtn.Size = UDim2.fromOffset(48, 36)
bindBtn.Position = UDim2.new(1, -60, 0, 44)
bindBtn.BackgroundColor3 = Color3.fromRGB(34, 38, 54)
bindBtn.Text = "F"
bindBtn.Font = Enum.Font.GothamBold
bindBtn.TextScaled = true
bindBtn.TextColor3 = Color3.fromRGB(216, 224, 246)
bindBtn.BorderSizePixel = 0
bindBtn.Parent = frame
corner(bindBtn, 9)
local bindStroke = strokeOf(bindBtn, ACCENT, 1, .7)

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
skinBtn.Position = UDim2.fromOffset(12, 86)
skinBtn.BackgroundColor3 = Color3.fromRGB(44, 38, 68)
skinBtn.Text = "SKIN: GARAGE UNLOCKED >"
skinBtn.Font = Enum.Font.GothamBold
skinBtn.TextSize = 11
skinBtn.TextColor3 = Color3.fromRGB(255, 215, 95)
skinBtn.BorderSizePixel = 0
skinBtn.ZIndex = 3
skinBtn.Parent = frame
corner(skinBtn, 8)
local skinBtnStroke = strokeOf(skinBtn, Color3.fromRGB(255, 200, 70), 1, .45)

local function makeFeatureChip(name, labelText, xPos, yPos, initial, onToggle)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.fromOffset(132, 28)
    btn.Position = UDim2.fromOffset(xPos, yPos)
    btn.BackgroundColor3 = initial and Color3.fromRGB(34, 62, 54) or Color3.fromRGB(30, 33, 48)
    btn.Text = (initial and "[ON] " or "[OFF] ") .. labelText
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 10
    btn.TextColor3 = initial and Color3.fromRGB(165, 250, 205) or Color3.fromRGB(145, 155, 182)
    btn.BorderSizePixel = 0
    btn.ZIndex = 3
    btn.Parent = frame
    corner(btn, 7)
    local st = strokeOf(btn, initial and ON_COLOR or ACCENT, 1, initial and .45 or .75)
    btn.MouseButton1Click:Connect(function()
        local nxt = not initial
        initial = nxt
        btn.BackgroundColor3 = nxt and Color3.fromRGB(34, 62, 54) or Color3.fromRGB(30, 33, 48)
        btn.Text = (nxt and "[ON] " or "[OFF] ") .. labelText
        btn.TextColor3 = nxt and Color3.fromRGB(165, 250, 205) or Color3.fromRGB(145, 155, 182)
        st.Color = nxt and ON_COLOR or ACCENT
        st.Transparency = nxt and .45 or .75
        onToggle(nxt)
    end)
    return btn
end

makeFeatureChip("ChipFreestyle", "Freeplay Freestyle", 12, 124, sslConfig.freeplayFreestyle, function(v)
    sslConfig.freeplayFreestyle = v
end)
makeFeatureChip("ChipAir", "Air Drag / Reset", 152, 124, sslConfig.airMechanics, function(v)
    sslConfig.airMechanics = v
end)
makeFeatureChip("ChipBump", "Bumps & Demos", 12, 158, sslConfig.bumpsEnabled, function(v)
    sslConfig.bumpsEnabled = v
end)
makeFeatureChip("ChipBoost", "Boost Pathing", 152, 158, sslConfig.boostPathing, function(v)
    sslConfig.boostPathing = v
end)

local modeBadge = Instance.new("TextLabel")
modeBadge.Name = "ModeBadge"
modeBadge.Size = UDim2.new(1, -24, 0, 20)
modeBadge.Position = UDim2.fromOffset(12, 194)
modeBadge.BackgroundColor3 = Color3.fromRGB(26, 30, 44)
modeBadge.Text = "MODE: STANDBY"
modeBadge.Font = Enum.Font.GothamBold
modeBadge.TextSize = 10
modeBadge.TextColor3 = Color3.fromRGB(155, 175, 225)
modeBadge.BorderSizePixel = 0
modeBadge.Parent = frame
corner(modeBadge, 6)

local label = Instance.new("TextLabel")
label.Name = "Status"
label.Size = UDim2.new(1, -24, 0, 42)
label.Position = UDim2.fromOffset(12, 218)
label.Text = "Loading model..."
label.TextColor3 = Color3.fromRGB(150, 162, 195)
label.Font = Enum.Font.Gotham
label.TextSize = 11
label.TextWrapped = true
label.TextXAlignment = Enum.TextXAlignment.Left
label.TextYAlignment = Enum.TextYAlignment.Top
label.BackgroundTransparency = 1
label.Parent = frame

-- Visual polish: gradients, hover/press feedback, intro animation, live status colors.
local TweenService = game:GetService("TweenService")
local function tween(obj, props, t)
    TweenService:Create(obj, TweenInfo.new(t or .18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

minBtn.MouseButton1Click:Connect(function()
    sslConfig.minimized = not sslConfig.minimized
    local targetH = sslConfig.minimized and 38 or PANEL_H
    minBtn.Text = sslConfig.minimized and "+" or "-"
    tween(frame, { Size = UDim2.fromOffset(PANEL_W, targetH) }, .18)
    tween(shadow, { Size = UDim2.fromOffset(PANEL_W, targetH) }, .18)
end)

local toggleGrad = Instance.new("UIGradient")
toggleGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 205))
toggleGrad.Rotation = 90
toggleGrad.Parent = toggle

local bindGrad = toggleGrad:Clone()
bindGrad.Parent = bindBtn

local skinGrad = toggleGrad:Clone()
skinGrad.Parent = skinBtn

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
hoverable(toggle, toggleScale)
hoverable(bindBtn, bindScale)
hoverable(skinBtn, skinScale)

local statusPill = Instance.new("Frame")
statusPill.Name = "StatusBar"
statusPill.Size = UDim2.new(1, -24, 0, 34)
statusPill.Position = UDim2.fromOffset(12, 134)
statusPill.BackgroundColor3 = Color3.fromRGB(30, 34, 50)
statusPill.BackgroundTransparency = 0
statusPill.ZIndex = 3
statusPill.BorderSizePixel = 0
statusPill.Parent = frame
corner(statusPill, 8)
strokeOf(statusPill, ACCENT, 1, .85)
label.Parent = statusPill
label.Position = UDim2.fromOffset(10, 0)
label.Size = UDim2.new(1, -20, 1, 0)
label.TextYAlignment = Enum.TextYAlignment.Center
label.TextSize = 12
label.ZIndex = 4
label.TextTruncate = Enum.TextTruncate.AtEnd
label.TextWrapped = false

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

local skinPanelGrad = Instance.new("UIGradient")
skinPanelGrad.Color = ColorSequence.new(Color3.fromRGB(34, 38, 56), Color3.fromRGB(16, 18, 27))
skinPanelGrad.Rotation = 90
skinPanelGrad.Parent = skinPanel

local skinTitle = Instance.new("TextLabel")
skinTitle.Size = UDim2.new(1, -20, 0, 28)
skinTitle.Position = UDim2.fromOffset(12, 4)
skinTitle.BackgroundTransparency = 1
skinTitle.Text = "VISUAL SKIN CHANGER (L/R CLICK)"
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
-- Panel dragging
----------------------------------------------------------------------
local panelX, panelY, goalX, goalY, lastStep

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
local identity, arenaIdentity, carIdentity, opponentIdentity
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
    status(enabled and "ON | Waiting for live match" or "OFF | Ready")
end

connect(toggle.Activated, flipToggle)
connect(bindBtn.Activated, function() setBinding(true) end)

----------------------------------------------------------------------
-- Skin Changer & Native Garage Unlocker Logic
----------------------------------------------------------------------
local cyclePresetByKey
;(function()
    local ItemsMod, LoadoutMod, MatchViewMod, ProgressMod, InventoryMod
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
    local inRebuildCarHook = false
    local lastGcScanAt = -999
    local TeamPaintModCache = nil
    local GarageMod = nil
    local ArtMod = nil
    local CarModelMod = nil
    local SettingsMod = nil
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

    local function isCarArtLoaded(itemObj)
        if type(itemObj) ~= "table" then return false end
        if itemObj.disabled == true or itemObj.retired == true or itemObj.held == true or itemObj.hold == true or itemObj.gone == true then
            return false
        end
        local id = itemObj.id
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
        if ArtMod and type(ArtMod.folder) == "function" then
            local ok, f = pcall(ArtMod.folder, "Cars", artName)
            if ok then
                return typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
            end
        end
        local rsArt = RS:FindFirstChild("Art")
        local carsFolder = rsArt and rsArt:FindFirstChild("Cars")
        if carsFolder then
            local f = carsFolder:FindFirstChild(artName)
            return typeof(f) == "Instance" and f:FindFirstChildWhichIsA("MeshPart", true) ~= nil
        end
        return true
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
            if inventoryModule then InventoryMod = require(inventoryModule) end
            if garageModule then GarageMod = require(garageModule) end
            if artModule then ArtMod = require(artModule) end
            if carModelModule then CarModelMod = require(carModelModule) end
            if settingsModule then SettingsMod = require(settingsModule) end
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
                local UnitsMod = client:FindFirstChild("Units") and require(client.Units) or nil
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
                        local camPos = not cam and Vector3.new(0, 0, 0) or cam.CFrame.Position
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
                        local okC, errC = pcall(MatchViewMod._paintCovers, p134)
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
        syncIndicesFromCurrentLoadout()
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
        connect(btn.MouseButton1Click, function() stepFn(1) end)
        connect(btn.MouseButton2Click, function() stepFn(-1) end)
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
        skinPanel.Visible = not skinPanel.Visible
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
            task.wait(1.6)
            if not alive then break end
            pollPeersOnce()
            if os.clock() - lastSendTime > 20 then
                broadcastMyState(true)
            end
        end
    end)
end)()

connect(UIS.InputBegan, function(input, gpe)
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
                            if row % 16 == 0 and checkpoint then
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

                local vdot = vector.dot
                function Policy:forward(observation, checkpoint)
                    assert(#observation == 109, "Expected 109 observations")
                    local x = observation
                    for _, layer in self.layers do
                        local packed, weights, groups, outputs, b, y = layer.packed, layer.w, layer.groups, layer.outputs, layer.b, layer.x
                        local inputs = layer.inputs
                        for j = 1, groups do
                            local col = (j - 1) * 3
                            packed[j] = create(
                                x[col + 1],
                                col + 2 <= inputs and x[col + 2] or 0,
                                col + 3 <= inputs and x[col + 3] or 0
                            )
                        end
                        local limit8 = groups - (groups % 8)
                        for row = 0, outputs - 1 do
                            local base = row * groups
                            local s0, s1 = 0, 0
                            local j = 1
                            while j <= limit8 do
                                local idx = base + j
                                s0 += vdot(weights[idx], packed[j])
                                    + vdot(weights[idx + 1], packed[j + 1])
                                    + vdot(weights[idx + 2], packed[j + 2])
                                    + vdot(weights[idx + 3], packed[j + 3])
                                s1 += vdot(weights[idx + 4], packed[j + 4])
                                    + vdot(weights[idx + 5], packed[j + 5])
                                    + vdot(weights[idx + 6], packed[j + 6])
                                    + vdot(weights[idx + 7], packed[j + 7])
                                j += 8
                            end
                            while j <= groups do
                                s0 += vdot(weights[base + j], packed[j])
                                j += 1
                            end
                            y[row + 1] = s0 + s1 + b[row + 1]
                            if row % 128 == 127 and checkpoint then checkpoint() end
                        end
                        if layer.g then
                            local g, n = layer.g, layer.n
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
                -- Fast native slice budget so 9-layer forward completes in 1-2 frames (~10 ms) without FPS drops.
                local Controller = {}
                function Controller.budget(dt)
                    if dt <= 1 / 55 then return math.clamp(dt * .58, .0055, .011) end
                    return math.clamp(dt * .38, .007, .012)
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

                function Observation.reset()
                    air = { 0, 0 }
                    lastObsTick = nil
                end

                function Observation.track(own, opponent, tick)
                    local elapsed = lastObsTick and math.max(0, tick - lastObsTick) or 0
                    if lastObsTick and tick < lastObsTick then air = { 0, 0 } end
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
                    o[#o + 1] = (not (st.hasDoubleJumped or st.hasFlipped) or not st.hasJumped) and 1 or 0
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
            -- 120 Hz Zero-Misflip SSL Physics, Boost-Pad & Mechanical Controller (v2.1)
            ------------------------------------------------------------------
            local SSL = (function()
                local SSL = {}
                local vcreate, vdot, vmag = vector.create, vector.dot, vector.magnitude
                local UP_WORLD = vcreate(0, 0, 1)
                local BIG_PADS = { [4] = true, [5] = true, [16] = true, [19] = true, [30] = true, [31] = true }

                -- Critically-damped 120 Hz RocketSim PD attitude gains
                local KP_PITCH, KD_PITCH = 4.50, 0.90
                local KP_YAW,   KD_YAW   = 4.15, 0.94
                local KP_ROLL,  KD_ROLL  = 3.55, 0.58

                local state = {
                    gen = nil,
                    carRef = nil,
                    lastTick = nil,
                    cachedOut = nil,
                    wasGround = nil,
                    prevVelZ = 0,
                    prevSentJump = false,
                    prevPolicyJump = 0,
                    hadFlipPrev = true,
                    resetAcquiredTick = -9999,
                    -- Zap Dash (ground compression dash)
                    zapStage = 0,
                    zapSteps = 0,
                    zapCooldown = 0,
                    -- Wave-Dash / Horse-Dash Touchdown Delay & Cancel
                    waveQueued = false,
                    waveCancelSteps = 0,
                    -- Wall Dash (flat vertical side walls)
                    wallDashStage = 0,
                    wallDashRoll = 0,
                    wallDashCooldown = 0,
                    -- Wall-to-Air Drag pop
                    wallPopCooldown = 0,
                }

                local function resetState(gen, carRef)
                    state.gen = gen
                    state.carRef = carRef
                    state.lastTick = nil
                    state.cachedOut = nil
                    state.wasGround = nil
                    state.prevVelZ = 0
                    state.prevSentJump = false
                    state.prevPolicyJump = 0
                    state.hadFlipPrev = true
                    state.resetAcquiredTick = -9999
                    state.zapStage, state.zapSteps, state.zapCooldown = 0, 0, 0
                    state.waveQueued, state.waveCancelSteps = false, 0
                    state.wallDashStage, state.wallDashRoll, state.wallDashCooldown = 0, 0, 0
                    state.wallPopCooldown = 0
                end

                function SSL.reset()
                    resetState(nil, nil)
                end

                local function safeUnit(v, fallback)
                    local m = vmag(v)
                    if m > 1e-4 then
                        return v / m, m
                    end
                    return fallback or vcreate(0, 1, 0), 0
                end

                local function safeUnit2D(x, y, fx, fy)
                    local m = math.sqrt(x * x + y * y)
                    if m > 1e-4 then
                        return x / m, y / m, m
                    end
                    return fx or 0, fy or 1, 0
                end

                -- 3-Axis 120 Hz PD Attitude Controller (exact RocketSim right-handed Rodrigues frame)
                -- pitch > 0 = nose UP (+up), yaw > 0 = nose RIGHT (+right), roll > 0 = roof tilts RIGHT (+right)
                local function orientCarPD(st, targetFwd, targetUp)
                    local fwd, right, up = st.rot.forward, st.rot.right, st.rot.up
                    local angVel = st.angVel

                    local tf = safeUnit(targetFwd, fwd)
                    local ff = vdot(tf, fwd)
                    local fr = vdot(tf, right)
                    local fu = vdot(tf, up)

                    local pitchAng = math.atan2(fu, math.max(ff, -0.95))
                    local yawAng = math.atan2(fr, math.max(ff, -0.95))
                    if ff < -0.55 and math.abs(fr) >= math.abs(fu) then
                        yawAng = (fr >= 0) and math.pi or -math.pi
                    end

                    local noseUpRate = -vdot(angVel, right)
                    local yawRightRate = vdot(angVel, up)
                    local rollRightRate = -vdot(angVel, fwd)

                    local outPitch = math.clamp(pitchAng * KP_PITCH - noseUpRate * KD_PITCH, -1, 1)
                    local outYaw = math.clamp(yawAng * KP_YAW - yawRightRate * KD_YAW, -1, 1)

                    local outRoll = 0
                    if targetUp then
                        local tu = safeUnit(targetUp, UP_WORLD)
                        local proj = tu - fwd * vdot(tu, fwd)
                        local pm = vmag(proj)
                        if pm > 0.05 then
                            proj = proj / pm
                            local ur = vdot(proj, right)
                            local uu = vdot(proj, up)
                            local rollAng = math.atan2(ur, uu)
                            local scale = (ff > 0.35 or uu < 0) and 1.0 or 0.45
                            outRoll = math.clamp((rollAng * KP_ROLL - rollRightRate * KD_ROLL) * scale, -1, 1)
                        end
                    end
                    return outPitch, outYaw, outRoll
                end

                -- Computes exact RocketSim (dodgePitch, dodgeRoll) to dodge along world 2D direction (dx, dy)
                -- Uses (pitch, roll) with yaw = 0 to match Policy.actions convention 100% natively!
                local function solveDodgeInputs(st, dx, dy)
                    local ux, uy = safeUnit2D(dx, dy, st.rot.forward.x, st.rot.forward.y)
                    local fx, fy, fm = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, 1)
                    if fm < 0.08 then
                        fx, fy = safeUnit2D(-st.rot.up.x * (st.rot.forward.z >= 0 and 1 or -1), -st.rot.up.y * (st.rot.forward.z >= 0 and 1 or -1), ux, uy)
                    end
                    -- Car's horizontal right vector on XY plane: cross(UP_WORLD, (fx, fy, 0)) = (-fy, fx, 0)
                    local rx, ry = -fy, fx
                    local fwdComp = ux * fx + uy * fy
                    local rightComp = (ux * rx + uy * ry) * (st.rot.up.z < 0 and -1 or 1)
                    local m = math.max(math.abs(fwdComp), math.abs(rightComp), 1e-3)
                    local dPitch = math.clamp(-fwdComp / m, -1, 1)
                    local dRoll = math.clamp(rightComp / m, -1, 1)
                    return dPitch, dRoll, fwdComp
                end

                -- Fast analytical Soccar ball forward simulator
                local function stepBallSim(px, py, pz, vx, vy, vz, dt)
                    local R = 91.25
                    local drag = 1 - 0.0305 * dt
                    vx, vy, vz = vx * drag, vy * drag, (vz - 650 * dt) * drag
                    px, py, pz = px + vx * dt, py + vy * dt, pz + vz * dt

                    if pz < R then
                        pz = R
                        if vz < -25 then
                            vz = -vz * 0.60
                            vx, vy = vx * 0.98, vy * 0.98
                        else
                            vz = 0
                        end
                    elseif pz > 2044 - R then
                        pz = 2044 - R
                        if vz > 0 then vz = -vz * 0.60 end
                    end

                    if px > 4096 - R then
                        px = 4096 - R
                        if vx > 0 then vx = -vx * 0.60 end
                    elseif px < -4096 + R then
                        px = -4096 + R
                        if vx < 0 then vx = -vx * 0.60 end
                    end

                    local ax, ay = math.abs(px), math.abs(py)
                    local cornerLim = 8064 - R * 1.4142
                    if ax + ay > cornerLim then
                        local nx = (px >= 0) and -0.70710678 or 0.70710678
                        local ny = (py >= 0) and -0.70710678 or 0.70710678
                        local pen = (ax + ay - cornerLim) * 0.70710678
                        px, py = px + nx * pen, py + ny * pen
                        local vn = vx * nx + vy * ny
                        if vn < 0 then
                            vx -= (1.60 * vn) * nx
                            vy -= (1.60 * vn) * ny
                        end
                    end

                    if math.abs(py) > 5120 - R and (math.abs(px) > 820 or pz > 600) then
                        if py > 0 then
                            py = 5120 - R
                            if vy > 0 then vy = -vy * 0.60 end
                        else
                            py = -5120 + R
                            if vy < 0 then vy = -vy * 0.60 end
                        end
                    end
                    return px, py, pz, vx, vy, vz
                end

                local function analyzeBallTrajectory(ball, st, ownGoalY)
                    local px, py, pz = ball.pos.x, ball.pos.y, ball.pos.z
                    local vx, vy, vz = ball.vel.x, ball.vel.y, ball.vel.z
                    local dt = 0.06
                    local threatOwnGoal = false
                    local bestInterceptPos, bestInterceptT = nil, nil
                    local boostAvail = st.boost or 0
                    local maxAirAccel = (boostAvail > 8) and 1020 or 260

                    for step = 1, 24 do
                        px, py, pz, vx, vy, vz = stepBallSim(px, py, pz, vx, vy, vz, dt)
                        local t = step * dt
                        if math.abs(py - ownGoalY) < 650 and math.abs(px) < 1080 and pz < 760 then
                            threatOwnGoal = true
                        end
                        if not bestInterceptPos and pz > 235 and math.abs(py) < 5090 then
                            local dx = px - (st.pos.x + st.vel.x * t)
                            local dy = py - (st.pos.y + st.vel.y * t)
                            local dz = pz - (st.pos.z + st.vel.z * t - 325 * t * t)
                            local reqDist = math.sqrt(dx * dx + dy * dy + dz * dz)
                            local capDist = 0.5 * maxAirAccel * t * t + 110
                            if reqDist <= capDist and boostAvail * 3.0 >= (t * 28) then
                                bestInterceptPos = vcreate(px, py, pz)
                                bestInterceptT = t
                            end
                        end
                    end
                    return threatOwnGoal, bestInterceptPos, bestInterceptT
                end

                -- Continuous 120 Hz velocity-vector-aligned PD ground steering (zero drift overshoot on boost pads!)
                local function steerGroundPD(st, targetX, targetY, gainScale)
                    local vx, vy = st.vel.x, st.vel.y
                    local fx, fy = st.rot.forward.x, st.rot.forward.y
                    local rx, ry = st.rot.right.x, st.rot.right.y
                    local fux, fuy = safeUnit2D(fx, fy, 0, 1)
                    local rux, ruy = safeUnit2D(rx, ry, -fuy, fux)

                    local latSpeed = vx * rux + vy * ruy
                    local dx = (targetX - latSpeed * 0.14) - st.pos.x
                    local dy = (targetY - latSpeed * 0.14) - st.pos.y
                    local ux, uy, dist = safeUnit2D(dx, dy, fux, fuy)

                    local angErr = math.atan2(ux * rux + uy * ruy, ux * fux + uy * fuy)
                    local yawRightRate = vdot(st.angVel, st.rot.up)
                    local kp = 3.75 * (gainScale or 1.0)
                    local steer = math.clamp(angErr * kp - yawRightRate * 0.42, -1, 1)
                    return steer, angErr, dist
                end

                local function setTag(name)
                    if name then
                        activeMechanicTag = name
                        activeMechanicUntil = os.clock() + 0.35
                    end
                end

                function SSL.step(controls, policyAction, st, ball, opp, padsList, team, tick, gen, carRef, quantizeFn, isFreeplay)
                    if not policyAction or not st or not ball then
                        return controls
                    end
                    if state.gen ~= gen or state.carRef ~= carRef or (state.lastTick and (tick < state.lastTick or tick - state.lastTick > 10)) then
                        resetState(gen, carRef)
                    end
                    if state.lastTick == tick and state.cachedOut then
                        return state.cachedOut
                    end

                    local isFreestyleMode = (isFreeplay == true) and (sslConfig.freeplayFreestyle == true)
                    if modeBadge then
                        local targetModeText = isFreestyleMode and "MODE: FREEPLAY FREESTYLE"
                            or (isFreeplay and "MODE: FREEPLAY (STANDARD)" or "MODE: LIVE MATCH (SSL)")
                        if modeBadge.Text ~= targetModeText then
                            modeBadge.Text = targetModeText
                            modeBadge.TextColor3 = isFreestyleMode and FREESTYLE_COLOR or (isFreeplay and ACCENT or ON_COLOR)
                        end
                    end

                    local pThrottle  = policyAction[1]
                    local pSteer     = policyAction[2]
                    local pPitch     = policyAction[3]
                    local pYaw       = policyAction[4]
                    local pRoll      = policyAction[5]
                    local pJump      = policyAction[6] > 0
                    local pBoost     = policyAction[7] > 0
                    local pHandbrake = policyAction[8] > 0

                    local outThrottle, outSteer, outPitch, outYaw, outRoll = pThrottle, pSteer, pPitch, pYaw, pRoll
                    local outJump, outBoost, outHandbrake = pJump, pBoost, pHandbrake
                    -- Keep discrete policy action history intact for Observation.build (prevents neural misflips!)
                    local prevRecord = policyAction

                    local oppGoalY = (team == 1) and -5120 or 5120
                    local ownGoalY = -oppGoalY
                    local oppSign = (oppGoalY > 0) and 1 or -1
                    local toBall = ball.pos - st.pos
                    local toBallDir, ballDist = safeUnit(toBall, st.rot.forward)
                    local hBallDx, hBallDy = ball.pos.x - st.pos.x, ball.pos.y - st.pos.y
                    local horizBallDist = math.sqrt(hBallDx * hBallDx + hBallDy * hBallDy)

                    local vx, vy, vz = st.vel.x, st.vel.y, st.vel.z
                    local hSpeed = math.sqrt(vx * vx + vy * vy)
                    local speed = vmag(st.vel)
                    local fwd2Dx, fwd2Dy = safeUnit2D(st.rot.forward.x, st.rot.forward.y, 0, 1)
                    local forwardSpeed = vx * fwd2Dx + vy * fwd2Dy

                    local airTime = st.airTimeSinceJump or 0
                    local hasFlip = (not st.isOnGround)
                        and (not st.hasFlipped)
                        and (not st.hasDoubleJumped)
                        and ((not st.hasJumped) or airTime < 1.23)

                    -- Detect fresh Flip Reset acquisition in mid-air
                    if not st.isOnGround and not state.hadFlipPrev and hasFlip and ballDist < 225 then
                        state.resetAcquiredTick = tick
                        setTag(isFreestyleMode and "Freestyle Reset!" or "Reset Got!")
                    end

                    local isKickoff = (not isFreestyleMode) and math.abs(ball.pos.x) < 15 and math.abs(ball.pos.y) < 15 and vmag(ball.vel) < 20
                    local policyRisingJump = pJump and (state.prevPolicyJump == 0)

                    -- Smart goal target (or Freestyle crossmap/aerial target when in Freeplay Freestyle!)
                    local goalTarget, shotDir, distToOppGoal
                    if isFreestyleMode then
                        -- In Freeplay Freestyle: no goal objective! Aim high crossmap / center-sky to keep aerial chains alive
                        local crossX = (ball.pos.x >= 0) and -2400 or 2400
                        local crossY = math.clamp(-ball.pos.y * 0.55, -3200, 3200)
                        goalTarget = vcreate(crossX, crossY, 1450)
                        shotDir, distToOppGoal = safeUnit(goalTarget - ball.pos, vcreate(0, oppSign, 0))
                    else
                        local aimX = math.clamp(ball.pos.x * 0.25, -400, 400)
                        if opp and math.abs(opp.pos.y - oppGoalY) < 1700 and math.abs(opp.pos.x) < 920 then
                            aimX = (opp.pos.x >= 0) and -440 or 440
                        end
                        goalTarget = vcreate(aimX, oppGoalY, 350)
                        shotDir, distToOppGoal = safeUnit(goalTarget - ball.pos, vcreate(0, oppSign, 0))
                    end
                    local distBallOwnGoal = math.sqrt(ball.pos.x * ball.pos.x + (ball.pos.y - ownGoalY) * (ball.pos.y - ownGoalY))

                    local ballThreatOwnGoal = false
                    if not isFreestyleMode then
                        ballThreatOwnGoal = analyzeBallTrajectory(ball, st, ownGoalY)
                        if distBallOwnGoal < 1450 then
                            ballThreatOwnGoal = true
                        end
                    end

                    if state.zapCooldown > 0 then state.zapCooldown -= 1 end
                    if state.wallDashCooldown > 0 then state.wallDashCooldown -= 1 end
                    if state.wallPopCooldown > 0 then state.wallPopCooldown -= 1 end

                    local handled = false

                    ------------------------------------------------------------------
                    -- A. Active Short Deterministic Dash Continuations
                    ------------------------------------------------------------------
                    -- A1. 2-Tick Wave-Dash / Horse-Dash Touchdown Cancel (keeps momentum & prevents nose-dive)
                    if state.waveCancelSteps > 0 then
                        state.waveCancelSteps -= 1
                        outThrottle = 1
                        outPitch = 1
                        outYaw = 0
                        outRoll = 0
                        outJump = false
                        outHandbrake = true
                        handled = true
                        setTag("Horse Dash")
                    end

                    -- A2. Active Wall Dash (flat vertical side wall 3-tick snap)
                    if not handled and state.wallDashStage > 0 then
                        state.wallDashStage += 1
                        if state.wallDashStage == 2 then
                            outThrottle = 1
                            outJump = false
                            outPitch = -1
                            outYaw = 0
                            outRoll = state.wallDashRoll
                            handled = true
                            setTag("Wall Dash")
                        elseif state.wallDashStage >= 3 then
                            outThrottle = 1
                            outJump = true
                            outPitch = -1
                            outYaw = 0
                            outRoll = state.wallDashRoll
                            state.wallDashStage = 0
                            state.wallDashCooldown = 34
                            handled = true
                            setTag("Wall Dash")
                        end
                    end

                    -- A3. Active Zap Dash (exact original Wolvot ground-compression sequence, abort-safe)
                    if not handled and state.zapStage > 0 then
                        state.zapSteps += 1
                        if pSteer ~= 0 or pHandbrake or forwardSpeed < 380 or st.rot.up.z < 0.72
                            or st.hasFlipped or st.hasDoubleJumped or st.isFlipping or ballDist < 300 or state.zapSteps > 5 then
                            state.zapStage, state.zapSteps = 0, 0
                        elseif state.zapStage == 1 then
                            if st.isOnGround and state.zapSteps <= 1 and state.prevSentJump then
                                local zAct = { 1, 0, -1, 0, 0, 1, policyAction[7], 0 }
                                outThrottle, outSteer, outPitch, outYaw, outRoll = 1, 0, -1, 0, 0
                                outJump, outHandbrake = true, false
                                prevRecord = zAct
                            else
                                state.zapStage = 2
                                local zAct = { 1, 0, -1, 0, 0, 0, policyAction[7], 0 }
                                outThrottle, outSteer, outPitch, outYaw, outRoll = 1, 0, -1, 0, 0
                                outJump, outHandbrake = false, false
                                prevRecord = zAct
                            end
                            handled = true
                            setTag("Zap Dash")
                        elseif state.zapStage == 2 then
                            if not st.isOnGround and not state.prevSentJump then
                                local zAct = { 1, 0, -1, 0, 0, 1, policyAction[7], 0 }
                                outThrottle, outSteer, outPitch, outYaw, outRoll = 1, 0, -1, 0, 0
                                outJump, outHandbrake = true, true
                                prevRecord = zAct
                                state.zapStage, state.zapSteps, state.zapCooldown = 0, 0, 20
                                handled = true
                                setTag("Zap Dash")
                            elseif state.zapSteps <= 3 and not st.isOnGround then
                                local zAct = { 1, 0, -1, 0, 0, 0, policyAction[7], 0 }
                                outThrottle, outSteer, outPitch, outYaw, outRoll = 1, 0, -1, 0, 0
                                outJump, outHandbrake = false, false
                                prevRecord = zAct
                                handled = true
                                setTag("Zap Dash")
                            else
                                state.zapStage, state.zapSteps = 0, 0
                            end
                        end
                    end

                    ------------------------------------------------------------------
                    -- B. Zero-Misflip Situational SSL Controllers
                    ------------------------------------------------------------------
                    if not handled then
                        if not st.isOnGround then
                            state.zapStage, state.zapSteps = 0, 0

                            -- 1. Zero-Misflip Wave-Dash / Horse-Dash Touchdown Stabilizer
                            -- Only active when descending onto FLAT TURF (never on curved ramps, never during 1st jump hold or active flips!)
                            local overFlatTurf = math.abs(st.pos.x) < 3720 and math.abs(st.pos.y) < 4720
                            if overFlatTurf and not st.isFlipping and not st.isJumping and airTime > 0.20
                                and st.pos.z > 19 and st.pos.z < 66 and vz < -55 and ballDist > 350 and st.rot.up.z > 0.62 then

                                local travelX, travelY, travelM = safeUnit2D(vx, vy, fwd2Dx, fwd2Dy)
                                local alignDot = travelX * fwd2Dx + travelY * fwd2Dy

                                -- If policy tried to wave-dash/horse-dash slightly too high (z = 36..66), queue it for z <= 34!
                                if pJump and hasFlip and alignDot > 0.80 and travelM > 550 then
                                    if st.pos.z > 34 then
                                        state.waveQueued = true
                                        outJump = false
                                    end
                                end

                                local landFwd = (travelM > 350 and alignDot > 0.55)
                                    and vcreate(travelX, travelY, hasFlip and 0.24 or 0.04)
                                    or vcreate(fwd2Dx, fwd2Dy, 0.05)
                                outPitch, outYaw, outRoll = orientCarPD(st, landFwd, UP_WORLD)

                                if (state.waveQueued or pJump) and hasFlip and st.pos.z <= 34 and alignDot > 0.80 and travelM > 550 then
                                    if state.prevSentJump then
                                        outJump = false
                                        state.waveQueued = true
                                    else
                                        local dp, dr = solveDodgeInputs(st, travelX, travelY)
                                        outJump = true
                                        outPitch = dp
                                        outYaw = 0
                                        outRoll = dr
                                        outThrottle = 1
                                        outHandbrake = true
                                        state.waveQueued = false
                                        state.waveCancelSteps = 2
                                        setTag("Horse Dash")
                                    end
                                end
                                handled = true

                            -- 2. Surgical Aerial Controller (Air Drag, Flip Reset, Reset Finisher, Freeplay Freestyle)
                            elseif sslConfig.airMechanics and ball.pos.z > 200 and st.pos.z > 135 and not st.isFlipping and not (policyRisingJump and hasFlip) then
                                state.waveQueued = false
                                local onAttackSide = isFreestyleMode or (((st.pos.y - ball.pos.y) * oppSign < 65) and (st.pos.z < ball.pos.z + 55))
                                local offensiveAlign = vdot(toBallDir, shotDir)
                                local closingSpeed = vdot(st.vel - ball.vel, toBallDir)

                                -- 2A. 4-Wheel Flip Reset Solver (when airborne near high ball WITHOUT a flip!)
                                if not hasFlip and not ballThreatOwnGoal and ball.pos.z > (isFreestyleMode and 310 or 375) and st.pos.z > 190
                                    and onAttackSide and ballDist < 285 and closingSpeed > -85
                                    and ball.vel.z > -460 and (isFreestyleMode or distToOppGoal > 820) then

                                    local bPred = ball.pos + ball.vel * 0.07
                                    local bellySpot = bPred - safeUnit(vcreate(shotDir.x * 0.38, shotDir.y * 0.38, 0.92), UP_WORLD) * 106
                                    if (ballDist > 150 or closingSpeed < 90) and st.boost > 4 then
                                        local approachDir = safeUnit((bellySpot - st.pos) + (ball.vel - st.vel) * 0.14, toBallDir)
                                        outPitch, outYaw, outRoll = orientCarPD(st, approachDir, -UP_WORLD)
                                        outBoost = vdot(st.rot.forward, approachDir) > 0.68 and closingSpeed < 330
                                    else
                                        local dirToPred = safeUnit(bPred - st.pos, toBallDir)
                                        local desiredUp = -dirToPred
                                        local refFwd = (vdot(st.rot.forward, shotDir) >= -0.15) and shotDir or -shotDir
                                        local orthoFwd = safeUnit(refFwd - desiredUp * vdot(refFwd, desiredUp), st.rot.forward)
                                        local pCmd, yCmd, rCmd = orientCarPD(st, orthoFwd, desiredUp)
                                        outPitch = math.clamp(pCmd * 1.35, -1, 1)
                                        outYaw = yCmd
                                        outRoll = math.clamp(rCmd * 1.35, -1, 1)
                                        outThrottle = 1
                                        outBoost = false
                                    end
                                    outJump = false
                                    handled = true
                                    setTag(isFreestyleMode and "Freestyle Reset" or "Flip Reset")

                                -- 2B. Glue-Nose Air Drag & Post-Reset Confirmed Finisher
                                elseif ballDist < 380 and not ballThreatOwnGoal and onAttackSide then
                                    local gotReset = (not st.hasJumped) and hasFlip
                                    local settleDone = (tick - state.resetAcquiredTick) >= 6
                                    local timerExpiring = st.hasJumped and airTime > 1.08
                                    local noseToBall = vdot(st.rot.forward, toBallDir)
                                    local behindBallForShot = ((st.pos.y - ball.pos.y) * oppSign < -22) and (offensiveAlign > 0.50)

                                    -- In Live Match: fire reset/air-drag finisher when nose is locked on ball.
                                    -- In Freeplay Freestyle: keep cradling & air-dribbling, only using reset flip for stylish aerial pops!
                                    if (not isFreestyleMode) and hasFlip and not st.isJumping and settleDone and not state.prevSentJump
                                        and ballDist < 158 and behindBallForShot and noseToBall > 0.84
                                        and (gotReset or timerExpiring) then
                                        local strikeVec = goalTarget - st.pos
                                        local dp, dr = solveDodgeInputs(st, strikeVec.x, strikeVec.y)
                                        outJump = true
                                        outPitch = dp
                                        outYaw = 0
                                        outRoll = dr
                                        outThrottle = 1
                                        handled = true
                                        setTag(gotReset and "Reset Shot" or "Air Shot")
                                    else
                                        local cradleOffset = safeUnit(vcreate(shotDir.x, shotDir.y, 0.82), UP_WORLD) * 130
                                        local sweetSpot = ball.pos - cradleOffset
                                        local posErr = sweetSpot - st.pos
                                        local desiredVel = ball.vel + posErr * 3.9 + vcreate(0, 0, 48)
                                        local velErr = desiredVel - st.vel
                                        local guideDir = (ballDist < 170)
                                            and safeUnit((ball.pos - vcreate(0, 0, 22) - st.pos) + velErr * 0.22, toBallDir)
                                            or safeUnit(velErr + shotDir * 115, toBallDir)

                                        outPitch, outYaw, outRoll = orientCarPD(st, guideDir, UP_WORLD)
                                        outThrottle = 1
                                        if not st.isJumping then
                                            outJump = false
                                        end
                                        outBoost = (st.boost > 2) and (vdot(st.rot.forward, guideDir) > 0.65) and (vdot(velErr, guideDir) > 15)
                                        handled = true
                                        setTag(isFreestyleMode and "Freestyle Air" or "Air Drag")
                                    end
                                end
                            end
                                            outJump = false
                                        end
                                        local noseAligned = vdot(st.rot.forward, guideDir) > 0.78
                                        local softTouchOk = (ballDist > 165) or (closingSpeed < 205) or (vz < ball.vel.z + 20)
                                        outBoost = (st.boost > 0) and noseAligned and softTouchOk
                                        handled = true
                                        setTag("Air Drag")
                                    end

                                -- 2C. High Fast-Aerial Constant-Bearing Guidance (only when policy is already boosting up!)
                                elseif aerPos and aerT and pBoost and not st.isJumping and ballDist > 370 and aerPos.z > 320 then
                                    local aimOffset = ballThreatOwnGoal
                                        and vcreate(aerPos.x > 0 and -35 or 35, (ownGoalY > 0) and -55 or 55, -12)
                                        or (-shotDir * 55 - vcreate(0, 0, 16))
                                    local hitTarget = aerPos + aimOffset
                                    local invT2 = 2 / math.max(aerT * aerT, 0.03)
                                    local ax = (hitTarget.x - st.pos.x - vx * aerT) * invT2
                                    local ay = (hitTarget.y - st.pos.y - vy * aerT) * invT2
                                    local az = (hitTarget.z - st.pos.z - vz * aerT) * invT2 + 650
                                    local accelDir, accelMag = safeUnit(vcreate(ax, ay, az), toBallDir)

                                    if vdot(st.rot.forward, accelDir) > 0.25 then
                                        outPitch, outYaw, outRoll = orientCarPD(st, accelDir, UP_WORLD)
                                        outBoost = (st.boost > 0) and (vdot(st.rot.forward, accelDir) > 0.74) and (accelMag > 150)
                                        outJump = false
                                        handled = true
                                        setTag("Fast Aerial")
                                    end
                                end
                            else
                                state.waveQueued = false
                            end

                        elseif math.abs(st.rot.up.z) < 0.35 then
                            ------------------------------------------------------------------
                            -- Flat Vertical Wall Mechanics (Wall Drag Setup & Wall Dash)
                            ------------------------------------------------------------------
                            state.waveQueued = false
                            local onFlatSideWall = math.abs(st.pos.x) > 4050 and math.abs(st.rot.up.x) > 0.94

                            -- 1. Wall-to-Air Drag Setup & Pop (when climbing side wall right behind ball)
                            if onFlatSideWall and math.abs(ball.pos.x - st.pos.x) < 260
                                and ball.pos.z > 200 and ball.pos.z < 1650 and ballDist < 580
                                and not ballThreatOwnGoal and not pJump then
                                local setupTarget = ball.pos - shotDir * 50 - vcreate(0, 0, 32)
                                local toSetup = safeUnit(setupTarget - st.pos, st.rot.forward)
                                local wallRightErr = vdot(toSetup, st.rot.right)
                                local wallYawRate = vdot(st.angVel, st.rot.up)
                                outSteer = math.clamp(wallRightErr * 3.2 - wallYawRate * 0.35, -1, 1)
                                outThrottle = 1
                                outHandbrake = false
                                local bSpeed = vmag(ball.vel)
                                outBoost = (st.boost > 8) and (speed < bSpeed + 200 or ballDist > 220) and (math.abs(wallRightErr) < 0.32)

                                local poppedInward = (ball.pos.x * ball.vel.x) < -360000 and ball.vel.z > 120
                                if poppedInward and ballDist < 220 and st.pos.z > 260 and state.wallPopCooldown == 0 and not state.prevSentJump then
                                    outJump = true
                                    state.wallPopCooldown = 36
                                else
                                    outJump = false
                                end
                                handled = true
                                setTag("Wall Drag")

                            -- 2. Supersonic Wall Dash (flat side wall straight-line sprint only)
                            elseif onFlatSideWall and state.wallDashCooldown == 0
                                and st.pos.z > 260 and st.pos.z < 1620 and math.abs(st.rot.forward.z) < 0.20
                                and forwardSpeed > 960 and speed < 2180 and ballDist > 920
                                and pSteer == 0 and not pJump and not pHandbrake and not st.isFlipping and not state.prevSentJump then
                                local wallSideRoll = vdot(-st.rot.up, st.rot.right) >= 0 and 1 or -1
                                state.wallDashStage = 1
                                state.wallDashRoll = wallSideRoll
                                outThrottle = 1
                                outJump = true
                                outPitch = -1
                                outYaw = 0
                                outRoll = 0
                                outHandbrake = false
                                handled = true
                                setTag("Wall Dash")
                            end

                        elseif st.rot.up.z > 0.88 and st.pos.z < 42 then
                            ------------------------------------------------------------------
                            -- Flat Turf Ground Mechanics (Zap Dash, Smooth Roof Carry, Precision Boost Pads)
                            -- ZERO forced jumps here -> ZERO ground misflips!
                            ------------------------------------------------------------------
                            state.waveQueued = false

                            -- 1. Zap Dash on nose-down landing compression
                            if state.zapCooldown == 0 and not st.isFlipping and not isKickoff
                                and not state.prevSentJump and pSteer == 0 and not pHandbrake and not pJump
                                and forwardSpeed > 480 and hSpeed < 2200 and ballDist > 420
                                and ((state.wasGround == false and (state.prevVelZ < -60 or vz < -20)) or (vz < -58 and st.rot.up.z > 0.92)) then
                                state.zapStage, state.zapSteps = 1, 0
                                local zAct = { 1, 0, -1, 0, 0, 1, policyAction[7], 0 }
                                outThrottle, outSteer, outPitch, outYaw, outRoll = 1, 0, -1, 0, 0
                                outJump, outHandbrake = true, false
                                prevRecord = zAct
                                handled = true
                                setTag("Zap Dash")

                            -- 2. Smooth Continuous PD Roof-Carry Balance (lets Wolvot time the flick naturally without wobbling!)
                            elseif not isKickoff and not ballThreatOwnGoal and not pJump
                                and ball.pos.z >= 114 and ball.pos.z <= 178 and horizBallDist < 112 and forwardSpeed > 320 then
                                local carryX = ball.pos.x + ball.vel.x * 0.05 - shotDir.x * 22
                                local carryY = ball.pos.y + ball.vel.y * 0.05 - shotDir.y * 22
                                local steerVal = steerGroundPD(st, carryX, carryY, 1.10)
                                outSteer = steerVal
                                outHandbrake = false

                                local ballSpeedAlong = ball.vel.x * fwd2Dx + ball.vel.y * fwd2Dy
                                local relSpeed = ballSpeedAlong - forwardSpeed
                                local aheadDot = ((ball.pos.x - st.pos.x) * fwd2Dx + (ball.pos.y - st.pos.y) * fwd2Dy)
                                if aheadDot > 32 or relSpeed > 60 then
                                    outThrottle = 1
                                    outBoost = (st.boost > 0) and (aheadDot > 46 or relSpeed > 150)
                                elseif aheadDot < 8 and relSpeed < -55 then
                                    outThrottle = math.clamp(0.35 + relSpeed / 250, -0.35, 1)
                                    outBoost = false
                                else
                                    outThrottle = 1
                                    outBoost = false
                                end
                                handled = true
                                setTag("Dribble")

                            -- 3. Precision Boost-Pad Acquisition & Path Magnetism (NEVER touches outJump or cancels bumps!)
                            elseif sslConfig.boostPathing and not isKickoff and not pJump and padsList and st.boost < 92 and not st.isFlipping then
                                local chasingBump = false
                                if sslConfig.bumpsEnabled and opp and not opp.isDemoed and forwardSpeed > 800 then
                                    local odx, ody, od = safeUnit2D(opp.pos.x - st.pos.x, opp.pos.y - st.pos.y, 0, 1)
                                    if od > 20 and od < 780 and (odx * fwd2Dx + ody * fwd2Dy) > 0.86 then
                                        chasingBump = true
                                    end
                                end
                                local lowBoost = (not chasingBump) and (st.boost < 34) and (ballDist > 540) and (not ballThreatOwnGoal)
                                local bestPad, bestScore = nil, math.huge

                                local desX, desY = fwd2Dx, fwd2Dy
                                if pSteer ~= 0 then
                                    local rx, ry = -fwd2Dy, fwd2Dx
                                    desX, desY = safeUnit2D(fwd2Dx + rx * pSteer * 0.40, fwd2Dy + ry * pSteer * 0.40, fwd2Dx, fwd2Dy)
                                end

                                for idx = 1, #padsList do
                                    local pad = padsList[idx]
                                    if pad and pad.pos then
                                        local dx, dy = pad.pos.x - st.pos.x, pad.pos.y - st.pos.y
                                        local d = math.sqrt(dx * dx + dy * dy)
                                        local eta = d / math.max(hSpeed, 950)
                                        local avail = pad.isActive or ((pad.cooldown or 99) <= eta - 0.08)
                                        if avail and d > 28 then
                                            local isBig = BIG_PADS[idx] == true or pad.pos.z > 71.5
                                            local maxR = lowBoost and (isBig and 2200 or 1250) or (isBig and 950 or 780)
                                            if d < maxR then
                                                local ux, uy = dx / d, dy / d
                                                local fwdDot = ux * fwd2Dx + uy * fwd2Dy
                                                local desDot = ux * desX + uy * desY
                                                local latMiss = math.abs(dx * (-fwd2Dy) + dy * fwd2Dx)

                                                if lowBoost then
                                                    -- Only pick pads in our forward hemisphere (fwdDot > 0.58) so car never spins out of position!
                                                    local minDot = (st.boost < 12 and d < 750) and 0.35 or 0.62
                                                    if desDot > minDot and fwdDot > 0.45 then
                                                        local bigWeight = (isBig and st.boost < 55) and 0.52 or 1.0
                                                        local turnCost = (1 - fwdDot) * 480
                                                        local sc = (d + turnCost) * bigWeight
                                                        if sc < bestScore then
                                                            bestScore = sc
                                                            bestPad = pad
                                                        end
                                                    end
                                                elseif not pHandbrake then
                                                    -- Narrow corridor magnetism (< 14 deg) eliminates discrete -1/0/1 pad misses!
                                                    local laneWidth = isBig and 235 or 180
                                                    if fwdDot > 0.962 and desDot > 0.92 and latMiss < laneWidth and ballDist > 340 then
                                                        local sc = d * (isBig and 0.72 or 1.0) + latMiss * 1.6
                                                        if sc < bestScore then
                                                            bestScore = sc
                                                            bestPad = pad
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end

                                if bestPad then
                                    local padSteer, padAngErr, padDist = steerGroundPD(st, bestPad.pos.x, bestPad.pos.y, 1.08)
                                    outSteer = padSteer
                                    outThrottle = 1
                                    -- Release handbrake early so lateral slip never slides the car past the boost pad!
                                    if padDist < 320 or math.abs(padAngErr) < 0.45 then
                                        outHandbrake = false
                                    end
                                    if lowBoost then
                                        setTag("Boost")
                                        handled = true
                                    end
                                end
                            end
                        end
                    end

                    ------------------------------------------------------------------
                    -- C. Rising-Edge-Only Shot Dodge Aim Refiner (0% Misflip Guarantee!)
                    -- ONLY runs on the exact single tick where:
                    --   1) Car is airborne & NOT holding 1st jump (`not st.isJumping`)
                    --   2) `state.prevSentJump == false` AND `outJump == true` (true rising edge)
                    --   3) Policy ALREADY requested a directional dodge (`|pPitch| + |pYaw| + |pRoll| >= 0.5`)
                    --   4) Ball is within strike reach (`< 225 UU`) and target is within 38 deg of policy dodge!
                    ------------------------------------------------------------------
                    local policyWantsDodge = (math.abs(pPitch) + math.abs(pYaw) + math.abs(pRoll)) >= 0.5
                    if not handled and not st.isOnGround and not st.isJumping and not st.isFlipping
                        and hasFlip and outJump and (not state.prevSentJump)
                        and policyWantsDodge and ballDist < 225 and not isKickoff then

                        local targetX, targetY
                        if distBallOwnGoal < 1650 and (ball.pos.y - st.pos.y) * (ownGoalY > 0 and 1 or -1) > -50 then
                            targetX = (ball.pos.x >= 0) and 3500 or -3500
                            targetY = ownGoalY * 0.55
                        else
                            local hitPoint = ball.pos - shotDir * 64
                            targetX = hitPoint.x + shotDir.x * 90
                            targetY = hitPoint.y + shotDir.y * 90
                        end

                        local dp, dr, fwdComp = solveDodgeInputs(st, targetX - st.pos.x, targetY - st.pos.y)
                        -- Verify our refined dodge is within ~38 deg of the policy's intended dodge direction (never invert a flip!)
                        local pFwdIntent = -pPitch
                        local pRightIntent = pRoll + pYaw
                        local pm = math.sqrt(pFwdIntent * pFwdIntent + pRightIntent * pRightIntent)
                        local dm = math.sqrt(dp * dp + dr * dr)
                        if pm > 0.1 and dm > 0.1 then
                            local cosSim = ((-dp) * pFwdIntent + dr * pRightIntent) / (dm * pm)
                            if cosSim > 0.78 and fwdComp > -0.25 then
                                outPitch = dp
                                outYaw = 0
                                outRoll = dr
                            end
                        end
                    end

                    for i = 1, 8 do
                        previous[i] = prevRecord[i]
                    end

                    state.wasGround = st.isOnGround
                    state.prevVelZ = vz
                    state.prevSentJump = outJump
                    state.prevPolicyJump = policyAction[6]
                    state.hadFlipPrev = hasFlip
                    state.lastTick = tick

                    local result = table.clone(controls)
                    result.throttle = outThrottle
                    result.steer = outSteer
                    result.pitch = outPitch
                    result.yaw = outYaw
                    result.roll = outRoll
                    result.jump = outJump
                    result.boost = outBoost
                    result.handbrake = outHandbrake
                    if quantizeFn then
                        pcall(quantizeFn, result)
                    end
                    state.cachedOut = result
                    return result
                end

                return SSL
            end)()

            local encoded = {
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-01.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "e321e34cd37b3d372c55969539960a66e80afe41852b142e55a3e87d5c740673" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-02.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "50a1bee396bbb8b8ea8de1e1412144275c6d07ba8e446ba3b08b1c990090a6e7" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-03.b64", bytes = 8388608, encoded_bytes = 11184812, sha256 = "2186e0232f00002a06a96923f35946532c4ce89cee35d73d4cbcce6da4e48fc7" },
                { url = "https://vanta-lua.brahlamapringles.workers.dev/wolvot-free/66b5599996325f73-04.b64", bytes = 5108072, encoded_bytes = 6810764, sha256 = "1db22e7663a1eaf0048b59f40128f2bdd958fb13a5f7bc7d6395ae176cd3da3f" },
            }

            -- Local model cache (needs executor file functions).
            local CACHE_DIR = "WolvotFree"
            local CACHE_FILE = CACHE_DIR .. "/model_66b5599996325f73.bin"
            local canCache = type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"

            local function readCache()
                if not canCache then return nil end
                local good, data = pcall(function()
                    if isfile(CACHE_FILE) then return readfile(CACHE_FILE) end
                    return nil
                end)
                if good and type(data) == "string" and #data == Policy.bytes then
                    return buffer.fromstring(data)
                end
                return nil
            end

            local function writeCache(bytes)
                if not canCache then return end
                pcall(function()
                    if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(CACHE_DIR) then
                        makefolder(CACHE_DIR)
                    end
                    writefile(CACHE_FILE, buffer.tostring(bytes))
                end)
            end

            status("Checking local model cache")
            local bytes = readCache()
            local fromCache = bytes ~= nil

            if not fromCache then
                for i, chunk in encoded do
                    status("Downloading Wolvot model " .. i .. "/" .. #encoded)
                    local body = game:HttpGet(chunk.url)
                    assert(alive, "Unloaded")
                    assert(type(body) == "string" and #body == chunk.encoded_bytes, "Incomplete Wolvot model download")
                    chunk.encoded = body
                    task.wait()
                end
            end

            local loadSlice = os.clock()
            local function loading(stage, fraction)
                if not alive then error("Unloaded", 0) end
                if os.clock() - loadSlice >= .005 then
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
            encoded = nil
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

            local function pickClosestOpponent(carsTable, ownCar, ballPos)
                local best, bestDist2 = nil, math.huge
                for _, other in carsTable do
                    if other ~= ownCar and other.team ~= ownCar.team then
                        local ost = other.state or (type(other.GetState) == "function" and other:GetState())
                        if ost and not ost.isDemoed then
                            local d = ost.pos - ballPos
                            local d2 = d.x * d.x + d.y * d.y + d.z * d.z
                            if d2 < bestDist2 then
                                bestDist2 = d2
                                best = other
                            end
                        elseif not best then
                            best = other
                        end
                    end
                end
                return best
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
                        local oppCar = pickClosestOpponent(arena.cars, own, ballSt.pos)
                        local oppSt = oppCar and oppCar.state or nil
                        return SSL.step(controls, action, own.state, ballSt, oppSt, pads, own.team or 0, P.tick, generation, own, protocolQuantize)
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
                    probeAt = os.clock() + 4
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
                        local oppCar = pickClosestOpponent(arena.cars, own, ball.pos)
                        local oppSt = oppCar and oppCar:GetState() or nil
                        return SSL.step(controls, action, st, ball, oppSt, pads, own.team or 0, P.tick or 0, generation, own, nil)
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
            local simBall, simPredictor
            pcall(function()
                local sim = RS.Shared.Sim
                simBall, simPredictor = require(sim.Ball).new(), require(sim.BallPrediction).new()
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
                            simPredictor = require(sim.BallPrediction).new()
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
                local opponent = pickClosestOpponent(arena.cars, car, ball.pos)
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
                identity, arenaIdentity, carIdentity, opponentIdentity = P, arena, car, opponent
                centered = isCenter
                return {
                    tick = P.tick,
                    ball = ball,
                    own = st,
                    opponent = opponent and opponent:GetState(),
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
                return SSL.step(controls, action, ownSt, ballSt, nil, okPads and mappedPads or pads, 0, world.tick or 0, generation, car, protocolQuantize, true)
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
                twCheck = now + 5 -- getgc(true) walks the whole heap (frame spike): scan rarely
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
            -- Latency compensation. The policy was trained with zero delay between observing and acting,
            -- but here inference takes ~50 ms. Predict the state forward by the measured delay before
            -- feeding it to the network (ball: the game's own BallPrediction; car: kinematics).
            env.WolvotTune = env.WolvotTune or { comp = true, extra = 0.03, interval = 8 }
            local tune = env.WolvotTune
            local latencySec = 0.05

            local function rotate(v, w, angle)
                -- Rodrigues rotation of v around axis w (unit) by angle.
                local c, s = math.cos(angle), math.sin(angle)
                return v * c + vector.cross(w, v) * s + w * (vector.dot(w, v) * (1 - c))
            end

            local function advanceCarKinematics(carSt, dt, g, isOwn)
                if not carSt then return nil end
                local nextSt = table.clone(carSt)
                local air = not carSt.isOnGround
                local vel = carSt.vel
                -- Account for active boost thrust and 1st-jump launch on own car during latency window!
                if isOwn and previous[7] > 0 and (carSt.boost or 0) > 0 then
                    vel = vel + carSt.rot.forward * (991.667 * dt)
                    nextSt.boost = math.max(0, (carSt.boost or 0) - 33.3 * dt)
                end
                if isOwn and not air and previous[6] > 0 then
                    vel = vel + carSt.rot.up * 291.667
                    air = true
                    nextSt.isOnGround = false
                    nextSt.hasJumped = true
                end
                nextSt.pos = carSt.pos + vel * dt + (air and vector.create(0, 0, .5 * g * dt * dt) or vector.zero)
                nextSt.vel = air and (vel + vector.create(0, 0, g * dt)) or vel
                local spd = vector.magnitude(nextSt.vel)
                if spd > 2300 then
                    nextSt.vel = nextSt.vel * (2300 / spd)
                end
                -- Clamp landing on flat turf so lookahead never feeds impossible underground airborne states!
                if air and nextSt.pos.z <= 17.05 and nextSt.vel.z < 0 and math.abs(nextSt.pos.x) < 3800 and math.abs(nextSt.pos.y) < 4800 then
                    nextSt.pos = vector.create(nextSt.pos.x, nextSt.pos.y, 17.01)
                    nextSt.vel = vector.create(nextSt.vel.x, nextSt.vel.y, 0)
                    nextSt.isOnGround = true
                    nextSt.hasJumped = false
                    nextSt.hasDoubleJumped = false
                    nextSt.hasFlipped = false
                    air = false
                end
                if air then
                    local w = vector.magnitude(carSt.angVel)
                    if w > 1e-3 then
                        local axis = carSt.angVel / w
                        local f, u = rotate(carSt.rot.forward, axis, w * dt), rotate(carSt.rot.up, axis, w * dt)
                        nextSt.rot = { forward = f, up = u, right = vector.cross(u, f) }
                    end
                end
                return nextSt
            end

            local function lookahead(ball, own, opponent, dt)
                local g = -650
                local newBall = ball
                if simBall then
                    local ok = pcall(function()
                        simBall:reset(ball.pos, ball.vel, ball.angVel)
                        simPredictor:run(simBall, dt, 1)
                        local b = simPredictor.ghost.body
                        newBall = { pos = v3(b.pos), vel = v3(b.vel), angVel = v3(b.angVel) }
                    end)
                    if not ok then newBall = ball end
                end
                if newBall == ball then
                    newBall = {
                        pos = ball.pos + ball.vel * dt + vector.create(0, 0, .5 * g * dt * dt),
                        vel = ball.vel + vector.create(0, 0, g * dt), angVel = ball.angVel,
                    }
                end
                return newBall, advanceCarKinematics(own, dt, g, true), advanceCarKinematics(opponent, dt, g, false)
            end

            local averageFrame = 1 / 60
            local function publish()
                if not pending then return end
                local result = pending
                pending = nil
                if result.generation == generation then
                    action = Policy.select(result.logits)
                    decisions += 1
                    local latencyMs = (os.clock() - result.started) * 1000
                    latencySec = latencySec * .8 + math.min(latencyMs / 1000, .15) * .2
                    local mechBadge = (activeMechanicTag and os.clock() < activeMechanicUntil)
                        and ("SSL [" .. activeMechanicTag .. "]")
                        or "SSL Playing"
                    status(string.format("ON | %s | %.0f FPS | %.0f ms", mechBadge, 1 / math.max(averageFrame, .001), latencyMs))
                end
            end

            connect(RunService.Heartbeat, function(dt)
                if not alive then return end
                averageFrame = averageFrame * .9 + math.min(dt, .1) * .1
                acquire()
                if not enabled then return end
                local worked, why = pcall(function()
                    local world = trainWorldActive()
                    local frameData, waiting
                    if world then
                        if not trainActive or trainWorldSeen ~= world then
                            trainActive, trainWorldSeen = true, world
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
                            reset()
                            Observation.reset()
                            SSL.reset()
                        end
                        frameData = { tick = world.tick, ball = ballState, own = own, opponent = nil, team = 0 }
                        waiting = nil
                    else
                        if trainActive then
                            trainActive = false
                            reset()
                            SSL.reset()
                        end
                        frameData, waiting = snapshot()
                    end
                    if not frameData then
                        if job or action or pending then reset() SSL.reset() end
                        centered = false
                        status("ON | " .. tostring(waiting))
                        return
                    end
                    Observation.track(frameData.own, frameData.opponent, frameData.tick)
                    publish()
                    if not job and frameData.tick >= nextTick then
                        local obsBall, obsOwn, obsOpp = frameData.ball, frameData.own, frameData.opponent
                        if tune.comp then
                            local okLook, lb, lo, lopp = pcall(lookahead, obsBall, obsOwn, obsOpp, math.clamp(latencySec + (tune.extra or 0), 0, .2))
                            if okLook then obsBall, obsOwn, obsOpp = lb, lo, lopp end
                        end
                        local obs = Observation.build(obsBall, obsOwn, obsOpp, pads, previous, frameData.team)
                        local requestedGeneration, requestedTick = generation, frameData.tick
                        local began = os.clock()
                        nextTick = frameData.tick + (tune.interval or 8)
                        job = coroutine.create(function()
                            local sliceStart = os.clock()
                            local compute = 0
                            local function checkpoint()
                                if not alive or not enabled or generation ~= requestedGeneration then error("cancelled", 0) end
                                local duration = os.clock() - sliceStart
                                if duration >= Controller.budget(averageFrame) then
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
                            }
                        end)
                    end
                    if job then
                        local current = job
                        local success, result = coroutine.resume(current)
                        if not success then
                            job = nil
                            error(result, 0)
                        end
                        if coroutine.status(current) == "dead" then
                            job = nil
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
