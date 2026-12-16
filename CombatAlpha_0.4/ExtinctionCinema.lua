-- All geometry is local and cosmetic. Absolute server time drives every phase.
local Cinema = {}
Cinema.SoundId = "" -- Configure an experience-authorized deep explosion asset.
function Cinema.play(gui, origin, deadline, reduced)
	local Run = game:GetService("RunService")
	local folder = Instance.new("Folder", workspace)
	folder.Name = "ExtinctionCinema"
	local low = game:GetService("UserInputService").TouchEnabled or reduced()
	local objects = {}
	local function part(shape, color)
		local p = Instance.new("Part")
		p.Shape = shape
		p.Color = color
		p.Material = Enum.Material.Neon
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Parent = folder
		return p
	end
	local violet = Color3.fromRGB(143, 83, 255)
	local cyan = Color3.fromRGB(71, 223, 255)
	local core = part(Enum.PartType.Ball, cyan)
	local shell = part(Enum.PartType.Ball, violet)
	local a = Instance.new("Attachment", core)
	a.Position = Vector3.new(-1, 0, 0)
	local b = Instance.new("Attachment", core)
	b.Position = Vector3.new(1, 0, 0)
	local trail = Instance.new("Trail", core)
	trail.Attachment0 = a
	trail.Attachment1 = b
	trail.Lifetime = 0.6
	trail.Color = ColorSequence.new(cyan, violet)
	trail.Transparency = NumberSequence.new(0.3, 1)
	local lamp = Instance.new("PointLight", core)
	lamp.Color = cyan
	lamp.Range = 60
	lamp.Brightness = 0
	local tint = Instance.new("ColorCorrectionEffect", game:GetService("Lighting"))
	tint.Name = "ExtinctionAtmosphere"
	local title = Instance.new("TextLabel", gui)
	title.Size = UDim2.fromScale(1, 0.15)
	title.Position = UDim2.fromScale(0, 0.38)
	title.BackgroundTransparency = 1
	title.Text = "EXTINCTION"
	title.Font = Enum.Font.GothamBlack
	title.TextScaled = true
	title.TextColor3 = cyan
	title.TextTransparency = 1
	local segments = low and 12 or 24
	for ring = 1, 3 do
		for segment = 1, segments do
			table.insert(objects, { part(Enum.PartType.Block, ring == 2 and violet or cyan), ring, segment })
		end
	end
	local sparks = {}
	for i = 1, (low and 8 or 24) do
		sparks[i] = part(Enum.PartType.Ball, cyan)
	end
	local high = origin + Vector3.new(0, 100, 0)
	local played = false
	local connection
	connection = Run.RenderStepped:Connect(function()
		local t = workspace:GetServerTimeNow() - (deadline - 5)
		if t > 7.5 or not gui.Parent then
			connection:Disconnect()
			folder:Destroy()
			tint:Destroy()
			title:Destroy()
			return
		end
		t = math.max(t, 0)
		local position = origin:Lerp(high, math.clamp(t / 1.8, 0, 1))
		local size = t < 1.8 and 3
			or t < 4.4 and 8 + (t - 1.8) * 9 + math.sin(t * 4) * 1.2
			or t < 5 and 31 * (1 - (t - 4.4) / 0.6) + 2
			or 4 + (t - 5) * 110
		core.Position = position
		core.Size = Vector3.one * math.max(1, size)
		core.Transparency = t >= 5 and math.clamp(0.65 + (t - 5) * 0.14, 0.65, 1) or 0.25
		shell.Position = position
		shell.Size = core.Size * 1.2
		shell.Transparency = 0.86
		trail.Enabled = t < 1.8
		lamp.Brightness = reduced() and 0 or math.min(1.5, t * 0.25)
		local envelope = math.clamp(t / 4, 0, 1) * math.clamp((7.5 - t) / 2.5, 0, 1)
		tint.TintColor = Color3.new(1, 1 - envelope * 0.06, 1)
		tint.Contrast = reduced() and 0 or envelope * 0.045
		title.TextTransparency = t >= 5 and math.clamp((t - 5) / 2.5, 0, 1) or 1
		for _, row in objects do
			local p, index, segment = table.unpack(row)
			local radius = t < 5 and (size * 0.7 + index * 3) or math.max(1, (t - 5) * 90 - index * 9)
			local angle = segment / segments * math.pi * 2 + t * 0.12
			local tilt = CFrame.Angles(index * 0.6, 0, index * 0.35)
			local point = tilt:PointToWorldSpace(Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius))
			p.Size = Vector3.new(0.35, 0.35, math.max(0.4, radius * math.pi * 2 / segments))
			p.CFrame = CFrame.new(high)
				* tilt
				* CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
				* CFrame.Angles(0, -angle, 0)
			p.Transparency = t >= 5 and math.clamp(0.5 + (t - 5) * 0.2, 0.5, 1) or 0.6
		end
		for i, p in sparks do
			local angle = i * 2.399 + t * 0.4
			local radius = t < 5 and 25 or 25 + (t - 5) * 35
			p.Position = high + Vector3.new(
				math.cos(angle) * radius,
				math.sin(i * 3 + t) * radius * 0.6,
				math.sin(angle) * radius
			)
			p.Size = Vector3.one * (low and 0.6 or 1)
			p.Transparency = math.clamp(0.35 + math.max(0, t - 5) * 0.26, 0, 1)
		end
		if t >= 5 and not played then
			played = true
			if Cinema.SoundId ~= "" then
				local sound = Instance.new("Sound", folder)
				sound.SoundId = Cinema.SoundId
				sound.Volume = 0.5
				sound:Play()
			end
		end
	end)
end
return Cinema
