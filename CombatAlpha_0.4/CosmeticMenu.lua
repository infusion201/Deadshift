local Catalog = require(script.Parent.Cosmetics)
local Models = require(script.Parent.Models)
local A = require(script.Parent.Arsenal)
local Effects = require(script.Parent.CosmeticEffects)
local matches = require(script.Parent.LockerFilter)
local config = require(script.Parent.ReleaseConfig)
local offers = require(script.Parent.ShopOffers)
local Run = game:GetService("RunService")

return function(gui, remote, root, player, gunsmith)
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(0.76, 0.77)
	panel.Position = UDim2.fromScale(0.12, 0.11)
	panel.BackgroundColor3 = Color3.fromRGB(24, 28, 39)
	panel.ZIndex = 20
	panel.Visible = false
	panel.Parent = gui
	local function widget(class, parent, text, x, y, w, h)
		local o = Instance.new(class)
		o.Position = UDim2.fromScale(x, y)
		o.Size = UDim2.fromScale(w, h)
		o.BackgroundColor3 = Color3.fromRGB(41, 49, 64)
		o.BorderSizePixel = 0
		if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
			o.Text = text
			o.TextScaled = true
			o.Font = Enum.Font.GothamMedium
			o.TextColor3 = Color3.fromRGB(227, 239, 244)
		end
		o.Parent = parent
		return o
	end
	local title = widget("TextLabel", panel, "", 0.02, 0.025, 0.36, 0.075)
	local showCrates = require(script.Parent.CrateMenu)(panel, remote)

	local close = widget("TextButton", panel, "Close", 0.79, 0.025, 0.19, 0.075)
	local categories = { "GunSkin", "KnifeSkin", "KnifeStyle", "Elimination", "Dash", "Bundles" }
	local names = { "Gun skins", "Knife skins", "Knife styles", "Eliminations", "Dash", "Bundles" }
	local list = widget("ScrollingFrame", panel, "", 0.02, 0.38, 0.29, 0.51)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 6
	local search = widget("TextBox", panel, "", 0.02, 0.21, 0.29, 0.075)
	search.PlaceholderText = "Search name or rarity"
	search.ClearTextOnFocus = false
	local filter = widget("TextButton", panel, "All items", 0.02, 0.295, 0.29, 0.075)
	local ownedOnly = false
	local viewport = widget("ViewportFrame", panel, "", 0.33, 0.21, 0.65, 0.45)
	viewport.Ambient = Color3.fromRGB(170, 180, 205)
	local world = Instance.new("WorldModel", viewport)
	local camera = Instance.new("Camera", viewport)
	viewport.CurrentCamera = camera
	local description = widget("TextLabel", panel, "", 0.33, 0.67, 0.65, 0.22)
	description.TextWrapped = true
	description.TextYAlignment = Enum.TextYAlignment.Top
	local preview = widget("TextButton", panel, "Replay", 0.02, 0.91, 0.24, 0.07)
	local equip = widget("TextButton", panel, "Equip", 0.27, 0.91, 0.34, 0.07)
	local builds = widget("TextButton", panel, "Gunsmith", 0.62, 0.91, 0.36, 0.07)
	local shop = false
	local buy = widget("TextButton", panel, "", 0.62, 0.91, 0.36, 0.07)
	buy.Visible = false
	local displayedKey
	buy.Activated:Connect(function()
		if displayedKey and buy.Active then
			remote:FireServer("ShopPurchase", displayedKey)
		end
	end)
	local profile = { owned = {}, equipped = Catalog.Defaults }
	local loaded = false
	local picked, bundle
	local category = "GunSkin"
	local gunIndex = 1
	local angle = 0
	local showcase
	local emblem = widget("TextLabel", panel, "", 0.37, 0.29, 0.56, 0.25)
	emblem.Visible = false

	local function dummy()
		for _, shape in
			{
				{ Vector3.new(1, 1, 1), Vector3.new(0, 1.35, 0) },
				{ Vector3.new(1.5, 1.55, 0.65), Vector3.new(0, 0, 0) },
				{ Vector3.new(0.52, 1.5, 0.52), Vector3.new(-0.4, -1.45, 0) },
				{ Vector3.new(0.52, 1.5, 0.52), Vector3.new(0.4, -1.45, 0) },
			}
		do
			local part = Instance.new("Part")
			part.Anchored = true
			part.Size = shape[1]
			part.Position = shape[2]
			part.Color = Color3.fromRGB(64, 75, 97)
			part.Parent = world
		end
	end

	local function draw()
		world:ClearAllChildren()
		buy.Visible = false
		displayedKey = nil
		showcase = nil
		emblem.Visible = false
		if not picked then
			description.Text = "No matching items"
			equip.Visible = false
			preview.Visible = false
			return
		end
		preview.Visible = true
		local selected = picked
		if selected.Category == "GunSkin" then
			local gun = selected.Look.Weapon or A.Order[gunIndex]
			Models.gun(world, nil, A.calculate(gun, {}), {}, selected.Id)
		elseif selected.Category == "KnifeSkin" or selected.Category == "KnifeStyle" then
			local skin = selected.Category == "KnifeSkin" and selected.Id or profile.equipped.KnifeSkin
			local style = selected.Category == "KnifeStyle" and selected.Id or profile.equipped.KnifeStyle
			Models.knife(world, nil, CFrame.new(-0.52, 0, 0), skin, style)
			Models.knife(world, nil, CFrame.new(0.52, 0, 0), skin, style)
		elseif selected.Look.Inspect or selected.Category == "Charm" then
			showcase = Instance.new("Model", world)
			if selected.Category == "GunInspect" then
				Models.gun(showcase, nil, A.calculate("Raptor", {}), {}, "sovereignRaptor")
			elseif selected.Category == "KnifeInspect" then
				Models.knife(showcase, nil, CFrame.new(-0.52, 0, 0), "sovereignBlade", "sovereignPair")
				Models.knife(showcase, nil, CFrame.new(0.52, 0, 0), "sovereignBlade", "sovereignPair")
			else
				local charm = Instance.new("Part", showcase)
				charm.Anchored = true
				charm.Size = Vector3.new(0.75, 0.75, 0.24)
				charm.Color = Color3.fromRGB(233, 194, 104)
				charm.Material = Enum.Material.Metal
				charm.CFrame = CFrame.Angles(0, 0, math.pi / 4)
			end
			showcase.WorldPivot = CFrame.identity
		elseif selected.Look.Symbol then
			emblem.Visible = true
			emblem.Text = selected.Look.Symbol
			emblem.TextColor3 = Color3.fromRGB(238, 201, 116)
		else
			dummy()
			Effects.play(world, Vector3.zero, selected.Id, false)
		end
		local owned = Catalog.owns(profile.owned, selected.Id)
		local equipped = profile.equipped[selected.Category] == selected.Id
		local availability = selected.Free and "Free"
			or (
				selected.ProposedPrice and tostring(selected.ProposedPrice) .. " Robux proposed • preview only"
				or "Collection preview"
			)
		local ownership = equipped and "Equipped" or owned and "Owned" or "Unowned"
		description.Text = selected.Name
			.. "  •  "
			.. selected.Rarity
			.. "  •  "
			.. ownership
			.. "\n"
			.. selected.Description
			.. "  •  "
			.. availability
		if bundle then
			local count = 0
			local names = {}
			for _, id in bundle.Items do
				if Catalog.owns(profile.owned, id) then
					count += 1
				end
				table.insert(names, Catalog.Items[id].Name)
			end
			description.Text = string.format(
				"%s • %d/%d owned\n%s\nPreviewing %s • %s",
				bundle.Name,
				count,
				#bundle.Items,
				table.concat(names, ", "),
				selected.Name,
				bundle.Tagline or "Collection preview"
			)
		end
		local key = bundle and bundle.Name or selected.Id
		local offer = shop and loaded and offers.lookup(config, key, profile.owned, workspace:GetServerTimeNow())
		if offer then
			displayedKey = key
			buy.Visible = true
			buy.Active = false
			buy.Text = "Checking price"
			if offer.starts then
				description.Text ..= " • From " .. os.date("!%Y-%m-%d %H:%M UTC", offer.starts)
			end
			if offer.ends then
				description.Text ..= " • Until " .. os.date("!%Y-%m-%d %H:%M UTC", offer.ends)
			end
			task.spawn(function()
				local ok, info = pcall(function()
					return game:GetService("MarketplaceService")
						:GetProductInfoAsync(offer.product, Enum.InfoType.Product)
				end)
				if displayedKey ~= key then
					return
				end
				buy.Active = ok and type(info.PriceInRobux) == "number"
				buy.Text = buy.Active and ("Review • " .. info.PriceInRobux .. " Robux") or "Price unavailable"
			end)
		end
		equip.Visible = owned and loaded and not bundle and not equipped
		preview.Text = bundle and "Next item" or selected.Category == "GunSkin" and "Next weapon" or "Replay"
	end
	local showTrade = require(script.Parent.TradeMenu)(panel, remote, widget, function(id)
		picked, bundle = Catalog.Items[id], nil
		draw()
	end)
	local function loadCategory(name)
		local previous = name == category and picked or nil
		local previousBundle = name == category and bundle or nil
		category = name
		picked, bundle = nil, nil
		list:ClearAllChildren()
		local layout = Instance.new("UIListLayout", list)
		layout.Padding = UDim.new(0, 4)
		local function row(text, choose)
			local button = widget("TextButton", list, text, 0, 0, 0.96, 0)
			button.Size = UDim2.new(0.96, 0, 0, 34)
			button.Activated:Connect(choose)
		end
		if name == "Bundles" then
			for _, entry in Catalog.Bundles do
				local complete = true
				for _, id in entry.Items do
					if not Catalog.owns(profile.owned, id) then
						complete = false
						break
					end
				end
				if not matches(entry.Name, nil, search.Text, complete, ownedOnly) then
					continue
				end
				if not bundle or entry == previousBundle then
					bundle = entry
				end
				row(entry.Name, function()
					bundle = entry
					picked = Catalog.Items[entry.Items[1]]
					draw()
				end)
			end
			picked = bundle and Catalog.Items[bundle.Items[1]]
			if bundle and bundle == previousBundle then
				picked = previous or picked
			end
		else
			picked = nil
			bundle = nil
			for _, item in Catalog.Order do
				if
					item.Category ~= name
					or not matches(item.Name, item.Rarity, search.Text, Catalog.owns(profile.owned, item.Id), ownedOnly)
				then
					continue
				end
				if not picked or item == previous then
					picked = item
				end
				row(item.Name, function()
					picked = item
					draw()
				end)
			end
		end
		list.CanvasPosition = Vector2.zero
		draw()
	end
	search:GetPropertyChangedSignal("Text"):Connect(function()
		if panel.Visible then
			loadCategory(category)
		end
	end)
	filter.Activated:Connect(function()
		ownedOnly = not ownedOnly
		filter.Text = ownedOnly and "Owned only" or "All items"
		loadCategory(category)
	end)
	for i, name in ipairs(categories) do
		widget("TextButton", panel, names[i], 0.02 + (i - 1) * 0.16, 0.115, 0.15, 0.075).Activated:Connect(function()
			loadCategory(name)
		end)
	end
	preview.Activated:Connect(function()
		if not picked then
			return
		end
		if bundle then
			local index = table.find(bundle.Items, picked.Id) or 1
			picked = Catalog.Items[bundle.Items[index % #bundle.Items + 1]]
		elseif picked and picked.Category == "GunSkin" then
			gunIndex = gunIndex % #A.Order + 1
		end
		draw()
	end)
	equip.Activated:Connect(function()
		if picked and not bundle then
			remote:FireServer("EquipCosmetic", picked.Category, picked.Id)
		end
	end)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	builds.Activated:Connect(function()
		panel.Visible = false
		gunsmith.Visible = true
	end)
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		player:SetAttribute("CosmeticMenuOpen", panel.Visible)
		if not panel.Visible then
			world:ClearAllChildren()
		end
	end)
	remote.OnClientEvent:Connect(function(event, data, available)
		if event == "CosmeticProfile" then
			profile = data
			loaded = available
			if panel.Visible then
				loadCategory(category)
				if not loaded then
					description.Text ..= "\nInventory storage unavailable"
				end
			end
		elseif event == "CosmeticSaveFailed" and panel.Visible then
			description.Text = "Save failed. Equipped item is unchanged."
		elseif event == "OpenCosmetics" then
			shop = data == "Shop"
			title.Text = shop and (config.Purchases and "SHOP" or "SHOP • PREVIEW") or "LOCKER"
			builds.Visible = data ~= "Shop"
			showCrates(builds.Visible)
			showTrade(builds.Visible)
			ownedOnly = data ~= "Shop"
			filter.Text = ownedOnly and "Owned only" or "All items"
			search.Text = ""
			panel.Visible = true
			loadCategory(category)
			remote:FireServer("CosmeticProfile")
		end
	end)
	Run.RenderStepped:Connect(function(dt)
		if not panel.Visible then
			return
		end
		if
			root:GetAttribute("RoundActive")
			and not (player:GetAttribute("InLobby") or player:GetAttribute("InTraining"))
		then
			panel.Visible = false
			return
		end
		angle += math.min(dt, 0.05) * 0.45
		if showcase then
			showcase:PivotTo(CFrame.Angles(math.sin(angle * 4) * 0.45, angle * 6, math.sin(angle * 3) * 0.34))
		end
		if emblem.Visible then
			emblem.TextTransparency = 0.18 + 0.16 * math.sin(angle * 5)
		end
		camera.CFrame = CFrame.lookAt(Vector3.new(math.cos(angle) * 5.5, 2, math.sin(angle) * 5.5), Vector3.zero)
	end)
	return panel
end
