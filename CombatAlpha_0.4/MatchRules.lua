local Rules = {}
function Rules.winner(scores, target, expired)
	local winner, highest, tied = nil, -1, false
	for side, score in pairs(scores) do
		if score > highest then
			winner, highest, tied = side, score, false
		elseif score == highest then
			tied = true
		end
	end
	if highest >= target or expired then
		return tied and "Draw" or winner
	end
	return nil
end

function Rules.escort(blue, red)
	if math.abs(blue.distance - red.distance) > 0.001 then
		return blue.distance > red.distance and "Blue" or "Red"
	end
	if blue.distance == 1 and red.distance == 1 and math.abs(blue.time - red.time) > 0.2 then
		return blue.time < red.time and "Blue" or "Red"
	end
	return "Draw"
end

function Rules.collect(tag, team)
	if tag.consumed or not team then
		return false
	end
	tag.consumed = true
	return team ~= tag.team
end

return Rules
