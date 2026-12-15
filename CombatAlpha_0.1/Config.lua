return {
    Mode = "TeamElimination", -- Duel, Duos, TeamElimination
    Modes = {
        Duel = {PerTeam=1, Map="Duel", Wins=5, RoundSeconds=60},
        Duos = {PerTeam=2, Map="Medium", Wins=5, RoundSeconds=75},
        TeamElimination = {PerTeam=4, Map="Medium", Wins=5, RoundSeconds=90},
    },
    DashCooldown=2, DashSpeed=75, DashDuration=0.18,
    Gun={Rifle={Damage=18, Delay=0.125, Range=180, Magazine=24, Reload=1.6}, Shotgun={Damage=8, Delay=0.8, Range=85, Magazine=5, Reload=2.2}},
    PowerRoster={"Vector","Voltage","Rupture","Singularity","Sever","Inferno","Glitch","Resonance"},
}