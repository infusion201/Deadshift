local Config = {
	FeintKey = "H",
	CaptureKey = "J",
	HelpKey = "K",
	CaptureEnabled = true, -- casual only; requires Studio balancing
	SecondChance = { Enabled = false, StudioPreview = false, ProductId = 0, ProposedRobux = 15 },
	Mode = "Lobby", -- Lobby, Duel, Duos, TeamElimination, Training
	Modes = {
		CasualSecondChance = {
			PerTeam = 4,
			Map = "Industrial District",
			Wins = 5,
			RoundSeconds = 60,
			SecondChance = true,
		},
		BombDefusal = { PerTeam = 4, Map = "Bunker", Wins = 5, RoundSeconds = 90, Bomb = true },
		PayloadEscort = { PerTeam = 4, Map = "Dead City", RoundSeconds = 300, Payload = true },
		TeamDeathmatch = { PerTeam = 4, Map = "Industrial District", Target = 40, RoundSeconds = 360 },
		KillConfirmed = { PerTeam = 4, Map = "Industrial District", Target = 30, RoundSeconds = 360, Tags = true },
		FreeForAll = { PerTeam = 4, Map = "Industrial District", Target = 30, RoundSeconds = 360, Solo = true },
		Training = { Training = true, Map = "Warehouse" },
		Duel = { PerTeam = 1, Map = "Warehouse", Wins = 5, RoundSeconds = 60 },
		Duos = { PerTeam = 2, Map = "Warehouse", Wins = 5, RoundSeconds = 75 },
		TeamElimination = { PerTeam = 4, Map = "Industrial District", Wins = 5, RoundSeconds = 60 },
	},
	Powers = {
		Vector = {
			Z = { Damage = 8, Cooldown = 8, Range = 18, Startup = 0.22, Guard = "High" },
			X = { Damage = 0, Cooldown = 12, Range = 32, Startup = 0.28, Guard = "High" },
			V = { Damage = 10, Cooldown = 18, Range = 18, Startup = 0.24, Guard = "Right" },
		},
	},
	PowerRoster = { "Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance" },
}

for _, name in { "TeamElimination", "TeamDeathmatch", "KillConfirmed", "BombDefusal", "PayloadEscort", "FreeForAll" } do
	local variant = table.clone(Config.Modes[name])
	variant.PerTeam = 6
	Config.Modes[name .. "12"] = variant
end
return Config
