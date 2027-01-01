return function(gui, get, save)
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
	if UIS.TouchEnabled then
		row("Action grid position • ", function(v)
			return v.touchLayout
		end, cycle("touchLayout", { "Right", "Left", "Raised" }))
	end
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
	local lastLayout, lastScale, lastCount
	local buttons = {}
	local function register(child)
		if child:IsA("GuiButton") and child:GetAttribute("MobileControl") then
			buttons[child] = { child.Size, child.Position }
			lastCount = nil
		end
	end
	if UIS.TouchEnabled then
		for _, child in gui:GetChildren() do
			register(child)
		end
		gui.ChildAdded:Connect(register)
		gui.ChildRemoved:Connect(function(child)
			buttons[child] = nil
		end)
		game:GetService("RunService").Heartbeat:Connect(function()
			local v = get()
			if lastCount and lastLayout == v.touchLayout and lastScale == v.touchScale then
				return
			end
			lastLayout, lastScale, lastCount = v.touchLayout, v.touchScale, true
			for button, original in buttons do
				local size, pos = original[1], original[2]
				local width = size.X.Scale * lastScale
				local height = size.Y.Scale * lastScale
				local col = math.round((pos.X.Scale - 0.47) / 0.086)
				local rowIndex = math.round((0.60 - pos.Y.Scale) / 0.09)
				local x = 0.99 - (6 - col) * (width + 0.005)
				if lastLayout == "Left" then
					x = 0.01 + col * (width + 0.005)
				end
				local y = (lastLayout == "Raised" and 0.49 or 0.60) - rowIndex * (height + 0.01)
				button.Size = UDim2.fromScale(width, height)
				button.Position = UDim2.fromScale(x, math.max(0.015, y))
			end
		end)
	end
	return panel
end
