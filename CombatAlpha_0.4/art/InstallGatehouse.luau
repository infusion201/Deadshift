-- In Edit mode, select the imported Gatehouse model and/or option models.
assert(not game:GetService("RunService"):IsRunning(), "Stop the playtest first")
local rs = game.ReplicatedStorage
local index = require(rs.CombatAlpha.GateMeshIndex)
local sources = {}
local function collect(obj)
	if obj:IsA("MeshPart") then
		assert(not sources[obj.Name], "Duplicate component " .. obj.Name)
		sources[obj.Name] = obj
	end
	assert(not obj:IsA("LuaSourceContainer"), "Script-bearing import rejected")
end
for _, obj in game:GetService("Selection"):Get() do
	collect(obj)
	for _, child in obj:GetDescendants() do
		collect(child)
	end
end
local sets = {}
for key, rows in index do
	local count = 0
	for _, row in rows do
		if sources[row[1]] then
			count += 1
		end
	end
	if count > 0 then
		assert(count == #rows, "Incomplete group " .. key)
		sets[key] = rows
	end
end
assert(next(sets), "Select imported meshes with original names")
local bank = game.ServerStorage:FindFirstChild("GatehouseArt")
assert(not bank or bank:GetAttribute("DeadshiftManaged") == true, "Unrelated GatehouseArt folder")
bank = bank or Instance.new("Folder")
bank.Name = "GatehouseArt"
bank:SetAttribute("DeadshiftManaged", true)
for key, rows in sets do
	local group = Instance.new("Folder")
	group.Name = key
	for _, row in rows do
		local copy = sources[row[1]]:Clone()
		copy:ClearAllChildren()
		local old = group:FindFirstChild(copy.Name)
		if old then
			old:Destroy()
		end
		copy.Parent = group
	end
	local previous = bank:FindFirstChild(key)
	if previous then
		previous:Destroy()
	end
	group.Parent = bank
end
bank.Parent = game.ServerStorage
print("Installed selected Gatehouse visual groups")
