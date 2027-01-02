-- Only instantiate the current exterior. Shared UV finishes and the magazine
-- group use the same rendering path for Gunsmith, first person and world gear.
local index = require(script.Parent.GateMeshIndex)
return function(parent, hand, frame, parts, tint, surface)
	local client = game:GetService("RunService"):IsClient()
	local container = if client then game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui") else game.ServerStorage
	local bank = container and container:FindFirstChild("GatehouseArt")
	if hand then
		frame *= CFrame.new(0, 0.12, -0.22)
	end
	local function draw(key)
		for _, row in index[key] do
			local name, role = row[1], row[2]
			if
				key == "Factory"
				and (parts[role] or role == "Optic" or role == "Module" or role == "Iron" and parts.Optic)
			then
				continue
			end
			local group = bank and bank:FindFirstChild(key)
			local template = group and group:FindFirstChild(name)
			local part = template and template:IsA("MeshPart") and template:Clone() or Instance.new("Part")
			part:ClearAllChildren()
			part.Name = role
			part.Material = Enum.Material.Metal
			part.Color = Color3.fromRGB(table.unpack(row[5]))
			if name == "Body_Shield" or (role == "Barrel" and (name == "Barrel_Shroud" or name:match("_00$"))) then
				part.Color = tint
				if part:IsA("MeshPart") and surface and surface:IsA("SurfaceAppearance") then
					local paint = surface:Clone()
					if paint then
						paint:ClearAllChildren()
						paint.Parent = part
						part.Color = Color3.new(1, 1, 1)
					end
				end
			end
			part.Anchored = not hand
			part.Massless = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Size = Vector3.new(table.unpack(row[4]))
			part.CFrame = (hand and hand.CFrame or CFrame.identity) * frame * CFrame.new(table.unpack(row[3]))
			if hand then
				local weld = Instance.new("WeldConstraint", part)
				weld.Part0 = hand
				weld.Part1 = part
			end
			part.Parent = parent
			if role == "Module" and name:match("_01$") then
				local start = Instance.new("Attachment", part)
				local stop = Instance.new("Attachment", part)
				stop.Position = Vector3.new(0, 0, -4)
				local beam = Instance.new("Beam")
				beam.Attachment0 = start
				beam.Attachment1 = stop
				beam.Width0 = 0.024
				beam.Width1 = 0.015
				beam.FaceCamera = true
				beam.Transparency = NumberSequence.new(0.65)
				beam.Color =
					ColorSequence.new(key == "Gate42" and Color3.fromRGB(89, 230, 153) or Color3.fromRGB(245, 94, 90))
				beam.Parent = part
				if key == "Gate43" then
					local owner = if hand
						then game.Players:GetPlayerFromCharacter(hand.Parent)
						else game.Players.LocalPlayer
					if owner then
						local function refresh()
							beam.Enabled = owner:GetAttribute("Aiming") == true
						end
						refresh()
						local connection = owner:GetAttributeChangedSignal("Aiming"):Connect(refresh)
						beam.Destroying:Once(function()
							connection:Disconnect()
						end)
					end
				end
			end
		end
	end
	draw("Factory")
	for _, key in parts do
		draw(key)
	end
	local magazine = parts.Magazine
	return {
		Right = Vector3.new(0, -0.12, 0.22),
		Left = Vector3.new(0, parts.Underbarrel and -0.03 or 0.12, -0.98),
		Magazine = Vector3.new(
			0,
			(magazine == "Gate21" or magazine == "Gate22") and -0.36 or magazine == "Gate18" and -0.16 or -0.23,
			-0.4
		),
		Sight = parts.Optic and 0.69 or 0.62,
	}
end
