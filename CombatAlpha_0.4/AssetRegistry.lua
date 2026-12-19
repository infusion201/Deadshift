-- Owner-reviewed visual replacements only. No runtime downloads or asset requires.
-- Import using art/ApproveWeapon.luau after reviewing license and all descendants.
local Registry = { Weapons = {} }
for _, name in { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" } do
	Registry.Weapons[name] =
		{ Enabled = false, Kit = "Approved_" .. name, SourceUrl = "", License = "", ReviewedBy = "" }
end
function Registry.approved(name)
	local entry = Registry.Weapons[name]
	if not entry or entry.Enabled ~= true or entry.Kit ~= "Approved_" .. name then
		return nil
	end
	if
		type(entry.SourceUrl) ~= "string" or not entry.SourceUrl:match("^https://create%.roblox%.com/store/asset/%d+")
	then
		return nil
	end
	if
		type(entry.License) ~= "string"
		or #entry.License == 0
		or type(entry.ReviewedBy) ~= "string"
		or #entry.ReviewedBy == 0
	then
		return nil
	end
	return entry.Kit
end
return Registry
