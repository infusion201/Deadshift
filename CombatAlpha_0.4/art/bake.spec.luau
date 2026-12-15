-- Exercise the actual Studio bake script against a minimal object tree.
local Enum = { AnimationPriority = { Action = 1 } }
local mt = {
	__newindex = function(t, k, v)
		if k == "Parent" then
			table.insert(v.children, t)
		end
		rawset(t, k, v)
	end,
}
local Instance = {}
function Instance.new(name)
	return setmetatable({
		ClassName = name,
		children = {},
		GetChildren = function(self)
			return self.children
		end,
	}, mt)
end
local modules = { BodyMotion = BodyMotion, Moves = Moves, Motion = Motion, Powers = Powers }
local game = {
	GetService = function()
		return {
			IsRunning = function()
				return false
			end,
		}
	end,
	ReplicatedStorage = {
		WaitForChild = function()
			return modules
		end,
	},
	ServerStorage = {
		FindFirstChild = function()
			return nil
		end,
		children = {},
	},
}
local function require(m)
	return m
end
-- BAKE
local seen = {}
assert(#bank.children == 51)
for _, sequence in bank.children do
	assert(not seen[sequence.Name] and #sequence.children == 7)
	seen[sequence.Name] = true
	local last = -1
	for _, key in sequence.children do
		assert(key.Time > last and key.children[1].Name == "HumanoidRootPart")
		last = key.Time
		local pelvis = key.children[1].children[1]
		assert(pelvis.Name == "LowerTorso" and #pelvis.children == 3)
		assert(#pelvis.children[1].children == 3)
	end
end
print("Passed simulated R15 bake, 51 sequences and 357 full-body frames")
