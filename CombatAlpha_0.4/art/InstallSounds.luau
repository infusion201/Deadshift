-- Edit-mode Command Bar. Select reviewed Sound objects named for WAV stems.
assert(not game:GetService("RunService"):IsRunning(), "Stop Play before installing sounds")
local storage = game:GetService("ReplicatedStorage")
local cues = require(storage:WaitForChild("CombatAlpha"):WaitForChild("AudioConfig")).Assets
local old = storage:FindFirstChild("DeadshiftSounds")
assert(not old or old:IsA("Folder") and old:GetAttribute("DeadshiftManaged"), "Unrelated DeadshiftSounds exists")
local requests = {}
for _, sound in game:GetService("Selection"):Get() do
	assert(sound:IsA("Sound") and cues[sound.Name], "Select Sound objects with exact cue names")
	assert(not requests[sound.Name], "Repeated cue " .. sound.Name)
	local id = sound.SoundId:match("^rbxassetid://([1-9]%d*)$")
	assert(id, "Set an approved uploaded audio ID on " .. sound.Name)
	requests[sound.Name] = id
end
assert(next(requests), "Select at least one Sound")
local folder = old or Instance.new("Folder")
folder.Name = "DeadshiftSounds"
folder:SetAttribute("DeadshiftManaged", true)
for name, id in requests do
	folder:SetAttribute(name, id)
end
folder.Parent = storage
print("Installed reviewed DEADSHIFT cue references. Start a fresh playtest.")
