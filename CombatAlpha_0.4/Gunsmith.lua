local player = game:GetService("Players").LocalPlayer
local A = require(script.Parent.Arsenal)
local Models = require(script.Parent.Models)
local Run = game:GetService("RunService")
local accent = Color3.fromRGB(60, 226, 210)
local ink = Color3.fromRGB(19, 24, 32)
local panel = Color3.fromRGB(40, 48, 61)
return function(gui, remote, root, training)
	local function widget(class, parent, text, x, y, w, h)
		local v = Instance.new(class)
		v.Position = UDim2.fromOffset(x, y)
		v.Size = UDim2.fromOffset(w, h)
		v.BackgroundColor3 = panel
		v.BorderSizePixel = 0
		if text then
			v.Text = text
			v.Font = Enum.Font.GothamMedium
			v.TextSize = 15
			v.TextColor3 = Color3.new(1, 1, 1)
		end
		v.Parent = parent
		return v
	end
	local open = widget("TextButton", gui, "GUNSMITH [B]", 12, 104, 120, 36)
	local page = widget("Frame", gui, nil, 0, 0, 960, 580)
	page.BackgroundColor3 = ink
	page.AnchorPoint = Vector2.new(0.5, 0.5)
	page.Position = UDim2.fromScale(0.5, 0.5)
	page.Visible = false
	page.Active = true
	page.ZIndex = 10
	local scale = Instance.new("UIScale", page)
	local title = widget("TextLabel", page, "", 16, 14, 840, 40)
	title.TextColor3 = accent
	local view = widget("ViewportFrame", page, nil, 234, 118, 386, 230)
	local cam = Instance.new("Camera", view)
	cam.FieldOfView = 36
	view.CurrentCamera = cam
	view.Ambient = Color3.fromRGB(185, 190, 210)
	local preview = Instance.new("Model", view)
	local previewRevision = 0
	local owned = {}
	local catalog = require(script.Parent.Cosmetics)
	local requested
	local previewKey
	local picker = widget("ScrollingFrame", page, nil, 234, 118, 386, 230)
	picker.Visible = false
	picker.CanvasSize = UDim2.new()
	picker.AutomaticCanvasSize = Enum.AutomaticSize.Y
	picker.ZIndex = 3
	picker.ScrollBarThickness = 6
	local layout = Instance.new("UIListLayout", picker)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	local name = widget("TextBox", page, "Custom", 234, 410, 180, 38)
	name.ClearTextOnFocus = false
	local gun, parts, slot = "Raptor", {}, 1
	local saved, buttons, rows = {}, {}, {}
	local compare = nil
	local stats = {
		"Damage",
		"RPM",
		"Magazine",
		"Reserve",
		"ADS",
		"Ready",
		"Run",
		"Sprint",
		"Strafe",
		"Vertical",
		"Horizontal",
		"Recovery",
		"Range",
		"Hip",
		"Aim",
		"Reload",
		"Empty",
		"Equip",
		"Holster",
		"Weight",
		"Zoom",
		"SideRun",
		"Conceal",
		"Flash",
	}
	local lower = {
		Flash = true,
		ADS = true,
		Ready = true,
		Vertical = true,
		Horizontal = true,
		Recovery = true,
		Hip = true,
		Aim = true,
		Reload = true,
		Empty = true,
		Equip = true,
		Holster = true,
		Weight = true,
	}
	for i, key in stats do
		rows[key] = widget("TextLabel", page, "", 634, 118 + (i - 1) * 19, 310, 18)
	end
	page:GetPropertyChangedSignal("Visible"):Connect(function()
		if not page.Visible then
			requested = nil
		end
	end)
	local function draw()
		local g = A.calculate(gun, parts)
		local base = A.calculate(gun, compare or {})
		title.Text = string.format(
			"DEADSHIFT   /   %s    •    %s    •    %d / %d    •    Slot %d    •    %s",
			gun,
			g.Class,
			g.Count,
			A.Limit,
			slot,
			compare and "Pinned comparison" or "Factory comparison"
		)
		local skin = player:GetAttribute("Cosmetic_GunSkin")
		local identifiers = { gun, skin or "" }
		for _, category in A.Slots do
			table.insert(identifiers, parts[category] or "")
		end
		local key = table.concat(identifiers, "|")
		if gun == "Gatehouse" and requested ~= key then
			requested = key
			task.delay(0.22, function()
				if page.Visible and requested == key then
					remote:FireServer("PreviewGatehouse", parts)
				end
			end)
		end
		key ..= tostring(previewRevision)
		if key ~= previewKey then
			preview:ClearAllChildren()
			Models.gun(preview, nil, g, parts, skin)
			previewKey = key
		end
		picker.Visible = false
		for key, row in rows do
			local factor = (key == "ADS" or key == "Ready") and 1000 or 1
			local change = (g[key] - base[key]) * factor
			local names = {
				SideRun = "Sideways run",
				Strafe = "ADS movement",
				Ready = "Sprint to fire",
				Recovery = "Stability recovery",
				Hip = "Hip spread",
				Aim = "ADS spread",
				Conceal = "Shot concealment",
				Flash = "Flash scale",
			}
			local label = names[key] or key
			row.Text = string.format(
				"%s%s    %g → %g    (%+g)",
				label,
				factor == 1000 and " ms" or "",
				base[key] * factor,
				g[key] * factor,
				change
			)
			row.TextColor3 = change == 0 and Color3.new(1, 1, 1)
				or (change > 0) ~= (lower[key] == true) and Color3.fromRGB(117, 231, 143)
				or Color3.fromRGB(255, 135, 120)
		end
		for category, button in buttons do
			button.Text = category
				.. "   /   "
				.. (parts[category] and (A.Parts[parts[category]].Name or parts[category]) or "—")
		end
	end
	local refreshQueued = false
	player.PlayerGui.DescendantAdded:Connect(function(child)
		if
			refreshQueued
			or not page.Visible
			or gun ~= "Gatehouse"
			or not child:IsA("MeshPart")
			or not child:FindFirstAncestor("GatehouseArt")
		then
			return
		end
		refreshQueued = true
		task.defer(function()
			refreshQueued = false
			previewRevision += 1
			if page.Visible then
				draw()
			end
		end)
	end)
	local function button(text, x, y, w, fn)
		local b = widget("TextButton", page, text, x, y, w, 38)
		b.Activated:Connect(fn)
		return b
	end
	for i, id in A.Order do
		button(id == "Raptor" and "AR • switch rifle" or A.Guns[id].Class, 16 + (i - 1) * 156, 66, 148, function()
			gun, parts, compare, slot = (id == "Raptor" and gun == "Raptor") and "Gatehouse" or id, {}, nil, 1
			name.Text = "Custom"
			draw()
		end)
	end
	for i, category in A.Slots do
		buttons[category] = button(category, 16, 118 + (i - 1) * 47, 206, function()
			local choices = {}
			for id, item in A.Parts do
				if item.Slot == category and A.calculate(gun, { [category] = id }) then
					table.insert(choices, id)
				end
			end
			table.sort(choices)
			for _, child in picker:GetChildren() do
				if child:IsA("TextButton") then
					child:Destroy()
				end
			end
			table.insert(choices, 1, "Factory")
			for order, id in choices do
				local trial = table.clone(parts)
				trial[category] = if order == 1 then nil else id
				local valid = A.calculate(gun, trial) ~= nil
				local label = order == 1 and ("Remove " .. category) or (A.Parts[id].Name or id)
				if order > 1 and A.Parts[id].Pros then
					label ..= " • " .. A.Parts[id].Pros .. " / " .. A.Parts[id].Cons
				end
				local option =
					widget("TextButton", picker, valid and label or label .. " • five equipped", 0, 0, 376, 36)
				option.TextWrapped = true
				option.TextSize = 13
				option.LayoutOrder = order
				option.ZIndex = 4
				option.Interactable = valid
				if valid then
					option.Activated:Connect(function()
						parts = trial
						draw()
					end)
				end
			end
			picker.CanvasPosition = Vector2.zero
			picker.Visible = true
		end)
	end
	for i = 1, 5 do
		button(tostring(i), 234 + (i - 1) * 78, 360, 74, function()
			slot = i
			local build = saved[gun] and (saved[gun][tostring(i)] or saved[gun][i])
			parts = build and table.clone(build.parts) or {}
			name.Text = build and build.name or "Custom"
			draw()
		end)
	end
	button("Save + equip", 424, 410, 196, function()
		remote:FireServer("Build", gun, { slot = slot, parts = parts, name = name.Text })
	end).BackgroundColor3 =
		Color3.fromRGB(20, 112, 110)
	button("Example", 234, 458, 115, function()
		parts = {}
		for _, id in A.Examples[gun] do
			parts[A.Parts[id].Slot] = id
		end
		draw()
	end)
	button("Reset", 355, 458, 100, function()
		parts = {}
		draw()
	end)
	button("Pin / clear", 462, 458, 158, function()
		compare = not compare and table.clone(parts) or nil
		draw()
	end)
	button("Finish", 16, 500, 95, function()
		for _, child in picker:GetChildren() do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		for i, item in catalog.Order do
			if
				item.Category == "GunSkin"
				and catalog.owns(owned, item.Id)
				and (
					not item.Look.Weapon
					or item.Look.Weapon == gun
					or gun == "Gatehouse" and item.Look.Weapon == "Raptor"
				)
			then
				local option = widget("TextButton", picker, item.Name, 0, 0, 376, 36)
				option.ZIndex = 4
				option.LayoutOrder = i
				option.Activated:Connect(function()
					remote:FireServer("EquipCosmetic", "GunSkin", item.Id)
					picker.Visible = false
				end)
			end
		end
		picker.CanvasPosition = Vector2.zero
		picker.Visible = true
	end)
	local help = widget(
		"TextLabel",
		page,
		"Drag to orbit; +/− to zoom. ADS = time to aim. Ready = delay after sprint.\nLower times and recoil help handling. Strafe = aimed speed. Units are seconds, studs/s and degrees.",
		118,
		505,
		502,
		62
	)
	help.TextWrapped = true
	button("Close", 864, 14, 80, function()
		page.Visible = false
	end)
	game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.B and open.Visible then
			page.Visible = not page.Visible and game:GetService("Players").LocalPlayer:GetAttribute("Locked") == true
			if page.Visible then
				draw()
			end
		end
	end)
	open.Activated:Connect(function()
		page.Visible = game:GetService("Players").LocalPlayer:GetAttribute("Locked") == true
		draw()
	end)
	remote.OnClientEvent:Connect(function(kind, id, build)
		if kind == "OpenLocker" or kind == "PowerConfirmed" then
			page.Visible = true
			draw()
		elseif kind == "CosmeticProfile" then
			owned = id.owned or {}
		elseif kind == "Presets" then
			saved = id
		elseif kind == "Saved" then
			saved[id] = saved[id] or {}
			saved[id][tostring(build.slot)] = build
			page.Visible = false
		end
	end)
	local angle, pitch, radius = 0, 0.20, 4.8
	local inputService = game:GetService("UserInputService")
	local drag, last
	view.Active = true
	local function zoomBy(amount)
		radius = math.clamp(radius + amount, 2.8, 7)
	end
	for index, step in { -1, 1 } do
		local control = widget("TextButton", view, step < 0 and "+" or "−", 300 + 36 * (index - 1), 184, 34, 38)
		control.Activated:Connect(function()
			zoomBy(step * 0.5)
		end)
	end
	view.InputBegan:Connect(function(input)
		if
			not drag
			and (
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			)
		then
			drag, last = input, input.Position
		end
	end)
	view.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseWheel then
			zoomBy(-input.Position.Z * 0.35)
		end
	end)
	inputService.InputChanged:Connect(function(input)
		if
			drag
			and (
				drag == input
				or (
					drag.UserInputType == Enum.UserInputType.MouseButton1
					and input.UserInputType == Enum.UserInputType.MouseMovement
				)
			)
		then
			local delta = input.Position - last
			angle -= delta.X * 0.012
			pitch = math.clamp(pitch + delta.Y * 0.01, -1.15, 1.15)
			last = input.Position
		end
	end)
	inputService.InputEnded:Connect(function(input)
		if drag == input then
			drag = nil
		end
	end)
	inputService.WindowFocusReleased:Connect(function()
		drag = nil
	end)
	player:GetAttributeChangedSignal("Cosmetic_GunSkin"):Connect(function()
		if page.Visible then
			draw()
		end
	end)
	Run.RenderStepped:Connect(function(dt)
		open.Visible = training
			or player:GetAttribute("InTraining")
			or player:GetAttribute("InLobby")
			or not root:GetAttribute("RoundActive")
		if not open.Visible then
			page.Visible = false
		end
		if page.Visible then
			local size = gui.AbsoluteSize
			scale.Scale = math.min(size.X / 970, size.Y / 590, 1.3)

			local center = Vector3.new(0, 0.15, -0.55)
			cam.CFrame = CFrame.lookAt(
				center
					+ radius
						* Vector3.new(
							math.cos(angle) * math.cos(pitch),
							math.sin(pitch),
							math.sin(angle) * math.cos(pitch)
						),
				center
			)
		end
	end)
	return page
end
