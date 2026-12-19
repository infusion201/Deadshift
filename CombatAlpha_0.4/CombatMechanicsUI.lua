-- Native ProximityPrompts supply PC E-hold and touch-hold revival controls.
return function(gui, remote, p)
	local UIS = game:GetService("UserInputService")
	local CAS = game:GetService("ContextActionService")
	local Run = game:GetService("RunService")
	local config = require(game.ReplicatedStorage.CombatAlpha.Config)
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
		if input == Enum.UserInputState.Begin and not UIS:GetFocusedTextBox() then
			remote:FireServer(
				p:GetAttribute("CapturedBy") and "EscapeCapture"
					or p:GetAttribute("CarryingUntil") and "ReleaseCapture"
					or "Capture"
			)
		end
		return Enum.ContextActionResult.Sink
	end
	CAS:BindAction("CaptureOrEscape", capture, true, Enum.KeyCode[config.CaptureKey or "J"])
	CAS:SetTitle("CaptureOrEscape", "Capture / Release")
	CAS:SetPosition("CaptureOrEscape", UDim2.new(1, -220, 1, -210))
	CAS:BindAction("RequestRevival", function(_, input)
		if input == Enum.UserInputState.Begin then
			remote:FireServer("RequestHelp")
		end
		return Enum.ContextActionResult.Sink
	end, true, Enum.KeyCode[config.HelpKey or "K"])
	CAS:SetTitle("RequestRevival", "Need revival")
	CAS:SetPosition("RequestRevival", UDim2.new(1, -290, 1, -270))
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
	remote.OnClientEvent:Connect(function(kind, who)
		if kind ~= "ReviveHelp" or typeof(who) ~= "Instance" or not who:IsA("Player") then
			return
		end
		local char = who.Character
		local head = char and char:FindFirstChild("Head")
		if not head then
			return
		end
		local marker = Instance.new("BillboardGui")
		marker.Adornee = head
		marker.Size = UDim2.fromOffset(160, 40)
		marker.StudsOffset = Vector3.new(0, 3, 0)
		marker.MaxDistance = 120
		marker.AlwaysOnTop = true
		marker.Parent = gui
		local text = Instance.new("TextLabel", marker)
		text.Size = UDim2.fromScale(1, 1)
		text.Text = "ALLY NEEDS REVIVAL"
		text.TextScaled = true
		text.TextColor3 = Color3.fromRGB(100, 230, 230)
		text.BackgroundTransparency = 0.4
		game:GetService("Debris"):AddItem(marker, 3)
	end)
	Run.RenderStepped:Connect(function()
		local now = workspace:GetServerTimeNow()
		local down = p:GetAttribute("DownedUntil")
		local revive = p:GetAttribute("RevivingUntil")
		local held = p:GetAttribute("CarryingUntil")
		local captured = p:GetAttribute("CapturedBy")
		local helpButton = CAS:GetButton("RequestRevival")
		if helpButton then
			helpButton.Visible = down ~= nil
		end
		local captureButton = CAS:GetButton("CaptureOrEscape")
		if captureButton then
			captureButton.Visible = not p:GetAttribute("InLobby")
				and (captured ~= nil or held ~= nil or p:GetAttribute("Weapon") == "Gun")
		end
		local trickButton = CAS:GetButton("AerialTrick")
		if trickButton then
			trickButton.Visible = not p:GetAttribute("InLobby") and not down and p:GetAttribute("Weapon") == "Gun"
		end
		label.Visible = down ~= nil or revive ~= nil or held ~= nil
		if captured then
			label.Text = "CAPTURED • press J / Escape three times to break free"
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
				string.format("CAPTURING • %.1fs • J / Release • reduced accuracy", math.max(0, held - now))
		end
		CAS:SetTitle("CaptureOrEscape", captured and "Escape" or held and "Release" or "Capture")
		local h = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
		second.Visible = p:GetAttribute("SecondChanceMode") == true and h ~= nil and h.Health <= 0
	end)
end
