local P = require(script.Parent.Powers)
local Players = game:GetService("Players")
return function(gui, remote, root, training)
	local player = Players.LocalPlayer
	local panel = Instance.new("Frame")
	panel.Size = UDim2.fromScale(0.38, 0.65)
	panel.Position = UDim2.fromScale(0.02, 0.15)
	panel.BackgroundColor3 = Color3.fromRGB(20, 25, 34)
	panel.ZIndex = 8
	panel.Parent = gui
	local function button(text, y, fn)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(1, -16, 0, 32)
		b.Position = UDim2.new(0, 8, 0, y)
		b.Text = text
		b.TextScaled = true
		b.TextColor3 = Color3.new(1, 1, 1)
		b.BackgroundColor3 = Color3.fromRGB(40, 50, 65)
		b.Parent = panel
		b.Activated:Connect(fn)
		return b
	end
	local labels = {}
	for i, id in P.Order do
		labels[id] = button(id, (i - 1) * 35, function()
			remote:FireServer("PowerSelect", id)
		end)
		labels[id].BackgroundColor3 = Color3.fromRGB(table.unpack(P.Definitions[id].Color)):Lerp(Color3.new(), 0.65)
	end
	local details = Instance.new("TextLabel")
	details.Size = UDim2.new(1, -16, 0, 90)
	details.Position = UDim2.fromOffset(8, 285)
	details.TextWrapped = true
	details.TextSize = 14
	details.TextColor3 = Color3.new(1, 1, 1)
	details.BackgroundTransparency = 1
	details.Parent = panel
	button("LOCK POWER → WEAPON", 380, function()
		remote:FireServer("LockPower")
		panel.Visible = false
	end)
	local open = Instance.new("TextButton")
	open.Size = UDim2.fromOffset(140, 32)
	open.Position = UDim2.fromOffset(12, 62)
	open.Text = "POWERS [P]"
	open.Parent = gui
	local function toggle()
		if
			(training or player:GetAttribute("InTraining") or not root:GetAttribute("RoundActive"))
			and not player:GetAttribute("InLobby")
		then
			panel.Visible = not panel.Visible
		end
	end
	open.Activated:Connect(toggle)
	game:GetService("UserInputService").InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.P then
			toggle()
		end
	end)
	local elapsed = 1
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.12 then
			return
		end
		elapsed = 0
		local allowed = (training or player:GetAttribute("InTraining") or not root:GetAttribute("RoundActive"))
			and not player:GetAttribute("InLobby")
		open.Visible = allowed
		if not allowed then
			panel.Visible = false
		end
		player:SetAttribute("MenuOpen", panel.Visible)
		if not panel.Visible then
			return
		end
		local chosen = player:GetAttribute("Power") or "Vector"
		local d = P.Definitions[chosen]
		details.Text = d.Role
			.. "\nZ "
			.. d.Z.Name
			.. " • X "
			.. d.X.Name
			.. "\nC Manual stance • V "
			.. d.V.Name
			.. "\n"
			.. (player:GetAttribute("Storage") or "Loading presets")
		for id, label in labels do
			local owner
			for _, other in Players:GetPlayers() do
				if
					not root:GetAttribute("SoloMode")
					and other ~= player
					and other.Team == player.Team
					and other:GetAttribute("Power") == id
				then
					owner = other.DisplayName
				end
			end
			label.Text = id .. (owner and " • " .. owner or chosen == id and " • SELECTED" or "")
			label.Active = not owner
		end
	end)
end
