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
	}
	local lower = {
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
		rows[key] = widget("TextLabel", page, "", 634, 118 + (i - 1) * 21, 310, 20)
	end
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
		preview:ClearAllChildren()
		Models.gun(preview, nil, g, parts)
		for key, row in rows do
			local factor = (key == "ADS" or key == "Ready") and 1000 or 1
			local change = (g[key] - base[key]) * factor
			row.Text = string.format(
				"%s%s    %g → %g    (%+g)",
				key,
				factor == 1000 and " ms" or "",
				base[key] * factor,
				g[key] * factor,
				change
			)
			row.TextColor3 = change == 0 and Color3.new(1, 1, 1)
				or (change > 0) ~= (lower[key] == true) and accent
				or Color3.fromRGB(255, 135, 120)
		end
		for category, button in buttons do
			button.Text = category .. "   /   " .. (parts[category] or "—")
		end
	end
	local function button(text, x, y, w, fn)
		local b = widget("TextButton", page, text, x, y, w, 38)
		b.Activated:Connect(fn)
		return b
	end
	for i, id in A.Order do
		button(A.Guns[id].Class, 16 + (i - 1) * 156, 66, 148, function()
			gun, parts, compare, slot = id, {}, nil, 1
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
			local index = table.find(choices, parts[category]) or 0
			local trial = table.clone(parts)
			trial[category] = choices[index + 1]
			if not A.calculate(gun, trial) then
				title.Text = "Five attachments equipped. Cycle a slot to — to remove it."
				return
			end
			parts = trial
			draw()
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
	local help = widget(
		"TextLabel",
		page,
		"Cycle a slot to preview. ADS = time to aim. Ready = delay after sprint.\nLower times and recoil help handling. Strafe = aimed speed. Units are seconds, studs/s and degrees.",
		16,
		505,
		604,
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
		elseif kind == "Presets" then
			saved = id
		elseif kind == "Saved" then
			saved[id] = saved[id] or {}
			saved[id][tostring(build.slot)] = build
			page.Visible = false
		end
	end)
	local angle = 0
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
			angle += dt * 0.55
			local center = Vector3.new(0, 0.15, -0.55)
			cam.CFrame = CFrame.lookAt(center + Vector3.new(4.7 * math.cos(angle), 1, 4.7 * math.sin(angle)), center)
		end
	end)
	return page
end
