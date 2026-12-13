-- Kerr hub Black & White Aesthetic Script Loader (Standalone Luau UI)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local CurrentPlaceId = game.PlaceId

-- Configuration
local Config = {
	FolderName = "Kerr hub",
	HubName = "Kerr hub",
	Subtitle = "monochrome loader",
	AutoRunMatchedPlace = true, -- Only auto-runs if current PlaceId matches a configured game
	KickOnWrongGame = true, -- Automatically kicks player if running on an unsupported/other game
	KickMessage = "[Kerr hub] This script is not supported in this game. You have been kicked.",
	LogoUrl = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/ee9e294b-1188-4e15-a17d-e98e53669cdb.jpeg",
	BackgroundUrl = "https://raw.githubusercontent.com/KerrHub/Kerrhub.png/refs/heads/main/_.jpeg",
	BackgroundTransparency = 0.72, -- Lower = clearer background photo, higher = deeper obsidian contrast
	Games = {
		{
			Name = "Murder Mystery 2",
			PlaceId = 142823291,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/76050789-fb77-4d4b-a625-1aa42f286d0b.jpeg",
			AccentTop = Color3.fromRGB(255, 255, 255),
			AccentBottom = Color3.fromRGB(16, 16, 18),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/MM2"))()
			end,
		},
		{
			Name = "[Fps] One Tap",
			PlaceId = 90568084448279,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261129_041849.jpg",
			AccentTop = Color3.fromRGB(235, 235, 238),
			AccentBottom = Color3.fromRGB(12, 12, 14),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/One%20Tap"))()
			end,
		},
		{
			Name = "Break and Steal 💎",
			PlaceId = 125730095621404,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261129_050132.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/Break%20and%20steal"))()
			end,
		},
		{
			Name = "Heavyweight Fishing",
			PlaceId = 98502499119821,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261130_035141.jpg",
			AccentTop = Color3.fromRGB(250, 250, 252),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/Kerr%20Hub"))()
			end,
		},
		{
			Name = "Draw Me! 🎨",
			PlaceId = 80898524797320,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261201_031202.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/Draw%20me"))()
			end,
		},
		{
			Name = "Throw Food For Animals",
			PlaceId = 120219252362013,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/SAVE_20261202_021729.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/Throw%20animal"))()
			end,
		},
		{
			Name = "Dueling-Grounds",
			PlaceId = 94217045453265,
			IconUrl = "https://raw.githubusercontent.com/KerrHub/Game-png/refs/heads/main/IMG-20261213-WA0000.jpg",
			AccentTop = Color3.fromRGB(245, 245, 247),
			AccentBottom = Color3.fromRGB(14, 14, 16),
			OnRun = function()
				loadstring(game:HttpGet("https://raw.githubusercontent.com/KerrHub/Kerr-Hub/refs/heads/main/DuelingGrounds"))()
			end,
		},
	},
}

local function isPlaceSupported(placeId)
	for _, gameInfo in ipairs(Config.Games) do
		if gameInfo.PlaceId == placeId then
			return true, gameInfo
		end
	end
	return false, nil
end

local function kickWrongGame()
	if not Config.KickOnWrongGame then
		return
	end
	pcall(function()
		if LocalPlayer then
			LocalPlayer:Kick(Config.KickMessage)
		end
	end)
end

local hasMatchedGame, matchedGame = isPlaceSupported(CurrentPlaceId)

-- Safe GUI parent helper
local function getGuiParent()
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then
			return hui
		end
	end
	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then
		return core
	end
	if LocalPlayer then
		return LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui")
	end
	return nil
end

local ScreenGui = nil
local isExecutingScript = false

local function destroyLoader()
	if ScreenGui and ScreenGui.Parent then
		ScreenGui:Destroy()
	end
end

local function executeGameScript(gameInfo, buttonRef)
	if isExecutingScript or not gameInfo or typeof(gameInfo.OnRun) ~= "function" then
		return
	end

	-- Kick if current game does not match the selected/supported game PlaceId
	if gameInfo.PlaceId ~= CurrentPlaceId then
		kickWrongGame()
		return
	end

	isExecutingScript = true

	if buttonRef and buttonRef.Parent then
		buttonRef.Text = "LOADING..."
	end

	task.spawn(function()
		local ok, err = pcall(gameInfo.OnRun)
		if ok then
			destroyLoader()
		else
			warn("[" .. tostring(Config.FolderName) .. "] Script error for " .. tostring(gameInfo.Name) .. ": " .. tostring(err))
			if ScreenGui then
				ScreenGui.Enabled = true
			end
			if buttonRef and buttonRef.Parent then
				buttonRef.Text = "ERROR"
				task.wait(1.5)
				if buttonRef and buttonRef.Parent then
					buttonRef.Text = "RUN"
				end
			end
			isExecutingScript = false
		end
	end)
end

-- Fast path: execute immediately on matched game without waiting on asset downloads or UI creation
if Config.AutoRunMatchedPlace and hasMatchedGame and matchedGame then
	executeGameScript(matchedGame, nil)
	return
end

-- Safe folder creation helper
local function ensureHubFolder()
	if typeof(makefolder) == "function" then
		pcall(function()
			if not (typeof(isfolder) == "function" and isfolder(Config.FolderName)) then
				makefolder(Config.FolderName)
			end
		end)
	end
end

ensureHubFolder()

-- Cached image resolver so each URL is fetched/written once
local AssetCache = {}
local function resolveImageUrl(url, fileName)
	if not url or url == "" then
		return ""
	end
	if AssetCache[url] then
		return AssetCache[url]
	end
	if typeof(getcustomasset) == "function" and typeof(writefile) == "function" and typeof(game.HttpGet) == "function" then
		local filePath = Config.FolderName .. "/" .. fileName
		local ok, assetId = pcall(function()
			if typeof(isfile) == "function" and isfile(filePath) then
				return getcustomasset(filePath)
			end
			local imageBytes = game:HttpGet(url)
			writefile(filePath, imageBytes)
			return getcustomasset(filePath)
		end)
		if ok and assetId and assetId ~= "" then
			AssetCache[url] = assetId
			return assetId
		end
	end
	AssetCache[url] = url
	return url
end

local function applyAsyncImage(imageObject, url, fileName, fallbackImage)
	if not imageObject then
		return
	end
	if fallbackImage and fallbackImage ~= "" then
		imageObject.Image = fallbackImage
	end
	if not url or url == "" then
		return
	end
	if AssetCache[url] then
		imageObject.Image = AssetCache[url]
		return
	end
	task.spawn(function()
		local resolved = resolveImageUrl(url, fileName)
		if imageObject and imageObject.Parent and resolved and resolved ~= "" then
			imageObject.Image = resolved
		end
	end)
end

-- Remove previous instance if re-executed
local parentGui = getGuiParent()
if not parentGui then
	return
end

local existing = parentGui:FindFirstChild("KerrHubLoaderUI")
if existing then
	existing:Destroy()
end

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KerrHubLoaderUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Enabled = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Main Window (Obsidian & Crisp Ivory Aesthetic)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.fromOffset(830, 490)
MainFrame.Position = UDim2.new(0.5, -415, 0.5, -245)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(245, 245, 247)
MainStroke.Transparency = 0.84
MainStroke.Thickness = 1
MainStroke.Parent = MainFrame

-- Custom Background Layer
local BackgroundImage = Instance.new("ImageLabel")
BackgroundImage.Name = "BackgroundImage"
BackgroundImage.Size = UDim2.fromScale(1, 1)
BackgroundImage.Position = UDim2.fromScale(0, 0)
BackgroundImage.BackgroundTransparency = 1
BackgroundImage.BorderSizePixel = 0
BackgroundImage.Image = ""
BackgroundImage.ImageColor3 = Color3.fromRGB(220, 220, 225)
BackgroundImage.ScaleType = Enum.ScaleType.Crop
BackgroundImage.ZIndex = 0
BackgroundImage.Parent = MainFrame

local BackgroundCorner = Instance.new("UICorner")
BackgroundCorner.CornerRadius = UDim.new(0, 14)
BackgroundCorner.Parent = BackgroundImage

local BackgroundTint = Instance.new("Frame")
BackgroundTint.Name = "BackgroundTint"
BackgroundTint.Size = UDim2.fromScale(1, 1)
BackgroundTint.Position = UDim2.fromScale(0, 0)
BackgroundTint.BackgroundColor3 = Color3.fromRGB(8, 8, 10)
BackgroundTint.BackgroundTransparency = math.clamp(Config.BackgroundTransparency or 0.72, 0, 1)
BackgroundTint.BorderSizePixel = 0
BackgroundTint.ZIndex = 1
BackgroundTint.Parent = MainFrame

local TintCorner = Instance.new("UICorner")
TintCorner.CornerRadius = UDim.new(0, 14)
TintCorner.Parent = BackgroundTint

-- Top Minimalist Header Bar
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 62)
TopBar.Position = UDim2.fromOffset(0, 0)
TopBar.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 3
TopBar.Parent = MainFrame

local TopDivider = Instance.new("Frame")
TopDivider.Name = "TopDivider"
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.new(0, 0, 1, -1)
TopDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopDivider.BackgroundTransparency = 0.88
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 4
TopDivider.Parent = TopBar

local BrandLogo = Instance.new("ImageLabel")
BrandLogo.Name = "BrandLogo"
BrandLogo.Size = UDim2.fromOffset(38, 38)
BrandLogo.Position = UDim2.fromOffset(16, 12)
BrandLogo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
BrandLogo.BorderSizePixel = 0
BrandLogo.Image = ""
BrandLogo.ScaleType = Enum.ScaleType.Crop
BrandLogo.ZIndex = 4
BrandLogo.Parent = TopBar

local BrandLogoCorner = Instance.new("UICorner")
BrandLogoCorner.CornerRadius = UDim.new(0, 10)
BrandLogoCorner.Parent = BrandLogo

local BrandLogoStroke = Instance.new("UIStroke")
BrandLogoStroke.Color = Color3.fromRGB(255, 255, 255)
BrandLogoStroke.Transparency = 0.45
BrandLogoStroke.Thickness = 1
BrandLogoStroke.Parent = BrandLogo

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.fromOffset(260, 22)
TitleLabel.Position = UDim2.fromOffset(64, 11)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = string.upper(Config.HubName)
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.ZIndex = 4
TitleLabel.Parent = TopBar

local SubtitleLabel = Instance.new("TextLabel")
SubtitleLabel.Size = UDim2.fromOffset(260, 16)
SubtitleLabel.Position = UDim2.fromOffset(64, 33)
SubtitleLabel.BackgroundTransparency = 1
SubtitleLabel.Text = string.upper(Config.Subtitle)
SubtitleLabel.TextColor3 = Color3.fromRGB(165, 165, 172)
SubtitleLabel.TextSize = 10
SubtitleLabel.Font = Enum.Font.GothamMedium
SubtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
SubtitleLabel.ZIndex = 4
SubtitleLabel.Parent = TopBar

-- Close ("X") Button in Top Header
local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.fromOffset(32, 32)
CloseButton.Position = UDim2.new(1, -46, 0.5, -16)
CloseButton.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
CloseButton.BackgroundTransparency = 0.15
CloseButton.BorderSizePixel = 0
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.TextSize = 13
CloseButton.Font = Enum.Font.GothamBold
CloseButton.AutoButtonColor = true
CloseButton.ZIndex = 5
CloseButton.Parent = TopBar

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseButton

local CloseStroke = Instance.new("UIStroke")
CloseStroke.Color = Color3.fromRGB(255, 255, 255)
CloseStroke.Transparency = 0.72
CloseStroke.Thickness = 1
CloseStroke.Parent = CloseButton

-- Left Slim Monochrome Rail
local Rail = Instance.new("Frame")
Rail.Name = "Rail"
Rail.Size = UDim2.new(0, 168, 1, -63)
Rail.Position = UDim2.fromOffset(0, 63)
Rail.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
Rail.BackgroundTransparency = 0.32
Rail.BorderSizePixel = 0
Rail.ZIndex = 3
Rail.Parent = MainFrame

local RailDivider = Instance.new("Frame")
RailDivider.Name = "RailDivider"
RailDivider.Size = UDim2.new(0, 1, 1, 0)
RailDivider.Position = UDim2.new(1, -1, 0, 0)
RailDivider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
RailDivider.BackgroundTransparency = 0.88
RailDivider.BorderSizePixel = 0
RailDivider.ZIndex = 4
RailDivider.Parent = Rail

local NavTitle = Instance.new("TextLabel")
NavTitle.Size = UDim2.new(1, -24, 0, 18)
NavTitle.Position = UDim2.fromOffset(14, 16)
NavTitle.BackgroundTransparency = 1
NavTitle.Text = "INDEX"
NavTitle.TextColor3 = Color3.fromRGB(130, 130, 138)
NavTitle.TextSize = 10
NavTitle.Font = Enum.Font.GothamBold
NavTitle.TextXAlignment = Enum.TextXAlignment.Left
NavTitle.ZIndex = 4
NavTitle.Parent = Rail

local ActiveNavButton = Instance.new("TextButton")
ActiveNavButton.Name = "ScriptNav"
ActiveNavButton.Size = UDim2.new(1, -20, 0, 36)
ActiveNavButton.Position = UDim2.fromOffset(10, 40)
ActiveNavButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
ActiveNavButton.BorderSizePixel = 0
ActiveNavButton.Text = "   SCRIPT"
ActiveNavButton.TextColor3 = Color3.fromRGB(10, 10, 12)
ActiveNavButton.TextSize = 12
ActiveNavButton.Font = Enum.Font.GothamBold
ActiveNavButton.TextXAlignment = Enum.TextXAlignment.Left
ActiveNavButton.AutoButtonColor = false
ActiveNavButton.ZIndex = 4
ActiveNavButton.Parent = Rail

local ActiveNavCorner = Instance.new("UICorner")
ActiveNavCorner.CornerRadius = UDim.new(0, 8)
ActiveNavCorner.Parent = ActiveNavButton

local ActiveIndicator = Instance.new("Frame")
ActiveIndicator.Size = UDim2.fromOffset(4, 16)
ActiveIndicator.Position = UDim2.fromOffset(8, 10)
ActiveIndicator.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
ActiveIndicator.BorderSizePixel = 0
ActiveIndicator.ZIndex = 5
ActiveIndicator.Parent = ActiveNavButton

local IndicatorCorner = Instance.new("UICorner")
IndicatorCorner.CornerRadius = UDim.new(1, 0)
IndicatorCorner.Parent = ActiveIndicator

local FooterInfo = Instance.new("TextLabel")
FooterInfo.Size = UDim2.new(1, -24, 0, 42)
FooterInfo.Position = UDim2.new(0, 12, 1, -54)
FooterInfo.BackgroundTransparency = 1
FooterInfo.Text = "BW EDITION\nTOGGLE: RIGHT SHIFT"
FooterInfo.TextColor3 = Color3.fromRGB(145, 145, 152)
FooterInfo.TextSize = 10
FooterInfo.Font = Enum.Font.GothamMedium
FooterInfo.TextXAlignment = Enum.TextXAlignment.Left
FooterInfo.ZIndex = 4
FooterInfo.Parent = Rail

-- Main Workspace Canvas
local ContentArea = Instance.new("ScrollingFrame")
ContentArea.Name = "ContentArea"
ContentArea.Size = UDim2.new(1, -186, 1, -79)
ContentArea.Position = UDim2.fromOffset(178, 71)
ContentArea.BackgroundTransparency = 1
ContentArea.ScrollBarThickness = 3
ContentArea.ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255)
ContentArea.CanvasSize = UDim2.new(0, 0, 0, 0)
ContentArea.AutomaticCanvasSize = Enum.AutomaticSize.Y
ContentArea.ZIndex = 3
ContentArea.Parent = MainFrame

local ContentLayout = Instance.new("UIListLayout")
ContentLayout.Padding = UDim.new(0, 14)
ContentLayout.SortOrder = Enum.SortOrder.LayoutOrder
ContentLayout.Parent = ContentArea

-- Header Row with Label + Small SearchBar
local HeaderRow = Instance.new("Frame")
HeaderRow.Name = "HeaderRow"
HeaderRow.Size = UDim2.new(1, -6, 0, 28)
HeaderRow.BackgroundTransparency = 1
HeaderRow.LayoutOrder = 1
HeaderRow.ZIndex = 4
HeaderRow.Parent = ContentArea

local SectionLabel = Instance.new("TextLabel")
SectionLabel.Size = UDim2.new(1, -196, 1, 0)
SectionLabel.Position = UDim2.fromOffset(0, 0)
SectionLabel.BackgroundTransparency = 1
SectionLabel.Text = "AVAILABLE GAMES  —  " .. tostring(#Config.Games) .. " READY"
SectionLabel.TextColor3 = Color3.fromRGB(220, 220, 226)
SectionLabel.TextSize = 11
SectionLabel.Font = Enum.Font.GothamBold
SectionLabel.TextXAlignment = Enum.TextXAlignment.Left
SectionLabel.TextTruncate = Enum.TextTruncate.AtEnd
SectionLabel.ZIndex = 4
SectionLabel.Parent = HeaderRow

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.fromOffset(186, 26)
SearchBox.Position = UDim2.new(1, -186, 0.5, -13)
SearchBox.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
SearchBox.BackgroundTransparency = 0.15
SearchBox.BorderSizePixel = 0
SearchBox.PlaceholderText = "Search game..."
SearchBox.PlaceholderColor3 = Color3.fromRGB(130, 130, 138)
SearchBox.Text = ""
SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchBox.TextSize = 11
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 5
SearchBox.Parent = HeaderRow

local SearchCorner = Instance.new("UICorner")
SearchCorner.CornerRadius = UDim.new(0, 7)
SearchCorner.Parent = SearchBox

local SearchStroke = Instance.new("UIStroke")
SearchStroke.Color = Color3.fromRGB(255, 255, 255)
SearchStroke.Transparency = 0.76
SearchStroke.Thickness = 1
SearchStroke.Parent = SearchBox

local GridHolder = Instance.new("Frame")
GridHolder.Size = UDim2.new(1, -6, 0, 0)
GridHolder.AutomaticSize = Enum.AutomaticSize.Y
GridHolder.BackgroundTransparency = 1
GridHolder.LayoutOrder = 2
GridHolder.ZIndex = 4
GridHolder.Parent = ContentArea

local GridLayout = Instance.new("UIGridLayout")
GridLayout.CellSize = UDim2.new(0.49, 0, 0, 156)
GridLayout.CellPadding = UDim2.fromOffset(12, 12)
GridLayout.SortOrder = Enum.SortOrder.LayoutOrder
GridLayout.Parent = GridHolder

local builtCards = {}

-- Build Monochrome Editorial Cards
for i, gameInfo in ipairs(Config.Games) do
	local isCurrentGame = (gameInfo.PlaceId == CurrentPlaceId)

	local Card = Instance.new("Frame")
	Card.Name = gameInfo.Name
	Card.BackgroundColor3 = Color3.fromRGB(18, 18, 21)
	Card.BackgroundTransparency = 0.14
	Card.BorderSizePixel = 0
	Card.LayoutOrder = i
	Card.ClipsDescendants = true
	Card.ZIndex = 5
	Card.Parent = GridHolder

	local CardCorner = Instance.new("UICorner")
	CardCorner.CornerRadius = UDim.new(0, 12)
	CardCorner.Parent = Card

	local CardStroke = Instance.new("UIStroke")
	CardStroke.Color = Color3.fromRGB(255, 255, 255)
	CardStroke.Transparency = isCurrentGame and 0.35 or 0.82
	CardStroke.Thickness = isCurrentGame and 1.5 or 1
	CardStroke.Parent = Card

	local Gradient = Instance.new("UIGradient")
	Gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, gameInfo.AccentTop),
		ColorSequenceKeypoint.new(1, gameInfo.AccentBottom),
	})
	Gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.86),
		NumberSequenceKeypoint.new(1, 0.18),
	})
	Gradient.Rotation = 135
	Gradient.Parent = Card

	local Icon = Instance.new("ImageLabel")
	Icon.Size = UDim2.fromOffset(50, 50)
	Icon.Position = UDim2.fromOffset(14, 14)
	Icon.BackgroundColor3 = Color3.fromRGB(12, 12, 14)
	Icon.Image = ""
	Icon.ScaleType = Enum.ScaleType.Crop
	Icon.ZIndex = 6
	Icon.Parent = Card

	applyAsyncImage(Icon, gameInfo.IconUrl, "game_" .. tostring(gameInfo.PlaceId) .. ".jpeg", Config.LogoUrl)

	local IconCorner = Instance.new("UICorner")
	IconCorner.CornerRadius = UDim.new(0, 10)
	IconCorner.Parent = Icon

	local IconStroke = Instance.new("UIStroke")
	IconStroke.Color = Color3.fromRGB(255, 255, 255)
	IconStroke.Transparency = 0.65
	IconStroke.Thickness = 1
	IconStroke.Parent = Icon

	local GameTitle = Instance.new("TextLabel")
	GameTitle.Size = UDim2.new(1, -82, 0, 24)
	GameTitle.Position = UDim2.fromOffset(74, 14)
	GameTitle.BackgroundTransparency = 1
	GameTitle.Text = gameInfo.Name
	GameTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	GameTitle.TextSize = 15
	GameTitle.Font = Enum.Font.GothamBold
	GameTitle.TextXAlignment = Enum.TextXAlignment.Left
	GameTitle.TextTruncate = Enum.TextTruncate.AtEnd
	GameTitle.ZIndex = 6
	GameTitle.Parent = Card

	local statusText = isCurrentGame
		and ("ID " .. tostring(gameInfo.PlaceId) .. "  •  ACTIVE MATCH")
		or ("ID " .. tostring(gameInfo.PlaceId) .. "  •  AVAILABLE")

	local PlaceTag = Instance.new("TextLabel")
	PlaceTag.Size = UDim2.new(1, -82, 0, 18)
	PlaceTag.Position = UDim2.fromOffset(74, 39)
	PlaceTag.BackgroundTransparency = 1
	PlaceTag.Text = statusText
	PlaceTag.TextColor3 = isCurrentGame and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(178, 178, 186)
	PlaceTag.TextSize = 11
	PlaceTag.Font = Enum.Font.GothamMedium
	PlaceTag.TextXAlignment = Enum.TextXAlignment.Left
	PlaceTag.TextTruncate = Enum.TextTruncate.AtEnd
	PlaceTag.ZIndex = 6
	PlaceTag.Parent = Card

	-- Crisp High-Contrast Black/White Action Button
	local RunButton = Instance.new("TextButton")
	RunButton.Size = UDim2.new(1, -28, 0, 38)
	RunButton.Position = UDim2.new(0, 14, 1, -52)
	RunButton.BackgroundColor3 = isCurrentGame and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(24, 24, 28)
	RunButton.BackgroundTransparency = isCurrentGame and 0 or 0.12
	RunButton.BorderSizePixel = 0
	RunButton.Text = "RUN"
	RunButton.TextColor3 = isCurrentGame and Color3.fromRGB(10, 10, 12) or Color3.fromRGB(255, 255, 255)
	RunButton.TextSize = 13
	RunButton.Font = Enum.Font.GothamBold
	RunButton.AutoButtonColor = true
	RunButton.ZIndex = 6
	RunButton.Parent = Card

	local RunCorner = Instance.new("UICorner")
	RunCorner.CornerRadius = UDim.new(0, 8)
	RunCorner.Parent = RunButton

	local RunStroke = Instance.new("UIStroke")
	RunStroke.Color = Color3.fromRGB(255, 255, 255)
	RunStroke.Transparency = isCurrentGame and 1 or 0.65
	RunStroke.Thickness = 1
	RunStroke.Parent = RunButton

	RunButton.MouseButton1Click:Connect(function()
		executeGameScript(gameInfo, RunButton)
	end)

	table.insert(builtCards, {
		Frame = Card,
		SearchHaystack = string.lower(tostring(gameInfo.Name) .. " " .. tostring(gameInfo.PlaceId)),
	})
end

local function applyGameFilter()
	local query = string.lower(string.match(SearchBox.Text, "^%s*(.-)%s*$") or "")
	local visibleCount = 0

	for _, entry in ipairs(builtCards) do
		local matches = (query == "") or (string.find(entry.SearchHaystack, query, 1, true) ~= nil)
		entry.Frame.Visible = matches
		if matches then
			visibleCount += 1
		end
	end

	SectionLabel.Text = "AVAILABLE GAMES  —  " .. tostring(visibleCount) .. " READY"
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(applyGameFilter)

-- Helper to make any GUI element draggable anywhere on screen (Touch + Mouse)
local function makeDraggable(targetFrame, onTap)
	local dragging = false
	local activeInput = nil
	local dragStart = nil
	local startPos = nil
	local movedDistance = 0
	local TAP_THRESHOLD = 6

	targetFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if not dragging then
				dragging = true
				activeInput = input
				dragStart = input.Position
				startPos = targetFrame.Position
				movedDistance = 0
			end
		end
	end)

	targetFrame.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			activeInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput and dragStart and startPos then
			local delta = input.Position - dragStart
			movedDistance = math.max(movedDistance, delta.Magnitude)
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if dragging and input == activeInput then
			local wasTap = movedDistance <= TAP_THRESHOLD
			dragging = false
			activeInput = nil
			if wasTap and typeof(onTap) == "function" then
				onTap()
			end
		end
	end)
end

-- Draggable Floating Toggle Button (Touch + Mouse) with Custom Logo
local FloatingToggle = Instance.new("ImageButton")
FloatingToggle.Name = "FloatingToggle"
FloatingToggle.Size = UDim2.fromOffset(54, 54)
FloatingToggle.Position = UDim2.new(0, 20, 0.5, -27)
FloatingToggle.BackgroundColor3 = Color3.fromRGB(14, 14, 17)
FloatingToggle.BorderSizePixel = 0
FloatingToggle.Image = ""
FloatingToggle.ScaleType = Enum.ScaleType.Crop
FloatingToggle.AutoButtonColor = false
FloatingToggle.Active = true
FloatingToggle.ZIndex = 20
FloatingToggle.Parent = ScreenGui

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 14)
ToggleCorner.Parent = FloatingToggle

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Color = Color3.fromRGB(255, 255, 255)
ToggleStroke.Transparency = 0.2
ToggleStroke.Thickness = 1.5
ToggleStroke.Parent = FloatingToggle

-- Load brand logo & background in parallel without blocking UI appearance
applyAsyncImage(BrandLogo, Config.LogoUrl, "kerr_hub_logo.jpeg", Config.LogoUrl)
applyAsyncImage(FloatingToggle, Config.LogoUrl, "kerr_hub_logo.jpeg", Config.LogoUrl)
applyAsyncImage(BackgroundImage, Config.BackgroundUrl, "kerr_hub_bg.jpeg", Config.BackgroundUrl)

local function setHubVisible(state)
	MainFrame.Visible = state
	local targetTransp = state and 0.2 or 0.75
	TweenService:Create(ToggleStroke, TweenInfo.new(0.18), { Transparency = targetTransp }):Play()
end

CloseButton.MouseButton1Click:Connect(function()
	setHubVisible(false)
end)

makeDraggable(MainFrame, nil)
makeDraggable(FloatingToggle, function()
	setHubVisible(not MainFrame.Visible)
end)

-- Toggle visibility with RightShift
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and input.KeyCode == Enum.KeyCode.RightShift then
		setHubVisible(not MainFrame.Visible)
	end
end)
