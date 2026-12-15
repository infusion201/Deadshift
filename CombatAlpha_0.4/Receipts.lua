local Catalog = require(script.Parent.Cosmetics)
local Receipts = {}
function Receipts.grant(profile, receiptId, items)
	if type(receiptId) ~= "string" or #receiptId == 0 or #receiptId > 128 or type(items) ~= "table" or #items == 0 then
		return false
	end
	for _, id in ipairs(items) do
		if not Catalog.Items[id] then
			return false
		end
	end
	profile.receipts = profile.receipts or {}
	if profile.receipts[receiptId] then
		return true
	end
	for _, id in ipairs(items) do
		profile.owned[id] = true
	end
	profile.receipts[receiptId] = true
	return true
end
return Receipts
