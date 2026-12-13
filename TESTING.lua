local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local registerImpact = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("PlayerCharacter").Update:WaitForChild("RegisterImpact")
local tbl = {}

local function fn(arg)
	tbl[#tbl + 1] = arg
	return arg
end

local Toggles = {}
local Options = {}
local tbl2 = { parried = 0, blocked = 0, missed = 0 }

local function fn2(arg)
	local v4 = Toggles[arg]
	return v4 and v4.Value
end

local function fn3(arg, arg2)
	local v4 = Options[arg]
	if v4 and v4.Value ~= nil then
		return v4.Value
	end
	return arg2
end

-- ==========================================
-- KERRHUB UI SETUP & NOTIFICATIONS
-- ==========================================
local TargetGui = (gethui and gethui()) or CoreGui
if TargetGui:FindFirstChild("KerrHubUI") then
	TargetGui.KerrHubUI:Destroy()
end

local Theme = {
	MainBg = Color3.fromRGB(11, 12, 16),
	SidebarBg = Color3.fromRGB(14, 15, 20),
	ElementBg = Color3.fromRGB(18, 20, 27),
	Border = Color3.fromRGB(28, 31, 41),
	Accent = Color3.fromRGB(64, 118, 245),
	TextPrimary = Color3.fromRGB(240, 242, 248),
	TextSecondary = Color3.fromRGB(145, 150, 165),
	TextMuted = Color3.fromRGB(95, 100, 115),
}

local LOGO_URL = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/2f08b843f04c28f61a85d3f16544539e.jpg"

local function GetImageAsset(url, fileName)
	if writefile and getcustomasset then
		local ok, data = pcall(function()
			return game:HttpGet(url)
		end)
		if ok and data and #data > 0 then
			local savedOk = pcall(function()
				writefile(fileName, data)
			end)
			if savedOk then
				local assetOk, assetId = pcall(getcustomasset, fileName)
				if assetOk and assetId then
					return assetId
				end
			end
		end
	end
	return url
end

local LogoAssetId = GetImageAsset(LOGO_URL, "kerr_hub_toggle_logo.jpg")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KerrHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = TargetGui

local NotifHolder = Instance.new("Frame")
NotifHolder.Name = "Notifications"
NotifHolder.Size = UDim2.new(0, 260, 1, -24)
NotifHolder.Position = UDim2.new(1, -272, 0, 12)
NotifHolder.BackgroundTransparency = 1
NotifHolder.Parent = ScreenGui

local NotifLayout = Instance.new("UIListLayout")
NotifLayout.SortOrder = Enum.SortOrder.LayoutOrder
NotifLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifLayout.Padding = UDim.new(0, 6)
NotifLayout.Parent = NotifHolder

local UI = { Unloaded = false }
function UI:Notify(text, duration)
	if self.Unloaded or not ScreenGui.Parent then
		return
	end
	duration = duration or 2.5

	local Card = Instance.new("Frame")
	Card.Size = UDim2.new(1, 0, 0, 34)
	Card.BackgroundColor3 = Theme.SidebarBg
	Card.BorderSizePixel = 0
	Card.Parent = NotifHolder

	Instance.new("UICorner", Card).CornerRadius = UDim.new(0, 6)
	local Stroke = Instance.new("UIStroke", Card)
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1

	local Bar = Instance.new("Frame")
	Bar.Size = UDim2.new(0, 3, 1, -10)
	Bar.Position = UDim2.new(0, 6, 0, 5)
	Bar.BackgroundColor3 = Theme.Accent
	Bar.BorderSizePixel = 0
	Bar.Parent = Card
	Instance.new("UICorner", Bar).CornerRadius = UDim.new(1, 0)

	local Msg = Instance.new("TextLabel")
	Msg.Size = UDim2.new(1, -20, 1, 0)
	Msg.Position = UDim2.new(0, 15, 0, 0)
	Msg.BackgroundTransparency = 1
	Msg.Text = tostring(text)
	Msg.Font = Enum.Font.GothamMedium
	Msg.TextSize = 11
	Msg.TextColor3 = Theme.TextPrimary
	Msg.TextXAlignment = Enum.TextXAlignment.Left
	Msg.TextTruncate = Enum.TextTruncate.AtEnd
	Msg.Parent = Card

	task.delay(duration, function()
		if Card and Card.Parent then
			TweenService:Create(Card, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(Msg, TweenInfo.new(0.2), { TextTransparency = 1 }):Play()
			TweenService:Create(Bar, TweenInfo.new(0.2), { BackgroundTransparency = 1 }):Play()
			TweenService:Create(Stroke, TweenInfo.new(0.2), { Transparency = 1 }):Play()
			task.wait(0.22)
			if Card then
				Card:Destroy()
			end
		end
	end)
end

-- ==========================================
-- DUELING GROUNDS CORE LOGIC (PRESERVED)
-- ==========================================
local CharacterController = nil

pcall(function()
	CharacterController = require(ReplicatedStorage.Controllers.CharacterController)
end)

local function fn4()
	if not CharacterController then
		return nil
	end
	local ok, result = pcall(CharacterController.GetLocalCharacterHandler, CharacterController)
	if ok and type(result) == "table" and result.ActionManager then
		return result
	end
	return nil
end

local function fn5(arg)
	return arg and arg.IsParrying == true
end

local flag = false

local function fn6(arg)
	local v4 = fn4()
	if not v4 then
		return
	end

	if fn5(v4) then
		return
	end
	local actionManager = v4.ActionManager
	local isParrying = v4.IsParrying
	v4.IsParrying = true
	flag = true

	task.spawn(function()
		local n = os.clock() + 0.6

		while true do
			RunService.Heartbeat:Wait()
			if not (not (actionManager and actionManager.UnresolvedImpacts and actionManager.UnresolvedImpacts[arg] ~= nil) or os.clock() > n) then
				continue
			end
			break
		end

		local v5 = fn4()

		if v5 == v4 and v5.IsParrying == true then
			v5.IsParrying = isParrying
		end

		flag = false
	end)
end

fn(registerImpact.OnClientEvent:Connect(function(arg, arg2)
	if not fn2("AP_Enabled") then
		return
	end

	if type(arg) ~= "number" and type(arg) ~= "string" then
		return
	end

	if type(arg2) == "table" and arg2.sourceModule == nil then
		return
	end
	local n = math.random() * 100
	if fn3("AP_Chance", 100) < n then
		tbl2.missed = tbl2.missed + 1
		return
	end
	tbl2.parried = tbl2.parried + 1
	fn6(arg)

	if fn2("AP_Notify") and UI then
		UI:Notify("Parried impact #" .. tostring(arg), 1)
	end
end))

local function fn7(arg)
	local v4 = fn4()
	if not v4 then
		return
	end
	local actionManager = v4.ActionManager
	local isDodging = v4.IsDodging
	v4.IsDodging = true

	task.spawn(function()
		local n = os.clock() + 0.6

		while true do
			RunService.Heartbeat:Wait()
			if not (not (actionManager and actionManager.UnresolvedImpacts and actionManager.UnresolvedImpacts[arg] ~= nil) or os.clock() > n) then
				continue
			end
			break
		end

		local v5 = fn4()

		if v5 == v4 and v5.IsDodging == true then
			v5.IsDodging = isDodging
		end
	end)
end

fn(registerImpact.OnClientEvent:Connect(function(arg)
	if not fn2("GM_Enabled") then
		return
	end

	if type(arg) ~= "number" and type(arg) ~= "string" then
		return
	end
	fn7(arg)
end))

local tbl3 = {
	Katana = {
		"DefaultKatana",
		"BloodlusterKatana",
		"DeepBlueKatana",
		"DarkMatterKatana",
		"ChristmasKatana",
		"FlamingKatana",
		"ChampionKatana",
	},
	Daggers = {
		"DefaultDaggers",
		"CrimsonFangsDaggers",
		"BronzeViperDaggers",
		"DarkMatterDaggers",
		"ChristmasDaggers",
		"GoldenDaggers",
	},
	Naginata = {
		"DefaultNaginata",
		"SerpentSlayerNaginata",
		"DeepBlueNaginata",
		"DarkMatterNaginata",
		"ChristmasNaginata",
	},
	Gauntlets = { "DefaultGauntlets", "GoldenGauntlets", "BloodlusterGauntlets" },
	Kusarigama = { "DefaultKusarigama", "MagmaKusarigama", "BronzeViperKusarigama", "CelestialKusarigama" },
	Warhammer = {
		"DefaultWarhammer",
		"IcebornWarhammer",
		"DarkMatterWarhammer",
		"ViperWarhammer",
		"SoulEaterWarhammer",
	},
	CurvedBlades = { "DefaultCurvedBlades", "ScorchflowerCurvedBlades" },
	BoStaff = { "DefaultBoStaff" },
}

local tbl4 = {}
local tbl5 = {}

for k, v4 in pairs(tbl3) do
	table.sort(v4)
	tbl5[#tbl5 + 1] = k

	for _, v5 in ipairs(v4) do
		tbl4[v5] = k
	end
end

table.sort(tbl5)
local requestSetCurrentWeapon = ReplicatedStorage.Remotes:WaitForChild("WeaponInventory"):WaitForChild("Request_SetCurrentWeapon")
local skinApplied = "DefaultKatana"

local function fn8(arg, arg2)
	return arg:gsub(arg2, "")
end

local function fn9(arg, currentCosmetic)
	local cosmetics = arg.WeaponInfo and arg.WeaponInfo.Cosmetics and arg.WeaponInfo.Cosmetics[currentCosmetic]
	if not cosmetics then
		return false
	end
	local module = require(cosmetics)
	if type(module) ~= "table" or not module.WeaponModel then
		return false
	end
	local clone = module.WeaponModel:Clone()

	for _, descendant in ipairs(clone:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.CanTouch = false
			descendant.Massless = true
		end
	end

	local parent = arg.WeaponModel and arg.WeaponModel.Parent or arg.WeaponInstance

	if arg.WeaponModel then
		pcall(function()
			arg.WeaponModel:Destroy()
		end)
	end

	local blade = clone:FindFirstChild("Blade")
	local trail = blade and blade:FindFirstChild("Trail") or nil
	local ultimateTrail = blade and blade:FindFirstChild("UltimateTrail") or nil

	if trail then
		pcall(function()
			trail:SetAttribute("WidthScale", trail.WidthScale)
			trail:SetAttribute("MaxLength", trail.MaxLength)
			trail.Enabled = false
		end)
	end

	if ultimateTrail then
		pcall(function()
			ultimateTrail:SetAttribute("WidthScale", ultimateTrail.WidthScale)
			ultimateTrail:SetAttribute("MaxLength", ultimateTrail.MaxLength)
			ultimateTrail.Enabled = false
		end)
	end

	clone.Parent = parent
	arg.WeaponModel = clone
	arg.Blade = blade
	arg.Trail = trail
	arg.UltimateTrail = ultimateTrail
	arg.CurrentCosmetic = currentCosmetic
	arg.CosmeticInfo = module
	return true
end

local function fn10()
	local v4 = fn4()
	local equippedWeaponHandler = v4 and v4:GetEquippedWeaponHandler()
	if not equippedWeaponHandler then
		return false
	end
	local v5 = tbl4[skinApplied]
	if not v5 then
		return false
	end
	local v6 = fn8(skinApplied, v5)
	if equippedWeaponHandler.CurrentCosmetic == v6 then
		return true
	end
	local flag2 = false
	local flag3 = false

	local thread = coroutine.create(function()
		flag3 = pcall(fn9, equippedWeaponHandler, v6)
		flag2 = true
	end)

	pcall(setthreadcontext, thread, 8)
	pcall(coroutine.resume, thread)
	local n = os.clock() + 2

	while not flag2 and os.clock() < n do
		task.wait()
	end

	return flag3
end

fn(RunService.Heartbeat:Connect(function()
	if not fn2("CS_Apply") then
		return
	end
	local v4 = fn4()
	if not v4 then
		return
	end
	local v5 = tbl4[skinApplied]
	if not v5 or v4.EquippedWeapon ~= v5 then
		return
	end
	local equippedWeaponHandler = v4:GetEquippedWeaponHandler()

	if equippedWeaponHandler then
		local v6 = fn8(skinApplied, v5)

		if equippedWeaponHandler.CurrentCosmetic ~= v6 then
			pcall(function()
				fn9(equippedWeaponHandler, v6)
			end)
		end
	end
end))

-- ==========================================
-- MAIN FRAME & SIDEBAR
-- ==========================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 680, 0, 440)
MainFrame.Position = UDim2.new(0.5, -340, 0.5, -220)
MainFrame.BackgroundColor3 = Theme.MainBg
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Theme.Border
MainStroke.Thickness = 1

local MainScale = Instance.new("UIScale")
MainScale.Name = "MainUIScale"
MainScale.Scale = 1
MainScale.Parent = MainFrame

local OpenBtn = Instance.new("ImageButton")
OpenBtn.Name = "ToggleBtn"
OpenBtn.Size = UDim2.new(0, 72, 0, 72)
OpenBtn.Position = UDim2.new(0, 18, 0.5, -36)
OpenBtn.BackgroundColor3 = Theme.SidebarBg
OpenBtn.Image = LogoAssetId
OpenBtn.ScaleType = Enum.ScaleType.Crop
OpenBtn.AutoButtonColor = false
OpenBtn.Parent = ScreenGui

Instance.new("UICorner", OpenBtn).CornerRadius = UDim.new(1, 0)
local OpenStroke = Instance.new("UIStroke", OpenBtn)
OpenStroke.Color = Theme.Accent
OpenStroke.Thickness = 2

OpenBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

local MenuToggleKey = Enum.KeyCode.RightShift
fn(UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then
		return
	end
	if typeof(MenuToggleKey) == "EnumItem" then
		if input.KeyCode == MenuToggleKey or input.UserInputType == MenuToggleKey then
			MainFrame.Visible = not MainFrame.Visible
		end
	end
end))

local function MakeDraggable(dragHandle, targetFrame)
	local dragging, dragInput, dragStart, startPos
	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	fn(UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end))
end

MakeDraggable(MainFrame, MainFrame)
MakeDraggable(OpenBtn, OpenBtn)

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 165, 1, 0)
Sidebar.BackgroundColor3 = Theme.SidebarBg
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
SidebarDivider.Position = UDim2.new(1, -1, 0, 0)
SidebarDivider.BackgroundColor3 = Theme.Border
SidebarDivider.BorderSizePixel = 0
SidebarDivider.Parent = Sidebar

local BrandHolder = Instance.new("Frame")
BrandHolder.Name = "BrandHolder"
BrandHolder.Size = UDim2.new(1, 0, 0, 62)
BrandHolder.BackgroundTransparency = 1
BrandHolder.Parent = Sidebar

local BrandLayout = Instance.new("UIListLayout")
BrandLayout.FillDirection = Enum.FillDirection.Horizontal
BrandLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
BrandLayout.VerticalAlignment = Enum.VerticalAlignment.Center
BrandLayout.SortOrder = Enum.SortOrder.LayoutOrder
BrandLayout.Padding = UDim.new(0, 5)
BrandLayout.Parent = BrandHolder

local BrandKerr = Instance.new("TextLabel")
BrandKerr.Name = "BrandKerr"
BrandKerr.Size = UDim2.new(0, 0, 0, 30)
BrandKerr.AutomaticSize = Enum.AutomaticSize.X
BrandKerr.BackgroundTransparency = 1
BrandKerr.Text = "KERR"
BrandKerr.Font = Enum.Font.GothamBlack
BrandKerr.TextSize = 22
BrandKerr.TextColor3 = Theme.Accent
BrandKerr.LayoutOrder = 1
BrandKerr.Parent = BrandHolder

local BrandHub = Instance.new("TextLabel")
BrandHub.Name = "BrandHub"
BrandHub.Size = UDim2.new(0, 0, 0, 30)
BrandHub.AutomaticSize = Enum.AutomaticSize.X
BrandHub.BackgroundTransparency = 1
BrandHub.Text = "HUB"
BrandHub.Font = Enum.Font.GothamBlack
BrandHub.TextSize = 22
BrandHub.TextColor3 = Theme.TextPrimary
BrandHub.LayoutOrder = 2
BrandHub.Parent = BrandHolder

local TabList = Instance.new("ScrollingFrame")
TabList.Size = UDim2.new(1, 0, 1, -66)
TabList.Position = UDim2.new(0, 0, 0, 62)
TabList.BackgroundTransparency = 1
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 0
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.Parent = Sidebar

local TabListLayout = Instance.new("UIListLayout")
TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabListLayout.Padding = UDim.new(0, 4)
TabListLayout.Parent = TabList

local TabListPad = Instance.new("UIPadding")
TabListPad.PaddingLeft = UDim.new(0, 14)
TabListPad.PaddingRight = UDim.new(0, 14)
TabListPad.Parent = TabList

local RightContainer = Instance.new("Frame")
RightContainer.Name = "RightContainer"
RightContainer.Size = UDim2.new(1, -165, 1, 0)
RightContainer.Position = UDim2.new(0, 165, 0, 0)
RightContainer.BackgroundTransparency = 1
RightContainer.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundTransparency = 1
TopBar.Parent = RightContainer

local SubTabLabel = Instance.new("TextLabel")
SubTabLabel.Size = UDim2.new(0, 260, 1, 0)
SubTabLabel.Position = UDim2.new(0, 18, 0, 0)
SubTabLabel.BackgroundTransparency = 1
SubTabLabel.Text = "Combat"
SubTabLabel.Font = Enum.Font.GothamMedium
SubTabLabel.TextSize = 12
SubTabLabel.TextColor3 = Theme.TextSecondary
SubTabLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTabLabel.Parent = TopBar

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = Theme.Border
TopDivider.BorderSizePixel = 0
TopDivider.Parent = TopBar

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -42)
PagesHolder.Position = UDim2.new(0, 0, 0, 42)
PagesHolder.BackgroundTransparency = 1
PagesHolder.Parent = RightContainer

local Tabs = {}

local function AddCategory(name)
	local Cat = Instance.new("TextLabel")
	Cat.Size = UDim2.new(1, 0, 0, 22)
	Cat.BackgroundTransparency = 1
	Cat.Text = name
	Cat.Font = Enum.Font.GothamMedium
	Cat.TextSize = 11
	Cat.TextColor3 = Theme.TextMuted
	Cat.TextXAlignment = Enum.TextXAlignment.Left
	Cat.Parent = TabList
end

local function CreatePageColumns(page)
	local LeftCol = Instance.new("ScrollingFrame")
	LeftCol.Size = UDim2.new(0.46, -12, 1, -16)
	LeftCol.Position = UDim2.new(0, 14, 0, 10)
	LeftCol.BackgroundTransparency = 1
	LeftCol.BorderSizePixel = 0
	LeftCol.ScrollBarThickness = 2
	LeftCol.ScrollBarImageColor3 = Theme.Border
	LeftCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
	LeftCol.CanvasSize = UDim2.new(0, 0, 0, 0)
	LeftCol.Parent = page

	local LeftLayout = Instance.new("UIListLayout")
	LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
	LeftLayout.Padding = UDim.new(0, 6)
	LeftLayout.Parent = LeftCol

	local RightCol = Instance.new("ScrollingFrame")
	RightCol.Size = UDim2.new(0.54, -14, 1, -16)
	RightCol.Position = UDim2.new(0.46, 6, 0, 10)
	RightCol.BackgroundTransparency = 1
	RightCol.BorderSizePixel = 0
	RightCol.ScrollBarThickness = 2
	RightCol.ScrollBarImageColor3 = Theme.Border
	RightCol.AutomaticCanvasSize = Enum.AutomaticSize.Y
	RightCol.CanvasSize = UDim2.new(0, 0, 0, 0)
	RightCol.Parent = page

	local RightLayout = Instance.new("UIListLayout")
	RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RightLayout.Padding = UDim.new(0, 6)
	RightLayout.Parent = RightCol

	return LeftCol, RightCol
end

local function AddTab(name, iconText, subHeaderText)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 30)
	Btn.BackgroundTransparency = 1
	Btn.Text = ""
	Btn.AutoButtonColor = false
	Btn.Parent = TabList

	local Icon = Instance.new("TextLabel")
	Icon.Size = UDim2.new(0, 20, 1, 0)
	Icon.Position = UDim2.new(0, 0, 0, 0)
	Icon.BackgroundTransparency = 1
	Icon.Text = iconText
	Icon.Font = Enum.Font.GothamBold
	Icon.TextSize = 13
	Icon.TextColor3 = Theme.Accent
	Icon.TextXAlignment = Enum.TextXAlignment.Center
	Icon.Parent = Btn

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -24, 1, 0)
	Label.Position = UDim2.new(0, 24, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = name
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Btn

	local Page = Instance.new("Frame")
	Page.Name = name .. "Page"
	Page.Size = UDim2.new(1, 0, 1, 0)
	Page.BackgroundTransparency = 1
	Page.Visible = false
	Page.Parent = PagesHolder

	local TabData = {
		Button = Btn,
		Label = Label,
		Icon = Icon,
		Page = Page,
		SubHeader = subHeaderText or name,
	}

	Btn.MouseButton1Click:Connect(function()
		for _, t in ipairs(Tabs) do
			t.Page.Visible = false
			TweenService:Create(t.Label, TweenInfo.new(0.15), { TextColor3 = Theme.TextSecondary }):Play()
		end
		Page.Visible = true
		SubTabLabel.Text = TabData.SubHeader
		TweenService:Create(Label, TweenInfo.new(0.15), { TextColor3 = Theme.TextPrimary }):Play()
	end)

	table.insert(Tabs, TabData)
	return Page
end

local function AddSectionHeader(parent, text)
	local Header = Instance.new("TextLabel")
	Header.Size = UDim2.new(1, 0, 0, 22)
	Header.BackgroundTransparency = 1
	Header.Text = text
	Header.Font = Enum.Font.GothamSemibold
	Header.TextSize = 12
	Header.TextColor3 = Theme.TextPrimary
	Header.TextXAlignment = Enum.TextXAlignment.Left
	Header.Parent = parent
end

local function AddLabel(parent, initialText)
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -6, 0, 22)
	Label.BackgroundTransparency = 1
	Label.Text = initialText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = parent

	return {
		SetText = function(_, txt)
			Label.Text = tostring(txt)
		end,
	}
end

local function AddToggle(parent, id, labelText, defaultVal, callback)
	local State = defaultVal == true

	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Text = ""
	Row.AutoButtonColor = false
	Row.Parent = parent

	local Box = Instance.new("Frame")
	Box.Size = UDim2.new(0, 18, 0, 18)
	Box.Position = UDim2.new(0, 0, 0.5, -9)
	Box.BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
	Box.BorderSizePixel = 0
	Box.Parent = Row

	Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 4)
	local BoxStroke = Instance.new("UIStroke", Box)
	BoxStroke.Color = State and Theme.Accent or Theme.Border
	BoxStroke.Thickness = 1

	local Check = Instance.new("TextLabel")
	Check.Size = UDim2.new(1, 0, 1, 0)
	Check.BackgroundTransparency = 1
	Check.Text = State and "✓" or ""
	Check.Font = Enum.Font.GothamBold
	Check.TextSize = 12
	Check.TextColor3 = Theme.TextPrimary
	Check.Parent = Box

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -26, 1, 0)
	Label.Position = UDim2.new(0, 26, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Row

	local obj = { Value = State }
	function obj:SetValue(val)
		State = val == true
		obj.Value = State
		Check.Text = State and "✓" or ""
		TweenService:Create(Box, TweenInfo.new(0.15), {
			BackgroundColor3 = State and Theme.Accent or Theme.ElementBg,
		}):Play()
		TweenService:Create(BoxStroke, TweenInfo.new(0.15), {
			Color = State and Theme.Accent or Theme.Border,
		}):Play()
		TweenService:Create(Label, TweenInfo.new(0.15), {
			TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary,
		}):Play()
		if callback then
			callback(State)
		end
	end

	Row.MouseButton1Click:Connect(function()
		obj:SetValue(not State)
	end)

	if id then
		Toggles[id] = obj
	end
	return obj
end

local function AddButton(parent, labelText, callback, doubleClick)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, -6, 0, 26)
	Btn.BackgroundColor3 = Theme.ElementBg
	Btn.Text = labelText
	Btn.Font = Enum.Font.GothamMedium
	Btn.TextSize = 11
	Btn.TextColor3 = Theme.TextPrimary
	Btn.AutoButtonColor = false
	Btn.Parent = parent

	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)
	local Stroke = Instance.new("UIStroke", Btn)
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1

	local lastClick = 0
	Btn.MouseButton1Click:Connect(function()
		if doubleClick then
			local now = os.clock()
			if now - lastClick > 1.2 then
				lastClick = now
				Btn.Text = "Confirm " .. labelText .. "?"
				Stroke.Color = Theme.Accent
				task.delay(1.2, function()
					if Btn and Btn.Parent and os.clock() - lastClick >= 1.15 then
						Btn.Text = labelText
						Stroke.Color = Theme.Border
					end
				end)
				return
			end
			lastClick = 0
			Btn.Text = labelText
			Stroke.Color = Theme.Border
		end

		TweenService:Create(Stroke, TweenInfo.new(0.1), { Color = Theme.Accent }):Play()
		task.delay(0.15, function()
			if Stroke and Stroke.Parent then
				TweenService:Create(Stroke, TweenInfo.new(0.15), { Color = Theme.Border }):Play()
			end
		end)

		if callback then
			callback()
		end
	end)
end

local function AddKeybind(parent, labelText, defaultKeyName, callback)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0, 74, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Row

	local BindBtn = Instance.new("TextButton")
	BindBtn.Size = UDim2.new(0, 96, 0, 24)
	BindBtn.Position = UDim2.new(0, 78, 0.5, -12)
	BindBtn.BackgroundColor3 = Theme.ElementBg
	BindBtn.Text = defaultKeyName
	BindBtn.Font = Enum.Font.GothamMedium
	BindBtn.TextSize = 11
	BindBtn.TextColor3 = Theme.TextPrimary
	BindBtn.AutoButtonColor = false
	BindBtn.Parent = Row

	Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 5)
	local Stroke = Instance.new("UIStroke", BindBtn)
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1

	local Listening = false
	BindBtn.MouseButton1Click:Connect(function()
		Listening = true
		BindBtn.Text = "..."
	end)

	fn(UserInputService.InputBegan:Connect(function(input)
		if not Listening then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			Listening = false
			BindBtn.Text = input.KeyCode.Name
			if callback then
				callback(input.KeyCode)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			Listening = false
			BindBtn.Text = "Right Mouse"
			if callback then
				callback(input.UserInputType)
			end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			Listening = false
			BindBtn.Text = "Left Mouse"
			if callback then
				callback(input.UserInputType)
			end
		end
	end))
end

local function GetEffectiveScale()
	return MainScale and MainScale.Scale or 1
end

local function AddSlider(parent, id, labelText, minVal, maxVal, defaultVal, decimals, suffix, callback)
	local Value = math.clamp(defaultVal, minVal, maxVal)
	suffix = suffix or ""

	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Parent = parent

	local Track = Instance.new("TextButton")
	Track.Size = UDim2.new(0, 148, 0, 24)
	Track.Position = UDim2.new(0, 0, 0.5, -12)
	Track.BackgroundColor3 = Theme.ElementBg
	Track.Text = ""
	Track.AutoButtonColor = false
	Track.Parent = Row

	Instance.new("UICorner", Track).CornerRadius = UDim.new(0, 5)
	local TrackStroke = Instance.new("UIStroke", Track)
	TrackStroke.Color = Theme.Border
	TrackStroke.Thickness = 1

	local Thumb = Instance.new("Frame")
	Thumb.Size = UDim2.new(0, 7, 0, 16)
	Thumb.BackgroundColor3 = Theme.Accent
	Thumb.BorderSizePixel = 0
	Thumb.ZIndex = 2
	Thumb.Parent = Track

	Instance.new("UICorner", Thumb).CornerRadius = UDim.new(0, 3)

	local ValueLabel = Instance.new("TextLabel")
	ValueLabel.Size = UDim2.new(1, 0, 1, 0)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.Font = Enum.Font.GothamMedium
	ValueLabel.TextSize = 11
	ValueLabel.TextColor3 = Theme.TextPrimary
	ValueLabel.ZIndex = 3
	ValueLabel.Parent = Track

	local RightLabel = Instance.new("TextLabel")
	RightLabel.Size = UDim2.new(1, -158, 1, 0)
	RightLabel.Position = UDim2.new(0, 158, 0, 0)
	RightLabel.BackgroundTransparency = 1
	RightLabel.Text = labelText
	RightLabel.Font = Enum.Font.GothamMedium
	RightLabel.TextSize = 12
	RightLabel.TextColor3 = Theme.TextSecondary
	RightLabel.TextXAlignment = Enum.TextXAlignment.Left
	RightLabel.TextTruncate = Enum.TextTruncate.AtEnd
	RightLabel.Parent = Row

	local obj = { Value = Value }

	local function UpdateVisual(val)
		Value = math.clamp(val, minVal, maxVal)
		obj.Value = Value
		local alpha = (Value - minVal) / (maxVal - minVal)
		local maxOffset = 148 - 11
		Thumb.Position = UDim2.new(0, 2 + (alpha * maxOffset), 0.5, -8)
		if decimals and decimals > 0 then
			ValueLabel.Text = string.format("%." .. decimals .. "f", Value) .. suffix
		else
			ValueLabel.Text = tostring(math.floor(Value + 0.5)) .. suffix
		end
		if callback then
			callback(Value)
		end
	end

	UpdateVisual(Value)

	local Sliding = false
	local function UpdateFromInput(input)
		local scaleFactor = GetEffectiveScale()
		local scaledWidth = Track.AbsoluteSize.X * scaleFactor
		if scaledWidth <= 0 then
			return
		end
		local relX = math.clamp(input.Position.X - Track.AbsolutePosition.X, 0, scaledWidth)
		local alpha = relX / scaledWidth
		local raw = minVal + (maxVal - minVal) * alpha
		if not decimals or decimals == 0 then
			raw = math.floor(raw + 0.5)
		else
			local mult = 10 ^ decimals
			raw = math.floor(raw * mult + 0.5) / mult
		end
		UpdateVisual(raw)
	end

	Track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Sliding = true
			UpdateFromInput(input)
		end
	end)

	fn(UserInputService.InputChanged:Connect(function(input)
		if Sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			UpdateFromInput(input)
		end
	end))

	fn(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Sliding = false
		end
	end))

	obj.Set = UpdateVisual
	obj.Get = function()
		return Value
	end
	if id then
		Options[id] = obj
	end
	return obj
end

local function AddDropdown(parent, id, labelText, options, defaultOption, callback)
	local Selected = defaultOption or options[1]
	local Open = false

	local Wrapper = Instance.new("Frame")
	Wrapper.Size = UDim2.new(1, -6, 0, 28)
	Wrapper.BackgroundTransparency = 1
	Wrapper.ClipsDescendants = true
	Wrapper.Parent = parent

	local Box = Instance.new("TextButton")
	Box.Size = UDim2.new(0, 148, 0, 24)
	Box.Position = UDim2.new(0, 0, 0, 2)
	Box.BackgroundColor3 = Theme.ElementBg
	Box.Text = ""
	Box.AutoButtonColor = false
	Box.Parent = Wrapper

	Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 5)
	local BoxStroke = Instance.new("UIStroke", Box)
	BoxStroke.Color = Theme.Border
	BoxStroke.Thickness = 1

	local SelectedText = Instance.new("TextLabel")
	SelectedText.Size = UDim2.new(1, -24, 1, 0)
	SelectedText.Position = UDim2.new(0, 10, 0, 0)
	SelectedText.BackgroundTransparency = 1
	SelectedText.Text = Selected
	SelectedText.Font = Enum.Font.GothamMedium
	SelectedText.TextSize = 11
	SelectedText.TextColor3 = Theme.TextPrimary
	SelectedText.TextXAlignment = Enum.TextXAlignment.Left
	SelectedText.TextTruncate = Enum.TextTruncate.AtEnd
	SelectedText.Parent = Box

	local Arrow = Instance.new("TextLabel")
	Arrow.Size = UDim2.new(0, 18, 1, 0)
	Arrow.Position = UDim2.new(1, -20, 0, 0)
	Arrow.BackgroundTransparency = 1
	Arrow.Text = "▼"
	Arrow.Font = Enum.Font.GothamBold
	Arrow.TextSize = 9
	Arrow.TextColor3 = Theme.TextPrimary
	Arrow.Parent = Box

	local RightLabel = Instance.new("TextLabel")
	RightLabel.Size = UDim2.new(1, -158, 0, 28)
	RightLabel.Position = UDim2.new(0, 158, 0, 0)
	RightLabel.BackgroundTransparency = 1
	RightLabel.Text = labelText
	RightLabel.Font = Enum.Font.GothamMedium
	RightLabel.TextSize = 12
	RightLabel.TextColor3 = Theme.TextSecondary
	RightLabel.TextXAlignment = Enum.TextXAlignment.Left
	RightLabel.TextTruncate = Enum.TextTruncate.AtEnd
	RightLabel.Parent = Wrapper

	local ListFrame = Instance.new("Frame")
	ListFrame.Size = UDim2.new(0, 148, 0, #options * 24)
	ListFrame.Position = UDim2.new(0, 0, 0, 28)
	ListFrame.BackgroundColor3 = Theme.ElementBg
	ListFrame.BorderSizePixel = 0
	ListFrame.Parent = Wrapper

	Instance.new("UICorner", ListFrame).CornerRadius = UDim.new(0, 5)
	local ListLayout = Instance.new("UIListLayout", ListFrame)
	ListLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local obj = { Value = Selected }

	for _, opt in ipairs(options) do
		local OptBtn = Instance.new("TextButton")
		OptBtn.Size = UDim2.new(1, 0, 0, 24)
		OptBtn.BackgroundTransparency = 1
		OptBtn.Text = "   " .. opt
		OptBtn.Font = Enum.Font.GothamMedium
		OptBtn.TextSize = 11
		OptBtn.TextColor3 = Theme.TextSecondary
		OptBtn.TextXAlignment = Enum.TextXAlignment.Left
		OptBtn.TextTruncate = Enum.TextTruncate.AtEnd
		OptBtn.Parent = ListFrame

		OptBtn.MouseButton1Click:Connect(function()
			Selected = opt
			obj.Value = opt
			SelectedText.Text = opt
			Open = false
			TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, 28) }):Play()
			if callback then
				callback(opt)
			end
		end)
	end

	Box.MouseButton1Click:Connect(function()
		Open = not Open
		local targetH = Open and (30 + (#options * 24)) or 28
		TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
	end)

	if id then
		Options[id] = obj
	end
	return obj
end

-- ==========================================
-- TABS & FEATURES
-- ==========================================
AddCategory("Dueling Grounds")
local CombatPage = AddTab("Combat", "⚔", "Combat")
local CosmeticsPage = AddTab("Cosmetics", "✦", "Cosmetics")

AddCategory("Other")
local SettingPage = AddTab("Setting", "@", "Setting")

-- COMBAT TAB
local CombatLeft, CombatRight = CreatePageColumns(CombatPage)

AddSectionHeader(CombatLeft, "Auto Parry")
local apToggle = AddToggle(CombatLeft, "AP_Enabled", "Enable Auto Parry", false)

local apBind = Enum.KeyCode.G
AddKeybind(CombatLeft, "Parry Key:", "G", function(newKey)
	apBind = newKey
end)

AddSlider(CombatLeft, "AP_Chance", "Parry Chance", 1, 100, 100, 0, "%")
AddToggle(CombatLeft, "AP_Notify", "Parry Notifications", false)

AddSectionHeader(CombatLeft, "God Mode")
local gmToggle = AddToggle(CombatLeft, "GM_Enabled", "Enable God Mode", false)

local gmBind = Enum.KeyCode.H
AddKeybind(CombatLeft, "God Key:", "H", function(newKey)
	gmBind = newKey
end)

fn(UserInputService.InputBegan:Connect(function(input, gpe)
	if gpe then
		return
	end
	if typeof(apBind) == "EnumItem" and (input.KeyCode == apBind or input.UserInputType == apBind) then
		apToggle:SetValue(not apToggle.Value)
	elseif typeof(gmBind) == "EnumItem" and (input.KeyCode == gmBind or input.UserInputType == gmBind) then
		gmToggle:SetValue(not gmToggle.Value)
	end
end))

AddSectionHeader(CombatRight, "Session")
local parriedLabel = AddLabel(CombatRight, "Parried: 0")

AddButton(CombatRight, "Reset Counter", function()
	tbl2.parried = 0
	tbl2.blocked = 0
	tbl2.missed = 0
	parriedLabel:SetText("Parried: 0")
end)

task.spawn(function()
	while not (UI and UI.Unloaded) do
		pcall(function()
			parriedLabel:SetText("Parried: " .. tbl2.parried)
		end)
		task.wait(0.35)
	end
end)

-- COSMETICS TAB
local CosLeft, CosRight = CreatePageColumns(CosmeticsPage)

AddSectionHeader(CosLeft, "Skin Changer")
AddToggle(CosLeft, "CS_Apply", "Apply Skin", true)

AddButton(CosLeft, "Apply Now", function()
	local v12 = tbl4[skinApplied]
	local v13 = fn4()

	if v13 and v13.EquippedWeapon == v12 then
		fn10()
		UI:Notify("Skin applied: " .. skinApplied, 2)
	else
		UI:Notify("Equip " .. tostring(v12) .. " first.", 2)
	end
end)

AddSectionHeader(CosLeft, "Weapon")
AddDropdown(CosLeft, "CS_Weapon", "Equip Weapon", tbl5, tbl5[1], function(requestedWeapon)
	if type(requestedWeapon) ~= "string" then
		return
	end

	pcall(function()
		requestSetCurrentWeapon:FireServer(requestedWeapon)
	end)

	UI:Notify("Requested weapon: " .. requestedWeapon, 2)
end)

AddSectionHeader(CosRight, "Weapon Skins")
for _, k in ipairs(tbl5) do
	local v12 = tbl3[k]
	AddDropdown(CosRight, ("CS_Skin_%s"):format(k), k, v12, v12[1], function(arg)
		if type(arg) ~= "string" then
			return
		end
		skinApplied = arg
		UI:Notify(k .. " skin: " .. arg, 1.5)
	end)
end

-- SETTING TAB
local SetLeft, SetRight = CreatePageColumns(SettingPage)

AddSectionHeader(SetLeft, "Display")
AddSlider(SetLeft, "UI_Scale", "Scale", 50, 150, 100, 0, "%", function(val)
	MainScale.Scale = val / 100
end)

AddSectionHeader(SetRight, "UI & Controls")
AddKeybind(SetRight, "Bind:", "RightShift", function(newKey)
	MenuToggleKey = newKey
end)
AddDropdown(SetRight, "UI_Profile", "Profile", { "Default", "Profile 1", "Profile 2" }, "Default")

AddSectionHeader(SetRight, "Hub")
AddButton(SetRight, "Unload", function()
	task.spawn(function()
		UI.Unloaded = true
		for _, v12 in ipairs(tbl) do
			if typeof(v12) == "RBXScriptConnection" then
				pcall(function()
					v12:Disconnect()
				end)
			end
		end

		local v12 = fn4()
		if v12 and flag then
			v12.IsParrying = nil
		end

		pcall(function()
			ScreenGui:Destroy()
		end)
	end)
end, true)

-- Initialize first tab
if Tabs[1] then
	Tabs[1].Page.Visible = true
	Tabs[1].Label.TextColor3 = Theme.TextPrimary
	SubTabLabel.Text = Tabs[1].SubHeader
end

UI:Notify("KerrHub | Dueling Grounds -- Auto Parry ready.", 4)
