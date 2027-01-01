-- Rendezvous in the leader's lobby before joining the ordinary server-owned party.
return function(remote, eligible, accept, namespace)
	local Players = game:GetService("Players")
	local messages = game:GetService("MessagingService")
	local teleport = game:GetService("TeleportService")
	local topic = namespace .. ":party"
	local sent, received, last = {}, {}, {}
	local function notice(p, msg)
		if p.Parent == Players then
			remote:FireClient(p, "Notice", msg)
		end
	end
	task.spawn(function()
		while true do
			local ok = pcall(function()
				messages:SubscribeAsync(topic, function(msg)
					local d = msg.Data
					local p = Players:GetPlayerByUserId(d.to)
					if
						p
						and eligible(p)
						and (p:GetAttribute("PartySize") or 1) == 1
						and d.expires > os.time()
						and d.job ~= game.JobId
					then
						received[p] = d
						p:SetAttribute("RemotePartyInvite", d.name)
						task.delay(60, function()
							if received[p] == d then
								received[p] = nil
								p:SetAttribute("RemotePartyInvite", nil)
							end
						end)
					end
				end)
			end)
			if ok then
				break
			end
			task.wait(15)
		end
	end)
	remote.OnServerEvent:Connect(function(p, action, arg)
		if action ~= "FriendInvite" and action ~= "FriendRespond" then
			return
		end
		if not eligible(p) or os.clock() - (last[p] or -10) < 1 then
			return
		end
		last[p] = os.clock()
		if action == "FriendRespond" then
			local d = received[p]
			if not d then
				return
			end
			if arg == true and (p:GetAttribute("PartySize") or 1) > 1 then
				notice(p, "Leave your current party before accepting")
				return
			end
			if arg == true and d.expires > os.time() then
				local opts = Instance.new("TeleportOptions")
				opts.ServerInstanceId = d.job
				opts:SetTeleportData({ partyTicket = d.id })
				local ok = pcall(teleport.TeleportAsync, teleport, game.PlaceId, { p }, opts)
				if not ok then
					notice(p, "Lobby transfer failed. Retry while the invitation is active.")
				end
			else
				received[p] = nil
				p:SetAttribute("RemotePartyInvite", nil)
			end
		elseif type(arg) == "string" and #arg >= 3 and #arg <= 20 and arg:match("^[%w_]+$") then
			if (p:GetAttribute("PartyLeader") or p.UserId) ~= p.UserId or (p:GetAttribute("PartySize") or 1) >= 6 then
				notice(p, "Only a leader with room in the party can invite")
				return
			end
			if os.clock() - (p:GetAttribute("LastFriendInvite") or -15) < 10 then
				return
			end
			p:SetAttribute("LastFriendInvite", os.clock())
			local ok, user = pcall(Players.GetUserIdFromNameAsync, Players, arg)
			local checked, friend = false, false
			if ok then
				checked, friend = pcall(p.IsFriendsWith, p, user)
			end
			if not checked or not friend or not eligible(p) then
				notice(p, "A Roblox friend username is required")
				return
			end
			local id = game:GetService("HttpService"):GenerateGUID(false)
			local d = { id = id, from = p.UserId, name = p.Name, to = user, job = game.JobId, expires = os.time() + 60 }
			sent[id] = d
			task.delay(75, function()
				sent[id] = nil
			end)
			local published = pcall(messages.PublishAsync, messages, topic, d)
			notice(
				p,
				published and "Invitation sent to other lobbies for 60 seconds" or "Invitation service unavailable"
			)
		end
	end)
	Players.PlayerRemoving:Connect(function(p)
		received[p] = nil
		last[p] = nil
	end)
	return function(p)
		local data = p:GetJoinData().TeleportData
		local key = type(data) == "table" and data.partyTicket
		local d = type(key) == "string" and sent[key]
		if not d or d.to ~= p.UserId or d.expires <= os.time() then
			return
		end
		sent[key] = nil
		local leader = Players:GetPlayerByUserId(d.from)
		if not leader or not eligible(leader) or not eligible(p) or not accept(leader, p) then
			notice(p, "The party is no longer available")
		end
	end
end
