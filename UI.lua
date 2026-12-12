local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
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
local DISCORD_INVITE = "https://discord.gg/QxRKp9wNeE"
local CLICK_SOUND_ID = "rbxassetid://15675059323"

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

local ClickSoundEnabled = true
local ClickSound = Instance.new("Sound")
ClickSound.Name = "KerrHubClickSound"
ClickSound.SoundId = CLICK_SOUND_ID
ClickSound.Volume = 0.55
ClickSound.RollOffMode = Enum.RollOffMode.Linear
ClickSound.Parent = SoundService

local function PlayClickSound(pitch)
	if not ClickSoundEnabled or not ClickSound or not ClickSound.Parent then
		return
	end
	pcall(function()
		ClickSound.PlaybackSpeed = pitch or 1
		ClickSound:Play()
	end)
end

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

local scriptUnloaded = false
local trackedConnections = {}

local function trackConn(conn)
	if conn then
		table.insert(trackedConnections, conn)
	end
	return conn
end

OpenBtn.MouseButton1Click:Connect(function()
	PlayClickSound(1.04)
	MainFrame.Visible = not MainFrame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.RightShift then
		PlayClickSound(1.04)
		MainFrame.Visible = not MainFrame.Visible
	end
end)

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
	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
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
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundTransparency = 1
TopBar.Parent = RightContainer

local SubTabLabel = Instance.new("TextLabel")
SubTabLabel.Size = UDim2.new(0, 140, 1, 0)
SubTabLabel.Position = UDim2.new(0, 18, 0, 0)
SubTabLabel.BackgroundTransparency = 1
SubTabLabel.Text = "Combat"
SubTabLabel.Font = Enum.Font.GothamMedium
SubTabLabel.TextSize = 12
SubTabLabel.TextColor3 = Theme.TextSecondary
SubTabLabel.TextXAlignment = Enum.TextXAlignment.Left
SubTabLabel.Parent = TopBar

-- Renders the bi-discord emblem in the top-right Discord copy button
local function BuildDiscordIcon(parent, color)
	local holder = Instance.new("Frame")
	holder.Name = "DiscordIcon"
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Size = UDim2.fromOffset(16, 16)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local iconColor = color or Theme.Accent

	local headShell = Instance.new("Frame")
	headShell.AnchorPoint = Vector2.new(0.5, 0.5)
	headShell.Size = UDim2.fromOffset(13.6, 9.6)
	headShell.Position = UDim2.fromOffset(8, 8.2)
	headShell.BackgroundColor3 = iconColor
	headShell.BorderSizePixel = 0
	headShell.Parent = holder
	Instance.new("UICorner", headShell).CornerRadius = UDim.new(0.45, 0)

	local leftEar = Instance.new("Frame")
	leftEar.AnchorPoint = Vector2.new(0.5, 0.5)
	leftEar.Size = UDim2.fromOffset(4.2, 4.2)
	leftEar.Position = UDim2.fromOffset(3.6, 3.8)
	leftEar.BackgroundColor3 = iconColor
	leftEar.BorderSizePixel = 0
	leftEar.Parent = holder
	Instance.new("UICorner", leftEar).CornerRadius = UDim.new(1, 0)

	local rightEar = Instance.new("Frame")
	rightEar.AnchorPoint = Vector2.new(0.5, 0.5)
	rightEar.Size = UDim2.fromOffset(4.2, 4.2)
	rightEar.Position = UDim2.fromOffset(12.4, 3.8)
	rightEar.BackgroundColor3 = iconColor
	rightEar.BorderSizePixel = 0
	rightEar.Parent = holder
	Instance.new("UICorner", rightEar).CornerRadius = UDim.new(1, 0)

	local visor = Instance.new("Frame")
	visor.AnchorPoint = Vector2.new(0.5, 0.5)
	visor.Size = UDim2.fromOffset(9.8, 4.4)
	visor.Position = UDim2.fromOffset(8, 8.4)
	visor.BackgroundColor3 = Theme.ElementBg
	visor.BorderSizePixel = 0
	visor.ZIndex = 2
	visor.Parent = holder
	Instance.new("UICorner", visor).CornerRadius = UDim.new(1, 0)

	local leftEye = Instance.new("Frame")
	leftEye.AnchorPoint = Vector2.new(0.5, 0.5)
	leftEye.Size = UDim2.fromOffset(2.6, 2.8)
	leftEye.Position = UDim2.fromOffset(5.5, 8.4)
	leftEye.BackgroundColor3 = iconColor
	leftEye.BorderSizePixel = 0
	leftEye.ZIndex = 3
	leftEye.Parent = holder
	Instance.new("UICorner", leftEye).CornerRadius = UDim.new(1, 0)

	local rightEye = Instance.new("Frame")
	rightEye.AnchorPoint = Vector2.new(0.5, 0.5)
	rightEye.Size = UDim2.fromOffset(2.6, 2.8)
	rightEye.Position = UDim2.fromOffset(10.5, 8.4)
	rightEye.BackgroundColor3 = iconColor
	rightEye.BorderSizePixel = 0
	rightEye.ZIndex = 3
	rightEye.Parent = holder
	Instance.new("UICorner", rightEye).CornerRadius = UDim.new(1, 0)

	return holder
end

local DiscordBtn = Instance.new("TextButton")
DiscordBtn.Name = "DiscordCopyBtn"
DiscordBtn.AnchorPoint = Vector2.new(1, 0.5)
DiscordBtn.Size = UDim2.fromOffset(92, 26)
DiscordBtn.Position = UDim2.new(1, -14, 0.5, 0)
DiscordBtn.BackgroundColor3 = Theme.ElementBg
DiscordBtn.Text = ""
DiscordBtn.AutoButtonColor = false
DiscordBtn.Parent = TopBar

Instance.new("UICorner", DiscordBtn).CornerRadius = UDim.new(0, 6)
local DiscordStroke = Instance.new("UIStroke", DiscordBtn)
DiscordStroke.Color = Theme.Border
DiscordStroke.Thickness = 1

BuildDiscordIcon(DiscordBtn, Theme.Accent).Position = UDim2.fromOffset(17, 13)

local DiscordLabel = Instance.new("TextLabel")
DiscordLabel.Name = "DiscordLabel"
DiscordLabel.Size = UDim2.new(1, -28, 1, 0)
DiscordLabel.Position = UDim2.new(0, 26, 0, 0)
DiscordLabel.BackgroundTransparency = 1
DiscordLabel.Text = "Discord"
DiscordLabel.Font = Enum.Font.GothamMedium
DiscordLabel.TextSize = 11
DiscordLabel.TextColor3 = Theme.TextPrimary
DiscordLabel.TextXAlignment = Enum.TextXAlignment.Left
DiscordLabel.Parent = DiscordBtn

local discordFeedbackToken = 0
DiscordBtn.MouseButton1Click:Connect(function()
	PlayClickSound(1.06)
	discordFeedbackToken += 1
	local currentToken = discordFeedbackToken

	local copied = false
	if typeof(setclipboard) == "function" then
		copied = pcall(setclipboard, DISCORD_INVITE)
	elseif typeof(toclipboard) == "function" then
		copied = pcall(toclipboard, DISCORD_INVITE)
	end

	DiscordLabel.Text = copied and "Copied!" or "No Clip"
	TweenService:Create(DiscordStroke, TweenInfo.new(0.15), {
		Color = copied and Theme.Accent or Theme.TextSecondary
	}):Play()

	task.delay(1.4, function()
		if discordFeedbackToken == currentToken and DiscordLabel and DiscordLabel.Parent then
			DiscordLabel.Text = "Discord"
			TweenService:Create(DiscordStroke, TweenInfo.new(0.15), {
				Color = Theme.Border
			}):Play()
		end
	end)
end)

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

-- Renders the bi-crosshair reticle icon in Theme.Accent
local function BuildCrosshairIcon(parent)
	local holder = Instance.new("Frame")
	holder.Name = "CrosshairIcon"
	holder.Size = UDim2.new(0, 16, 0, 16)
	holder.Position = UDim2.new(0.5, -8, 0.5, -8)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local outerRing = Instance.new("Frame")
	outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	outerRing.Size = UDim2.fromOffset(12.4, 12.4)
	outerRing.Position = UDim2.fromOffset(8, 8)
	outerRing.BackgroundTransparency = 1
	outerRing.BorderSizePixel = 0
	outerRing.Parent = holder
	Instance.new("UICorner", outerRing).CornerRadius = UDim.new(1, 0)
	local ringStroke = Instance.new("UIStroke", outerRing)
	ringStroke.Color = Theme.Accent
	ringStroke.Thickness = 1.4

	local ticks = {
		{ w = 1.4, h = 3.2, x = 8, y = 2.1 },
		{ w = 1.4, h = 3.2, x = 8, y = 13.9 },
		{ w = 3.2, h = 1.4, x = 2.1, y = 8 },
		{ w = 3.2, h = 1.4, x = 13.9, y = 8 },
	}
	for _, t in ipairs(ticks) do
		local bar = Instance.new("Frame")
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
		bar.Size = UDim2.fromOffset(t.w, t.h)
		bar.Position = UDim2.fromOffset(t.x, t.y)
		bar.BackgroundColor3 = Theme.Accent
		bar.BorderSizePixel = 0
		bar.Parent = holder
		Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)
	end

	local centerDot = Instance.new("Frame")
	centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	centerDot.Size = UDim2.fromOffset(4, 4)
	centerDot.Position = UDim2.fromOffset(8, 8)
	centerDot.BackgroundColor3 = Theme.Accent
	centerDot.BorderSizePixel = 0
	centerDot.Parent = holder
	Instance.new("UICorner", centerDot).CornerRadius = UDim.new(1, 0)

	return holder
end

-- Renders the bi-activity pulse icon using crisp vector segments
local function BuildActivityIcon(parent)
	local holder = Instance.new("Frame")
	holder.Name = "ActivityIcon"
	holder.Size = UDim2.new(0, 16, 0, 16)
	holder.Position = UDim2.new(0.5, -8, 0.5, -8)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local segments = {
		{ x1 = 0.03, y1 = 0.47, x2 = 0.22, y2 = 0.47 },
		{ x1 = 0.22, y1 = 0.47, x2 = 0.38, y2 = 0.14 },
		{ x1 = 0.38, y1 = 0.14, x2 = 0.62, y2 = 0.86 },
		{ x1 = 0.62, y1 = 0.86, x2 = 0.75, y2 = 0.47 },
		{ x1 = 0.75, y1 = 0.47, x2 = 0.97, y2 = 0.47 },
	}

	for _, seg in ipairs(segments) do
		local dx = (seg.x2 - seg.x1) * 16
		local dy = (seg.y2 - seg.y1) * 16
		local len = math.sqrt(dx * dx + dy * dy)
		local cx = ((seg.x1 + seg.x2) * 0.5) * 16
		local cy = ((seg.y1 + seg.y2) * 0.5) * 16
		local angle = math.deg(math.atan2(dy, dx))

		local line = Instance.new("Frame")
		line.AnchorPoint = Vector2.new(0.5, 0.5)
		line.Size = UDim2.fromOffset(len, 1.6)
		line.Position = UDim2.fromOffset(cx, cy)
		line.Rotation = angle
		line.BackgroundColor3 = Theme.Accent
		line.BorderSizePixel = 0
		line.Parent = holder
	end

	return holder
end

-- Renders the bi-incognito spy hat + glasses icon using UI elements in Theme.Accent
local function BuildIncognitoIcon(parent)
	local holder = Instance.new("Frame")
	holder.Name = "IncognitoIcon"
	holder.Size = UDim2.new(0, 16, 0, 16)
	holder.Position = UDim2.new(0.5, -8, 0.5, -8)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	local crown = Instance.new("Frame")
	crown.AnchorPoint = Vector2.new(0.5, 0.5)
	crown.Size = UDim2.fromOffset(7.5, 4.2)
	crown.Position = UDim2.fromOffset(8, 3.8)
	crown.BackgroundColor3 = Theme.Accent
	crown.BorderSizePixel = 0
	crown.Parent = holder
	Instance.new("UICorner", crown).CornerRadius = UDim.new(0, 1.5)

	local brim = Instance.new("Frame")
	brim.AnchorPoint = Vector2.new(0.5, 0.5)
	brim.Size = UDim2.fromOffset(14, 1.8)
	brim.Position = UDim2.fromOffset(8, 6.5)
	brim.BackgroundColor3 = Theme.Accent
	brim.BorderSizePixel = 0
	brim.Parent = holder
	Instance.new("UICorner", brim).CornerRadius = UDim.new(1, 0)

	local leftLens = Instance.new("Frame")
	leftLens.AnchorPoint = Vector2.new(0.5, 0.5)
	leftLens.Size = UDim2.fromOffset(4.2, 4.2)
	leftLens.Position = UDim2.fromOffset(4.8, 11.2)
	leftLens.BackgroundColor3 = Theme.Accent
	leftLens.BorderSizePixel = 0
	leftLens.Parent = holder
	Instance.new("UICorner", leftLens).CornerRadius = UDim.new(1, 0)

	local rightLens = Instance.new("Frame")
	rightLens.AnchorPoint = Vector2.new(0.5, 0.5)
	rightLens.Size = UDim2.fromOffset(4.2, 4.2)
	rightLens.Position = UDim2.fromOffset(11.2, 11.2)
	rightLens.BackgroundColor3 = Theme.Accent
	rightLens.BorderSizePixel = 0
	rightLens.Parent = holder
	Instance.new("UICorner", rightLens).CornerRadius = UDim.new(1, 0)

	local bridge = Instance.new("Frame")
	bridge.AnchorPoint = Vector2.new(0.5, 0.5)
	bridge.Size = UDim2.fromOffset(3.2, 1.4)
	bridge.Position = UDim2.fromOffset(8, 11.2)
	bridge.BackgroundColor3 = Theme.Accent
	bridge.BorderSizePixel = 0
	bridge.Parent = holder

	local leftArm = Instance.new("Frame")
	leftArm.AnchorPoint = Vector2.new(0.5, 0.5)
	leftArm.Size = UDim2.fromOffset(2, 1.4)
	leftArm.Position = UDim2.fromOffset(1.8, 10.6)
	leftArm.BackgroundColor3 = Theme.Accent
	leftArm.BorderSizePixel = 0
	leftArm.Parent = holder

	local rightArm = Instance.new("Frame")
	rightArm.AnchorPoint = Vector2.new(0.5, 0.5)
	rightArm.Size = UDim2.fromOffset(2, 1.4)
	rightArm.Position = UDim2.fromOffset(14.2, 10.6)
	rightArm.BackgroundColor3 = Theme.Accent
	rightArm.BorderSizePixel = 0
	rightArm.Parent = holder

	return holder
end

-- Renders the bi-gear-fill cogwheel icon in Theme.Accent
local function BuildGearFillIcon(parent)
	local holder = Instance.new("Frame")
	holder.Name = "GearFillIcon"
	holder.Size = UDim2.new(0, 16, 0, 16)
	holder.Position = UDim2.new(0.5, -8, 0.5, -8)
	holder.BackgroundTransparency = 1
	holder.Parent = parent

	for i = 0, 5 do
		local angle = i * 60
		local tooth = Instance.new("Frame")
		tooth.AnchorPoint = Vector2.new(0.5, 0.5)
		tooth.Size = UDim2.fromOffset(3.2, 14.4)
		tooth.Position = UDim2.fromOffset(8, 8)
		tooth.Rotation = angle
		tooth.BackgroundColor3 = Theme.Accent
		tooth.BorderSizePixel = 0
		tooth.Parent = holder
		Instance.new("UICorner", tooth).CornerRadius = UDim.new(0, 1)
	end

	local outerDisc = Instance.new("Frame")
	outerDisc.AnchorPoint = Vector2.new(0.5, 0.5)
	outerDisc.Size = UDim2.fromOffset(10.4, 10.4)
	outerDisc.Position = UDim2.fromOffset(8, 8)
	outerDisc.BackgroundColor3 = Theme.Accent
	outerDisc.BorderSizePixel = 0
	outerDisc.Parent = holder
	Instance.new("UICorner", outerDisc).CornerRadius = UDim.new(1, 0)

	local centerHole = Instance.new("Frame")
	centerHole.AnchorPoint = Vector2.new(0.5, 0.5)
	centerHole.Size = UDim2.fromOffset(4.4, 4.4)
	centerHole.Position = UDim2.fromOffset(8, 8)
	centerHole.BackgroundColor3 = Theme.SidebarBg
	centerHole.BorderSizePixel = 0
	centerHole.ZIndex = 2
	centerHole.Parent = holder
	Instance.new("UICorner", centerHole).CornerRadius = UDim.new(1, 0)

	return holder
end

local function AddTab(name, iconSpec, subHeaderText)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, 0, 0, 30)
	Btn.BackgroundTransparency = 1
	Btn.Text = ""
	Btn.AutoButtonColor = false
	Btn.Parent = TabList

	local IconHolder = Instance.new("Frame")
	IconHolder.Size = UDim2.new(0, 20, 1, 0)
	IconHolder.Position = UDim2.new(0, 0, 0, 0)
	IconHolder.BackgroundTransparency = 1
	IconHolder.Parent = Btn

	local Icon = nil
	if iconSpec == "crosshair" then
		BuildCrosshairIcon(IconHolder)
	elseif iconSpec == "activity" then
		BuildActivityIcon(IconHolder)
	elseif iconSpec == "incognito" then
		BuildIncognitoIcon(IconHolder)
	elseif iconSpec == "gear-fill" then
		BuildGearFillIcon(IconHolder)
	else
		Icon = Instance.new("TextLabel")
		Icon.Size = UDim2.new(1, 0, 1, 0)
		Icon.BackgroundTransparency = 1
		Icon.Text = tostring(iconSpec or "")
		Icon.Font = Enum.Font.GothamBold
		Icon.TextSize = 13
		Icon.TextColor3 = Theme.Accent
		Icon.TextXAlignment = Enum.TextXAlignment.Center
		Icon.Parent = IconHolder
	end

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
		PlayClickSound(0.98)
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

local function AddToggle(parent, text, default, callback)
	local State = default or false

	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Text = ""
	Row.AutoButtonColor = false
	Row.Parent = parent

	local Title = Instance.new("TextLabel")
	Title.Size = UDim2.new(1, -46, 1, 0)
	Title.Position = UDim2.new(0, 10, 0, 0)
	Title.BackgroundTransparency = 1
	Title.Text = text
	Title.Font = Enum.Font.GothamMedium
	Title.TextSize = 12
	Title.TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary
	Title.TextXAlignment = Enum.TextXAlignment.Left
	Title.Parent = Row

	local SwitchBg = Instance.new("Frame")
	SwitchBg.Size = UDim2.new(0, 32, 0, 16)
	SwitchBg.Position = UDim2.new(1, -36, 0.5, -8)
	SwitchBg.BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
	SwitchBg.BorderSizePixel = 0
	SwitchBg.Parent = Row

	Instance.new("UICorner", SwitchBg).CornerRadius = UDim.new(1, 0)
	local SwitchStroke = Instance.new("UIStroke", SwitchBg)
	SwitchStroke.Color = State and Theme.Accent or Theme.Border
	SwitchStroke.Thickness = 1

	local Knob = Instance.new("Frame")
	Knob.Size = UDim2.new(0, 12, 0, 12)
	Knob.Position = State and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
	Knob.BackgroundColor3 = Theme.TextPrimary
	Knob.BorderSizePixel = 0
	Knob.Parent = SwitchBg

	Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

	local function SetState(val, playSound)
		State = val
		if playSound then
			PlayClickSound(State and 1.08 or 0.92)
		end
		TweenService:Create(SwitchBg, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
		}):Play()
		TweenService:Create(SwitchStroke, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Color = State and Theme.Accent or Theme.Border
		}):Play()
		TweenService:Create(Knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad), {
			Position = State and UDim2.new(1, -14, 0.5, -6) or UDim2.new(0, 2, 0.5, -6)
		}):Play()
		TweenService:Create(Title, TweenInfo.new(0.15), {
			TextColor3 = State and Theme.TextPrimary or Theme.TextSecondary
		}):Play()
		if callback then
			callback(State)
		end
	end

	Row.MouseButton1Click:Connect(function()
		SetState(not State, true)
	end)

	return {
		Set = function(val) SetState(val, false) end,
		Get = function() return State end,
	}
end

local function AddKeybind(parent, labelText, defaultKeyName, callback)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0, 42, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Row

	local BindBtn = Instance.new("TextButton")
	BindBtn.Size = UDim2.new(0, 96, 0, 24)
	BindBtn.Position = UDim2.new(0, 44, 0.5, -12)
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
		PlayClickSound(1.0)
		Listening = true
		BindBtn.Text = "..."
	end)

	UserInputService.InputBegan:Connect(function(input)
		if not Listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			Listening = false
			BindBtn.Text = input.KeyCode.Name
			PlayClickSound(1.1)
			if callback then callback(input.KeyCode) end
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			Listening = false
			BindBtn.Text = "Right Mouse"
			PlayClickSound(1.1)
			if callback then callback(input.UserInputType) end
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			Listening = false
			BindBtn.Text = "Left Mouse"
			PlayClickSound(1.1)
			if callback then callback(input.UserInputType) end
		end
	end)
end

local function GetEffectiveScale()
	return MainScale and MainScale.Scale or 1
end

local function AddSlider(parent, labelText, minVal, maxVal, defaultVal, decimals, suffix, callback)
	local Value = math.clamp(defaultVal, minVal, maxVal)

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

	local function UpdateVisual(val)
		Value = math.clamp(val, minVal, maxVal)
		local alpha = (Value - minVal) / (maxVal - minVal)
		local maxOffset = 148 - 11
		Thumb.Position = UDim2.new(0, 2 + (alpha * maxOffset), 0.5, -8)
		local formatted
		if decimals and decimals > 0 then
			formatted = string.format("%." .. decimals .. "f", Value)
		else
			formatted = tostring(math.floor(Value + 0.5))
		end
		ValueLabel.Text = suffix and (formatted .. suffix) or formatted
		if callback then
			callback(Value)
		end
	end

	UpdateVisual(Value)

	local Sliding = false
	local function UpdateFromInput(input)
		local scaleFactor = GetEffectiveScale()
		local scaledWidth = Track.AbsoluteSize.X * scaleFactor
		if scaledWidth <= 0 then return end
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
			PlayClickSound(0.96)
			Sliding = true
			UpdateFromInput(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if Sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			UpdateFromInput(input)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			Sliding = false
		end
	end)

	return { Set = UpdateVisual, Get = function() return Value end }
end

local function AddDropdown(parent, labelText, options, defaultOption, callback)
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

	for _, opt in ipairs(options) do
		local OptBtn = Instance.new("TextButton")
		OptBtn.Size = UDim2.new(1, 0, 0, 24)
		OptBtn.BackgroundTransparency = 1
		OptBtn.Text = "   " .. opt
		OptBtn.Font = Enum.Font.GothamMedium
		OptBtn.TextSize = 11
		OptBtn.TextColor3 = Theme.TextSecondary
		OptBtn.TextXAlignment = Enum.TextXAlignment.Left
		OptBtn.Parent = ListFrame

		OptBtn.MouseButton1Click:Connect(function()
			PlayClickSound(1.05)
			Selected = opt
			SelectedText.Text = opt
			Open = false
			TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, 28) }):Play()
			if callback then callback(opt) end
		end)
	end

	Box.MouseButton1Click:Connect(function()
		PlayClickSound(0.98)
		Open = not Open
		local targetH = Open and (30 + (#options * 24)) or 28
		TweenService:Create(Wrapper, TweenInfo.new(0.16), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
	end)
end

-- ==========================================
-- SKY CHANGER PRESETS & WORLD LIGHTING HELPERS
-- ==========================================
local WorldPresets = {
	{
		Name = "Sunset",
		Sky = { "rbxassetid://323494035", "rbxassetid://323494368", "rbxassetid://323494130", "rbxassetid://323494252", "rbxassetid://323494067", "rbxassetid://323493360" },
		Time = 17.2, Brightness = 2.2, Exposure = 0.15,
		Ambient = Color3.fromRGB(255, 180, 150), Outdoor = Color3.fromRGB(255, 200, 170), Fog = Color3.fromRGB(255, 185, 155), FogEnd = 1800,
		AtmosColor = Color3.fromRGB(255, 190, 165), AtmosDecay = Color3.fromRGB(170, 120, 110), Density = 0.12, Haze = 0.45, Glare = 0.22, Contrast = 0.03, Saturation = 0.12, Tint = Color3.fromRGB(255, 225, 215)
	},
	{
		Name = "Blue Sky",
		Sky = { "rbxassetid://135483466", "rbxassetid://135483484", "rbxassetid://135483461", "rbxassetid://135483495", "rbxassetid://135483499", "rbxassetid://135483475" },
		Time = 13.5, Brightness = 2.5, Exposure = 0.2,
		Ambient = Color3.fromRGB(175, 205, 255), Outdoor = Color3.fromRGB(200, 220, 255), Fog = Color3.fromRGB(175, 210, 255), FogEnd = 2500,
		AtmosColor = Color3.fromRGB(180, 215, 255), AtmosDecay = Color3.fromRGB(110, 145, 195), Density = 0.07, Haze = 0.2, Glare = 0.15, Contrast = 0.02, Saturation = 0.12, Tint = Color3.fromRGB(220, 235, 255)
	},
	{
		Name = "Galaxy",
		Sky = { "rbxassetid://159454299", "rbxassetid://159454296", "rbxassetid://159454293", "rbxassetid://159454286", "rbxassetid://159454300", "rbxassetid://159454288" },
		Time = 12, Brightness = 1.5, Exposure = 0.2,
		Ambient = Color3.fromRGB(85, 75, 145), Outdoor = Color3.fromRGB(105, 95, 175), Fog = Color3.fromRGB(75, 70, 145), FogEnd = 1800,
		AtmosColor = Color3.fromRGB(135, 125, 220), AtmosDecay = Color3.fromRGB(75, 65, 140), Density = 0.08, Haze = 0.3, Glare = 0.12, Contrast = 0.08, Saturation = 0.18, Tint = Color3.fromRGB(220, 215, 255)
	},
	{
		Name = "Space Wave",
		Sky = { "rbxassetid://16262356578", "rbxassetid://16262358026", "rbxassetid://16262360469", "rbxassetid://16262362003", "rbxassetid://16262363873", "rbxassetid://16262366016" },
		Time = 14, Brightness = 1.8, Exposure = 0.25,
		Ambient = Color3.fromRGB(80, 110, 190), Outdoor = Color3.fromRGB(100, 135, 220), Fog = Color3.fromRGB(70, 100, 190), FogEnd = 2000,
		AtmosColor = Color3.fromRGB(100, 145, 240), AtmosDecay = Color3.fromRGB(50, 80, 165), Density = 0.1, Haze = 0.4, Glare = 0.18, Contrast = 0.08, Saturation = 0.18, Tint = Color3.fromRGB(205, 225, 255)
	},
	{
		Name = "Turquoise",
		Sky = { "rbxassetid://47974894", "rbxassetid://47974690", "rbxassetid://47974821", "rbxassetid://47974776", "rbxassetid://47974859", "rbxassetid://47974909" },
		Time = 13, Brightness = 2.4, Exposure = 0.15,
		Ambient = Color3.fromRGB(100, 210, 215), Outdoor = Color3.fromRGB(130, 230, 230), Fog = Color3.fromRGB(100, 205, 215), FogEnd = 2200,
		AtmosColor = Color3.fromRGB(110, 225, 225), AtmosDecay = Color3.fromRGB(50, 140, 150), Density = 0.08, Haze = 0.25, Glare = 0.18, Contrast = 0.03, Saturation = 0.2, Tint = Color3.fromRGB(205, 255, 255)
	},
	{
		Name = "Bright Pink",
		Sky = { "rbxassetid://271042516", "rbxassetid://271077243", "rbxassetid://271042556", "rbxassetid://271042310", "rbxassetid://271042467", "rbxassetid://271077958" },
		Time = 15, Brightness = 2.4, Exposure = 0.2,
		Ambient = Color3.fromRGB(255, 145, 210), Outdoor = Color3.fromRGB(255, 180, 225), Fog = Color3.fromRGB(255, 150, 215), FogEnd = 1900,
		AtmosColor = Color3.fromRGB(255, 160, 225), AtmosDecay = Color3.fromRGB(155, 70, 130), Density = 0.1, Haze = 0.35, Glare = 0.2, Contrast = 0.04, Saturation = 0.22, Tint = Color3.fromRGB(255, 215, 240)
	},
	{
		Name = "Neptune",
		Sky = { "rbxassetid://218955819", "rbxassetid://218953419", "rbxassetid://218954524", "rbxassetid://218958493", "rbxassetid://218957134", "rbxassetid://218950090" },
		Time = 13, Brightness = 2, Exposure = 0.15,
		Ambient = Color3.fromRGB(120, 180, 230), Outdoor = Color3.fromRGB(155, 205, 245), Fog = Color3.fromRGB(120, 190, 235), FogEnd = 2000,
		AtmosColor = Color3.fromRGB(125, 195, 245), AtmosDecay = Color3.fromRGB(70, 125, 180), Density = 0.1, Haze = 0.35, Glare = 0.15, Contrast = 0.04, Saturation = 0.15, Tint = Color3.fromRGB(210, 235, 255)
	},
	{
		Name = "Golden Hour",
		Sky = { "rbxassetid://323494035", "rbxassetid://323494368", "rbxassetid://323494130", "rbxassetid://323494252", "rbxassetid://323494067", "rbxassetid://323493360" },
		Time = 16, Brightness = 2.6, Exposure = 0.25,
		Ambient = Color3.fromRGB(255, 210, 150), Outdoor = Color3.fromRGB(255, 225, 175), Fog = Color3.fromRGB(255, 210, 165), FogEnd = 2200,
		AtmosColor = Color3.fromRGB(255, 220, 180), AtmosDecay = Color3.fromRGB(160, 125, 85), Density = 0.06, Haze = 0.2, Glare = 0.25, Contrast = 0.03, Saturation = 0.16, Tint = Color3.fromRGB(255, 235, 205)
	},
	{
		Name = "Soft Day",
		Sky = { "rbxassetid://135483466", "rbxassetid://135483484", "rbxassetid://135483461", "rbxassetid://135483495", "rbxassetid://135483499", "rbxassetid://135483475" },
		Time = 12, Brightness = 2.4, Exposure = 0.25,
		Ambient = Color3.fromRGB(205, 215, 235), Outdoor = Color3.fromRGB(225, 230, 245), Fog = Color3.fromRGB(205, 220, 240), FogEnd = 2500,
		AtmosColor = Color3.fromRGB(220, 235, 255), AtmosDecay = Color3.fromRGB(150, 170, 200), Density = 0.04, Haze = 0.15, Glare = 0.1, Contrast = 0, Saturation = 0.06, Tint = Color3.fromRGB(240, 245, 255)
	},
	{
		Name = "Elegant Morning",
		Sky = { "rbxassetid://153767241", "rbxassetid://153767216", "rbxassetid://153767266", "rbxassetid://153767200", "rbxassetid://153767231", "rbxassetid://153767288" },
		Time = 8.2, Brightness = 2.6, Exposure = 0.25,
		Ambient = Color3.fromRGB(210, 225, 255), Outdoor = Color3.fromRGB(225, 235, 255), Fog = Color3.fromRGB(205, 225, 255), FogEnd = 2200,
		AtmosColor = Color3.fromRGB(205, 225, 255), AtmosDecay = Color3.fromRGB(145, 175, 210), Density = 0.1, Haze = 0.3, Glare = 0.2, Contrast = 0.02, Saturation = 0.08, Tint = Color3.fromRGB(225, 235, 255)
	},
	{
		Name = "Pink Sunset",
		Sky = { "rbxassetid://323494035", "rbxassetid://323494368", "rbxassetid://323494130", "rbxassetid://323494252", "rbxassetid://323494067", "rbxassetid://323493360" },
		Time = 18, Brightness = 2, Exposure = 0.2,
		Ambient = Color3.fromRGB(255, 150, 210), Outdoor = Color3.fromRGB(255, 180, 220), Fog = Color3.fromRGB(255, 155, 215), FogEnd = 1700,
		AtmosColor = Color3.fromRGB(255, 165, 220), AtmosDecay = Color3.fromRGB(160, 80, 130), Density = 0.14, Haze = 0.5, Glare = 0.25, Contrast = 0.04, Saturation = 0.2, Tint = Color3.fromRGB(255, 220, 240)
	}
}

local WorldPresetByName = {}
local WorldNames = {}
for _, preset in ipairs(WorldPresets) do
	WorldPresetByName[preset.Name] = preset
	table.insert(WorldNames, preset.Name)
end

local savedWorldLighting = nil

local function ClearWorldPresetEffects()
	for _, object in ipairs(Lighting:GetChildren()) do
		if object.Name == "KerrHubSky"
			or object.Name == "KerrHubAtmosphere"
			or object.Name == "KerrHubColorCorrection"
			or object.Name == "KerrHubBloom"
		then
			pcall(function() object:Destroy() end)
		end
	end
end

local function RestoreWorldLighting()
	ClearWorldPresetEffects()
	if savedWorldLighting then
		pcall(function()
			Lighting.ClockTime = savedWorldLighting.ClockTime
			Lighting.Brightness = savedWorldLighting.Brightness
			Lighting.ExposureCompensation = savedWorldLighting.ExposureCompensation
			Lighting.Ambient = savedWorldLighting.Ambient
			Lighting.OutdoorAmbient = savedWorldLighting.OutdoorAmbient
			Lighting.FogColor = savedWorldLighting.FogColor
			Lighting.FogStart = savedWorldLighting.FogStart
			Lighting.FogEnd = savedWorldLighting.FogEnd
		end)
		savedWorldLighting = nil
	end
end

local function ApplyWorldPreset(preset)
	if not preset then return end
	if not savedWorldLighting then
		savedWorldLighting = {
			ClockTime = Lighting.ClockTime,
			Brightness = Lighting.Brightness,
			ExposureCompensation = Lighting.ExposureCompensation,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			FogColor = Lighting.FogColor,
			FogStart = Lighting.FogStart,
			FogEnd = Lighting.FogEnd,
		}
	end

	ClearWorldPresetEffects()

	pcall(function()
		local sky = Instance.new("Sky")
		sky.Name = "KerrHubSky"
		sky.SkyboxBk = preset.Sky[1]
		sky.SkyboxDn = preset.Sky[2]
		sky.SkyboxFt = preset.Sky[3]
		sky.SkyboxLf = preset.Sky[4]
		sky.SkyboxRt = preset.Sky[5]
		sky.SkyboxUp = preset.Sky[6]
		sky.CelestialBodiesShown = true
		sky.StarCount = 3000
		sky.Parent = Lighting

		Lighting.ClockTime = preset.Time
		Lighting.Brightness = preset.Brightness
		Lighting.ExposureCompensation = preset.Exposure
		Lighting.Ambient = preset.Ambient
		Lighting.OutdoorAmbient = preset.Outdoor
		Lighting.FogColor = preset.Fog
		Lighting.FogStart = 0
		Lighting.FogEnd = preset.FogEnd

		local atmosphere = Instance.new("Atmosphere")
		atmosphere.Name = "KerrHubAtmosphere"
		atmosphere.Color = preset.AtmosColor
		atmosphere.Decay = preset.AtmosDecay
		atmosphere.Density = preset.Density
		atmosphere.Haze = preset.Haze
		atmosphere.Glare = preset.Glare
		atmosphere.Parent = Lighting

		local correction = Instance.new("ColorCorrectionEffect")
		correction.Name = "KerrHubColorCorrection"
		correction.Brightness = 0.03
		correction.Contrast = preset.Contrast
		correction.Saturation = preset.Saturation
		correction.TintColor = preset.Tint
		correction.Parent = Lighting

		local bloom = Instance.new("BloomEffect")
		bloom.Name = "KerrHubBloom"
		bloom.Intensity = 0.12
		bloom.Size = 24
		bloom.Threshold = 1.2
		bloom.Parent = Lighting
	end)
end

-- ==========================================
-- VISUALS MODULE (ESP, SKELETON, TRACERS, CROSSHAIR, SKY CHANGER)
-- ==========================================
local function createVisualsModule(ctx)
	local vPlayers = ctx.Players
	local vRunService = ctx.RunService
	local vLocalPlayer = ctx.LocalPlayer
	local vTrackConn = ctx.trackConn
	local getCamera = ctx.getCamera or function() return workspace.CurrentCamera end
	local getLocalRoot = ctx.getLocalRoot or function()
		local c = vLocalPlayer and vLocalPlayer.Character
		return c and c:FindFirstChild("HumanoidRootPart") or nil
	end
	local getAccentColor = ctx.getAccentColor or function()
		return Theme.Accent
	end
	local isEcoMode = ctx.isEcoMode or function()
		return false
	end

	local CS2_Red = Color3.fromRGB(239, 68, 68)
	local CS2_White = Color3.fromRGB(255, 255, 255)
	local CS2_Green = Color3.fromRGB(34, 197, 94)
	local CS2_Outline = Color3.fromRGB(10, 12, 18)

	local hasDrawing = (typeof(Drawing) == "table" and typeof(Drawing.new) == "function")

	local function safeDrawing(kind, props)
		if not hasDrawing then return nil end
		local ok, obj = pcall(function()
			local d = Drawing.new(kind)
			for k, v in pairs(props or {}) do
				d[k] = v
			end
			return d
		end)
		return ok and obj or nil
	end

	local function safeRemoveDrawing(obj)
		if not obj then return end
		pcall(function()
			obj.Visible = false
			obj:Remove()
		end)
	end

	local state = {
		ESP = false,
		SkeletonESP = false,
		Tracers = false,
		Crosshair = false,
		SkyChanger = false,
		SkyPreset = WorldNames[1] or "Sunset"
	}

	local CrosshairH = safeDrawing("Line", {
		Visible = false,
		Thickness = 1.6,
		Color = getAccentColor()
	})
	local CrosshairV = safeDrawing("Line", {
		Visible = false,
		Thickness = 1.6,
		Color = getAccentColor()
	})

	local ESPCache = {}
	local SkeletonCache = {}
	local TracerCache = {}
	local charConnections = {}

	local function createESPObjects()
		return {
			Box = safeDrawing("Square", {
				Visible = false,
				Thickness = 1.6,
				Filled = false,
				Color = CS2_Red
			}),
			HpBg = safeDrawing("Line", {
				Visible = false,
				Thickness = 3.5,
				Color = CS2_Outline
			}),
			HpBar = safeDrawing("Line", {
				Visible = false,
				Thickness = 2.2,
				Color = CS2_Green
			}),
			Label = safeDrawing("Text", {
				Visible = false,
				Center = true,
				Outline = true,
				OutlineColor = CS2_Outline,
				Color = CS2_White,
				Size = 12,
				Font = 3
			})
		}
	end

	local function hideESPEntry(entry)
		if not entry then return end
		if entry.Box then entry.Box.Visible = false end
		if entry.HpBg then entry.HpBg.Visible = false end
		if entry.HpBar then entry.HpBar.Visible = false end
		if entry.Label then entry.Label.Visible = false end
	end

	local function removeESPEntry(entry)
		if not entry then return end
		safeRemoveDrawing(entry.Box)
		safeRemoveDrawing(entry.HpBg)
		safeRemoveDrawing(entry.HpBar)
		safeRemoveDrawing(entry.Label)
	end

	local function clearESP()
		for pObj, entry in pairs(ESPCache) do
			removeESPEntry(entry)
			ESPCache[pObj] = nil
		end
	end

	local function makeBoneLine()
		return safeDrawing("Line", {
			Visible = false,
			Color = CS2_Red,
			Thickness = 1.5
		})
	end

	local function createSkeletonObjects(maxBones)
		local bones = {}
		for i = 1, maxBones do
			bones[i] = makeBoneLine()
		end
		return bones
	end

	local function hideSkeleton(bones)
		if not bones then return end
		for _, line in ipairs(bones) do
			if line then line.Visible = false end
		end
	end

	local function removeSkeleton(bones)
		if not bones then return end
		for _, line in ipairs(bones) do
			safeRemoveDrawing(line)
		end
	end

	local function clearSkeletons()
		for pObj, bones in pairs(SkeletonCache) do
			removeSkeleton(bones)
			SkeletonCache[pObj] = nil
		end
	end

	local function createTracerLine()
		return safeDrawing("Line", {
			Visible = false,
			Thickness = 1.4,
			Color = CS2_Red
		})
	end

	local function clearTracers()
		for pObj, line in pairs(TracerCache) do
			safeRemoveDrawing(line)
			TracerCache[pObj] = nil
		end
	end

	local function hidePlayerVisuals(pObj)
		if ESPCache[pObj] then hideESPEntry(ESPCache[pObj]) end
		if SkeletonCache[pObj] then hideSkeleton(SkeletonCache[pObj]) end
		if TracerCache[pObj] then TracerCache[pObj].Visible = false end
	end

	local function cleanupPlayerVisuals(pObj)
		if ESPCache[pObj] then
			removeESPEntry(ESPCache[pObj])
			ESPCache[pObj] = nil
		end
		if SkeletonCache[pObj] then
			removeSkeleton(SkeletonCache[pObj])
			SkeletonCache[pObj] = nil
		end
		if TracerCache[pObj] then
			safeRemoveDrawing(TracerCache[pObj])
			TracerCache[pObj] = nil
		end
	end

	local function buildCharacterBones(char)
		local pairsList = {}
		local head = char:FindFirstChild("Head")
		local upperTorso = char:FindFirstChild("UpperTorso")
		local lowerTorso = char:FindFirstChild("LowerTorso")
		local torso = char:FindFirstChild("Torso")
		local hrp = char:FindFirstChild("HumanoidRootPart")

		if upperTorso and lowerTorso then
			local neckPos = head and head.Position or (upperTorso.CFrame * CFrame.new(0, 0.6, 0)).Position
			local shoulderPos = upperTorso.Position
			local hipPos = lowerTorso.Position

			local lUpperArm = char:FindFirstChild("LeftUpperArm")
			local lLowerArm = char:FindFirstChild("LeftLowerArm")
			local lHand = char:FindFirstChild("LeftHand")

			local rUpperArm = char:FindFirstChild("RightUpperArm")
			local rLowerArm = char:FindFirstChild("RightLowerArm")
			local rHand = char:FindFirstChild("RightHand")

			local lUpperLeg = char:FindFirstChild("LeftUpperLeg")
			local lLowerLeg = char:FindFirstChild("LeftLowerLeg")
			local lFoot = char:FindFirstChild("LeftFoot")

			local rUpperLeg = char:FindFirstChild("RightUpperLeg")
			local rLowerLeg = char:FindFirstChild("RightLowerLeg")
			local rFoot = char:FindFirstChild("RightFoot")

			table.insert(pairsList, { neckPos, shoulderPos })
			table.insert(pairsList, { shoulderPos, hipPos })

			if lUpperArm then
				table.insert(pairsList, { shoulderPos, lUpperArm.Position })
				if lLowerArm then
					table.insert(pairsList, { lUpperArm.Position, lLowerArm.Position })
					if lHand then table.insert(pairsList, { lLowerArm.Position, lHand.Position }) end
				end
			end
			if rUpperArm then
				table.insert(pairsList, { shoulderPos, rUpperArm.Position })
				if rLowerArm then
					table.insert(pairsList, { rUpperArm.Position, rLowerArm.Position })
					if rHand then table.insert(pairsList, { rLowerArm.Position, rHand.Position }) end
				end
			end
			if lUpperLeg then
				table.insert(pairsList, { hipPos, lUpperLeg.Position })
				if lLowerLeg then
					table.insert(pairsList, { lUpperLeg.Position, lLowerLeg.Position })
					if lFoot then table.insert(pairsList, { lLowerLeg.Position, lFoot.Position }) end
				end
			end
			if rUpperLeg then
				table.insert(pairsList, { hipPos, rUpperLeg.Position })
				if rLowerLeg then
					table.insert(pairsList, { rUpperLeg.Position, rLowerLeg.Position })
					if rFoot then table.insert(pairsList, { rLowerLeg.Position, rFoot.Position }) end
				end
			end
		elseif torso then
			local neckPos = head and head.Position or (torso.CFrame * CFrame.new(0, 1.2, 0)).Position
			local topSpine = (torso.CFrame * CFrame.new(0, 0.65, 0)).Position
			local botSpine = (torso.CFrame * CFrame.new(0, -0.75, 0)).Position

			local lArm = char:FindFirstChild("Left Arm")
			local rArm = char:FindFirstChild("Right Arm")
			local lLeg = char:FindFirstChild("Left Leg")
			local rLeg = char:FindFirstChild("Right Leg")

			table.insert(pairsList, { neckPos, topSpine })
			table.insert(pairsList, { topSpine, botSpine })

			if lArm then
				table.insert(pairsList, { topSpine, (lArm.CFrame * CFrame.new(0, 0.5, 0)).Position })
				table.insert(pairsList, { (lArm.CFrame * CFrame.new(0, 0.5, 0)).Position, (lArm.CFrame * CFrame.new(0, -0.8, 0)).Position })
			end
			if rArm then
				table.insert(pairsList, { topSpine, (rArm.CFrame * CFrame.new(0, 0.5, 0)).Position })
				table.insert(pairsList, { (rArm.CFrame * CFrame.new(0, 0.5, 0)).Position, (rArm.CFrame * CFrame.new(0, -0.8, 0)).Position })
			end
			if lLeg then
				table.insert(pairsList, { botSpine, (lLeg.CFrame * CFrame.new(0, 0.5, 0)).Position })
				table.insert(pairsList, { (lLeg.CFrame * CFrame.new(0, 0.5, 0)).Position, (lLeg.CFrame * CFrame.new(0, -0.85, 0)).Position })
			end
			if rLeg then
				table.insert(pairsList, { botSpine, (rLeg.CFrame * CFrame.new(0, 0.5, 0)).Position })
				table.insert(pairsList, { (rLeg.CFrame * CFrame.new(0, 0.5, 0)).Position, (rLeg.CFrame * CFrame.new(0, -0.85, 0)).Position })
			end
		elseif hrp then
			table.insert(pairsList, { (hrp.CFrame * CFrame.new(0, 2.2, 0)).Position, (hrp.CFrame * CFrame.new(0, -2.2, 0)).Position })
		end

		return pairsList
	end

	local function hookPlayerLifecycle(pObj)
		if pObj == vLocalPlayer or charConnections[pObj] then return end
		charConnections[pObj] = pObj.CharacterRemoving:Connect(function()
			hidePlayerVisuals(pObj)
		end)
	end

	for _, pObj in ipairs(vPlayers:GetPlayers()) do
		hookPlayerLifecycle(pObj)
	end

	vTrackConn(vPlayers.PlayerAdded:Connect(function(pObj)
		hookPlayerLifecycle(pObj)
	end))

	vTrackConn(vPlayers.PlayerRemoving:Connect(function(pObj)
		if charConnections[pObj] then
			pcall(function() charConnections[pObj]:Disconnect() end)
			charConnections[pObj] = nil
		end
		cleanupPlayerVisuals(pObj)
	end))

	local ecoElapsed = 0

	vTrackConn(vRunService.RenderStepped:Connect(function(dt)
		if scriptUnloaded then
			if CrosshairH then CrosshairH.Visible = false end
			if CrosshairV then CrosshairV.Visible = false end
			return
		end

		local cam = getCamera()
		if not cam then return end

		local screenCenter = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		local accent = getAccentColor()

		if state.Crosshair then
			local gap = 4
			local arm = 10
			if CrosshairH then
				CrosshairH.Color = accent
				CrosshairH.From = Vector2.new(screenCenter.X - (gap + arm), screenCenter.Y)
				CrosshairH.To = Vector2.new(screenCenter.X + (gap + arm), screenCenter.Y)
				CrosshairH.Visible = true
			end
			if CrosshairV then
				CrosshairV.Color = accent
				CrosshairV.From = Vector2.new(screenCenter.X, screenCenter.Y - (gap + arm))
				CrosshairV.To = Vector2.new(screenCenter.X, screenCenter.Y + (gap + arm))
				CrosshairV.Visible = true
			end
		else
			if CrosshairH then CrosshairH.Visible = false end
			if CrosshairV then CrosshairV.Visible = false end
		end

		if not (state.ESP or state.SkeletonESP or state.Tracers) then
			return
		end

		if isEcoMode() then
			ecoElapsed += dt
			if ecoElapsed < 0.033 then return end
			ecoElapsed = 0
		end

		local localRoot = getLocalRoot()
		local tracerOrigin = Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y)

		for _, pObj in ipairs(vPlayers:GetPlayers()) do
			if pObj == vLocalPlayer then continue end

			local pChar = pObj.Character
			local hrp = pChar and pChar:FindFirstChild("HumanoidRootPart")
			local hum = pChar and pChar:FindFirstChildOfClass("Humanoid")
			local validAlive = (hrp and hum and hum.Health > 0)

			local rootPos, onScreen, topPos, bottomPos, width, height
			if validAlive then
				rootPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
				topPos = cam:WorldToViewportPoint((hrp.CFrame * CFrame.new(0, 3, 0)).Position)
				bottomPos = cam:WorldToViewportPoint((hrp.CFrame * CFrame.new(0, -3.5, 0)).Position)
				if onScreen and rootPos.Z > 0 then
					height = math.clamp(math.abs(bottomPos.Y - topPos.Y), 14, 600)
					width = math.clamp(height * 0.55, 10, 400)
				else
					onScreen = false
				end
			end

			if state.ESP then
				if not ESPCache[pObj] then ESPCache[pObj] = createESPObjects() end
				local entry = ESPCache[pObj]
				if validAlive and onScreen and entry.Box then
					local boxX = rootPos.X - (width * 0.5)
					local boxY = topPos.Y

					entry.Box.Size = Vector2.new(width, height)
					entry.Box.Position = Vector2.new(boxX, boxY)
					entry.Box.Color = CS2_Red
					entry.Box.Visible = true

					if entry.HpBg and entry.HpBar then
						local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
						local hpX = math.max(boxX - 5, 2)
						local hpBottomY = boxY + height
						local hpTopY = hpBottomY - (height * hpRatio)

						entry.HpBg.From = Vector2.new(hpX, boxY)
						entry.HpBg.To = Vector2.new(hpX, hpBottomY)
						entry.HpBg.Visible = true

						entry.HpBar.From = Vector2.new(hpX, hpBottomY)
						entry.HpBar.To = Vector2.new(hpX, hpTopY)
						entry.HpBar.Color = CS2_Green
						entry.HpBar.Visible = true
					end

					if entry.Label then
						local distText = ""
						if localRoot then
							local studs = math.floor((localRoot.Position - hrp.Position).Magnitude)
							distText = " [" .. tostring(studs) .. "m]"
						end
						entry.Label.Text = pObj.Name .. distText
						entry.Label.Color = CS2_White
						entry.Label.Position = Vector2.new(rootPos.X, math.max(boxY - 15, 4))
						entry.Label.Visible = true
					end
				else
					hideESPEntry(entry)
				end
			elseif ESPCache[pObj] then
				hideESPEntry(ESPCache[pObj])
			end

			if state.SkeletonESP then
				if validAlive and onScreen then
					local bonePairs = buildCharacterBones(pChar)
					local needed = #bonePairs
					if not SkeletonCache[pObj] then
						SkeletonCache[pObj] = createSkeletonObjects(needed)
					elseif #SkeletonCache[pObj] < needed then
						for idx = #SkeletonCache[pObj] + 1, needed do
							SkeletonCache[pObj][idx] = makeBoneLine()
						end
					end

					local lines = SkeletonCache[pObj]
					for idx = 1, #lines do
						local line = lines[idx]
						local pair = bonePairs[idx]
						if line and pair then
							local p1Screen, vis1 = cam:WorldToViewportPoint(pair[1])
							local p2Screen, vis2 = cam:WorldToViewportPoint(pair[2])
							if vis1 and vis2 and p1Screen.Z > 0 and p2Screen.Z > 0 then
								line.From = Vector2.new(p1Screen.X, p1Screen.Y)
								line.To = Vector2.new(p2Screen.X, p2Screen.Y)
								line.Color = CS2_Red
								line.Visible = true
							else
								line.Visible = false
							end
						elseif line then
							line.Visible = false
						end
					end
				elseif SkeletonCache[pObj] then
					hideSkeleton(SkeletonCache[pObj])
				end
			elseif SkeletonCache[pObj] then
				hideSkeleton(SkeletonCache[pObj])
			end

			if state.Tracers then
				if not TracerCache[pObj] then TracerCache[pObj] = createTracerLine() end
				local line = TracerCache[pObj]
				if line then
					if validAlive and onScreen then
						line.From = tracerOrigin
						line.To = Vector2.new(rootPos.X, bottomPos.Y)
						line.Color = CS2_Red
						line.Visible = true
					else
						line.Visible = false
					end
				end
			elseif TracerCache[pObj] then
				TracerCache[pObj].Visible = false
			end
		end
	end))

	return {
		SetESP = function(v)
			state.ESP = v and true or false
			if not state.ESP then clearESP() end
		end,
		SetSkeletonESP = function(v)
			state.SkeletonESP = v and true or false
			if not state.SkeletonESP then clearSkeletons() end
		end,
		SetTracers = function(v)
			state.Tracers = v and true or false
			if not state.Tracers then clearTracers() end
		end,
		SetCrosshair = function(v)
			state.Crosshair = v and true or false
			if CrosshairH then CrosshairH.Visible = state.Crosshair end
			if CrosshairV then CrosshairV.Visible = state.Crosshair end
		end,
		SetSkyChanger = function(v)
			state.SkyChanger = v and true or false
			if state.SkyChanger then
				ApplyWorldPreset(WorldPresetByName[state.SkyPreset] or WorldPresets[1])
			else
				RestoreWorldLighting()
			end
		end,
		SetSkyPreset = function(presetName)
			if WorldPresetByName[presetName] then
				state.SkyPreset = presetName
			end
			if state.SkyChanger then
				ApplyWorldPreset(WorldPresetByName[state.SkyPreset] or WorldPresets[1])
			end
		end,
		SyncAccentColor = function()
			local col = getAccentColor()
			if CrosshairH then CrosshairH.Color = col end
			if CrosshairV then CrosshairV.Color = col end
		end,
		Destroy = function()
			for _, conn in pairs(charConnections) do
				pcall(function() conn:Disconnect() end)
			end
			table.clear(charConnections)
			clearESP()
			clearSkeletons()
			clearTracers()
			safeRemoveDrawing(CrosshairH)
			safeRemoveDrawing(CrosshairV)
			RestoreWorldLighting()
		end
	}
end

-- ==========================================
-- COMBAT TAB STATE & HELPERS
-- ==========================================
local Aimbot = false
local SilentAim = false
local AimlockEnabled = false
local VisibleCheck = true
local TargetPartMode = "Head" -- "Head", "Torso", "HumanoidRootPart"
local MaxAimDistance = 500
local AimSmoothness = 0.25 -- 0.05 (very smooth) to 1.00 (instant)
local SilentHitChance = 100
local AimFOV = 150
local BulletSpeed = 2500
local Prediction = true
local SilentTargetPos = nil
local LockedPlayer = nil
local cachedChar = LocalPlayer.Character

LocalPlayer.CharacterAdded:Connect(function(char)
	cachedChar = char
end)

Players.PlayerRemoving:Connect(function(pObj)
	if LockedPlayer == pObj then
		LockedPlayer = nil
	end
end)

local FovGui = Instance.new("ScreenGui")
FovGui.Name = "KerrHubFovGui"
FovGui.ResetOnSpawn = false
FovGui.IgnoreGuiInset = true
FovGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
FovGui.Parent = TargetGui

local GlowCircle = Instance.new("Frame")
GlowCircle.Name = "GlowCircle"
GlowCircle.AnchorPoint = Vector2.new(0.5, 0.5)
GlowCircle.Size = UDim2.fromOffset(AimFOV * 2, AimFOV * 2)
GlowCircle.BackgroundTransparency = 1
GlowCircle.Visible = false
GlowCircle.Parent = FovGui

Instance.new("UICorner", GlowCircle).CornerRadius = UDim.new(1, 0)
local GlowStroke = Instance.new("UIStroke", GlowCircle)
GlowStroke.Color = Theme.Accent
GlowStroke.Thickness = 4
GlowStroke.Transparency = 0.65

local Circle = Instance.new("Frame")
Circle.Name = "FovCircle"
Circle.AnchorPoint = Vector2.new(0.5, 0.5)
Circle.Size = UDim2.fromOffset(AimFOV * 2, AimFOV * 2)
Circle.BackgroundTransparency = 1
Circle.Visible = false
Circle.Parent = FovGui

Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)
local CircleStroke = Instance.new("UIStroke", Circle)
CircleStroke.Color = Theme.Accent
CircleStroke.Thickness = 1.5
CircleStroke.Transparency = 0.1

local sharedRayParams = RaycastParams.new()
sharedRayParams.FilterType = Enum.RaycastFilterType.Exclude
sharedRayParams.IgnoreWater = true

local function getOriginPosition()
	local currentChar = LocalPlayer.Character or cachedChar
	local root = currentChar and currentChar:FindFirstChild("HumanoidRootPart")
	if root then
		return root.Position
	end
	local cam = workspace.CurrentCamera
	return cam and cam.CFrame.Position or Vector3.zero
end

local function WallCheck(position, character)
	if not VisibleCheck then
		return true
	end
	local cam = workspace.CurrentCamera
	if not cam then return true end
	local origin = cam.CFrame.Position
	local direction = position - origin
	if direction.Magnitude < 0.01 then return true end

	local currentChar = LocalPlayer.Character or cachedChar
	sharedRayParams.FilterDescendantsInstances = currentChar and { currentChar } or {}
	local ray = workspace:Raycast(origin, direction, sharedRayParams)
	if ray then
		return ray.Instance:IsDescendantOf(character)
	end
	return true
end

local function resolveTargetPart(character)
	if not character then return nil end
	if TargetPartMode == "Head" then
		return character:FindFirstChild("Head")
			or character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Torso")
			or character:FindFirstChild("HumanoidRootPart")
	elseif TargetPartMode == "Torso" then
		return character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Torso")
			or character:FindFirstChild("HumanoidRootPart")
			or character:FindFirstChild("Head")
	else
		return character:FindFirstChild("HumanoidRootPart")
			or character:FindFirstChild("UpperTorso")
			or character:FindFirstChild("Torso")
			or character:FindFirstChild("Head")
	end
end

local function computePredictedPosition(targetPart, cam)
	if not targetPart then return nil end
	local aimPosition = targetPart.Position
	if Prediction and cam then
		local velocity = targetPart.AssemblyLinearVelocity
		local distance = (cam.CFrame.Position - targetPart.Position).Magnitude
		local travelTime = distance / math.max(BulletSpeed, 1)
		aimPosition = targetPart.Position + (velocity * travelTime)
	end
	return aimPosition
end

local function isPlayerTargetValid(pObj, screenCenter, originPos, ignoreFov)
	if not pObj or pObj == LocalPlayer or not pObj.Character then
		return false, nil, math.huge
	end

	local char = pObj.Character
	local hum = char:FindFirstChildOfClass("Humanoid")
	local part = resolveTargetPart(char)
	if not part or not hum or hum.Health <= 0 then
		return false, nil, math.huge
	end

	local worldDist = (part.Position - originPos).Magnitude
	if worldDist > MaxAimDistance then
		return false, nil, math.huge
	end

	local cam = workspace.CurrentCamera
	if not cam then
		return false, nil, math.huge
	end

	local pos, visible = cam:WorldToViewportPoint(part.Position)
	if not visible or pos.Z <= 0 then
		return false, nil, math.huge
	end

	if not WallCheck(part.Position, char) then
		return false, nil, math.huge
	end

	local screenDist = (Vector2.new(pos.X, pos.Y) - screenCenter).Magnitude
	if (not ignoreFov) and screenDist > AimFOV then
		return false, nil, math.huge
	end

	return true, part, screenDist
end

local function getClosestTarget(screenCenter)
	local cam = workspace.CurrentCamera
	if not cam then return nil end

	local originPos = getOriginPosition()

	if AimlockEnabled then
		if LockedPlayer then
			local valid, lockedPart = isPlayerTargetValid(LockedPlayer, screenCenter, originPos, true)
			if valid and lockedPart then
				return computePredictedPosition(lockedPart, cam)
			end
			LockedPlayer = nil
		end

		local bestPlayer = nil
		local bestPart = nil
		local shortestScreen = AimFOV

		for _, pObj in ipairs(Players:GetPlayers()) do
			local ok, part, screenDist = isPlayerTargetValid(pObj, screenCenter, originPos, false)
			if ok and part and screenDist < shortestScreen then
				shortestScreen = screenDist
				bestPlayer = pObj
				bestPart = part
			end
		end

		if bestPlayer and bestPart then
			LockedPlayer = bestPlayer
			return computePredictedPosition(bestPart, cam)
		end
		return nil
	end

	LockedPlayer = nil
	local closestPart = nil
	local shortestDistance = AimFOV

	for _, pObj in ipairs(Players:GetPlayers()) do
		local ok, part, screenDist = isPlayerTargetValid(pObj, screenCenter, originPos, false)
		if ok and part and screenDist < shortestDistance then
			shortestDistance = screenDist
			closestPart = part
		end
	end

	if not closestPart then return nil end
	return computePredictedPosition(closestPart, cam)
end

local function applySmoothedCameraAim(cam, targetPos, dt)
	if not cam or not targetPos then return end
	local currentCF = cam.CFrame
	local desiredCF = CFrame.lookAt(currentCF.Position, targetPos)
	local smoothFactor = math.clamp(AimSmoothness, 0.01, 1)
	if smoothFactor >= 0.999 then
		cam.CFrame = desiredCF
	else
		local frameAlpha = 1 - ((1 - smoothFactor) ^ math.clamp((dt or (1 / 60)) * 60, 0.25, 4))
		cam.CFrame = currentCF:Lerp(desiredCF, math.clamp(frameAlpha, 0.01, 1))
	end
end

local function rollSilentHitChance()
	if SilentHitChance >= 100 then return true end
	if SilentHitChance <= 0 then return false end
	return math.random(1, 100) <= SilentHitChance
end

-- ==========================================
-- SILENT AIM METAMETHOD HOOK
-- ==========================================
do
	local hookFn = (typeof(hookmetamethod) == "function") and hookmetamethod or nil
	local getNamecallMethodFn = (typeof(getnamecallmethod) == "function") and getnamecallmethod or nil
	local checkCallerFn = (typeof(checkcaller) == "function") and checkcaller or nil

	if hookFn and getNamecallMethodFn then
		pcall(function()
			local oldNamecall
			oldNamecall = hookFn(game, "__namecall", function(self, ...)
				if checkCallerFn and checkCallerFn() then
					return oldNamecall(self, ...)
				end

				if (not scriptUnloaded) and SilentAim and SilentTargetPos and self == workspace and rollSilentHitChance() then
					local method = getNamecallMethodFn()
					local args = { ... }

					if method == "Raycast" and typeof(args[1]) == "Vector3" and typeof(args[2]) == "Vector3" then
						local origin = args[1]
						local dist = args[2].Magnitude
						local delta = SilentTargetPos - origin
						if delta.Magnitude > 0.001 then
							args[2] = delta.Unit * math.max(dist, 1)
							return oldNamecall(self, table.unpack(args))
						end
					elseif (method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList") and typeof(args[1]) == "Ray" then
						local rayObj = args[1]
						local dist = rayObj.Direction.Magnitude
						local delta = SilentTargetPos - rayObj.Origin
						if delta.Magnitude > 0.001 then
							args[1] = Ray.new(rayObj.Origin, delta.Unit * math.max(dist, 1))
							return oldNamecall(self, table.unpack(args))
						end
					end
				end

				return oldNamecall(self, ...)
			end)
		end)
	end
end

-- ==========================================
-- MOMENT TAB STATE & MOVEMENT + NOCLIP + ANTI-FLING LOGIC
-- ==========================================
local SpeedEnabled = false
local SpeedValue = 16
local JumpEnabled = false
local JumpValue = 50
local NoclipEnabled = false
local AntiFlingEnabled = false
local defaultWalkSpeed = 16
local defaultJumpPower = 50
local defaultJumpHeight = 7.2
local capturedDefaults = false

local MAX_SAFE_LINEAR_SPEED = 140
local MAX_SAFE_ANGULAR_SPEED = 35
local MAX_SAFE_PART_SPEED = 160
local playerCollisionBackup = {}
local noclipCollisionBackup = {}

local function captureDefaultMovement(hum)
	if not hum then return end
	if not capturedDefaults then
		defaultWalkSpeed = hum.WalkSpeed > 0 and hum.WalkSpeed or 16
		defaultJumpPower = hum.JumpPower > 0 and hum.JumpPower or 50
		defaultJumpHeight = hum.JumpHeight > 0 and hum.JumpHeight or 7.2
		capturedDefaults = true
	end
end

local function applyMovementToHumanoid(hum)
	if not hum or hum.Health <= 0 then return end
	captureDefaultMovement(hum)

	if SpeedEnabled then
		hum.WalkSpeed = SpeedValue
	elseif hum.WalkSpeed ~= defaultWalkSpeed then
		hum.WalkSpeed = defaultWalkSpeed
	end

	if JumpEnabled then
		if hum.UseJumpPower then
			hum.JumpPower = JumpValue
		else
			hum.JumpHeight = math.clamp((JumpValue * JumpValue) / (2 * math.max(workspace.Gravity, 1)), 1, 250)
		end
	else
		if hum.UseJumpPower then
			if hum.JumpPower ~= defaultJumpPower then
				hum.JumpPower = defaultJumpPower
			end
		elseif hum.JumpHeight ~= defaultJumpHeight then
			hum.JumpHeight = defaultJumpHeight
		end
	end
end

local function restoreMovementDefaults()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and capturedDefaults then
		hum.WalkSpeed = defaultWalkSpeed
		if hum.UseJumpPower then
			hum.JumpPower = defaultJumpPower
		else
			hum.JumpHeight = defaultJumpHeight
		end
	end
end

local function applyNoclipStep(char)
	if not NoclipEnabled or not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			if noclipCollisionBackup[part] == nil then
				noclipCollisionBackup[part] = part.CanCollide
			end
			if part.CanCollide then
				part.CanCollide = false
			end
		end
	end
end

local function restoreNoclipCollisions()
	for part, prevCanCollide in pairs(noclipCollisionBackup) do
		if part and part.Parent then
			pcall(function()
				part.CanCollide = prevCanCollide
			end)
		end
		noclipCollisionBackup[part] = nil
	end
end

local function setNoclip(enabled)
	NoclipEnabled = enabled and true or false
	if NoclipEnabled then
		applyNoclipStep(LocalPlayer.Character)
	else
		restoreNoclipCollisions()
	end
end

local function setOtherPlayerCollisions(disable)
	for _, pObj in ipairs(Players:GetPlayers()) do
		if pObj ~= LocalPlayer and pObj.Character then
			for _, part in ipairs(pObj.Character:GetDescendants()) do
				if part:IsA("BasePart") then
					if disable then
						if playerCollisionBackup[part] == nil then
							playerCollisionBackup[part] = part.CanCollide
						end
						if part.CanCollide then
							part.CanCollide = false
						end
					elseif playerCollisionBackup[part] ~= nil then
						part.CanCollide = playerCollisionBackup[part]
						playerCollisionBackup[part] = nil
					end
				end
			end
		end
	end
end

local function neutralizeFlingForces(char)
	if not char then return end
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BodyAngularVelocity") or obj:IsA("AngularVelocity") or obj:IsA("BodyThrust") then
			pcall(function() obj:Destroy() end)
		elseif obj:IsA("BodyVelocity") then
			if obj.Velocity.Magnitude > MAX_SAFE_LINEAR_SPEED then
				pcall(function() obj:Destroy() end)
			end
		elseif obj:IsA("LinearVelocity") then
			if typeof(obj.VectorVelocity) == "Vector3" and obj.VectorVelocity.Magnitude > MAX_SAFE_LINEAR_SPEED then
				pcall(function() obj:Destroy() end)
			end
		end
	end
end

local function applyAntiFlingStep(char, hum)
	if not AntiFlingEnabled or not char then return end

	setOtherPlayerCollisions(true)
	neutralizeFlingForces(char)

	if hum and hum.Health > 0 then
		hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
		hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.FallingDown or state == Enum.HumanoidStateType.Ragdoll then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CustomPhysicalProperties = part.CustomPhysicalProperties
				or PhysicalProperties.new(0.7, 0.3, 0.0, 100, 100)

			local angVel = part.AssemblyAngularVelocity
			if angVel.Magnitude > MAX_SAFE_ANGULAR_SPEED then
				part.AssemblyAngularVelocity = Vector3.zero
			end

			local linVel = part.AssemblyLinearVelocity
			local maxAllowed = (part.Name == "HumanoidRootPart") and MAX_SAFE_LINEAR_SPEED or MAX_SAFE_PART_SPEED
			if linVel.Magnitude > maxAllowed then
				local clampedMag = SpeedEnabled and math.max(SpeedValue, MAX_SAFE_LINEAR_SPEED * 0.5) or MAX_SAFE_LINEAR_SPEED * 0.5
				part.AssemblyLinearVelocity = linVel.Unit * math.min(linVel.Magnitude, clampedMag)
			end
		end
	end
end

local function setAntiFling(enabled)
	AntiFlingEnabled = enabled and true or false
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if AntiFlingEnabled then
		setOtherPlayerCollisions(true)
		applyAntiFlingStep(char, hum)
	else
		setOtherPlayerCollisions(false)
		if hum and hum.Health > 0 then
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
		end
	end
end

trackConn(LocalPlayer.CharacterAdded:Connect(function(char)
	table.clear(noclipCollisionBackup)
	local hum = char:WaitForChild("Humanoid", 10)
	if hum then
		captureDefaultMovement(hum)
		applyMovementToHumanoid(hum)
		if NoclipEnabled then
			applyNoclipStep(char)
		end
		if AntiFlingEnabled then
			applyAntiFlingStep(char, hum)
		end
	end
end))

-- ==========================================
-- SIDEBAR TABS: COMBAT (CROSSHAIR), VISUAL (INCOGNITO), MOMENT (ACTIVITY), SETTING (GEAR-FILL)
-- ==========================================
AddCategory("Main")
local CombatPage = AddTab("Combat", "crosshair", "Combat")
local VisualPage = AddTab("Visual", "incognito", "Visual")
local MomentPage = AddTab("Moment", "activity", "Moment")

AddCategory("Other")
local SettingPage = AddTab("Setting", "gear-fill", "Setting")

-- Initialize Visuals Module
local Visuals = createVisualsModule({
	Players = Players,
	RunService = RunService,
	LocalPlayer = LocalPlayer,
	trackConn = trackConn,
	getCamera = function() return workspace.CurrentCamera end,
	getLocalRoot = function()
		local c = LocalPlayer and LocalPlayer.Character
		return c and c:FindFirstChild("HumanoidRootPart") or nil
	end,
	getAccentColor = function() return Theme.Accent end,
	isEcoMode = function() return false end,
})

-- ==========================================
-- COMBAT TAB UI CONTROLS
-- ==========================================
local CombatLeft, CombatRight = CreatePageColumns(CombatPage)

local function refreshFovVisibility()
	local showFov = Aimbot or SilentAim or AimlockEnabled
	Circle.Visible = showFov
	GlowCircle.Visible = showFov
end

AddSectionHeader(CombatLeft, "Targeting")
AddToggle(CombatLeft, "Aimbot", false, function(v)
	Aimbot = v
	refreshFovVisibility()
end)

AddToggle(CombatLeft, "Aimlock", false, function(v)
	AimlockEnabled = v
	if not AimlockEnabled then
		LockedPlayer = nil
	end
	refreshFovVisibility()
end)

AddToggle(CombatLeft, "Silent Aim", false, function(v)
	SilentAim = v
	if not SilentAim then SilentTargetPos = nil end
	refreshFovVisibility()
end)

AddToggle(CombatLeft, "Visible Check", true, function(v)
	VisibleCheck = v
end)

AddDropdown(CombatLeft, "Target Parts", { "Head", "Torso", "HumanoidRootPart" }, "Head", function(opt)
	TargetPartMode = opt
	LockedPlayer = nil
end)

AddSlider(CombatLeft, "Hit Chance", 0, 100, 100, 0, "%", function(v)
	SilentHitChance = v
end)

AddSectionHeader(CombatRight, "FOV & Tuning")
AddSlider(CombatRight, "Aim FOV", 50, 500, 150, 0, "px", function(v)
	AimFOV = v
end)

AddSlider(CombatRight, "Distance", 50, 2000, 500, 0, "m", function(v)
	MaxAimDistance = v
end)

AddSlider(CombatRight, "Smoothness", 5, 100, 25, 0, "%", function(v)
	AimSmoothness = math.clamp(v / 100, 0.05, 1)
end)

-- ==========================================
-- VISUAL TAB UI CONTROLS
-- ==========================================
local VisualLeft, VisualRight = CreatePageColumns(VisualPage)

AddSectionHeader(VisualLeft, "Player ESP")
AddToggle(VisualLeft, "ESP", false, function(v)
	Visuals.SetESP(v)
end)

AddToggle(VisualLeft, "Skeleton ESP", false, function(v)
	Visuals.SetSkeletonESP(v)
end)

AddToggle(VisualLeft, "Tracers", false, function(v)
	Visuals.SetTracers(v)
end)

AddSectionHeader(VisualRight, "Screen & World")
AddToggle(VisualRight, "Crosshair", false, function(v)
	Visuals.SetCrosshair(v)
end)

AddToggle(VisualRight, "Sky Changer", false, function(v)
	Visuals.SetSkyChanger(v)
end)

AddDropdown(VisualRight, "Sky Preset", WorldNames, WorldNames[1], function(opt)
	Visuals.SetSkyPreset(opt)
end)

-- ==========================================
-- MOMENT TAB UI CONTROLS (SPEED, JUMP, NOCLIP & ANTI-FLING)
-- ==========================================
local MomentLeft, MomentRight = CreatePageColumns(MomentPage)

AddSectionHeader(MomentLeft, "Speed")
AddToggle(MomentLeft, "Speed", false, function(v)
	SpeedEnabled = v
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		applyMovementToHumanoid(hum)
	end
end)

AddSlider(MomentLeft, "Speed Value", 16, 150, 16, 0, nil, function(v)
	SpeedValue = v
	if SpeedEnabled then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.WalkSpeed = SpeedValue
		end
	end
end)

AddSectionHeader(MomentRight, "Jump")
AddToggle(MomentRight, "Jump", false, function(v)
	JumpEnabled = v
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		applyMovementToHumanoid(hum)
	end
end)

AddSlider(MomentRight, "Jump Power", 50, 250, 50, 0, nil, function(v)
	JumpValue = v
	if JumpEnabled then
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum then
			applyMovementToHumanoid(hum)
		end
	end
end)

AddSectionHeader(MomentRight, "Protection")
AddToggle(MomentRight, "Noclip", false, function(v)
	setNoclip(v)
end)

AddToggle(MomentRight, "Anti Fling", false, function(v)
	setAntiFling(v)
end)

-- ==========================================
-- SETTING TAB UI CONTROLS
-- ==========================================
local SetLeft, SetRight = CreatePageColumns(SettingPage)
AddSectionHeader(SetLeft, "Display")
AddSlider(SetLeft, "Scale", 50, 150, 100, 0, nil, function(val)
	MainScale.Scale = val / 100
end)

AddSectionHeader(SetLeft, "Audio")
AddToggle(SetLeft, "Click Sound", true, function(v)
	ClickSoundEnabled = v
end)

AddSlider(SetLeft, "Click Volume", 0, 100, 55, 0, "%", function(val)
	if ClickSound then
		ClickSound.Volume = math.clamp(val / 100, 0, 1)
	end
end)

AddSectionHeader(SetRight, "UI & Controls")
AddKeybind(SetRight, "Bind:", "RightShift")
AddDropdown(SetRight, "Profile", { "Default", "Profile 1", "Profile 2" }, "Default")

-- ==========================================
-- STEPPED & RENDERSTEPPED LOGIC
-- ==========================================
trackConn(RunService.Stepped:Connect(function()
	if scriptUnloaded then return end
	if NoclipEnabled then
		applyNoclipStep(LocalPlayer.Character)
	end
end))

trackConn(RunService.RenderStepped:Connect(function(dt)
	if scriptUnloaded then return end

	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and (SpeedEnabled or JumpEnabled) then
		applyMovementToHumanoid(hum)
	end
	if NoclipEnabled then
		applyNoclipStep(char)
	end
	if AntiFlingEnabled then
		applyAntiFlingStep(char, hum)
	end

	local cam = workspace.CurrentCamera
	local screenCenter = cam and Vector2.new(cam.ViewportSize.X * 0.5, cam.ViewportSize.Y * 0.5)
		or UserInputService:GetMouseLocation()

	local showFov = Aimbot or SilentAim or AimlockEnabled
	Circle.Visible = showFov
	GlowCircle.Visible = showFov

	if showFov then
		local diameter = AimFOV * 2
		Circle.Position = UDim2.fromOffset(screenCenter.X, screenCenter.Y)
		Circle.Size = UDim2.fromOffset(diameter, diameter)
		GlowCircle.Position = UDim2.fromOffset(screenCenter.X, screenCenter.Y)
		GlowCircle.Size = UDim2.fromOffset(diameter, diameter)
		CircleStroke.Color = Theme.Accent
		GlowStroke.Color = Theme.Accent
	end

	if Aimbot or SilentAim or AimlockEnabled then
		local targetPos = getClosestTarget(screenCenter)
		SilentTargetPos = SilentAim and targetPos or nil
		if (Aimbot or AimlockEnabled) and targetPos and cam then
			applySmoothedCameraAim(cam, targetPos, dt)
		end
	else
		LockedPlayer = nil
		SilentTargetPos = nil
	end
end))

ScreenGui.Destroying:Connect(function()
	scriptUnloaded = true
	LockedPlayer = nil
	setNoclip(false)
	setAntiFling(false)
	restoreMovementDefaults()
	if ClickSound then
		pcall(function() ClickSound:Destroy() end)
		ClickSound = nil
	end
	for _, conn in ipairs(trackedConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(trackedConnections)
	if Visuals then
		pcall(function() Visuals.Destroy() end)
	end
	if FovGui and FovGui.Parent then
		FovGui:Destroy()
	end
end)

if Tabs[1] then
	Tabs[1].Page.Visible = true
	Tabs[1].Label.TextColor3 = Theme.TextPrimary
	SubTabLabel.Text = Tabs[1].SubHeader
end
