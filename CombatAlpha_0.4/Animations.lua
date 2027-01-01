-- Optional published overrides keyed by rig, then motion ID. No asset IDs shipped.
local manifest = require(script.Parent.AnimationManifest)
local clips = manifest.Assets
local Moves = require(script.Parent.Moves)
local Body = require(script.Parent.BodyMotion)
local Motion = require(script.Parent.Motion)
local function bind(c)
	local joints = {}
	local r15 = c:FindFirstChild("UpperTorso") ~= nil
	for _, joint in c:GetDescendants() do
		if joint:IsA("Motor6D") then
			joints[(joint.Name:gsub(" ", ""))] = joint
		end
	end
	return { character = c, joints = joints, r15 = r15, previous = {} }
end
local function apply(rig, pose)
	-- Restore channels released by the previous pose, including hips after kicks.
	-- Avoid erasing a fresh transform written by the avatar's Animator.
	for joint, last in rig.previous do
		if joint.Transform == last then
			joint.Transform = CFrame.identity
		end
	end
	table.clear(rig.previous)
	for key, angles in pose do
		local joint = rig.joints[key]
		if not joint then
			continue
		end
		local target = CFrame.Angles(Body.radians(angles))
		if not rig.r15 then
			local axis = joint.C0.Rotation
			target = axis:Inverse() * target * axis
		end
		joint.Transform = target
		rig.previous[joint] = joint.Transform
	end
end
local function rotate(point, angle)
	return CFrame.new(point) * CFrame.Angles(angle, 0, 0) * CFrame.new(-point)
end
local function gearPose(rig, id, u, reduced)
	if id ~= "Inspect" and id ~= "Reload" and not rig.articulated then
		return
	end
	local gear = rig.character:FindFirstChild("DeadshiftGear")
	if not gear then
		return
	end
	rig.articulated = id == "Inspect" or id == "Reload"
	local mag = gear:FindFirstChild("RightMagazine")
	if mag then
		local _, lower = Motion.reload(id == "Reload" and u or 0)
		mag.Transform = CFrame.new(-0.176 * lower, -0.49 * lower, 0.18 * lower)
	end
	local shape = gear:GetAttribute("Shape")
	if not shape then
		return
	end
	for sign = -1, 1, 2 do
		local prefix = sign == 1 and "Right" or "Left"
		local main = gear:FindFirstChild(prefix .. "Main")
		local hinge = gear:FindFirstChild(prefix .. "Hinge")
		local pivot = gear:GetAttribute("Pivot") or Vector3.zero
		local flick, flip, spin = Motion.inspect(shape, sign, id == "Inspect" and u or 0, reduced)
		if main then
			main.Transform = rotate(pivot, flick) * rotate(Vector3.new(0, 0, 0.448), spin)
		end
		if hinge then
			hinge.Transform = rotate(pivot, flip)
		end
	end
end
return function(players, run, reducedMotion)
	local rigs = {}
	players.PlayerRemoving:Connect(function(p)
		rigs[p] = nil
	end)
	run.PreSimulation:Connect(function()
		local now = workspace:GetServerTimeNow()
		for _, p in players:GetPlayers() do
			local c = p.Character
			if not c or not c.Parent then
				rigs[p] = nil
				continue
			end
			local rig = rigs[p]
			if not rig or rig.character ~= c or not rig.joints.RightShoulder or not rig.joints.RightShoulder.Parent then
				rig = bind(c)
				rigs[p] = rig
			end
			local id, u, wind, hit = Motion.sample(p, now)
			gearPose(rig, id, u, reducedMotion())
			local wall = p:GetAttribute("WallSide") or 0
			local dash = Motion.dash(p, now)
			if dash > 0 and id == "" then
				id, hit = "Dash", dash
			elseif id == "" and p:GetAttribute("Sliding") then
				id, hit = "Slide", 1
			elseif id == "" and wall ~= 0 then
				id, hit, u = "Wall", 1, (now * 2) % 1
			end
			if p:GetAttribute("CapturedBy") then
				id, hit = "Captive", 1
			elseif p:GetAttribute("DownedUntil") then
				id, hit, u = "Downed", 1, (now * 1.4) % 1
			elseif p:GetAttribute("RevivingUntil") then
				id, hit = "Revive", 1
			elseif p:GetAttribute("CarryingUntil") then
				id, hit = "Capture", 1
			elseif (p:GetAttribute("TrickUntil") or 0) > now then
				id, hit = "Trick", 1
			end
			local hum = c:FindFirstChildOfClass("Humanoid")
			local air = hum and hum.FloorMaterial == Enum.Material.Air
			if rig.wasAir and not air then
				rig.landed = now
			end
			rig.wasAir = air
			if id == "" and rig.landed and now - rig.landed < 0.18 then
				id, hit = "Landing", 1 - (now - rig.landed) / 0.18
			end
			local guard = p:GetAttribute("Guard") or ""
			local clipId = id
			if id == "" and guard ~= "" then
				clipId = "Guard" .. guard
			end
			local override = clips[rig.r15 and "R15" or "R6"][clipId]
			local stamp = p:GetAttribute("MotionStart")
			if clipId ~= rig.id or (id ~= "" and stamp ~= rig.stamp) then
				rig.id, rig.stamp = clipId, stamp
				if rig.track then
					rig.track:Stop(0.06)
					rig.track = nil
				end
				local animator = c:FindFirstChildWhichIsA("Animator", true)
				if override and animator then
					local clip = Instance.new("Animation")
					clip.AnimationId = "rbxassetid://" .. override
					local track = animator:LoadAnimation(clip)
					local definition = manifest.Clips[clipId]
					track.Priority = Enum.AnimationPriority[definition and definition.Priority or "Action"]
					track.Looped = definition and definition.Loop or false
					track:Play(0.05)
					rig.track = track
					clip:Destroy()
				end
			end
			if rig.track and rig.track.IsPlaying then
				apply(rig, {})
				continue
			end
			local weapon = p:GetAttribute("Stance") and "Hands" or p:GetAttribute("Weapon")
			if not weapon or p:GetAttribute("InLobby") then
				apply(rig, {})
				continue
			end
			local move = Moves.List[id]
			local pose = Body.pose(id, u, wind, hit, move and move.Side or "", guard, weapon, wall)
			if id == "" and guard == "" then
				for _, arm in { "Left", "Right" } do
					local angles = pose[arm .. "Shoulder"]
					if p:GetAttribute("Aiming") then
						angles[1] += 9
					end
					if p:GetAttribute("Sprint") then
						angles[1] -= 23
					end
				end
			end
			apply(rig, pose)
		end
	end)
end
