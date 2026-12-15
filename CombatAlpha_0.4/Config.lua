return {
	FeintKey = "H",
	Mode = "Duel", -- Duel, Duos, TeamElimination, Training
	Modes = {
		Training = { Training = true, Map = "Warehouse" },
		Duel = { PerTeam = 1, Map = "Warehouse", Wins = 5, RoundSeconds = 60 },
		Duos = { PerTeam = 2, Map = "Warehouse", Wins = 5, RoundSeconds = 75 },
		TeamElimination = { PerTeam = 4, Map = "Industrial District", Wins = 5, RoundSeconds = 60 },
	},
	DashCooldown = 2,
	DashSpeed = 75,
	DashDuration = 0.18,
	Powers = {
		Vector = {
			Z = { Damage = 8, Cooldown = 8, Range = 18, Startup = 0.22, Guard = "High" },
			X = { Damage = 0, Cooldown = 12, Range = 32, Startup = 0.28, Guard = "High" },
			V = { Damage = 10, Cooldown = 18, Range = 18, Startup = 0.24, Guard = "Right" },
		},
	},
	PowerRoster = { "Vector", "Voltage", "Rupture", "Singularity", "Sever", "Inferno", "Glitch", "Resonance" },
}
