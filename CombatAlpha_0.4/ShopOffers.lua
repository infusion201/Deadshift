local Catalog = require(script.Parent.Cosmetics)
local Offers = {}
function Offers.lookup(config, key, owned, now)
	if not config.Purchases or type(key) ~= "string" then
		return
	end
	local offer = config.Offers[key]
	if not offer or type(offer.product) ~= "number" or offer.product <= 0 then
		return
	end
	if (offer.starts and now < offer.starts) or (offer.ends and now >= offer.ends) then
		return
	end
	local items
	if Catalog.Items[key] then
		items = { key }
	else
		for _, bundle in Catalog.Bundles do
			if bundle.Name == key then
				items = bundle.Items
				break
			end
		end
	end
	local grants = config.Products[offer.product]
	if not items or not grants or #items ~= #grants then
		return
	end
	local missing = false
	for i, id in items do
		if id ~= grants[i] or id:match("^sovereign") or id == "rankedPrism" or not Catalog.Items[id] then
			return
		end
		if not Catalog.owns(owned, id) then
			missing = true
		end
	end
	return missing and offer or nil
end
return Offers
