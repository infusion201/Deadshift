return function(name, rarity, query, owned, ownedOnly)
	if ownedOnly and not owned then
		return false
	end
	query = string.lower(query):match("^%s*(.-)%s*$")
	return string.find(string.lower(name .. " " .. (rarity or "")), query, 1, true) ~= nil
end
