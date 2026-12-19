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
local function add(frame, size, color, duration)
	local p = take()
	if not p then
		return
	end
	p.CFrame = frame
	p.Size = size
	p.Color = color
	live[p] = { finish = os.clock() + duration, duration = duration }
end
Run.RenderStepped:Connect(function()
	local now = os.clock()
	for p, e in live do
		if now >= e.finish then
			live[p] = nil
			p.Parent = nil
			table.insert(free, p)
		else
			p.Transparency = 0.4 + 0.6 * (1 - (e.finish - now) / e.duration)
		end
	end
end)
function Effects.shot(origin, rays, reduced, mobile)
	local cam = workspace.CurrentCamera
	if not cam or (cam.CFrame.Position - origin).Magnitude > 180 or type(rays) ~= "table" then
		return
	end
	local limit = mobile and 2 or 4
	for i = 1, math.min(limit, #rays) do
		local endpoint = rays[i].position
		local delta = endpoint - origin
		local length = math.min(180, delta.Magnitude)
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
		add(CFrame.new(origin), Vector3.one * 0.25, Color3.fromRGB(255, 210, 140), 0.04)
	end
end
return Effects
