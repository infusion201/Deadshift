-- Select the imported GLB models and run once in Studio's Edit-mode Command Bar.
-- Copy only complete sets of named MeshParts, ignoring empties and import wrappers.
assert(not game:GetService("RunService"):IsRunning(), "Exit Play first")
local storage = game:GetService("ReplicatedStorage")
local index = require(storage:WaitForChild("CombatAlpha"):WaitForChild("MeshIndex"))
local old = storage:FindFirstChild("DeadshiftArt")
assert(not old or old:GetAttribute("DeadshiftArtVersion") == 1, "Existing DeadshiftArt is not a managed asset folder")
local groups = {}
for label, data in index do
	if data.Meshes then
		local key = label
		if data.Pivot or data.Wrist then
			key = label:sub(1, -2)
		end
		groups[key] = groups[key] or {}
		for _, row in data.Meshes do
			table.insert(groups[key], label .. "_" .. row[1] .. "_" .. row[2])
		end
	end
end
local sources = {}
local function add(part)
	if not part:IsA("MeshPart") then
		return
	end
	assert(not sources[part.Name] or sources[part.Name] == part, "Duplicate import name " .. part.Name)
	sources[part.Name] = part
end
for _, object in game:GetService("Selection"):Get() do
	add(object)
	for _, part in object:GetDescendants() do
		add(part)
	end
end
local ready = {}
for key, names in groups do
	local count = 0
	local missing
	for _, name in names do
		local source = sources[name]
		if source then
			assert(source.Archivable and source.MeshId ~= "", "Missing mesh data for " .. name)
			count += 1
		else
			missing = name
		end
	end
	if count > 0 then
		assert(not missing, "Incomplete " .. key .. " import. Check " .. tostring(missing))
		table.insert(ready, key)
	end
end
assert(#ready > 0, "Select imported models with original node names and merge disabled")
local folder = old or Instance.new("Folder")
folder.Name = "DeadshiftArt"
folder:SetAttribute("DeadshiftArtVersion", 1)
for _, key in ready do
	local kit = Instance.new("Folder")
	kit.Name = key
	for _, name in groups[key] do
		local part = sources[name]:Clone()
		part:ClearAllChildren()
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Parent = kit
	end
	local previous = folder:FindFirstChild(key)
	if previous then
		previous:Destroy()
	end
	kit.Parent = folder
end
folder.Parent = storage
print("Installed mesh sets", table.concat(ready, ", "), "Remove the original import copies from Workspace.")
