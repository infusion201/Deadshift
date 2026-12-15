-- Server-only entry point. No client remote can submit a ranked result.
local R = require(script.Parent.Ranked)
return function(store)
	local self = {}
	function self:apply(user, result)
		if not R.Enabled then
			return false, "Ranked development mode"
		end
		local errorMessage
		for attempt = 1, 3 do
			local ok, value = pcall(function()
				return store:UpdateAsync(R.Season .. ":" .. result.queue .. ":" .. user, function(old)
					local updated, reason = R.apply(old or R.profile(), result, user)
					errorMessage = reason
					return updated
				end)
			end)
			if ok then
				return value ~= nil and not errorMessage, value or errorMessage
			end
			task.wait(attempt)
		end
		return false, "Storage unavailable"
	end
	return self
end
