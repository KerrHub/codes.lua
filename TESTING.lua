local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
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

-- ==========================================
-- BACKGROUND SNOWFALL ANIMATION (INSIDE MAINFRAME)
-- ==========================================
local SnowHolder = Instance.new("Frame")
SnowHolder.Name = "BackgroundSnowfall"
SnowHolder.Size = UDim2.new(1, 0, 1, 0)
SnowHolder.Position = UDim2.new(0, 0, 0, 0)
SnowHolder.BackgroundTransparency = 1
SnowHolder.BorderSizePixel = 0
SnowHolder.ClipsDescendants = true
SnowHolder.ZIndex = 1
SnowHolder.Parent = MainFrame

local SnowfallEnabled = true
local SNOWFLAKE_COUNT = 38
local snowflakes = {}
local snowRng = Random.new(os.clock() * 100000 % 2147483647)

local function resetSnowflake(flake, randomY)
	local boundsX = math.max(MainFrame.AbsoluteSize.X, 680)
	local boundsY = math.max(MainFrame.AbsoluteSize.Y, 440)
	local size = snowRng:NextNumber(2.5, 6.2)
	local startX = snowRng:NextNumber(-20, boundsX + 20)
	local startY = randomY and snowRng:NextNumber(-boundsY, 0) or snowRng:NextNumber(-28, -6)

	flake.x = startX
	flake.y = startY
	flake.size = size
	flake.fallSpeed = snowRng:NextNumber(22, 58)
	flake.swayAmp = snowRng:NextNumber(8, 22)
	flake.swayFreq = snowRng:NextNumber(1.1, 2.6)
	flake.phase = snowRng:NextNumber(0, math.pi * 2)
	flake.baseAlpha = snowRng:NextNumber(0.18, 0.52)

	flake.frame.Size = UDim2.fromOffset(size, size)
	flake.frame.BackgroundTransparency = 1 - flake.baseAlpha
	flake.frame.Position = UDim2.fromOffset(flake.x, flake.y)
end

for i = 1, SNOWFLAKE_COUNT do
	local dot = Instance.new("Frame")
	dot.Name = "Snowflake"
	dot.BorderSizePixel = 0
	dot.BackgroundColor3 = Theme.TextPrimary
	dot.ZIndex = 1
	dot.Parent = SnowHolder
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

	local entry = {
		frame = dot,
		x = 0,
		y = 0,
		size = 4,
		fallSpeed = 35,
		swayAmp = 14,
		swayFreq = 1.8,
		phase = 0,
		baseAlpha = 0.3,
	}
	resetSnowflake(entry, true)
	table.insert(snowflakes, entry)
end

local function setSnowfallEnabled(enabled)
	SnowfallEnabled = enabled and true or false
	SnowHolder.Visible = SnowfallEnabled
	if SnowfallEnabled then
		for _, flake in ipairs(snowflakes) do
			resetSnowflake(flake, true)
		end
	end
end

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
Sidebar.BackgroundTransparency = 0.14
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 2
Sidebar.Parent = MainFrame

local SidebarDivider = Instance.new("Frame")
SidebarDivider.Size = UDim2.new(0, 1, 1, 0)
SidebarDivider.Position = UDim2.new(1, -1, 0, 0)
SidebarDivider.BackgroundColor3 = Theme.Border
SidebarDivider.BorderSizePixel = 0
SidebarDivider.ZIndex = 3
SidebarDivider.Parent = Sidebar

local BrandHolder = Instance.new("Frame")
BrandHolder.Name = "BrandHolder"
BrandHolder.Size = UDim2.new(1, 0, 0, 62)
BrandHolder.BackgroundTransparency = 1
BrandHolder.ZIndex = 3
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
BrandKerr.ZIndex = 3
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
BrandHub.ZIndex = 3
BrandHub.Parent = BrandHolder

local TabList = Instance.new("ScrollingFrame")
TabList.Size = UDim2.new(1, 0, 1, -66)
TabList.Position = UDim2.new(0, 0, 0, 62)
TabList.BackgroundTransparency = 1
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 0
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.ZIndex = 3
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
RightContainer.ZIndex = 2
RightContainer.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 42)
TopBar.BackgroundTransparency = 1
TopBar.ZIndex = 3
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
SubTabLabel.ZIndex = 3
SubTabLabel.Parent = TopBar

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
DiscordBtn.ZIndex = 3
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
DiscordLabel.ZIndex = 3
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
TopDivider.ZIndex = 3
TopDivider.Parent = TopBar

local PagesHolder = Instance.new("Frame")
PagesHolder.Size = UDim2.new(1, 0, 1, -42)
PagesHolder.Position = UDim2.new(0, 0, 0, 42)
PagesHolder.BackgroundTransparency = 1
PagesHolder.ZIndex = 2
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
	Cat.ZIndex = 3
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
	LeftCol.ZIndex = 3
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
	RightCol.ZIndex = 3
	RightCol.Parent = page

	local RightLayout = Instance.new("UIListLayout")
	RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
	RightLayout.Padding = UDim.new(0, 6)
	RightLayout.Parent = RightCol

	return LeftCol, RightCol
end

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
	Btn.ZIndex = 3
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
	Page.ZIndex = 2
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
	Header.ZIndex = 3
	Header.Parent = parent
end

local function AddToggle(parent, text, default, callback)
	local State = default or false

	local Row = Instance.new("TextButton")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.Text = ""
	Row.AutoButtonColor = false
	Row.ZIndex = 3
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
	Title.ZIndex = 3
	Title.Parent = Row

	local SwitchBg = Instance.new("Frame")
	SwitchBg.Size = UDim2.new(0, 32, 0, 16)
	SwitchBg.Position = UDim2.new(1, -36, 0.5, -8)
	SwitchBg.BackgroundColor3 = State and Theme.Accent or Theme.ElementBg
	SwitchBg.BorderSizePixel = 0
	SwitchBg.ZIndex = 3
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
	Knob.ZIndex = 4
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

local function AddButton(parent, text, callback)
	local Btn = Instance.new("TextButton")
	Btn.Size = UDim2.new(1, -6, 0, 26)
	Btn.BackgroundColor3 = Theme.ElementBg
	Btn.Text = text
	Btn.Font = Enum.Font.GothamMedium
	Btn.TextSize = 11
	Btn.TextColor3 = Theme.TextPrimary
	Btn.AutoButtonColor = false
	Btn.ZIndex = 3
	Btn.Parent = parent

	Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 5)
	local Stroke = Instance.new("UIStroke", Btn)
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1

	Btn.MouseButton1Click:Connect(function()
		PlayClickSound(1.02)
		if callback then
			callback()
		end
	end)

	return Btn
end

local function AddStatusLabel(parent, initialText)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 24)
	Row.BackgroundColor3 = Theme.ElementBg
	Row.BorderSizePixel = 0
	Row.ZIndex = 3
	Row.Parent = parent

	Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 5)
	local Stroke = Instance.new("UIStroke", Row)
	Stroke.Color = Theme.Border
	Stroke.Thickness = 1

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -16, 1, 0)
	Label.Position = UDim2.new(0, 8, 0, 0)
	Label.BackgroundTransparency = 1
	Label.Text = initialText or ""
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 11
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.TextTruncate = Enum.TextTruncate.AtEnd
	Label.ZIndex = 4
	Label.Parent = Row

	return Label
end

local function AddKeybind(parent, labelText, defaultKeyName, callback)
	local Row = Instance.new("Frame")
	Row.Size = UDim2.new(1, -6, 0, 28)
	Row.BackgroundTransparency = 1
	Row.ZIndex = 3
	Row.Parent = parent

	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(0, 42, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = labelText
	Label.Font = Enum.Font.GothamMedium
	Label.TextSize = 12
	Label.TextColor3 = Theme.TextSecondary
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.ZIndex = 3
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
	BindBtn.ZIndex = 3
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
	Row.ZIndex = 3
	Row.Parent = parent

	local Track = Instance.new("TextButton")
	Track.Size = UDim2.new(0, 148, 0, 24)
	Track.Position = UDim2.new(0, 0, 0.5, -12)
	Track.BackgroundColor3 = Theme.ElementBg
	Track.Text = ""
	Track.AutoButtonColor = false
	Track.ZIndex = 3
	Track.Parent = Row

	Instance.new("UICorner", Track).CornerRadius = UDim.new(0, 5)
	local TrackStroke = Instance.new("UIStroke", Track)
	TrackStroke.Color = Theme.Border
	TrackStroke.Thickness = 1

	local Thumb = Instance.new("Frame")
	Thumb.Size = UDim2.new(0, 7, 0, 16)
	Thumb.BackgroundColor3 = Theme.Accent
	Thumb.BorderSizePixel = 0
	Thumb.ZIndex = 4
	Thumb.Parent = Track

	Instance.new("UICorner", Thumb).CornerRadius = UDim.new(0, 3)

	local ValueLabel = Instance.new("TextLabel")
	ValueLabel.Size = UDim2.new(1, 0, 1, 0)
	ValueLabel.BackgroundTransparency = 1
	ValueLabel.Font = Enum.Font.GothamMedium
	ValueLabel.TextSize = 11
	ValueLabel.TextColor3 = Theme.TextPrimary
	ValueLabel.ZIndex = 5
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
	RightLabel.ZIndex = 3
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
	Wrapper.ZIndex = 3
	Wrapper.Parent = parent

	local Box = Instance.new("TextButton")
	Box.Size = UDim2.new(0, 148, 0, 24)
	Box.Position = UDim2.new(0, 0, 0, 2)
	Box.BackgroundColor3 = Theme.ElementBg
	Box.Text = ""
	Box.AutoButtonColor = false
	Box.ZIndex = 3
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
	SelectedText.ZIndex = 4
	SelectedText.Parent = Box

	local Arrow = Instance.new("TextLabel")
	Arrow.Size = UDim2.new(0, 18, 1, 0)
	Arrow.Position = UDim2.new(1, -20, 0, 0)
	Arrow.BackgroundTransparency = 1
	Arrow.Text = "▼"
	Arrow.Font = Enum.Font.GothamBold
	Arrow.TextSize = 9
	Arrow.TextColor3 = Theme.TextPrimary
	Arrow.ZIndex = 4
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
	RightLabel.ZIndex = 3
	RightLabel.Parent = Wrapper

	local ListFrame = Instance.new("Frame")
	ListFrame.Size = UDim2.new(0, 148, 0, #options * 24)
	ListFrame.Position = UDim2.new(0, 0, 0, 28)
	ListFrame.BackgroundColor3 = Theme.ElementBg
	ListFrame.BorderSizePixel = 0
	ListFrame.ZIndex = 4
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
		OptBtn.ZIndex = 5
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
-- VISUALS MODULE (CROSSHAIR, SKY CHANGER)
-- ==========================================
local function createVisualsModule(ctx)
	local vRunService = ctx.RunService
	local vTrackConn = ctx.trackConn
	local getCamera = ctx.getCamera or function() return workspace.CurrentCamera end
	local getAccentColor = ctx.getAccentColor or function()
		return Theme.Accent
	end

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

	vTrackConn(vRunService.RenderStepped:Connect(function()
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
	end))

	return {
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
			safeRemoveDrawing(CrosshairH)
			safeRemoveDrawing(CrosshairV)
			RestoreWorldLighting()
		end
	}
end

-- ==========================================
-- DUELING GROUNDS COMBAT & COSMETICS MODULE
-- ==========================================
local DG_CharacterController = nil
pcall(function()
	local controllersFolder = ReplicatedStorage:FindFirstChild("Controllers")
	local ccModule = controllersFolder and controllersFolder:FindFirstChild("CharacterController")
	if ccModule then
		DG_CharacterController = require(ccModule)
	end
end)

local function getLocalCharacterHandler()
	if not DG_CharacterController or type(DG_CharacterController.GetLocalCharacterHandler) ~= "function" then
		return nil
	end
	local ok, handler = pcall(DG_CharacterController.GetLocalCharacterHandler, DG_CharacterController)
	if ok and type(handler) == "table" and handler.ActionManager then
		return handler
	end
	return nil
end

local DG_State = {
	AutoParry = false,
	ParryChance = 100,
	ParryDelayMs = 0,
	GodMode = false,
	AutoDodge = false,
	DodgeChance = 100,
	SkinApply = true,
}

local DG_Stats = {
	parried = 0,
	blocked = 0,
	missed = 0,
	dodged = 0,
}

local DG_ParryOverrideActive = false

local function triggerActionState(stateField, impactId)
	local handler = getLocalCharacterHandler()
	if not handler then
		return
	end
	if stateField == "IsParrying" and handler.IsParrying == true then
		return
	end

	local actionManager = handler.ActionManager
	local previousState = handler[stateField]
	handler[stateField] = true
	if stateField == "IsParrying" then
		DG_ParryOverrideActive = true
	end

	task.spawn(function()
		local deadline = os.clock() + 0.6
		while not scriptUnloaded do
			RunService.Heartbeat:Wait()
			local stillUnresolved = (actionManager and actionManager.UnresolvedImpacts and actionManager.UnresolvedImpacts[impactId] ~= nil)
			if (not stillUnresolved) or os.clock() > deadline then
				break
			end
		end

		local currentHandler = getLocalCharacterHandler()
		if currentHandler == handler and currentHandler[stateField] == true then
			currentHandler[stateField] = previousState
		end
		if stateField == "IsParrying" then
			DG_ParryOverrideActive = false
		end
	end)
end

local function isValidImpactId(impactId)
	local idType = type(impactId)
	return idType == "number" or idType == "string"
end

local function isValidImpactMeta(meta)
	if type(meta) == "table" and meta.sourceModule == nil then
		return false
	end
	return true
end

local registerImpactRemote = nil
pcall(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local charUpdate = remotes and remotes:FindFirstChild("PlayerCharacter") and remotes.PlayerCharacter:FindFirstChild("Update")
	registerImpactRemote = charUpdate and charUpdate:FindFirstChild("RegisterImpact")
end)

if registerImpactRemote and registerImpactRemote:IsA("RemoteEvent") then
	trackConn(registerImpactRemote.OnClientEvent:Connect(function(impactId, impactMeta)
		if scriptUnloaded or not isValidImpactId(impactId) then
			return
		end

		if DG_State.GodMode then
			triggerActionState("IsDodging", impactId)
		end

		if DG_State.AutoParry and isValidImpactMeta(impactMeta) then
			local roll = math.random() * 100
			if DG_ParryChanceOrFull(roll, DG_State.ParryChance) then
				local delaySec = (tonumber(DG_State.ParryDelayMs) or 0) / 1000
				local function executeParry()
					if scriptUnloaded or not DG_State.AutoParry then
						return
					end
					DG_Stats.parried += 1
					triggerActionState("IsParrying", impactId)
				end
				if delaySec > 0 then
					task.delay(delaySec, executeParry)
				else
					executeParry()
				end
			else
				DG_Stats.missed += 1
			end
		end

		if DG_State.AutoDodge and (not DG_State.GodMode) and isValidImpactMeta(impactMeta) then
			local roll = math.random() * 100
			if roll <= DG_State.DodgeChance then
				DG_Stats.dodged += 1
				triggerActionState("IsDodging", impactId)
			end
		end
	end))
end

function DG_ParryChanceOrFull(roll, chance)
	return roll <= (tonumber(chance) or 100)
end

-- Weapon Skins & Cosmetic Swapper
local WeaponSkinsByCategory = {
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

local SkinToCategory = {}
local WeaponCategoryList = {}

for categoryName, skinList in pairs(WeaponSkinsByCategory) do
	table.sort(skinList)
	table.insert(WeaponCategoryList, categoryName)
	for _, skinName in ipairs(skinList) do
		SkinToCategory[skinName] = categoryName
	end
end
table.sort(WeaponCategoryList)

local SelectedWeaponCategory = WeaponCategoryList[1] or "Katana"
local SelectedSkinName = (WeaponSkinsByCategory[SelectedWeaponCategory] and WeaponSkinsByCategory[SelectedWeaponCategory][1]) or "DefaultKatana"

local requestSetCurrentWeaponRemote = nil
pcall(function()
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local weaponInv = remotes and remotes:FindFirstChild("WeaponInventory")
	requestSetCurrentWeaponRemote = weaponInv and weaponInv:FindFirstChild("Request_SetCurrentWeapon")
end)

local function stripCategoryPrefix(skinName, categoryName)
	if type(skinName) ~= "string" or type(categoryName) ~= "string" then
		return skinName
	end
	return (skinName:gsub(categoryName, ""))
end

local function swapWeaponCosmeticModel(weaponHandler, cosmeticKey)
	local cosmeticsFolder = weaponHandler
		and weaponHandler.WeaponInfo
		and weaponHandler.WeaponInfo.Cosmetics
		and weaponHandler.WeaponInfo.Cosmetics[cosmeticKey]
	if not cosmeticsFolder then
		return false
	end

	local reqOk, cosmeticModule = pcall(require, cosmeticsFolder)
	if not reqOk or type(cosmeticModule) ~= "table" or not cosmeticModule.WeaponModel then
		return false
	end

	local clonedModel = cosmeticModule.WeaponModel:Clone()
	for _, desc in ipairs(clonedModel:GetDescendants()) do
		if desc:IsA("BasePart") then
			desc.CanCollide = false
			desc.CanQuery = false
			desc.CanTouch = false
			desc.Massless = true
		end
	end

	local modelParent = (weaponHandler.WeaponModel and weaponHandler.WeaponModel.Parent) or weaponHandler.WeaponInstance
	if weaponHandler.WeaponModel then
		pcall(function()
			weaponHandler.WeaponModel:Destroy()
		end)
	end

	local blade = clonedModel:FindFirstChild("Blade")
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

	clonedModel.Parent = modelParent
	weaponHandler.WeaponModel = clonedModel
	weaponHandler.Blade = blade
	weaponHandler.Trail = trail
	weaponHandler.UltimateTrail = ultimateTrail
	weaponHandler.CurrentCosmetic = cosmeticKey
	weaponHandler.CosmeticInfo = cosmeticModule
	return true
end

local function applySelectedSkinNow()
	local handler = getLocalCharacterHandler()
	if not handler or type(handler.GetEquippedWeaponHandler) ~= "function" then
		return false
	end
	local weaponHandler = handler:GetEquippedWeaponHandler()
	if not weaponHandler then
		return false
	end

	local category = SkinToCategory[SelectedSkinName]
	if not category or handler.EquippedWeapon ~= category then
		return false
	end

	local cosmeticKey = stripCategoryPrefix(SelectedSkinName, category)
	if weaponHandler.CurrentCosmetic == cosmeticKey then
		return true
	end

	local done = false
	local appliedOk = false

	local thread = coroutine.create(function()
		appliedOk = pcall(swapWeaponCosmeticModel, weaponHandler, cosmeticKey)
		done = true
	end)

	pcall(setthreadcontext, thread, 8)
	pcall(coroutine.resume, thread)

	local deadline = os.clock() + 2
	while not done and os.clock() < deadline do
		task.wait()
	end

	return appliedOk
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
-- SIDEBAR TABS: COMBAT, VISUAL, MOMENT, SETTING
-- ==========================================
AddCategory("Main")
local CombatPage = AddTab("Combat", "crosshair", "Combat")
local VisualPage = AddTab("Visual", "incognito", "Visual")
local MomentPage = AddTab("Moment", "activity", "Moment")

AddCategory("Other")
local SettingPage = AddTab("Setting", "gear-fill", "Setting")

-- Initialize Visuals Module
local Visuals = createVisualsModule({
	RunService = RunService,
	trackConn = trackConn,
	getCamera = function() return workspace.CurrentCamera end,
	getAccentColor = function() return Theme.Accent end,
})

-- ==========================================
-- COMBAT TAB UI CONTROLS (AUTO PARRY, GOD MODE, AUTO DODGE, SKIN CHANGER)
-- ==========================================
local CombatLeft, CombatRight = CreatePageColumns(CombatPage)

AddSectionHeader(CombatLeft, "Defense & Parry")
AddToggle(CombatLeft, "Auto Parry", false, function(v)
	DG_State.AutoParry = v
end)

AddSlider(CombatLeft, "Parry Chance", 1, 100, 100, 0, "%", function(v)
	DG_ParryChanceOrFull(0, 0) -- no-op guard
	DG_State.ParryChance = v
end)

AddSlider(CombatLeft, "Parry Delay", 0, 250, 0, 0, "ms", function(v)
	DG_State.ParryDelayMs = v
end)

AddToggle(CombatLeft, "God Mode", false, function(v)
	DG_State.GodMode = v
end)

AddToggle(CombatLeft, "Auto Dodge", false, function(v)
	DG_State.AutoDodge = v
end)

AddSlider(CombatLeft, "Dodge Chance", 1, 100, 100, 0, "%", function(v)
	DG_State.DodgeChance = v
end)

local SessionCounterLabel = AddStatusLabel(CombatLeft, "Parried: 0 | Dodged: 0")
AddButton(CombatLeft, "Reset Counter", function()
	DG_Stats.parried = 0
	DG_Stats.blocked = 0
	DG_Stats.missed = 0
	DG_Stats.dodged = 0
	SessionCounterLabel.Text = "Parried: 0 | Dodged: 0"
end)

AddSectionHeader(CombatRight, "Skin Changer")
AddToggle(CombatRight, "Apply Skin", true, function(v)
	DG_State.SkinApply = v
end)

AddDropdown(CombatRight, "Equip Weapon", WeaponCategoryList, SelectedWeaponCategory, function(opt)
	if type(opt) == "string" then
		SelectedWeaponCategory = opt
		if requestSetCurrentWeaponRemote and requestSetCurrentWeaponRemote:IsA("RemoteEvent") then
			pcall(function()
				requestSetCurrentWeaponRemote:FireServer(opt)
			end)
		end
	end
end)

for _, categoryName in ipairs(WeaponCategoryList) do
	local skinOptions = WeaponSkinsByCategory[categoryName]
	AddDropdown(CombatRight, categoryName, skinOptions, skinOptions[1], function(opt)
		if type(opt) == "string" then
			SelectedSkinName = opt
		end
	end)
end

AddButton(CombatRight, "Apply Now", function()
	applySelectedSkinNow()
end)

-- ==========================================
-- VISUAL TAB UI CONTROLS
-- ==========================================
local VisualLeft, VisualRight = CreatePageColumns(VisualPage)

AddSectionHeader(VisualLeft, "Screen & World")
AddToggle(VisualLeft, "Crosshair", false, function(v)
	Visuals.SetCrosshair(v)
end)

AddToggle(VisualLeft, "Sky Changer", false, function(v)
	Visuals.SetSkyChanger(v)
end)

AddDropdown(VisualLeft, "Sky Preset", WorldNames, WorldNames[1], function(opt)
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

AddToggle(SetLeft, "Snowfall", true, function(v)
	setSnowfallEnabled(v)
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

	if SnowfallEnabled and MainFrame.Visible then
		local boundsX = math.max(MainFrame.AbsoluteSize.X, 680)
		local boundsY = math.max(MainFrame.AbsoluteSize.Y, 440)
		for _, flake in ipairs(snowflakes) do
			flake.phase += dt * flake.swayFreq
			flake.y += flake.fallSpeed * dt
			local swayX = math.sin(flake.phase) * flake.swayAmp
			flake.frame.Position = UDim2.fromOffset(flake.x + swayX, flake.y)
			if flake.y > (boundsY + 12) then
				resetSnowflake(flake, false)
			end
		end
	end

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
end))

trackConn(RunService.Heartbeat:Connect(function()
	if scriptUnloaded then return end

	if SessionCounterLabel and SessionCounterLabel.Parent then
		SessionCounterLabel.Text = "Parried: " .. tostring(DG_Stats.parried) .. " | Dodged: " .. tostring(DG_Stats.dodged)
	end

	if DG_State.SkinApply then
		local handler = getLocalCharacterHandler()
		local category = handler and SkinToCategory[SelectedSkinName]
		if handler and category and handler.EquippedWeapon == category and type(handler.GetEquippedWeaponHandler) == "function" then
			local weaponHandler = handler:GetEquippedWeaponHandler()
			local cosmeticKey = stripCategoryPrefix(SelectedSkinName, category)
			if weaponHandler and weaponHandler.CurrentCosmetic ~= cosmeticKey then
				pcall(swapWeaponCosmeticModel, weaponHandler, cosmeticKey)
			end
		end
	end
end))

ScreenGui.Destroying:Connect(function()
	scriptUnloaded = true
	setNoclip(false)
	setAntiFling(false)
	restoreMovementDefaults()
	local handler = getLocalCharacterHandler()
	if handler and DG_ParryOverrideActive then
		handler.IsParrying = nil
	end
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
end)

if Tabs[1] then
	Tabs[1].Page.Visible = true
	Tabs[1].Label.TextColor3 = Theme.TextPrimary
	SubTabLabel.Text = Tabs[1].SubHeader
end
