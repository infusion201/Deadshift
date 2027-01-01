local records = {}
local receipts = {}
local fail = true
local storage = {}
function storage:UpdateAsync(key, fn)
	local p = fn(records[key])
	if p then
		records[key] = p
	end
	return p
end
local cosmetics = {
	receipt = function(user, id, items)
		if fail then
			return false
		end
		receipts[id] = items[1]
		return true
	end,
}
local service = Service.new(storage, cosmetics, function()
	return 0.3
end)
assert(service.award(1, "match", "Industrial"))
assert(service.award(1, "match", "Industrial"))
assert(service.load(1).crates.match)
local p = service.open(1, "match")
assert(p.opened.match.reward == "gun5" and not p.opened.match.fulfilled)
assert(not p.crates.match)
fail = false
service = Service.new(storage, cosmetics, function()
	return 0.99
end)
p = service.load(1)
assert(p.opened.match.fulfilled and receipts["crate:match"] == "gun5")
assert(service.open(1, "match").opened.match.reward == "gun5")
assert(not service.open(1, "invented"))
print("Passed match award, opening, receipt failure, restart delivery and duplicate opening flow")
for i = 1, 3 do
	for replay = 1, 2 do
		assert(service.award(1, "round/" .. i, "Industrial", 86400 * 20, i * 4))
	end
end
local challenges = service.load(1)
assert(challenges.challenges["daily/20"] == 3 and challenges.crates["daily/20"] == "Voltage")
assert(challenges.challenges["weekly/3"] == 20 and challenges.crates["weekly/3"] == "Celestial")
assert(service.open(1, "daily/20"))
assert(service.award(1, "later", "Industrial", 86400 * 20, 10))
assert(not service.load(1).crates["daily/20"])
print("Passed durable daily and weekly challenge awards, replay and post-opening caps")
