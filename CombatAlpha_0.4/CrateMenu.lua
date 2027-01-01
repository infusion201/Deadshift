local Catalog = require(script.Parent.Cosmetics)
local Models = require(script.Parent.Models)
local A = require(script.Parent.Arsenal)
local Effects = require(script.Parent.CosmeticEffects)
return function(parent, remote)
	local button = Instance.new("TextButton", parent)
	button.Text = "CRATES"
	button.Position = UDim2.fromScale(0.39, 0.025)
	button.Size = UDim2.fromScale(0.16, 0.075)
	local panel = Instance.new("Frame", parent)
	panel.Size = UDim2.fromScale(0.96, 0.86)
	panel.Position = UDim2.fromScale(0.02, 0.12)
	panel.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	panel.ZIndex = 40
	panel.Visible = false
	local list = Instance.new("ScrollingFrame", panel)
	list.Size = UDim2.fromScale(0.62, 0.86)
	list.Position = UDim2.fromScale(0.02, 0.12)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.BackgroundTransparency = 1
	local viewport = Instance.new("ViewportFrame", panel)
	viewport.Size = UDim2.fromScale(0.31, 0.6)
	viewport.Position = UDim2.fromScale(0.67, 0.25)
	viewport.BackgroundTransparency = 1
	local camera = Instance.new("Camera", viewport)
	viewport.CurrentCamera = camera
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 2, 7), Vector3.zero)
	local world = Instance.new("WorldModel", viewport)
	local reduced = false
	local function preview(id)
		world:ClearAllChildren()
		local item = Catalog.Items[id]
		if item.Category == "GunSkin" then
			Models.gun(world, nil, A.calculate("Raptor", {}), {}, id)
		elseif item.Category == "KnifeSkin" then
			Models.knife(world, nil, CFrame.new(-0.5, 0, 0), id, "style1")
			Models.knife(world, nil, CFrame.new(0.5, 0, 0), id, "style1")
		else
			Effects.play(world, Vector3.zero, id, true)
		end
	end
	local function row(text, callback)
		local b = Instance.new(callback and "TextButton" or "TextLabel", list)
		b.Size = UDim2.new(1, -12, 0, 56)
		b.Text = text
		b.TextWrapped = true
		b.BackgroundColor3 = Color3.fromRGB(37, 47, 63)
		b.TextColor3 = Color3.fromRGB(225, 241, 245)
		b.Font = Enum.Font.Gotham
		b.TextSize = 15
		if callback then
			b.Activated:Connect(callback)
		end
	end
	local close = Instance.new("TextButton", panel)
	close.Text = "Back to Locker"
	close.Size = UDim2.fromScale(0.42, 0.09)
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	button.Activated:Connect(function()
		panel.Visible = true
		remote:FireServer("CrateList")
	end)
	local function reset()
		list:ClearAllChildren()
		Instance.new("UIListLayout", list).Padding = UDim.new(0, 8)
	end
	remote.OnClientEvent:Connect(function(kind, data, pools, enabled)
		if kind == "CosmeticProfile" and data and data.settings then
			reduced = data.settings.reduced == true
		end
		if kind == "CrateInventory" then
			reset()
			row(
				enabled and "Earned through completed matches • no purchases"
					or "Crates await published-server validation"
			)
			if enabled and not data then
				row("Storage unavailable. Try again.")
			end
			if enabled and data then
				local day = math.floor(workspace:GetServerTimeNow() / 86400)
				local totals = data.challenges or {}
				row(
					string.format(
						"Daily • complete 3 matches • %d/3 • Voltage crate",
						totals["daily/" .. day] or 0
					)
				)
				row(
					string.format(
						"Weekly • earn 20 eliminations • %d/20 • Celestial crate",
						totals["weekly/" .. math.floor((day + 3) / 7)] or 0
					)
				)
			end
			for name, entries in pools do
				row(name)
				for _, entry in entries do
					local item = Catalog.Items[entry[1]]
					row(item.Name .. " • " .. entry[2] .. "%", function()
						world:ClearAllChildren()
						preview(entry[1])
					end)
				end
			end
			for id, name in data and data.crates or {} do
				row("Open " .. name, function()
					reset()
					row("Confirm opening " .. name .. " • consumes one earned crate")
					row("Confirm", function()
						reset()
						row("Opening " .. name .. "…")
						row("Refresh inventory", function()
							remote:FireServer("CrateList")
						end)
						remote:FireServer("CrateOpen", id)
					end)
					row("Cancel", function()
						remote:FireServer("CrateList")
					end)
				end)
			end
		elseif kind == "CrateReward" then
			reset()
			row(pools and "Reward saved to your Locker" or "Reward reserved • delivery will retry")
			local item = Catalog.Items[data]
			row(item.Name .. " • " .. item.Rarity)
			if enabled then
				row("Already owned • your original cosmetic is in the Locker")
			end
			world:ClearAllChildren()
			preview(data)
			if not reduced then
				camera.FieldOfView = 48
				game:GetService("TweenService")
					:Create(camera, TweenInfo.new(0.45, Enum.EasingStyle.Cubic), { FieldOfView = 70 })
					:Play()
			end
			row("Back to crates", function()
				remote:FireServer("CrateList")
			end)
			remote:FireServer("CosmeticProfile")
		end
	end)
	return function(visible)
		button.Visible = visible
		panel.Visible = false
	end
end
