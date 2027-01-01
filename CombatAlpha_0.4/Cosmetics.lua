local Catalog = { Items = {}, Order = {}, Defaults = {} }
local function add(category, id, name, rarity, price, look, description)
	local item = {
		Id = id,
		Name = name,
		Category = category,
		Rarity = rarity,
		ProposedPrice = price,
		Look = look,
		Description = description,
		Free = price == 0,
		Tradable = type(price) == "number" and price > 0 and rarity ~= "Collector" and rarity ~= "Ranked Exclusive",
	}
	Catalog.Items[id] = item
	table.insert(Catalog.Order, item)
	if item.Free and not Catalog.Defaults[category] then
		Catalog.Defaults[category] = id
	end
end

local finishes = {
	{ "Carbon Black", 29, 34, 41 },
	{ "Whiteout", 225, 230, 240 },
	{ "Desert Sand", 175, 144, 99 },
	{ "Forest Camo", 74, 105, 66 },
	{ "Arctic Steel", 141, 185, 207 },
	{ "Crimson Fade", 174, 48, 62 },
	{ "Neon Circuit", 42, 198, 168 },
	{ "Toxic Chrome", 143, 199, 67 },
	{ "Frostbite", 94, 176, 240 },
	{ "Midnight Blue", 40, 63, 134 },
	{ "Golden Alloy", 211, 167, 71 },
	{ "Static Surge", 72, 162, 234 },
	{ "Solar Burn", 238, 108, 35 },
	{ "Violet Rift", 149, 72, 224 },
	{ "Frozen Chrome", 143, 216, 234 },
	{ "Plasma Core", 224, 70, 160 },
	{ "Black Diamond", 27, 32, 47 },
	{ "Celestial Phantom", 225, 204, 145 },
	{ "Void Reaper", 75, 35, 115 },
	{ "Founder's Genesis", 189, 119, 53 },
}
for i, finish in ipairs(finishes) do
	local rarity = i <= 6 and "Common" or i <= 11 and "Rare" or i <= 16 and "Legendary" or "Collector"
	local color = { finish[2], finish[3], finish[4] }
	add(
		"GunSkin",
		"gun" .. i,
		finish[1],
		rarity,
		i == 1 and 0 or i <= 6 and 50 or i <= 11 and 199 or i <= 16 and 599 or 999,
		{ Color = color, Material = i >= 17 and "Glass" or "Metal", Stripe = i > 5 },
		"Receiver finish"
	)
end
local bladeNames = {
	"Carbon Fiber",
	"Arctic Chrome",
	"Crimson Steel",
	"Gold Alloy",
	"Obsidian",
	"Neon Voltage",
	"Frozen Crystal",
	"Inferno",
	"Violet Void",
	"Celestial Gold",
}
local styleNames = {
	"Dual Daggers",
	"Dual Butterfly Knives",
	"Dual Karambits",
	"Dual Tanto",
	"Dual Reapers",
	"Dual Phantom Blades",
	"Dual Crystal Daggers",
	"Dual Kunai",
	"Dual Celestial Blades",
	"Dual Obsidian Blades",
}
for i, name in ipairs(bladeNames) do
	local color = finishes[i + 3]
	add(
		"KnifeSkin",
		"blade" .. i,
		name,
		i >= 7 and "Rare" or "Common",
		i == 1 and 0 or 99,
		{ Color = { color[2], color[3], color[4] }, Material = "Metal" },
		"Finish applied to both blades"
	)
end
for i, name in ipairs(styleNames) do
	add(
		"KnifeStyle",
		"style" .. i,
		name,
		i >= 7 and "Legendary" or "Rare",
		i == 1 and 0 or 799,
		{ Shape = i },
		"Paired blade silhouette"
	)
end
local effects = {
	{ "Default Dissolve", 0, "Drift", 185, 210, 224 },
	{ "Smoke Vanish", 49, "Puff", 135, 147, 160 },
	{ "Pixel Explosion", 99, "Pixels", 63, 226, 208 },
	{ "Cherry Blossom", 149, "Petals", 248, 150, 200 },
	{ "Thunder Judgment", 299, "Bolts", 95, 173, 255 },
	{ "System Deleted", 399, "Glitch", 108, 252, 199 },
	{ "Shadow Reaper", 499, "Reaper", 79, 55, 126 },
	{ "Absolute Zero", 599, "Crystal", 151, 221, 255 },
	{ "Void Consumption", 799, "Vortex", 156, 82, 241 },
	{ "Phoenix Curse", 999, "Phoenix", 255, 144, 65 },
	{ "Dragon Soul", 999, "Dragon", 93, 230, 211 },
	{ "Blood Moon", 1499, "Moon", 187, 55, 79 },
	{ "Fallen Angel", 1999, "Wings", 119, 109, 166 },
	{ "Divine Judgment", 2499, "Blade", 249, 206, 99 },
	{ "End of Reality", 4999, "Fracture", 156, 120, 252 },
	{ "Celestial Destruction", 7499, "Nova", 248, 213, 128 },
}
for i, entry in ipairs(effects) do
	add(
		"Elimination",
		"ko" .. i,
		entry[1],
		i <= 3 and "Common" or i <= 8 and "Epic" or i <= 12 and "Legendary" or "Collector",
		entry[2],
		{ Pattern = entry[3], Color = { entry[4], entry[5], entry[6] } },
		"Effect on a confirmed elimination"
	)
end
local dashNames = {
	"Default Shift",
	"Electric Shift",
	"Flame Shift",
	"Shadow Shift",
	"Frost Shift",
	"Glitch Shift",
	"Dragon Shift",
	"Celestial Shift",
}
local dashPrices = { 0, 149, 299, 499, 499, 699, 999, 1499 }
local dashPatterns = { 1, 5, 10, 7, 8, 6, 11, 16 }
for i, name in ipairs(dashNames) do
	local entry = effects[dashPatterns[i]]
	add(
		"Dash",
		"shift" .. i,
		name,
		i == 1 and "Common" or "Epic",
		dashPrices[i],
		{ Pattern = entry[3], Color = { entry[4], entry[5], entry[6] } },
		"Short cosmetic dash accent"
	)
end
local sovereign = {}
local classes = { "Wasp", "Raptor", "Breach", "Atlas", "Longshot", "Falcon" }
for i, weapon in ipairs(classes) do
	local id = "sovereign" .. weapon
	add(
		"GunSkin",
		id,
		"Sovereign " .. weapon,
		"Collector",
		false,
		{ Color = { 19, 21, 30 }, Accent = { 233, 194, 104 }, Stripe = true, Weapon = weapon, Pattern = i },
		"Obsidian receiver and latticed gold inlays"
	)
	table.insert(sovereign, id)
end
local function sovereignItem(category, id, name, look, description)
	add(category, id, name, "Collector", false, look, description)
	table.insert(sovereign, id)
end
sovereignItem(
	"KnifeStyle",
	"sovereignPair",
	"Sovereign Twin Blades",
	{ Shape = 10, Crown = true },
	"Paired black blades with gold guards"
)
sovereignItem(
	"KnifeSkin",
	"sovereignBlade",
	"Gilded Obsidian",
	{ Color = { 31, 32, 45 }, Accent = { 233, 194, 104 } },
	"Black crystal with gilt edges"
)
sovereignItem(
	"Elimination",
	"sovereignNova",
	"Sovereign Corona",
	{ Pattern = "Nova", Color = { 253, 207, 120 }, Crown = true },
	"Gold corona and dark crystal fragments"
)
sovereignItem(
	"Dash",
	"sovereignShift",
	"Sovereign Shift",
	{ Pattern = "Fracture", Color = { 243, 203, 106 }, Crown = true },
	"Brief gold crystal fragments"
)
sovereignItem("GunInspect", "sovereignGunInspect", "Royal Presentation", { Inspect = true }, "Rotating gun showcase")
sovereignItem("KnifeInspect", "sovereignKnifeInspect", "Crown Flourish", { Inspect = true }, "Paired blade showcase")
sovereignItem(
	"Banner",
	"sovereignBanner",
	"Sovereign Orbit",
	{ Symbol = "✦" },
	"Animated gold and obsidian profile banner"
)
sovereignItem("Charm", "sovereignCharm", "Gilded Prism", { Symbol = "◆" }, "Gold diamond-shaped charm")
sovereignItem("Title", "sovereignTitle", "THE SOVEREIGN", { Symbol = "THE SOVEREIGN" }, "Collector title")
add(
	"KnifeSkin",
	"rankedPrism",
	"Ranked Prism",
	"Ranked Exclusive",
	false,
	{ Color = { 87, 114, 192 }, Accent = { 230, 213, 158 } },
	"Previous-season Gold finish with at least twenty matches"
)
Catalog.Bundles = {
	{ Name = "Voltage Collection", Items = { "gun12", "blade6", "ko5", "shift2" } },
	{ Name = "Inferno Collection", Items = { "gun13", "blade8", "ko10", "shift3" } },
	{ Name = "Void Collection", Items = { "gun19", "blade9", "ko9", "shift4" } },
	{ Name = "Black Diamond Collection", Items = { "gun17", "blade5", "style10", "ko8" } },
	{ Name = "Celestial Phantom Collection", Items = { "gun18", "blade10", "style9", "ko16", "shift8" } },
	{ Name = "Founder's Genesis Collection", Items = { "gun20", "blade4", "ko14" } },
	{
		Name = "The Sovereign Collection",
		Tagline = "FOR THE RICH, IF YOU DARE.",
		ProposedPrice = 100000,
		Items = sovereign,
		Concept = true,
	},
}
function Catalog.owns(owned, id)
	local item = Catalog.Items[id]
	return item ~= nil and (item.Free or owned[id] == true)
end
function Catalog.selection(owned, category, id)
	if type(category) ~= "string" or type(id) ~= "string" then
		return
	end
	local item = Catalog.Items[id]
	if item and item.Category == category and Catalog.owns(owned, id) then
		return id
	end
	return nil
end
return Catalog
