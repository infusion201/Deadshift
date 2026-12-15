local Parties = {}
function Parties.new()
	return { groups = {}, invites = {} }
end
function Parties.members(state, player)
	local group = state.groups[player]
	return group and group.members or { player }
end
function Parties.leave(state, player)
	local group = state.groups[player]
	state.invites[player] = nil
	if not group then
		return
	end
	state.groups[player] = nil
	table.remove(group.members, table.find(group.members, player))
	if #group.members == 1 then
		state.groups[group.members[1]] = nil
	end
end
function Parties.invite(state, leader, guest, now)
	local members = Parties.members(state, leader)
	if leader == guest or members[1] ~= leader or #members >= 4 or state.groups[guest] then
		return false
	end
	state.invites[guest] = { leader = leader, expires = now + 30 }
	return true
end
function Parties.accept(state, guest, now, eligible)
	local invite = state.invites[guest]
	state.invites[guest] = nil
	if not invite or invite.expires <= now or state.groups[guest] or not eligible(invite.leader) then
		return false
	end
	local leader = invite.leader
	local group = state.groups[leader] or { members = { leader } }
	if group.members[1] ~= leader or #group.members >= 4 then
		return false
	end
	table.insert(group.members, guest)
	state.groups[guest] = group
	state.groups[leader] = group
	return true
end
function Parties.transfer(state, leader, guest)
	local group = state.groups[leader]
	if not group or group.members[1] ~= leader or guest == leader or state.groups[guest] ~= group then
		return false
	end
	local index = table.find(group.members, guest)
	group.members[1], group.members[index] = guest, leader
	return true
end

-- The table has at most 25 states for two teams of four.
function Parties.pick(state, candidates, teamSize)
	local eligible = {}
	for _, p in candidates do
		eligible[p] = true
	end
	local layouts = { ["0:0"] = { {}, {} } }
	for _, leader in candidates do
		local members = Parties.members(state, leader)
		if members[1] ~= leader then
			continue
		end
		local complete = true
		for _, p in members do
			if not eligible[p] then
				complete = false
				break
			end
		end
		if not complete or #members > teamSize then
			continue
		end
		local nextLayouts = table.clone(layouts)
		for _, layout in pairs(layouts) do
			for side = 1, 2 do
				if #layout[side] + #members > teamSize then
					continue
				end
				local nextTeam = table.clone(layout[side])
				for _, p in members do
					table.insert(nextTeam, p)
				end
				local nextLayout = table.clone(layout)
				nextLayout[side] = nextTeam
				local key = #nextLayout[1] .. ":" .. #nextLayout[2]
				nextLayouts[key] = nextLayouts[key] or nextLayout
			end
		end
		layouts = nextLayouts
	end
	local complete = layouts[teamSize .. ":" .. teamSize]
	if not complete then
		return nil
	end
	local roster = table.clone(complete[1])
	for _, p in complete[2] do
		table.insert(roster, p)
	end
	return roster
end
return Parties
