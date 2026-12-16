return function(gui, remote, root, player, reduced)
	local input = game:GetService("UserInputService")
	local run = game:GetService("RunService")
	local button = Instance.new("TextButton", gui)
	button.Size = UDim2.fromOffset(230, 42)
	button.Position = UDim2.new(0.5, -115, 0, 64)
	button.BackgroundColor3 = Color3.fromRGB(35, 30, 44)
	button.TextColor3 = Color3.fromRGB(255, 205, 115)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 16
	local function activate()
		remote:FireServer("Extinction")
	end
	button.Activated:Connect(activate)
	input.InputBegan:Connect(function(key, used)
		if not used and not input:GetFocusedTextBox() and key.KeyCode == Enum.KeyCode.N then
			activate()
		end
	end)
	run.RenderStepped:Connect(function()
		local deadline = root:GetAttribute("ExtinctionUntil")
		local enabled = root:GetAttribute("ExtinctionEnabled")
		button.Visible = enabled == true
		local count = player:GetAttribute("Killstreak") or 0
		button.Text = deadline
				and ("EXTINCTION • " .. math.max(0, math.ceil(deadline - workspace:GetServerTimeNow())) .. "s")
			or count >= 20 and "EXTINCTION READY [N]"
			or "EXTINCTION " .. count .. " / 20"
	end)
	remote.OnClientEvent:Connect(function(kind)
		if kind ~= "ExtinctionBlast" or reduced() then
			return
		end
		local camera = workspace.CurrentCamera
		if not camera then
			return
		end
		for i = 1, 3 do
			local ring = Instance.new("Part")
			ring.Shape = Enum.PartType.Ball
			ring.Size = Vector3.one * (18 + i * 12)
			ring.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 70, 0))
			ring.Anchored = true
			ring.CanCollide = false
			ring.CanQuery = false
			ring.CanTouch = false
			ring.Material = Enum.Material.Neon
			ring.Color = Color3.fromRGB(170, 100, 235)
			ring.Transparency = 0.88
			ring.Parent = workspace
			game:GetService("TweenService")
				:Create(ring, TweenInfo.new(1.5), { Size = ring.Size * 3, Transparency = 1 })
				:Play()
			game:GetService("Debris"):AddItem(ring, 1.6)
		end
	end)
end
