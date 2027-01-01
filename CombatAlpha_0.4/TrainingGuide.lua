-- A local practice guide, never an authority for rewards, ranks or unlocks.
return function(gui, p, page)
	local Run = game:GetService("RunService")
	local steps = {
		{
			"Equip your primary",
			"Press 1 or tap Gun. Aim manually at a target.",
			function()
				return p:GetAttribute("Weapon") == "Gun"
			end,
		},
		{
			"Fire at a target",
			"Aim and fire. Ammo must decrease.",
			function(base)
				return (p:GetAttribute("Ammo") or 999) < base.ammo
			end,
		},
		{
			"Sprint",
			"Hold Shift or tap Sprint and move.",
			function()
				return p:GetAttribute("Sprint") == true
			end,
		},
		{
			"Slide",
			"Reach sprint speed, then Ctrl or Slide.",
			function()
				return p:GetAttribute("Sliding") == true
			end,
		},
		{
			"Slide jump",
			"Jump during a slide. Carry momentum manually.",
			function()
				return p:GetAttribute("Pose") == "SlideJump"
			end,
		},
		{
			"Equip knives",
			"Press 2 or tap Knives.",
			function()
				return p:GetAttribute("Weapon") == "Knife"
			end,
		},
		{
			"Hold and release dash",
			"Q / hold Dash: immediate burst, release to stop. 8–24 studs; 0.6s maximum.",
			function()
				return p:GetAttribute("DashStatus") == "DASHING"
			end,
		},
		{
			"Dash again without swapping",
			"Wait one second after ending; then dash again with knives.",
			function(base)
				return (p:GetAttribute("DashStart") or 0) > base.dash
			end,
		},
		{
			"Wall run",
			"Jump alongside a marked wall. Hold jump; release to wall jump.",
			function()
				return (p:GetAttribute("WallSide") or 0) ~= 0
			end,
		},
		{
			"Use a power",
			"Aim Z, X or V at a target. Each action is manual.",
			function()
				local id = p:GetAttribute("Pose") or ""
				return id:match("[ZXV]$") ~= nil
			end,
		},
		{
			"Manual martial arts",
			"C toggles stance. Use primary and secondary with movement directions.",
			function()
				return p:GetAttribute("Stance") and (p:GetAttribute("AttackDirection") or "") ~= ""
			end,
		},
		{
			"Directional guard",
			"Hold F then W/A/S/D; touch users choose a direction. Match the incoming strike.",
			function()
				return (p:GetAttribute("Guard") or "") ~= ""
			end,
		},
		{
			"Feint",
			"Begin a melee attack, then H during startup.",
			function()
				return p:GetAttribute("Pose") == "Feint"
			end,
		},
		{
			"Compare a Gunsmith build",
			"Open B / Gunsmith. Read exact ADS, movement and recoil trade-offs.",
			function()
				return page.Visible
			end,
		},
	}
	local exercises = {
		{ "Vector", "Z", "Aim at the dummy and launch it with Ascension." },
		{ "Voltage", "V", "Track the moving dummy and manually fire Thunderbolt." },
		{ "Rupture", "X", "Place Detonation on the range, then activate X again while the target is near it." },
		{ "Singularity", "V", "Lead the moving target with the delayed Collapse." },
		{ "Sever", "Z", "Line up Phantom Cut from outside melee range." },
		{ "Inferno", "V", "Land varied manual strikes, then spend heat on Solar Burst." },
		{ "Glitch", "V", "Move several studs, wait for position history, then use Rewind." },
		{ "Resonance", "X", "Land a manual strike, then Echo at the earlier impact point." },
	}
	for _, exercise in exercises do
		local power, key, hint = unpack(exercise)
		table.insert(steps, {
			power .. " practice",
			"Select " .. power .. " in Powers. " .. hint,
			function(base)
				return p:GetAttribute("PracticeCast") == power .. key
					and (p:GetAttribute("PracticeCount") or 0) > base.practice
			end,
		})
	end
	local button = Instance.new("TextButton", gui)
	button.Size = UDim2.fromOffset(150, 32)
	button.Position = UDim2.new(0, 12, 0, 190)
	button.Text = "TRAINING GUIDE"
	button.BackgroundColor3 = Color3.fromRGB(30, 34, 42)
	button.TextColor3 = Color3.new(1, 1, 1)
	local panel = Instance.new("Frame", gui)
	panel.Size = UDim2.new(0.32, 120, 0, 176)
	panel.Position = UDim2.new(0, 12, 0.34, 0)
	panel.BackgroundColor3 = Color3.fromRGB(23, 26, 33)
	panel.Visible = false
	local text = Instance.new("TextLabel", panel)
	text.Size = UDim2.new(1, -20, 1, -48)
	text.Position = UDim2.fromOffset(10, 6)
	text.TextWrapped = true
	text.TextSize = 16
	text.Font = Enum.Font.Gotham
	text.BackgroundTransparency = 1
	text.TextColor3 = Color3.new(1, 1, 1)
	local index, base = 1, {}
	local function snapshot()
		base = {
			practice = p:GetAttribute("PracticeCount") or 0,
			ammo = p:GetAttribute("Ammo") or 0,
			dash = p:GetAttribute("DashStart") or 0,
		}
	end
	local function nextStep()
		index += 1
		snapshot()
	end
	local skip = Instance.new("TextButton", panel)
	skip.Size = UDim2.fromOffset(120, 30)
	skip.Position = UDim2.new(0, 8, 1, -36)
	skip.Text = "Skip practice step"
	skip.Activated:Connect(nextStep)
	local close = Instance.new("TextButton", panel)
	close.Size = UDim2.fromOffset(80, 30)
	close.Position = UDim2.new(1, -88, 1, -36)
	close.Text = "Close"
	close.Activated:Connect(function()
		panel.Visible = false
	end)
	button.Activated:Connect(function()
		panel.Visible = not panel.Visible
		index = 1
		snapshot()
	end)
	local elapsed = 0
	Run.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.1 then
			return
		end
		elapsed = 0
		button.Visible = p:GetAttribute("InTraining") == true
		if not button.Visible then
			panel.Visible = false
		end
		if not panel.Visible then
			return
		end
		local step = steps[index]
		if not step then
			text.Text =
				"Practice complete. In team elimination, hold E/touch by a downed ally for 3 seconds to revive at 40 HP. Once per round. K requests help; J captures/releases. No rewards or gameplay unlocks are tied to this guide."
			skip.Visible = false
			return
		end
		skip.Visible = true
		text.Text = string.format("%d / %d • %s\n\n%s", index, #steps, step[1], step[2])
		if step[3](base) then
			nextStep()
		end
	end)
end
