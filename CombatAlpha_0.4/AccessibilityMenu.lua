return function(gui, get, save)
	local CAS = game:GetService("ContextActionService")
	local UIS = game:GetService("UserInputService")
	local open = Instance.new("TextButton", gui)
	open.Size = UDim2.fromOffset(125, 30)
	open.Position = UDim2.new(1, -137, 0, 116)
	open.Text = "ACCESSIBILITY"
	local panel = Instance.new("ScrollingFrame", gui)
	panel.Size = UDim2.new(0.55, 0, 0.65, 0)
	panel.Position = UDim2.fromScale(0.22, 0.18)
	panel.BackgroundColor3 = Color3.fromRGB(24, 27, 34)
	panel.ScrollBarThickness = 6
	panel.Visible = false
	panel.AutomaticCanvasSize = Enum.AutomaticSize.Y
	panel.CanvasSize = UDim2.new()
	local layout = Instance.new("UIListLayout", panel)
	layout.Padding = UDim.new(0, 6)
	local rows = {}
	local function row(label, read, change)
		local b = Instance.new("TextButton", panel)
		b.Size = UDim2.new(1, -10, 0, 38)
		b.BackgroundColor3 = Color3.fromRGB(39, 43, 52)
		b.TextColor3 = Color3.new(1, 1, 1)
		b.Font = Enum.Font.Gotham
		b.TextSize = 15
		local function refresh()
			b.Text = label .. read(get())
		end
		b.Activated:Connect(function()
			change(get())
			save()
			for _, f in rows do
				f()
			end
		end)
		table.insert(rows, refresh)
		refresh()
	end
	local function cycle(key, list)
		return function(v)
			local i = table.find(list, v[key]) or 1
			v[key] = list[i % #list + 1]
		end
	end
	row("Mouse sensitivity: ", function(v)
		return tostring(v.sensitivity)
	end, cycle("sensitivity", { 0.5, 0.75, 1, 1.25, 1.5, 2 }))
	row("ADS multiplier: ", function(v)
		return tostring(v.adsSensitivity)
	end, cycle("adsSensitivity", { 0.25, 0.5, 0.75, 1, 1.25 }))
	row("Reduced flashing: ", function(v)
		return v.flashes and "ON" or "OFF"
	end, function(v)
		v.flashes = not v.flashes
	end)
	row("Effect quality: ", function(v)
		return v.quality
	end, cycle("quality", { "Low", "High" }))
	row("Touch button scale: ", function(v)
		return tostring(v.touchScale)
	end, cycle("touchScale", { 0.8, 1, 1.15, 1.3 }))
	for _, channel in { "Music", "Weapons", "Combat", "UI", "Announcements" } do
		row(channel .. " volume: ", function(v)
			return string.format("%d%%", math.floor(v.volumes[channel] * 100))
		end, function(v)
			local x = v.volumes[channel]
			v.volumes[channel] = x >= 1 and 0 or math.min(1, x + 0.25)
		end)
	end
	local close = Instance.new("TextButton", panel)
	close.Size = UDim2.new(1, -10, 0, 38)
	close.Text = "Close"
	open.Activated:Connect(function()
		panel.Visible = not panel.Visible
		for _, f in rows do
			f()
		end
	end)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	local original = setmetatable({}, { __mode = "k" })
	local elapsed = 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 1 or not UIS.TouchEnabled then
			return
		end
		elapsed = 0
		local buttons = {}
		for _, child in gui:GetChildren() do
			if child:IsA("GuiButton") and child:GetAttribute("MobileControl") then
				table.insert(buttons, child)
			end
		end
		for name in CAS:GetAllBoundActionInfo() do
			local b = CAS:GetButton(name)
			if b then
				table.insert(buttons, b)
			end
		end
		for _, b in buttons do
			if b then
				original[b] = original[b] or b.Size
				local size = original[b]
				local scale = get().touchScale
				b.Size =
					UDim2.new(size.X.Scale * scale, size.X.Offset * scale, size.Y.Scale * scale, size.Y.Offset * scale)
			end
		end
	end)
	return panel
end
