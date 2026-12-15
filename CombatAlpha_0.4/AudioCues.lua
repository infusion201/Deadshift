-- Populate with experience-owned audio IDs after upload and permission checks.
local assets = {}
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Audio = {}
function Audio.play(cue)
	local id = assets[cue]
	if type(id) ~= "number" or id <= 0 then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. id
	sound.Volume = 0.35
	sound.Parent = SoundService
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	Debris:AddItem(sound, 8)
end
return Audio
