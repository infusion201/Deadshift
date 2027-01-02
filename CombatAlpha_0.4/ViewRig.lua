-- Local rigid gauntlets. A separate depth buffer keeps wall surfaces out of the rig.
local Models = require(script.Parent.Models)
local Library = require(script.Parent.MeshLibrary)
local standardTakes = require(script.Parent.HandlingTakes)
local crown = require(script.Parent.CrownTake)
local Motion = require(script.Parent.Motion)
local Arsenal = require(script.Parent.Arsenal)
local Catalog = require(script.Parent.Cosmetics)
local Moves = require(script.Parent.Moves)

local function group(parent, name)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = parent
	return model
end
local function block(parent, size, center, color)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.Color = color
	part.Size = size
	part.CFrame = CFrame.new(center)
	part.Parent = parent
	return part
end
local function arm(parent, side, sign)
	local glove = group(parent, side .. "Glove")
	local wrist, sleeves = Library.arm(glove, side)
	if not wrist then
		local ink = Color3.fromRGB(26, 32, 49)
		local plate = Color3.fromRGB(56, 69, 96)
		block(glove, Vector3.new(0.155, 0.315, 0.36), Vector3.new(sign * 0.16, 0, 0), plate)
		for i = 0, 3 do
			block(glove, Vector3.new(0.335, 0.108, 0.078), Vector3.new(0, -0.143, 0.138 - 0.092 * i), ink)
		end
		block(glove, Vector3.new(0.23, 0.099, 0.14), Vector3.new(0, 0.135, -0.099), ink)
		wrist = Vector3.new(0.088 * sign, 0, 0.136)
		sleeves = {
			block(glove, Vector3.new(0.376, 0.38, 1), Vector3.new(0, 0, 0.5), ink),
			block(glove, Vector3.new(0.396, 0.403, 0.09), Vector3.new(0, 0, 0.16), plate),
		}
	end
	local bars = {}
	for _, part in sleeves do
		part.Parent = parent
		table.insert(bars, { part, part.Size, part.Position.Z })
	end
	glove.WorldPivot = CFrame.identity
	return function(grip)
		glove:PivotTo(grip)
		local a = grip:PointToWorldSpace(wrist)
		local b = Vector3.new(sign * 1.01, -1.02, 0.18)
		local length = (b - a).Magnitude
		local frame = CFrame.lookAt(a, a + (a - b))
		for _, bar in bars do
			local part, size, z = table.unpack(bar)
			part.Size = Vector3.new(size.X, size.Y, size.Z * length)
			part.CFrame = frame * CFrame.new(0, 0, z * length)
		end
	end
end
local function subgroup(parent, name)
	local moving = group(parent, name .. "Motion")
	for _, part in parent:GetChildren() do
		if part.Name == name then
			part.Parent = moving
		end
	end
	moving.WorldPivot = CFrame.identity
	return moving
end
local function build(world, p, gun, kind, parts)
	local stats = Arsenal.calculate(gun, parts)
	if not stats then
		return
	end
	local rig = {
		takes = if gun == "Gatehouse" then require(script.Parent.GateTakes) else standardTakes,
		kind = kind,
		weight = stats.Weight,
		arms = {},
		knives = {},
	}
	for sign = -1, 1, 2 do
		local side = sign == 1 and "R" or "L"
		rig.arms[sign] = arm(world, side, sign)
		if kind == "Knife" then
			local model = group(world, side .. "Knife")
			local style = p:GetAttribute("Cosmetic_KnifeStyle")
			local pivot = Models.knife(model, nil, CFrame.identity, p:GetAttribute("Cosmetic_KnifeSkin"), style, side)
			local hinge = subgroup(model, "Hinge")
			model.WorldPivot = CFrame.identity
			rig.knives[sign] = { model = model, pivot = pivot, hinge = hinge }
			rig.shape = (Catalog.Items[style] or Catalog.Items[Catalog.Defaults.KnifeStyle]).Look.Shape
		end
	end
	if kind == "Gun" then
		rig.gun = group(world, "Primary")
		rig.mounts = Models.gun(rig.gun, nil, stats, parts, p:GetAttribute("Cosmetic_GunSkin"))
		rig.mag = subgroup(rig.gun, "Magazine")
		rig.gun.WorldPivot = CFrame.identity
	end
	return rig
end

local function around(point, angle)
	return CFrame.new(point) * CFrame.Angles(angle, 0, 0) * CFrame.new(-point)
end

local function draw(rig, p, now, zoom, kick, reduced, dt, fireAge)
	local id, u, wind, strike = Motion.sample(p, now)
	local amount = reduced and 0.2 or 1
	local blend = 1 - math.exp(-dt * 22)
	local function smooth(key, value)
		rig[key] = (rig[key] or 0) + (value - (rig[key] or 0)) * blend
		return rig[key]
	end
	local sprint = smooth("sprint", p:GetAttribute("Sprint") and 1 or 0)
	local slide = smooth("slide", p:GetAttribute("Sliding") and 1 or 0)
	local wall = smooth("wall", p:GetAttribute("WallSide") or 0)
	local dash = smooth("dash", Motion.dash(p, now))
	local swap = id == "Equip" and Motion.ease(u) or 1 - Motion.ease((now - rig.created) / 0.14)
	local inspect = id == "Inspect" and math.sin(math.pi * u) or 0
	local bounce = amount * sprint * math.sin(now * 14)
	local lean = amount * (wall * 0.29 - slide * 0.17)
	local base = CFrame.new(bounce * 0.046, -0.68 * swap - 0.19 * slide + 0.033 * bounce, 0.09 * slide)
		* CFrame.Angles(-swap * 0.36, 0, lean)
	if rig.gun then
		local takes = rig.takes
		local mounts = rig.mounts
		local reload = id == "Reload" and math.sin(math.pi * u) or 0
		local reach, drop = 0, 0
		if id == "Reload" then
			reach, drop = Motion.reload(u)
		end
		local pose = CFrame.new(0.52, -0.64 - sprint * 0.157 + 0.12 * reload, -1.56)
			* CFrame.Angles(-sprint * (0.17 + 0.018 * rig.weight) + 0.12 * inspect, -0.21 * sprint, 0)
		local take = CFrame.identity
		if id == "Reload" then
			take = Motion.frames(p:GetAttribute("EmptyReload") and takes.EmptyReload or takes.Reload, u)
		elseif id == "Inspect" then
			take = Motion.frames(takes.Inspect, u)
		elseif id == "Equip" then
			take = Motion.frames(takes.Holster, u)
		elseif now - rig.created < 0.14 then
			take = Motion.frames(takes.Equip, (now - rig.created) / 0.14)
		elseif sprint > 0.01 then
			take = CFrame.identity:Lerp(Motion.frames(takes.Sprint, (now / (0.51 + 0.012 * rig.weight)) % 1), sprint)
		elseif slide > 0.01 then
			take = Motion.frames(takes.Slide, 0.32):Lerp(CFrame.identity, 1 - slide)
		end
		pose *= CFrame.identity:Lerp(take, amount)
		-- Retain the authored entry arc, then settle exactly on the installed sight.
		pose *= CFrame.identity:Lerp(Motion.frames(takes.ADS, zoom), amount * math.sin(math.pi * zoom))
		local aim = CFrame.new(0, -mounts.Sight, -1.65)
		local frame = (base * pose):Lerp(aim, Motion.ease(zoom))
			* CFrame.new(0, 0, kick * 0.047 * amount)
			* CFrame.Angles(kick * 0.008 * amount, 0, 0)
		if fireAge and fireAge >= 0 and fireAge < 0.125 then
			frame *= CFrame.identity:Lerp(Motion.frames(takes.Fire, fireAge / 0.125), amount)
		end
		if (p:GetAttribute("TrickUntil") or 0) > now then
			frame = CFrame.new(0, -1.05, -0.9) * CFrame.Angles(0.5, 0, 0) * frame
		end
		if p:GetAttribute("DownedUntil") then
			frame *= CFrame.new(0, -3, 0)
		end
		-- Rack after the fresh magazine seats on an empty reload.
		if id == "Reload" and p:GetAttribute("EmptyReload") then
			local rack = math.sin(math.pi * math.clamp((u - 0.77) / 0.23, 0, 1)) ^ 2
			frame *= CFrame.new(0, -0.028 * rack, 0.095 * rack) * CFrame.Angles(0.047 * rack, 0, -0.055 * rack)
		end
		local lower = CFrame.new(-drop * 0.176, -drop * 0.49, drop * 0.18)
		rig.gun:PivotTo(frame)
		rig.mag:PivotTo(frame * lower)
		rig.arms[1](frame * CFrame.new(mounts.Right) * CFrame.Angles(math.pi / 2, 0, 0))
		local left = CFrame.new(mounts.Left)
			:Lerp(lower * CFrame.new(mounts.Magazine) * CFrame.Angles(math.pi / 2, 0, 0), reach)
		rig.arms[-1](frame * left)
		return
	end
	local guard = p:GetAttribute("Guard") or ""
	local move = Moves.List[id]
	for sign = -1, 1, 2 do
		local side = sign == 1 and "Right" or "Left"
		local knife = rig.knives[sign]
		local active = move
			and (
				move.Side == side
				or id == "Cross"
				or id == "Sweep"
				or (sign == 1 and (id == "Heavy" or id == "Uppercut"))
			)
		local hook = id == "LeftHook" or id == "RightHook"
		local rising = id == "Uppercut" and strike or 0
		local thrust = active and strike or 0
		local brace = guard ~= "" and (guard == side and 1 or 0.54) or 0
		local lift = guard == "High" and 0.26 or guard == "Low" and -0.16 or 0
		local frame = base
			* CFrame.new(
				sign * (0.61 + (hook and wind * 0.15 or 0) - 0.45 * thrust - 0.23 * brace + 0.084 * dash),
				-0.566
					+ rising * 0.49
					+ 0.11 * inspect
					+ 0.243 * brace
					+ lift
					+ 0.116 * dash
					- 0.08 * sprint
					+ sign * bounce * 0.05,
				-1.114 - 0.567 * thrust - 0.19 * dash + 0.11 * wind
			)
			* CFrame.Angles(
				0.24 + 0.33 * inspect - 0.26 * dash + wind * 0.55,
				sign * (0.24 + (hook and 0.87 or 0.54) * thrust - 0.28 * dash),
				sign * (0.18 + 0.54 * brace + 0.45 * dash)
			)
		local hand = frame
		if knife then
			local hinge = 0
			if inspect > 0 then
				local flick, flip, spin = Motion.inspect(rig.shape, sign, u, reduced)
				if p:GetAttribute("Cosmetic_KnifeInspect") == "sovereignKnifeInspect" then
					local frames = sign == 1 and crown.R or crown.L
					local offset = Motion.frames(frames, u)
					frame *= CFrame.identity:Lerp(offset, amount)
				elseif rig.shape == 2 then
					hinge = flip
					frame *= around(knife.pivot, flick)
				elseif rig.shape == 3 and not reduced then
					frame *= around(Vector3.new(0, 0, 0.448), spin)
				else
					frame *= CFrame.Angles(0.17 * inspect, 0, sign * 1.06 * inspect * amount)
				end
			end
			knife.model:PivotTo(frame)
			knife.hinge:PivotTo(frame * around(knife.pivot, hinge))
			hand = frame
			if
				rig.shape == 3
				and inspect > 0
				and not reduced
				and p:GetAttribute("Cosmetic_KnifeInspect") ~= "sovereignKnifeInspect"
			then
				-- Keep the index finger on the ring while the blade rotates.
				hand = frame
					* around(Vector3.new(0, 0, 0.448), -sign * math.pi * 2 * Motion.ease(u))
					* CFrame.new(0, 0, 0.36 * inspect)
			end
		end
		rig.arms[sign](hand)
	end
end

return function(gui, p)
	local screen = Instance.new("ScreenGui")
	screen.Name = "DeadshiftArms"
	screen.IgnoreGuiInset = true
	screen.ResetOnSpawn = false
	screen.DisplayOrder = gui.DisplayOrder - 1
	screen.Parent = gui.Parent
	local viewport = Instance.new("ViewportFrame", screen)
	viewport.Size = UDim2.fromScale(1, 1)
	viewport.BackgroundTransparency = 1
	viewport.Ambient = Color3.fromRGB(149, 158, 188)
	viewport.LightColor = Color3.fromRGB(251, 242, 228)
	viewport.LightDirection = Vector3.new(0.3, -1, -0.45)
	local camera = Instance.new("Camera", viewport)
	camera.CFrame = CFrame.identity
	camera.FieldOfView = 69
	viewport.CurrentCamera = camera
	local world = Instance.new("WorldModel", viewport)
	local rig
	local dirty = true
	local function rebuild()
		dirty = true
	end
	for _, key in { "Weapon", "Gun", "Stance", "Cosmetic_GunSkin", "Cosmetic_KnifeSkin", "Cosmetic_KnifeStyle" } do
		p:GetAttributeChangedSignal(key):Connect(rebuild)
	end
	p.PlayerGui.DescendantAdded:Connect(function(child)
		if
			p:GetAttribute("Gun") == "Gatehouse"
			and child:IsA("MeshPart")
			and child:FindFirstAncestor("GatehouseArt")
		then
			dirty = true
		end
	end)
	for _, slot in Arsenal.Slots do
		p:GetAttributeChangedSignal("Part_" .. slot):Connect(rebuild)
	end
	gui.Destroying:Connect(function()
		screen:Destroy()
	end)
	return function(visible, dt, zoom, kick, reduced, fireAge)
		screen.Enabled = visible
		if not visible then
			return
		end
		local now = workspace:GetServerTimeNow()
		if dirty then
			local gun = p:GetAttribute("Gun")
			local kind = p:GetAttribute("Stance") and "Hands" or p:GetAttribute("Weapon")
			if not gun or not kind then
				return
			end
			local parts = {}
			for _, slot in Arsenal.Slots do
				parts[slot] = p:GetAttribute("Part_" .. slot)
			end
			world:ClearAllChildren()
			rig = build(world, p, gun, kind, parts)
			if not rig then
				return
			end
			rig.created = now
			dirty = false
		end
		draw(rig, p, now, zoom, kick, reduced, dt, fireAge)
	end
end
