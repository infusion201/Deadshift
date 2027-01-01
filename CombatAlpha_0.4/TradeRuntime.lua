local Exchange = require(script.Parent.Exchange)
local Catalog = require(script.Parent.Cosmetics)
local Players = game:GetService("Players")
return function(remote, cosmetics, refresh)
	local enabled = require(script.Parent.ReleaseConfig).Trading
	local sessions, last, invited = {}, {}, {}
	local queue
	local function tell(p, text, id)
		if p.Parent == Players then
			remote:FireClient(p, "TradeNotice", text, id)
		end
	end
	if enabled then
		local storage = game:GetService("DataStoreService"):GetDataStore("DeadshiftTransfers_v1")
		local adapter = {}
		function adapter:UpdateAsync(key, fn)
			local user = key:match("^inventory/(.+)$")
			if user then
				return cosmetics.inventoryUpdate(user, fn)
			end
			-- GUIDs and the short prefix fit the DataStore key length limit.
			return storage:UpdateAsync(key, fn)
		end
		local messaging = game:GetService("MessagingService")
		local topic = "DeadshiftTransferUpdates_v1"
		local function refreshLocal(users, id, phase)
			for _, user in users do
				local player = Players:GetPlayerByUserId(user)
				if player then
					refresh(player)
					tell(
						player,
						phase == "Done" and "Transfer complete" or "Transfer cancelled after ownership check",
						id
					)
				end
			end
		end
		if messaging then
			task.spawn(function()
				while true do
					local subscribed = pcall(function()
						messaging:SubscribeAsync(topic, function(message)
							local data = message.Data
							if data.job ~= game.JobId then
								refreshLocal(data.users, data.id, data.phase)
							end
						end)
					end)
					if subscribed then
						break
					end
					task.wait(30)
				end
			end)
		end
		local journal = require(script.Parent.TransferJournal).new(adapter, os.time)
		queue = require(script.Parent.PendingDelivery)(storage, "work:", function(id, payload)
			local a, b = unpack(payload.users)
			if not journal.begin(id, a, b, payload.offers) or not journal.recover(id) then
				return false
			end
			local tx = journal.begin(id, a, b, payload.offers)
			if not tx or (tx.phase ~= "Done" and tx.phase ~= "Aborted") then
				return false
			end
			refreshLocal(payload.users, id, tx.phase)
			if messaging then
				pcall(
					messaging.PublishAsync,
					messaging,
					topic,
					{ job = game.JobId, id = id, users = payload.users, phase = tx.phase }
				)
			end
			return true
		end)
		queue.start()
	end
	local function close(s, message)
		for _, p in s.players do
			if sessions[p] == s then
				sessions[p] = nil
				tell(p, message, s.id)
			end
		end
	end
	local function send(s)
		for i, p in s.players do
			local other = s.players[3 - i]
			remote:FireClient(p, "TradeState", {
				id = s.id,
				phase = s.phase,
				invited = i == 2,
				peer = other.Name,
				revision = s.revision,
				mine = s.offers[p.UserId],
				theirs = s.offers[other.UserId],
				confirmed = s.confirmed[p.UserId],
				peerConfirmed = s.confirmed[other.UserId],
			})
		end
	end
	Players.PlayerRemoving:Connect(function(p)
		if sessions[p] then
			close(sessions[p], "Partner disconnected")
		end
		last[p] = nil
		invited[p] = nil
	end)
	remote.OnServerEvent:Connect(function(p, action, id, value)
		if
			action ~= "TradeBlock"
			and action ~= "TradeRequest"
			and action ~= "TradeAccept"
			and action ~= "TradeCancel"
			and action ~= "TradeOffer"
			and action ~= "TradeConfirm"
		then
			return
		end
		if os.clock() - (last[p] or -10) < 0.2 then
			return
		end
		last[p] = os.clock()
		if not enabled then
			tell(p, "Trading is disabled pending published testing")
			return
		end
		local s = sessions[p]
		if action == "TradeCancel" and s and id == s.id and s.phase ~= "Locked" then
			close(s, "Exchange cancelled")
			return
		end
		if not p:GetAttribute("InLobby") then
			return
		end
		if action == "TradeBlock" then
			if
				type(id) ~= "number"
				or math.abs(id) > 1e15
				or id % 1 ~= 0
				or id == p.UserId
				or type(value) ~= "boolean"
				or s
			then
				return
			end
			if os.clock() - (invited[p] or -10) < 2 then
				return
			end
			invited[p] = os.clock()
			local profile = cosmetics.block(p.UserId, id, value)
			if profile and p.Parent == Players then
				remote:FireClient(p, "CosmeticProfile", cosmetics.view(profile), true)
			end
			tell(p, profile and "Transfer privacy updated" or "Privacy update unavailable")
			return
		end
		if action == "TradeRequest" then
			if type(id) ~= "number" or id % 1 ~= 0 or math.abs(id) > 1e15 or s then
				return
			end
			if os.clock() - (invited[p] or -10) < 5 then
				tell(p, "Wait before inviting again")
				return
			end
			invited[p] = os.clock()
			local peer = Players:GetPlayerByUserId(id)
			if not peer or peer == p or sessions[peer] or not peer:GetAttribute("InLobby") then
				tell(p, "Partner unavailable")
				return
			end
			local sender = cosmetics.load(p.UserId)
			local recipient = cosmetics.load(peer.UserId)
			if
				not sender
				or not recipient
				or (sender.blocked or {})[tostring(peer.UserId)]
				or (recipient.blocked or {})[tostring(p.UserId)]
				or sessions[p]
				or sessions[peer]
				or p.Parent ~= Players
				or peer.Parent ~= Players
			then
				tell(p, "Partner unavailable")
				return
			end
			s = Exchange.new(game:GetService("HttpService"):GenerateGUID(false), p.UserId, peer.UserId)
			s.players = { p, peer }
			s.phase = "Invitation"
			sessions[p], sessions[peer] = s, s
			task.delay(120, function()
				if sessions[p] == s and s.phase ~= "Locked" then
					close(s, "Exchange expired")
				end
			end)
		elseif not s or id ~= s.id then
			return
		elseif not s.players[1]:GetAttribute("InLobby") or not s.players[2]:GetAttribute("InLobby") then
			close(s, "Partner left the lobby")
			return
		elseif action == "TradeAccept" and s.phase == "Invitation" and s.players[2] == p then
			s.phase = "Loading"
			s.owned = {}
			for _, member in s.players do
				local ok, policy = pcall(function()
					return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(member)
				end)
				if sessions[p] ~= s then
					return
				end
				if not ok or not policy.IsPaidItemTradingAllowed then
					close(s, "Transfers unavailable for this exchange")
					return
				end
				local profile = cosmetics.load(member.UserId)
				if sessions[p] ~= s then
					return
				end
				if not profile then
					close(s, "Inventory unavailable. Try again.")
					return
				end
				s.owned[member.UserId] = profile.owned
			end
			s.phase = "Review"
		elseif action == "TradeOffer" and s.phase == "Review" then
			if
				type(value) ~= "string"
				or not s.owned[p.UserId][value]
				or not Exchange.allowed(Catalog.Items[value])
			then
				return
			end
			local offer = table.clone(s.offers[p.UserId])
			local index = table.find(offer, value)
			if index then
				table.remove(offer, index)
			else
				table.insert(offer, value)
			end
			if not Exchange.offer(s, p.UserId, offer) then
				return
			end
		elseif action == "TradeConfirm" and s.phase == "Review" and value == s.revision then
			local a, b = s.players[1].UserId, s.players[2].UserId
			if #s.offers[a] + #s.offers[b] == 0 then
				return
			end
			if Exchange.confirm(s, p.UserId, value) then
				local ok = queue.submit(s.id, { users = { a, b }, offers = { s.offers[a], s.offers[b] } })
				close(s, ok and "Transfer submitted" or "Storage unavailable • check history before retrying")
				if ok then
					task.defer(queue.retry, "work:" .. s.id)
				end
				return
			end
		else
			return
		end
		send(s)
	end)
end
