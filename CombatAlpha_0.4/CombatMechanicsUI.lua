-- Native ProximityPrompts supply PC E-hold and touch-hold revival controls.
return function(gui, remote, p)
	local UIS = game:GetService("UserInputService")
	local CAS = game:GetService("ContextActionService")
	local Run = game:GetService("RunService")
	local label = Instance.new("TextLabel")
	label.Name = "CombatInteraction"
	label.Size = UDim2.new(0.64, 0, 0, 60)
	label.Position = UDim2.new(0.18, 0, 0.72, 0)
	label.BackgroundColor3 = Color3.fromRGB(20, 24, 31)
	label.BackgroundTransparency = 0.15
	label.TextColor3 = Color3.fromRGB(110, 225, 235)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 16
	label.TextWrapped = true
	label.Parent = gui
	local function capture(_, input)
		if input == Enum.UserInputState.Begin then
			remote:FireServer(
				p:GetAttribute("CapturedBy") and "EscapeCapture"
					or p:GetAttribute("CarryingUntil") and "ReleaseCapture"
					or "Capture"
			)
		end
		return Enum.ContextActionResult.Sink
	end
	CAS:BindAction("CaptureOrEscape", capture, true, Enum.KeyCode.B)
	CAS:SetTitle("CaptureOrEscape", "Capture / Release")
	CAS:SetPosition("CaptureOrEscape", UDim2.new(1, -220, 1, -210))
	local function trick()
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		if
			h
			and h.FloorMaterial == Enum.Material.Air
			and not UIS:IsKeyDown(Enum.KeyCode.F)
			and (not p:GetAttribute("Guard") or p:GetAttribute("Guard") == "")
		then
			remote:FireServer("TrickShot")
		end
	end
	UIS.InputBegan:Connect(function(input, processed)
		if not processed and not UIS:GetFocusedTextBox() and input.KeyCode == Enum.KeyCode.S then
			trick()
		end
	end)
	CAS:BindAction("AerialTrick", function(_, input)
		if input == Enum.UserInputState.Begin then
			trick()
		end
		return Enum.ContextActionResult.Sink
	end, true)
	CAS:SetTitle("AerialTrick", "Aerial pose")
	CAS:SetPosition("AerialTrick", UDim2.new(1, -290, 1, -150))
	local second = Instance.new("TextButton")
	second.Name = "SecondChance"
	second.Size = UDim2.new(0.6, 0, 0, 46)
	second.Position = UDim2.new(0.2, 0, 0.81, 0)
	second.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
	second.TextColor3 = Color3.new(1, 1, 1)
	second.Text = "Second Chance • proposed 15 Robux • payments unavailable"
	second.TextWrapped = true
	second.Parent = gui
	second.Activated:Connect(function()
		remote:FireServer("SecondChance")
	end)
	Run.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local down = p:GetAttribute("DownedUntil")
		local revive = p:GetAttribute("RevivingUntil")
		local held = p:GetAttribute("CarryingUntil")
		local captured = p:GetAttribute("CapturedBy")
		label.Visible = down ~= nil or revive ~= nil or held ~= nil
		if captured then
			label.Text = "CAPTURED • press B / Escape three times to break free"
		elseif down then
			label.Text = string.format(
				"DOWNED • %.1fs • ally hold E to revive%s",
				math.max(0, down - now),
				p:GetAttribute("RevivedThisRound") and " • revival already used" or ""
			)
		elseif revive then
			label.Text = string.format(
				"REVIVING • %d%% • hold E / touch",
				math.clamp((3 - (revive - now)) / 3 * 100, 0, 100)
			)
		elseif held then
			label.Text =
				string.format("CAPTURING • %.1fs • B / Release • reduced accuracy", math.max(0, held - now))
		end
		CAS:SetTitle("CaptureOrEscape", captured and "Escape" or held and "Release" or "Capture")
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		second.Visible = p:GetAttribute("SecondChanceMode") == true and h ~= nil and h.Health <= 0
	end)
end
