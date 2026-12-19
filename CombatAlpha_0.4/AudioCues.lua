local config = require(script.Parent.AudioConfig)
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Audio = {}
local volumes = {}
local voices = {}
function Audio.configure(value)
	for channel in config.Channels do
		volumes[channel] = math.clamp(value[channel] or 0.65, 0, 1)
	end
end
function Audio.play(cue)
	local spec = config.Assets[cue]
	if
		type(spec) ~= "table"
		or type(spec.Id) ~= "number"
		or spec.Id <= 0
		or spec.Id % 1 ~= 0
		or not config.Channels[spec.Channel]
	then
		return
	end
	for i = #voices, 1, -1 do
		if not voices[i].Parent then
			table.remove(voices, i)
		end
	end
	if #voices >= config.MaxVoices then
		return
	end
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. spec.Id
	sound.Volume = math.clamp(spec.Volume or 0.5, 0, 1) * (volumes[spec.Channel] or 0.65)
	sound.Parent = SoundService
	table.insert(voices, sound)
	sound.Ended:Once(function()
		sound:Destroy()
	end)
	sound:Play()
	Debris:AddItem(sound, 8)
end
return Audio
