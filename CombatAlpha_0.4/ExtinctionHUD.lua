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
	local seen
	local function start()
		local deadline = root:GetAttribute("ExtinctionUntil")
		local origin = root:GetAttribute("ExtinctionOrigin")
		if deadline and origin and deadline ~= seen then
			seen = deadline
			require(script.Parent.ExtinctionCinema).play(gui, origin, deadline, reduced)
		end
	end
	root:GetAttributeChangedSignal("ExtinctionUntil"):Connect(start)
	start()
end
