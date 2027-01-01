local config = require(script.Parent.AudioConfig)
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local Audio = {}
local volumes = {}
local voices = {}
local ambient
function Audio.configure(value)
	for channel in config.Channels do
		volumes[channel] = math.clamp(value[channel] or 0.65, 0, 1)
	end
	if ambient then
		ambient.Volume = config.Assets.LobbyVent.Volume * volumes.Music
	end
end
function Audio.play(cue)
	local spec = config.Assets[config.Aliases[cue] or cue]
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
function Audio.lobby(active)
	if ambient then
		if not active then
			ambient:Destroy()
			ambient = nil
		end
		return
	end
	local spec = config.Assets.LobbyVent
	if not active or type(spec.Id) ~= "number" or spec.Id <= 0 or spec.Id % 1 ~= 0 then
		return
	end
	ambient = Instance.new("Sound")
	ambient.Looped = true
	ambient.SoundId = "rbxassetid://" .. spec.Id
	ambient.Volume = spec.Volume * (volumes.Music or 0.65)
	ambient.Parent = SoundService
	ambient:Play()
end
return Audio
