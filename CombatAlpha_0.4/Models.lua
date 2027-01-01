local Models = {}
local MeshLibrary = require(script.Parent.MeshLibrary)

local function grip(hand)
	if not hand then
		return CFrame.identity
	end
	local r6 = string.find(hand.Name, " Arm")
	return CFrame.new(0, r6 and -hand.Size.Y * 0.39 or 0, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
end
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
	local frame = grip(hand)
	local length = 1.2 + g.Weight * 0.16
	local function box(name, w, h, l, y, z, color)
		piece(parent, hand, name, Vector3.new(w, h, l), frame * CFrame.new(0, y, z), color)
	end
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.GunSkin]
	if finish.Look.Weapon and MeshLibrary.id(g.Class) ~= finish.Look.Weapon then
		finish = Catalog.Items[Catalog.Defaults.GunSkin]
	end
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	local anchors = MeshLibrary.gun(
		parent,
		hand,
		frame,
		g,
		parts,
		color,
		finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)),
		finish.Id
	)
	if anchors then
		return anchors
	end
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
	box("Magazine", g.Class == "LMG" and 0.52 or 0.26, 0.32 + math.sqrt(g.Magazine) * 0.065, 0.32, -0.08, -0.48, steel)
	if parts.Optic then
		box(parts.Optic, 0.24, 0.085, 0.24 + g.Zoom * 0.09, 0.61, -0.25, steel)
		for _, sign in { -1, 1 } do
			piece(
				parent,
				hand,
				"Rim",
				Vector3.new(0.034, 0.252, 0.15),
				frame * CFrame.new(sign * 0.118, 0.728, -0.25),
				steel
			)
		end
		box("Lens", 0.19, 0.025, 0.03, 0.85, -0.25, cyan)
	end
	return {
		Left = Vector3.new(0, parts.Underbarrel and 0.04 or 0.17, nose + 0.2),
		Right = Vector3.zero,
		Sight = parts.Optic and 0.75 or 0.62,
		Magazine = Vector3.new(0, -0.18, -0.48),
	}
end
function Models.knife(parent, hand, frame, skin, style, side)
	side = side or ((hand and hand.Name:find("Left") or frame.X < 0) and "L" or "R")
	frame = grip(hand) * frame
	local finish = Catalog.Items[skin] or Catalog.Items[Catalog.Defaults.KnifeSkin]
	local look = (Catalog.Items[style] or Catalog.Items[Catalog.Defaults.KnifeStyle]).Look
	local shape = look.Shape
	local color = Color3.fromRGB(table.unpack(finish.Look.Color))
	local pivot = MeshLibrary.knife(
		parent,
		hand,
		frame,
		look,
		side,
		color,
		finish.Look.Accent and Color3.fromRGB(table.unpack(finish.Look.Accent)),
		finish.Id
	)
	if pivot then
		return pivot
	end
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
				side == 1 and "Hinge" or "Split grip",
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
	return Vector3.new(0, 0, -0.34)
end
-- Articulate each rigid cluster with a single cosmetic motor. All decorative
-- pieces stay massless and outside collision and combat queries.
local function articulate(model, hand, prefix, shape)
	local roots = {}
	for _, part in model:GetChildren() do
		if not part:IsA("BasePart") then
			continue
		end
		local weld = part:FindFirstChildOfClass("WeldConstraint")
		if not weld or weld.Part0 ~= hand then
			continue
		end
		local key = (part.Name == "Hinge" or part.Name == "Magazine") and part.Name or "Main"
		if roots[key] then
			weld.Part0 = roots[key]
		else
			weld:Destroy()
			roots[key] = part
		end
	end
	local origin = hand.CFrame * grip(hand)
	for key, part in roots do
		local motor = Instance.new("Motor6D")
		motor.Name = prefix .. key
		local base = key == "Main" and hand or roots.Main
		motor.C0 = base.CFrame:ToObjectSpace(origin)
		motor.C1 = part.CFrame:ToObjectSpace(origin)
		motor.Part0 = base
		motor.Part1 = part
		motor.Parent = model
	end
	if shape then
		model:SetAttribute("Shape", shape)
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
			local pivot = Models.knife(model, hand, CFrame.identity, cosmetics.KnifeSkin, cosmetics.KnifeStyle)
			model:SetAttribute("Pivot", pivot)
			local style = Catalog.Items[cosmetics.KnifeStyle] or Catalog.Items[Catalog.Defaults.KnifeStyle]
			articulate(model, hand, side, style.Look.Shape)
		elseif weapon == "Gun" and side == "Right" then
			Models.gun(model, hand, g, parts, cosmetics.GunSkin)
			articulate(model, hand, side, nil)
		end
	end
	model.Parent = character
end
return Models
