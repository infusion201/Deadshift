local Service = {}
local announcements = {
	[2] = "DOUBLE SHIFT",
	[3] = "TRIPLE SHIFT",
	[4] = "OVERDRIVE",
	[5] = "UNSTOPPABLE",
	[7] = "GODSHIFT",
	[10] = "REALITY BREAKER",
	[15] = "DEATH INCARNATE",
}

-- Mark the victim's life before any score or cosmetic notifications are sent.
function Service.confirm(attacker, victim)
	if victim.eliminated then
		return false
	end
	victim.eliminated = true
	victim.streak = 0
	attacker.streak = (attacker.streak or 0) + 1
	return true, announcements[attacker.streak]
end
return Service
