-- Geometry is imported in Edit mode. Never accept asset references from remotes.
local index = require(script.Parent.MeshIndex)
local Registry = require(script.Parent.AssetRegistry)
local library = {}
local storage = game:GetService("ReplicatedStorage")
local classes = { SMG = "Wasp", AR = "Raptor", Shotgun = "Breach", LMG = "Atlas", Sniper = "Longshot", DMR = "Falcon" }
function library.id(class)
	return classes[class]
end
local styles =
	{ "Dagger", "Butterfly", "Karambit", "Tanto", "Reaper", "Phantom", "Crystal", "Kunai", "Celestial", "Obsidian" }
local function vector(row)
	return Vector3.new(table.unpack(row))
end

local function templates(label)
	local folder = storage:FindFirstChild("DeadshiftArt")
	local data = index[label]
	if not folder or not data then
		return
	end
	local kit = folder:FindFirstChild(Registry.approved(label) or "")
		or folder:FindFirstChild((data.Pivot or data.Wrist) and label:sub(1, -2) or label)
	if not kit then
		return
	end
	local found = {}
	for i, row in data.Meshes do
		local name = label .. "_" .. row[1] .. "_" .. row[2]
		local part = kit:FindFirstChild(name)
		if not part or not part:IsA("MeshPart") or not part.Archivable then
			return
		end
		found[i] = part
	end
	return found
end

-- Scale whole component groups about their common mount, never individual centres.
local function fit(role, data, parts, g)
	local x, y, z, dy, dz = 1, 1, 1, 0, 0
	local tube = ({ Short = 0.61, Long = 1.42, Heavy = 1.08, Light = 0.87 })[parts.Barrel] or 1
	if role == "Body" and g and g.Class == "LMG" then
		-- Leave the centre of the sight clear of the raised Atlas fairing.
		y = 0.81
	elseif role == "Grip" then
		x = ({ Sprint = 0.89, Quickdraw = 0.95, Precision = 1.08, Stability = 1.15 })[parts.Grip] or 1
	elseif role == "Barrel" then
		z = tube
		dz = data.BarrelStart[3] * (1 - z)
		if parts.Barrel == "Heavy" then
			x = 1.19
		end
	elseif role == "Muzzle" then
		z = ({ Brake = 1.3, Compensator = 1.6, ["Light tip"] = 0.71 })[parts.Muzzle] or 1
		dz = data.Tip[3] * (1 - z) + (data.Tip[3] - data.BarrelStart[3]) * (tube - 1)
	elseif role == "Magazine" then
		y = ({ Extended = 1.26, Fast = 0.85, Slim = 0.9 })[parts.Magazine] or 1
		dy = 0.18 * (1 - y)
	elseif role == "Stock" then
		z = ({ Collapsed = 0.43, Mobile = 0.84, ["Heavy stock"] = 1.1, ["Light stock"] = 0.91 })[parts.Stock] or 1
		dz = 0.23 * (1 - z)
	elseif role == "Underbarrel" then
		y = ({ Vertical = 2.4, Angled = 1.8, Handguard = 1.1, Tactical = 1.45 })[parts.Underbarrel] or 1
		dy = 0.21 * (1 - y)
	elseif role == "Optic" then
		if not parts.Optic then
			return
		end
		local base = ({ Sniper = 1.02, DMR = 0.694 })[g.Class] or 0.167
		z = (0.12 + 0.119 * g.Zoom) / base
		dz = data.Sight[3] * (1 - z)
	elseif role == "Module" then
		if not parts.Module then
			return
		end
		if parts.Module == "Align" then
			y = 1.22
			dy = -0.085
		end
	end
	return Vector3.new(x, y, z), Vector3.new(0, dy, dz)
end

local patterns = {
	gun1 = "Carbon",
	blade1 = "Carbon",
	gun17 = "Damascus",
	gun6 = "Crimson",
	blade3 = "Crimson",
	gun11 = "Engraved",
	blade4 = "Engraved",
	gun8 = "Iridescent",
	blade6 = "Iridescent",
	gun10 = "Obsidian",
	blade5 = "Obsidian",
	gun14 = "Galaxy",
	blade9 = "Galaxy",
	gun9 = "Frost",
	blade7 = "Frost",
	gun13 = "Molten",
	blade8 = "Molten",
}
local function draw(label, parent, hand, frame, tint, accent, parts, g, finish)
	local patternsFolder = storage:FindFirstChild("DeadshiftFinishes")
	local name = finish and (patterns[finish] or (finish:match("^sovereign") and "Sovereign"))
	local surface = name and patternsFolder and patternsFolder:FindFirstChild(name)
	local source = templates(label)
	if not source then
		return
	end
	local data = index[label]
	local groups = {}
	for i, template in source do
		local row = data.Meshes[i]
		local role, material = row[1], row[2]
		local scale, offset = fit(role, data, parts, g)
		if not scale then
			continue
		end
		local part = template:Clone()
		part:ClearAllChildren()
		part.TextureID = ""
		part.Name = role
		part.Anchored = not hand
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Massless = true
		part.Transparency = 0
		part.Size = vector(row[4]) * scale
		local color = Color3.fromHex(index.Colors[material])
		if material == "Shell" or role == "Blade" then
			color = tint or color
		end
		if
			accent
			and (
				material == "Pulse"
				or material == "Viridian"
				or material == "Rose"
				or material == "Flame"
				or material == "Orchid"
				or material == "Brass"
				or role == "Edge"
			)
		then
			color = accent
		end
		part.Material = material == "Cloth" and Enum.Material.Fabric or Enum.Material.Metal
		part.Color = color
		if surface and surface:IsA("SurfaceAppearance") and (material == "Shell" or role == "Blade") then
			local finishSurface = surface:Clone()
			if finishSurface then
				finishSurface:ClearAllChildren()
				finishSurface.Parent = part
				part.Color = Color3.new(1, 1, 1)
			end
		end
		part.CFrame = (hand and hand.CFrame or CFrame.identity) * frame * CFrame.new(vector(row[3]) * scale + offset)
		if hand then
			local weld = Instance.new("WeldConstraint")
			weld.Part0 = hand
			weld.Part1 = part
			weld.Parent = part
		end
		part.Parent = parent
		groups[role] = groups[role] or {}
		table.insert(groups[role], part)
	end
	return data, groups
end

function library.gun(parent, hand, frame, g, parts, color, accent, finish)
	if g.Model == "Gatehouse" then
		local folder = storage:FindFirstChild("DeadshiftFinishes")
		local pattern = patterns[finish] or (finish and finish:match("^sovereign") and "Sovereign")
		return require(script.Parent.GateModel)(
			parent,
			hand,
			frame,
			parts,
			color,
			pattern and folder and folder:FindFirstChild(pattern)
		)
	end
	local data = draw(classes[g.Class], parent, hand, frame, color, accent, parts, g, finish)
	if not data then
		return
	end
	local magScale, magOffset = fit("Magazine", data, parts, g)
	local gripScale, gripOffset = fit("Underbarrel", data, parts, g)
	return {
		Left = vector(data.LeftGrip) * gripScale + gripOffset,
		Right = vector(data.RightGrip),
		Sight = parts.Optic and data.Sight[2] or 0.70,
		Magazine = vector(data.MagazineGrip) * magScale + magOffset,
	}
end
function library.knife(parent, hand, frame, look, side, color, accent, finish)
	local style = look.Crown and "Sovereign" or styles[look.Shape]
	local data = draw(style .. side, parent, hand, frame, color, accent, {}, nil, finish)
	if data then
		return vector(data.Pivot)
	end
	return nil
end
function library.arm(parent, side)
	local data, groups = draw("Gauntlet" .. side, parent, nil, CFrame.identity, nil, nil, {})
	if data then
		return vector(data.Wrist), groups.Sleeve
	end
	return nil, nil
end
return library
