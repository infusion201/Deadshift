local Players = game:GetService("Players")
return function(gui, remote, player)
	local function control(class, parent, text, x, y, w, h)
		local v = Instance.new(class)
		v.Text = text
		v.TextScaled = true
		v.TextColor3 = Color3.fromRGB(227, 239, 244)
		v.BackgroundColor3 = Color3.fromRGB(39, 49, 64)
		v.Position = UDim2.fromScale(x, y)
		v.Size = UDim2.fromScale(w, h)
		v.Parent = parent
		return v
	end
	local open = control("TextButton", gui, "Party", 0.02, 0.32, 0.15, 0.05)
	local panel = Instance.new("Frame")
	panel.Position = UDim2.fromScale(0.23, 0.22)
	panel.Size = UDim2.fromScale(0.62, 0.66)
	panel.BackgroundColor3 = Color3.fromRGB(22, 29, 40)
	panel.ZIndex = 22
	panel.Visible = false
	panel.Parent = gui
	local status = control("TextLabel", panel, "", 0.03, 0.04, 0.94, 0.13)
	local invite = control("TextLabel", panel, "", 0.03, 0.2, 0.94, 0.12)
	local selected
	local picker = control("TextButton", panel, "Select a player", 0.03, 0.37, 0.94, 0.13)
	picker.Activated:Connect(function()
		local candidates = {}
		for _, candidate in Players:GetPlayers() do
			if candidate ~= player and candidate:GetAttribute("InLobby") then
				table.insert(candidates, candidate)
			end
		end
		table.sort(candidates, function(a, b)
			return a.UserId < b.UserId
		end)
		local index = table.find(candidates, selected) or 0
		selected = #candidates > 0 and candidates[index % #candidates + 1] or nil
		picker.Text = selected and selected.DisplayName .. " (@" .. selected.Name .. ")" or "No available players"
	end)
	for index, action in ipairs({ "Invite", "Transfer", "Accept", "Decline", "Leave", "Close" }) do
		control(
			"TextButton",
			panel,
			action,
			0.03 + ((index - 1) % 3) * 0.32,
			0.52 + math.floor((index - 1) / 3) * 0.14,
			0.30,
			0.12
		).Activated:Connect(function()
			if action == "Close" then
				panel.Visible = false
				return
			end
			if player:GetAttribute("RemotePartyInvite") and (action == "Accept" or action == "Decline") then
				remote:FireServer("FriendRespond", action == "Accept")
				return
			end
			remote:FireServer("Party", action, selected and selected.UserId)
		end)
	end
	local friend = control("TextBox", panel, "", 0.03, 0.82, 0.59, 0.14)
	friend.PlaceholderText = "Friend username"
	local inviteFriend = control("TextButton", panel, "Invite across lobbies", 0.64, 0.82, 0.30, 0.14)
	inviteFriend.Activated:Connect(function()
		remote:FireServer("FriendInvite", friend.Text)
	end)
	local function refresh()
		local root = game:GetService("ReplicatedStorage"):FindFirstChild("CombatAlpha")
		friend.Visible = root and root:GetAttribute("DistributedQueue") == true or false
		inviteFriend.Visible = friend.Visible
		open.Visible = player:GetAttribute("InLobby") == true
		if not open.Visible then
			panel.Visible = false
		end
		local leader = Players:GetPlayerByUserId(player:GetAttribute("PartyLeader") or player.UserId)
		status.Text = string.format(
			"Party • %d / 6 • %s",
			player:GetAttribute("PartySize") or 1,
			leader and leader.DisplayName or player.DisplayName
		)
		local from = player:GetAttribute("RemotePartyInvite") or player:GetAttribute("PartyInvite")
		invite.Text = from and from ~= "" and ("Invitation from " .. from) or "Invite players in this lobby"
		open.Text = from and from ~= "" and "Party invite" or "Party"
	end
	for _, attribute in { "InLobby", "PartyLeader", "PartySize", "PartyInvite", "RemotePartyInvite" } do
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	open.Activated:Connect(function()
		refresh()
		panel.Visible = not panel.Visible
	end)
	refresh()
end
