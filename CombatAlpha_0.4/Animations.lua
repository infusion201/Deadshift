-- Optional experience-owned clip IDs keyed by Moves.List name, Equip or Reload.
local clips = {}
local moves = require(script.Parent.Moves)
local kicks = { Kick = true, Roundhouse = true, Spin = true, Backflip = true }
return function(players, run)
	local function watch(player)
		local track
		local function refresh()
			if track then
				track:Stop(0.08)
				track = nil
			end
			local id = clips[player:GetAttribute("Action")]
			local character = player.Character
			local animator = character and character:FindFirstChildWhichIsA("Animator", true)
			if animator and id then
				local clip = Instance.new("Animation")
				clip.AnimationId = "rbxassetid://" .. id
				track = animator:LoadAnimation(clip)
				track.Priority = Enum.AnimationPriority.Action
				track:Play(0.05)
			end
		end
		player:GetAttributeChangedSignal("Action"):Connect(refresh)
	end
	for _, player in players:GetPlayers() do
		watch(player)
	end
	players.PlayerAdded:Connect(watch)
	run.PreSimulation:Connect(function()
		for _, player in players:GetPlayers() do
			local c = player.Character
			local torso = c and (c:FindFirstChild("UpperTorso") or c:FindFirstChild("Torso"))
			if not torso then
				continue
			end
			local action = player:GetAttribute("Action") or ""
			if clips[action] then
				continue
			end
			local move = moves.List[action]
			local age = workspace:GetServerTimeNow() - (player:GetAttribute("MotionStart") or 0)
			local swing = move and math.sin(math.clamp(age / move.Startup, 0, 1) * math.pi * 0.75) or 0
			if kicks[action] then
				local thigh = c:FindFirstChild("RightUpperLeg")
				local hip = thigh and thigh:FindFirstChild("RightHip") or torso:FindFirstChild("Right Hip")
				if hip then
					local arc = action == "Roundhouse" and 0.85 or action == "Spin" and 1.25 or 0
					hip.Transform = thigh and CFrame.Angles(1.6 * swing, arc * swing, 0)
						or CFrame.Angles(0, 0, 1.6 * swing)
				end
			end
			local guard = player:GetAttribute("Guard") or ""
			local side = player:GetAttribute("AttackDirection") or ""
			for _, arm in { "Right", "Left" } do
				local limb = c:FindFirstChild(arm .. "UpperArm")
				local joint = limb and limb:FindFirstChild(arm .. "Shoulder")
					or torso:FindFirstChild(arm .. " Shoulder")
				if not joint then
					continue
				end
				local angle = player:GetAttribute("Weapon") == "Gun" and 68 or 20
				if player:GetAttribute("Aiming") then
					angle = 86
				end
				if player:GetAttribute("Sprint") then
					angle = 10
				end
				if action == "Inspect" then
					angle = 90 + math.sin(os.clock() * 6) * 20
				end
				if action == "Reload" or action == "Equip" then
					angle = 38
				end
				if guard ~= "" then
					angle = guard == "High" and 125 or guard == "Low" and 45 or arm == guard and 105 or 63
				end
				if side ~= "" then
					angle = side == arm and 115 or side == "High" and 140 or 52
				end
				if move and not kicks[action] and (side == arm or side == "High" or side == "Low") then
					angle = angle - 35 + 50 * swing
				end
				if workspace:GetServerTimeNow() - (player:GetAttribute("DashTime") or 0) < 0.18 then
					angle = -38
				end
				local sign = arm == "Left" and -1 or 1
				joint.Transform = limb and CFrame.Angles(math.rad(angle), 0, sign * 0.12)
					or CFrame.Angles(0, 0, sign * math.rad(angle))
			end
		end
	end)
end
