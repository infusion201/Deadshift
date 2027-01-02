-- Only the requesting client receives preview templates. Server world gear
-- reads the author-reviewed groups directly from ServerStorage.
local catalog = require(script.Parent.GateCatalog)
return function(player, parts)
	local source = game.ServerStorage:FindFirstChild("GatehouseArt")
	local gui = player:FindFirstChildOfClass("PlayerGui")
	if not source or not gui then
		return
	end
	local folder = gui:FindFirstChild("GatehouseArt")
	if not folder then
		folder = Instance.new("Folder")
		folder.Name = "GatehouseArt"
		folder.Parent = gui
	end
	local needed = { Factory = true }
	for _, id in parts do
		if catalog[id] then
			needed[id] = true
		end
	end
	for id in needed do
		local copy = folder:FindFirstChild(id)
		if not copy then
			local template = source:FindFirstChild(id)
			if template then
				copy = template:Clone()
				copy.Parent = folder
			end
		end
		if copy then
			copy:SetAttribute("LastUsed", os.clock())
		end
	end
	local cached = folder:GetChildren()
	table.sort(cached, function(a, b)
		return (a:GetAttribute("LastUsed") or 0) < (b:GetAttribute("LastUsed") or 0)
	end)
	for i = 1, #cached - 12 do
		cached[i]:Destroy()
	end
end
