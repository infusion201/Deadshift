local Inventory = {}
function Inventory.migrate(user, legacy, catalog)
	if type(legacy) ~= "table" or legacy.version ~= 1 or type(legacy.owned) ~= "table" then
		return
	end
	local profile = { version = 2, items = {}, applied = {}, crates = {}, earned = {}, opened = {} }
	for cosmetic, owned in legacy.owned do
		if owned ~= true or type(cosmetic) ~= "string" then
			return
		end
		local item = catalog[cosmetic]
		profile.items["legacy/" .. user .. "/" .. cosmetic] = {
			cosmetic = cosmetic,
			tradable = item and item.Tradable == true or false,
			origin = "Legacy",
		}
	end
	return profile
end
-- event is a server-generated completed match/achievement ID. No client grant path.
function Inventory.earn(profile, event, crate)
	if profile.lock or profile.earned[event] then
		return false
	end
	profile.earned[event] = true
	profile.crates[event] = { kind = crate }
	return true
end
-- reward and token must be selected by the server before UpdateAsync retries.
-- Reopening the same crate always returns its original instance.
function Inventory.open(profile, crateId, reward, catalog)
	if profile.opened[crateId] then
		return profile.opened[crateId]
	end
	if profile.lock or not profile.crates[crateId] or not catalog[reward] then
		return
	end
	local id = "crate/" .. crateId
	if profile.items[id] then
		return
	end
	profile.items[id] = { cosmetic = reward, tradable = catalog[reward].Tradable == true, origin = "Earned" }
	profile.opened[crateId] = id
	profile.crates[crateId] = nil
	return id
end
return Inventory
