-- Edit mode only. Select one reviewed weapon Model with WeaponKey attribute.
-- Existing naming/mount contract is required; never download or run public scripts.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before importing")
local RS = game:GetService("ReplicatedStorage")
local root = RS:WaitForChild("CombatAlpha")
local registry = require(root.AssetRegistry)
local index = require(root.MeshIndex)
local selection = game:GetService("Selection"):Get()
assert(#selection == 1 and selection[1]:IsA("Model"), "Select one reviewed Model")
local source = selection[1]
local weapon = source:GetAttribute("WeaponKey")
local kitName = registry.approved(weapon)
assert(kitName, "Configure an approved source, license and reviewer first")
for _, child in source:GetDescendants() do
	assert(not child:IsA("LuaSourceContainer"), "Reject model containing scripts: " .. child:GetFullName())
end
local kit = Instance.new("Model")
kit.Name = kitName
local names = {}
for _, child in source:GetDescendants() do
	if child:IsA("MeshPart") then
		assert(not names[child.Name], "Duplicate component " .. child.Name)
		names[child.Name] = child
	end
end
-- Preflight everything before changing installed data.
for _, row in index[weapon].Meshes do
	local name = weapon .. "_" .. row[1] .. "_" .. row[2]
	assert(names[name] and names[name].Archivable and names[name].MeshId ~= "", "Missing component " .. name)
end
for _, row in index[weapon].Meshes do
	local name = weapon .. "_" .. row[1] .. "_" .. row[2]
	local clone = names[name]:Clone()
	clone:ClearAllChildren()
	clone.Anchored = true
	clone.CanCollide = false
	clone.CanTouch = false
	clone.CanQuery = false
	clone.Parent = kit
end
local folder = RS:FindFirstChild("DeadshiftArt")
assert(not folder or folder:GetAttribute("DeadshiftArtVersion") == 1, "Unmanaged art folder")
if not folder then
	folder = Instance.new("Folder")
	folder.Name = "DeadshiftArt"
	folder:SetAttribute("DeadshiftArtVersion", 1)
	folder.Parent = RS
end
local previous = folder:FindFirstChild(kitName)
if previous then
	previous:Destroy()
end
kit.Parent = folder
print(
	"Approved visual kit installed: "
		.. kitName
		.. ". Test grips, sights and all attachments. Gameplay stats unchanged."
)
