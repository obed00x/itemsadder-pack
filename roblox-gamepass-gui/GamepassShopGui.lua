--[[
	GamepassShopGui.lua
	Script que construye la GUI de tienda de gamepasses en Roblox.
	Colocar como LocalScript dentro de StarterGui.

	USO:
	  1. Crea un LocalScript en StarterGui.
	  2. Pega este código.
	  3. Edita la tabla GAMEPASSES con tus IDs reales y precios.
	  4. ¡Listo! Los jugadores verán un botón "Tienda" y podrán comprar gamepasses.
]]

local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

---------------------------------------------------------------------------
-- CONFIGURACIÓN: Edita aquí tus gamepasses
---------------------------------------------------------------------------
local GAMEPASSES = {
	{ id = 123456,  name = "VIP",            price = "49 R$",  icon = "rbxassetid://0" },
	{ id = 789012,  name = "2x Coins",       price = "99 R$",  icon = "rbxassetid://0" },
	{ id = 345678,  name = "Speed Boost",    price = "29 R$",  icon = "rbxassetid://0" },
	{ id = 901234,  name = "Radio",          price = "149 R$", icon = "rbxassetid://0" },
	{ id = 567890,  name = "Extra Inventory", price = "79 R$", icon = "rbxassetid://0" },
}

---------------------------------------------------------------------------
-- COLORES Y ESTILOS
---------------------------------------------------------------------------
local COLORS = {
	background    = Color3.fromRGB(20, 20, 30),
	header        = Color3.fromRGB(30, 30, 50),
	card          = Color3.fromRGB(35, 35, 55),
	cardHover     = Color3.fromRGB(45, 45, 70),
	accent        = Color3.fromRGB(85, 170, 255),
	accentHover   = Color3.fromRGB(110, 190, 255),
	owned         = Color3.fromRGB(50, 180, 80),
	textPrimary   = Color3.fromRGB(255, 255, 255),
	textSecondary = Color3.fromRGB(180, 180, 200),
	closeBtn      = Color3.fromRGB(220, 60, 60),
	closeBtnHover = Color3.fromRGB(255, 80, 80),
	toggleBtn     = Color3.fromRGB(85, 170, 255),
	toggleHover   = Color3.fromRGB(110, 190, 255),
}

---------------------------------------------------------------------------
-- HELPERS
---------------------------------------------------------------------------
local function tween(obj, props, duration)
	local info = TweenInfo.new(duration or 0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
	TweenService:Create(obj, info, props):Play()
end

local function ownsGamepass(gamepassId)
	local ok, owns = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, player.UserId, gamepassId)
	return ok and owns
end

local function promptPurchase(gamepassId)
	pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, player, gamepassId)
end

---------------------------------------------------------------------------
-- CONSTRUIR GUI
---------------------------------------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "GamepassShop"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

-- Botón para abrir/cerrar la tienda
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleShop"
toggleButton.Size = UDim2.new(0, 130, 0, 40)
toggleButton.Position = UDim2.new(0, 20, 0.5, -20)
toggleButton.AnchorPoint = Vector2.new(0, 0.5)
toggleButton.BackgroundColor3 = COLORS.toggleBtn
toggleButton.Text = "🛒 Tienda"
toggleButton.TextColor3 = COLORS.textPrimary
toggleButton.Font = Enum.Font.GothamBold
toggleButton.TextSize = 16
toggleButton.BorderSizePixel = 0
toggleButton.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleButton

-- Sombra del botón
local toggleStroke = Instance.new("UIStroke")
toggleStroke.Color = Color3.fromRGB(60, 130, 220)
toggleStroke.Thickness = 1.5
toggleStroke.Parent = toggleButton

-- Hover del botón toggle
toggleButton.MouseEnter:Connect(function()
	tween(toggleButton, { BackgroundColor3 = COLORS.toggleHover }, 0.15)
end)
toggleButton.MouseLeave:Connect(function()
	tween(toggleButton, { BackgroundColor3 = COLORS.toggleBtn }, 0.15)
end)

-- Frame principal de la tienda
local mainFrame = Instance.new("Frame")
mainFrame.Name = "ShopFrame"
mainFrame.Size = UDim2.new(0, 500, 0, 420)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.BackgroundColor3 = COLORS.background
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(60, 60, 90)
mainStroke.Thickness = 1.5
mainStroke.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 50)
header.BackgroundColor3 = COLORS.header
header.BorderSizePixel = 0
header.Parent = mainFrame

local headerCorner = Instance.new("UICorner")
headerCorner.CornerRadius = UDim.new(0, 12)
headerCorner.Parent = header

-- Rectángulo inferior del header para tapar esquinas redondeadas abajo
local headerFill = Instance.new("Frame")
headerFill.Size = UDim2.new(1, 0, 0, 12)
headerFill.Position = UDim2.new(0, 0, 1, -12)
headerFill.BackgroundColor3 = COLORS.header
headerFill.BorderSizePixel = 0
headerFill.Parent = header

-- Título
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 15, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "🛒  TIENDA DE GAMEPASSES"
titleLabel.TextColor3 = COLORS.textPrimary
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 18
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = header

-- Botón cerrar
local closeButton = Instance.new("TextButton")
closeButton.Name = "CloseButton"
closeButton.Size = UDim2.new(0, 32, 0, 32)
closeButton.Position = UDim2.new(1, -42, 0.5, -16)
closeButton.BackgroundColor3 = COLORS.closeBtn
closeButton.Text = "✕"
closeButton.TextColor3 = COLORS.textPrimary
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 16
closeButton.BorderSizePixel = 0
closeButton.Parent = header

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeButton

closeButton.MouseEnter:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.closeBtnHover }, 0.15)
end)
closeButton.MouseLeave:Connect(function()
	tween(closeButton, { BackgroundColor3 = COLORS.closeBtn }, 0.15)
end)

-- ScrollingFrame para las tarjetas de gamepasses
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Name = "GamepassList"
scrollFrame.Size = UDim2.new(1, -30, 1, -65)
scrollFrame.Position = UDim2.new(0, 15, 0, 55)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = COLORS.accent
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 10)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

---------------------------------------------------------------------------
-- CREAR TARJETAS DE GAMEPASSES
---------------------------------------------------------------------------
for i, gp in ipairs(GAMEPASSES) do
	local owned = ownsGamepass(gp.id)

	local card = Instance.new("Frame")
	card.Name = "Card_" .. gp.name
	card.Size = UDim2.new(1, 0, 0, 70)
	card.BackgroundColor3 = COLORS.card
	card.BorderSizePixel = 0
	card.LayoutOrder = i
	card.Parent = scrollFrame

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 8)
	cardCorner.Parent = card

	-- Icono
	local icon = Instance.new("ImageLabel")
	icon.Name = "Icon"
	icon.Size = UDim2.new(0, 46, 0, 46)
	icon.Position = UDim2.new(0, 12, 0.5, -23)
	icon.BackgroundColor3 = Color3.fromRGB(50, 50, 75)
	icon.Image = gp.icon
	icon.ScaleType = Enum.ScaleType.Fit
	icon.BorderSizePixel = 0
	icon.Parent = card

	local iconCorner = Instance.new("UICorner")
	iconCorner.CornerRadius = UDim.new(0, 6)
	iconCorner.Parent = icon

	-- Nombre del gamepass
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Name"
	nameLabel.Size = UDim2.new(0, 220, 0, 22)
	nameLabel.Position = UDim2.new(0, 72, 0, 12)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = gp.name
	nameLabel.TextColor3 = COLORS.textPrimary
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextSize = 15
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Parent = card

	-- Precio
	local priceLabel = Instance.new("TextLabel")
	priceLabel.Name = "Price"
	priceLabel.Size = UDim2.new(0, 220, 0, 18)
	priceLabel.Position = UDim2.new(0, 72, 0, 36)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = gp.price
	priceLabel.TextColor3 = COLORS.textSecondary
	priceLabel.Font = Enum.Font.Gotham
	priceLabel.TextSize = 13
	priceLabel.TextXAlignment = Enum.TextXAlignment.Left
	priceLabel.Parent = card

	-- Botón comprar / owned
	local buyButton = Instance.new("TextButton")
	buyButton.Name = "BuyButton"
	buyButton.Size = UDim2.new(0, 100, 0, 34)
	buyButton.Position = UDim2.new(1, -115, 0.5, -17)
	buyButton.BorderSizePixel = 0
	buyButton.Font = Enum.Font.GothamBold
	buyButton.TextSize = 14
	buyButton.TextColor3 = COLORS.textPrimary
	buyButton.Parent = card

	local buyCorner = Instance.new("UICorner")
	buyCorner.CornerRadius = UDim.new(0, 6)
	buyCorner.Parent = buyButton

	if owned then
		buyButton.BackgroundColor3 = COLORS.owned
		buyButton.Text = "✓ Obtenido"
		buyButton.Active = false
	else
		buyButton.BackgroundColor3 = COLORS.accent
		buyButton.Text = "Comprar"

		buyButton.MouseEnter:Connect(function()
			tween(buyButton, { BackgroundColor3 = COLORS.accentHover }, 0.15)
			tween(card, { BackgroundColor3 = COLORS.cardHover }, 0.15)
		end)
		buyButton.MouseLeave:Connect(function()
			tween(buyButton, { BackgroundColor3 = COLORS.accent }, 0.15)
			tween(card, { BackgroundColor3 = COLORS.card }, 0.15)
		end)

		buyButton.MouseButton1Click:Connect(function()
			promptPurchase(gp.id)
		end)
	end
end

---------------------------------------------------------------------------
-- ANIMACIONES DE ABRIR / CERRAR
---------------------------------------------------------------------------
local shopOpen = false

local function openShop()
	shopOpen = true
	mainFrame.Visible = true
	mainFrame.Size = UDim2.new(0, 0, 0, 0)
	mainFrame.GroupTransparency = 1
	tween(mainFrame, { Size = UDim2.new(0, 500, 0, 420), GroupTransparency = 0 }, 0.35)
	toggleButton.Text = "✕ Cerrar"
end

local function closeShop()
	shopOpen = false
	toggleButton.Text = "🛒 Tienda"
	tween(mainFrame, { Size = UDim2.new(0, 0, 0, 0), GroupTransparency = 1 }, 0.25)
	task.delay(0.25, function()
		if not shopOpen then
			mainFrame.Visible = false
		end
	end)
end

toggleButton.MouseButton1Click:Connect(function()
	if shopOpen then
		closeShop()
	else
		openShop()
	end
end)

closeButton.MouseButton1Click:Connect(function()
	closeShop()
end)

---------------------------------------------------------------------------
-- ACTUALIZAR SI SE COMPRA UN GAMEPASS DURANTE LA SESIÓN
---------------------------------------------------------------------------
MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(_, gamepassId, purchased)
	if not purchased then return end
	for _, card in ipairs(scrollFrame:GetChildren()) do
		if card:IsA("Frame") then
			local buyBtn = card:FindFirstChild("BuyButton")
			if buyBtn then
				for _, gp in ipairs(GAMEPASSES) do
					if gp.id == gamepassId and card.Name == "Card_" .. gp.name then
						tween(buyBtn, { BackgroundColor3 = COLORS.owned }, 0.3)
						buyBtn.Text = "✓ Obtenido"
						buyBtn.Active = false
						break
					end
				end
			end
		end
	end
end)
