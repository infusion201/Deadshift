local Models = {}
local Catalog = require(script.Parent.Cosmetics)
local cyan = Color3.fromRGB(54, 216, 243)
local dark = Color3.fromRGB(46, 54, 70)
local steel = Color3.fromRGB(142, 161, 177)
local function piece(parent, hand, name, size, offset, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Material = color == cyan and Enum.Material.Neon or Enum.Material.Metal
	part.Color = color
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.Massless = true
	part.Anchored = not hand
	part.CFrame = (hand and hand.CFrame or CFrame.identity) * offset
	if hand then
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = hand
		weld.Part1 = part
		weld.Parent = part
	end
	part.Parent = parent
end
function Models.gun(parent, hand, g, parts, skin)
	local length = 1.2 + g.Weight * 0.16
	local function box(name, w, h, l, y, z, color)
		piece(parent, hand, name, Vector3.new(w, h, l), CFrame.new(0, y, z), color)
	end
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.GunSkin]
	local classes =
		{ Wasp = "SMG", Raptor = "AR", Breach = "Shotgun", Atlas = "LMG", Longshot = "Sniper", Falcon = "DMR" }
	if finish.Look.Weapon and classes[finish.Look.Weapon] ~= g.Class then
		finish = Catalog.Items[Catalog.Defaults.GunSkin]
	end
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	box(g.Class, 0.34, 0.43, length, 0.35, -0.38, color)
	if finish.Look.Stripe then
		for i = 1, 3 do
			local accent = finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)) or steel
			box("Inlay", 0.346, 0.075 + (finish.Look.Pattern or 1) * 0.007, 0.045, 0.36, -0.22 - i * 0.17, accent)
		end
	end
	box("Spine", 0.36, 0.06, length * 0.8, 0.45, -0.4, cyan)
	box("Handle", 0.23, 0.65, 0.26, 0, 0, steel)
	box("Stock", 0.3, 0.32, parts.Stock == "Collapsed" and 0.35 or 0.8, 0.28, 0.45, dark)
	local nose = -0.38 - length / 2
	local tube = parts.Barrel == "Short" and 0.22 or parts.Barrel == "Long" and 1.1 or 0.58
	box("Front", 0.18, 0.18, tube, 0.35, nose - tube / 2, steel)
	if parts.Muzzle then
		box(parts.Muzzle, 0.26, 0.25, 0.24, 0.35, nose - tube, dark)
	end
	if parts.Underbarrel then
		box(parts.Underbarrel, 0.2, 0.4, 0.2, 0, nose + 0.2, dark)
	end
	box("Cell", g.Class == "LMG" and 0.52 or 0.26, 0.32 + math.sqrt(g.Magazine) * 0.065, 0.32, -0.08, -0.48, steel)
	if parts.Optic then
		box(parts.Optic, 0.24, 0.24, 0.24 + g.Zoom * 0.09, 0.68, -0.25, steel)
		box("Lens", 0.19, 0.18, 0.03, 0.68, -0.12 + g.Zoom * 0.045, cyan)
	end
end
function Models.knife(parent, hand, frame, skin, style)
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.KnifeSkin]
	local shape = (Catalog.Items[style] or Catalog.Items[Catalog.Defaults.KnifeStyle]).Look.Shape
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	piece(parent, hand, "Grip", Vector3.new(0.2, 0.2, 0.8), frame, dark)
	local widths = { 0.25, 0.17, 0.32, 0.26, 0.31, 0.13, 0.35, 0.26, 0.28, 0.33 }
	local lengths = { 1.12, 0.98, 0.61, 1.12, 0.77, 1.25, 1.07, 0.77, 1.24, 1.03 }
	local length = lengths[shape]
	local curve = shape == 3 and 0.64 or shape == 5 and 0.45 or 0
	piece(
		parent,
		hand,
		"Blade",
		Vector3.new(0.1, widths[shape], length),
		frame * CFrame.new(0, 0, -0.36 - length / 2) * CFrame.Angles(curve, 0, 0),
		color
	)
	if curve > 0 then
		piece(
			parent,
			hand,
			"Hook",
			Vector3.new(0.1, 0.23, 0.46),
			frame * CFrame.new(0, 0.27, -0.98) * CFrame.Angles(curve * 1.9, 0, 0),
			color
		)
	elseif shape == 2 then
		for _, side in { -1, 1 } do
			piece(
				parent,
				hand,
				"Split grip",
				Vector3.new(0.11, 0.15, 0.68),
				frame * CFrame.new(side * 0.13, 0, 0.03),
				steel
			)
		end
	elseif shape >= 6 then
		piece(
			parent,
			hand,
			"Inset",
			Vector3.new(0.12, 0.12, length * 0.67),
			frame * CFrame.new(0, 0.02, -0.39 - length / 2),
			steel
		)
		piece(parent, hand, "Guard", Vector3.new(0.32, 0.28, 0.12), frame * CFrame.new(0, 0, -0.39), color)
	end
	if finish.Look.Accent or (Catalog.Items[style] and Catalog.Items[style].Look.Crown) then
		local gold = Color3.fromRGB(233, 194, 104)
		piece(parent, hand, "Crown guard", Vector3.new(0.37, 0.29, 0.13), frame * CFrame.new(0, 0, -0.35), gold)
		piece(
			parent,
			hand,
			"Gilded edge",
			Vector3.new(0.11, 0.045, length * 0.79),
			frame * CFrame.new(0, -0.12, -0.39 - length * 0.49),
			gold
		)
	end
end
function Models.equip(character, weapon, g, parts, cosmetics)
	cosmetics = cosmetics or Catalog.Defaults
	if not character then
		return
	end
	local old = character:FindFirstChild("DeadshiftGear")
	if old then
		old:Destroy()
	end
	local model = Instance.new("Model")
	model.Name = "DeadshiftGear"
	for _, side in { "Left", "Right" } do
		local hand = character:FindFirstChild(side .. "Hand") or character:FindFirstChild(side .. " Arm")
		if not hand then
			continue
		end
		if weapon == "Knife" then
			Models.knife(model, hand, CFrame.identity, cosmetics.KnifeSkin, cosmetics.KnifeStyle)
		elseif weapon == "Gun" and side == "Right" then
			Models.gun(model, hand, g, parts, cosmetics.GunSkin)
		end
	end
	model.Parent = character
end
return Models
