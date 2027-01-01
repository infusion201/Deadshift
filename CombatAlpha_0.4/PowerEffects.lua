-- Thin local silhouettes preserve sightlines. Warning markers always render.
local Tween = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local Powers = require(script.Parent.Powers)
local active = 0
local shapes = {
	Vector = { 3, Vector3.new(0.11, 0.12, 1.6) },
	Voltage = { 4, Vector3.new(0.08, 0.08, 1.2) },
	Rupture = { 5, Vector3.new(0.23, 0.48, 0.25) },
	Singularity = { 7, Vector3.new(0.12, 0.14, 0.76) },
	Sever = { 2, Vector3.new(0.075, 0.14, 2.6) },
	Inferno = { 5, Vector3.new(0.17, 0.85, 0.2) },
	Glitch = { 4, Vector3.new(0.66, 0.13, 0.24) },
	Resonance = { 8, Vector3.new(0.08, 0.1, 0.74) },
}
local function mark(frame, size, color, form)
	local p = Instance.new("Part")
	p.Name = "PowerTrace"
	p.Shape = form
	p.Size = size
	p.CFrame = frame
	p.Color = color
	p.Anchored = true
	p.CanTouch = false
	p.CanQuery = false
	p.CanCollide = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Transparency = 0.55
	p.Parent = workspace
	return p
end
return function(origin, event, low, reduced)
	local camera = workspace.CurrentCamera
	local style = event.Power
	local shape = shapes[style]
	if not camera or not shape or (camera.CFrame.Position - origin).Magnitude > 210 then
		return
	end
	local color = Color3.fromRGB(table.unpack(Powers.Definitions[style].Color))
	local duration = math.clamp(event.Duration, 0.08, 6)
	if event.Shape == "Warning" then
		local radius = event.Radius or 7
		local marker = mark(
			CFrame.new(origin) * CFrame.Angles(0, 0, math.pi / 2),
			Vector3.new(0.07, radius * 2, radius * 2),
			color,
			Enum.PartType.Cylinder
		)
		marker.Transparency = 0.8
		Debris:AddItem(marker, duration)
		return
	end
	local count = (low or reduced) and 2 or shape[1]
	if active + count > 48 then
		return
	end
	active += count
	local direction = event.Direction or Vector3.zAxis
	local up = math.abs(direction.Y) > 0.98 and Vector3.xAxis or Vector3.yAxis
	local basis = CFrame.lookAt(origin, origin + direction, up)
	for i = 1, count do
		local angle = (i - 1) * 2 * math.pi / count
		local x, y = math.cos(angle), math.sin(angle)
		local start, finish
		if style == "Vector" then
			start = CFrame.new(x * 0.45, y * 0.45, 0.8)
			finish = CFrame.new(x * 0.65, y * 0.65, -1.6)
		elseif style == "Voltage" then
			start = CFrame.new((i % 2 - 0.5) * 0.44, 0, -i * 0.65) * CFrame.Angles(0, (i % 2 - 0.5) * 0.8, 0)
			finish = start * CFrame.new(0, 0, -0.45)
		elseif style == "Sever" then
			start = CFrame.Angles(0, 0, angle) * CFrame.Angles(0.9, 0, 0)
			finish = start * CFrame.new(0, 0.5, -0.8)
		elseif style == "Glitch" then
			start = CFrame.new(x * 0.6, y * 0.65, 0)
			finish = start * CFrame.new(x * 0.55, 0.18, -0.7)
		elseif style == "Inferno" or style == "Rupture" then
			start = CFrame.new(x * 0.4, 0, y * 0.4) * CFrame.Angles(x * 0.4, 0, y * 0.4)
			finish = start * CFrame.new(x * 0.9, style == "Inferno" and 1.6 or 0.5, y * 0.9)
		else
			local inward = style == "Singularity"
			local r = inward and 1.7 or 0.65
			start = CFrame.new(x * r, y * r, 0) * CFrame.Angles(0, math.pi / 2, angle)
			r = inward and 0.45 or 1.7
			finish = CFrame.new(x * r, y * r, -0.3) * start.Rotation
		end
		local p = mark(basis * start, shape[2], color, Enum.PartType.Block)
		Tween:Create(p, TweenInfo.new(duration, Enum.EasingStyle.Quad), {
			CFrame = reduced and p.CFrame or basis * finish,
			Transparency = 1,
		}):Play()
		Debris:AddItem(p, duration)
	end
	task.delay(duration, function()
		active -= count
	end)
end
