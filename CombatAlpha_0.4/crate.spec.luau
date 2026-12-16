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
