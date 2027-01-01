local Queue = {}
function Queue.prune(state, now)
	for id, entry in pairs(state.tickets) do
		if entry.expires <= now then
			state.tickets[id] = nil
		end
	end
	for id, entry in pairs(state.matches) do
		if entry.expires <= now then
			state.matches[id] = nil
		end
	end
	return state
end

function Queue.join(state, id, ticket)
	if state.tickets[id] or #ticket.users == 0 then
		return false
	end
	local users = {}
	for _, user in ticket.users do
		if users[user] then
			return false
		end
		users[user] = true
	end
	for _, match in state.matches do
		for _, member in match.roster do
			if users[member.user] then
				return false
			end
		end
	end
	local count = 0
	for _, entry in pairs(state.tickets) do
		count += 1
		for _, user in entry.users do
			if users[user] then
				return false
			end
		end
	end
	if count >= 48 then
		return false
	end
	state.tickets[id] = ticket
	return true
end

function Queue.pick(state, mode, size, now, ratingWindow)
	local tickets = {}
	for id, ticket in pairs(state.tickets) do
		if ticket.mode == mode and not ticket.match and ticket.expires > now then
			table.insert(tickets, id)
		end
	end
	table.sort(tickets, function(a, b)
		local difference = state.tickets[a].joined - state.tickets[b].joined
		return difference == 0 and a < b or difference < 0
	end)
	local first = tickets[1] and state.tickets[tickets[1]]
	if not first then
		return
	end
	local layouts = { ["0:0"] = { {}, {} } }
	for _, id in tickets do
		local ticket = state.tickets[id]
		if ratingWindow and math.abs(ticket.rating - first.rating) > ratingWindow(now - first.joined) then
			continue
		end
		local previous = table.clone(layouts)
		for _, teams in pairs(previous) do
			for side = 1, 2 do
				local counts = { 0, 0 }
				for team = 1, 2 do
					for _, key in teams[team] do
						counts[team] += #state.tickets[key].users
					end
				end
				counts[side] += #ticket.users
				if counts[side] > size then
					continue
				end
				local key = counts[1] .. ":" .. counts[2]
				if layouts[key] then
					continue
				end
				local nextTeams = table.clone(teams)
				nextTeams[side] = table.clone(teams[side])
				table.insert(nextTeams[side], id)
				layouts[key] = nextTeams
			end
		end
	end
	local chosen = layouts[size .. ":" .. size]
	if not chosen or not ratingWindow then
		return chosen
	end
	-- Repartition only the selected tickets. Eight solo entrants have 256 partitions.
	local ticketsInMatch = table.clone(chosen[1])
	for _, id in chosen[2] do
		table.insert(ticketsInMatch, id)
	end
	local best, delta = chosen, math.huge
	local sides = { {}, {} }
	local function assign(index, countA, countB, difference)
		if index > #ticketsInMatch then
			if countA == size and countB == size and math.abs(difference) < delta then
				delta = math.abs(difference)
				best = { table.clone(sides[1]), table.clone(sides[2]) }
			end
			return
		end
		local id = ticketsInMatch[index]
		local ticket = state.tickets[id]
		local n = #ticket.users
		for side = 1, 2 do
			local a = countA + (side == 1 and n or 0)
			local b = countB + (side == 2 and n or 0)
			if a <= size and b <= size then
				table.insert(sides[side], id)
				assign(index + 1, a, b, difference + (side == 1 and 1 or -1) * n * ticket.rating)
				table.remove(sides[side])
			end
		end
	end
	assign(1, 0, 0, 0)
	return best
end

function Queue.commit(state, teams, id, reservation, now)
	if state.matches[id] then
		return false
	end
	local roster, selected = {}, {}
	for side, team in ipairs(teams) do
		for _, ticket in ipairs(team) do
			local entry = state.tickets[ticket]
			if
				not entry
				or entry.match
				or entry.expires <= now
				or entry.mode ~= reservation.mode
				or entry.season ~= reservation.season
				or selected[ticket]
			then
				return false
			end
			selected[ticket] = true
			for _, user in entry.users do
				table.insert(roster, { user = user, side = side, rating = entry.rating })
			end
		end
	end
	reservation.roster = roster
	reservation.expires = now + 180 -- Arrival window. The active match server renews its own lease.
	state.matches[id] = reservation
	for ticket in selected do
		state.tickets[ticket].match = id
		state.tickets[ticket].expires = now + 120
	end
	return true
end

function Queue.admit(match, privateId, user, now)
	if not match or match.privateId ~= privateId or match.expires <= now then
		return nil
	end
	for _, member in match.roster do
		if member.user == user then
			return member.side
		end
	end
	return nil
end
return Queue
