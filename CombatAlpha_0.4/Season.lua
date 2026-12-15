local Season = { Duration = 56 * 24 * 60 * 60 }
function Season.id(start, now)
	if start <= 0 or now < start then
		return nil
	end
	return ("s%d-%d"):format(start, math.floor((now - start) / Season.Duration) + 1)
end
return Season
