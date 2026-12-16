local E = { Required = 20, Warning = 5 }
function E.eligible(mode, ranked)
	return not ranked and mode.Target ~= nil and not mode.Training and not mode.Bomb and not mode.Payload
end
function E.activate(match, user, streak, now)
	if match.used or streak < E.Required then
		return false
	end
	match.used = true
	match.owner = user
	match.detonate = now + E.Warning
	return true
end
function E.due(match, now)
	return match.detonate ~= nil and now >= match.detonate
end
return E
