local Models = {}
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
function Models.gun(parent, hand, g, parts)
	local length = 1.2 + g.Weight * 0.16
	local function box(name, w, h, l, y, z, color)
		piece(parent, hand, name, Vector3.new(w, h, l), CFrame.new(0, y, z), color)
	end
	box(g.Class, 0.34, 0.43, length, 0.35, -0.38, dark)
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
function Models.equip(character, weapon, g, parts)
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
			piece(model, hand, "Hilt", Vector3.new(0.2, 0.2, 0.8), CFrame.identity, dark)
			piece(model, hand, "Fin", Vector3.new(0.1, 0.25, 1.15), CFrame.new(0, 0, -0.94), steel)
			piece(model, hand, "Edge", Vector3.new(0.12, 0.06, 1.25), CFrame.new(0, -0.12, -0.98), cyan)
		elseif weapon == "Gun" and side == "Right" then
			Models.gun(model, hand, g, parts)
		end
	end
	model.Parent = character
end
return Models
