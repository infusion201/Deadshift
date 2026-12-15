local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Catalog = require(script.Parent.Cosmetics)
local Effects = {}
local active = 0
local forms = {
	Drift = { 8, 0.65, 0.14 },
	Puff = { 8, 0.55, 0.45 },
	Pixels = { 12, 0.65, 0.19 },
	Petals = { 10, 0.95, 0.18 },
	Bolts = { 7, 0.45, 0.12 },
	Glitch = { 10, 0.55, 0.17 },
	Reaper = { 9, 0.65, 0.17 },
	Crystal = { 10, 0.85, 0.23 },
	Vortex = { 12, 0.75, 0.17 },
	Phoenix = { 12, 0.85, 0.16 },
	Dragon = { 12, 0.95, 0.2 },
	Moon = { 9, 0.8, 0.17 },
	Wings = { 12, 0.85, 0.16 },
	Blade = { 9, 0.65, 0.16 },
	Fracture = { 12, 0.75, 0.13 },
	Nova = { 14, 0.85, 0.21 },
}
local long = { Bolts = true, Fracture = true, Blade = true, Glitch = true }
local winged = { Wings = true, Phoenix = true, Reaper = true }
local cubes = { Pixels = true, Glitch = true, Fracture = true }
local function offset(pattern, angle, index, radius)
	local x, z = math.cos(angle), math.sin(angle)
	if winged[pattern] then
		return Vector3.new(x * radius, 0.7 + math.abs(x), z * radius * 0.35)
	end
	if pattern == "Dragon" then
		return Vector3.new(x * radius, index * 0.11, z * radius)
	end
	if pattern == "Moon" then
		return Vector3.new(x * radius, 1.4 + z * radius, 0)
	end
	if pattern == "Blade" then
		return Vector3.new(x * 0.22, index * 0.24, z * 0.22)
	end
	if pattern == "Petals" then
		return Vector3.new(x * radius, 1.7 + z * 0.45, z * radius)
	end
	return Vector3.new(x * radius, 0.5 + (index % 3) * 0.28, z * radius)
end

function Effects.play(parent, position, id, reduced)
	local item = Catalog.Items[id]
	local form = item and forms[item.Look.Pattern]
	if not form or active >= 6 then
		return
	end
	active += 1
	local pattern = item.Look.Pattern
	local dash = item.Category == "Dash"
	local count = reduced and 4 or dash and 5 or form[1]
	local duration = dash and 0.28 or form[2]
	local model = Instance.new("Model")
	model.Name = "CosmeticFX"
	model.Parent = parent
	for index = 1, count do
		local angle = index / count * math.pi * 2
		local start = offset(pattern, angle, index, dash and 0.5 or 0.8)
		local finish =
			offset(pattern, angle + ((pattern == "Vortex" or pattern == "Dragon") and 1.2 or 0.15), index, 1.6)
		if pattern == "Vortex" then
			finish = -start * 0.1
		end
		if pattern == "Petals" then
			finish -= Vector3.yAxis * 1.1
		end
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Color = item.Look.Crown and index % 3 == 0 and Color3.fromRGB(66, 52, 87)
			or Color3.fromRGB(table.unpack(item.Look.Color))
		part.Material = pattern == "Puff" and Enum.Material.SmoothPlastic or Enum.Material.Neon
		part.Shape = (cubes[pattern] or long[pattern] or pattern == "Crystal" or winged[pattern])
				and Enum.PartType.Block
			or Enum.PartType.Ball
		local scale = form[3]
		part.Size = long[pattern] and Vector3.new(scale, scale * 4, scale) or Vector3.one * scale
		part.CFrame = CFrame.new(position + start) * CFrame.Angles(angle, 0, angle)
		part.Transparency = pattern == "Puff" and 0.65 or 0.36
		part.Parent = model
		TweenService:Create(part, TweenInfo.new(duration, Enum.EasingStyle.Quad), {
			Position = position + finish,
			Transparency = 1,
			Size = part.Size * (pattern == "Puff" and 2.5 or 0.4),
		}):Play()
	end
	Debris:AddItem(model, duration + 0.08)
	task.delay(duration + 0.09, function()
		active -= 1
	end)
end
return Effects
