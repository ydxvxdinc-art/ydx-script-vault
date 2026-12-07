-- Standalone UI Template (Sem funcoes de jogo / apenas botoes e visual de exemplo)
-- Keybind: [RightShift] Mostrar/Esconder GUI

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local PlayerGui = LP and LP:FindFirstChildOfClass("PlayerGui")

local UI_NAME = "YdxExampleHubUI"
local uiParent = (gethui and gethui()) or CoreGui or PlayerGui
if not uiParent then return end

local old = uiParent:FindFirstChild(UI_NAME)
if old then
	old:Destroy()
end

-- Estado visual apenas para exemplo dos botoes
local ExampleState = {
	Visible = true,
	Minimized = false,
	Toggle1 = true,
	Toggle2 = false,
	Toggle3 = false,
	ModeIndex = 1,
	SliderValue = 80,
}

local MODES = { "MODO A", "MODO B", "MODO C" }

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = UI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = uiParent

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.fromOffset(330, 390)
Main.Position = UDim2.new(0, 24, 0.5, -195)
Main.BackgroundColor3 = Color3.fromRGB(14, 17, 24)
Main.BorderSizePixel = 0
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local MainStroke = Instance.new("UIStroke", Main)
MainStroke.Color = Color3.fromRGB(46, 214, 138)
MainStroke.Thickness = 1.4
MainStroke.Transparency = 0.35

-- Barra superior (arrastavel)
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
TopBar.BorderSizePixel = 0
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 12)

local TopMask = Instance.new("Frame")
TopMask.Size = UDim2.new(1, 0, 0, 12)
TopMask.Position = UDim2.new(0, 0, 1, -12)
TopMask.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
TopMask.BorderSizePixel = 0
TopMask.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -110, 1, 0)
Title.Position = UDim2.fromOffset(14, 0)
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.TextColor3 = Color3.fromRGB(240, 246, 255)
Title.Text = "EXAMPLE HUB UI"
Title.Parent = TopBar

local HintPill = Instance.new("TextLabel")
HintPill.Size = UDim2.fromOffset(66, 20)
HintPill.Position = UDim2.new(1, -104, 0.5, -10)
HintPill.BackgroundColor3 = Color3.fromRGB(28, 34, 48)
HintPill.Font = Enum.Font.GothamMedium
HintPill.TextSize = 10
HintPill.TextColor3 = Color3.fromRGB(165, 182, 210)
HintPill.Text = "[RShift]"
HintPill.Parent = TopBar
Instance.new("UICorner", HintPill).CornerRadius = UDim.new(0, 6)

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.fromOffset(24, 24)
MinBtn.Position = UDim2.new(1, -32, 0.5, -12)
MinBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 14
MinBtn.TextColor3 = Color3.fromRGB(220, 232, 248)
MinBtn.Text = "-"
MinBtn.Parent = TopBar
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 7)

-- Drag da janela pela TopBar
do
	local dragging = false
	local dragStart, startPos
	TopBar.InputBegan:Connect(function(inp)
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

-- Area de conteudo
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -20, 1, -50)
Content.Position = UDim2.fromOffset(10, 46)
Content.BackgroundTransparency = 1
Content.Parent = Main

-- Barra de abas
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 30)
TabBar.BackgroundColor3 = Color3.fromRGB(20, 24, 34)
TabBar.BorderSizePixel = 0
TabBar.Parent = Content
Instance.new("UICorner", TabBar).CornerRadius = UDim.new(0, 8)

local TabLayout = Instance.new("UIListLayout", TabBar)
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.Padding = UDim.new(0, 4)
TabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
TabLayout.VerticalAlignment = Enum.VerticalAlignment.Center

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -38)
PagesHolder.Position = UDim2.fromOffset(0, 38)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = Content

local Tabs = {}
local Pages = {}

local function selectTab(name)
	for k, page in pairs(Pages) do
		page.Visible = (k == name)
		local btn = Tabs[k]
		if btn then
			btn.BackgroundColor3 = (k == name) and Color3.fromRGB(46, 214, 138) or Color3.fromRGB(26, 31, 44)
			btn.TextColor3 = (k == name) and Color3.fromRGB(10, 16, 20) or Color3.fromRGB(185, 198, 220)
		end
	end
end

local function makePage(name)
	local sf = Instance.new("ScrollingFrame")
	sf.Name = name
	sf.Size = UDim2.fromScale(1, 1)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 3
	sf.ScrollBarImageColor3 = Color3.fromRGB(60, 74, 98)
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Visible = false
	sf.Parent = PagesHolder

	local layout = Instance.new("UIListLayout", sf)
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder

	local pad = Instance.new("UIPadding", sf)
	pad.PaddingTop = UDim.new(0, 2)
	pad.PaddingBottom = UDim.new(0, 6)
	pad.PaddingRight = UDim.new(0, 4)

	Pages[name] = sf
	return sf
end

for idx, name in ipairs({ "MAIN", "EXTRAS", "CONFIG" }) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.333, -3, 1, -4)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Text = name
	btn.LayoutOrder = idx
	btn.AutoButtonColor = false
	btn.Parent = TabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	Tabs[name] = btn
	makePage(name)
	btn.Activated:Connect(function()
		selectTab(name)
	end)
end
selectTab("MAIN")

-- Builders de componentes de exemplo
local function makeSection(parent, text, order)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 14)
	lbl.BackgroundTransparency = 1
	lbl.LayoutOrder = order
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 10
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(122, 142, 170)
	lbl.Text = string.upper(text)
	lbl.Parent = parent
	return lbl
end

local function makeToggle(parent, titleText, subText, initial, order, onChanged)
	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, 0, 0, 44)
	Row.BackgroundColor3 = Color3.fromRGB(21, 25, 35)
	Row.AutoButtonColor = false
	Row.Text = ""
	Row.LayoutOrder = order
	Row.Parent = parent
	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 9)

	local St = Instance.new("UIStroke", Row)
	St.Color = Color3.fromRGB(42, 50, 68)
	St.Thickness = 1

	local L = Instance.new("TextLabel")
	L.Size = UDim2.new(1, -74, 0, 17)
	L.Position = UDim2.fromOffset(12, 6)
	L.BackgroundTransparency = 1
	L.Font = Enum.Font.GothamBold
	L.TextSize = 12
	L.TextXAlignment = Enum.TextXAlignment.Left
	L.TextColor3 = Color3.fromRGB(238, 244, 255)
	L.Text = titleText
	L.Parent = Row

	local S = Instance.new("TextLabel")
	S.Size = UDim2.new(1, -74, 0, 13)
	S.Position = UDim2.fromOffset(12, 24)
	S.BackgroundTransparency = 1
	S.Font = Enum.Font.Gotham
	S.TextSize = 10
	S.TextXAlignment = Enum.TextXAlignment.Left
	S.TextColor3 = Color3.fromRGB(140, 158, 182)
	S.Text = subText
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
			PillLbl.TextColor3 = Color3.fromRGB(10, 16, 20)
			PillLbl.Text = "ON"
			St.Color = Color3.fromRGB(46, 214, 138)
			St.Transparency = 0.45
		else
			Pill.BackgroundColor3 = Color3.fromRGB(42, 48, 64)
			PillLbl.TextColor3 = Color3.fromRGB(165, 178, 200)
			PillLbl.Text = "OFF"
			St.Color = Color3.fromRGB(42, 50, 68)
			St.Transparency = 0
		end
	end
	paint()

	Row.Activated:Connect(function()
		val = not val
		paint()
		if onChanged then
			onChanged(val)
		end
	end)
end

local function makeButton(parent, labelText, bgColor, textColor, order, onClick)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 36)
	Btn.BackgroundColor3 = bgColor
	Btn.Font = Enum.Font.GothamBold
	Btn.TextSize = 12
	Btn.TextColor3 = textColor
	Btn.Text = labelText
	Btn.LayoutOrder = order
	Btn.Parent = parent
	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 9)
	Btn.Activated:Connect(function()
		if onClick then
			onClick(Btn)
		end
	end)
	return Btn
end

-- === ABA 1: MAIN ===
local PMain = Pages.MAIN
makeSection(PMain, "Exemplos de Toggle", 1)

local StatusBanner = Instance.new("TextLabel")
StatusBanner.Size = UDim2.new(1, 0, 0, 28)
StatusBanner.BackgroundColor3 = Color3.fromRGB(18, 22, 31)
StatusBanner.Font = Enum.Font.GothamMedium
StatusBanner.TextSize = 11
StatusBanner.TextColor3 = Color3.fromRGB(80, 245, 165)
StatusBanner.Text = "Status: Pronto (Exemplo visual)"
StatusBanner.LayoutOrder = 2
StatusBanner.Parent = PMain
Instance.new("UICorner", StatusBanner).CornerRadius = UDim.new(0, 8)

makeToggle(PMain, "Toggle Exemplo 1", "Botao liga/desliga de exemplo", ExampleState.Toggle1, 3, function(v)
	ExampleState.Toggle1 = v
	StatusBanner.Text = "Status: Toggle 1 -> " .. (v and "ON" or "OFF")
end)

makeToggle(PMain, "Toggle Exemplo 2", "Outro exemplo de interruptor", ExampleState.Toggle2, 4, function(v)
	ExampleState.Toggle2 = v
	StatusBanner.Text = "Status: Toggle 2 -> " .. (v and "ON" or "OFF")
end)

-- Card Stepper (- / valor / +)
local StepCard = Instance.new("Frame")
StepCard.Size = UDim2.new(1, 0, 0, 40)
StepCard.BackgroundColor3 = Color3.fromRGB(21, 25, 35)
StepCard.BorderSizePixel = 0
StepCard.LayoutOrder = 5
StepCard.Parent = PMain
Instance.new("UICorner", StepCard).CornerRadius = UDim.new(0, 9)

local StepLabel = Instance.new("TextLabel")
StepLabel.Size = UDim2.new(1, -125, 1, 0)
StepLabel.Position = UDim2.fromOffset(12, 0)
StepLabel.BackgroundTransparency = 1
StepLabel.Font = Enum.Font.GothamMedium
StepLabel.TextSize = 11
StepLabel.TextXAlignment = Enum.TextXAlignment.Left
StepLabel.TextColor3 = Color3.fromRGB(220, 232, 248)
StepLabel.Text = "Ajuste Numerico"
StepLabel.Parent = StepCard

local MinusBtn = Instance.new("TextButton")
MinusBtn.Size = UDim2.fromOffset(26, 24)
MinusBtn.Position = UDim2.new(1, -108, 0.5, -12)
MinusBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
MinusBtn.Font = Enum.Font.GothamBold
MinusBtn.TextSize = 14
MinusBtn.TextColor3 = Color3.fromRGB(220, 232, 248)
MinusBtn.Text = "-"
MinusBtn.Parent = StepCard
Instance.new("UICorner", MinusBtn).CornerRadius = UDim.new(0, 6)

local ValLbl = Instance.new("TextLabel")
ValLbl.Size = UDim2.fromOffset(44, 24)
ValLbl.Position = UDim2.new(1, -80, 0.5, -12)
ValLbl.BackgroundTransparency = 1
ValLbl.Font = Enum.Font.GothamBold
ValLbl.TextSize = 12
ValLbl.TextColor3 = Color3.fromRGB(240, 246, 255)
ValLbl.Text = tostring(ExampleState.SliderValue) .. "%"
ValLbl.Parent = StepCard

local PlusBtn = Instance.new("TextButton")
PlusBtn.Size = UDim2.fromOffset(26, 24)
PlusBtn.Position = UDim2.new(1, -34, 0.5, -12)
PlusBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 54)
PlusBtn.Font = Enum.Font.GothamBold
PlusBtn.TextSize = 14
PlusBtn.TextColor3 = Color3.fromRGB(220, 232, 248)
PlusBtn.Text = "+"
PlusBtn.Parent = StepCard
Instance.new("UICorner", PlusBtn).CornerRadius = UDim.new(0, 6)

MinusBtn.Activated:Connect(function()
	ExampleState.SliderValue = math.clamp(ExampleState.SliderValue - 5, 0, 100)
	ValLbl.Text = tostring(ExampleState.SliderValue) .. "%"
	StatusBanner.Text = "Status: Valor -> " .. ValLbl.Text
end)

PlusBtn.Activated:Connect(function()
	ExampleState.SliderValue = math.clamp(ExampleState.SliderValue + 5, 0, 100)
	ValLbl.Text = tostring(ExampleState.SliderValue) .. "%"
	StatusBanner.Text = "Status: Valor -> " .. ValLbl.Text
end)

-- Card seletor ciclico
local ModeCard = Instance.new("Frame")
ModeCard.Size = UDim2.new(1, 0, 0, 40)
ModeCard.BackgroundColor3 = Color3.fromRGB(21, 25, 35)
ModeCard.BorderSizePixel = 0
ModeCard.LayoutOrder = 6
ModeCard.Parent = PMain
Instance.new("UICorner", ModeCard).CornerRadius = UDim.new(0, 9)

local ModeTitle = Instance.new("TextLabel")
ModeTitle.Size = UDim2.new(0.45, 0, 1, 0)
ModeTitle.Position = UDim2.fromOffset(12, 0)
ModeTitle.BackgroundTransparency = 1
ModeTitle.Font = Enum.Font.GothamBold
ModeTitle.TextSize = 12
ModeTitle.TextXAlignment = Enum.TextXAlignment.Left
ModeTitle.TextColor3 = Color3.fromRGB(238, 244, 255)
ModeTitle.Text = "Seletor de Modo"
ModeTitle.Parent = ModeCard

local ModeBtn = Instance.new("TextButton")
ModeBtn.Size = UDim2.fromOffset(120, 26)
ModeBtn.Position = UDim2.new(1, -130, 0.5, -13)
ModeBtn.BackgroundColor3 = Color3.fromRGB(36, 44, 62)
ModeBtn.Font = Enum.Font.GothamBold
ModeBtn.TextSize = 11
ModeBtn.TextColor3 = Color3.fromRGB(80, 245, 165)
ModeBtn.Text = MODES[ExampleState.ModeIndex]
ModeBtn.Parent = ModeCard
Instance.new("UICorner", ModeBtn).CornerRadius = UDim.new(0, 7)

ModeBtn.Activated:Connect(function()
	ExampleState.ModeIndex = (ExampleState.ModeIndex % #MODES) + 1
	ModeBtn.Text = MODES[ExampleState.ModeIndex]
	StatusBanner.Text = "Status: Modo -> " .. ModeBtn.Text
end)

-- === ABA 2: EXTRAS ===
local PExtras = Pages.EXTRAS
makeSection(PExtras, "Botoes de Acao (Exemplo)", 1)

makeToggle(PExtras, "Opcao Extra A", "Apenas visual de exemplo", ExampleState.Toggle3, 2, function(v)
	ExampleState.Toggle3 = v
	StatusBanner.Text = "Status: Extra A -> " .. (v and "ON" or "OFF")
end)

makeButton(PExtras, "BOTAO VERDE EXEMPLO", Color3.fromRGB(46, 214, 138), Color3.fromRGB(10, 16, 20), 3, function()
	StatusBanner.Text = "Status: Botao Verde clicado!"
	print("[ExampleGUI] Botao Verde clicado")
end)

makeButton(PExtras, "BOTAO SECUNDARIO EXEMPLO", Color3.fromRGB(36, 44, 62), Color3.fromRGB(220, 232, 248), 4, function()
	StatusBanner.Text = "Status: Botao Secundario clicado!"
	print("[ExampleGUI] Botao Secundario clicado")
end)

-- === ABA 3: CONFIG ===
local PConfig = Pages.CONFIG
makeSection(PConfig, "Controles do Painel", 1)

local InfoLbl = Instance.new("TextLabel")
InfoLbl.Size = UDim2.new(1, 0, 0, 44)
InfoLbl.BackgroundColor3 = Color3.fromRGB(21, 25, 35)
InfoLbl.Font = Enum.Font.Gotham
InfoLbl.TextSize = 11
InfoLbl.TextWrapped = true
InfoLbl.TextColor3 = Color3.fromRGB(180, 194, 218)
InfoLbl.Text = "[RightShift] Mostra ou esconde o menu\nArraste pela barra superior para mover"
InfoLbl.LayoutOrder = 2
InfoLbl.Parent = PConfig
Instance.new("UICorner", InfoLbl).CornerRadius = UDim.new(0, 9)

makeButton(PConfig, "FECHAR GUI", Color3.fromRGB(185, 55, 70), Color3.fromRGB(255, 240, 242), 3, function()
	ScreenGui:Destroy()
end)

-- Minimizar e atalho RightShift
MinBtn.Activated:Connect(function()
	ExampleState.Minimized = not ExampleState.Minimized
	Content.Visible = not ExampleState.Minimized
	Main.Size = ExampleState.Minimized and UDim2.fromOffset(330, 40) or UDim2.fromOffset(330, 390)
	MinBtn.Text = ExampleState.Minimized and "+" or "-"
end)

UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.RightShift and ScreenGui.Parent then
		ExampleState.Visible = not ExampleState.Visible
		Main.Visible = ExampleState.Visible
	end
end)

print("[ExampleGUI] GUI de exemplo carregada (sem funcoes de jogo).")
