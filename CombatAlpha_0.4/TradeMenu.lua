local Catalog = require(script.Parent.Cosmetics)
local Exchange = require(script.Parent.Exchange)
local Players = game:GetService("Players")
return function(panel, remote, widget, preview)
	local tab = widget("TextButton", panel, "Trade / Gift", 0.56, 0.025, 0.22, 0.075)
	local box = widget("Frame", panel, "", 0.01, 0.11, 0.98, 0.88)
	box.ZIndex = 45
	box.Visible = false
	local back = widget("TextButton", box, "Back to Locker", 0.64, 0.01, 0.34, 0.1)
	local title = widget("TextLabel", box, "Exchange", 0.01, 0.01, 0.61, 0.1)
	local list = widget("ScrollingFrame", box, "", 0.02, 0.13, 0.96, 0.85)
	list.CanvasSize = UDim2.new()
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	local state, notice
	local owned, history, blocked = {}, {}, {}
	local function names(ids)
		local t = {}
		for _, id in ids do
			table.insert(t, Catalog.Items[id] and Catalog.Items[id].Name or id)
		end
		return #t > 0 and table.concat(t, ", ") or "Nothing"
	end
	local function draw()
		list:ClearAllChildren()
		local layout = Instance.new("UIListLayout", list)
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		local n = 0
		local function row(label, fn)
			local r = widget(fn and "TextButton" or "TextLabel", list, label, 0, 0, 1, 0)
			r.Size = UDim2.new(1, -12, 0, 48)
			n += 1
			r.LayoutOrder = n
			if fn then
				r.Activated:Connect(fn)
			end
		end
		if notice then
			row(notice)
		end
		local s = state
		if s then
			title.Text = "Exchange with @" .. s.peer
			if s.phase == "Invitation" then
				row(s.invited and "Incoming exchange request" or "Waiting for acceptance")
				if s.invited then
					row("Accept request", function()
						remote:FireServer("TradeAccept", s.id)
					end)
				end
			else
				row("You give • " .. names(s.mine))
				row("You receive • " .. names(s.theirs))
				for _, offer in { s.mine, s.theirs } do
					for _, id in offer do
						row("Inspect " .. Catalog.Items[id].Name, function()
							box.Visible = false
							preview(id)
						end)
					end
				end
				row(s.peerConfirmed and "Partner confirmed" or "Partner reviewing")
				for _, item in Catalog.Order do
					if owned[item.Id] and Exchange.allowed(item) then
						row(
							(table.find(s.mine, item.Id) and "Remove " or "Offer ")
								.. item.Name
								.. " • "
								.. item.Rarity,
							function()
								remote:FireServer("TradeOffer", s.id, item.Id)
							end
						)
					end
				end
				if #s.mine + #s.theirs > 0 then
					row(s.confirmed and "Confirmed" or "Review final transfer", function()
						list:ClearAllChildren()
						Instance.new("UIListLayout", list).SortOrder = Enum.SortOrder.LayoutOrder
						row("Give " .. names(s.mine) .. " to @" .. s.peer .. " • Receive " .. names(s.theirs))
						row("Confirm this exchange", function()
							remote:FireServer("TradeConfirm", s.id, s.revision)
						end)
						row("Back", draw)
					end)
				end
			end
			row("Decline / cancel", function()
				remote:FireServer("TradeCancel", s.id)
			end)
		else
			title.Text = "Trading & gifts"
			row("Choose a lobby player. Leave one offer empty to send a gift.")
			for _, p in Players:GetPlayers() do
				if p ~= Players.LocalPlayer and p:GetAttribute("InLobby") then
					if not blocked[tostring(p.UserId)] then
						row("Request @" .. p.Name, function()
							remote:FireServer("TradeRequest", p.UserId)
						end)
						row("Block requests from @" .. p.Name, function()
							remote:FireServer("TradeBlock", p.UserId, true)
						end)
					end
				end
			end
			for id in blocked do
				row("Unblock user " .. id, function()
					remote:FireServer("TradeBlock", tonumber(id), false)
				end)
			end
			row("Completed transfers")
			local entries = {}
			for _, entry in history do
				table.insert(entries, entry)
			end
			table.sort(entries, function(a, b)
				return a.time > b.time
			end)
			for _, entry in entries do
				row(
					"User "
						.. entry.peer
						.. " • Gave "
						.. names(entry.gave)
						.. " • Received "
						.. names(entry.received)
				)
			end
		end
	end
	back.Activated:Connect(function()
		box.Visible = false
	end)
	tab.Activated:Connect(function()
		box.Visible = true
		draw()
		remote:FireServer("CosmeticProfile")
	end)
	remote.OnClientEvent:Connect(function(kind, data, id)
		if kind == "CosmeticProfile" and data then
			owned = data.owned or {}
			blocked = data.blocked or {}
			history = data.transfer and data.transfer.history or {}
		elseif kind == "TradeState" then
			state, notice = data, nil
			tab.Text = data.phase == "Invitation" and data.invited and "Trade request!" or "Trade / Gift"
		elseif kind == "TradeNotice" then
			if state and id and state.id ~= id then
				return
			end
			state, notice = nil, data
			tab.Text = "Trade / Gift"
		else
			return
		end
		if box.Visible then
			draw()
		end
	end)
	return function(visible)
		tab.Visible = visible
		box.Visible = false
	end
end
