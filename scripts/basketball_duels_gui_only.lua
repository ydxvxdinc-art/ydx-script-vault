-- Basketball Duels: Design-Engineered UI Template (Sem funcoes de jogo / apenas visual)
-- Aplicando: Raios concentricos (Outer = Inner + Padding), micro-press (0.97), rampa de cor unica
-- Keybind: [RightShift] mostrar ou ocultar com transicao suave

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local PlayerGui = LP and LP:FindFirstChildOfClass("PlayerGui")

local UI_NAME = "YdxCourtsideExampleUI"
local uiParent = (gethui and gethui()) or CoreGui or PlayerGui
if not uiParent then return end

local old = uiParent:FindFirstChild(UI_NAME)
if old then
	old:Destroy()
end

-- Rampa neutra quente coerente (hue unico ~28deg) + Acento Copper / Gold
local C = {
	BgShell = Color3.fromRGB(19, 17, 15),      -- #13110F
	Surface = Color3.fromRGB(26, 23, 20),      -- #1A1714
	SurfaceHover = Color3.fromRGB(34, 30, 26), -- #221E1A
	Recessed = Color3.fromRGB(14, 12, 11),     -- #0E0C0B
	Border = Color3.fromRGB(46, 40, 34),       -- #2E2822
	BorderHi = Color3.fromRGB(68, 59, 50),     -- #443B32
	Text = Color3.fromRGB(243, 237, 226),      -- #F3EDE2
	TextMuted = Color3.fromRGB(158, 148, 134), -- #9E9486
	Copper = Color3.fromRGB(232, 122, 46),     -- #E87A2E
	Gold = Color3.fromRGB(242, 184, 75),       -- #F2B84B
	KnobOff = Color3.fromRGB(84, 76, 67),      -- #544C43
	DangerBg = Color3.fromRGB(40, 24, 23),     -- #281817
	DangerText = Color3.fromRGB(238, 116, 108),-- #EE746C
	DangerLine = Color3.fromRGB(92, 46, 43),   -- #5C2E2B
}

local TWEEN_FAST = TweenInfo.new(0.11, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_UI = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local State = {
	Visible = true,
	Minimized = false,
	AutoGreen = true,
	AutoPlay = false,
	SmartPass = true,
	UnlockCosm = false,
	TargetPct = 80,
	ModeIdx = 1,
	DemoCharge = 0.44,
	Greens = 0,
}

local MODES = { "Smart Pro", "3PT Hunter", "Slasher" }

-- Helper: Borda real no contorno do componente (evita contorno nas letras de TextButton/TextLabel)
local function addStroke(inst, color, thickness)
	local st = Instance.new("UIStroke", inst)
	st.Color = color
	st.Thickness = thickness or 1
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.LineJoinMode = Enum.LineJoinMode.Round
	return st
end

-- Helper: Tactile 0.97 press feedback (emil-design-eng + make-interfaces-feel-better)
local function attachPress(btn)
	local sc = btn:FindFirstChildOfClass("UIScale") or Instance.new("UIScale", btn)
	btn.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(sc, TWEEN_FAST, { Scale = 0.97 }):Play()
		end
	end)
	btn.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			TweenService:Create(sc, TWEEN_UI, { Scale = 1 }):Play()
		end
	end)
	btn.MouseLeave:Connect(function()
		TweenService:Create(sc, TWEEN_UI, { Scale = 1 }):Play()
	end)
end

local SG = Instance.new("ScreenGui")
SG.Name = UI_NAME
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = uiParent

-- Shell externo: CornerRadius = 12 (Inner = 12 - Padding)
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(352, 0)
Main.AutomaticSize = Enum.AutomaticSize.Y
Main.Position = UDim2.new(0, 24, 0.5, -215)
Main.BackgroundColor3 = C.BgShell
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = SG
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local MainScale = Instance.new("UIScale", Main)
MainScale.Scale = 0.96

local MainStroke = addStroke(Main, C.BorderHi, 1)

local RootList = Instance.new("UIListLayout", Main)
RootList.SortOrder = Enum.SortOrder.LayoutOrder
RootList.Padding = UDim.new(0, 0)

-- 1. Header transparente (deixa o Shell externo arredondar os 4 cantos sem sobras retangulares)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 46)
Header.BackgroundTransparency = 1
Header.BorderSizePixel = 0
Header.LayoutOrder = 1
Header.Parent = Main

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.fromOffset(7, 7)
StatusDot.Position = UDim2.fromOffset(14, 14)
StatusDot.BackgroundColor3 = C.Copper
StatusDot.BorderSizePixel = 0
StatusDot.Parent = Header
Instance.new("UICorner", StatusDot).CornerRadius = UDim.new(1, 0)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -138, 0, 18)
TitleLbl.Position = UDim2.fromOffset(28, 7)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 13
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = C.Text
TitleLbl.Text = "Basketball Duels"
TitleLbl.Parent = Header

local SubStatLbl = Instance.new("TextLabel")
SubStatLbl.Size = UDim2.new(1, -138, 0, 13)
SubStatLbl.Position = UDim2.fromOffset(28, 25)
SubStatLbl.BackgroundTransparency = 1
SubStatLbl.Font = Enum.Font.Gotham
SubStatLbl.TextSize = 10
SubStatLbl.TextXAlignment = Enum.TextXAlignment.Left
SubStatLbl.TextColor3 = C.TextMuted
SubStatLbl.Text = "Green ativo  /  Bot OFF"
SubStatLbl.Parent = Header

local KeyHint = Instance.new("TextLabel")
KeyHint.Size = UDim2.fromOffset(54, 24)
KeyHint.AnchorPoint = Vector2.new(0, 0.5)
KeyHint.Position = UDim2.new(1, -94, 0.5, 0)
KeyHint.BackgroundColor3 = C.Surface
KeyHint.Font = Enum.Font.GothamMedium
KeyHint.TextSize = 10
KeyHint.TextColor3 = C.TextMuted
KeyHint.Text = "RShift"
KeyHint.Parent = Header
Instance.new("UICorner", KeyHint).CornerRadius = UDim.new(0, 6)
addStroke(KeyHint, C.Border, 1)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 24)
MinBtn.AnchorPoint = Vector2.new(0, 0.5)
MinBtn.Position = UDim2.new(1, -34, 0.5, 0)
MinBtn.BackgroundColor3 = C.Surface
MinBtn.AutoButtonColor = false
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = C.Text
MinBtn.Text = "-"
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 6)
addStroke(MinBtn, C.Border, 1)
attachPress(MinBtn)

local HeaderRule = Instance.new("Frame")
HeaderRule.Size = UDim2.new(1, -20, 0, 1)
HeaderRule.Position = UDim2.new(0, 10, 1, -1)
HeaderRule.BackgroundColor3 = C.Border
HeaderRule.BorderSizePixel = 0
HeaderRule.Parent = Header

-- Arrastar painel
do
	local dragging, dragStart, startPos = false, nil, nil
	Header.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = inp.Position
			startPos = Main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = inp.Position - dragStart
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

-- Corpo principal com padding consistente de 10px (Outer 12 - Inner 4 -> concentric)
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0, 0)
Content.AutomaticSize = Enum.AutomaticSize.Y
Content.BackgroundTransparency = 1
Content.LayoutOrder = 2
Content.Parent = Main

local ContentPad = Instance.new("UIPadding", Content)
ContentPad.PaddingLeft = UDim.new(0, 10)
ContentPad.PaddingRight = UDim.new(0, 10)
ContentPad.PaddingTop = UDim.new(0, 10)
ContentPad.PaddingBottom = UDim.new(0, 10)

local ContentList = Instance.new("UIListLayout", Content)
ContentList.SortOrder = Enum.SortOrder.LayoutOrder
ContentList.Padding = UDim.new(0, 10)

-- 2. HERO TELEMETRY CARD (Padding interno 10px, CornerRadius = 8 concentric com Shell 12)
local HeroCard = Instance.new("Frame")
HeroCard.Size = UDim2.new(1, 0, 0, 78)
HeroCard.BackgroundColor3 = C.Surface
HeroCard.BorderSizePixel = 0
HeroCard.LayoutOrder = 1
HeroCard.Parent = Content
Instance.new("UICorner", HeroCard).CornerRadius = UDim.new(0, 8)
addStroke(HeroCard, C.Border, 1)

local HeroPad = Instance.new("UIPadding", HeroCard)
HeroPad.PaddingLeft = UDim.new(0, 12)
HeroPad.PaddingRight = UDim.new(0, 12)
HeroPad.PaddingTop = UDim.new(0, 10)
HeroPad.PaddingBottom = UDim.new(0, 10)

local HeroStatus = Instance.new("TextLabel")
HeroStatus.Size = UDim2.new(1, -124, 0, 17)
HeroStatus.Position = UDim2.fromOffset(0, 0)
HeroStatus.BackgroundTransparency = 1
HeroStatus.Font = Enum.Font.GothamBold
HeroStatus.TextSize = 12
HeroStatus.TextXAlignment = Enum.TextXAlignment.Left
HeroStatus.TextColor3 = C.Text
HeroStatus.Text = "Ponto verde configurado"
HeroStatus.Parent = HeroCard

local HeroGreens = Instance.new("TextLabel")
HeroGreens.Size = UDim2.new(1, -124, 0, 14)
HeroGreens.Position = UDim2.fromOffset(0, 19)
HeroGreens.BackgroundTransparency = 1
HeroGreens.Font = Enum.Font.Gotham
HeroGreens.TextSize = 10
HeroGreens.TextXAlignment = Enum.TextXAlignment.Left
HeroGreens.TextColor3 = C.TextMuted
HeroGreens.Text = "Greens na sessao: 0"
HeroGreens.Parent = HeroCard

-- Placar numerico + stepper (- / + concentric 4px inside Hero 8px)
local StepBox = Instance.new("Frame")
StepBox.Size = UDim2.fromOffset(116, 30)
StepBox.Position = UDim2.new(1, -116, 0, 1)
StepBox.BackgroundTransparency = 1
StepBox.Parent = HeroCard

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.fromOffset(24, 24)
MinusBtn.Position = UDim2.fromOffset(0, 3)
MinusBtn.BackgroundColor3 = C.Recessed
MinusBtn.AutoButtonColor = false
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
MinusBtn.TextColor3 = C.Text
MinusBtn.Text = "-"
MinusBtn.Parent = StepBox
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 4)
addStroke(MinusBtn, C.Border, 1)
attachPress(MinusBtn)

local PctLbl = Instance.new("TextLabel")
PctLbl.Size = UDim2.fromOffset(58, 30)
PctLbl.Position = UDim2.fromOffset(29, -1) -- alinhamento otico para Oswald
PctLbl.BackgroundTransparency = 1
PctLbl.Font = Enum.Font.Oswald
PctLbl.TextSize = 21
PctLbl.TextColor3 = C.Gold
PctLbl.Text = tostring(State.TargetPct) .. "%"
PctLbl.Parent = StepBox

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.fromOffset(24, 24)
PlusBtn.Position = UDim2.fromOffset(92, 3)
PlusBtn.BackgroundColor3 = C.Recessed
PlusBtn.AutoButtonColor = false
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
PlusBtn.TextColor3 = C.Text
PlusBtn.Text = "+"
PlusBtn.Parent = StepBox
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 4)
addStroke(PlusBtn, C.Border, 1)
attachPress(PlusBtn)

-- Trilha do medidor com tick dourado
local MeterTrack = Instance.new("Frame")
MeterTrack.Size = UDim2.new(1, 0, 0, 8)
MeterTrack.Position = UDim2.new(0, 0, 1, -10)
MeterTrack.BackgroundColor3 = C.Recessed
MeterTrack.BorderSizePixel = 0
MeterTrack.Parent = HeroCard
Instance.new("UICorner", MeterTrack).CornerRadius = UDim.new(1, 0)

local MeterFill = Instance.new("Frame")
MeterFill.Size = UDim2.new(State.DemoCharge, 0, 1, 0)
MeterFill.BackgroundColor3 = C.Copper
MeterFill.BorderSizePixel = 0
MeterFill.Parent = MeterTrack
Instance.new("UICorner", MeterFill).CornerRadius = UDim.new(1, 0)

local TargetTick = Instance.new("Frame")
TargetTick.Size = UDim2.fromOffset(3, 14)
TargetTick.AnchorPoint = Vector2.new(0.5, 0.5)
TargetTick.Position = UDim2.new(State.TargetPct / 100, 0, 0.5, 0)
TargetTick.BackgroundColor3 = C.Gold
TargetTick.BorderSizePixel = 0
TargetTick.ZIndex = 3
TargetTick.Parent = MeterTrack
Instance.new("UICorner", TargetTick).CornerRadius = UDim.new(1, 0)

-- 3. Segmented Tab Rail com pill deslizante concentrico (Track 8px - Pad 3px = Pill 5px)
local TAB_NAMES = { "Quadra", "Armario", "Sistema" }
local TabRail = Instance.new("Frame")
TabRail.Size = UDim2.new(1, 0, 0, 32)
TabRail.BackgroundColor3 = C.Recessed
TabRail.BorderSizePixel = 0
TabRail.LayoutOrder = 2
TabRail.Parent = Content
Instance.new("UICorner", TabRail).CornerRadius = UDim.new(0, 8)
addStroke(TabRail, C.Border, 1)

local TabPill = Instance.new("Frame")
TabPill.Size = UDim2.new(1 / #TAB_NAMES, -6, 1, -6)
TabPill.Position = UDim2.new(0, 3, 0, 3)
TabPill.BackgroundColor3 = C.Surface
TabPill.BorderSizePixel = 0
TabPill.ZIndex = 1
TabPill.Parent = TabRail
Instance.new("UICorner", TabPill).CornerRadius = UDim.new(0, 5)
addStroke(TabPill, C.BorderHi, 1)

local TabBtns = {}
local Pages = {}
local ActiveTab = "Quadra"

local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, 0, 0, 0)
PagesContainer.AutomaticSize = Enum.AutomaticSize.Y
PagesContainer.BackgroundTransparency = 1
PagesContainer.LayoutOrder = 3
PagesContainer.Parent = Content

local function makePage(name)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(1, 0, 0, 0)
	f.AutomaticSize = Enum.AutomaticSize.Y
	f.BackgroundTransparency = 1
	f.Visible = (name == ActiveTab)
	f.Parent = PagesContainer
	local l = Instance.new("UIListLayout", f)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Padding = UDim.new(0, 0)
	Pages[name] = f
	return f
end

local function selectTab(name, instant)
	ActiveTab = name
	local idx = table.find(TAB_NAMES, name) or 1
	for tName, btn in pairs(Tabs or TabBtns) do
		local isAct = (tName == name)
		btn.TextColor3 = isAct and C.Text or C.TextMuted
		btn.Font = isAct and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	for pName, page in pairs(Pages) do
		page.Visible = (pName == name)
	end
	local targetPos = UDim2.new((idx - 1) / #TAB_NAMES, 3, 0, 3)
	if instant then
		TabPill.Position = targetPos
	else
		TweenService:Create(TabPill, TWEEN_UI, { Position = targetPos }):Play()
	end
end

for idx, name in ipairs(TAB_NAMES) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #TAB_NAMES, 0, 1, 0)
	btn.Position = UDim2.new((idx - 1) / #TAB_NAMES, 0, 0, 0)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.ZIndex = 2
	btn.TextSize = 11
	btn.Text = name
	btn.Parent = TabRail
	TabBtns[name] = btn
	makePage(name)
	attachPress(btn)
	btn.Activated:Connect(function() selectTab(name, false) end)
end
selectTab("Quadra", true)

-- Construtores com divisores hairline
local function addGroup(parent, title, order)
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
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.Copper
	lbl.Text = title
	lbl.Parent = wrap
end

local function addSwitch(parent, title, desc, initial, order, showRule, onToggle)
	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, 0, 0, 48)
	Row.BackgroundColor3 = C.BgShell
	Row.AutoButtonColor = false
	Row.Text = ""
	Row.LayoutOrder = order
	Row.Parent = parent
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 6)

	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, -64, 0, 17)
	L.Position = UDim2.fromOffset(6, 7)
	L.BackgroundTransparency = 1
	L.Font = Enum.Font.GothamBold
	L.TextSize = 12
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.TextColor3 = C.Text
	L.Text = title
	L.Parent = Row

	local S = Instance.new("TextLabel")
	S.Size = UDim2.new(1, -64, 0, 13)
	S.Position = UDim2.fromOffset(6, 25)
	S.BackgroundTransparency = 1
	S.Font = Enum.Font.Gotham
	S.TextSize = 10
	S.TextXAlignment = Enum.TextXAlignment.Left
	S.TextColor3 = C.TextMuted
	S.Text = desc
	S.Parent = Row

	local Track = Instance.new("Frame")
	Track.Size = UDim2.fromOffset(40, 20)
	Track.Position = UDim2.new(1, -44, 0.5, -10)
	Track.BorderSizePixel = 0
	Track.Parent = Row
	Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.fromOffset(14, 14)
	Knob.BorderSizePixel = 0
	Knob.BackgroundColor3 = C.Text
	Knob.Parent = Track
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	if showRule then
		local Rule = Instance.new("Frame")
		Rule.Size = UDim2.new(1, -8, 0, 1)
		Rule.Position = UDim2.new(0, 4, 1, -1)
		Rule.BackgroundColor3 = C.Border
		Rule.BorderSizePixel = 0
		Rule.Parent = Row
	end

	local val = initial
	local function paint(instant)
		local targetColor = val and C.Copper or C.KnobOff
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

	Row.MouseEnter:Connect(function()
		TweenService:Create(Row, TWEEN_FAST, { BackgroundColor3 = C.SurfaceHover }):Play()
	end)
	Row.MouseLeave:Connect(function()
		TweenService:Create(Row, TWEEN_FAST, { BackgroundColor3 = C.BgShell }):Play()
	end)
	Row.Activated:Connect(function()
		val = not val
		paint(false)
		if onToggle then onToggle(val) end
	end)
end

local function addAction(parent, text, bg, fg, strokeColor, order, onClick)
	local Wrap = Instance.new("Frame")
	Wrap.Size = UDim2.new(1, 0, 0, 44)
	Wrap.BackgroundTransparency = 1
	Wrap.LayoutOrder = order
	Wrap.Parent = parent

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 34)
	Btn.Position = UDim2.fromOffset(0, 6)
	Btn.BackgroundColor3 = bg
	Btn.AutoButtonColor = false
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 12
	Btn.TextColor3 = fg
	Btn.Text = text
	Btn.Parent = Wrap
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)
	if strokeColor then
		addStroke(Btn, strokeColor, 1)
	end
	attachPress(Btn)
	Btn.Activated:Connect(function()
		if onClick then onClick(Btn) end
	end)
	return Btn
end

-- === ABA QUADRA ===
local PQuadra = Pages.Quadra
addGroup(PQuadra, "Arremesso e robo", 1)

addSwitch(PQuadra, "Auto green no arremesso", "Solta no pico verde mesmo segurando o botao", State.AutoGreen, 2, true, function(v)
	State.AutoGreen = v
	HeroStatus.Text = v and "Auto green ligado" or "Auto green desligado"
	SubStatLbl.Text = string.format("Green %s  /  Bot %s", v and "ON" or "OFF", State.AutoPlay and MODES[State.ModeIdx] or "OFF")
end)

addSwitch(PQuadra, "Bot automatico em quadra", "Ataque inteligente, defesa colada e toco", State.AutoPlay, 3, true, function(v)
	State.AutoPlay = v
	StatusDot.BackgroundColor3 = v and C.Gold or C.Copper
	HeroStatus.Text = v and ("Bot ativo em " .. MODES[State.ModeIdx]) or "Bot em espera"
	SubStatLbl.Text = string.format("Green %s  /  Bot %s", State.AutoGreen and "ON" or "OFF", v and MODES[State.ModeIdx] or "OFF")
end)

-- Seletor de estilo limpo
local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, 0, 0, 44)
ModeRow.BackgroundTransparency = 1
ModeRow.LayoutOrder = 4
ModeRow.Parent = PQuadra

local ModeTitle = Instance.new("TextLabel")
ModeTitle.Size = UDim2.new(1, -124, 1, 0)
ModeTitle.Position = UDim2.fromOffset(6, 0)
ModeTitle.BackgroundTransparency = 1
ModeTitle.Font = Enum.Font.GothamBold
ModeTitle.TextSize = 12
ModeTitle.TextXAlignment = Enum.TextXAlignment.Left
ModeTitle.TextColor3 = C.Text
ModeTitle.Text = "Estilo de jogo"
ModeTitle.Parent = ModeRow

local ModeBtn = Instance.new("TextButton")
ModeBtn.Size = UDim2.fromOffset(108, 26)
ModeBtn.Position = UDim2.new(1, -110, 0.5, -13)
ModeBtn.BackgroundColor3 = C.Surface
ModeBtn.AutoButtonColor = false
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 11
ModeBtn.TextColor3 = C.Gold
ModeBtn.Text = MODES[State.ModeIdx]
ModeBtn.Parent = ModeRow
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 6)
addStroke(ModeBtn, C.BorderHi, 1)
attachPress(ModeBtn)

local ModeRule = Instance.new("Frame")
ModeRule.Size = UDim2.new(1, -8, 0, 1)
ModeRule.Position = UDim2.new(0, 4, 1, -1)
ModeRule.BackgroundColor3 = C.Border
ModeRule.BorderSizePixel = 0
ModeRule.Parent = ModeRow

ModeBtn.Activated:Connect(function()
	State.ModeIdx = (State.ModeIdx % #MODES) + 1
	ModeBtn.Text = MODES[State.ModeIdx]
	HeroStatus.Text = "Estilo selecionado: " .. ModeBtn.Text
	if State.AutoPlay then
		SubStatLbl.Text = string.format("Green %s  /  Bot %s", State.AutoGreen and "ON" or "OFF", MODES[State.ModeIdx])
	end
end)

addSwitch(PQuadra, "Passe inteligente em equipe", "Evita interceptacao e busca colegas abertos", State.SmartPass, 5, false, function(v)
	State.SmartPass = v
	HeroStatus.Text = v and "Passe inteligente ativo" or "Passe manual"
end)

-- === ABA ARMARIO ===
local PArmario = Pages.Armario
addGroup(PArmario, "Visual e pacotes", 1)

addSwitch(PArmario, "Cosmeticos liberados", "Exemplo de interruptor para skins locais", State.UnlockCosm, 2, false, function(v)
	State.UnlockCosm = v
	HeroStatus.Text = v and "Cosmeticos ativados (exemplo)" or "Cosmeticos desativados"
end)

-- Unico botao primario preenchido desta aba
addAction(PArmario, "Simular carga do arremesso", C.Copper, C.Recessed, nil, 3, function(btn)
	local nextCharge = (State.DemoCharge >= 0.78) and 0.35 or (State.TargetPct / 100)
	State.DemoCharge = nextCharge
	TweenService:Create(MeterFill, TWEEN_UI, { Size = UDim2.new(nextCharge, 0, 1, 0) }):Play()
	if nextCharge >= 0.74 then
		State.Greens = State.Greens + 1
		MeterFill.BackgroundColor3 = C.Gold
		HeroGreens.Text = "Greens na sessao: " .. tostring(State.Greens)
		HeroStatus.Text = "Verde simulado no alvo!"
	else
		MeterFill.BackgroundColor3 = C.Copper
		HeroStatus.Text = "Carregando arremesso..."
	end
end)

-- === ABA SISTEMA ===
local PSistema = Pages.Sistema
addGroup(PSistema, "Controles do painel", 1)

local HelpWrap = Instance.new("Frame")
HelpWrap.Size = UDim2.new(1, 0, 0, 42)
HelpWrap.BackgroundTransparency = 1
HelpWrap.LayoutOrder = 2
HelpWrap.Parent = PSistema

local HelpTxt = Instance.new("TextLabel")
HelpTxt.Size = UDim2.new(1, -12, 1, 0)
HelpTxt.Position = UDim2.fromOffset(6, 0)
HelpTxt.BackgroundTransparency = 1
HelpTxt.Font = Enum.Font.Gotham
HelpTxt.TextSize = 11
HelpTxt.TextWrapped = true
HelpTxt.TextXAlignment = Enum.TextXAlignment.Left
HelpTxt.TextColor3 = C.TextMuted
HelpTxt.Text = "Use RightShift para mostrar ou ocultar a interface. Arraste pela barra superior."
HelpTxt.Parent = HelpWrap

addAction(PSistema, "Zerar contador de exemplo", C.Surface, C.Text, C.Border, 3, function()
	State.Greens = 0
	HeroGreens.Text = "Greens na sessao: 0"
	HeroStatus.Text = "Contador zerado"
end)

-- Botao de perigo contido (contorno sutil em vez de bloco vermelho gritante)
addAction(PSistema, "Fechar painel de exemplo", C.DangerBg, C.DangerText, C.DangerLine, 4, function()
	SG:Destroy()
end)

-- Stepper do Hero Shot-Clock
MinusBtn.Activated:Connect(function()
	State.TargetPct = math.clamp(State.TargetPct - 1, 74, 86)
	PctLbl.Text = tostring(State.TargetPct) .. "%"
	TweenService:Create(TargetTick, TWEEN_FAST, { Position = UDim2.new(State.TargetPct / 100, 0, 0.5, 0) }):Play()
	HeroStatus.Text = "Alvo ajustado para " .. PctLbl.Text
end)

PlusBtn.Activated:Connect(function()
	State.TargetPct = math.clamp(State.TargetPct + 1, 74, 86)
	PctLbl.Text = tostring(State.TargetPct) .. "%"
	TweenService:Create(TargetTick, TWEEN_FAST, { Position = UDim2.new(State.TargetPct / 100, 0, 0.5, 0) }):Play()
	HeroStatus.Text = "Alvo ajustado para " .. PctLbl.Text
end)

MinBtn.Activated:Connect(function()
	State.Minimized = not State.Minimized
	Content.Visible = not State.Minimized
	MinBtn.Text = State.Minimized and "+" or "-"
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift and SG.Parent then
		State.Visible = not State.Visible
		if State.Visible then
			MainScale.Scale = 0.96
			Main.Visible = true
			TweenService:Create(MainScale, TWEEN_UI, { Scale = 1 }):Play()
		else
			Main.Visible = false
		end
	end
end)

-- Animacao unica de entrada (scale 0.96 -> 1)
TweenService:Create(MainScale, TWEEN_UI, { Scale = 1 }):Play()
print("[ExampleGUI] UI Design-Engineered carregada.")
