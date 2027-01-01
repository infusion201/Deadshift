-- Approved numeric upload IDs belong in Assets, separated by rig and clip name.
local moves = require(script.Parent.Moves)
local powers = require(script.Parent.Powers)
local manifest = { Assets = { R15 = {}, R6 = {}, Viewmodel = {} }, Clips = {} }
local function clip(name, duration, contact, loop, priority)
	manifest.Clips[name] = {
		Duration = duration,
		Contact = contact,
		Loop = loop or false,
		Priority = priority or "Action",
		Rigs = { "R6", "R15", "Viewmodel" },
	}
end
for name, move in moves.List do
	clip(name, move.Startup + move.Window + move.Recovery, move.Startup)
end
for style, def in powers.Definitions do
	for _, slot in { "Z", "X", "V" } do
		clip(style .. slot, def[slot].Startup + 0.22, def[slot].Startup)
	end
end
for _, side in { "High", "Low", "Left", "Right" } do
	clip("Guard" .. side, 0.5, 0.15, true)
end
for name, duration in
	{
		Dash = 0.6,
		Slide = 0.6,
		SlideJump = 0.34,
		WallJump = 0.32,
		Landing = 0.18,
		Feint = 0.22,
		Trick = 0.85,
		Inspect = 0.85,
		Equip = 0.35,
		Holster = 0.25,
		Reload = 1.9,
		EmptyReload = 2.2,
		Fire = 0.12,
		ADS = 0.25,
		PerfectBlock = 0.15,
		GuardBreak = 0.8,
		Hit = 0.18,
		GetUp = 0.4,
		ButterflyInspect = 0.85,
		KarambitInspect = 0.85,
	}
do
	clip(name, duration, nil)
end
for name, duration in
	{ Downed = 1, Revive = 3, Capture = 1, Captive = 1, Wall = 0.5, Sprint = 0.6, HeavySprint = 0.8, Idle = 1, KnifeIdle = 1 }
do
	clip(
		name,
		duration,
		nil,
		true,
		(name == "Sprint" or name == "HeavySprint" or name == "Wall") and "Movement" or "Action"
	)
end
return manifest
