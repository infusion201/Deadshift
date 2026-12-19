-- Only add experience-authorized uploaded IDs after permission verification.
return {
	Assets = {}, -- [cue] = {Id=verified numeric ID, Channel='Weapons', Volume=0.5}
	Channels = { Music = true, Weapons = true, Combat = true, UI = true, Announcements = true },
	MaxVoices = 24,
}
