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
local function assetId(name, spec)
	local bank = game:GetService("ReplicatedStorage"):FindFirstChild("DeadshiftSounds")
	local value = bank and bank:IsA("Folder") and bank:GetAttribute("DeadshiftManaged") and bank:GetAttribute(name)
	if type(value) == "string" and value:match("^[1-9]%d*$") then
		return value
	end
	if spec and type(spec.Id) == "number" and spec.Id > 0 and spec.Id % 1 == 0 then
		return tostring(spec.Id)
	end
	return nil
end
function Audio.play(cue)
	local name = config.Aliases[cue] or cue
	local spec = config.Assets[name]
	if not spec or not config.Channels[spec.Channel] then
		return
	end
	local id = assetId(name, spec)
	if not id then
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
	sound.SoundId = "rbxassetid://" .. id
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
	local id = assetId("LobbyVent", spec)
	if not active or not id then
		return
	end
	ambient = Instance.new("Sound")
	ambient.Looped = true
	ambient.SoundId = "rbxassetid://" .. id
	ambient.Volume = spec.Volume * (volumes.Music or 0.65)
	ambient.Parent = SoundService
	ambient:Play()
end
return Audio
