-- Cosmetic-only local pool. No hitboxes, touches, damage or physics ownership.
local Effects = {}
local Run = game:GetService("RunService")
local free, live = {}, {}
local allocated = 0
local cap = 96
local function take()
	local part = table.remove(free)
	if not part then
		if allocated >= cap then
			return
		end
		allocated += 1
		part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
	end
	part.Parent = workspace
	part.Transparency = 0.35
	return part
end
local function add(frame, size, color, duration, velocity)
	local p = take()
	if not p then
		return
	end
	p.CFrame = frame
	p.Size = size
	p.Color = color
	live[p] = { finish = os.clock() + duration, duration = duration, velocity = velocity, start = frame }
end
Run.RenderStepped:Connect(function()
	local now = os.clock()
	for p, e in live do
		if now >= e.finish then
			live[p] = nil
			p.Parent = nil
			table.insert(free, p)
		else
			if e.velocity then
				local age = now - (e.finish - e.duration)
				p.CFrame = (e.start + e.velocity * age + Vector3.new(0, -18 * age * age, 0))
					* CFrame.Angles(0, age * 14, age * 9)
			end
			p.Transparency = 0.4 + 0.6 * (1 - (e.finish - now) / e.duration)
		end
	end
end)
function Effects.shot(origin, rays, reduced, mobile)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - origin).Magnitude > 180 or type(rays) ~= "table" or not rays[1] then
		return
	end
	local limit = mobile and 2 or 4
	for i = 1, math.min(limit, #rays) do
		local endpoint = rays[i].position
		local delta = endpoint - origin
		local length = math.min(180 * math.clamp(1 - ((rays[1].conceal or 20) - 20) / 100, 0.35, 1.2), delta.Magnitude)
		if length > 0.01 then
			local finish = origin + delta.Unit * length
			add(
				CFrame.lookAt((origin + finish) / 2, finish),
				Vector3.new(0.035, 0.035, length),
				Color3.fromRGB(220, 190, 125),
				reduced and 0.035 or 0.065
			)
		end
		if rays[i].hit and not reduced and (endpoint - cam.CFrame.Position).Magnitude < 100 then
			add(CFrame.new(endpoint), Vector3.one * 0.16, Color3.fromRGB(220, 225, 230), 0.11)
		end
	end
	if not reduced then
		if not mobile and rays[1] and (cam.CFrame.Position - origin).Magnitude < 24 then
			local axis = rays[1].position - origin
			if axis.Magnitude > 0.1 and math.abs(axis.Unit.Y) < 0.98 then
				local ejection = CFrame.lookAt(origin, origin + axis)
				add(
					ejection * CFrame.new(0.24, -0.08, 0.38),
					Vector3.new(0.055, 0.055, 0.13),
					Color3.fromRGB(191, 153, 88),
					0.25,
					ejection.RightVector * 5 + Vector3.yAxis * 3
				)
			end
		end
		add(CFrame.new(origin), Vector3.one * 0.25 * (rays[1].flash or 1), Color3.fromRGB(255, 210, 140), 0.04)
	end
end
return Effects
