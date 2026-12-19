-- Run in Studio Edit mode after installation. Produces editable, unpublished sequences.
assert(not game:GetService("RunService"):IsRunning(), "Exit Play first")
local root = game.ReplicatedStorage:WaitForChild("CombatAlpha")
local Body = require(root.BodyMotion)
local Moves = require(root.Moves)
local Motion = require(root.Motion)
local Powers = require(root.Powers)
local bank = Instance.new("Folder")
bank.Name = "DeadshiftClips"
local function bake(name, id, side, guard, start, duration, weapon)
	local seq = Instance.new("KeyframeSequence")
	seq.Name = name
	seq.Priority = Enum.AnimationPriority.Action
	seq.Parent = bank
	local source = { Pose = id, PoseStartup = start, PoseDuration = duration, MotionStart = 0 }
	function source:GetAttribute(key)
		return self[key]
	end
	for _, time in { 0, start * 0.3, start * 0.55, start * 0.8, start, start + (duration - start) * 0.4, duration } do
		local _, phase, wind, contact = Motion.sample(source, time)
		local pose = Body.pose(id, time == duration and 1 or phase, wind, contact, side, guard, weapon, 1)
		local frame = Instance.new("Keyframe")
		frame.Time = time
		frame.Name = time == start and "Contact" or "Pose"
		frame.Parent = seq
		local function add(parent, name, joint)
			local node = Instance.new("Pose")
			node.Name = name
			if pose[joint] then
				node.CFrame = CFrame.Angles(Body.radians(pose[joint]))
			end
			node.Parent = parent
			return node
		end
		local hips = add(add(frame, "HumanoidRootPart"), "LowerTorso")
		local chest = add(hips, "UpperTorso", "Waist")
		add(chest, "Head", "Neck")
		for _, s in { "Left", "Right" } do
			local arm = add(chest, s .. "UpperArm", s .. "Shoulder")
			local forearm = add(arm, s .. "LowerArm", s .. "Elbow")
			add(forearm, s .. "Hand", s .. "Wrist")
			local leg = add(hips, s .. "UpperLeg", s .. "Hip")
			local shin = add(leg, s .. "LowerLeg", s .. "Knee")
			add(shin, s .. "Foot", s .. "Ankle")
		end
	end
end
local knives = { Slash = true, Reverse = true, Cross = true, Sweep = true }
for id, m in Moves.List do
	bake(id, id, m.Side, "", m.Startup, m.Startup + m.Window + m.Recovery, knives[id] and "Knife" or "Hands")
end
for name, style in Powers.Definitions do
	for _, slot in { "Z", "X", "V" } do
		local m = style[slot]
		bake(name .. slot, name .. slot, m.Guard, "", m.Startup, m.Startup + 0.22, "Hands")
	end
end
for _, direction in { "High", "Low", "Left", "Right" } do
	bake("Guard" .. direction, "", "", direction, 0.15, 0.5, "Hands")
end
for id, duration in
	{
		Dash = 0.6,
		Downed = 1,
		Revive = 3,
		Capture = 1,
		Captive = 1,
		Trick = 0.85,
		Landing = 0.18,
		Wall = 0.5,
		Slide = 0.6,
		WallJump = 0.32,
		SlideJump = 0.34,
		Feint = 0.22,
		Reload = 1.9,
		Inspect = 0.85,
		Equip = 0.35,
	}
do
	bake(
		id,
		id,
		"",
		"",
		duration * 0.47,
		duration,
		(id == "Reload" or id == "Trick" or id == "Capture") and "Gun" or "Knife"
	)
end
assert(
	not game.ServerStorage:FindFirstChild(bank.Name),
	"Rename the previous DeadshiftClips folder to preserve it before baking"
)
bank.Parent = game.ServerStorage
print("Generated", #bank:GetChildren(), "R15 sequences in ServerStorage")
