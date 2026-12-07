-- Basketball Duels: Standalone GUI Template (Apenas interface visual de exemplo)
-- Tema: Hardwood Slate & Shot Clock | Keybind: [RightShift] mostrar ou ocultar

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

-- Paleta autoral (Hardwood Slate + Arena Copper + Warm Chalk)
local C = {
	Ink = Color3.fromRGB(22, 20, 18),
	Slate = Color3.fromRGB(31, 28, 24),
	SlateHover = Color3.fromRGB(38, 34, 29),
	Track = Color3.fromRGB(16, 14, 12),
	Line = Color3.fromRGB(51, 46, 40),
	Chalk = Color3.fromRGB(243, 237, 226),
	Ash = Color3.fromRGB(166, 157, 143),
	Copper = Color3.fromRGB(232, 122, 46),
	Gold = Color3.fromRGB(242, 184, 75),
	KnobOff = Color3.fromRGB(82, 75, 66),
	Red = Color3.fromRGB(217, 75, 67),
}

local State = {
	Visible = true,
	Minimized = false,
	AutoGreen = true,
	AutoPlay = false,
	SmartPass = true,
	UnlockCosm = false,
	TargetPct = 80,
	ModeIdx = 1,
	DemoCharge = 0.42,
	Greens = 0,
}

local MODES = { "Smart Pro", "3PT Hunter", "Slasher" }

local SG = Instance.new("ScreenGui")
SG.Name = UI_NAME
SG.ResetOnSpawn = false
SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
SG.Parent = uiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(346, 0)
Main.AutomaticSize = Enum.AutomaticSize.Y
Main.Position = UDim2.new(0, 24, 0.5, -210)
Main.BackgroundColor3 = C.Ink
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.Parent = SG
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 6)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = C.Line
MainStroke.Thickness = 1

local RootList = Instance.new("UIListLayout", Main)
RootList.SortOrder = Enum.SortOrder.LayoutOrder
RootList.Padding = UDim.new(0, 0)

-- 1. Topbar compacta (arrastavel)
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 40)
Header.BackgroundColor3 = C.Slate
Header.BorderSizePixel = 0
Header.LayoutOrder = 1
Header.Parent = Main

local BrandStripe = Instance.new("Frame")
BrandStripe.Size = UDim2.fromOffset(3, 20)
BrandStripe.Position = UDim2.fromOffset(12, 10)
BrandStripe.BackgroundColor3 = C.Copper
BrandStripe.BorderSizePixel = 0
BrandStripe.Parent = Header
Instance.new("UICorner", BrandStripe).CornerRadius = UDim.new(1, 0)

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(1, -138, 1, 0)
TitleLbl.Position = UDim2.fromOffset(22, 0)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 13
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.TextColor3 = C.Chalk
TitleLbl.Text = "Basketball Duels"
TitleLbl.Parent = Header

local HeaderBadge = Instance.new("TextLabel")
HeaderBadge.Size = UDim2.fromOffset(64, 20)
HeaderBadge.Position = UDim2.new(1, -100, 0.5, -10)
HeaderBadge.BackgroundColor3 = C.Track
HeaderBadge.Font = Enum.Font.GothamMedium
HeaderBadge.TextSize = 10
HeaderBadge.TextColor3 = C.Ash
HeaderBadge.Text = "Exemplo"
HeaderBadge.Parent = Header
Instance.new("UICorner", HeaderBadge).CornerRadius = UDim.new(0, 4)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 22)
MinBtn.Position = UDim2.new(1, -30, 0.5, -11)
MinBtn.BackgroundColor3 = C.Track
MinBtn.AutoButtonColor = false
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = C.Chalk
MinBtn.Text = "-"
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

local HeaderRule = Instance.new("Frame")
HeaderRule.Size = UDim2.new(1, 0, 0, 1)
HeaderRule.Position = UDim2.new(0, 0, 1, -1)
HeaderRule.BackgroundColor3 = C.Line
HeaderRule.BorderSizePixel = 0
HeaderRule.Parent = Header

-- Arrastar painel pela barra superior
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

-- Corpo principal
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0, 0)
Content.AutomaticSize = Enum.AutomaticSize.Y
Content.BackgroundTransparency = 1
Content.LayoutOrder = 2
Content.Parent = Main

local ContentList = Instance.new("UIListLayout", Content)
ContentList.SortOrder = Enum.SortOrder.LayoutOrder
ContentList.Padding = UDim.new(0, 0)

-- 2. HERO ELEMENT: Barra de Timing Shot-Clock (elemento de destaque unico)
local HeroWrap = Instance.new("Frame")
HeroWrap.Size = UDim2.new(1, 0, 0, 74)
HeroWrap.BackgroundColor3 = C.Slate
HeroWrap.BorderSizePixel = 0
HeroWrap.LayoutOrder = 1
HeroWrap.Parent = Content

local HeroPad = Instance.new("UIPadding", HeroWrap)
HeroPad.PaddingLeft = UDim.new(0, 14)
HeroPad.PaddingRight = UDim.new(0, 14)
HeroPad.PaddingTop = UDim.new(0, 10)
HeroPad.PaddingBottom = UDim.new(0, 10)

local HeroStatus = Instance.new("TextLabel")
HeroStatus.Size = UDim2.new(1, -126, 0, 16)
HeroStatus.Position = UDim2.fromOffset(0, 0)
HeroStatus.BackgroundTransparency = 1
HeroStatus.Font = Enum.Font.GothamBold
HeroStatus.TextSize = 12
HeroStatus.TextXAlignment = Enum.TextXAlignment.Left
HeroStatus.TextColor3 = C.Chalk
HeroStatus.Text = "Ponto verde configurado"
HeroStatus.Parent = HeroWrap

local HeroSub = Instance.new("TextLabel")
HeroSub.Size = UDim2.new(1, -126, 0, 14)
HeroSub.Position = UDim2.fromOffset(0, 18)
HeroSub.BackgroundTransparency = 1
HeroSub.Font = Enum.Font.Gotham
HeroSub.TextSize = 10
HeroSub.TextXAlignment = Enum.TextXAlignment.Left
HeroSub.TextColor3 = C.Ash
HeroSub.Text = "Acertos na sessao: 0"
HeroSub.Parent = HeroWrap

-- Controle numerico estilo placar (Oswald)
local StepCluster = Instance.new("Frame")
StepCluster.Size = UDim2.fromOffset(118, 28)
StepCluster.Position = UDim2.new(1, -118, 0, 2)
StepCluster.BackgroundTransparency = 1
StepCluster.Parent = HeroWrap

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.fromOffset(24, 24)
MinusBtn.Position = UDim2.fromOffset(0, 2)
MinusBtn.BackgroundColor3 = C.Track
MinusBtn.AutoButtonColor = false
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
MinusBtn.TextColor3 = C.Chalk
MinusBtn.Text = "-"
MinusBtn.Parent = StepCluster
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 4)

local PctLbl = Instance.new("TextLabel")
PctLbl.Size = UDim2.fromOffset(58, 28)
PctLbl.Position = UDim2.fromOffset(30, 0)
PctLbl.BackgroundTransparency = 1
PctLbl.Font = Enum.Font.Oswald
PctLbl.TextSize = 20
PctLbl.TextColor3 = C.Gold
PctLbl.Text = tostring(State.TargetPct) .. "%"
PctLbl.Parent = StepCluster

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.fromOffset(24, 24)
PlusBtn.Position = UDim2.fromOffset(94, 2)
PlusBtn.BackgroundColor3 = C.Track
PlusBtn.AutoButtonColor = false
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
PlusBtn.TextColor3 = C.Chalk
PlusBtn.Text = "+"
PlusBtn.Parent = StepCluster
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 4)

-- Trilha do medidor de timing
local MeterTrack = Instance.new("Frame")
MeterTrack.Size = UDim2.new(1, 0, 0, 8)
MeterTrack.Position = UDim2.new(0, 0, 1, -10)
MeterTrack.BackgroundColor3 = C.Track
MeterTrack.BorderSizePixel = 0
MeterTrack.Parent = HeroWrap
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

local HeroRule = Instance.new("Frame")
HeroRule.Size = UDim2.new(1, 0, 0, 1)
HeroRule.BackgroundColor3 = C.Line
HeroRule.BorderSizePixel = 0
HeroRule.LayoutOrder = 2
HeroRule.Parent = Content

-- 3. Barra de abas com indicador deslizante
local TabStrip = Instance.new("Frame")
TabStrip.Size = UDim2.new(1, 0, 0, 34)
TabStrip.BackgroundColor3 = C.Ink
TabStrip.BorderSizePixel = 0
TabStrip.LayoutOrder = 3
TabStrip.Parent = Content

local TabIndicator = Instance.new("Frame")
TabIndicator.Size = UDim2.new(0.333, -16, 0, 2)
TabIndicator.Position = UDim2.new(0, 8, 1, -2)
TabIndicator.BackgroundColor3 = C.Copper
TabIndicator.BorderSizePixel = 0
TabIndicator.ZIndex = 3
TabIndicator.Parent = TabStrip

local TabStripRule = Instance.new("Frame")
TabStripRule.Size = UDim2.new(1, 0, 0, 1)
TabStripRule.Position = UDim2.new(0, 0, 1, -1)
TabStripRule.BackgroundColor3 = C.Line
TabStripRule.BorderSizePixel = 0
TabStripRule.Parent = TabStrip

local TAB_NAMES = { "Quadra", "Armario", "Sistema" }
local TabBtns = {}
local Pages = {}
local ActiveTab = "Quadra"

local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, 0, 0, 0)
PagesContainer.AutomaticSize = Enum.AutomaticSize.Y
PagesContainer.BackgroundTransparency = 1
PagesContainer.LayoutOrder = 4
PagesContainer.Parent = Content

local function makePage(name)
	local f = Instance.new("Frame")
	f.Name = name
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

local function selectTab(name)
	ActiveTab = name
	local idx = table.find(TAB_NAMES, name) or 1
	for tName, btn in pairs(TabBtns) do
		local isAct = (tName == name)
		btn.TextColor3 = isAct and C.Chalk or C.Ash
		btn.Font = isAct and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end
	for pName, page in pairs(Pages) do
		page.Visible = (pName == name)
	end
	TweenService:Create(TabIndicator, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Position = UDim2.new((idx - 1) / #TAB_NAMES, 8, 1, -2),
	}):Play()
end

for idx, name in ipairs(TAB_NAMES) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1 / #TAB_NAMES, 0, 1, 0)
	btn.Position = UDim2.new((idx - 1) / #TAB_NAMES, 0, 0, 0)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.TextSize = 12
	btn.Text = name
	btn.Parent = TabStrip
	TabBtns[name] = btn
	makePage(name)
	btn.Activated:Connect(function()
		selectTab(name)
	end)
end
selectTab("Quadra")

-- Construtores limpos com divisor hairline (sem caixas repetitivas)
local function addHairline(parent, order)
	local rule = Instance.new("Frame")
	rule.Size = UDim2.new(1, -28, 0, 1)
	rule.BackgroundColor3 = C.Line
	rule.BorderSizePixel = 0
	rule.LayoutOrder = order
	rule.Parent = parent
end

local function addGroupLabel(parent, title, order)
	local wrap = Instance.new("Frame")
	wrap.Size = UDim2.new(1, 0, 0, 26)
	wrap.BackgroundTransparency = 1
	wrap.LayoutOrder = order
	wrap.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -28, 1, 0)
	lbl.Position = UDim2.fromOffset(14, 4)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = C.Copper
	lbl.Text = title
	lbl.Parent = wrap
end

local function addSwitchRow(parent, title, desc, initial, order, onToggle)
	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, 0, 0, 50)
	Row.BackgroundColor3 = C.Ink
	Row.AutoButtonColor = false
	Row.Text = ""
	Row.LayoutOrder = order
	Row.Parent = parent

	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, -82, 0, 18)
	L.Position = UDim2.fromOffset(14, 7)
	L.BackgroundTransparency = 1
	L.Font = Enum.Font.GothamBold
	L.TextSize = 12
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.TextColor3 = C.Chalk
	L.Text = title
	L.Parent = Row

	local S = Instance.new("TextLabel")
	S.Size = UDim2.new(1, -82, 0, 14)
	S.Position = UDim2.fromOffset(14, 26)
	S.BackgroundTransparency = 1
	S.Font = Enum.Font.Gotham
	S.TextSize = 10
	S.TextXAlignment = Enum.TextXAlignment.Left
	S.TextColor3 = C.Ash
	S.Text = desc
	S.Parent = Row

	local Track = Instance.new("Frame")
	Track.Size = UDim2.fromOffset(42, 20)
	Track.Position = UDim2.new(1, -56, 0.5, -10)
	Track.BorderSizePixel = 0
	Track.Parent = Row
	Instance.new("UICorner", Track).CornerRadius = UDim.new(1, 0)

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.fromOffset(14, 14)
	Knob.BorderSizePixel = 0
	Knob.BackgroundColor3 = C.Chalk
	Knob.Parent = Track
	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local Rule = Instance.new("Frame")
	Rule.Size = UDim2.new(1, -28, 0, 1)
	Rule.Position = UDim2.new(0, 14, 1, -1)
	Rule.BackgroundColor3 = C.Line
	Rule.BorderSizePixel = 0
	Rule.Parent = Row

	local val = initial
	local function paint(instant)
		local targetColor = val and C.Copper or C.KnobOff
		local targetPos = val and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
		if instant then
			Track.BackgroundColor3 = targetColor
			Knob.Position = targetPos
		else
			TweenService:Create(Track, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundColor3 = targetColor,
			}):Play()
			TweenService:Create(Knob, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				Position = targetPos,
			}):Play()
		end
	end
	paint(true)

	Row.MouseEnter:Connect(function()
		Row.BackgroundColor3 = C.SlateHover
	end)
	Row.MouseLeave:Connect(function()
		Row.BackgroundColor3 = C.Ink
	end)
	Row.Activated:Connect(function()
		val = not val
		paint(false)
		if onToggle then onToggle(val) end
	end)
end

local function addActionBtn(parent, text, fillColor, textColor, order, onClick)
	local Wrap = Instance.new("Frame")
	Wrap.Size = UDim2.new(1, 0, 0, 48)
	Wrap.BackgroundTransparency = 1
	Wrap.LayoutOrder = order
	Wrap.Parent = parent

	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, -28, 0, 34)
	Btn.Position = UDim2.fromOffset(14, 7)
	Btn.BackgroundColor3 = fillColor
	Btn.AutoButtonColor = false
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 12
	Btn.TextColor3 = textColor
	Btn.Text = text
	Btn.Parent = Wrap
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)

	Btn.Activated:Connect(function()
		if onClick then onClick(Btn) end
	end)
	return Btn
end

-- === ABA QUADRA ===
local PQuadra = Pages.Quadra
addGroupLabel(PQuadra, "Arremesso e robo", 1)

addSwitchRow(PQuadra, "Auto green no arremesso", "Solta no pico exato mesmo segurando o botao", State.AutoGreen, 2, function(v)
	State.AutoGreen = v
	HeroStatus.Text = v and "Auto green ligado" or "Auto green desligado"
end)

addSwitchRow(PQuadra, "Bot automatico em quadra", "Ataque, defesa fechada, toco e roubo", State.AutoPlay, 3, function(v)
	State.AutoPlay = v
	HeroStatus.Text = v and ("Bot ativo em " .. MODES[State.ModeIdx]) or "Bot em espera"
end)

-- Seletor de estilo em linha limpa
local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, 0, 0, 48)
ModeRow.BackgroundTransparency = 1
ModeRow.LayoutOrder = 4
ModeRow.Parent = PQuadra

local ModeTitle = Instance.new("TextLabel")
ModeTitle.Size = UDim2.new(1, -138, 1, 0)
ModeTitle.Position = UDim2.fromOffset(14, 0)
ModeTitle.BackgroundTransparency = 1
ModeTitle.Font = Enum.Font.GothamBold
ModeTitle.TextSize = 12
ModeTitle.TextXAlignment = Enum.TextXAlignment.Left
ModeTitle.TextColor3 = C.Chalk
ModeTitle.Text = "Estilo de jogo do bot"
ModeTitle.Parent = ModeRow

local ModeBtn = Instance.new("TextButton")
ModeBtn.Size = UDim2.fromOffset(112, 26)
ModeBtn.Position = UDim2.new(1, -126, 0.5, -13)
ModeBtn.BackgroundColor3 = C.Slate
ModeBtn.AutoButtonColor = false
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 11
ModeBtn.TextColor3 = C.Gold
ModeBtn.Text = MODES[State.ModeIdx]
ModeBtn.Parent = ModeRow
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 5)
local ModeStroke = Instance.new("UIStroke", ModeBtn)
ModeStroke.Color = C.Line
ModeStroke.Thickness = 1

local ModeRule = Instance.new("Frame")
ModeRule.Size = UDim2.new(1, -28, 0, 1)
ModeRule.Position = UDim2.new(0, 14, 1, -1)
ModeRule.BackgroundColor3 = C.Line
ModeRule.BorderSizePixel = 0
ModeRule.Parent = ModeRow

ModeBtn.Activated:Connect(function()
	State.ModeIdx = (State.ModeIdx % #MODES) + 1
	ModeBtn.Text = MODES[State.ModeIdx]
	HeroStatus.Text = "Estilo trocado para " .. ModeBtn.Text
end)

addSwitchRow(PQuadra, "Passe inteligente em equipe", "Evita interceptacao e acha colegas livres", State.SmartPass, 5, function(v)
	State.SmartPass = v
	HeroStatus.Text = v and "Passe inteligente ligado" or "Passe manual"
end)

-- === ABA ARMARIO ===
local PArmario = Pages.Armario
addGroupLabel(PArmario, "Visual e pacotes", 1)

addSwitchRow(PArmario, "Cosmeticos liberados", "Exemplo de interruptor para skins e efeitos", State.UnlockCosm, 2, function(v)
	State.UnlockCosm = v
	HeroStatus.Text = v and "Cosmeticos ativados (exemplo)" or "Cosmeticos desativados"
end)

addActionBtn(PArmario, "Simular abertura de pacote", C.Copper, C.Track, 3, function(btn)
	State.Greens = State.Greens + 1
	HeroSub.Text = "Acertos na sessao: " .. tostring(State.Greens)
	HeroStatus.Text = "Acao de exemplo executada"
	btn.Text = "Acao executada!"
	task.delay(1.0, function()
		if btn and btn.Parent then
			btn.Text = "Simular abertura de pacote"
		end
	end)
end)

-- === ABA SISTEMA ===
local PSistema = Pages.Sistema
addGroupLabel(PSistema, "Controles do painel", 1)

local HelpWrap = Instance.new("Frame")
HelpWrap.Size = UDim2.new(1, 0, 0, 48)
HelpWrap.BackgroundTransparency = 1
HelpWrap.LayoutOrder = 2
HelpWrap.Parent = PSistema

local HelpTxt = Instance.new("TextLabel")
HelpTxt.Size = UDim2.new(1, -28, 1, 0)
HelpTxt.Position = UDim2.fromOffset(14, 0)
HelpTxt.BackgroundTransparency = 1
HelpTxt.Font = Enum.Font.Gotham
HelpTxt.TextSize = 11
HelpTxt.TextWrapped = true
HelpTxt.TextXAlignment = Enum.TextXAlignment.Left
HelpTxt.TextColor3 = C.Ash
HelpTxt.Text = "Use RightShift para ocultar o painel ou arraste pela barra de titulo."
HelpTxt.Parent = HelpWrap

addActionBtn(PSistema, "Fechar painel de exemplo", C.Red, C.Chalk, 3, function()
	SG:Destroy()
end)

-- Stepper do Hero Shot-Clock
MinusBtn.Activated:Connect(function()
	State.TargetPct = math.clamp(State.TargetPct - 1, 74, 86)
	PctLbl.Text = tostring(State.TargetPct) .. "%"
	TweenService:Create(TargetTick, TweenInfo.new(0.12), {
		Position = UDim2.new(State.TargetPct / 100, 0, 0.5, 0),
	}):Play()
	HeroStatus.Text = "Alvo ajustado para " .. PctLbl.Text
end)

PlusBtn.Activated:Connect(function()
	State.TargetPct = math.clamp(State.TargetPct + 1, 74, 86)
	PctLbl.Text = tostring(State.TargetPct) .. "%"
	TweenService:Create(TargetTick, TweenInfo.new(0.12), {
		Position = UDim2.new(State.TargetPct / 100, 0, 0.5, 0),
	}):Play()
	HeroStatus.Text = "Alvo ajustado para " .. PctLbl.Text
end)

-- Minimizar / Expandir
MinBtn.Activated:Connect(function()
	State.Minimized = not State.Minimized
	Content.Visible = not State.Minimized
	MinBtn.Text = State.Minimized and "+" or "-"
end)

-- Atalho RightShift
UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift and SG.Parent then
		State.Visible = not State.Visible
		Main.Visible = State.Visible
	end
end)

print("[ExampleGUI] Courtside UI de exemplo carregada.")
